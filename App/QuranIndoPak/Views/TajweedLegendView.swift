import SwiftUI
import QuranCore

struct TajweedLegendView: View {
    @EnvironmentObject private var session: ReaderSession
    @State private var selected: TajweedLegendEntry?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("Colour-coded Tajweed", isOn: $session.settings.tajweedEnabled)
                    Text("Highlights stay hidden until a Qari/Hafiz-approved IndoPak annotation set is installed. Derived or Uthmani-offset data is never applied blindly.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("IndoPak colour categories") {
                    ForEach(IndoPakTajweedLegend.entries) { entry in
                        Button {
                            selected = entry
                        } label: {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(Color(TajweedColour.uiColor(for: entry.rule)))
                                    .frame(width: 18, height: 18)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.rule.displayName)
                                    Text(entry.colourName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Tajweed legend")
            .sheet(item: $selected) { entry in
                NavigationStack {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Circle()
                                .fill(Color(TajweedColour.uiColor(for: entry.rule)))
                                .frame(width: 22, height: 22)
                            Text(entry.rule.displayName).font(.title3.weight(.semibold))
                        }
                        Text(entry.notes)
                        Text("Pending qualified Hafiz/Qari review before release colouring.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding()
                    .navigationTitle(entry.colourName)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") { selected = nil }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
}
