import Foundation

/// A single page of the 548-page IndoPak 16-line Taj Company Mushaf.
public struct MushafPage: Hashable, Sendable, Codable, Identifiable {
    public var id: Int { pageNumber }
    public let pageNumber: Int
    public let lines: [MushafLine]

    public init(pageNumber: Int, lines: [MushafLine]) {
        self.pageNumber = pageNumber
        self.lines = lines.sorted { $0.lineNumber < $1.lineNumber }
    }
}
