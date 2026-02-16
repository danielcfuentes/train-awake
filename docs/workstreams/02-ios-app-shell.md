# Workstream 2: iOS App Shell

**Role:** iOS app structure and UI. You own the Xcode project and SwiftUI screens. No location logic and no real alert triggering yet; use placeholder data and state.

**Scope:** Create the Train Awake iOS app (Swift, SwiftUI, iOS 16+), screens for onboarding, line/stop picker, and “active” monitoring. Request location and notification permissions. Integrate with the **data contract** from Workstream 1 (placeholder list is fine until Agent 1 delivers).

---

## Objectives

1. New Xcode project: **Train Awake**, SwiftUI, single target.
2. Onboarding / permission screen explaining why location and notifications are needed.
3. “Set alarm” flow: pick line (L only for MVP), pick destination stop, optional direction.
4. “Active” screen showing that monitoring is on (placeholder: “Monitoring… You are X stops from [destination]” or “Next stop: your stop!”).
5. Info.plist and capability for location (and later background location); notification permission request.

---

## Tasks

- [ ] Create Xcode project in repo (e.g. `TrainAwake/` or `ios/TrainAwake/`). Use Swift Package Manager or no extra deps for now.
- [ ] Add **Info.plist** keys: `NSLocationWhenInUseUsageDescription`, `NSLocationAlwaysAndWhenInUseUsageDescription`, `UIBackgroundModes` with `location` (for later). Add notification usage if needed.
- [ ] **Onboarding:** One or two screens explaining “We’ll alert you one stop before your destination” and buttons to request location + notification permission.
- [ ] **Line/stop picker:** For MVP, single line “L” and a list of stops (hardcoded or load from `stops_l.json` when available). User selects **destination stop**; optionally direction (e.g. “Toward Manhattan” / “Toward Brooklyn”).
- [ ] **Active screen:** Shown after user taps “Start” or “Alert me one stop before”. Display placeholder text like “Monitoring your location…” and a slot where Agent 3 will show “X stops away” or “Next stop is your stop!”. Include a “Stop monitoring” button.
- [ ] **Data contract:** Use the same stop model as Workstream 1 (see `docs/workstreams/01-data-gtfs.md`). If the JSON isn’t ready, use a small hardcoded list of L stops so UI is testable.
- [ ] **Navigation:** Tab or stack so user can go Onboarding → Set alarm → Active; from Active back to Set alarm.

---

## Integration points for other agents

- **Agent 1:** App will load stops from bundled `stops_l.json` (or equivalent) matching the data contract. Until then, use a few hardcoded L stops.
- **Agent 3:** Will need a **view model or service** that gets current location and destination stop; it will drive the “X stops away” / “Next stop is your stop” text. Leave a clear hook (e.g. `@StateObject var monitor: TripMonitor` or `TripMonitor` observable) and a placeholder “stops away” value.
- **Agent 4:** Will add alert (sound/haptics) and notification when “one stop away”; no work for you on that.

---

## Out of scope

- Core Location implementation (Agent 3).
- “One stop away” logic (Agent 3).
- Sound, haptics, local notifications (Agent 4).
- Parsing GTFS yourself (Agent 1); consume the contract.

---

## Deliverables

- Xcode project that builds and runs.
- Onboarding, set-alarm (L + stop + optional direction), and active screen with placeholder monitoring state.
- Info.plist and permission flows ready for location and notifications.
- Brief note in `docs/workstreams/README.md` or this file: where the “monitoring” state lives and how Agent 3 should plug in (e.g. `TripMonitor` in `TrainAwake/Services/` or similar).
