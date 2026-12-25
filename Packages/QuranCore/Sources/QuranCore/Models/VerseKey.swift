import Foundation

/// Canonical `surah:ayah` identifier. This is structural metadata, not Quranic text.
public struct VerseKey: Hashable, Sendable, Codable, CustomStringConvertible {
    public let surah: Int
    public let ayah: Int

    public init(surah: Int, ayah: Int) {
        self.surah = surah
        self.ayah = ayah
    }

    public init?(parsing raw: String) {
        let parts = raw.split(separator: ":")
        guard parts.count == 2,
              let surah = Int(parts[0]),
              let ayah = Int(parts[1]),
              surah >= 1, ayah >= 1
        else {
            return nil
        }
        self.surah = surah
        self.ayah = ayah
    }

    public var description: String { "\(surah):\(ayah)" }
}

/// Canonical `surah:ayah:word` identifier used by QUL word-by-word exports.
public struct WordLocation: Hashable, Sendable, Codable, CustomStringConvertible {
    public let surah: Int
    public let ayah: Int
    public let word: Int

    public init(surah: Int, ayah: Int, word: Int) {
        self.surah = surah
        self.ayah = ayah
        self.word = word
    }

    public init?(parsing raw: String) {
        let parts = raw.split(separator: ":")
        guard parts.count == 3,
              let surah = Int(parts[0]),
              let ayah = Int(parts[1]),
              let word = Int(parts[2]),
              surah >= 1, ayah >= 1, word >= 1
        else {
            return nil
        }
        self.surah = surah
        self.ayah = ayah
        self.word = word
    }

    public var verseKey: VerseKey { VerseKey(surah: surah, ayah: ayah) }
    public var description: String { "\(surah):\(ayah):\(word)" }
}
