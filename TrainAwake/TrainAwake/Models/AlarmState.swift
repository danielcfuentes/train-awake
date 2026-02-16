import Foundation

/// App state for the active alarm flow. Used by ActiveAlarmView and services.
enum AlarmState: Equatable {
    case idle
    case monitoring(destination: Stop, line: Line, stopsAway: Int)
    case alarmRinging(destination: Stop)
    case snoozing(until: Date, destination: Stop)
}
