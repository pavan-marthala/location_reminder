# Tasks

## 1. Notification step logic

- [x] 1.1 In `_buildNotificationStep`, show "Allow Notifications" only when notifications are not granted; show "Allow Full-Screen Notifications" only when notifications are granted and full-screen is not; never fall through to "Allow Notifications" once notifications are granted
- [x] 1.2 In `_maybeAutoAdvance`, move from step 2 to step 3 when notifications and full-screen are both granted, using the same rule as the location step

## 2. Resume handling

- [x] 2.1 In `_onResumed`, after permission status and full-screen status are refreshed, call the same auto-advance check for step 2 as the bloc listener uses
- [ ] 2.2 Confirm that returning from full-screen settings with both permissions granted advances the user without a second tap

## 3. Background activity request

- [x] 3.0 In `_requestBatteryExemption`, remove the automatic fallback to battery settings that runs right after the request; re-read the real exemption status afterwards instead
- [x] 3.0b On the CPH2491: tap "Allow Background Activity", dismiss the system request, confirm no settings page opens and the action stays available

## 5. Resume position

- [x] 5.1 In `initState`, stop choosing the start page from the bloc state before it loads; resolve the first unmet permission step from live permission status, then jump the page to it
- [ ] 5.2 On the CPH2491: grant location, close and reopen during onboarding; confirm the page opens at the notification step, not the welcome or location step

## 4. Verification

- [x] 4.1 Run `flutter analyze` on the changed file and fix any new issues
- [ ] 4.2 On the CPH2491 from a fresh install: Allow Notifications, then Allow Full-Screen, then automatic advance with no second Allow Notifications (spec scenario 1)
- [ ] 4.3 On the CPH2491: full-screen granted from settings with notifications already granted advances automatically (spec scenario 2)
- [ ] 4.4 On the CPH2491: "Skip For Now" on the notification step still moves on without granting (spec scenario 4)
- [ ] 4.5 Location step still advances automatically after "Allow all the time" (no regression)
