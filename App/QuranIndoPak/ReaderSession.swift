import Foundation
import SwiftUI
import QuranCore

@MainActor
final class ReaderSession: ObservableObject {
    @Published var settings: ReadingSettings = .default
    @Published var currentPage: Int = 1
    @Published var availability: DataAvailability = .awaitingManualQULFetch
    @Published var integrityMessage: String?
    @Published var fontStatus: FontRegistrationStatus = .missingLicensedFont

    let layoutSpec = MushafLayoutSpec.tajCompany16Line
    private(set) var textRepository: any QuranTextRepository = EmptyQuranTextRepository()
    private(set) var layoutRepository: any MushafLayoutRepository = EmptyMushafLayoutRepository()
    private(set) var tajweedRepository: any TajweedAnnotationRepository = EmptyTajweedAnnotationRepository()
    private(set) var pageImageProvider: any PageImageProvider = UnconfiguredPageImageProvider()

    init() {
        bootstrap()
    }

    func bootstrap() {
        fontStatus = FontRegistrar.registerLicensedFonts()
        pageImageProvider = Self.makePageImageProvider()

        guard let bundleRoot = Bundle.main.resourceURL else {
            availability = .awaitingManualQULFetch
            return
        }

        let dataRoot = bundleRoot.appendingPathComponent("Data", isDirectory: true)
        let databaseURL = dataRoot.appendingPathComponent("quran-indopak.sqlite")
        let manifestURL = dataRoot.appendingPathComponent("integrity-manifest.json")

        guard FileManager.default.fileExists(atPath: databaseURL.path),
              FileManager.default.fileExists(atPath: manifestURL.path)
        else {
            availability = .awaitingManualQULFetch
            textRepository = EmptyQuranTextRepository()
            layoutRepository = EmptyMushafLayoutRepository()
            tajweedRepository = EmptyTajweedAnnotationRepository()
            return
        }

        do {
            let manifest = try IntegrityVerifier.loadManifest(from: manifestURL)
            try IntegrityVerifier.verify(manifest: manifest, root: dataRoot)
            let store = try SQLiteQuranStore(databaseURL: databaseURL)
            if let info = try store.info() {
                guard info.pages == layoutSpec.pageCount, info.lines == layoutSpec.linesPerPage else {
                    throw LayoutValidationError.unexpectedPageCount(expected: layoutSpec.pageCount, actual: info.pages)
                }
            }
            let pages = try store.allPages()
            try MushafLayoutValidator.validate(pages: pages)
            textRepository = store
            layoutRepository = store
            tajweedRepository = store
            availability = .verifiedBundlePresent
            integrityMessage = nil
        } catch {
            availability = .integrityFailed
            integrityMessage = String(describing: error)
            textRepository = EmptyQuranTextRepository(availability: .integrityFailed)
            layoutRepository = EmptyMushafLayoutRepository()
            tajweedRepository = EmptyTajweedAnnotationRepository()
        }
    }

    func jumpToSurah(_ surah: Surah) {
        let key = VerseKey(surah: surah.number, ayah: 1)
        if let page = try? layoutRepository.pageNumber(containing: key) {
            currentPage = page
        }
    }

    func jumpToJuz(_ juz: Juz) {
        if let page = try? layoutRepository.pageNumber(containing: juz.firstVerse) {
            currentPage = page
        }
    }

    func clampPage(_ page: Int) -> Int {
        min(max(page, 1), layoutSpec.pageCount)
    }

    private static func makePageImageProvider() -> any PageImageProvider {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
        if let caches {
            let pack = caches.appendingPathComponent("LicensedPagePack", isDirectory: true)
            let provider = FilePageImageProvider(directory: pack)
            if provider.isConfigured { return provider }
        }
        if let bundled = Bundle.main.resourceURL?.appendingPathComponent("PageImages", isDirectory: true) {
            let provider = FilePageImageProvider(directory: bundled)
            if provider.isConfigured { return provider }
        }
        return UnconfiguredPageImageProvider()
    }
}
