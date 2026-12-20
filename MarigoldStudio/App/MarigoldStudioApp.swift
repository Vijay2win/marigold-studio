import SwiftUI

@main
struct MarigoldStudioApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var speechService = SpeechService()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(appState)
                .environmentObject(speechService)
                .preferredColorScheme(.light)
        }
    }
}
