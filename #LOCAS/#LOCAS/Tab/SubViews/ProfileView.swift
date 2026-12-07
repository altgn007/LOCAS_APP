import SwiftUI

/// Your own profile: stats, most visited places, friend requests, friends.
struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var stats: UserStats?
    @State private var current: CheckIn?
    @State private var requests = FriendRequests(incoming: [], outgoing: [])
    @State private var friends: [PublicUser] = []
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ProfileHeader(username: appState.currentUser?.username ?? "", stats: stats)
                ErrorText(message: errorMessage)

                if let current {
                    HStack {
                        Image(systemName: "mappin.circle.fill")
                        Text("You are at \(current.venue.name)").font(.headline)
                        Spacer()
                        PillButton(title: "Check out", filled: false) { checkOut() }
                    }
                }

                if !requests.incoming.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionTitle(text: "Friend requests")
                        ForEach(requests.incoming) { request in
                            HStack(spacing: 10) {
                                AvatarView(username: request.from.username, size: 32)
                                Text(request.from.username).font(.headline)
                                Spacer()
                                PillButton(title: "Accept") { respond(request, accept: true) }
                                PillButton(title: "Decline", filled: false) { respond(request, accept: false) }
                            }
                        }
                    }
                }

                TopVenuesList(venues: stats?.topVenues ?? [])

                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(text: "Friends")
                    if friends.isEmpty {
                        Text("Find people in Search and add them as friends.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(friends) { friend in
                        NavigationLink(value: friend) {
                            HStack(spacing: 10) {
                                AvatarView(username: friend.username, size: 32)
                                Text(friend.username).font(.headline)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary)
                            }
                        }
                        .tint(.primary)
                    }
                    if !requests.outgoing.isEmpty {
                        Text("Pending: " + requests.outgoing.map(\.to.username).joined(separator: ", "))
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }

                SignButton(title: "Sign out") { appState.signOut() }
                    .padding(.top, 8)
            }
            .padding(LocasTheme.screenPadding)
        }
        .navigationDestination(for: PublicUser.self) { UserProfileView(user: $0) }
        .task { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        guard let userId = appState.currentUser?.id else { return }
        do {
            async let loadedStats = NetworkManager.shared.stats(userId: userId)
            async let loadedCurrent = NetworkManager.shared.currentCheckIn()
            async let loadedRequests = NetworkManager.shared.friendRequests()
            async let loadedFriends = NetworkManager.shared.friends()
            let result = try await (loadedStats, loadedCurrent, loadedRequests, loadedFriends)
            await MainActor.run {
                stats = result.0
                current = result.1
                requests = result.2
                friends = result.3
                errorMessage = nil
            }
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }

    private func respond(_ request: FriendRequest, accept: Bool) {
        Task { @MainActor in
            do {
                if accept {
                    try await NetworkManager.shared.acceptFriendRequest(request.id)
                } else {
                    try await NetworkManager.shared.removeFriendRequest(request.id)
                }
                await load()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func checkOut() {
        Task { @MainActor in
            do {
                try await NetworkManager.shared.checkOut()
                await load()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

#Preview {
    NavigationStack { ProfileView() }
        .environmentObject(AppState())
}
