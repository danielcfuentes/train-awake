# Agent 5 — Polish

**Role:** Improve UX and App Store readiness: direction of travel, snooze/dismiss, copy, and privacy/background-location justification.

**Reference:** [PLANNING.md](../PLANNING.md) (Phase 3, Challenges & Mitigations).

**Depends on:** Agent 3 (location + one-stop-away), Agent 4 (alerts + background).

---

## Objective

- **Direction of travel:** Don’t alert when the user is going the wrong way (e.g. one stop “before” destination in the opposite direction). Use stop sequence + optional movement heuristic.
- **Snooze / Dismiss:** When the alert fires, user can dismiss or snooze (e.g. “Remind me again in 30 seconds”).
- **Copy and strings:** Onboarding, permission prompts, and in-app text aligned with the plan (“One stop away. We’ve got you.” etc.).
- **App Store prep:** Privacy and battery copy; clear justification for background location in Info.plist and optionally in App Store description.

---

## Tasks

1. **Direction of travel**
   - Use the ordered stop list per direction (from Agent 1/3). Ensure “one stop away” is only true when the user’s **closest stop** is the stop *before* the destination **in the direction they’re traveling**.
   - If the app doesn’t yet have an explicit direction picker (Agent 2/3): add one when the user selects a destination (e.g. “Toward 8th Ave” vs “Toward Canarsie”) so we know which sequence to use.
   - Optional: infer direction from recent movement (e.g. last two locations): if moving toward destination stop order, use that direction; else don’t alert. If you add this, document it and keep a fallback to “user-picked direction” only.

2. **Snooze / Dismiss**
   - When the in-app alert fires (foreground): show a simple UI (e.g. modal or banner) with:
     - **Dismiss:** stop monitoring and clear the alert.
     - **Snooze:** schedule a follow-up alert (e.g. 30 seconds later) — one more notification or in-app reminder.
   - When the alert is a **notification** (background): use notification actions if desired (e.g. “Dismiss” / “Snooze” with `UNNotificationCategory` and `UNNotificationAction`). Snooze action can trigger a delayed local notification.
   - Ensure “Dismiss” (or “Stop”) stops location updates and clears the one-stop-away state so the alert doesn’t fire again until the user starts a new trip.

3. **Copy and strings**
   - Centralize or review:
     - Onboarding: “So we can alert you one stop before your destination.”
     - Permission: location and notification rationale.
     - Monitoring: “You are X stops away.” / “Next stop is your stop!” / “Get ready to get off.”
     - Notification body: “Next stop is your stop!” or “Train Awake: Get ready to get off.”
   - Tagline in app or about: “One stop away. We’ve got you.” (from PLANNING.md).

4. **Battery and privacy**
   - Add a short in-app note (e.g. in settings or onboarding): location is only used to alert before the user’s stop; no tracking or selling of data. Battery: we use location only while the alarm is active.
   - Info.plist: ensure **location usage description** clearly states background use: e.g. “Train Awake uses your location in the background to alert you one stop before your destination so you don’t miss your stop.”

5. **App Store**
   - Prepare (or document) for App Store review:
     - **Privacy:** location used only for one-stop-away alerts; not used for tracking or advertising.
     - **Background location:** justification as above (safety/convenience: don’t miss your stop).
   - Optional: add a placeholder App Privacy section or short privacy note in the repo for the developer to fill in when submitting.

---

## Deliverables

- [ ] Direction of travel: alert only when moving toward destination (or when user-selected direction matches).
- [ ] Snooze (e.g. 30 s) and Dismiss for both in-app and notification.
- [ ] Copy and strings updated (onboarding, monitoring, notification).
- [ ] Battery and privacy copy in app and Info.plist.
- [ ] App Store justification and privacy note documented.

---

## Out of Scope (this agent)

- Adding more subway lines (Phase 4).
- Real-time train positions or ETA.

---

## Notes

- If Agent 3 didn’t implement direction, implement “direction picker” and pass chosen direction into the proximity logic so “one stop before” uses the correct sequence.
- Keep snooze simple: one repeat after 30 seconds is enough for MVP.
