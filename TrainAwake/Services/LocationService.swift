import Foundation
import CoreLocation

/// Exposes current location and auth status. Start/stop with monitoring flow.
/// Agent 4 may enable background location; this uses "when in use" by default.
final class LocationService: NSObject, @unchecked Sendable {
    private let manager = CLLocationManager()
    private let queue = DispatchQueue(label: "com.trainawake.location")

    /// Current location; nil until first update or if denied.
    private(set) var currentLocation: CLLocation?
    /// Authorization status.
    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    /// Called on each location update. Run proximity logic here.
    var onLocationUpdate: ((CLLocation) -> Void)?
    /// Called when authorization changes.
    var onAuthorizationChange: ((CLAuthorizationStatus) -> Void)?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 50
    }

    /// Request "when in use" permission. Call before starting updates.
    func requestWhenInUseAuthorization() {
        manager.requestWhenInUseAuthorization()
    }

    /// Start location updates. Call when user taps "Start" on monitoring flow.
    func startUpdatingLocation() {
        queue.async { [weak self] in
            self?.manager.startUpdatingLocation()
        }
    }

    /// Stop location updates. Call when user leaves monitoring or taps "Stop".
    func stopUpdatingLocation() {
        queue.async { [weak self] in
            self?.manager.stopUpdatingLocation()
        }
    }
}

extension LocationService: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        queue.async { [weak self] in
            self?.currentLocation = location
            DispatchQueue.main.async {
                self?.onLocationUpdate?(location)
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Log in debug; UI can show "location unavailable" if needed
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async { [weak self] in
            self?.onAuthorizationChange?(manager.authorizationStatus)
        }
    }
}
