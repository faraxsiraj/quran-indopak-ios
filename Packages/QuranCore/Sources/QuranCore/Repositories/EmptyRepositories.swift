import Foundation

/// Used when QUL exports have not yet been fetched. Never synthesises Quranic text.
public struct EmptyQuranTextRepository: QuranTextRepository {
    public let availability: DataAvailability

    public init(availability: DataAvailability = .awaitingManualQULFetch) {
        self.availability = availability
    }

    public func word(id: Int) throws -> Word? { nil }
    public func words(ids: ClosedRange<Int>) throws -> [Word] { [] }
    public func ayah(_ key: VerseKey) throws -> Ayah? { nil }
    public func words(forSurah surah: Int, ayah: Int) throws -> [Word] { [] }
}

public struct EmptyMushafLayoutRepository: MushafLayoutRepository {
    public let spec: MushafLayoutSpec

    public init(spec: MushafLayoutSpec = .tajCompany16Line) {
        self.spec = spec
    }

    public func page(_ number: Int) throws -> MushafPage? { nil }
    public func pageNumber(containing verse: VerseKey) throws -> Int? { nil }
    public func allPages() throws -> [MushafPage] { [] }
}

/// Page-image mode stays empty until a licensed 548-page pack is configured.
public struct UnconfiguredPageImageProvider: PageImageProvider {
    public init() {}
    public var isConfigured: Bool { false }
    public var pageCount: Int { MushafLayoutSpec.tajCompany16Line.pageCount }
    public func imageURL(forPage page: Int) -> URL? { nil }
}

public struct EmptyTajweedAnnotationRepository: TajweedAnnotationRepository {
    public init() {}
    public func spans(for verse: VerseKey) throws -> [TajweedSpan] { [] }
    public func spans(forWordID wordID: Int) throws -> [TajweedSpan] { [] }
}
