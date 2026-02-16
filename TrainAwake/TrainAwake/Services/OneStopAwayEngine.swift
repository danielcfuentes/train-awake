import Foundation
import CoreLocation

/// Given current location and destination stop, computes "stops away" and "one stop before".
/// When one stop before, calls AlertService.triggerAlarm(). Agent 3 will implement real logic.
protocol OneStopAwayEngineProtocol: AnyObject {
    func update(location: CLLocation, destination: Stop, line: Line) -> (stopsAway: Int, isOneStopBefore: Bool)
}

final class OneStopAwayEngine: OneStopAwayEngineProtocol {
    static let shared = OneStopAwayEngine()
    weak var alertService: AlertServiceProtocol?

    private init() {}

    /// Stub: Agent 3 will implement distance + stop order logic.
    func update(location: CLLocation, destination: Stop, line: Line) -> (stopsAway: Int, isOneStopBefore: Bool) {
        // Stub: always return 3 stops away, not one stop before.
        let stopsAway = 3
        let isOneStopBefore = false
        if isOneStopBefore {
            alertService?.triggerAlarm()
        }
        return (stopsAway, isOneStopBefore)
    }
}
