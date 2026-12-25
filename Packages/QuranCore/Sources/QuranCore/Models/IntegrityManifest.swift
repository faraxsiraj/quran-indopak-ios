import Foundation

public struct IntegrityFileEntry: Hashable, Sendable, Codable {
    public let path: String
    public let sha256: String
    public let byteCount: Int

    public init(path: String, sha256: String, byteCount: Int) {
        self.path = path
        self.sha256 = sha256.lowercased()
        self.byteCount = byteCount
    }
}

/// Read-only SHA-256 manifest for bundled Quran databases and related assets.
public struct IntegrityManifest: Hashable, Sendable, Codable {
    public let algorithm: String
    public let generatedAt: String
    public let mushaf: String
    public let files: [IntegrityFileEntry]

    public init(
        algorithm: String = "SHA-256",
        generatedAt: String,
        mushaf: String = QuranCore.mushafName,
        files: [IntegrityFileEntry]
    ) {
        self.algorithm = algorithm
        self.generatedAt = generatedAt
        self.mushaf = mushaf
        self.files = files
    }
}

public enum DataAvailability: String, Sendable, Codable {
    /// Verified QUL layout + IndoPak script have been ingested and hashed.
    case verifiedBundlePresent
    /// App scaffold is running without authentic Quran text (expected until manual QUL fetch).
    case awaitingManualQULFetch
    /// Bundle exists but failed integrity checks. Text mode must refuse to render.
    case integrityFailed
}
