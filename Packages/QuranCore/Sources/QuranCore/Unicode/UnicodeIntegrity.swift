import Foundation

public enum UnicodeIntegrityError: Error, Equatable, Sendable {
    case emptyText(wordID: Int)
    case replacementCharacter(wordID: Int)
    case fixtureMarkerPresentedAsQuran(wordID: Int)
    case containsNull(wordID: Int)
}

public enum UnicodeIntegrity {
    /// Validates ingested word strings without rewriting them.
    public static func validate(word: Word, allowFixtureMarkers: Bool = false) throws {
        if word.text.isEmpty {
            throw UnicodeIntegrityError.emptyText(wordID: word.id)
        }
        if word.text.unicodeScalars.contains(where: { $0.value == 0 }) {
            throw UnicodeIntegrityError.containsNull(wordID: word.id)
        }
        if word.text.unicodeScalars.contains("\u{FFFD}") {
            throw UnicodeIntegrityError.replacementCharacter(wordID: word.id)
        }
        if !allowFixtureMarkers && word.text.contains(StructuralFixtures.markerPrefix) {
            throw UnicodeIntegrityError.fixtureMarkerPresentedAsQuran(wordID: word.id)
        }
    }

    public static func scalarCount(of text: String) -> Int {
        text.unicodeScalars.count
    }
}
