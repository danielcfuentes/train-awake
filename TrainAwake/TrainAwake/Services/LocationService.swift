import Foundation
import CoreLocation
import Combine

/// Provides current location and "stops away" for the active alarm.
/// Agent 3 will implement real Core Location and publish real values.
protocol LocationServiceProtocol: AnyObject {
    var stopsAway: Int { get }
    var stopsAwayPublisher: AnyPublisher<Int, Never> { get }
    func startMonitoring(destination: Stop, line: Line)
    func stopMonitoring()
}

final class LocationService: NSObject, LocationServiceProtocol {
    static let shared = LocationService()

    /// Stub: Agent 3 will replace with real location-based value.
    private let stopsAwaySubject = CurrentValueSubject<Int, Never>(3)
    var stopsAway: Int { stopsAwaySubject.value }
    var stopsAwayPublisher: AnyPublisher<Int, Never> { stopsAwaySubject.eraseToAnyPublisher() }

    private var destination: Stop?
    private var line: Line?

    override private init() {
        super.init()
    }

    func startMonitoring(destination: Stop, line: Line) {
        self.destination = destination
        self.line = line
        // Stub: keep showing 3 stops away. Agent 3 will drive this from CLLocationManager.
        stopsAwaySubject.send(3)
    }

    func stopMonitoring() {
        destination = nil
        line = nil
        stopsAwaySubject.send(0)
    }
}
