import Foundation

public protocol QuranTextRepository: Sendable {
    var availability: DataAvailability { get }
    func word(id: Int) throws -> Word?
    func words(ids: ClosedRange<Int>) throws -> [Word]
    func ayah(_ key: VerseKey) throws -> Ayah?
    func words(forSurah surah: Int, ayah: Int) throws -> [Word]
}

public protocol MushafLayoutRepository: Sendable {
    var spec: MushafLayoutSpec { get }
    func page(_ number: Int) throws -> MushafPage?
    func pageNumber(containing verse: VerseKey) throws -> Int?
    func allPages() throws -> [MushafPage]
}

public protocol PageImageProvider: Sendable {
    var isConfigured: Bool { get }
    var pageCount: Int { get }
    /// Local file URL for a licensed page image, if present in cache or the configured pack.
    func imageURL(forPage page: Int) -> URL?
}

public protocol TajweedAnnotationRepository: Sendable {
    func spans(for verse: VerseKey) throws -> [TajweedSpan]
    func spans(forWordID wordID: Int) throws -> [TajweedSpan]
}
