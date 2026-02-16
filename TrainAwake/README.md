# Train Awake (iOS)

Open `TrainAwake.xcodeproj` in Xcode (from the repo root so the path to `TrainAwake/` is correct). Build with **Product → Build** or `xcodebuild -project TrainAwake.xcodeproj -target TrainAwake -sdk iphonesimulator build`.

## Agent 3 deliverables

- **Data:** L train stops loaded from `Resources/l_train_stops.json` (Agent 1 schema). See also repo root `Data/`.
- **LocationService** (`Services/LocationService.swift`): `CLLocationManager`, `requestWhenInUseAuthorization()`, `startUpdatingLocation()` / `stopUpdatingLocation()`, `onLocationUpdate` callback.
- **StopProximityService** (`Services/StopProximityService.swift`): `ProximityState` (unknown, noLocation, stopsAway, oneStopAway, atDestination, pastDestination). Threshold: 300 m to consider “at” a stop.
- **MonitoringState** (`Services/MonitoringState.swift`): `@Published proximityState`, `@Published isOneStopAway`. Agent 4 should observe `isOneStopAway` to trigger sound + notification. Call `startMonitoring()` when user starts; `stopMonitoring()` when they stop.
- **MonitoringView** shows “You are X stops away.” / “Next stop is your stop!” / “You're at your stop.” etc.

## Handoff to Agent 4

Observe `MonitoringState.isOneStopAway` (e.g. in the view or a parent). When it becomes `true`, trigger in-app sound + haptics and post a local notification. Same `MonitoringState` and proximity logic can be used from a background location callback when Agent 4 enables background location.
