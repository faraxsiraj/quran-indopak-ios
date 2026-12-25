import Foundation

/// A single Mushaf word (including ayah-end markers) from the IndoPak word-by-word script.
/// `id` is the global word index referenced by the 16-line layout `first_word_id` / `last_word_id`.
public struct Word: Hashable, Sendable, Codable, Identifiable {
    public let id: Int
    public let location: WordLocation
    public let text: String

    public init(id: Int, location: WordLocation, text: String) {
        self.id = id
        self.location = location
        self.text = text
    }

    public var verseKey: VerseKey { location.verseKey }
}
