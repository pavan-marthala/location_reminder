# Proposal

## Why

While a snooze is pending, the app re-runs the monitoring evaluation about three times per second. Each run reads all reminders, rewrites the native watchdog state, and clears geofences. The loop is self-feeding: the background isolate emits a `state_change` event on each run, the main isolate treats every event as a database change, and the reminder stream then starts another run. Each cycle also keeps the device busy during a snooze, which can delay or drop the snooze alarm.

## What Changes

- Only events that change data mark the reminders table as updated. A `state_change` event alone does not.
- When no reminder is active and a snooze is pending, the monitoring evaluation does not clear geofences again if they are already cleared. The watchdog state is still written.

## Capabilities

### New Capabilities
- `snooze-monitoring`: a pending snooze keeps monitoring quiet and stable, with no repeated work while nothing has changed.

### Modified Capabilities
<!-- None. -->

## Impact

- `lib/main.dart`: the isolate event handler.
- `lib/core/services/monitoring_coordinator.dart`: the evaluation's empty-active path.
- No change to snooze scheduling, the watchdog, alarm playback, or the alarm screen.
