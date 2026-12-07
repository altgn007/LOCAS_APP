import Foundation
import UserNotifications

/// Turns backend notifications into iOS local notifications.
///
/// Real push (APNs) needs a paid Apple Developer account, so the app polls
/// instead: every 30 s while open, and whenever a geofence wakes it up.
final class NotificationPoller: ObservableObject {
    static let shared = NotificationPoller()

    @Published private(set) var unreadCount = 0

    private static let lastSeenKey = "lastNotificationId"
    private static let interval: Duration = .seconds(30)
    private var loop: Task<Void, Never>?

    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func start() {
        guard loop == nil else { return }
        loop = Task { [weak self] in
            while !Task.isCancelled {
                await self?.poll()
                try? await Task.sleep(for: Self.interval)
            }
        }
    }

    func stop() {
        loop?.cancel()
        loop = nil
    }

    /// Call on sign-out so the next account starts fresh.
    func reset() {
        stop()
        UserDefaults.standard.removeObject(forKey: Self.lastSeenKey)
        Task { await MainActor.run { self.unreadCount = 0 } }
    }

    func poll() async {
        guard NetworkManager.shared.accessToken != nil else { return }
        let lastSeen = UserDefaults.standard.integer(forKey: Self.lastSeenKey)
        do {
            let items = try await NetworkManager.shared.notifications(afterId: lastSeen > 0 ? lastSeen : nil)
            if let newest = items.map(\.id).max() {
                // First run after sign-in: remember where we are, but do not
                // replay old notifications as banners.
                if lastSeen > 0 {
                    for item in items.reversed() where !item.read { show(item) }
                }
                UserDefaults.standard.set(newest, forKey: Self.lastSeenKey)
            }
            let count = try await NetworkManager.shared.unreadNotificationCount()
            await MainActor.run { self.unreadCount = count }
        } catch {
            // Offline or signed out: try again on the next tick.
        }
    }

    func markAllRead() async {
        try? await NetworkManager.shared.markAllNotificationsRead()
        await MainActor.run { self.unreadCount = 0 }
    }

    private func show(_ item: AppNotification) {
        let content = UNMutableNotificationContent()
        content.title = "#LOCAS"
        content.body = item.text
        content.sound = .default
        let request = UNNotificationRequest(identifier: "locas-\(item.id)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
