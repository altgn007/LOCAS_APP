import SwiftUI

/// Find people (to add as friends) or cafes.
struct SearchView: View {
    private enum Scope: String, CaseIterable { case people = "People", places = "Places" }

    @EnvironmentObject var location: LocationManager
    @State private var scope: Scope = .places
    @State private var query = ""
    @State private var users: [PublicUser] = []
    @State private var venues: [Venue] = []
    @State private var errorMessage: String?
    @State private var selectedVenue: Venue?

    var body: some View {
        VStack(spacing: 12) {
            TextField(scope == .people ? "Search people" : "Search cafes", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .locasField()
            Picker("Search", selection: $scope) {
                ForEach(Scope.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            ErrorText(message: errorMessage)

            List {
                switch scope {
                case .people:
                    if users.isEmpty && !query.isEmpty {
                        Text("No people found.").foregroundStyle(.secondary)
                    }
                    ForEach(users) { user in
                        NavigationLink(value: user) {
                            HStack(spacing: 12) {
                                AvatarView(username: user.username, size: 36)
                                Text(user.username).font(.headline)
                            }
                        }
                    }
                case .places:
                    ForEach(venues) { venue in
                        Button { selectedVenue = venue } label: { VenueRow(venue: venue) }
                            .tint(.primary)
                    }
                }
            }
            .listStyle(.plain)
        }
        .padding(.horizontal, LocasTheme.screenPadding)
        .navigationDestination(for: PublicUser.self) { UserProfileView(user: $0) }
        .sheet(item: $selectedVenue) { venue in
            NavigationStack { VenueDetailView(venueId: venue.id) }
                .presentationDetents([.medium, .large])
        }
        // Re-runs (and cancels the previous run) whenever the text or tab changes.
        .task(id: "\(scope.rawValue)|\(query)") {
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            await search()
        }
    }

    private func search() async {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            switch scope {
            case .people:
                // An empty query would list nobody useful; the API requires one.
                let result = text.isEmpty ? [] : try await NetworkManager.shared.searchUsers(text)
                await MainActor.run { users = result }
            case .places:
                let here = location.location.map { (lat: $0.coordinate.latitude, lng: $0.coordinate.longitude) }
                let result = try await NetworkManager.shared.venues(near: here, query: text)
                await MainActor.run { venues = result }
            }
            await MainActor.run { errorMessage = nil }
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }
}

#Preview {
    NavigationStack { SearchView() }
        .environmentObject(LocationManager.shared)
}
