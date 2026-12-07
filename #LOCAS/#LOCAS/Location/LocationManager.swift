import CoreLocation
import UIKit

/// Current location for the map and "nearest first" lists, plus automatic
/// check-ins: the nearest venues are registered as geofences, and entering or
/// leaving one checks the user in or out, even when the app is not running.
///
/// iOS can relaunch the app in the background for a geofence event, so this
/// object is created in AppDelegate at launch (not lazily by a view).
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = LocationManager()

    @Published private(set) var authorization: CLAuthorizationStatus
    @Published private(set) var location: CLLocation?
    @Published private(set) var autoCheckIn: Bool

    /// Roughly a cafe plus its doorway; iOS needs ~100 m to trigger reliably.
    static let geofenceRadius: CLLocationDistance = 100
    /// iOS lets one app monitor at most 20 regions.
    private static let maxGeofences = 20
    private static let autoCheckInKey = "autoCheckIn"
    private static let regionPrefix = "venue-"

    private let manager = CLLocationManager()

    private override init() {
        authorization = manager.authorizationStatus
        autoCheckIn = UserDefaults.standard.bool(forKey: Self.autoCheckInKey)
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    var hasLocationAccess: Bool {
        authorization == .authorizedWhenInUse || authorization == .authorizedAlways
    }

    /// Asks for "While Using" and fetches one fix.
    func requestLocation() {
        if authorization == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else if hasLocationAccess {
            manager.requestLocation()
        }
    }

    /// Geofences fire in the background only with "Always" permission.
    func setAutoCheckIn(_ enabled: Bool) {
        autoCheckIn = enabled
        UserDefaults.standard.set(enabled, forKey: Self.autoCheckInKey)
        if enabled {
            manager.requestAlwaysAuthorization()
        } else {
            stopAllGeofences()
        }
    }

    /// Monitors the venues nearest to the user (iOS caps this at 20 regions).
    func updateGeofences(for venues: [Venue]) {
        guard autoCheckIn,
              CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) else { return }
        let nearest: [Venue]
        if let location {
            nearest = venues.sorted {
                location.distance(from: CLLocation(latitude: $0.latitude, longitude: $0.longitude))
                    < location.distance(from: CLLocation(latitude: $1.latitude, longitude: $1.longitude))
            }
        } else {
            nearest = venues
        }
        stopAllGeofences()
        for venue in nearest.prefix(Self.maxGeofences) {
            let region = CLCircularRegion(center: venue.coordinate,
                                          radius: Self.geofenceRadius,
                                          identifier: "\(Self.regionPrefix)\(venue.id)")
            region.notifyOnEntry = true
            region.notifyOnExit = true
            manager.startMonitoring(for: region)
        }
    }

    func stopAllGeofences() {
        for region in manager.monitoredRegions where region.identifier.hasPrefix(Self.regionPrefix) {
            manager.stopMonitoring(for: region)
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        if hasLocationAccess { manager.requestLocation() }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        location = locations.last
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // A missing fix is not fatal: lists fall back to alphabetical order.
    }

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        handleGeofence(region, entered: true)
    }

    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        handleGeofence(region, entered: false)
    }

    func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?,
                         withError error: Error) {}

    private func handleGeofence(_ region: CLRegion, entered: Bool) {
        guard autoCheckIn,
              NetworkManager.shared.accessToken != nil,
              region.identifier.hasPrefix(Self.regionPrefix),
              let venueId = Int(region.identifier.dropFirst(Self.regionPrefix.count)) else { return }

        // A background wake-up gets a few seconds; ask iOS for time to finish the request.
        let app = UIApplication.shared
        var taskId = UIBackgroundTaskIdentifier.invalid
        taskId = app.beginBackgroundTask(withName: "geofence") {
            app.endBackgroundTask(taskId)
        }
        Task {
            if entered {
                try? await NetworkManager.shared.checkIn(venueId: venueId, source: .geofence)
            } else {
                try? await NetworkManager.shared.checkOut(venueId: venueId)
            }
            // Use the wake-up to deliver friends' news as local notifications too.
            await NotificationPoller.shared.poll()
            await MainActor.run { app.endBackgroundTask(taskId) }
        }
    }
}
