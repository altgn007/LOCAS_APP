import MapKit
import SwiftUI

/// Map of nearby cafes with their crowdedness, plus a nearest-first list.
struct LocationView: View {
    @EnvironmentObject var location: LocationManager
    @State private var venues: [Venue] = []
    @State private var camera: MapCameraPosition = .region(Self.istanbul)
    @State private var selected: Venue?
    @State private var errorMessage: String?
    @State private var showList = false

    /// The seeded venues are in central Istanbul.
    private static let istanbul = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 41.03, longitude: 28.99),
        span: MKCoordinateSpan(latitudeDelta: 0.09, longitudeDelta: 0.09))

    var body: some View {
        VStack(spacing: 0) {
            Picker("View", selection: $showList) {
                Text("Map").tag(false)
                Text("List").tag(true)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, LocasTheme.screenPadding)
            .padding(.bottom, 8)

            ErrorText(message: errorMessage)

            if showList {
                List(venues) { venue in
                    Button { selected = venue } label: { VenueRow(venue: venue) }
                        .tint(.primary)
                }
                .listStyle(.plain)
                .refreshable { await load() }
            } else {
                Map(position: $camera) {
                    UserAnnotation()
                    ForEach(venues) { venue in
                        Annotation(venue.name, coordinate: venue.coordinate) {
                            Button { selected = venue } label: { VenuePin(venue: venue) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                }
            }

            AutoCheckInBar()
        }
        .sheet(item: $selected, onDismiss: { Task { await load() } }) { venue in
            NavigationStack { VenueDetailView(venueId: venue.id) }
                .presentationDetents([.medium, .large])
        }
        .task {
            location.requestLocation()
            await load()
        }
        .onChange(of: location.location == nil) { _, _ in
            Task { await load() }
        }
    }

    private func load() async {
        let here = location.location.map { (lat: $0.coordinate.latitude, lng: $0.coordinate.longitude) }
        do {
            let result = try await NetworkManager.shared.venues(near: here)
            await MainActor.run {
                venues = result
                errorMessage = nil
            }
            location.updateGeofences(for: result)
        } catch {
            await MainActor.run { errorMessage = error.localizedDescription }
        }
    }
}

/// Black square marker with the crowd bars, matching the near-square corners of the design.
private struct VenuePin: View {
    let venue: Venue
    var body: some View {
        VStack(spacing: 2) {
            CrowdMeter(level: venue.crowdLevel, showLabel: false)
                .padding(6)
                .background(.white, in: .rect(cornerRadius: LocasTheme.cornerRadius))
                .overlay(Rectangle().stroke(Color.primary, lineWidth: 1.5))
            Image(systemName: "mappin")
                .font(.headline)
                .foregroundStyle(.primary)
        }
        .accessibilityLabel("\(venue.name), \(venue.crowdLevel.label)")
    }
}

struct VenueRow: View {
    let venue: Venue
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(venue.name).font(.headline)
                Text("\(venue.category) · \(venue.district)")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                CrowdMeter(level: venue.crowdLevel)
                if let distance = venue.distanceMeters {
                    Text(distance.distanceText).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

/// Toggle for geofence check-ins, shown under the map.
private struct AutoCheckInBar: View {
    @EnvironmentObject var location: LocationManager
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: Binding(get: { location.autoCheckIn },
                                 set: { location.setAutoCheckIn($0) })) {
                Text("Automatic check-in").font(.headline)
            }
            .tint(.primary)
            if location.autoCheckIn && location.authorization != .authorizedAlways {
                Text("Allow location access \"Always\" in Settings so check-ins work in the background.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .padding(LocasTheme.screenPadding)
    }
}

#Preview {
    NavigationStack { LocationView() }
        .environmentObject(LocationManager.shared)
}
