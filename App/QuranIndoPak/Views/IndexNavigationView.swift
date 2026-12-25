import SwiftUI
import QuranCore

struct IndexNavigationView: View {
    @EnvironmentObject private var session: ReaderSession
    @State private var segment = 0

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Index", selection: $segment) {
                    Text("Surah").tag(0)
                    Text("Juz").tag(1)
                    Text("Page").tag(2)
                }
                .pickerStyle(.segmented)
                .padding()

                if segment == 0 {
                    List(SurahCatalog.all) { surah in
                        Button {
                            session.jumpToSurah(surah)
                        } label: {
                            HStack {
                                Text("\(surah.number)")
                                    .font(.headline.monospacedDigit())
                                    .frame(width: 36, alignment: .leading)
                                VStack(alignment: .leading) {
                                    Text(surah.nameSimple)
                                    Text("\(surah.ayahCount) ayahs")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(surah.nameArabic)
                            }
                        }
                    }
                } else if segment == 1 {
                    List(JuzCatalog.all) { juz in
                        Button {
                            session.jumpToJuz(juz)
                        } label: {
                            HStack {
                                Text("Juz \(juz.number)")
                                Spacer()
                                Text("\(juz.firstVerse.description) – \(juz.lastVerse.description)")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } else {
                    pageJump
                }
            }
            .navigationTitle("Index")
        }
    }

    private var pageJump: some View {
        VStack(spacing: 16) {
            Text("Jump to page")
            Stepper(value: $session.currentPage, in: 1...session.layoutSpec.pageCount) {
                Text("Page \(session.currentPage) of \(session.layoutSpec.pageCount)")
            }
            .padding(.horizontal)
            Text("Surah and Juz jumps resolve to a Mushaf page only after the verified layout database is ingested.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding()
            Spacer()
        }
    }
}
