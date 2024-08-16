import SwiftUI

@main
struct _LOCASApp: App {
    @StateObject private var appState = AppState()
    @AppStorage("isShown") var isShown: Bool = false
    @State static var isSignedIn = false
    var body: some Scene {
        WindowGroup {
            if appState.isSignedIn {
                MainView()  
                    .environmentObject(appState)
            } else {
                SplashScreenView()
                    .environmentObject(appState)
            }
        }
    }
}


