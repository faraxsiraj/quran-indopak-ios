import SwiftUI
import QuranCore

struct RootView: View {
    @EnvironmentObject private var session: ReaderSession

    var body: some View {
        TabView {
            MushafReaderView()
                .tabItem { Label("Mushaf", systemImage: "book") }
            IndexNavigationView()
                .tabItem { Label("Index", systemImage: "list.bullet") }
            TajweedLegendView()
                .tabItem { Label("Tajweed", systemImage: "paintpalette") }
            TypographyHarnessView()
                .tabItem { Label("Harness", systemImage: "textformat") }
            ReadingSettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
