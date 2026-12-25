import SwiftUI
import QuranCore

struct ReadingSettingsView: View {
    @EnvironmentObject private var session: ReaderSession

    var body: some View {
        NavigationStack {
            Form {
                Section("Reading mode") {
                    Picker("Mode", selection: $session.settings.readingMode) {
                        ForEach(ReadingMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                    Picker("Display", selection: $session.settings.displayMode) {
                        ForEach(DisplayMode.allCases) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                }
                Section("Typography") {
                    Slider(value: $session.settings.fontSize, in: 18...48, step: 1) {
                        Text("Font size")
                    }
                    Text("Font size: \(Int(session.settings.fontSize)) pt")
                    fontStatusRow
                }
                Section("Tajweed") {
                    Toggle("Colour-coded Tajweed", isOn: $session.settings.tajweedEnabled)
                }
                Section("Data") {
                    LabeledContent("Availability", value: session.availability.rawValue)
                    LabeledContent("Pages", value: "\(session.layoutSpec.pageCount)")
                    LabeledContent("Lines per page", value: "\(session.layoutSpec.linesPerPage)")
                    if let message = session.integrityMessage {
                        Text(message).font(.footnote).foregroundStyle(.red)
                    }
                }
                Section("Credits") {
                    Text("Layout data: QUL IndoPak 16-line Taj Company (CC BY 4.0). Script and font: Ayman Siddiqui / QuranWBW, Sadaqa-e-Jaria. See docs/DATA_SOURCES.md.")
                        .font(.footnote)
                }
            }
            .navigationTitle("Settings")
        }
    }

    @ViewBuilder
    private var fontStatusRow: some View {
        switch session.fontStatus {
        case .registered(let name):
            Text("Registered font: \(name)")
        case .missingLicensedFont:
            Text("Licensed IndoPak Nastaleeq font is not in the app bundle.")
                .foregroundStyle(.orange)
        case .registrationFailed(let message):
            Text("Font registration failed: \(message)")
                .foregroundStyle(.red)
        }
    }
}
