import XCTest
@testable import QuranCore

final class TajweedSpanTests: XCTestCase {
    private let fixtureWord = Word(
        id: 10,
        location: WordLocation(surah: 1, ayah: 1, word: 1),
        text: StructuralFixtures.markerText(for: 10)
    )

    func testValidIndoPakSpanPasses() throws {
        let span = TajweedSpan(
            verseKey: VerseKey(surah: 1, ayah: 1),
            wordID: 10,
            startScalar: 0,
            endScalar: 4,
            rule: .ghunnah,
            scriptFamily: .indopakNastaleeq,
            source: .indopakNative,
            reviewStatus: .pendingHafizReview
        )
        try TajweedSpanValidator.validate(
            span: span,
            scalarCount: UnicodeIntegrity.scalarCount(of: fixtureWord.text),
            word: fixtureWord
        )
        XCTAssertFalse(span.isReleaseReady)
    }

    func testRejectsUthmaniOffsetsOnIndoPakText() {
        let span = TajweedSpan(
            verseKey: VerseKey(surah: 1, ayah: 1),
            startScalar: 245,
            endScalar: 247,
            rule: .maddLazim,
            scriptFamily: .tanzilUthmani,
            source: .derivedAlgorithmic,
            reviewStatus: .pendingHafizReview
        )
        XCTAssertThrowsError(
            try TajweedSpanValidator.validate(span: span, scalarCount: 20, expectedScript: .indopakNastaleeq)
        ) { error in
            XCTAssertEqual(error as? TajweedValidationError, .uthmaniOffsetsAppliedToIndoPak)
        }
    }

    func testRejectsOutOfBoundsAndEmptySpans() {
        let empty = TajweedSpan(
            verseKey: VerseKey(surah: 1, ayah: 1),
            startScalar: 2,
            endScalar: 2,
            rule: .ikhfa,
            scriptFamily: .indopakNastaleeq,
            source: .indopakNative,
            reviewStatus: .pendingHafizReview
        )
        XCTAssertThrowsError(try TajweedSpanValidator.validate(span: empty, scalarCount: 10))

        let overflow = TajweedSpan(
            verseKey: VerseKey(surah: 1, ayah: 1),
            startScalar: 0,
            endScalar: 11,
            rule: .ikhfa,
            scriptFamily: .indopakNastaleeq,
            source: .indopakNative,
            reviewStatus: .pendingHafizReview
        )
        XCTAssertThrowsError(try TajweedSpanValidator.validate(span: overflow, scalarCount: 10)) { error in
            XCTAssertEqual(error as? TajweedValidationError, .offsetOutOfBounds(end: 11, scalarCount: 10))
        }
    }

    func testDerivedHighlightsCannotBeMarkedApproved() {
        let span = TajweedSpan(
            verseKey: VerseKey(surah: 2, ayah: 282),
            startScalar: 0,
            endScalar: 1,
            rule: .qalqalah,
            scriptFamily: .indopakNastaleeq,
            source: .derivedAlgorithmic,
            reviewStatus: .approved
        )
        XCTAssertThrowsError(try TajweedSpanValidator.validate(span: span, scalarCount: 4)) { error in
            XCTAssertEqual(error as? TajweedValidationError, .derivedMarkedApproved)
        }
        XCTAssertTrue(TajweedSpanValidator.releaseReadySpans([span]).isEmpty)
    }

    func testLegendCoversPrimaryIndoPakColourCategories() {
        let rules = Set(IndoPakTajweedLegend.entries.map(\.rule))
        XCTAssertTrue(rules.contains(.tafkhim))
        XCTAssertTrue(rules.contains(.qalqalah))
        XCTAssertTrue(rules.contains(.ghunnah))
        XCTAssertTrue(rules.contains(.idgham))
        XCTAssertTrue(rules.contains(.ikhfa))
        XCTAssertTrue(rules.contains(.ikhfaShafawi))
        XCTAssertEqual(IndoPakTajweedLegend.entry(for: .qalqalah)?.colourName, "Red")
        XCTAssertEqual(IndoPakTajweedLegend.entry(for: .ikhfa)?.colourName, "Blue")
    }
}
