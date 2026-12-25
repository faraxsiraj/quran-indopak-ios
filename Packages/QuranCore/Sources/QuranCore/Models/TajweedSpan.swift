import Foundation

/// A Tajweed highlight over Unicode scalar offsets in a specific script.
///
/// Offsets are **never** interchangeable between Tanzil Uthmani and IndoPak
/// Nastaleeq. `scriptFamily` must match the text being rendered.
public struct TajweedSpan: Hashable, Sendable, Codable, Identifiable {
    public var id: String {
        "\(verseKey)-\(wordID.map(String.init) ?? "ayah")-\(startScalar)-\(endScalar)-\(rule.rawValue)"
    }

    public let verseKey: VerseKey
    /// Optional global word id. Preferred for IndoPak word-by-word rendering.
    public let wordID: Int?
    /// Inclusive start offset in Unicode scalars of the annotated string
    /// (word text when `wordID` is set, otherwise the ayah string).
    public let startScalar: Int
    /// Exclusive end offset in Unicode scalars.
    public let endScalar: Int
    public let rule: TajweedRule
    public let scriptFamily: QuranScriptFamily
    public let source: TajweedAnnotationSource
    public let reviewStatus: TajweedReviewStatus

    public init(
        verseKey: VerseKey,
        wordID: Int? = nil,
        startScalar: Int,
        endScalar: Int,
        rule: TajweedRule,
        scriptFamily: QuranScriptFamily,
        source: TajweedAnnotationSource,
        reviewStatus: TajweedReviewStatus
    ) {
        self.verseKey = verseKey
        self.wordID = wordID
        self.startScalar = startScalar
        self.endScalar = endScalar
        self.rule = rule
        self.scriptFamily = scriptFamily
        self.source = source
        self.reviewStatus = reviewStatus
    }

    public var isReleaseReady: Bool {
        reviewStatus == .approved && source != .derivedAlgorithmic
    }
}
