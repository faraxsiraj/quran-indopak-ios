import Foundation

/// Standard 30-juz boundaries (Hafs). Page numbers for the 548-page IndoPak
/// Mushaf are resolved from ingested layout data, never hardcoded here.
public enum JuzCatalog {
    public static let all: [Juz] = [
        Juz(number: 1, firstVerse: VerseKey(surah: 1, ayah: 1), lastVerse: VerseKey(surah: 2, ayah: 141)),
        Juz(number: 2, firstVerse: VerseKey(surah: 2, ayah: 142), lastVerse: VerseKey(surah: 2, ayah: 252)),
        Juz(number: 3, firstVerse: VerseKey(surah: 2, ayah: 253), lastVerse: VerseKey(surah: 3, ayah: 92)),
        Juz(number: 4, firstVerse: VerseKey(surah: 3, ayah: 93), lastVerse: VerseKey(surah: 4, ayah: 23)),
        Juz(number: 5, firstVerse: VerseKey(surah: 4, ayah: 24), lastVerse: VerseKey(surah: 4, ayah: 147)),
        Juz(number: 6, firstVerse: VerseKey(surah: 4, ayah: 148), lastVerse: VerseKey(surah: 5, ayah: 81)),
        Juz(number: 7, firstVerse: VerseKey(surah: 5, ayah: 82), lastVerse: VerseKey(surah: 6, ayah: 110)),
        Juz(number: 8, firstVerse: VerseKey(surah: 6, ayah: 111), lastVerse: VerseKey(surah: 7, ayah: 87)),
        Juz(number: 9, firstVerse: VerseKey(surah: 7, ayah: 88), lastVerse: VerseKey(surah: 8, ayah: 40)),
        Juz(number: 10, firstVerse: VerseKey(surah: 8, ayah: 41), lastVerse: VerseKey(surah: 9, ayah: 92)),
        Juz(number: 11, firstVerse: VerseKey(surah: 9, ayah: 93), lastVerse: VerseKey(surah: 11, ayah: 5)),
        Juz(number: 12, firstVerse: VerseKey(surah: 11, ayah: 6), lastVerse: VerseKey(surah: 12, ayah: 52)),
        Juz(number: 13, firstVerse: VerseKey(surah: 12, ayah: 53), lastVerse: VerseKey(surah: 14, ayah: 52)),
        Juz(number: 14, firstVerse: VerseKey(surah: 15, ayah: 1), lastVerse: VerseKey(surah: 16, ayah: 128)),
        Juz(number: 15, firstVerse: VerseKey(surah: 17, ayah: 1), lastVerse: VerseKey(surah: 18, ayah: 74)),
        Juz(number: 16, firstVerse: VerseKey(surah: 18, ayah: 75), lastVerse: VerseKey(surah: 20, ayah: 135)),
        Juz(number: 17, firstVerse: VerseKey(surah: 21, ayah: 1), lastVerse: VerseKey(surah: 22, ayah: 78)),
        Juz(number: 18, firstVerse: VerseKey(surah: 23, ayah: 1), lastVerse: VerseKey(surah: 25, ayah: 20)),
        Juz(number: 19, firstVerse: VerseKey(surah: 25, ayah: 21), lastVerse: VerseKey(surah: 27, ayah: 55)),
        Juz(number: 20, firstVerse: VerseKey(surah: 27, ayah: 56), lastVerse: VerseKey(surah: 29, ayah: 45)),
        Juz(number: 21, firstVerse: VerseKey(surah: 29, ayah: 46), lastVerse: VerseKey(surah: 33, ayah: 30)),
        Juz(number: 22, firstVerse: VerseKey(surah: 33, ayah: 31), lastVerse: VerseKey(surah: 36, ayah: 27)),
        Juz(number: 23, firstVerse: VerseKey(surah: 36, ayah: 28), lastVerse: VerseKey(surah: 39, ayah: 31)),
        Juz(number: 24, firstVerse: VerseKey(surah: 39, ayah: 32), lastVerse: VerseKey(surah: 41, ayah: 46)),
        Juz(number: 25, firstVerse: VerseKey(surah: 41, ayah: 47), lastVerse: VerseKey(surah: 45, ayah: 37)),
        Juz(number: 26, firstVerse: VerseKey(surah: 46, ayah: 1), lastVerse: VerseKey(surah: 51, ayah: 30)),
        Juz(number: 27, firstVerse: VerseKey(surah: 51, ayah: 31), lastVerse: VerseKey(surah: 57, ayah: 29)),
        Juz(number: 28, firstVerse: VerseKey(surah: 58, ayah: 1), lastVerse: VerseKey(surah: 66, ayah: 12)),
        Juz(number: 29, firstVerse: VerseKey(surah: 67, ayah: 1), lastVerse: VerseKey(surah: 77, ayah: 50)),
        Juz(number: 30, firstVerse: VerseKey(surah: 78, ayah: 1), lastVerse: VerseKey(surah: 114, ayah: 6)),
    ]

    public static func juz(number: Int) -> Juz? {
        guard number >= 1, number <= all.count else { return nil }
        return all[number - 1]
    }
}
