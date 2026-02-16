import SwiftUI

/// After choosing a line, show stops and set destination. Tapping a stop moves to "Set alarm" / Start.
struct StopPickerView: View {
    let line: Line
    var onSelectDestination: (Stop) -> Void
    var onBack: (() -> Void)? = nil

    @State private var stopForConfirmation: Stop?

    private var stops: [Stop] {
        line.allStops
    }

    var body: some View {
        NavigationStack {
            List(stops) { stop in
                Button {
                    stopForConfirmation = stop
                } label: {
                    HStack {
                        Text(stop.name)
                            .font(.body)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("\(line.shortName) train")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Change line") {
                        onBack?()
                    }
                }
            }
            .sheet(item: $stopForConfirmation) { stop in
                StartAlarmView(line: line, destination: stop, onStart: {
                    stopForConfirmation = nil
                    onSelectDestination(stop)
                })
            }
        }
    }
}

/// Confirmation: "Alert me one stop before [Stop]". Tap Start to begin monitoring.
struct StartAlarmView: View {
    let line: Line
    let destination: Stop
    var onStart: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("Get off at")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text(destination.name)
                .font(.title)
                .fontWeight(.bold)
            Text("We'll alert you when you're one stop away.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Alert me one stop before") {
                onStart()
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 16)
            Spacer()
        }
        .padding(.top, 32)
    }
}

#Preview {
    StopPickerView(line: LineDataLoader.lTrain, onSelectDestination: { _ in })
}
