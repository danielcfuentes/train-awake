# Train Awake — Multi-Agent Execution Plan

Use this doc to run **multiple Cursor agents in parallel**. Each section is a **workstream** you can assign to a separate agent (e.g. open 4 agent chats and paste the relevant "Agent N" block into each).

---

## Shared Context & Conventions

- **Repo root:** `eeg/` (this worktree).
- **iOS:** Swift 5, SwiftUI, iOS 16+.
- **Single line for MVP:** L train (NYC subway).
- **Source of truth:** [PLANNING.md](./PLANNING.md).

### Target folder structure (agents will create these)

```
eeg/
├── PLANNING.md
├── EXECUTION.md
├── Data/                    # Agent 1 output
│   ├── gtfs/                # Raw or processed GTFS (optional)
│   └── stops/
│       └── L_train.json     # Stops for L with lat, lon, sequence per direction
├── TrainAwake/              # Agent 2 + 3 + 4 (Xcode project lives here or one level up)
│   ├── TrainAwake.xcodeproj
│   ├── TrainAwake/
│   │   ├── App/
│   │   ├── Features/
│   │   │   ├── LinePicker/
│   │   │   ├── StopPicker/
│   │   │   ├── ActiveAlarm/
│   │   │   └── Onboarding/
│   │   ├── Services/
│   │   │   ├── LocationService.swift
│   │   │   ├── OneStopAwayEngine.swift
│   │   │   └── AlertService.swift
│   │   ├── Models/
│   │   │   ├── Stop.swift
│   │   │   ├── Line.swift
│   │   │   └── AlarmState.swift
│   │   └── Resources/
│   │       └── L_train.json  # Bundled copy of Data/stops/L_train.json
│   └── TrainAwakeTests/
└── README.md
```

### Shared data contract (Agent 1 defines; Agents 2 & 3 consume)

**L_train.json** (or equivalent) must provide:

- List of stops with: `id`, `name`, `latitude`, `longitude`.
- For each direction: ordered list of stop ids (e.g. `direction_8av` → Manhattan, `direction_canarsie` → Canarsie).
- So the app can: (1) show stops in order when picking destination, (2) compute “next stop” / “one stop before” from current location.

---

## Agent 1 — Data / GTFS

**Goal:** MTA transit data for the L train only: stops with coordinates and stop order per direction. No iOS code.

**Instructions for this agent:**

1. Read [PLANNING.md](./PLANNING.md) sections “Data You’ll Need” and “Transit / station data”.
2. Download or reference MTA GTFS (e.g. from [MTA Developer Resources](https://new.mta.info/developers) — GTFS static).
3. Parse GTFS so you have for the **L train**:
   - Every stop the L serves: stop_id, name, lat, lon.
   - Stop sequence for each direction (e.g. 8th Ave ↔ Canarsie): ordered list of stop_ids.
4. Output a single JSON file: `Data/stops/L_train.json` that matches the **Shared data contract** above. Include a short `Data/stops/README.md` describing the format (field names, direction keys).
5. Optionally: add a small script (Python/Node/Swift script) to regenerate this from GTFS so we can refresh or add more lines later.

**Deliverables:**

- [ ] `Data/stops/L_train.json`
- [ ] `Data/stops/README.md` (format spec)
- [ ] (Optional) Script to build JSON from GTFS

**Handoff:** When done, other agents will bundle `L_train.json` into the app and use it in `LinePicker` / `StopPicker` and in `OneStopAwayEngine`.

---

## Agent 2 — iOS app shell & UI

**Goal:** Xcode project, SwiftUI app structure, and all main screens with stub data and clear integration points for Location and Alerts. No real location or alert logic yet.

**Instructions for this agent:**

1. Read [PLANNING.md](./PLANNING.md) “User Flow (MVP)” and “Core Features”.
2. Create an iOS app project (SwiftUI, Swift 5, iOS 16+). Name: **Train Awake**. Place it under `TrainAwake/` in this repo (see folder structure above).
3. Implement:
   - **Onboarding / permissions:** One screen that asks for location and notification permission with the copy from the planning doc. Navigate to main flow when done (or skip for dev).
   - **Line picker:** Screen to choose a line. For MVP use a single hardcoded option: “L train”. (Later we’ll plug in `L_train.json`.)
   - **Stop picker:** After choosing L, show a list of stops (hardcoded list for L is fine). Tapping a stop sets it as “destination stop” and moves to “Set alarm” / Start.
   - **Active alarm screen:** Screen that shows “Monitoring… You are X stops from [Destination]” with a “Stop” button. This screen should have two integration points:
     - A **LocationService** (or view model) that can be updated to provide “current stop” / “stops away” (stub with fake “3 stops away” for now).
     - An **AlertService** that can be told “trigger alarm” (stub: just print or show alert; Agent 4 will implement real sound/haptics/notification).
4. Add **Models**: `Stop`, `Line`, and something like `AlarmState` (destination stop, isMonitoring, etc.) so Agent 3 and 4 can use the same types.
5. Add placeholder **Services** in code (empty or stub):
   - `LocationService.swift` — interface: start/stop monitoring, optional published “current stop” / “stops away”.
   - `OneStopAwayEngine.swift` — interface: given current location and destination stop, compute “stops away” / “one stop away” (stub).
   - `AlertService.swift` — interface: triggerAlarm(), dismiss(), optional snooze (stub).

**Deliverables:**

- [x] Xcode project that builds and runs.
- [x] Onboarding (permissions) → Line picker → Stop picker → Active alarm flow.
- [x] Stub services and models; Active alarm screen shows “X stops away” from stub.
- [x] Copy `Data/stops/L_train.json` into the app bundle (e.g. `Resources/`) and add a simple loader so Stop picker can eventually use real data (or keep hardcoded list until Agent 1 is done).

**Handoff:** Agent 3 will fill in `LocationService` and `OneStopAwayEngine`; Agent 4 will fill in `AlertService` and background/notification.

---

## Agent 3 — Location & “one stop away” logic

**Goal:** Core Location integration and an engine that, given current location and destination stop, determines “stops away” and “one stop before destination”. No UI changes beyond wiring.

**Instructions for this agent:**

1. Read [PLANNING.md](./PLANNING.md) “Location”, “Detecting ‘at a stop’ vs ‘one stop before’”, and “Data You’ll Need”.
2. Assume **Agent 1** has produced `Data/stops/L_train.json` (or use a minimal inline stub if the file is missing). Load stops into the same `Stop` / `Line` models Agent 2 uses.
3. Implement **LocationService**:
   - Use Core Location (`CLLocationManager`).
   - Request “when in use” (or “always” if needed for background later).
   - Expose: startMonitoring(destination: Stop, line: Line), stopMonitoring().
   - Publish: current location and/or “closest stop” / “stops away” so the Active alarm screen can show “You are X stops away” and so the engine can trigger the alert at the right time.
4. Implement **OneStopAwayEngine**:
   - Input: current coordinate, destination stop, line (with ordered stops per direction).
   - Logic: find closest stop to current location; determine direction (e.g. by previous location or by which end of the line is destination); compute “stops away” and whether we are “one stop before” destination.
   - Output: (stopsAway: Int, isOneStopBefore: Bool) or equivalent. When `isOneStopBefore` becomes true, call **AlertService.triggerAlarm()** (Agent 4 will implement it).
5. Prefer “trigger when *at* the stop before destination” (Option C in the planning doc) for MVP. Document in code that Option B (between stops) can be added later.
6. Wire LocationService and OneStopAwayEngine into the existing Active alarm flow (view model or app state) so the UI shows real “X stops away” and the alert fires when one stop before.

**Deliverables:**

- [ ] LocationService: real Core Location, start/stop, permission handling.
- [ ] OneStopAwayEngine: load L_train data, compute closest stop, direction, stops away, one-stop-before; call AlertService when one stop before.
- [ ] Integration with existing UI so “stops away” updates and alarm trigger is connected.

**Dependencies:** Agent 1’s JSON format; Agent 2’s service interfaces and models. If Agent 1 isn’t done, use a minimal in-code stub for L train stops.

**Handoff:** Agent 4 only needs “when one stop before, call AlertService.triggerAlarm()”; no change to that contract.

---

## Agent 4 — Alerts, notifications & background

**Goal:** In-app alarm (sound + haptics), local notification when “one stop away”, and background location so the app can trigger the notification with the screen off. No change to “when” the alarm fires (that’s Agent 3).

**Instructions for this agent:**

1. Read [PLANNING.md](./PLANNING.md) “Alerts when app is in background”, “Background operation”, and “User Flow” (dismiss/snooze).
2. Implement **AlertService**:
   - **In-app:** When `triggerAlarm()` is called: play a noticeable sound (e.g. system alarm or bundled audio) and trigger haptic feedback. Show in-app UI state “Alarm!” with Dismiss and optional Snooze (e.g. “Remind again in 30 seconds” = call triggerAlarm again after 30 s).
   - **Background:** When the app is in background and “one stop away” is detected (by Agent 3), schedule and present a **local notification** (UNUserNotificationCenter) with sound and vibration so the user is woken/alerted.
3. **Background location:**
   - Enable “Location updates” background mode in the project.
   - Ensure LocationService continues to receive location updates when the app is in background so OneStopAwayEngine can still compute “one stop before” and call AlertService; AlertService then posts the local notification.
4. **Permissions:** Ensure notification permission is requested (Agent 2 may have already; if not, add it in onboarding or before first “Start”).
5. **Copy:** Use the app name and tagline from PLANNING.md for any alert/notification title or body (e.g. “Train Awake — One stop until [Stop name]”).

**Deliverables:**

- [ ] AlertService: triggerAlarm() = sound + haptics + in-app “Alarm!” state; local notification when triggered in background.
- [ ] Dismiss and Snooze (optional) wired to UI.
- [ ] Background mode for location enabled; notification fires when one stop away in background.
- [ ] Notification permission requested; user-facing copy for alarm/notification.

**Dependencies:** Agent 2’s AlertService interface and Active alarm screen; Agent 3 calling triggerAlarm() when one stop before.

---

## Execution order & sync points

| Order | Who works first | Sync point |
|-------|------------------|------------|
| 1 | **Agent 1** (Data) | Publish `Data/stops/L_train.json` and README. Others can start with stubs if needed. |
| 2 | **Agent 2** (App shell) | Can start in parallel with Agent 1. Publish project structure, models, and stub services. |
| 3 | **Agent 3** (Location + engine) | Starts after or in parallel with Agent 2; needs data format (Agent 1) and service interfaces (Agent 2). Can use stub L data until Agent 1 is done. |
| 4 | **Agent 4** (Alerts + background) | Starts after Agent 2 has AlertService stub. Needs Agent 3 to call triggerAlarm() when one stop before. |

**Recommended:** Start **Agent 1** and **Agent 2** first. Then start **Agent 3** (and give it L_train.json or stub). Once Agent 3 is wired, start **Agent 4**.

---

## How to use this with multiple agents

1. Open **4 Cursor agent chats** (or 4 Composer sessions).
2. In each, paste the repo context and one of the blocks below.

**Agent 1 prompt:**
```
We're building Train Awake (see PLANNING.md). You are Agent 1 — Data/GTFS.
Follow the "Agent 1 — Data / GTFS" section in EXECUTION.md. Produce L_train.json and README in Data/stops/. Do not write iOS code.
```

**Agent 2 prompt:**
```
We're building Train Awake (see PLANNING.md). You are Agent 2 — iOS app shell & UI.
Follow the "Agent 2 — iOS app shell & UI" section in EXECUTION.md. Create the Xcode project and all screens with stub services. Do not implement real location or alert logic.
```

**Agent 3 prompt:**
```
We're building Train Awake (see PLANNING.md). You are Agent 3 — Location & one-stop-away logic.
Follow the "Agent 3 — Location & 'one stop away' logic" section in EXECUTION.md. Implement LocationService and OneStopAwayEngine; wire to existing UI and call AlertService.triggerAlarm() when one stop before.
```

**Agent 4 prompt:**
```
We're building Train Awake (see PLANNING.md). You are Agent 4 — Alerts, notifications & background.
Follow the "Agent 4 — Alerts, notifications & background" section in EXECUTION.md. Implement AlertService (sound, haptics, local notification) and background location. Do not change when the alarm is triggered (that's Agent 3).
```

3. Run Agent 1 and 2 first; then 3; then 4. Merge and fix any conflicts; run the app on a device to test location and notifications.

---

## Done criteria (all agents)

- [ ] Agent 1: L_train.json in repo; format documented.
- [ ] Agent 2: App runs; full flow Line → Stop → Active alarm with stub “X stops away”.
- [ ] Agent 3: Real location; real “stops away” and “one stop before”; triggerAlarm() called at right time.
- [ ] Agent 4: Alarm sounds and vibrates; notification when in background; background location on.

When all are done, you have an MVP: set L train destination → start → get alerted one stop before, in foreground and background.
