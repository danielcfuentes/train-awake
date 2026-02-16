# Agent 3 — Location & One-Stop-Away Logic

**Role:** Integrate Core Location with Agent 1’s stop data and implement “closest stop” and “one stop before destination.” Drive the Monitoring screen state (e.g. “You are X stops away” / “Next stop is your stop!”).

**Reference:** [PLANNING.md](../PLANNING.md) (Location, Detecting “at a stop” vs “one stop before”, Phase 1).

**Depends on:** Agent 1 (stop data), Agent 2 (iOS app shell).

---

## Objective

- Load the L train stop data (from Agent 1: Swift models or JSON in `Data/`).
- Use **Core Location** to get the user’s location when the monitoring screen is active.
- Compute:
  - **Closest stop** to the user (by distance).
  - **Stops away** from destination (using stop order for the chosen direction).
  - **“One stop away”** = the stop before the destination in the correct direction (by sequence).
- Expose this state to the Monitoring view so it can show “You are X stops away” or “Next stop is your stop!” and so Agent 4 can trigger alerts when `isOneStopAway == true`.

---

## Tasks

1. **Load stop data**
   - In the app, load Agent 1’s L train data (from `Data/` or embedded resource). If the format is JSON, add a `Codable` model and decode once (e.g. at app launch or when user picks the line).
   - Represent **direction** (e.g. 8 Av → Canarsie vs Canarsie → 8 Av) so “next stop” and “one stop before” are direction-aware. If Agent 1 didn’t specify direction, assume two arrays (e.g. `directionAStops`, `directionBStops`) or a `directionId` on the route.

2. **LocationService**
   - Create `TrainAwake/Services/LocationService.swift` (or equivalent).
   - Use `CLLocationManager`: request “when in use” (or “always” if you document why; Agent 4 may switch to always for background).
   - Start location updates when the user taps “Start” on the monitoring flow; stop when they leave the monitoring screen or tap “Stop.”
   - Expose: current `CLLocation?` and optionally authorization status.
   - Prefer a delegate or async stream so the UI (or a view model) can react to location updates.

3. **Stop proximity / one-stop-away logic**
   - Create a service or helper (e.g. `StopProximityService` or `OneStopAwayEngine`) that:
     - Takes: user’s `CLLocation`, destination stop, ordered list of stops for the chosen direction (from Agent 1’s data).
     - Returns:
       - **Closest stop** (by distance, e.g. Haversine or Core Location distance).
       - **Stops away count**: number of stops between “closest stop” and “destination” in the ordered list (in the direction of travel). If the user is already at or past the destination, return 0 or a “past destination” state.
     - Define **“one stop away”**: e.g. closest stop is the stop *immediately before* the destination in the ordered sequence.
   - Use a simple distance threshold if needed (e.g. within ~300 m of a stop to consider “at” that stop); document the choice.

4. **Wire to Monitoring screen**
   - When user has started monitoring: start LocationService updates, and on each update run the proximity logic.
   - Update UI state:
     - “You are X stops away” when X > 1.
     - “Next stop is your stop!” (or similar) when one stop away.
     - Optionally “You’re at your stop” when at destination.
   - Expose a **boolean or enum** that Agent 4 can observe: e.g. `isOneStopAway: Bool` or `ProximityState.oneStopAway`, so Agent 4 can trigger sound + notification when it becomes true.

5. **Direction**
   - For MVP you may assume the user picked a direction when picking the stop (e.g. “8th Ave → Canarsie”), or infer from destination. If Agent 2 didn’t add direction picker, add a simple assumption (e.g. one direction only) and document that Agent 5 will add full direction handling.

---

## Deliverables

- [ ] L train data loaded and used (from `Data/`).
- [ ] `LocationService`: starts/stops with monitoring, exposes location and auth status.
- [ ] Proximity logic: closest stop, stops-away count, “one stop away” flag.
- [ ] Monitoring screen shows live “X stops away” / “Next stop is your stop!”.
- [ ] A clear state (e.g. `isOneStopAway`) or callback for Agent 4 to trigger alerts.

---

## Out of Scope (this agent)

- Sound, haptics, local notifications (Agent 4).
- Direction-of-travel inference (e.g. from movement); optional for Agent 5.
- Background location (Agent 4 will enable and use the same proximity logic).

---

## Handoff to Agent 4

- Agent 4 will observe `isOneStopAway` (or equivalent) and trigger:
  - In-app sound and haptics.
  - Local notification when app is in background.
- Ensure the one-stop-away state is available in a way that works when the app is in the background (e.g. from the same service that Agent 4 will call from a background location callback).
