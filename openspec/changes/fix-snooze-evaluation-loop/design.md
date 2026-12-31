# Design

## Loop path (confirmed from the log)

1. The background isolate sends `state_change` on each evaluation (`background_service.dart`).
2. The main isolate's event handler (`main.dart`) calls `markTablesUpdated([reminders])` for every event.
3. `watchAllReminders` emits, the reminder stream schedules `evaluateMonitoringState` (`monitoring_coordinator.dart`, 300 ms debounce).
4. Because a snooze is pending and no reminder is active, the fingerprint check is skipped, so `clearAll` runs again, and the cycle repeats.

## Changes

- `main.dart`: call `markTablesUpdated` only for events that change reminder data (`triggered`, and any snooze/dismiss event). Skip it for `state_change`.
- `monitoring_coordinator.dart`: in the empty-active path, call `clearAll` only when `_lastSyncedFingerprint` is not already empty. Remove the bypass that forces the path on every run when a snooze is pending. The watchdog state write stays unchanged, so the watchdog still arms.

## Out of scope

- Snooze scheduling, the watchdog, alarm sound and the alarm screen.

## Verification

- With a 2-minute snooze, `Reactivated` log lines should appear once per evaluation, not several times per second.
- The snooze still fires at its expiry.
