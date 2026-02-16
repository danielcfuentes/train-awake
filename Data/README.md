# Data

L train stop data for Train Awake (Agent 1 schema). Agent 3 loads `l_train_stops.json` from the app bundle or from this folder.

**Format:** Route with `id`, `name`, `directions: [Direction]`. Each Direction has `id`, `name`, `stops: [Stop]` (ordered). Each Stop has `id`, `name`, `latitude`, `longitude`.

**Source:** Fallback data for development; production data should be generated from MTA GTFS per Agent 1 brief. Replace this file or point the app at GTFS-derived output.
