# Agent 2 — iOS App Shell

**Role:** Create the Train Awake iOS app: Xcode project, SwiftUI UI, permissions, and navigation. No location logic or alerts yet—just structure and screens.

**Reference:** [PLANNING.md](../PLANNING.md) (User Flow, Phase 1, Platform & stack).

---

## Objective

Deliver a runnable iOS app that:

- Uses **Swift** and **SwiftUI**.
- Requests **location** and **notification** permissions with clear copy.
- Lets the user **pick a line** (hardcode “L” for MVP) and **pick a destination stop** (from data provided by Agent 1, or a stub list if Agent 1 hasn’t run yet).
- Has a **“Start” / “Alert me one stop before”** action that navigates to a **monitoring** screen (placeholder: e.g. “Monitoring…” or “You are X stops away” with a stub value).
- Follows the folder/convention rules in [EXECUTION.md](../EXECUTION.md).

---

## Tasks

1. **Create Xcode project**
   - App name: **Train Awake**.
   - Bundle ID: e.g. `com.trainawake.app` (or your choice).
   - SwiftUI, iOS 17+.
   - Create at repo root or in a subfolder (e.g. `ios/` or `TrainAwake/`) and document in EXECUTION or README.

2. **Info.plist**
   - Add **location usage description** (e.g. “Train Awake uses your location to alert you one stop before your destination.”).
   - Add **notification usage** if needed for later (Agent 4 will add background mode; you can add the key with a placeholder or leave a note).
   - Do **not** enable background location yet unless you add a brief comment that Agent 4 will complete it.

3. **Onboarding / permissions screen**
   - First-run flow or modal: explain why location and notifications are needed (“So we can alert you one stop before your destination”).
   - Buttons: Request Location, Request Notifications (or combined). Handle “denied” gracefully (message that the app needs these to work).

4. **Line picker**
   - For MVP: single option “L” (or load from Agent 1’s data if available). One line is enough.

5. **Stop picker**
   - List of stops for the selected line. Data source: Agent 1’s output if present; otherwise a **stub** list (e.g. 3–5 fake L stops) so the UI is testable.
   - If you use a stub, add a `// TODO: replace with Data/ load` and the expected type (e.g. `[Stop]`).

6. **Set destination & Start**
   - User selects destination stop → tap “Start” or “Alert me one stop before”.
   - Navigate to a **Monitoring** screen that shows a placeholder (e.g. “Monitoring your location…” or “You are — stops away”). Agent 3 will wire real state here.

7. **Project structure**
   - Use a clear structure, e.g.:
     - `TrainAwake/App/` (e.g. `TrainAwakeApp.swift`)
     - `TrainAwake/Views/` (Onboarding, LinePicker, StopPicker, Monitoring)
     - `TrainAwake/Models/` (empty or minimal; Agent 1/3 may add)
     - `TrainAwake/Services/` (empty; Agent 3/4 will add Location, Alert)
   - Document in a short README or in EXECUTION where views and services live.

---

## Deliverables

- [ ] Xcode project that builds and runs on simulator/device.
- [ ] Onboarding/permissions screen with copy from the plan.
- [ ] Line picker (L only) and stop picker (from stub or Agent 1 data).
- [ ] Monitoring screen (placeholder text).
- [ ] Info.plist with location (and optional notification) usage strings.
- [ ] README or note in repo on how to open and run the app.

---

## Out of Scope (this agent)

- Core Location or distance calculation (Agent 3).
- Sound, haptics, notifications, background mode (Agent 4).
- Direction of travel, snooze, App Store copy (Agent 5).

---

## Handoff to Agent 3

- Agent 3 will add `LocationService` and “one stop away” logic and will drive the Monitoring screen’s “X stops away” / “Next stop is your stop!” text.
- Ensure Monitoring view has a clear place to bind that state (e.g. `@State` or view model property).
