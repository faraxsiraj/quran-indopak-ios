import Foundation

public struct MushafLayoutSpec: Hashable, Sendable {
    public let name: String
    public let pageCount: Int
    public let linesPerPage: Int
    public let expectedFontName: String

    public init(name: String, pageCount: Int, linesPerPage: Int, expectedFontName: String) {
        self.name = name
        self.pageCount = pageCount
        self.linesPerPage = linesPerPage
        self.expectedFontName = expectedFontName
    }

    public static let tajCompany16Line = MushafLayoutSpec(
        name: "Indopak 16 lines layout (Taj Company)",
        pageCount: 548,
        linesPerPage: 16,
        expectedFontName: "Indopak Nastaleeq"
    )

    public var expectedLineCount: Int { pageCount * linesPerPage }
}
