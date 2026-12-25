import XCTest
@testable import QuranCore

final class IntegrityTests: XCTestCase {
    func testSHA256KnownVectors() {
        XCTAssertEqual(
            SHA256.hash(utf8: ""),
            "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
        )
        XCTAssertEqual(
            SHA256.hash(utf8: "abc"),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        )
    }

    func testManifestVerificationSucceedsForMatchingFile() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let payload = Data("read-only-quran-bundle".utf8)
        let file = root.appendingPathComponent("quran-indopak.sqlite")
        try payload.write(to: file)

        let manifest = IntegrityManifest(
            generatedAt: "2026-12-25T00:00:00Z",
            files: [
                IntegrityFileEntry(
                    path: "quran-indopak.sqlite",
                    sha256: SHA256.hash(data: payload),
                    byteCount: payload.count
                ),
            ]
        )
        try IntegrityVerifier.verify(manifest: manifest, root: root)
    }

    func testManifestVerificationFailsWhenFileIsAltered() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let original = Data("original".utf8)
        let file = root.appendingPathComponent("quran-indopak.sqlite")
        try original.write(to: file)

        let manifest = IntegrityManifest(
            generatedAt: "2026-12-25T00:00:00Z",
            files: [
                IntegrityFileEntry(
                    path: "quran-indopak.sqlite",
                    sha256: SHA256.hash(data: original),
                    byteCount: original.count
                ),
            ]
        )

        try Data("tampered".utf8).write(to: file)
        XCTAssertThrowsError(try IntegrityVerifier.verify(manifest: manifest, root: root))
    }

    func testManifestVerificationFailsWhenHashMismatchesSameSize() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let original = Data("abcd".utf8)
        let file = root.appendingPathComponent("bundle.bin")
        try original.write(to: file)
        let manifest = IntegrityManifest(
            generatedAt: "2026-12-25T00:00:00Z",
            files: [
                IntegrityFileEntry(
                    path: "bundle.bin",
                    sha256: SHA256.hash(data: original),
                    byteCount: original.count
                ),
            ]
        )
        try Data("abce".utf8).write(to: file)
        XCTAssertThrowsError(try IntegrityVerifier.verify(manifest: manifest, root: root)) { error in
            XCTAssertEqual(
                error as? IntegrityError,
                .hashMismatch(
                    path: "bundle.bin",
                    expected: SHA256.hash(data: original),
                    actual: SHA256.hash(utf8: "abce")
                )
            )
        }
    }
}
