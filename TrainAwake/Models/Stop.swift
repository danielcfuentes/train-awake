import Foundation

/// Single transit stop — matches docs/CONTRACT.md and stops_l.json / Google Directions.
struct Stop: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let lat: Double
    let lon: Double
    let sequence: Int
}

/// L train data: two ordered arrays, one per direction (from stops_l.json).
struct LTrainData: Codable {
    let directions: [[Stop]]
}
