# Agent 4 — Alerts & Background

**Role:** When the user is “one stop away,” trigger an alarm-style alert (sound + vibration) and a local notification so it works when the app is in the background. Enable background location so the app can evaluate proximity while backgrounded.

**Reference:** [PLANNING.md](../PLANNING.md) (Alerts when app is in background, Phase 2).

**Depends on:** Agent 2 (app shell), Agent 3 (location + one-stop-away state).

---

## Objective

- When `isOneStopAway` becomes true (from Agent 3’s logic):
  - **In foreground:** play a noticeable sound and trigger haptic feedback (e.g. alarm-style).
  - **In background:** show a **local notification** with sound and vibration so the user is woken or alerted.
- Enable **background location** so that location updates (and thus “one stop away” evaluation) continue when the app is backgrounded or the screen is off.
- Ensure the alert fires only once per “trip” (or document a simple cooldown so it doesn’t fire repeatedly at the same stop).

---

## Tasks

1. **AlertService**
   - Create `TrainAwake/Services/AlertService.swift` (or equivalent).
   - **In-app (foreground):**
     - Play a sound (e.g. system alarm or a short bundled audio file).
     - Trigger haptic feedback (e.g. `UIImpactFeedbackGenerator` with heavy or medium intensity, or a pattern).
   - **Notification (background):**
     - Use `UNUserNotificationCenter` to schedule a **local notification** immediately when the app detects “one stop away” (from Agent 3’s logic). Content: e.g. “Next stop is your stop!” or “Train Awake: Get ready to get off.”
     - Use a sound (default or custom) and ensure notification is delivered even when app is in background.
   - Request notification permission if not already (Agent 2 may have; if not, request when user first starts monitoring or at app launch).
   - Optional: **single-fire per destination**: once “one stop away” has triggered an alert, don’t trigger again until the user restarts monitoring or sets a new destination (Agent 3 may expose a “reset” when monitoring stops).

2. **Observe one-stop-away and trigger**
   - Wherever Agent 3 exposes `isOneStopAway` (e.g. view model, Combine, or callback): when it transitions to `true`, call AlertService to:
     - Trigger in-app sound + haptics (if app is in foreground).
     - Post the local notification (always, so it shows when backgrounded).
   - If app is in background, the location update will be delivered to the app (see below); run the same proximity logic and, if one stop away, call AlertService to schedule the notification.

3. **Background location**
   - In Xcode: enable **Background Modes** → **Location updates** for the app target.
   - In Info.plist: add the `UIBackgroundModes` key with `location` if not present.
   - In LocationService (or equivalent): when the user has “started” monitoring, configure `CLLocationManager` so it continues to receive location updates in the background (e.g. `allowsBackgroundLocationUpdates = true` when monitoring, and set `showsBackgroundLocationIndicator` per Apple’s guidelines).
   - Ensure the same “one stop away” logic runs on each location update in the background, and that posting the local notification works from the background (it does via `UNUserNotificationCenter`).

4. **Info.plist**
   - Add or update the **location usage description** to mention that location is used in the background to alert the user one stop before their destination (required for App Store).
   - Agent 5 may refine the copy; use a clear, short sentence for now.

5. **Testing**
   - Add a short note in README or in this brief: “Test on device; simulator is unreliable for location and background.” Optionally add a debug button to simulate “one stop away” for testing alerts without moving.

---

## Deliverables

- [ ] AlertService: in-app sound + haptics when one stop away (foreground).
- [ ] Local notification when one stop away (works when app is in background).
- [ ] Background location enabled and one-stop-away evaluated in background; notification fires.
- [ ] Info.plist updated (background mode, location usage if needed).
- [ ] Alert fires once per “monitoring session” or with a simple cooldown (no spam).

---

## Out of Scope (this agent)

- Snooze / dismiss UI (Agent 5).
- Direction of travel (Agent 5).
- App Store privacy copy and justification text (Agent 5).

---

## Handoff to Agent 5

- Agent 5 will add snooze/dismiss UX, direction handling, and polish copy (including App Store and privacy).
