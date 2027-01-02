# Tasks

## 1. Playback fixes

- [x] 1.1 `alarm_page.dart`: start the looping tone before cancelling the notification
- [x] 1.2 `alarm_service.dart`: check the player state instead of the cached flag; log failures with `[ALARM]`
- [x] 1.3 `flutter analyze` on the changed files

## 2. Device verification

- [ ] 2.1 Alarm with screen locked: tone plays continuously until dismissed (scenario 1)
- [ ] 2.2 Dismiss one alarm, then trigger another: tone plays (scenario 2)
- [ ] 2.3 Logs show no `[ALARM]` failure lines during a normal alarm
