import SwiftUI
import QuranCore

struct MushafTextPageView: View {
    @EnvironmentObject private var session: ReaderSession
    let pageNumber: Int
    @State private var page: MushafPage?
    @State private var linePayloads: [Int: LinePayload] = [:]
    @State private var loadError: String?

    var body: some View {
        VStack(spacing: 6) {
            if session.fontStatus == .missingLicensedFont {
                Text("IndoPak Nastaleeq is not installed. Fallback Arabic shaping is for scaffold inspection only.")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            if let loadError {
                Text(loadError).foregroundStyle(.red).padding()
            } else if let page {
                ForEach(page.lines) { line in
                    lineView(line)
                }
            } else {
                ProgressView()
            }
            Spacer(minLength: 48)
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .task(id: pageNumber) { await load() }
    }

    @ViewBuilder
    private func lineView(_ line: MushafLine) -> some View {
        switch line.lineType {
        case .surahName:
            let surah = line.surahNumber.flatMap(SurahCatalog.surah(number:))
            Text(surah?.nameArabic ?? "Surah \(line.surahNumber ?? 0)")
                .font(.title3)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
                .background(Color.brown.opacity(0.12))
        case .basmallah:
            // Basmallah is rendered only from ingested script words when present.
            // Until then the line is labelled as a layout slot, never filled with invented text.
            if let payload = linePayloads[line.lineNumber], !payload.text.isEmpty {
                CoreTextLineView(
                    text: payload.text,
                    spans: payload.spans,
                    font: FontRegistrar.uiFont(size: session.settings.fontSize, status: session.fontStatus),
                    alignment: .centered
                )
                .frame(maxWidth: .infinity, minHeight: session.settings.fontSize * 1.4)
            } else {
                Text("Basmallah line")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        case .ayah:
            if let payload = linePayloads[line.lineNumber] {
                CoreTextLineView(
                    text: payload.text,
                    spans: session.settings.tajweedEnabled ? payload.spans : [],
                    font: FontRegistrar.uiFont(size: session.settings.fontSize, status: session.fontStatus),
                    alignment: line.alignment
                )
                .frame(maxWidth: .infinity, minHeight: session.settings.fontSize * 1.4)
            } else {
                Color.clear.frame(height: session.settings.fontSize * 1.4)
            }
        }
    }

    private func load() async {
        do {
            guard let loaded = try session.layoutRepository.page(pageNumber) else {
                loadError = "Page \(pageNumber) is missing from the layout database."
                return
            }
            var payloads: [Int: LinePayload] = [:]
            for line in loaded.lines where line.lineType == .ayah {
                guard let range = line.wordIDRange else { continue }
                let words = try session.textRepository.words(ids: range)
                for word in words {
                    try UnicodeIntegrity.validate(word: word, allowFixtureMarkers: false)
                }
                payloads[line.lineNumber] = LinePayload.make(
                    words: words,
                    tajweed: session.tajweedRepository,
                    enabled: session.settings.tajweedEnabled
                )
            }
            page = loaded
            linePayloads = payloads
            loadError = nil
        } catch {
            loadError = String(describing: error)
        }
    }
}

struct LinePayload {
    var text: String
    var spans: [TextColourSpan]

    static func make(
        words: [Word],
        tajweed: any TajweedAnnotationRepository,
        enabled: Bool
    ) -> LinePayload {
        var pieces: [String] = []
        var spans: [TextColourSpan] = []
        var cursor = 0
        for (index, word) in words.enumerated() {
            if index > 0 {
                pieces.append(" ")
                cursor += 1
            }
            pieces.append(word.text)
            if enabled, let wordSpans = try? tajweed.spans(forWordID: word.id) {
                for span in TajweedSpanValidator.releaseReadySpans(wordSpans) {
                    spans.append(
                        TextColourSpan(
                            startScalar: cursor + span.startScalar,
                            endScalar: cursor + span.endScalar,
                            colour: TajweedColour.uiColor(for: span.rule)
                        )
                    )
                }
            }
            cursor += word.text.unicodeScalars.count
        }
        return LinePayload(text: pieces.joined(), spans: spans)
    }
}
