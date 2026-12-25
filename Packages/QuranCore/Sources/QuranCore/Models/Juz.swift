import Foundation

/// Juz catalog entry. Start/end keys are structural metadata.
public struct Juz: Hashable, Sendable, Codable, Identifiable {
    public var id: Int { number }
    public let number: Int
    public let firstVerse: VerseKey
    public let lastVerse: VerseKey

    public init(number: Int, firstVerse: VerseKey, lastVerse: VerseKey) {
        self.number = number
        self.firstVerse = firstVerse
        self.lastVerse = lastVerse
    }
}
