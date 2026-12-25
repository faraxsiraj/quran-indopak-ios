import XCTest
@testable import QuranCore

final class SQLiteStoreTests: XCTestCase {
    func testStoreReadsStructuralFixtureWithoutPresentingItAsQuran() throws {
        let url = try SQLiteFixtureWriter.writeStructuralDatabase()
        defer { try? FileManager.default.removeItem(at: url) }

        let store = try SQLiteQuranStore(databaseURL: url)
        let info = try store.info()
        XCTAssertEqual(info?.pages, 548)
        XCTAssertEqual(info?.lines, 16)

        let page1 = try XCTUnwrap(store.page(1))
        XCTAssertEqual(page1.lines.count, 16)
        XCTAssertEqual(page1.lines[0].lineType, .surahName)
        XCTAssertEqual(page1.lines[1].lineType, .basmallah)

        let pages = try store.allPages()
        try MushafLayoutValidator.validate(pages: pages)

        let word = try XCTUnwrap(store.word(id: 1))
        XCTAssertTrue(word.text.hasPrefix(StructuralFixtures.markerPrefix))
        XCTAssertThrowsError(try UnicodeIntegrity.validate(word: word, allowFixtureMarkers: false))
    }

    func testEmptyRepositoriesNeverInventText() throws {
        let text = EmptyQuranTextRepository()
        XCTAssertEqual(text.availability, .awaitingManualQULFetch)
        XCTAssertNil(try text.ayah(VerseKey(surah: 1, ayah: 1)))
        XCTAssertTrue(try text.words(forSurah: 2, ayah: 282).isEmpty)

        let images = UnconfiguredPageImageProvider()
        XCTAssertFalse(images.isConfigured)
        XCTAssertNil(images.imageURL(forPage: 1))
        XCTAssertEqual(images.pageCount, 548)
    }
}

enum SQLiteFixtureWriter {
    static func writeStructuralDatabase() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("fixture-\(UUID().uuidString).sqlite")
        let db = try SQLiteDatabase(path: url.path, readOnly: false)
        try db.execute(
            """
            CREATE TABLE info (name TEXT, number_of_pages INTEGER, lines_per_page INTEGER, font_name TEXT);
            CREATE TABLE words (id INTEGER PRIMARY KEY, word_key TEXT, surah INTEGER, ayah INTEGER, position INTEGER, text TEXT NOT NULL);
            CREATE TABLE pages (
              page_number INTEGER, line_number INTEGER, line_type TEXT, is_centered INTEGER,
              first_word_id INTEGER, last_word_id INTEGER, surah_number INTEGER,
              PRIMARY KEY (page_number, line_number)
            );
            CREATE TABLE tajweed_spans (
              surah INTEGER, ayah INTEGER, word_id INTEGER, start_scalar INTEGER, end_scalar INTEGER,
              rule TEXT, script_family TEXT, source TEXT, review_status TEXT
            );
            INSERT INTO info VALUES ('Indopak 16 lines layout (Taj Company)', 548, 16, 'Indopak Nastaleeq');
            """
        )

        let pages = StructuralFixtures.makeTajLayoutPages()
        let maxID = StructuralFixtures.maxWordID(in: pages)
        try db.execute("BEGIN;")
        for word in StructuralFixtures.makeFixtureWords(upTo: maxID) {
            try db.execute(
                """
                INSERT INTO words (id, word_key, surah, ayah, position, text)
                VALUES (\(word.id), '\(word.location)', \(word.location.surah), \(word.location.ayah), \(word.location.word), '\(word.text)');
                """
            )
        }
        for page in pages {
            for line in page.lines {
                let first = line.firstWordID.map(String.init) ?? "NULL"
                let last = line.lastWordID.map(String.init) ?? "NULL"
                let surah = line.surahNumber.map(String.init) ?? "NULL"
                let centered = line.alignment == .centered ? 1 : 0
                try db.execute(
                    """
                    INSERT INTO pages VALUES (
                      \(page.pageNumber), \(line.lineNumber), '\(line.lineType.rawValue)', \(centered),
                      \(first), \(last), \(surah)
                    );
                    """
                )
            }
        }
        try db.execute("COMMIT;")
        return url
    }
}
