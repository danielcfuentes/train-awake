# Train Awake — Implementation Plan (Consolidated)

> **Goal:** A working iOS MVP where a user picks the L train destination stop, taps "Start", and gets an alarm (sound + vibration + notification) when they are **one stop away** — even if the app is in the background/screen is off.

---

## Current State Assessment

### What's DONE

| Component | Status | Location |
|-----------|--------|----------|
| **L train data** (24 stops, coordinates, direction sequences) | Complete | `TrainAwake/TrainAwake/Resources/L_train.json` |
| **SwiftUI app shell** (Onboarding → LinePicker → StopPicker → ActiveAlarm) | Complete | `TrainAwake/TrainAwake/Features/` |
| **Data models** (Stop, Line, AlarmState) | Complete | `TrainAwake/TrainAwake/Models/` |
| **Data loader** (JSON + hardcoded fallback) | Complete | `TrainAwake/TrainAwake/Services/LineDataLoader.swift` |
| **Xcode project** (builds and runs) | Complete | `TrainAwake/TrainAwake.xcodeproj/` |

### What's STUBBED (not functional)

| Component | Problem | Location |
|-----------|---------|----------|
| **LocationService** (new) | Always returns `stopsAway = 3`; no CLLocationManager | `TrainAwake/TrainAwake/Services/LocationService.swift` |
| **OneStopAwayEngine** (new) | Always returns `(3, false)`; no proximity logic | `TrainAwake/TrainAwake/Services/OneStopAwayEngine.swift` |
| **AlertService** (new) | Only prints debug messages; no sound/haptics/notifications | `TrainAwake/TrainAwake/Services/AlertService.swift` |
| **AlarmOverlayView** | References `alertService.alarmPhase` which doesn't exist | `TrainAwake/TrainAwake/Features/ActiveAlarm/AlarmOverlayView.swift` |

### What EXISTS in Legacy (can be ported)

| Component | What it does | Location |
|-----------|-------------|----------|
| **LocationService** (legacy) | Full `CLLocationManager` with start/stop, delegate, auth handling | `TrainAwake/Services/LocationService.swift` |
| **StopProximityService** (legacy) | Computes closest stop, stops-away, one-stop-before with 300m threshold | `TrainAwake/Services/StopProximityService.swift` |
| **MonitoringState** (legacy) | Wires location updates → proximity evaluation → publishes state | `TrainAwake/Services/MonitoringState.swift` |

### Architectural Issue: Two Codebases

The repo has **two parallel structures** that need consolidation:

- **Legacy** (`TrainAwake/Services/`, `TrainAwake/Models/`, `TrainAwake/Views/`): Working location + proximity logic, but different model schema (`lat`/`lon` + `sequence` instead of `latitude`/`longitude`, references `Stop.location` that doesn't exist, uses `Route`/`RouteDirection` types).
- **New** (`TrainAwake/TrainAwake/`): Clean SwiftUI architecture with proper navigation, but all services are stubs.

**Decision: Port legacy logic INTO the new architecture.** The new structure is better organized. We adapt the legacy proximity/location code to work with the new models.

---

## Implementation Steps

### Phase 1: Consolidate & Implement LocationService

**File:** `TrainAwake/TrainAwake/Services/LocationService.swift`

**What to do:**
1. Keep the existing `LocationServiceProtocol` interface (other views depend on it).
2. Replace the stub internals with real `CLLocationManager` code (reference legacy `TrainAwake/Services/LocationService.swift`).
3. Add:
   - `CLLocationManager` with `desiredAccuracy = kCLLocationAccuracyBest`, `distanceFilter = 50`
   - `CLLocationManagerDelegate` for `didUpdateLocations` and auth changes
   - Permission request (`requestWhenInUseAuthorization`)
   - On each location update → call `OneStopAwayEngine.update()` → publish `stopsAway`
4. Add `requestAlwaysAuthorization()` support for background use.
5. Wire `startMonitoring(destination:line:)` to begin location updates and `stopMonitoring()` to stop them.

**Key difference from legacy:** The new `LocationService` must publish via Combine (`stopsAwayPublisher`) instead of callback closures, since `ActiveAlarmView` subscribes to it.

---

### Phase 2: Implement OneStopAwayEngine (Proximity Logic)

**File:** `TrainAwake/TrainAwake/Services/OneStopAwayEngine.swift`

**What to do:**
1. Port the core logic from legacy `StopProximityService.evaluate()`:
   - Given user location, destination stop, and ordered stops for the direction:
     - Find the closest stop (by distance from user location to each stop's coordinates).
     - If closest stop IS the destination and within 300m → at destination.
     - If closest stop is PAST the destination in sequence → past destination.
     - If closest stop is 1 stop before destination and within 300m → **one stop away** → trigger alarm.
     - Otherwise → X stops away.
2. Adapt to new models: Use `Stop.latitude`/`Stop.longitude` (not `lat`/`lon`), compute `CLLocation` from those.
3. Determine direction automatically: Compare which direction's sequence best matches user's movement (or let user pick direction in StopPicker).
4. When `isOneStopBefore == true` → call `AlertService.shared.triggerAlarm(destinationStopName:)`.

**Proximity threshold:** 300m (same as legacy). This accounts for above-ground station approaches. Can tune later.

**Direction detection (MVP approach):**
- When user picks a destination, determine which direction they'd be traveling based on which direction's stop sequence places the destination after the current closest stop.
- Simpler MVP: Let the user select direction (Toward 8 Av / Toward Canarsie) on the StopPicker screen.

---

### Phase 3: Implement AlertService (Sound + Haptics + Notifications)

**File:** `TrainAwake/TrainAwake/Services/AlertService.swift`

**What to do:**
1. **In-app alarm (foreground):**
   - Play a loud, repeating alarm sound using `AVAudioPlayer` (bundle a `.caf` or `.wav` alarm sound, or use system sound via `AudioServicesPlaySystemSound`).
   - Trigger continuous haptic feedback (`UIImpactFeedbackGenerator` or `CHHapticEngine` for a pattern).
   - Set `isAlarmRinging = true` so UI shows alarm state.

2. **Local notification (background):**
   - Request notification permission in onboarding (already partially wired).
   - When `triggerAlarm()` is called and app is in background:
     - Schedule immediate `UNNotificationRequest` with:
       - Title: "Train Awake"
       - Body: "One stop until [Destination Name]!"
       - Sound: `UNNotificationSound.defaultCritical` or custom alarm sound
       - Category with "Dismiss" and "Snooze" actions
   - Handle notification actions via `UNUserNotificationCenterDelegate`.

3. **Dismiss:** Stop sound, stop haptics, set `isAlarmRinging = false`.
4. **Snooze:** Dismiss, then re-trigger after 30 seconds via `DispatchQueue.main.asyncAfter`.

5. **Fix AlarmOverlayView:** Either add the `alarmPhase` enum to `AlertService` or simplify `AlarmOverlayView` to use existing `isAlarmRinging` publisher.

---

### Phase 4: Enable Background Location

**Files:** `Info.plist`, `LocationService.swift`

**What to do:**
1. Add `UIBackgroundModes` → `location` to Info.plist (if not already present).
2. Add `NSLocationAlwaysAndWhenInUseUsageDescription` to Info.plist.
3. In `LocationService`, set `manager.allowsBackgroundLocationUpdates = true` and `manager.pausesLocationUpdatesAutomatically = false` when monitoring is active.
4. Request "Always" authorization (with fallback to "When In Use").
5. Ensure `OneStopAwayEngine` and `AlertService` continue to work when app is backgrounded — the local notification path handles waking the user.

---

### Phase 5: Integration, Cleanup & Testing

**What to do:**
1. **Remove or archive legacy code:** Move `TrainAwake/Services/`, `TrainAwake/Models/`, `TrainAwake/Views/`, `TrainAwake/ContentView.swift`, and legacy `TrainAwake/TrainAwakeApp.swift` to an `_archive/` folder or delete them. They conflict with the new structure.
2. **Fix Xcode project references:** Ensure `TrainAwake.xcodeproj` only references files in `TrainAwake/TrainAwake/`.
3. **Test on device:**
   - Set destination to a known stop.
   - Walk/drive toward it (or use Xcode location simulation with a GPX file tracing the L train route).
   - Verify "X stops away" updates in real time.
   - Verify alarm fires when one stop away.
   - Verify notification fires when app is backgrounded.
4. **Battery:** Confirm location updates stop when user taps "Stop" or dismisses alarm.

---

## Data Flow (MVP)

```
User picks L train → picks destination stop → taps "Start"
    │
    ▼
LocationService.startMonitoring(destination, line)
    │  ← CLLocationManager.startUpdatingLocation()
    │  ← requestAlwaysAuthorization()
    │
    ▼ (on each location update)
OneStopAwayEngine.update(location, destination, line)
    │  ← Find closest stop by distance
    │  ← Compute stopsAway = destIndex - closestIndex
    │  ← Check if closestStop is 1 before dest AND within 300m
    │
    ├──► stopsAway → LocationService.stopsAwaySubject.send(N)
    │                    → ActiveAlarmView shows "You are N stops away"
    │
    └──► isOneStopBefore == true
              │
              ▼
         AlertService.triggerAlarm(destinationStopName:)
              │
              ├── Foreground: Play alarm sound + haptics
              │                Show AlarmOverlayView
              │
              └── Background: Post local notification
                              "One stop until [Stop]!"
                              Sound: alarm / critical
```

---

## Key Technical Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| **Architecture** | Use new SwiftUI structure, port legacy logic | New structure has proper navigation, Combine publishers, protocol-based services |
| **Proximity threshold** | 300 meters | Matches legacy; accounts for station approaches above ground |
| **Direction detection** | User selects direction (MVP) | Auto-detection requires tracking movement over time; manual selection is simpler and reliable |
| **Background alerts** | `UNLocalNotification` + background location mode | iOS requires local notifications to alert users when app is backgrounded |
| **Alarm sound** | System critical sound + haptics | Ensures it's loud enough to wake someone; critical sound bypasses Do Not Disturb |
| **Snooze** | 30-second delay, re-trigger | Short enough to still be useful on a train |
| **GPS underground** | Accept limitation for MVP | NYC subway is mostly underground; GPS works at above-ground stations and often has signal near station entrances. Future: use WiFi positioning or MTA beacon data |

---

## Underground GPS Challenge (NYC Specific)

This is the biggest technical risk. NYC subway is mostly underground → no GPS signal between stations.

**MVP mitigation:**
- GPS typically works at above-ground stations (outdoor portions of L train exist past Broadway Junction).
- Many underground stations have WiFi, and iOS can use WiFi positioning.
- The 300m threshold is generous enough that a brief GPS fix near a station entrance may suffice.
- Alert fires when *at* the stop before destination, giving the user time while the train travels to the next stop.

**Future improvements (post-MVP):**
- Use `CLVisit` or `CLCircularRegion` geofences around stations for lower battery usage.
- Integrate MTA real-time feed (GTFS-RT) to know which train the user is on and predict arrival.
- Use accelerometer + time between stops to estimate position underground.
- Support Transit app or Apple Maps transit data if available.

---

## File Changes Summary

| File | Action | Description |
|------|--------|-------------|
| `TrainAwake/TrainAwake/Services/LocationService.swift` | **Rewrite** | Replace stub with real CLLocationManager + Combine publishers |
| `TrainAwake/TrainAwake/Services/OneStopAwayEngine.swift` | **Rewrite** | Port proximity logic from legacy StopProximityService |
| `TrainAwake/TrainAwake/Services/AlertService.swift` | **Rewrite** | Add AVAudioPlayer, haptics, UNLocalNotification, snooze timer |
| `TrainAwake/TrainAwake/Features/ActiveAlarm/AlarmOverlayView.swift` | **Fix** | Align with actual AlertService API |
| `TrainAwake/TrainAwake/Features/StopPicker/StopPickerView.swift` | **Update** | Add direction picker (Toward 8 Av / Toward Canarsie) |
| `TrainAwake/TrainAwake/App/TrainAwakeApp.swift` | **Update** | Register UNNotificationCenter delegate, configure audio session |
| `Info.plist` | **Update** | Add background modes, always-location description |
| Legacy files (`TrainAwake/Services/`, `Models/`, `Views/`, etc.) | **Archive/Remove** | No longer needed after porting logic |

---

## Estimated Complexity

| Phase | Complexity | Notes |
|-------|-----------|-------|
| Phase 1: LocationService | Medium | CLLocationManager is well-documented; main work is Combine integration |
| Phase 2: OneStopAwayEngine | Medium | Core logic exists in legacy; adapting to new models is straightforward |
| Phase 3: AlertService | Medium-High | Sound + haptics + notifications + background handling has iOS-specific gotchas |
| Phase 4: Background Location | Low-Medium | Mainly Info.plist + a few lines in LocationService |
| Phase 5: Integration | Low-Medium | Cleanup + testing; may surface edge cases |

---

## Out of Scope (for MVP)

- Multiple subway lines (only L train)
- Transfers between lines
- Direction auto-detection
- Real-time train tracking (GTFS-RT)
- Android / cross-platform
- App Store submission
- Analytics or user accounts
- Express train handling
- Other cities
