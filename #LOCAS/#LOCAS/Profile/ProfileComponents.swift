import SwiftUI

/// Avatar, username and the three counters shared by both profile screens.
struct ProfileHeader: View {
    let username: String
    let stats: UserStats?

    var body: some View {
        VStack(spacing: 14) {
            AvatarView(username: username, size: 80)
            Text(username).font(.title.bold())
            if let stats {
                HStack {
                    StatView(value: stats.totalCheckIns, label: "Check-ins")
                    StatView(value: stats.distinctVenues, label: "Places")
                    StatView(value: stats.friendCount, label: "Friends")
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct StatView: View {
    let value: Int
    let label: String
    var body: some View {
        VStack(spacing: 2) {
            Text("\(value)").font(.title2.bold())
            Text(label).font(.footnote).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

/// "Most visited": the places the user checks in to most.
struct TopVenuesList: View {
    let venues: [VenueVisitCount]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "Most visited")
            if venues.isEmpty {
                Text("No check-ins yet.").foregroundStyle(.secondary)
            }
            ForEach(Array(venues.enumerated()), id: \.element.venue.id) { index, item in
                HStack {
                    Text("\(index + 1)").font(.headline).frame(width: 24, alignment: .leading)
                    VStack(alignment: .leading) {
                        Text(item.venue.name).font(.headline)
                        Text(item.venue.district).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(item.visits == 1 ? "1 visit" : "\(item.visits) visits")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
            }
        }
    }
}
