/// QuranCore is the platform-agnostic domain layer for the IndoPak 16-line
/// Taj Company Mushaf reader. UIKit, CoreText, and SwiftUI live in the app target.
public enum QuranCore {
    public static let version = "0.1.0"
    public static let mushafName = "Indopak 16 lines layout (Taj Company)"
    public static let expectedPageCount = MushafLayoutSpec.tajCompany16Line.pageCount
    public static let expectedLinesPerPage = MushafLayoutSpec.tajCompany16Line.linesPerPage
}
