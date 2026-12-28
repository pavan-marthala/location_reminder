# Proposal

## Why

Field verification of `harden-background-geofence-reliability` exposed four presentation/onboarding defects that the reliability work deliberately deferred: (1) the whole app — not just the alarm — is usable over the lock screen because `MainActivity` unconditionally sets `showWhenLocked`/`turnScreenOn` and dismisses the keyguard; (2) the default alarm tone is stored twice as bit-identical copies (`assets/audio/Daybreak.mp3` for Flutter audio and `res/raw/daybreak.mp3` for the native notification channel), inviting drift; (3) users can only pick from three bundled tones, not a sound file from their own device; (4) onboarding flashes a false "Location permission was denied" error the moment the request button is tapped, before the system dialog returns, and the permission set requested on a fresh install has never been audited end-to-end.

## What Changes

- **Alarm-only lock screen**: remove the global lock-screen flags from `MainActivity`/manifest. Lock-screen presentation (`showWhenLocked`, `turnScreenOn`, keyguard dismiss, `FLAG_KEEP_SCREEN_ON`) is applied only when the activity is launched by/for an alarm (detected early via a native pending-alarm signal) and cleared when the alarm is dismissed, snoozed, or completed. Normal launches while locked must require unlock.
- **Single-source alarm tones**: keep one canonical copy of each bundled tone in the repo (Flutter assets) and sync the default tone into `res/raw/` at build time via a Gradle task, so the native notification channel and Flutter audio can never drift. **BREAKING** (build only): `res/raw/daybreak.mp3` is no longer hand-maintained.
- **Custom ringtone from device storage**: users can pick an audio file from their device (system file picker / SAF) as the alarm tone, globally and/or per reminder (the `alarmTone` field already exists). The picked file is copied into app-private storage and played by `AlarmPage`/`AlarmService` via device-file source. The OS notification sound remains the bundled default (documented limitation: arbitrary file URIs are not reliable channel sounds under scoped storage).
- **Onboarding permission accuracy**: fix the location-step false-denied flash (error state must appear only after the permission result returns, never optimistically on tap), then audit the fresh-install flow end-to-end: uninstall → reinstall → onboarding must request exactly the required set (location initially, then "Allow all the time" via Settings, notifications, battery exemption; exact-alarm and full-screen-intent surfaced in Background Protection with clear copy) with no spurious errors and no missing gates.

## Capabilities

### New Capabilities
<!-- None: this change refines capabilities introduced by harden-background-geofence-reliability. -->

### Modified Capabilities
- `alarm-delivery-reliability`: alarm presentation over the lock screen is restricted to the alarm surface; users can select a custom device-local tone that the alarm screen plays.
- `background-execution-readiness`: onboarding reports permission states truthfully (no false-denied flash) and the fresh-install permission set is audited against requirements (location always, notifications, battery exemption, exact alarms, full-screen intent).

## Impact

- Native Android: `MainActivity.kt` (conditional lock-screen flags, pending-alarm signal read in `onCreate`/`onNewIntent`), `AndroidManifest.xml` (remove global `showWhenLocked`/`turnScreenOn`), `AlarmNotifier.kt` (writes the pending-alarm signal; cleared by Dart on dismiss/snooze/complete), `android/app/build.gradle.kts` (tone sync task).
- Dart: `main.dart` / `AlarmPage` (clear signal on dismiss/snooze/complete), `AlarmService` (`DeviceFileSource` for custom files), `SettingsService` + settings page tone picker (custom file entry), `validation_page.dart` (permission-result timing fix), `BackgroundProtectionPage` (exact-alarm/full-screen rows already present for exact alarms; add FSI row if audit requires).
- Assets/build: canonical tones under `assets/audio/`; generated `res/raw/daybreak.mp3` removed from source control semantics (generated at build).
- Dependencies: add a file-picker package (e.g. `file_picker`) for SAF selection; no other new dependencies.
- Data: custom tone files stored under app files directory; `alarmTone` column/prefs store either a bundled asset path or an app-private file path (distinguished by prefix).
- Out of scope: per-tone native notification channels for custom files (documented limitation above); the deferred 7.2 travel test and 7.6 PSS compare from `harden-background-geofence-reliability`.
