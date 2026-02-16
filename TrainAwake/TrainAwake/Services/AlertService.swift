import Foundation
import Combine

/// Triggers alarm (sound, haptics, notification). Agent 4 will implement real sound/haptics/notification.
protocol AlertServiceProtocol: AnyObject {
    var isAlarmRinging: Bool { get }
    var isAlarmRingingPublisher: AnyPublisher<Bool, Never> { get }
    func triggerAlarm()
    func dismiss()
    func snooze(seconds: Int)
}

final class AlertService: AlertServiceProtocol {
    static let shared = AlertService()

    private let isAlarmRingingSubject = CurrentValueSubject<Bool, Never>(false)
    var isAlarmRinging: Bool { isAlarmRingingSubject.value }
    var isAlarmRingingPublisher: AnyPublisher<Bool, Never> { isAlarmRingingSubject.eraseToAnyPublisher() }

    private init() {}

    /// Stub: Agent 4 will add sound + haptics + local notification.
    func triggerAlarm() {
        isAlarmRingingSubject.send(true)
        print("[AlertService] triggerAlarm() — stub; Agent 4 will add sound/haptics/notification.")
    }

    func dismiss() {
        isAlarmRingingSubject.send(false)
    }

    /// Stub: Agent 4 may reschedule triggerAlarm() after delay.
    func snooze(seconds: Int) {
        isAlarmRingingSubject.send(false)
        print("[AlertService] snooze(\(seconds)s) — stub.")
    }
}
