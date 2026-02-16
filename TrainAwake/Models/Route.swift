/// Ordered direction on a route (Agent 1 schema).
struct RouteDirection: Codable, Identifiable {
    let id: String
    let name: String
    let stops: [Stop]
}

/// A transit route with directions (Agent 1 schema).
struct Route: Codable {
    let id: String
    let name: String
    let directions: [RouteDirection]
}
