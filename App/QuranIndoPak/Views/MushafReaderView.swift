import SwiftUI
import QuranCore

struct MushafReaderView: View {
    @EnvironmentObject private var session: ReaderSession

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                modeSwitcher
                Divider()
                Group {
                    switch session.settings.readingMode {
                    case .unicodeText:
                        unicodePager
                    case .pageImage:
                        pageImagePager
                    }
                }
            }
            .navigationTitle("Page \(session.currentPage) / \(session.layoutSpec.pageCount)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var modeSwitcher: some View {
        Picker("Mode", selection: $session.settings.readingMode) {
            ForEach(ReadingMode.allCases) { mode in
                Text(mode.displayName).tag(mode)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private var unicodePager: some View {
        switch session.availability {
        case .awaitingManualQULFetch:
            TextModeEmptyState()
        case .integrityFailed:
            IntegrityFailureView(message: session.integrityMessage)
        case .verifiedBundlePresent:
            MushafPager { page in
                MushafTextPageView(pageNumber: page)
            }
        }
    }

    @ViewBuilder
    private var pageImagePager: some View {
        if session.pageImageProvider.isConfigured {
            MushafPager { page in
                PageImageView(pageNumber: page)
            }
        } else {
            PageImageEmptyState()
        }
    }
}

struct MushafPager<Content: View>: View {
    @EnvironmentObject private var session: ReaderSession
    @ViewBuilder var content: (Int) -> Content

    var body: some View {
        TabView(selection: $session.currentPage) {
            ForEach(1...session.layoutSpec.pageCount, id: \.self) { page in
                content(page)
                    .tag(page)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        // Mushaf pages advance toward the left. RTL layout keeps page 1 on the
        // trailing edge, matching a printed IndoPak copy.
        .environment(\.layoutDirection, .rightToLeft)
        .overlay(alignment: .bottom) {
            HStack {
                Button("Previous") {
                    session.currentPage = session.clampPage(session.currentPage - 1)
                }
                .disabled(session.currentPage <= 1)
                Spacer()
                Text("\(session.currentPage)")
                    .font(.headline.monospacedDigit())
                Spacer()
                Button("Next") {
                    session.currentPage = session.clampPage(session.currentPage + 1)
                }
                .disabled(session.currentPage >= session.layoutSpec.pageCount)
            }
            .padding()
            .background(.ultraThinMaterial)
        }
    }
}
