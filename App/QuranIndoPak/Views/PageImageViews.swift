import SwiftUI
import QuranCore

struct PageImageView: View {
    @EnvironmentObject private var session: ReaderSession
    let pageNumber: Int

    var body: some View {
        Group {
            if let url = session.pageImageProvider.imageURL(forPage: pageNumber),
               let image = UIImage(contentsOfFile: url.path) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding()
            } else {
                PageImageEmptyState()
            }
        }
    }
}

struct PageImageEmptyState: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("Licensed page-image pack not configured")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
            Text("Page-image mode is ready for 548 authentic, licensed colour-coded Taj Company scans. This repository does not bundle unlicensed Mushaf images. Add a licensed pack as page-001.png … page-548.png in the app cache folder LicensedPagePack, then relaunch.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text("See docs/DATA_SOURCES.md for licensing rules.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct TextModeEmptyState: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Verified IndoPak text is not bundled yet")
                    .font(.title3.weight(.semibold))
                Text("QUL downloads currently require signing in, so this repository does not ship Quranic Arabic. After a manual fetch, run the ingest scripts to produce a read-only SQLite bundle and SHA-256 manifest.")
                Text("Manual steps")
                    .font(.headline)
                Text("1. Sign in at https://qul.tarteel.ai/\n2. Download the IndoPak 16-line Taj Company layout SQLite.\n3. Download the Indopak Nastaleeq word-by-word script.\n4. Place the files under data/raw/ as described in docs/DATA_SOURCES.md.\n5. Run python3 scripts/ingest_qul.py && python3 scripts/generate_sha256_manifest.py\n6. Copy data/processed/* into App/QuranIndoPak/Resources/Data/ and rebuild on macOS.")
                    .font(.callout.monospaced())
                Text("The app will refuse to render text if the SHA-256 manifest does not match.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
        }
    }
}

struct IntegrityFailureView: View {
    let message: String?

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.shield")
                .font(.largeTitle)
                .foregroundStyle(.red)
            Text("Quran text failed integrity verification")
                .font(.title3.weight(.semibold))
            Text("The bundled database is treated as read-only. Rendering is blocked until the SHA-256 manifest matches the ingested files.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            if let message {
                Text(message)
                    .font(.footnote.monospaced())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
    }
}
