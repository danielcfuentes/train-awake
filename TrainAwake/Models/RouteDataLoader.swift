import Foundation

/// Loads L train route data from Data/ (Agent 1 output). Uses bundled JSON if present, else main bundle.
enum RouteDataLoader {
    private static let fileName = "l_train_stops"
    private static let fileExtension = "json"

    /// Load the L route from bundle or from Data/ in the project.
    static func loadLRoute() -> Route? {
        if let url = Bundle.main.url(forResource: fileName, withExtension: fileExtension),
           let data = try? Data(contentsOf: url) {
            return decode(data)
        }
        // Fallback: try Data/ at repo root if running from Xcode with file reference
        if let url = Bundle.main.url(forResource: "Data/\(fileName)", withExtension: fileExtension),
           let data = try? Data(contentsOf: url) {
            return decode(data)
        }
        return nil
    }

    private static func decode(_ data: Data) -> Route? {
        let decoder = JSONDecoder()
        return try? decoder.decode(Route.self, from: data)
    }
}
