import Foundation

/// Loads licensed page images from a local directory.
/// Expected names: `page-001.png` … `page-548.png` (png or jpg).
/// This type never downloads or invents scans.
public struct FilePageImageProvider: PageImageProvider {
    public let directory: URL
    public let pageCount: Int
    private let fileManager: FileManager

    public init(
        directory: URL,
        pageCount: Int = MushafLayoutSpec.tajCompany16Line.pageCount,
        fileManager: FileManager = .default
    ) {
        self.directory = directory
        self.pageCount = pageCount
        self.fileManager = fileManager
    }

    public var isConfigured: Bool {
        (1...pageCount).allSatisfy { imageURL(forPage: $0) != nil }
    }

    public func imageURL(forPage page: Int) -> URL? {
        guard page >= 1, page <= pageCount else { return nil }
        let stem = String(format: "page-%03d", page)
        for ext in ["png", "jpg", "jpeg", "webp"] {
            let url = directory.appendingPathComponent("\(stem).\(ext)")
            if fileManager.fileExists(atPath: url.path) {
                return url
            }
        }
        return nil
    }
}
