import Foundation

public enum TajweedValidationError: Error, Equatable, Sendable {
    case emptySpan
    case negativeOffset
    case invertedRange(start: Int, end: Int)
    case offsetOutOfBounds(end: Int, scalarCount: Int)
    case scriptMismatch(expected: QuranScriptFamily, actual: QuranScriptFamily)
    case uthmaniOffsetsAppliedToIndoPak
    case derivedMarkedApproved
    case overlappingSameRule
    case unknownWord(Int)
    case wordDoesNotBelongToVerse(wordID: Int, verse: String)
}

public enum TajweedSpanValidator {
    /// Validates spans against the exact string they annotate.
    /// `scalarCount` must be `text.unicodeScalars.count`, not UTF-16 length.
    public static func validate(
        span: TajweedSpan,
        scalarCount: Int,
        expectedScript: QuranScriptFamily = .indopakNastaleeq,
        word: Word? = nil
    ) throws {
        if span.scriptFamily == .tanzilUthmani && expectedScript == .indopakNastaleeq {
            throw TajweedValidationError.uthmaniOffsetsAppliedToIndoPak
        }
        if span.scriptFamily != expectedScript {
            throw TajweedValidationError.scriptMismatch(expected: expectedScript, actual: span.scriptFamily)
        }
        if span.startScalar < 0 || span.endScalar < 0 {
            throw TajweedValidationError.negativeOffset
        }
        if span.startScalar == span.endScalar {
            throw TajweedValidationError.emptySpan
        }
        if span.startScalar > span.endScalar {
            throw TajweedValidationError.invertedRange(start: span.startScalar, end: span.endScalar)
        }
        if span.endScalar > scalarCount {
            throw TajweedValidationError.offsetOutOfBounds(end: span.endScalar, scalarCount: scalarCount)
        }
        if span.source == .derivedAlgorithmic && span.reviewStatus == .approved {
            throw TajweedValidationError.derivedMarkedApproved
        }
        if let wordID = span.wordID {
            guard let word else {
                throw TajweedValidationError.unknownWord(wordID)
            }
            if word.id != wordID {
                throw TajweedValidationError.unknownWord(wordID)
            }
            if word.verseKey != span.verseKey {
                throw TajweedValidationError.wordDoesNotBelongToVerse(
                    wordID: wordID,
                    verse: span.verseKey.description
                )
            }
        }
    }

    public static func validateAll(
        spans: [TajweedSpan],
        scalarCountFor: (TajweedSpan) -> Int,
        expectedScript: QuranScriptFamily = .indopakNastaleeq,
        wordsByID: [Int: Word] = [:]
    ) throws {
        var seen = Set<String>()
        for span in spans {
            let word = span.wordID.flatMap { wordsByID[$0] }
            try validate(
                span: span,
                scalarCount: scalarCountFor(span),
                expectedScript: expectedScript,
                word: word
            )
            let key = "\(span.verseKey)|\(span.wordID ?? -1)|\(span.startScalar)|\(span.endScalar)|\(span.rule.rawValue)"
            if !seen.insert(key).inserted {
                throw TajweedValidationError.overlappingSameRule
            }
        }
    }

    /// Release builds may only apply Qari-approved, non-derived IndoPak spans.
    public static func releaseReadySpans(_ spans: [TajweedSpan]) -> [TajweedSpan] {
        spans.filter(\.isReleaseReady)
    }
}
