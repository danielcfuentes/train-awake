# Agent 1 — Data / GTFS

**Role:** Produce MTA transit stop data for the L train (one line) with coordinates and stop order so the app can compute “one stop away.”

**Reference:** [PLANNING.md](../PLANNING.md) (Data You’ll Need, Transit/station data, Phase 1).

---

## Objective

Deliver a parsed, in-repo representation of **one subway line (L train)** with:

- Every stop’s **id**, **name**, **latitude**, **longitude**
- **Stop order** per direction (e.g. Manhattan → Brooklyn and Brooklyn → Manhattan)

The rest of the app will use this to find the user’s closest stop and the stop before their destination.

---

## Tasks

1. **Obtain MTA GTFS**
   - Use MTA’s static GTFS: https://new.mta.info/developers
   - Download the subway GTFS (e.g. combined NYCT + MTA bus, or subway-only if available). You may use a script (e.g. Python or Swift) to fetch and unzip.

2. **Identify the L train in GTFS**
   - In `routes.txt`: find the route that represents the **L** (e.g. route_id like `L` or similar).
   - In `trips.txt`: get `trip_id`s for that route. Note direction (e.g. `direction_id` or trip headsign).
   - In `stop_times.txt`: for selected trip(s), get ordered `stop_id` and `stop_sequence`.
   - In `stops.txt`: get `stop_id`, `stop_name`, `stop_lat`, `stop_lon` for each stop.

3. **Build two ordered stop sequences for L**
   - **Direction A** (e.g. 8 Av → Canarsie): ordered list of stops.
   - **Direction B** (e.g. Canarsie → 8 Av): ordered list of stops.
   - Each stop must have: `id`, `name`, `latitude`, `longitude`, and position in sequence.

4. **Persist in repo**
   - Prefer **Swift Codable models** in the iOS app (e.g. `Data/Models/` or `TrainAwake/Data/`) so Agent 2/3 can use them directly, **or**
   - Output **JSON** in a `Data/` folder (e.g. `Data/l_train_stops.json`) with a clear schema. If you use JSON, add a short README in `Data/` describing the format.
   - Schema suggestion:
     - `Route`: `id`, `name`, `directions: [Direction]`
     - `Direction`: `id` or `name`, `stops: [Stop]` (ordered)
     - `Stop`: `id`, `name`, `latitude`, `longitude` (and optionally `sequenceIndex`)

5. **Document**
   - In `Data/README.md` (or same folder as the file): how the data was generated (GTFS source, date, script if any), and how to regenerate for another line later.

---

## Deliverables

- [ ] Folder `Data/` at repo root (or under iOS project if that’s the convention).
- [ ] L train stops with coordinates and order for **both directions** (Swift types or JSON).
- [ ] Short README in `Data/` explaining format and source.

---

## Out of Scope (this agent)

- Other subway lines (Phase 4).
- Real-time arrivals or live vehicle positions.
- iOS UI or location logic (those are other agents).

---

## Acceptance Criteria

- Another agent (or developer) can load the L train’s stops and ordered sequences without parsing raw GTFS.
- Each stop has a stable `id`, `name`, and `latitude`/`longitude`.
- The “stop before” any given destination is unambiguous from the ordered list per direction.
