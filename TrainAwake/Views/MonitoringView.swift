import SwiftUI

/// Monitoring screen: shows live "X stops away" / "Next stop is your stop!" and exposes isOneStopAway for Agent 4.
struct MonitoringView: View {
    @ObservedObject var state: MonitoringState
    let destinationName: String
    var onStop: (() -> Void)?

    var body: some View {
        VStack(spacing: 24) {
            Text("Destination: \(destinationName)")
                .font(.headline)

            statusView
                .padding()

            Button("Stop monitoring") {
                state.stopMonitoring()
                onStop?()
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .onAppear {
            state.startMonitoring()
        }
        .onDisappear {
            state.stopMonitoring()
        }
    }

    @ViewBuilder
    private var statusView: some View {
        switch state.proximityState {
        case .unknown:
            Text("Determining position…")
                .foregroundStyle(.secondary)
        case .noLocation:
            Text("Location unavailable. Enable location and try again.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        case .stopsAway(let count, _):
            Text("You are \(count) stops away.")
                .font(.title2)
        case .oneStopAway:
            Text("Next stop is your stop!")
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(.orange)
        case .atDestination:
            Text("You're at your stop.")
                .font(.title2)
        case .pastDestination:
            Text("You've passed your stop.")
                .foregroundStyle(.secondary)
        }
    }
}
