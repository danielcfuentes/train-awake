import Foundation

/// Fetches transit directions from Google Directions API and returns an ordered list of stops
/// for use with TripMonitor.startMonitoring(orderedStops:destinationStopId:).
/// See docs/google-maps-integration.md.
final class GoogleDirectionsService {

    private let apiKey: String
    private let session: URLSession

    init(apiKey: String, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }

    /// Origin as "lat,lng" (no space). Destination as address or place name.
    /// Returns ordered stops for the first transit route; destination = last stop.
    func fetchTransitStops(
        originLat: Double,
        originLon: Double,
        destination: String
    ) async throws -> (orderedStops: [Stop], destinationStopId: String) {
        let origin = "\(originLat),\(originLon)"
        var components = URLComponents(string: "https://maps.googleapis.com/maps/api/directions/json")!
        components.queryItems = [
            URLQueryItem(name: "origin", value: origin),
            URLQueryItem(name: "destination", value: destination),
            URLQueryItem(name: "mode", value: "transit"),
            URLQueryItem(name: "key", value: apiKey),
        ]
        guard let url = components.url else { throw GoogleDirectionsError.badURL }
        let (data, _) = try await session.data(from: url)
        let response = try JSONDecoder().decode(DirectionsResponse.self, from: data)
        guard response.status == "OK",
              let route = response.routes.first,
              let leg = route.legs.first else {
            if response.status == "ZERO_RESULTS" {
                throw GoogleDirectionsError.noTransitRoute
            }
            throw GoogleDirectionsError.apiError(status: response.status, errorMessage: response.errorMessage)
        }
        let stops = parseStops(from: leg.steps)
        guard let last = stops.last else { throw GoogleDirectionsError.noStopsInRoute }
        return (stops, last.id)
    }

    private func parseStops(from steps: [DirectionsStep]) -> [Stop] {
        var ordered: [Stop] = []
        var seq = 0
        for step in steps {
            guard step.travelMode == "TRANSIT",
                  let details = step.transitDetails else { continue }
            let dep = details.departureStop
            let arr = details.arrivalStop
            let depId = stopId(name: dep.name, lat: dep.location.lat, lon: dep.location.lng)
            let arrId = stopId(name: arr.name, lat: arr.location.lat, lon: arr.location.lng)
            // Dedupe: if same as previous stop, skip
            if ordered.last?.id != depId {
                ordered.append(Stop(id: depId, name: dep.name, lat: dep.location.lat, lon: dep.location.lng, sequence: seq))
                seq += 1
            }
            if ordered.last?.id != arrId {
                ordered.append(Stop(id: arrId, name: arr.name, lat: arr.location.lat, lon: arr.location.lng, sequence: seq))
                seq += 1
            }
        }
        return ordered
    }

    private func stopId(name: String, lat: Double, lon: Double) -> String {
        "\(name)_\(lat)_\(lon)".addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? "\(lat)_\(lon)"
    }
}

// MARK: - Directions API response (minimal structs)

private struct DirectionsResponse: Codable {
    let status: String
    let routes: [DirectionsRoute]?
    let errorMessage: String?
    enum CodingKeys: String, CodingKey {
        case status, routes
        case errorMessage = "error_message"
    }
}

private struct DirectionsRoute: Codable {
    let legs: [DirectionsLeg]
}

private struct DirectionsLeg: Codable {
    let steps: [DirectionsStep]
}

private struct DirectionsStep: Codable {
    let travelMode: String?
    let transitDetails: TransitDetails?
    enum CodingKeys: String, CodingKey {
        case travelMode = "travel_mode"
        case transitDetails = "transit_details"
    }
}

private struct TransitDetails: Codable {
    let departureStop: TransitStop
    let arrivalStop: TransitStop
    enum CodingKeys: String, CodingKey {
        case departureStop = "departure_stop"
        case arrivalStop = "arrival_stop"
    }
}

private struct TransitStop: Codable {
    let name: String
    let location: LatLng
}

private struct LatLng: Codable {
    let lat: Double
    let lng: Double
}

enum GoogleDirectionsError: LocalizedError {
    case badURL
    case noTransitRoute
    case noStopsInRoute
    case apiError(status: String, errorMessage: String?)

    var errorDescription: String? {
        switch self {
        case .badURL: return "Invalid Directions API URL"
        case .noTransitRoute: return "No transit route found for this origin and destination"
        case .noStopsInRoute: return "Route contained no transit stops"
        case .apiError(let status, let msg): return "Directions API: \(status)\(msg.map { " — \($0)" } ?? "")"
        }
    }
}
