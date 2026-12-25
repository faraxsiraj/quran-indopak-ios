import SwiftUI
import QuranCore

@main
struct QuranIndoPakApp: App {
    @StateObject private var session = ReaderSession()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
        }
    }
}
