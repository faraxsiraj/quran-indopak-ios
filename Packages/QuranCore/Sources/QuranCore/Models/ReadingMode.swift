import Foundation

/// Dual rendering modes required by the product.
public enum ReadingMode: String, Sendable, Codable, CaseIterable, Identifiable {
    /// Offline Unicode text shaped with IndoPak Nastaleeq (when the licensed font is installed).
    case unicodeText
    /// Authentic licensed colour-coded page images. Scans are never bundled unless licensed.
    case pageImage

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .unicodeText: return "Text"
        case .pageImage: return "Page image"
        }
    }
}

public enum DisplayMode: String, Sendable, Codable, CaseIterable, Identifiable {
    case mushafPage
    case ayahList

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .mushafPage: return "Mushaf page"
        case .ayahList: return "Ayah list"
        }
    }
}

public struct ReadingSettings: Hashable, Sendable, Codable {
    public var readingMode: ReadingMode
    public var displayMode: DisplayMode
    public var tajweedEnabled: Bool
    public var fontSize: Double
    public var showsPageChrome: Bool

    public init(
        readingMode: ReadingMode = .unicodeText,
        displayMode: DisplayMode = .mushafPage,
        tajweedEnabled: Bool = true,
        fontSize: Double = 28,
        showsPageChrome: Bool = true
    ) {
        self.readingMode = readingMode
        self.displayMode = displayMode
        self.tajweedEnabled = tajweedEnabled
        self.fontSize = fontSize
        self.showsPageChrome = showsPageChrome
    }

    public static let `default` = ReadingSettings()
}
