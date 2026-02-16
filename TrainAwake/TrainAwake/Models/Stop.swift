import Foundation
import CoreLocation

/// A transit stop (station). Used by LinePicker, StopPicker, and OneStopAwayEngine.
struct Stop: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    /// Decode from shared JSON format (id, name, latitude, longitude).
    enum CodingKeys: String, CodingKey {
        case id, name, latitude, longitude
    }
}
