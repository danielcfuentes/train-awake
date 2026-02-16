# Train Awake

**One stop away. We’ve got you.** — Location-based alarm so you don’t miss your stop on the train.

See [PLANNING.md](./PLANNING.md) for the product and technical plan. Multi-agent execution: [AGENTS.md](./AGENTS.md) and [TASKS.md](./TASKS.md).

---

## Workstream 4 (Alerts) — Done

**Agent 4** implemented:

- **AlertService** — `TrainAwake/TrainAwake/Services/AlertService.swift`: in-app sound + haptics, local notification when one stop away (foreground and background), Dismiss and Snooze (30s).
- **AlarmOverlayView** — `TrainAwake/TrainAwake/Features/ActiveAlarm/AlarmOverlayView.swift`: “Alarm!” UI with Dismiss / Snooze.
- **Info.plist** — Location usage strings and `UIBackgroundModes` → location for background alerts.
- **Integration guide** — [docs/workstreams/04-alerts-integration.md](./docs/workstreams/04-alerts-integration.md).

To use: add these Swift files and plist entries to the Xcode project; wire `AlertService` into the Active alarm screen and have OneStopAwayEngine call `triggerAlarm(destinationStopName:)` when one stop before.

---

## Running the app

When the full app (Agents 1–3) is present in this repo:

1. Open `TrainAwake/TrainAwake.xcodeproj` in Xcode (or create the project and add the files under `TrainAwake/`).
2. Enable **Background Modes → Location** in Signing & Capabilities.
3. Run on a **device** (location is unreliable in Simulator).
4. Set destination → Start → move (or simulate location) to test “one stop away” alert.
