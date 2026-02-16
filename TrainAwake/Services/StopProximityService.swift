import Foundation
import CoreLocation

/// Distance (meters) within which we consider the user "at" a stop.
/// ~300m allows for above-ground station approaches; document for Agent 4/5.
private let proximityThresholdMeters: CLLocationDistance = 300

/// Result of proximity evaluation: state for UI and for Agent 4 (isOneStopAway).
enum ProximityState: Equatable {
    case unknown
    case noLocation
    case stopsAway(Int, closestStop: Stop)
    case oneStopAway(closestStop: Stop)
    case atDestination
    case pastDestination
}

/// Computes closest stop, stops-away count, and "one stop away" for a destination and ordered stops.
enum StopProximityService {
    /// Evaluate proximity given user location, destination, and ordered stops (for chosen direction).
    /// - Parameters:
    ///   - userLocation: Current device location.
    ///   - destination: The stop the user wants to get off at.
    ///   - orderedStops: Stops in travel order for the chosen direction (from Agent 1 data).
    /// - Returns: ProximityState for UI and alert logic. `.oneStopAway` when closest stop is immediately before destination.
    static func evaluate(
        userLocation: CLLocation?,
        destination: Stop,
        orderedStops: [Stop]
    ) -> ProximityState {
        guard let location = userLocation else { return .noLocation }
        guard let destinationIndex = orderedStops.firstIndex(where: { $0.id == destination.id }) else {
            return .unknown
        }

        var closest: (stop: Stop, distance: CLLocationDistance, index: Int)?
        for (index, stop) in orderedStops.enumerated() {
            let distance = location.distance(from: stop.location)
            if closest == nil || distance < closest!.distance {
                closest = (stop, distance, index)
            }
        }

        guard let (closestStop, distance, closestIndex) = closest else { return .unknown }

        if closestStop.id == destination.id {
            return distance <= proximityThresholdMeters ? .atDestination : .stopsAway(1, closestStop: closestStop)
        }

        if closestIndex > destinationIndex {
            return .pastDestination
        }

        let stopsAway = destinationIndex - closestIndex
        if stopsAway == 1 && distance <= proximityThresholdMeters {
            return .oneStopAway(closestStop: closestStop)
        }
        return .stopsAway(stopsAway, closestStop: closestStop)
    }

    /// Convenience: extract ordered stops for a direction from Route.
    static func orderedStops(for direction: RouteDirection) -> [Stop] {
        direction.stops
    }
}
