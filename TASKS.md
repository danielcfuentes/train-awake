# Train Awake — Task Breakdown for Multi-Agent Execution

Phases and tasks from `PLANNING.md`, split into **workstreams** for Agent 1 (Data), Agent 2 (iOS), and Agent 3 (Integration). Check off as done; agents should update status when completing work.

---

## Workstream A: Data / GTFS (Agent 1)

**Goal:** Produce L train stop data + stop order the iOS app can load.

| # | Task | Status | Notes |
|---|------|--------|--------|
| A1 | Get MTA GTFS (stops.txt, stop_times.txt, trips.txt, routes.txt). Document source URL and license. | ⬜ | e.g. [MTA GTFS](https://new.mta.info/developers) |
| A2 | Parse GTFS to identify **L train** route_id and direction. | ⬜ | Use routes.txt + trips.txt + stop_times.txt |
| A3 | Build ordered list of stops for L in each direction (e.g. Manhattan-bound, Brooklyn-bound) with stop_id, name, lat, lon. | ⬜ | From stops.txt + stop_times sequence |
| A4 | Export to JSON (or plist): e.g. `{ "lines": { "L": { "stops": [...], "sequences": { "0": [...], "1": [...] } } } }`. | ⬜ | Schema must include: stop id, name, lat, lon, order per direction |
| A5 | Add file(s) under `Data/` (or `TrainAwake/Resources/`) and a short `Data/README.md` describing schema and how to regenerate. | ⬜ | Agent 2 will load from this path |

**Deliverable:** `Data/` (or agreed path) contains L train stops + sequences; README describes schema.

---

## Workstream B: iOS App (Agent 2)

**Goal:** Native app that lets user pick L → destination, then shows distance / “X stops away” and (Phase 2) triggers alert when one stop away.

| # | Task | Status | Depends | Notes |
|---|------|--------|---------|--------|
| B1 | Create Xcode project: SwiftUI, iOS target, name e.g. TrainAwake. | ⬜ | — | Add to repo root or in `ios/` |
| B2 | Add Info.plist and capability for Location (and later Background Modes → Location). | ⬜ | B1 | Request “When In Use” first; “Always” if needed for background |
| B3 | Define app data models: `Stop` (id, name, lat, lon), `Line` / `Route` (id, name, stop sequences per direction). | ⬜ | — | Match schema from Agent 1 |
| B4 | Load stop/route data from Data/ (bundle JSON or plist). Use **mock data** (hardcoded L stops) until A4 is done. | ⬜ | A4 optional | So Agent 2 can build UI in parallel |
| B5 | Screen: Line picker (for MVP only “L” is fine). | ⬜ | B3, B4 | |
| B6 | Screen: Destination stop picker (list stops for selected line). | ⬜ | B5 | |
| B7 | “Start” / “Alert me one stop before” → start location updates. | ⬜ | B6 | Core Location, request permission if needed |
| B8 | Active screen: get device location; compute distances to stops; determine “closest stop” and “stops until destination”. | ⬜ | B7 | Use stop order for selected direction |
| B9 | Show “You are X stops away” or “Next stop is your stop!” on active screen. | ⬜ | B8 | |
| B10 | **Phase 2:** When “one stop away” (closest stop = stop before destination): trigger sound + haptics in-app. | ⬜ | B9 | |
| B11 | **Phase 2:** Enable background location; when one stop away in background, post local notification (sound + vibration). | ⬜ | B10 | UNUserNotificationCenter, custom sound optional |
| B12 | Permission copy: location and notification explanation strings (for App Store). | ⬜ | B11 | e.g. “So we can alert you one stop before your destination” |

**Deliverable:** App runs; user can pick L → destination → Start; sees distance; Phase 2: alert (in-app + notification) when one stop away.

---

## Workstream C: Integration & QA (Agent 3)

**Goal:** App uses real data; repo is runnable and documented; Phase 1–2 checklist done.

| # | Task | Status | Depends | Notes |
|---|------|--------|---------|--------|
| C1 | Ensure iOS app loads stop/route data from path produced by Agent 1 (replace mock if used). | ⬜ | A5, B4 | Fix path or schema if needed |
| C2 | Verify “one stop away” logic: e.g. simulate or document “when we are at stop X and destination is Y, alert fires”. | ⬜ | B10 | Can be manual test or short doc |
| C3 | Root README.md: project description, how to open in Xcode, run on simulator/device, how to regenerate data (link to Data/README). | ⬜ | A5, B12 | |
| C4 | Phase 1–2 checklist: tick off PLANNING.md Phase 1 and Phase 2 items; note any deferred (e.g. direction of travel). | ⬜ | C1, C2 | Paste checklist in README or here |

**Deliverable:** README up to date; integration verified; Phase 1–2 checklist completed.

---

## Dependency Overview

```
Agent 1 (Data)     Agent 2 (iOS)
    A1–A5    ───►      B4 (switch mock → real)
        \              B1–B3, B5–B12
         \         /
          \       /
           ▼     ▼
            Agent 3 (Integration)
               C1–C4
```

- **Agent 1** and **Agent 2** can work in parallel if Agent 2 uses mock data (B4) until A4/A5 exist.
- **Agent 3** runs after A5 and B12 (or when both streams are “done enough” for integration).

---

## Quick Reference: Which Agent Does What

| If you need… | Assign to |
|--------------|-----------|
| GTFS download, parsing, L train JSON, Data/ README | **Agent 1** |
| Xcode project, SwiftUI screens, Core Location, alerts, notifications | **Agent 2** |
| Wiring data into app, root README, Phase 1–2 checklist | **Agent 3** |
