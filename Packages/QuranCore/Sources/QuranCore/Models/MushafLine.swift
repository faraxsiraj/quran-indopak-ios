import Foundation

public enum MushafLineType: String, Sendable, Codable, CaseIterable {
    case ayah
    case surahName = "surah_name"
    case basmallah
}

public enum MushafLineAlignment: String, Sendable, Codable {
    case centered
    case justified
}

/// One of the 16 lines on a Taj Company IndoPak page.
public struct MushafLine: Hashable, Sendable, Codable, Identifiable {
    public var id: String { "\(pageNumber):\(lineNumber)" }
    public let pageNumber: Int
    public let lineNumber: Int
    public let lineType: MushafLineType
    public let alignment: MushafLineAlignment
    public let firstWordID: Int?
    public let lastWordID: Int?
    public let surahNumber: Int?

    public init(
        pageNumber: Int,
        lineNumber: Int,
        lineType: MushafLineType,
        alignment: MushafLineAlignment,
        firstWordID: Int? = nil,
        lastWordID: Int? = nil,
        surahNumber: Int? = nil
    ) {
        self.pageNumber = pageNumber
        self.lineNumber = lineNumber
        self.lineType = lineType
        self.alignment = alignment
        self.firstWordID = firstWordID
        self.lastWordID = lastWordID
        self.surahNumber = surahNumber
    }

    public var wordIDRange: ClosedRange<Int>? {
        guard let firstWordID, let lastWordID, firstWordID <= lastWordID else {
            return nil
        }
        return firstWordID...lastWordID
    }
}
