# Workstream 3: Location & “One Stop Away” Logic

**Role:** Location and proximity logic. You own Core Location usage and the logic that determines “current stop” and “one stop before destination.” You do **not** implement sound, haptics, or notifications (Agent 4).

**Scope:** Implement `LocationService` (or equivalent), load stop data from the contract (Workstream 1), compute distance to stops, determine “current nearest stop” and “one stop before destination,” and expose that state so the UI (Workstream 2) and alerts (Workstream 4) can use it.

---

## Objectives

1. **Core Location:** Request and receive location updates (when the app has “monitoring” active). Prefer “when in use” or “always” as per app design; document what you use.
2. **Load stops:** Read `TrainAwake/Resources/stops_l.json` and decode as `LTrainData` (see **docs/CONTRACT.md**). Use `directions[directionId]` for the ordered list.
3. **Distance and order:** Given user’s (lat, lon), compute distance to each stop. Determine “current stop” (e.g. nearest stop within ~X meters, or nearest regardless with a threshold). Use stop **sequence** and **direction** to know which stop is “one before” the user’s destination.
4. **State:** Expose at least:
   - `currentStop: Stop?` (or id)
   - `stopsAwayFromDestination: Int?` (e.g. 2 = two stops until destination)
   - `isOneStopAway: Bool` (true when user is at the stop *before* their destination in the correct direction)
5. **Integration:** Plug into the app shell from Workstream 2: drive the “Active” screen text (“X stops away” / “Next stop is your stop!”) and provide a clear way for Agent 4 to observe `isOneStopAway` to trigger alerts.

---

## Tasks

- [ ] Create a **LocationService** (or `TripMonitor` that uses location): start/stop updates when user starts/stops “monitoring.”
- [ ] Load stops from bundled JSON (same format as Workstream 1). Parse into Swift models (e.g. `Stop`, `TransitLine` with ordered stops per direction).
- [ ] Implement “nearest stop” (e.g. minimum distance; optional: only consider within 300–500 m).
- [ ] Implement “one stop before destination”: user has chosen destination stop and direction; when nearest stop is the **previous** stop in that direction’s sequence, set `isOneStopAway = true`.
- [ ] Handle direction: same stop list can be traversed in two orders (e.g. 8th Ave → Canarsie vs Canarsie → 8th Ave). Use the direction user selected when setting the alarm.
- [ ] Expose state via ObservableObject or async stream so the SwiftUI “Active” view updates in real time. Update the placeholder in the app shell so it shows real “X stops away” or “Next stop is your stop!”
- [ ] Document any constants (e.g. “within 400 m counts as at stop”) in code or `docs/workstreams/03-location-logic.md`.

---

## Integration

- **Agent 1:** You consume `stops_l.json` (or equivalent) and the data contract. If the file has a different name or path, align with the app’s bundle structure from Agent 2.
- **Agent 2:** You use the existing “Active” screen and view model. Add your service as a dependency (e.g. `@StateObject var locationService: LocationService` or `TripMonitor`) and bind your `stopsAwayFromDestination` and `isOneStopAway` to the UI.
- **Agent 4:** They will observe `isOneStopAway` (or equivalent) and trigger sound, haptics, and local notification when it becomes true. Don’t implement those yourself; just ensure the flag is reliable and documented.

---

## Out of scope

- Playing sounds or haptics (Agent 4).
- Scheduling or posting local notifications (Agent 4).
- Fetching GTFS or defining the stop list (Agent 1).
- Building the rest of the UI (Agent 2); only the monitoring state and “stops away” display.

---

## Deliverables

- `LocationService` (or equivalent) with start/stop and location updates.
- Logic that sets `currentStop`, `stopsAwayFromDestination`, and `isOneStopAway` from user location and selected destination + direction.
- Active screen showing real “X stops away” or “Next stop is your stop!” using your state.
- Short note for Agent 4: where to observe `isOneStopAway` (e.g. “Subscribe to `TripMonitor.isOneStopAway` and trigger alert when it turns true”).
