import SwiftUI
import QuranCore

/// Device/simulator harness for letter joining, diacritic placement, and Tajweed colours.
/// Targets Surah Al-Fatihah (1:1–1:7) and the dense ayah 2:282 once verified text is ingested.
struct TypographyHarnessView: View {
    @EnvironmentObject private var session: ReaderSession
    @State private var samples: [HarnessSample] = []
    @State private var status: String = "Load verified QUL IndoPak text to inspect Al-Fatihah and 2:282."

    private let targets: [VerseKey] = [
        VerseKey(surah: 1, ayah: 1),
        VerseKey(surah: 1, ayah: 2),
        VerseKey(surah: 1, ayah: 3),
        VerseKey(surah: 1, ayah: 4),
        VerseKey(surah: 1, ayah: 5),
        VerseKey(surah: 1, ayah: 6),
        VerseKey(surah: 1, ayah: 7),
        VerseKey(surah: 2, ayah: 282),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Tajweed & Typography Test Harness")
                        .font(.title2.weight(.semibold))
                    Text("Inspect joining, combining marks, RTL line layout, and colour spans on a real iOS Simulator or device. This screen never substitutes placeholder Arabic for missing Quran text.")
                        .font(.callout)
                        .foregroundStyle(.secondary)

                    diagnostics

                    if samples.isEmpty {
                        Text(status)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.secondary.opacity(0.08))
                    } else {
                        ForEach(samples) { sample in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(sample.key.description)
                                    .font(.headline)
                                Text("Scalars: \(sample.scalarCount)  Words: \(sample.wordCount)  Release-ready Tajweed spans: \(sample.releaseReadySpanCount)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                CoreTextLineView(
                                    text: sample.text,
                                    spans: session.settings.tajweedEnabled ? sample.spans : [],
                                    font: FontRegistrar.uiFont(size: session.settings.fontSize, status: session.fontStatus),
                                    alignment: .justified
                                )
                                .frame(maxWidth: .infinity, minHeight: session.settings.fontSize * 2.2)
                                .border(Color.secondary.opacity(0.2))
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Harness")
            .task { await load() }
        }
    }

    private var diagnostics: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Renderer notes")
                .font(.headline)
            Text("CoreText handles Arabic shaping, ligatures, diacritic attachment, and RTL runs on iOS. If the licensed IndoPak Nastaleeq face uses OpenType features CoreText skips, compare the same line with HarfBuzz before changing the Mushaf layout.")
                .font(.footnote)
            Text("Font status: \(fontStatusText)")
                .font(.footnote)
            Text("Tajweed toggle: \(session.settings.tajweedEnabled ? "on" : "off")")
                .font(.footnote)
        }
        .padding()
        .background(Color.secondary.opacity(0.08))
    }

    private var fontStatusText: String {
        switch session.fontStatus {
        case .registered(let name): return "registered \(name)"
        case .missingLicensedFont: return "licensed font missing; fallback face in use"
        case .registrationFailed(let message): return "registration failed (\(message))"
        }
    }

    private func load() async {
        guard session.availability == .verifiedBundlePresent else {
            samples = []
            status = "Verified IndoPak text is not available (\(session.availability.rawValue)). Fetch QUL exports and ingest them before using this harness."
            return
        }

        var loaded: [HarnessSample] = []
        for key in targets {
            do {
                guard let ayah = try session.textRepository.ayah(key) else {
                    status = "Missing ayah \(key) in the ingested database."
                    samples = []
                    return
                }
                for word in ayah.words {
                    try UnicodeIntegrity.validate(word: word, allowFixtureMarkers: false)
                }
                let payload = LinePayload.make(
                    words: ayah.words,
                    tajweed: session.tajweedRepository,
                    enabled: true
                )
                loaded.append(
                    HarnessSample(
                        key: key,
                        text: payload.text,
                        spans: payload.spans,
                        scalarCount: payload.text.unicodeScalars.count,
                        wordCount: ayah.words.count,
                        releaseReadySpanCount: payload.spans.count
                    )
                )
            } catch {
                status = String(describing: error)
                samples = []
                return
            }
        }
        samples = loaded
        status = "Loaded \(loaded.count) verified ayahs."
    }
}

private struct HarnessSample: Identifiable {
    var id: String { key.description }
    let key: VerseKey
    let text: String
    let spans: [TextColourSpan]
    let scalarCount: Int
    let wordCount: Int
    let releaseReadySpanCount: Int
}
