import Foundation

/// Loads line data from bundled L_train.json (when present) or returns hardcoded L train for MVP.
enum LineDataLoader {
    private static let lTrainStops: [Stop] = [
        Stop(id: "L01", name: "8 Av", latitude: 40.739777, longitude: -73.979602),
        Stop(id: "L02", name: "6 Av", latitude: 40.737335, longitude: -73.996786),
        Stop(id: "L03", name: "14 St-Union Sq", latitude: 40.734673, longitude: -73.990951),
        Stop(id: "L04", name: "3 Av", latitude: 40.732849, longitude: -73.986122),
        Stop(id: "L05", name: "1 Av", latitude: 40.730953, longitude: -73.981628),
        Stop(id: "L06", name: "Bedford Av", latitude: 40.717304, longitude: -73.956872),
        Stop(id: "L07", name: "Lorimer St", latitude: 40.714063, longitude: -73.950275),
        Stop(id: "L08", name: "Graham Av", latitude: 40.714565, longitude: -73.944052),
        Stop(id: "L09", name: "Grand St", latitude: 40.711926, longitude: -73.940695),
        Stop(id: "L10", name: "Montrose Av", latitude: 40.707739, longitude: -73.939857),
        Stop(id: "L11", name: "Morgan Av", latitude: 40.706152, longitude: -73.933147),
        Stop(id: "L12", name: "Jefferson St", latitude: 40.706607, longitude: -73.922913),
        Stop(id: "L13", name: "DeKalb Av", latitude: 40.703811, longitude: -73.918425),
        Stop(id: "L14", name: "Myrtle-Wyckoff Avs", latitude: 40.699814, longitude: -73.911586),
        Stop(id: "L15", name: "Halsey St", latitude: 40.695602, longitude: -73.904087),
        Stop(id: "L16", name: "Wilson Av", latitude: 40.688764, longitude: -73.904007),
        Stop(id: "L17", name: "Bushwick Av-Aberdeen St", latitude: 40.682829, longitude: -73.905249),
        Stop(id: "L18", name: "Broadway Junction", latitude: 40.678856, longitude: -73.90324),
        Stop(id: "L19", name: "Atlantic Av", latitude: 40.675345, longitude: -73.903097),
        Stop(id: "L20", name: "Sutter Av", latitude: 40.669367, longitude: -73.902985),
        Stop(id: "L21", name: "Livonia Av", latitude: 40.664038, longitude: -73.900571),
        Stop(id: "L22", name: "New Lots Av", latitude: 40.658733, longitude: -73.899232),
        Stop(id: "L23", name: "East 105 St", latitude: 40.650219, longitude: -73.899485),
        Stop(id: "L24", name: "Canarsie-Rockaway Pkwy", latitude: 40.646654, longitude: -73.90185),
    ]

    /// 8 Av → Canarsie
    private static let directionTowardCanarsie = lTrainStops
    /// Canarsie → 8 Av
    private static let directionToward8Av = lTrainStops.reversed()

    static var lTrain: Line {
        Line(
            id: "L",
            name: "14 St-Canarsie Local",
            shortName: "L",
            stopsDirectionA: Array(directionTowardCanarsie),
            stopsDirectionB: Array(directionToward8Av)
        )
    }

    /// Load L train from bundle L_train.json if present; otherwise return hardcoded L.
    static func loadLTrain() -> Line {
        guard let url = Bundle.main.url(forResource: "L_train", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode(LineDataFile.self, from: data) else {
            return lTrain
        }
        return decoded.toLine()
    }
}

/// Format expected from L_train.json (shared data contract).
private struct LineDataFile: Codable {
    let stops: [Stop]
    let direction_8av: [String]?
    let direction_canarsie: [String]?

    func toLine() -> Line {
        let byId = Dictionary(uniqueKeysWithValues: stops.map { ($0.id, $0) })
        let orderA = (direction_canarsie ?? direction_8av ?? []).compactMap { byId[$0] }
        let orderB = (direction_8av ?? direction_canarsie ?? []).compactMap { byId[$0] }
        return Line(
            id: "L",
            name: "14 St-Canarsie Local",
            shortName: "L",
            stopsDirectionA: orderA.isEmpty ? stops : orderA,
            stopsDirectionB: orderB.isEmpty ? stops.reversed() : orderB
        )
    }
}
