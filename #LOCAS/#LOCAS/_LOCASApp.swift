import SwiftUI

@main
struct _LOCASApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.showWelcome {
                    SignInWelcomeView()
                } else if appState.isSignedIn {
                    MainView()
                } else {
                    SplashScreenView()
                }
            }
            .environmentObject(appState)
            // The design is black-on-white; in dark mode `.primary` turned
            // labels and buttons white on the forced white backgrounds.
            .preferredColorScheme(.light)
        }
    }
}
