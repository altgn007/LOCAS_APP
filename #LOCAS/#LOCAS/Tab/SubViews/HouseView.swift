//
//  HouseView.swift
//  #LOCAS
//
//  Created by Mehmet Ali Atagun on 13.08.2024.
//

import SwiftUI

/// Home: where your friends are right now, then posts from you and your friends.
struct HouseView: View {
    @EnvironmentObject var notifications: NotificationPoller
    @State private var friendsNow: [CheckIn] = []
    @State private var posts: [Post] = []
    @State private var errorMessage: String?
    @State private var loaded = false
    @State private var selectedVenue: VenueSummary?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ErrorText(message: errorMessage)

                SectionTitle(text: "Friends now")
                if friendsNow.isEmpty {
                    Text(loaded ? "No friends are checked in right now." : " ")
                        .foregroundStyle(.secondary)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(friendsNow) { checkIn in
                                Button { selectedVenue = checkIn.venue } label: {
                                    FriendNowCard(checkIn: checkIn)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                ThinDivider()
                SectionTitle(text: "Feed")
                if loaded && posts.isEmpty {
                    EmptyStateView(systemImage: "cup.and.saucer",
                                   text: "Nothing here yet. Add friends or share a post from your cafe.")
                }
                LazyVStack(alignment: .leading, spacing: 16) {
                    ForEach(posts) { post in PostRow(post: post) }
                }
            }
            .padding(LocasTheme.screenPadding)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink { NotificationsView() } label: {
                    Image(systemName: notifications.unreadCount > 0 ? "bell.badge" : "bell")
                        .foregroundStyle(.primary)
                }
                .accessibilityLabel("Notifications, \(notifications.unreadCount) unread")
            }
        }
        .sheet(item: $selectedVenue) { venue in
            NavigationStack { VenueDetailView(venueId: venue.id) }
                .presentationDetents([.medium, .large])
        }
        .task { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        do {
            async let checkIns = NetworkManager.shared.friendsCheckedIn()
            async let feed = NetworkManager.shared.feed()
            let (loadedCheckIns, loadedPosts) = try await (checkIns, feed)
            await MainActor.run {
                friendsNow = loadedCheckIns
                posts = loadedPosts
                errorMessage = nil
                loaded = true
            }
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }
}

private struct FriendNowCard: View {
    let checkIn: CheckIn
    var body: some View {
        VStack(spacing: 6) {
            AvatarView(username: checkIn.user.username, size: 48)
            Text(checkIn.user.username).font(.subheadline.bold()).lineLimit(1)
            Text(checkIn.venue.name).font(.caption).foregroundStyle(.secondary).lineLimit(1)
        }
        .frame(width: 96)
        .padding(.vertical, 10)
        .background(LocasTheme.fieldBackground.opacity(0.5), in: .rect(cornerRadius: LocasTheme.cornerRadius))
    }
}

#Preview {
    NavigationStack { HouseView() }
        .environmentObject(NotificationPoller.shared)
}
