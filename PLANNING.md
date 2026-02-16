# Train Awake — Planning Document

## Problem & Value Proposition

**Problem:** In New York (and similar cities), riders often fall asleep or get distracted on trains and miss their stop, leading to wasted time, stress, and sometimes unsafe situations late at night.

**Solution:** An iOS app that uses the user’s location to alert them (sound, vibration, notification) when they are **one stop away** from their chosen destination, so they can wake up or refocus in time.

**Value:** “Never miss your stop again” — especially useful for:
- Commuters who nap on long rides
- Night owls / late-night riders
- People who zone out with phones or books
- Anyone on unfamiliar lines who doesn’t know the stops

---

## Core Features (MVP)

| Feature | Description |
|--------|-------------|
| **Set destination stop** | User picks a transit line and a destination stop (e.g. “L train → 8th Ave”). |
| **One-stop-away alert** | When the app detects the user is one stop before their destination, it triggers an alarm-style alert. |
| **Alert types** | Sound (ring/tone), vibration (buzz), and push-style notification so it works even if the app is in background. |
| **Location-based logic** | Use device location (GPS / WiFi / cell) to infer proximity to stations and direction of travel. |
| **Background operation** | App must work when screen is off or app is in background (iOS constraints apply). |

---

## Technical Considerations

### 1. **Platform & stack**
- **iOS** (Swift / SwiftUI recommended for a new app).
- Consider **React Native** or **Expo** only if you need Android later and want one codebase; for “iOS first” and best battery/location behavior, native iOS is simpler.

### 2. **Location**
- **Core Location** (CLLocationManager): continuous location updates when the “alarm” is active.
- **Significant location changes** vs **standard location**: balance accuracy (knowing which stop you’re at) vs battery. May need “high accuracy” or “best” when alarm is on, then reduce when not.
- **Background location**: iOS allows background location for navigation/location-based apps but requires clear justification and user permission; Apple may ask for a short justification in App Store review.

### 3. **Transit / station data**
- You need a list of **stops and their coordinates** (and optionally which line they belong to).
- Options:
  - **MTA GTFS** (NYC): public GTFS data for subway and many buses; includes stop lat/lon and stop sequences per route. [MTA GTFS](https://new.mta.info/developers).
  - **OneBusAway**, **Transit**, or other APIs if you want real-time arrivals; for “one stop away” you may only need static stop positions and order.
- **“One stop away”** can be implemented by:  
  - Knowing the sequence of stops on a line (e.g. 1, 2, 3, 4, 5…).  
  - When the user’s location is closest to the stop *before* their destination, trigger the alert.  
  - Direction of travel (which end of the line) matters: same stop order in both directions but “next stop” depends on direction.

### 4. **Detecting “at a stop” vs “one stop before”**
- **Option A – Distance:** If user is within ~X meters of station B and their destination is station C, and B is the stop before C in the correct direction → trigger.
- **Option B – Movement + sequence:** Track recent movement along the line; when they’ve just left “current stop” and “next stop” is their destination → trigger (so they get the alert while between stops).
- **Option C – Simpler:** Trigger when they are *at* the stop before their destination (easier to implement, might feel a bit late for fast express trains).

Start with a simple distance + stop-order rule; refine with movement/direction later.

### 5. **Alerts when app is in background**
- **Local notifications** (UNUserNotificationCenter): can fire at a specific time or when triggered by app logic. For “one stop away” you need the app (or a background task) to decide *when* to show the notification.
- **Background modes**: enable “Location updates” so the app can still evaluate location and post a local notification when the condition is met.
- **Sound / vibration**: notification can play a custom sound and trigger vibration; in foreground you can use Audio + haptics for a stronger “alarm” feel.

### 6. **Battery & privacy**
- Continuous location can drain battery; use the most efficient accuracy that still distinguishes stops (often a few hundred meters).
- Privacy: be explicit that location is only used to alert before the user’s stop; no tracking or selling of location data.

---

## Data You’ll Need

- **Stops:** id, name, lat, lon, line(s), sequence per route/direction.
- **Routes / lines:** which stops belong to which line and in what order (per direction).
- Source: MTA GTFS (e.g. `stops.txt`, `stop_times.txt`, `trips.txt`, `routes.txt`) or a preprocessed JSON/database you build from GTFS.

---

## User Flow (MVP)

1. **Onboarding / permissions**  
   Request location (always or “while using”) and notification permissions, with a short explanation (“So we can alert you one stop before your destination”).

2. **Set alarm**  
   - Choose line (e.g. L, 1, A).  
   - Choose destination stop (e.g. 8th Ave).  
   - Optionally choose direction (Uptown/Downtown, Brooklyn/Manhattan, etc.) if needed.  
   - Tap “Start” or “Alert me one stop before”.

3. **Active state**  
   - App (or background task) monitors location.  
   - When condition “one stop before destination” is true → trigger:  
     - Local notification (sound + vibration),  
     - and/or in-app alarm if app is open.

4. **After alert**  
   - User can dismiss, snooze (e.g. “remind me again in 30 seconds”?), or stop the alarm.  
   - Option to “Stop monitoring” until they set a new destination.

---

## Challenges & Mitigations

| Challenge | Mitigation |
|-----------|------------|
| **Underground = no GPS** | Subway is often underground; GPS may be lost. Use last surface location + time/heuristics (e.g. “we were moving toward X, next logical stop is Y”), or rely more on “resurface” at the stop. Some apps use Bluetooth beacons in stations (if MTA has them); otherwise set expectation that accuracy is best above ground. |
| **Battery** | Limit high-accuracy to “alarm active” only; use significant-change or reduced accuracy when possible. |
| **App Store approval** | Background location must be justified; clear UI and privacy policy help. |
| **Multiple lines / transfers** | MVP: single line, single destination. Later: support “from A to B” with one or more transfers and alert before each critical stop. |
| **Wrong direction** | Use stop sequence per direction; only trigger when movement is toward destination (optional v2). |

---

## Phases / Milestones

### Phase 1 – Proof of concept
- [ ] Load MTA stop data (one line, e.g. L) with coordinates and stop order.
- [ ] Simple iOS app: pick a line and destination stop.
- [ ] In foreground only: get device location, compute distance to stops, show “You are X stops away” or “Next stop is your stop!”.
- [ ] No background yet; validate logic and data.

### Phase 2 – Alerts
- [ ] When “one stop away” (by distance/order): trigger sound + vibration (in-app).
- [ ] Add local notification so alert can fire when app is in background (background location enabled).
- [ ] Test on device (simulator is poor for location).

### Phase 3 – Polish
- [ ] Direction of travel so you don’t alert when going the wrong way.
- [ ] Snooze / dismiss UX.
- [ ] Battery and permission copy; App Store prep (privacy, justification for background location).

### Phase 4 – Scale (optional)
- [ ] All NYC subway lines (and/or buses from GTFS).
- [ ] “From A to B” with transfers.
- [ ] Optional: other cities if you have GTFS or similar.

---

## Name & positioning

- **Train Awake** (or similar) — “Wake up before your stop.”
- Tagline idea: “One stop away. We’ve got you.”

---

## Next Steps

1. **Confirm scope:** MVP = one line (e.g. L), one destination, one-stop-away alert with sound + notification.  
2. **Get MTA GTFS** and parse at least one line’s stops + order.  
3. **Scaffold iOS app:** SwiftUI, Core Location, basic “pick stop → show distance” screen.  
4. **Implement “one stop away”** logic and in-app alert, then add background + notification.

If you want, next we can break Phase 1 into a concrete task list (e.g. “Parse GTFS stops for L train”) or sketch the iOS project structure (views, services, data models).
