import Foundation

/// An ayah assembled from verified word records. `text` is the concatenation of
/// those words as ingested from the source script; it is never generated in-app.
public struct Ayah: Hashable, Sendable, Codable, Identifiable {
    public var id: String { key.description }
    public let key: VerseKey
    public let words: [Word]
    public let juzNumber: Int?
    public let pageNumber: Int?

    public init(key: VerseKey, words: [Word], juzNumber: Int? = nil, pageNumber: Int? = nil) {
        self.key = key
        self.words = words
        self.juzNumber = juzNumber
        self.pageNumber = pageNumber
    }

    /// Joins ingested word strings with a single space. Does not rewrite letters.
    public var text: String {
        words.map(\.text).joined(separator: " ")
    }
}
