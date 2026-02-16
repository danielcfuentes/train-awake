# Workstream 1: Data & GTFS

**Role:** Data / GTFS pipeline. You own transit stop data for the app.

**Parallel:** You can run at the same time as Agents 2, 3, and 4. Implement to **docs/CONTRACT.md** (file path and JSON schema). Do not wait for other agents.

**Scope:** Fetch and parse MTA GTFS, produce a consumable dataset for the **L train** (one line for MVP). No iOS UI; output is data files matching the contract.

---

## Objectives

1. Obtain MTA GTFS data (stops, routes, trips, stop_times).
2. Filter to the **L train** (route_id for L; use MTA GTFS naming).
3. Produce **stop order per direction** (e.g. Manhattan → Brooklyn vs Brooklyn → Manhattan).
4. Expose stops with: **id, name, latitude, longitude, sequence index, direction**.

---

## Tasks

- [ ] Add a way to get GTFS (download script or document download URL; e.g. [MTA GTFS](https://new.mta.info/developers)).
- [ ] Parse `stops.txt`, `stop_times.txt`, `trips.txt`, `routes.txt` to get L train stop sequence per direction.
- [ ] Output **L train stops** in a format the iOS app will use. Choose one:
  - **Option A:** JSON file (e.g. `TrainAwake/Resources/stops_l.json`) with array of `{ "id", "name", "lat", "lon", "sequence", "direction" }`.
  - **Option B:** Swift `Stop` model + a bundled JSON or hardcoded list; document the model in this repo so Agent 2 & 3 use the same shape.
- [ ] Document the **data contract**: exact property names and that “sequence” is per direction (so we know “previous stop” for “one stop away” logic).

---

## Data contract (use docs/CONTRACT.md)

- **File:** `TrainAwake/Resources/stops_l.json`.
- **Schema:** See CONTRACT.md — `{ "directions": [[Stop, ...], [Stop, ...]] }`; each Stop has `id`, `name`, `lat`, `lon`, `sequence` (0-based). Direction is implied by array index (0 vs 1).

---

## Out of scope

- Other subway lines (MVP = L only).
- Real-time arrivals or live vehicle position.
- iOS UI or Core Location.

---

## Deliverables

- Script or steps to refresh L train data from GTFS (optional but useful).
- `stops_l.json` (or equivalent) with L train stops and order per direction.
- Short `docs/data-contract.md` describing the JSON shape and how “one stop before” is derived (previous index in same direction).
