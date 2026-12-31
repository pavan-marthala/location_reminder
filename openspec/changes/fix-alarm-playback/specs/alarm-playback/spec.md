# Spec Delta

## Purpose
An alarm must sound continuously and show its screen when it triggers, whether the screen is locked or the app is in the background.

## ADDED Requirements

### Requirement: Continuous alarm sound
When an alarm triggers, the app SHALL play its tone continuously until the user dismisses or snoozes it, and SHALL NOT leave a gap with no sound while the notification is cancelled.

#### Scenario: Alarm with screen locked
- **WHEN** a reminder triggers while the screen is locked
- **THEN** the alarm tone plays continuously until the user acts on the alarm

### Requirement: Playback is not blocked by stale state
The tone service SHALL start playback based on the actual player state, not a cached flag.

#### Scenario: Second alarm after a stop
- **WHEN** an alarm has been dismissed and a new alarm triggers
- **THEN** the new alarm's tone plays
