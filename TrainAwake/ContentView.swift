import SwiftUI

/// Minimal shell: load L route, pick destination and direction, Start → MonitoringView.
/// Agent 2 may replace with full onboarding, line/stop picker.
struct ContentView: View {
    @State private var route: Route?
    @State private var selectedStop: Stop?
    @State private var selectedDirection: RouteDirection?
    @State private var isMonitoring = false
    @State private var locationService = LocationService()

    var body: some View {
        Group {
            if isMonitoring, let stop = selectedStop, let direction = selectedDirection {
                MonitoringView(
                    state: MonitoringState(
                        locationService: locationService,
                        destination: stop,
                        orderedStops: direction.stops
                    ),
                    destinationName: stop.name,
                    onStop: { isMonitoring = false }
                )
            } else {
                destinationPicker
            }
        }
        .onAppear {
            route = RouteDataLoader.loadLRoute()
            locationService.requestWhenInUseAuthorization()
        }
    }

    private var destinationPicker: some View {
        VStack(spacing: 20) {
            Text("Train Awake")
                .font(.title)
            Text("Pick your destination (L train)")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let route = route {
                ForEach(route.directions) { direction in
                    Section(header: Text(direction.name).font(.headline)) {
                        ForEach(direction.stops) { stop in
                            Button {
                                selectedStop = stop
                                selectedDirection = direction
                                isMonitoring = true
                            } label: {
                                HStack {
                                    Text(stop.name)
                                    Spacer()
                                    Image(systemName: "arrow.right")
                                }
                                .padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            } else {
                Text("Could not load L train data. Add l_train_stops.json to the app bundle.")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
        .padding()
    }
}
