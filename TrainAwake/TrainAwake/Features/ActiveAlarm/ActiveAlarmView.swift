import SwiftUI
import Combine

/// Active alarm screen: "Monitoring… You are X stops from [Destination]". Integration points for LocationService and AlertService.
struct ActiveAlarmView: View {
    let destination: Stop
    let line: Line
    var onStop: () -> Void

    @State private var stopsAway: Int = 3
    @State private var isAlarmRinging = false
    private var cancellables = Set<AnyCancellable>()

    var body: some View {
        Group {
            if isAlarmRinging {
                alarmRingingContent
            } else {
                monitoringContent
            }
        }
        .onAppear {
            subscribeToServices()
        }
    }

    private var monitoringContent: some View {
        VStack(spacing: 24) {
            Text("Monitoring…")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("You are \(stopsAway) \(stopsAway == 1 ? "stop" : "stops") from")
                .font(.body)
            Text(destination.name)
                .font(.title)
                .fontWeight(.bold)
            Spacer()
            Button("Stop", role: .destructive) {
                LocationService.shared.stopMonitoring()
                onStop()
            }
            .buttonStyle(.bordered)
            .padding(.bottom, 32)
        }
        .padding(.top, 48)
    }

    private var alarmRingingContent: some View {
        VStack(spacing: 24) {
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            Text("One stop until \(destination.name)!")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            Text("Get ready to get off.")
                .font(.body)
                .foregroundColor(.secondary)
            HStack(spacing: 16) {
                Button("Snooze (30s)") {
                    AlertService.shared.snooze(seconds: 30)
                }
                .buttonStyle(.bordered)
                Button("Dismiss") {
                    AlertService.shared.dismiss()
                    LocationService.shared.stopMonitoring()
                    onStop()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(.top, 16)
            Spacer()
        }
        .padding(.top, 48)
    }

    private func subscribeToServices() {
        LocationService.shared.stopsAwayPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: \.stopsAway, on: self)
            .store(in: &cancellables)

        AlertService.shared.isAlarmRingingPublisher
            .receive(on: DispatchQueue.main)
            .assign(to: \.isAlarmRinging, on: self)
            .store(in: &cancellables)
    }
}

// Allow navigationDestination to use Stop if we switch to that pattern; for now we pass destination from StopPicker.
extension Stop: @retroactive Hashable {
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

#Preview {
    ActiveAlarmView(
        destination: LineDataLoader.lTrain.allStops[5],
        line: LineDataLoader.lTrain,
        onStop: {}
    )
}
