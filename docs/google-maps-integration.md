# Google Maps integration — destination → route stops

Users can **enter their destination** (address or place) instead of picking a line and stop. The app uses **Google Directions API (transit mode)** to get the route and then uses those **transit stops** for the “one stop away” alarm.

---

## Why use Google Maps

- **Simpler UX:** User types “Times Square” or “123 Main St” instead of choosing line + stop.
- **Works for any route:** Any line, transfers, bus + subway — Google returns the legs and stops.
- **Same alarm logic:** We still get an ordered list of stops; we alert when the user is one stop before their **get-off stop** (last transit stop in the route).

---

## Flow

1. **User** enters destination (e.g. place name or address). Optionally origin (default: current location).
2. **App** calls **Google Directions API** with:
   - `origin`: current location (lat/lng) or user-selected start
   - `destination`: the place/address they entered
   - `mode=transit`
3. **API response** includes `routes[0].legs[].steps[]`. Each step can have `transit_details`:
   - `departure_stop` — name, location (lat/lng)
   - `arrival_stop` — name, location (lat/lng)
   - `line` — line name, etc.
4. **We build** an ordered list of stops:
   - For each transit step: add `departure_stop` then `arrival_stop` (dedupe if same as previous).
   - Result: `[Stop, Stop, ...]` in trip order, same shape as our contract (`id`, `name`, `lat`, `lon`, `sequence`).
5. **Destination stop** = last stop in that list (where they get off).
6. **“One stop away”** = user’s location is at the **second-to-last** stop in the list (the stop before they get off).
7. **TripMonitor** can accept this list instead of (line + directionId): e.g. `startMonitoring(orderedStops: [Stop], destinationStopId: String)` or reuse the same contract with a single “direction” of length 1 (this trip’s stops).

---

## API and security

- **API:** [Directions API](https://developers.google.com/maps/documentation/directions) (transit mode) or [Routes API](https://developers.google.com/maps/documentation/routes/transit-route) (newer).
- **API key:** Required. **Do not hardcode.** Use a config file or environment variable, and restrict the key (iOS app bundle ID, Directions API only) in Google Cloud Console.
- **Cost:** Directions API has a free tier; beyond that, billable. Consider caching routes for the same origin/destination.

---

## Data shape (same as contract)

Stops from Google can be mapped directly to our `Stop` type:

- `id` — use a stable id (e.g. `place_id` from the stop, or hash of name+lat+lon).
- `name` — from `departure_stop.name` / `arrival_stop.name`.
- `lat`, `lon` — from `departure_stop.location` / `arrival_stop.location`.
- `sequence` — 0-based index in the ordered trip list.

So **TripMonitor** can be extended to support:

- **Existing:** `startMonitoring(destinationStopId: String, directionId: Int)` using bundled `stops_l.json` (one line, two directions).
- **Google:** `startMonitoring(orderedStops: [Stop], destinationStopId: String)` where `orderedStops` is the list we built from the Directions response; destination is the last stop (or the stop id we assigned to the last stop).

The “one stop away” logic is unchanged: current stop = nearest in the list; one stop away = (current stop is the stop right before the destination in that ordered list).

---

## Implementation (in this repo)

- **Contract:** `docs/CONTRACT.md` — TripMonitor has two entry points: `startMonitoring(destinationStopId:directionId:)` for line+stop, and `startMonitoring(orderedStops: [Stop], destinationStopId: String)` for Google route.
- **Swift service:** `TrainAwake/Services/GoogleDirectionsService.swift` — `fetchTransitStops(originLat:originLon:destination:) async throws -> (orderedStops: [Stop], destinationStopId: String)`. Parses Directions API transit steps into `[Stop]`.
- **Models:** `TrainAwake/Models/Stop.swift`. **API key:** See `TrainAwake/Resources/README-API-Key.md`; use `Config.plist` (from `Config.example.plist`), add to `.gitignore`.

**UI flow:** Enter destination → current location as origin → `GoogleDirectionsService.fetchTransitStops(...)` → `tripMonitor.startMonitoring(orderedStops: destinationStopId:)` → same alert logic.

---

## Implementation order

1. **MVP (current):** Line + stop picker, GTFS L train data, TripMonitor with `stops_l.json`.
2. **Next:** Add “Enter destination” UI; call Directions API (transit); parse steps into `[Stop]`; add `startMonitoring(orderedStops:destinationStopId:)` (or equivalent); reuse same alert and location logic.

---

## References

- [Directions API – transit](https://developers.google.com/maps/documentation/directions/get-directions#transit)
- [TransitDetails](https://developers.google.com/maps/documentation/directions/get-directions#TransitDetails) (departure_stop, arrival_stop, line, etc.)
- Restrict API key: [Google Cloud Console](https://console.cloud.google.com/) → APIs & Services → Credentials → restrict by API (Directions) and by iOS app.
