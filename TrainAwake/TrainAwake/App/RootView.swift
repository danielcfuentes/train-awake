import SwiftUI

/// Root: onboarding → line picker → stop picker → active alarm. Holds flow state.
struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var selectedLine: Line?
    @State private var selectedDestination: Stop?
    @State private var showActiveAlarm = false

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            } else if showActiveAlarm, let line = selectedLine, let destination = selectedDestination {
                ActiveAlarmView(destination: destination, line: line) {
                    showActiveAlarm = false
                    selectedDestination = nil
                    selectedLine = nil
                }
            } else if let line = selectedLine {
                StopPickerView(line: line, onSelectDestination: { stop in
                    selectedDestination = stop
                    LocationService.shared.startMonitoring(destination: stop, line: line)
                    showActiveAlarm = true
                }, onBack: {
                    selectedLine = nil
                })
            } else {
                LinePickerView { line in
                    selectedLine = line
                }
            }
        }
    }
}
