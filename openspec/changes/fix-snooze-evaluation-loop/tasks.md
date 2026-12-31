# Tasks

## 1. Loop fix

- [x] 1.1 In `lib/main.dart`, call `markTablesUpdated` only for events that change reminder data; skip it for `state_change`
- [x] 1.2 In `lib/core/services/monitoring_coordinator.dart`, in the empty-active path, call `clearAll` only when geofences are still registered; remove the snooze bypass of the fingerprint check
- [x] 1.3 `flutter analyze` on the changed files

## 2. Device verification

- [ ] 2.1 On the CPH2491, a 2-minute snooze: evaluations do not repeat several times per second
- [ ] 2.2 On the CPH2491, the snooze still fires at its expiry
