import SwiftUI

/// One cafe: how crowded it is, which friends are there, check in/out and posts.
struct VenueDetailView: View {
    let venueId: Int
    @State private var venue: VenueDetail?
    @State private var posts: [Post] = []
    @State private var errorMessage: String?
    @State private var isWorking = false

    var body: some View {
        ScrollView {
            if let venue {
                VStack(alignment: .leading, spacing: 20) {
                    header(venue)
                    if venue.checkedIn {
                        OutlineButton(title: "Check out") { toggleCheckIn(venue) }
                            .disabled(isWorking)
                    } else {
                        SignButton(title: "Check in") { toggleCheckIn(venue) }
                            .disabled(isWorking)
                    }
                    ErrorText(message: errorMessage)

                    SectionTitle(text: "Friends here")
                    if venue.friendsHere.isEmpty {
                        Text("None of your friends are here right now.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(venue.friendsHere) { checkIn in
                            NavigationLink(value: checkIn.user) {
                                HStack(spacing: 12) {
                                    AvatarView(username: checkIn.user.username, size: 32)
                                    Text(checkIn.user.username).font(.headline)
                                    Spacer()
                                    Text(checkIn.createdAt.relative)
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .tint(.primary)
                        }
                    }

                    ThinDivider()
                    SectionTitle(text: "Posts")
                    if posts.isEmpty {
                        EmptyStateView(systemImage: "camera", text: "No posts from here yet.")
                    } else {
                        ForEach(posts) { post in PostRow(post: post) }
                    }
                }
                .padding(LocasTheme.screenPadding)
            } else if let errorMessage {
                ErrorText(message: errorMessage).padding()
            } else {
                ProgressView().padding(.top, 60)
            }
        }
        .navigationTitle(venue?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: PublicUser.self) { UserProfileView(user: $0) }
        .task { await load() }
        .refreshable { await load() }
    }

    private func header(_ venue: VenueDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(venue.name).font(.title.bold())
            Text("\(venue.category) · \(venue.address), \(venue.district)")
                .foregroundStyle(.secondary)
            HStack {
                CrowdMeter(level: venue.crowdLevel)
                Spacer()
                Text("\(venue.activeCheckIns) of \(venue.capacity) here")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.top, 4)
        }
    }

    private func load() async {
        do {
            async let detail = NetworkManager.shared.venue(venueId)
            async let venuePosts = NetworkManager.shared.posts(venueId: venueId)
            let (loadedVenue, loadedPosts) = try await (detail, venuePosts)
            await MainActor.run {
                venue = loadedVenue
                posts = loadedPosts
                errorMessage = nil
            }
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }

    private func toggleCheckIn(_ venue: VenueDetail) {
        isWorking = true
        Task { @MainActor in
            defer { isWorking = false }
            do {
                if venue.checkedIn {
                    try await NetworkManager.shared.checkOut(venueId: venue.id)
                } else {
                    try await NetworkManager.shared.checkIn(venueId: venue.id)
                }
                await load()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
