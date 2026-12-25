import XCTest
@testable import QuranCore

final class CatalogTests: XCTestCase {
    func testSurahCatalogHas114SurahsAnd6236Ayahs() {
        XCTAssertEqual(SurahCatalog.all.count, 114)
        XCTAssertEqual(SurahCatalog.totalAyahCount, 6236)
        XCTAssertEqual(SurahCatalog.surah(number: 1)?.ayahCount, 7)
        XCTAssertEqual(SurahCatalog.surah(number: 2)?.ayahCount, 286)
        XCTAssertEqual(SurahCatalog.surah(number: 9)?.bismillahPre, false)
        XCTAssertEqual(SurahCatalog.surah(number: 1)?.bismillahPre, false)
        XCTAssertEqual(Set(SurahCatalog.all.map(\.number)), Set(1...114))
    }

    func testJuzCatalogHasThirtyContiguousRanges() {
        XCTAssertEqual(JuzCatalog.all.count, 30)
        XCTAssertEqual(JuzCatalog.juz(number: 1)?.firstVerse, VerseKey(surah: 1, ayah: 1))
        XCTAssertEqual(JuzCatalog.juz(number: 30)?.lastVerse, VerseKey(surah: 114, ayah: 6))
        XCTAssertEqual(JuzCatalog.juz(number: 2)?.firstVerse, VerseKey(surah: 2, ayah: 142))
    }

    func testVerseKeyParsing() {
        XCTAssertEqual(VerseKey(parsing: "2:282"), VerseKey(surah: 2, ayah: 282))
        XCTAssertNil(VerseKey(parsing: "2"))
        XCTAssertEqual(WordLocation(parsing: "1:1:1")?.word, 1)
    }
}
