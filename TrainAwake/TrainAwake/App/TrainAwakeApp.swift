import SwiftUI

@main
struct TrainAwakeApp: App {
    init() {
        // Wire OneStopAwayEngine → AlertService for Agent 3/4.
        OneStopAwayEngine.shared.alertService = AlertService.shared
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
