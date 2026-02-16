import Foundation

/// A transit line (e.g. L train). Holds display info and ordered stops per direction for OneStopAwayEngine.
struct Line: Identifiable {
    let id: String
    let name: String
    let shortName: String
    /// Stops in order for direction A → B (e.g. 8th Ave toward Canarsie).
    let stopsDirectionA: [Stop]
    /// Stops in order for direction B → A (e.g. Canarsie toward 8th Ave).
    let stopsDirectionB: [Stop]

    /// All unique stops on the line (for picker). Order not guaranteed.
    var allStops: [Stop] {
        var seen = Set<String>()
        var result: [Stop] = []
        for s in stopsDirectionA + stopsDirectionB where seen.insert(s.id).inserted {
            result.append(s)
        }
        return result.sorted { $0.name < $1.name }
    }
}
