import XCTest
@testable import QuranCore

final class LayoutInvariantTests: XCTestCase {
    func testTajSpecIs548PagesAnd16Lines() {
        let spec = MushafLayoutSpec.tajCompany16Line
        XCTAssertEqual(spec.pageCount, 548)
        XCTAssertEqual(spec.linesPerPage, 16)
        XCTAssertEqual(spec.expectedLineCount, 548 * 16)
        XCTAssertEqual(QuranCore.expectedPageCount, 548)
        XCTAssertEqual(QuranCore.expectedLinesPerPage, 16)
    }

    func testStructuralFixtureSatisfies548By16Invariant() throws {
        let pages = StructuralFixtures.makeTajLayoutPages()
        let maxID = StructuralFixtures.maxWordID(in: pages)
        let words = Set(StructuralFixtures.makeFixtureWords(upTo: maxID).map(\.id))
        try MushafLayoutValidator.validate(pages: pages, knownWordIDs: words)
        XCTAssertEqual(pages.count, 548)
        XCTAssertTrue(pages.allSatisfy { $0.lines.count == 16 })
        XCTAssertEqual(pages.flatMap(\.lines).count, 8768)
    }

    func testRejectsWrongPageCount() {
        let pages = Array(StructuralFixtures.makeTajLayoutPages().prefix(10))
        XCTAssertThrowsError(try MushafLayoutValidator.validate(pages: pages)) { error in
            XCTAssertEqual(
                error as? LayoutValidationError,
                .unexpectedPageCount(expected: 548, actual: 10)
            )
        }
    }

    func testRejectsWrongLineCount() {
        var pages = StructuralFixtures.makeTajLayoutPages()
        let broken = MushafPage(pageNumber: 1, lines: Array(pages[0].lines.prefix(15)))
        pages[0] = broken
        XCTAssertThrowsError(try MushafLayoutValidator.validate(pages: pages)) { error in
            XCTAssertEqual(
                error as? LayoutValidationError,
                .unexpectedLinesPerPage(page: 1, expected: 16, actual: 15)
            )
        }
    }

    func testFixtureWordsAreClearlyMarkedAndNotQuranText() {
        let words = StructuralFixtures.makeFixtureWords(upTo: 3)
        XCTAssertTrue(words.allSatisfy { $0.text.hasPrefix(StructuralFixtures.markerPrefix) })
        XCTAssertThrowsError(try UnicodeIntegrity.validate(word: words[0], allowFixtureMarkers: false))
        XCTAssertNoThrow(try UnicodeIntegrity.validate(word: words[0], allowFixtureMarkers: true))
    }
}
