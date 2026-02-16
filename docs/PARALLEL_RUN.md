# Run All Agents in Parallel

Open **4 separate Cursor Composer/Agent chats** and paste **one of the prompts below into each**. Run all 4 at the same time; they implement to the shared contract and do not block each other.

---

## Chat 1 — Agent 1 (Data & GTFS)

Copy and paste this into the first agent chat:

```
You are Agent 1 for the Train Awake project. Work in parallel with the other agents.

1. Read the shared contract: docs/CONTRACT.md
2. Execute the workstream: docs/workstreams/01-data-gtfs.md

Deliverables: produce TrainAwake/Resources/stops_l.json matching the JSON schema in CONTRACT.md (L train stops, two directions, each stop with id, name, lat, lon, sequence). Add a script or steps to refresh from MTA GTFS if possible. Document the data contract in docs/data-contract.md.

Do not implement iOS UI or location logic. Stay within your scope.
```

---

## Chat 2 — Agent 2 (iOS app shell)

Copy and paste this into the second agent chat:

```
You are Agent 2 for the Train Awake project. Work in parallel with the other agents.

1. Read the shared contract: docs/CONTRACT.md
2. Execute the workstream: docs/workstreams/02-ios-app-shell.md

Use the Swift types and file paths from CONTRACT.md (Stop, LTrainData, stops_l.json). If stops_l.json doesn't exist yet, add the placeholder from CONTRACT.md so the app builds. Create or integrate TripMonitor with the interface from CONTRACT.md (startMonitoring(destinationStopId:directionId:), stopMonitoring(), currentStop, stopsAwayFromDestination, isOneStopAway)—use a stub that returns placeholder values if the real implementation isn't there yet.

Do not implement Core Location, "one stop away" logic, or sound/notifications. Stay within your scope.
```

---

## Chat 3 — Agent 3 (Location & one-stop-away logic)

Copy and paste this into the third agent chat:

```
You are Agent 3 for the Train Awake project. Work in parallel with the other agents.

1. Read the shared contract: docs/CONTRACT.md
2. Execute the workstream: docs/workstreams/03-location-logic.md

Implement TripMonitor to the exact interface in CONTRACT.md. Load stops from TrainAwake/Resources/stops_l.json (LTrainData). Implement "nearest stop" and "one stop before destination" so currentStop, stopsAwayFromDestination, and isOneStopAway are correct. Plug into the Active screen so it shows real "X stops away" or "Next stop is your stop!". If the app shell or stops_l.json doesn't exist yet, create the minimal structure needed to implement your logic.

Do not implement sound, haptics, or local notifications. Stay within your scope.
```

---

## Chat 4 — Agent 4 (Alerts & integration)

Copy and paste this into the fourth agent chat:

```
You are Agent 4 for the Train Awake project. Work in parallel with the other agents.

1. Read the shared contract: docs/CONTRACT.md
2. Execute the workstream: docs/workstreams/04-alerts-integration.md

Observe TripMonitor.isOneStopAway from the contract. When it becomes true: play in-app sound + haptics (foreground), and post a local notification (foreground or background). Implement one-shot per monitoring session so we don't spam. Ensure UIBackgroundModes includes location and that the existing location service can run in background. Do not change how isOneStopAway is computed.

Do not implement location or stop logic. Stay within your scope.
```

---

## After all four finish

1. Merge or copy each agent’s changes into one tree.
2. Resolve conflicts: keep Agent 3’s full `TripMonitor` implementation; ensure Agent 2’s UI uses it and Agent 4’s alert layer still compiles.
3. Build and run on a device; test the full flow.
