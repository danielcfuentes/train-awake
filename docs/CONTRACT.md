# Shared Contract — Train Awake

**All agents implement to this contract so work can run in parallel.** No agent should wait for another’s deliverables; use this as the single source of truth.

---

## 1. Repo and app layout

- **Repo root (worktree):** `nuv/`
- **iOS app root:** `TrainAwake/` (or `ios/TrainAwake/` if you prefer; all agents use the same choice)
- **Stops data path:** `TrainAwake/Resources/stops_l.json` (bundled in app target)
- **Swift code:** `TrainAwake/` with subfolders or groups: `App/`, `Views/`, `Models/`, `Services/`, `Resources/`

---

## 2. Stops data — JSON schema

**File:** `TrainAwake/Resources/stops_l.json`

**Shape:** One JSON object with two arrays, keyed by direction:

```json
{
  "directions": [
    [
      { "id": "L01", "name": "8 Av", "lat": 40.739777, "lon": -73.979481, "sequence": 0 },
      { "id": "L02", "name": "6 Av", "lat": 40.737335, "lon": -73.996786, "sequence": 1 }
    ],
    [
      { "id": "L02", "name": "6 Av", "lat": 40.737335, "lon": -73.996786, "sequence": 0 },
      { "id": "L01", "name": "8 Av", "lat": 40.739777, "lon": -73.979481, "sequence": 1 }
    ]
  ]
}
```

- `directions[0]` = first direction (e.g. Manhattan-bound / toward 8 Av).
- `directions[1]` = second direction (e.g. Brooklyn-bound / toward Canarsie).
- Each stop: `id` (string), `name` (string), `lat` (number), `lon` (number), `sequence` (int, 0-based).
- **“One stop before”:** For destination at `sequence` N, the previous stop in the same direction has `sequence` N-1.

---

## 3. Swift models (all agents use these)

```swift
struct Stop: Codable, Identifiable {
    let id: String
    let name: String
    let lat: Double
    let lon: Double
    let sequence: Int
}

// L train data: two ordered arrays, one per direction.
struct LTrainData: Codable {
    let directions: [[Stop]]
}
```

- **Load:** Read `stops_l.json` from Bundle, decode as `LTrainData`. Use `directions[directionId]` for the ordered list for that direction.

---

## 4. TripMonitor / Location service interface

**Owner:** Agent 3 implements this. Agents 2 and 4 depend only on this interface.

**Type name:** `TripMonitor` (ObservableObject).

**Required API:**

```swift
@MainActor
class TripMonitor: ObservableObject {
    // Input: call when user starts monitoring
    // Option A — line + stop (uses bundled stops_l.json)
    func startMonitoring(destinationStopId: String, directionId: Int)
    // Option B — Google Maps: ordered stops for this trip (destination = last stop)
    func startMonitoring(orderedStops: [Stop], destinationStopId: String)
    func stopMonitoring()

    // Output: bind to UI (Agent 2) and to alerts (Agent 4)
    var currentStop: Stop? { get }
    var stopsAwayFromDestination: Int? { get }  // nil if not monitoring or unknown
    var isOneStopAway: Bool { get }             // true when at the stop *before* destination
}
```

- **Agent 2:** Creates `TripMonitor`, calls `startMonitoring` when user taps “Start”; shows `stopsAwayFromDestination` and `isOneStopAway` on the Active screen. Can use a stub that returns placeholder values until Agent 3 implements it.
- **Agent 4:** Subscribes to `isOneStopAway`; when it turns `true`, trigger sound, haptics, and local notification. Does not change how `isOneStopAway` is computed.

---

## 5. Placeholder L stops (for Agent 2; do not wait for Agent 1)

If `stops_l.json` is not yet present, Agent 2 must still build the UI. Use this minimal list (same schema as above). Agent 1 will replace with full GTFS-derived data.

**Minimal `stops_l.json` placeholder** (e.g. 3 stops per direction for testing):

- Direction 0: 8 Av (sequence 0), 6 Av (1), 14 St - 8 Av (2).
- Direction 1: same stops, reversed order.

Coordinates can be approximate (e.g. 8 Av L: 40.739777, -73.979481; 6 Av: 40.737335, -73.996786; 14 St: 40.740893, -74.001938). Agent 1 will overwrite this file.

---

## 6. Direction ID

- **directionId: 0** = first direction in `LTrainData.directions[0]` (e.g. “Toward 8 Av” / Manhattan).
- **directionId: 1** = second direction in `LTrainData.directions[1]` (e.g. “Toward Canarsie” / Brooklyn).
- UI labels are up to Agent 2 (e.g. “Toward Manhattan” / “Toward Brooklyn” for L train).

---

## 7. Who implements what (parallel)

| Agent | Implements to this contract |
|-------|-----------------------------|
| 1 | Produces `TrainAwake/Resources/stops_l.json` matching the JSON schema above (full L train from GTFS). |
| 2 | App shell; creates `TripMonitor` (stub if needed); uses `Stop` / `LTrainData`; uses `stops_l.json` or placeholder; calls `startMonitoring` / `stopMonitoring`; displays `stopsAwayFromDestination`, `isOneStopAway`. |
| 3 | Implements `TripMonitor` (location, load stops, “one stop away” logic); outputs to the interface above. |
| 4 | Observes `TripMonitor.isOneStopAway`; triggers sound, haptics, local notification; configures background location. |

All four can run in parallel: 1 and 2 do not depend on each other; 3 implements the contract (and can create stub `TripMonitor` if 2 didn’t); 4 implements against the `TripMonitor` interface (can add alert layer even if 3 is not merged yet).
