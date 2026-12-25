import Foundation

public enum IntegrityError: Error, Equatable, Sendable {
    case unsupportedAlgorithm(String)
    case missingFile(String)
    case sizeMismatch(path: String, expected: Int, actual: Int)
    case hashMismatch(path: String, expected: String, actual: String)
    case emptyManifest
}

public enum IntegrityVerifier {
    public static func verify(
        manifest: IntegrityManifest,
        root: URL,
        fileManager: FileManager = .default
    ) throws {
        guard manifest.algorithm.uppercased() == "SHA-256" else {
            throw IntegrityError.unsupportedAlgorithm(manifest.algorithm)
        }
        guard !manifest.files.isEmpty else {
            throw IntegrityError.emptyManifest
        }

        for entry in manifest.files {
            let url = root.appendingPathComponent(entry.path)
            guard fileManager.fileExists(atPath: url.path) else {
                throw IntegrityError.missingFile(entry.path)
            }
            let data = try Data(contentsOf: url, options: [.mappedIfSafe])
            if data.count != entry.byteCount {
                throw IntegrityError.sizeMismatch(
                    path: entry.path,
                    expected: entry.byteCount,
                    actual: data.count
                )
            }
            let actual = SHA256.hash(data: data)
            if actual != entry.sha256.lowercased() {
                throw IntegrityError.hashMismatch(
                    path: entry.path,
                    expected: entry.sha256.lowercased(),
                    actual: actual
                )
            }
        }
    }

    public static func loadManifest(from url: URL) throws -> IntegrityManifest {
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(IntegrityManifest.self, from: data)
    }
}
