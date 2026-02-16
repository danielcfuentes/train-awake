# Multi-Agent Execution Plan — Train Awake

This project is split into **four workstreams** so multiple agents can work **in parallel**. Each agent implements to the **shared contract** (`docs/CONTRACT.md`); no agent needs to wait for another’s deliverables.

---

## Parallel execution

| Agent | Workstream | Brief | Runs in parallel with |
|-------|------------|-------|------------------------|
| **1** | Data & GTFS | `docs/workstreams/01-data-gtfs.md` | 2, 3, 4 |
| **2** | iOS app shell | `docs/workstreams/02-ios-app-shell.md` | 1, 3, 4 |
| **3** | Location & one-stop-away | `docs/workstreams/03-location-logic.md` | 1, 2, 4 |
| **4** | Alerts & integration | `docs/workstreams/04-alerts-integration.md` | 1, 2, 3 |

- **Contract first:** All agents read `docs/CONTRACT.md` and implement to the same file paths, types, and interfaces.
- **No blocking:** Agent 2 uses a placeholder `stops_l.json` if Agent 1 hasn’t produced it yet. Agent 3 implements `TripMonitor` to the contract. Agent 4 observes `TripMonitor.isOneStopAway` from the contract; it doesn’t need Agent 3’s code merged first.
- **Merge when done:** After all four finish, merge. Resolve any duplicate files (e.g. both 2 and 3 touching `TripMonitor`) by keeping the contract: Agent 2 may add a stub, Agent 3 replaces with full implementation.

---

## How to run multiple agents

1. **Open 4 Cursor Composer/Agent chats** (e.g. Cmd+I or 4 separate agent panels).
2. **Paste one prompt per chat** from `docs/PARALLEL_RUN.md` so each agent has a single workstream and the contract.
3. **Run all 4 at once** (or run 1+2 first, then 3+4). No need to wait between agents; the contract keeps outputs compatible.

---

## Shared contract (summary)

- **Full contract:** `docs/CONTRACT.md`
- **Stops JSON:** `TrainAwake/Resources/stops_l.json` — schema: `{ "directions": [[Stop, ...], [Stop, ...]] }`, each Stop has `id`, `name`, `lat`, `lon`, `sequence`.
- **Swift:** `Stop`, `LTrainData`; `TripMonitor` (ObservableObject) with `startMonitoring(destinationStopId:directionId:)`, `stopMonitoring()`, `currentStop`, `stopsAwayFromDestination`, `isOneStopAway`.
- **App:** Swift 5, SwiftUI, iOS 16+; single target “Train Awake”; L train only for MVP.

---

## After all workstreams are done

- Merge branches or copy deliverables into one tree. Fix any stub vs real implementation (e.g. keep Agent 3’s `TripMonitor`, ensure Agent 4’s alert layer still compiles).
- Run on a device (location is unreliable in Simulator).
- Test: set destination → simulate or move → confirm alert at “one stop before.”

---

## Quick reference: what each agent produces

| Agent | Main outputs |
|-------|----------------|
| 1 | MTA GTFS script/steps, `TrainAwake/Resources/stops_l.json` (full L train, contract schema), `docs/data-contract.md` |
| 2 | Xcode project, SwiftUI (onboarding, picker, active screen), Info.plist, placeholder `stops_l.json` if needed, stub or integration point for `TripMonitor` |
| 3 | `TripMonitor` implementation, `LocationService` if used, load stops from JSON, “one stop away” logic, real “X stops away” in UI |
| 4 | In-app sound + haptics, local notification when `isOneStopAway`, background location config, one-shot/debounce for alert |
