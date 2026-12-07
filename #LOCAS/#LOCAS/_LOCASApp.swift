import SwiftUI
import UserNotifications

/// Creates the location manager at launch: iOS may start the app in the
/// background just to deliver a geofence event, before any view exists.
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        _ = LocationManager.shared
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    /// Show banners even while the app is open.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}

@main
struct _LOCASApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var appState = AppState()
    @StateObject private var location = LocationManager.shared
    @StateObject private var notifications = NotificationPoller.shared
    @Environment(\.scenePhase) private var scenePhase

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
            .environmentObject(location)
            .environmentObject(notifications)
            // The design is black-on-white; in dark mode `.primary` turned
            // labels and buttons white on the forced white backgrounds.
            .preferredColorScheme(.light)
        }
        .onChange(of: scenePhase) { _, phase in
            updatePolling(active: phase == .active)
        }
        .onChange(of: appState.isSignedIn) { _, signedIn in
            if signedIn {
                notifications.requestPermission()
            } else {
                notifications.reset()
                location.stopAllGeofences()
            }
            updatePolling(active: scenePhase == .active)
        }
    }

    private func updatePolling(active: Bool) {
        if active && appState.isSignedIn {
            notifications.start()
        } else {
            notifications.stop()
        }
    }
}
