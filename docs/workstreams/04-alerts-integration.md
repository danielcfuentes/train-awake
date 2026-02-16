# Workstream 4 — Alerts, notifications & background

**Agent 4 deliverables.** Integrate these into the Train Awake app (Agent 2 shell + Agent 3 location).

---

## What was implemented

### 1. AlertService (`TrainAwake/Services/AlertService.swift`)

- **triggerAlarm(destinationStopName: String?)**  
  Called by OneStopAwayEngine when user is one stop before destination.  
  - **Foreground:** Plays alarm sound (bundled `alarm_sound.wav`/`.caf` or system sound), haptics, sets `alarmPhase = .ringing`.  
  - **Background:** Schedules a local notification with title “Train Awake” and body “One stop until [Stop name]. Get ready to get off.”
- **dismiss()** — Stops sound, clears alarm state.
- **snooze()** — Re-triggers alarm after 30 seconds.
- **requestNotificationPermission()** — Call from onboarding (or before first Start).
- **registerNotificationCategory()** — Call at app launch so notification actions (Dismiss / Snooze) work.

### 2. Alarm overlay UI (`TrainAwake/Features/ActiveAlarm/AlarmOverlayView.swift`)

- SwiftUI overlay for when `alertService.alarmPhase == .ringing`.
- Shows “Alarm!” and “One stop until [stop]” with **Dismiss** and **Snooze (30s)** buttons.

### 3. Info.plist (permissions & background)

- **NSLocationWhenInUseUsageDescription** / **NSLocationAlwaysAndWhenInUseUsageDescription** — Copy from PLANNING.
- **UIBackgroundModes** → `location` — So location updates continue in background and OneStopAwayEngine can call `triggerAlarm()`; AlertService then posts the local notification.

### 4. Notification copy

- In-app: “Alarm!”, “One stop until [Stop name]”.
- Notification: title “Train Awake”, body “One stop until [Stop name]. Get ready to get off.” (tagline from PLANNING).

---

## Integration steps (for the app shell)

1. **Xcode project**
   - Add `AlertService.swift` and `AlarmOverlayView.swift` to the target.
   - Ensure **Background Modes → Location** is enabled (or merge the provided `Info.plist` keys into the project’s Info.plist).
   - Request notification permission in onboarding; call `alertService.requestNotificationPermission()`.
   - In `@main` or App init, call `alertService.registerNotificationCategory()`.

2. **Active alarm screen**
   - Add an `@StateObject` or injected `AlertService` and overlay the content with:
     ```swift
     ZStack {
         // existing “Monitoring… X stops away” content
         if case .ringing = alertService.alarmPhase {
             AlarmOverlayView(alertService: alertService, destinationStopName: destination?.name)
                 .transition(.opacity)
         }
     }
     ```
   - When OneStopAwayEngine determines “one stop before”, it calls `alertService.triggerAlarm(destinationStopName: destinationStop?.name)`.

3. **Optional: bundled alarm sound**
   - Add `alarm_sound.wav` (or `.caf`) to the app bundle so the alarm is more noticeable. If missing, AlertService falls back to system sound 1007.

---

## Dependencies

- **Agent 2:** AlertService interface and Active alarm screen (to overlay AlarmOverlayView and hold AlertService).
- **Agent 3:** OneStopAwayEngine calls `AlertService.triggerAlarm(destinationStopName:)` when one stop before; no change to that contract.

---

## Done criteria (Workstream 4)

- [x] AlertService: triggerAlarm() = sound + haptics + in-app “Alarm!” state; local notification when triggered in background.
- [x] Dismiss and Snooze wired to UI (AlarmOverlayView) and to notification actions.
- [x] Background mode for location documented; Info.plist includes `UIBackgroundModes` → location.
- [x] Notification permission and user-facing copy (Info.plist + in-app/notification strings).
