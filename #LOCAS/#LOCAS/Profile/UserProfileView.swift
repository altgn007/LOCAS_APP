import SwiftUI

/// Someone else's profile. Stats and check-in history are visible to friends only.
struct UserProfileView: View {
    let user: PublicUser
    @State private var relationship: Relationship?
    @State private var stats: UserStats?
    @State private var posts: [Post] = []
    @State private var errorMessage: String?
    @State private var isWorking = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ProfileHeader(username: user.username, stats: stats)
                relationshipButton
                ErrorText(message: errorMessage)

                if relationship?.status == .friends || relationship?.status == .me {
                    TopVenuesList(venues: stats?.topVenues ?? [])
                } else if relationship != nil {
                    Text("Add \(user.username) as a friend to see where they hang out.")
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 16) {
                    SectionTitle(text: "Posts")
                    if posts.isEmpty {
                        Text("No posts yet.").foregroundStyle(.secondary)
                    }
                    ForEach(posts) { post in PostRow(post: post) }
                }
            }
            .padding(LocasTheme.screenPadding)
        }
        .navigationTitle(user.username)
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .refreshable { await load() }
    }

    @ViewBuilder
    private var relationshipButton: some View {
        switch relationship?.status {
        case .stranger?:
            SignButton(title: "Add friend") { act { _ = try await NetworkManager.shared.sendFriendRequest(to: user.id) } }
                .disabled(isWorking)
        case .outgoing?:
            OutlineButton(title: "Cancel request") {
                act { if let id = relationship?.requestId { try await NetworkManager.shared.removeFriendRequest(id) } }
            }
            .disabled(isWorking)
        case .incoming?:
            SignButton(title: "Accept request") {
                act { if let id = relationship?.requestId { try await NetworkManager.shared.acceptFriendRequest(id) } }
            }
            .disabled(isWorking)
        case .friends?:
            OutlineButton(title: "Remove friend") { act { try await NetworkManager.shared.unfriend(user.id) } }
                .disabled(isWorking)
        case .me?, nil:
            EmptyView()
        }
    }

    private func load() async {
        do {
            let loadedRelationship = try await NetworkManager.shared.relationship(with: user.id)
            let loadedPosts = try await NetworkManager.shared.posts(authorId: user.id)
            let visible = loadedRelationship.status == .friends || loadedRelationship.status == .me
            // Stats are friends-only on the server (403 otherwise), so only ask when allowed.
            let loadedStats = visible ? (try? await NetworkManager.shared.stats(userId: user.id)) : nil
            await MainActor.run {
                relationship = loadedRelationship
                posts = loadedPosts
                stats = loadedStats
                errorMessage = nil
            }
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }

    private func act(_ operation: @escaping () async throws -> Void) {
        isWorking = true
        Task { @MainActor in
            defer { isWorking = false }
            do {
                try await operation()
                await load()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
