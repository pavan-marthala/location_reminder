# Spec Delta

## Purpose
While a snooze is pending, the app keeps monitoring stable and quiet, so a snooze can fire on time without the app repeating work.

## ADDED Requirements

### Requirement: No repeated monitoring evaluation during a snooze
While a snooze is pending and no reminder is active, the app SHALL NOT repeat the monitoring evaluation in a loop. Repeated evaluations SHALL happen only when reminder data or monitoring state actually changes.

#### Scenario: Snooze pending for several minutes
- **WHEN** a reminder is snoozed and nothing else changes
- **THEN** monitoring evaluations do not repeat continuously, and the snooze still fires at its expiry

### Requirement: Status events do not rewrite data
A background status event that does not change reminder data SHALL NOT mark the reminders table as updated.

#### Scenario: Background status heartbeat
- **WHEN** the background isolate reports a state change with no reminder change
- **THEN** the reminder watchers are not triggered
