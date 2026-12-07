import SwiftUI

/// In-app list of friend requests, friends' check-ins and comments.
struct NotificationsView: View {
    @EnvironmentObject var poller: NotificationPoller
    @State private var items: [AppNotification] = []
    @State private var errorMessage: String?
    @State private var loaded = false

    var body: some View {
        VStack(spacing: 0) {
            ErrorText(message: errorMessage)
            List {
                if loaded && items.isEmpty {
                    EmptyStateView(systemImage: "bell", text: "No notifications yet.")
                        .listRowSeparator(.hidden)
                }
                ForEach(items) { item in
                    HStack(alignment: .top, spacing: 12) {
                        AvatarView(username: item.actor.username, size: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.text).font(item.read ? .body : .body.bold())
                            Text(item.createdAt.relative).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: icon(for: item.type)).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .refreshable { await load() }
    }

    private func icon(for type: String) -> String {
        switch type {
        case "friend_request": "person.badge.plus"
        case "friend_accepted": "person.2"
        case "friend_check_in": "mappin.and.ellipse"
        case "comment": "bubble.right"
        default: "bell"
        }
    }

    private func load() async {
        do {
            let result = try await NetworkManager.shared.notifications()
            await MainActor.run {
                items = result
                loaded = true
                errorMessage = nil
            }
            // Opening the list counts as reading it; the bold rows stay bold until the next visit.
            await poller.markAllRead()
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }
}
