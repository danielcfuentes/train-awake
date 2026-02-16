import Foundation
import CoreLocation

/// State for the Monitoring screen. Runs proximity logic on each location update and exposes isOneStopAway for Agent 4.
final class MonitoringState: ObservableObject {
    @Published private(set) var proximityState: ProximityState = .unknown
    /// True when user is one stop before destination (Agent 4 observes this to trigger sound + notification).
    @Published private(set) var isOneStopAway: Bool = false

    private let locationService: LocationService
    private let destination: Stop
    private let orderedStops: [Stop]

    init(locationService: LocationService, destination: Stop, orderedStops: [Stop]) {
        self.locationService = locationService
        self.destination = destination
        self.orderedStops = orderedStops
        locationService.onLocationUpdate = { [weak self] location in
            self?.evaluateProximity(with: location)
        }
    }

    func startMonitoring() {
        locationService.startUpdatingLocation()
        if let loc = locationService.currentLocation {
            evaluateProximity(with: loc)
        } else {
            proximityState = .noLocation
        }
    }

    func stopMonitoring() {
        locationService.stopUpdatingLocation()
        proximityState = .unknown
        isOneStopAway = false
    }

    private func evaluateProximity(with location: CLLocation) {
        let state = StopProximityService.evaluate(
            userLocation: location,
            destination: destination,
            orderedStops: orderedStops
        )
        proximityState = state
        switch state {
        case .oneStopAway:
            isOneStopAway = true
        default:
            isOneStopAway = false
        }
    }
}
