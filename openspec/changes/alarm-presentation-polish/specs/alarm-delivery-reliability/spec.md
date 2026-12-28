# Spec Delta

## MODIFIED Requirements

### Requirement: Alarm is audible and visible without the UI process
The system SHALL present a high-priority full-screen alarm on arrival, with sound and vibration according to settings, even when the alarm screen is not open. Lock-screen presentation SHALL be limited to the alarm: launching the app normally while the device is locked must require unlock, and after an alarm is dismissed, snoozed, or completed the app must no longer present over the lock screen.

#### Scenario: Arrival while the app is not in the foreground
- **WHEN** a reminder triggers while the app is in the background or its process was killed
- **THEN** a full-screen alarm notification is shown and the configured alarm sound and vibration are played without requiring the user to open the app first

#### Scenario: Alarm over the lock screen
- **WHEN** an alarm fires while the device is locked
- **THEN** only the alarm surface (full-screen notification / alarm screen) is presented over the lock screen, and the rest of the app is not reachable without unlocking

#### Scenario: Normal launch while locked
- **WHEN** the user launches the app icon while the device is locked and no alarm is active
- **THEN** the app does not present over the lock screen and unlock is required first

#### Scenario: User opens the alarm screen
- **WHEN** the user opens the alarm screen after the alarm has already started
- **THEN** the alarm keeps playing without restarting or doubling the sound, and the screen exposes stop, complete, and snooze actions

#### Scenario: Alarm stopped or completed
- **WHEN** the user stops or completes the alarm
- **THEN** sound and vibration stop immediately on every path that may be playing them and no further alarm is produced for that reminder

## ADDED Requirements

### Requirement: Custom device-local alarm tone
The system SHALL let the user select an audio file stored on their device as the alarm tone (globally, and per reminder where a per-reminder tone is set). The alarm screen SHALL play the selected custom file in place of a bundled tone. The OS-delivered notification sound MAY remain the bundled default tone, and this limitation SHALL be communicated in the UI where the custom tone is chosen.

#### Scenario: Pick a custom tone
- **WHEN** the user picks an audio file from device storage in tone settings or reminder editing
- **THEN** the file is copied into app-private storage, remembered as the selected tone, and offered back for selection alongside the bundled tones

#### Scenario: Custom tone plays on alarm
- **WHEN** an alarm with a custom tone fires and the alarm screen opens
- **THEN** the custom file plays (looping) instead of a bundled tone, with vibration per settings

#### Scenario: Custom file unavailable
- **WHEN** the selected custom tone file no longer exists (deleted or storage cleared)
- **THEN** the alarm falls back to the bundled default tone without failing to sound
