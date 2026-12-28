# Design

## Context

See proposal.md for motivation. Current state, verified on device (CPH2491, ColorOS):

- Single `MainActivity` hosts all Flutter routes. Lock-screen behavior is unconditional: manifest `showWhenLocked`/`turnScreenOn`, plus `onCreate` calls `setShowWhenLocked(true)`, `setTurnScreenOn(true)`, keyguard dismiss, and `FLAG_KEEP_SCREEN_ON`. Any launch of the activity while locked presents the full app unlocked.
- Alarm presentation is two-layer: `AlarmNotifier` (native) posts the alarm notification with channel sound from `res/raw/daybreak.mp3` at fence ENTER; Dart then claims exactly-once and `AlarmPage` (a GoRouter route) cancels the notification and loops Flutter-asset audio via `AlarmService`.
- `res/raw/daybreak.mp3` and `assets/audio/Daybreak.mp3` are bit-identical (same MD5, 916 KB each) — manually duplicated.
- Tone selection today: settings dropdown of 3 bundled asset paths (`SettingsService.selected_alarm_tone_path`), and a per-reminder `alarmTone` DB column defaulting to Daybreak. `AlarmService.playAlarm` only supports asset sources (`AssetSource` after stripping `assets/`).
- Onboarding location step sets `_hasRequestedLocation = true` synchronously in the button handler before dispatching the permission request (validation_page.dart); the rebuild flips `isInitial -> isDenied`, showing "Location permission was denied." + "Try Again" before the system dialog returns.
- Exact-alarm and full-screen-intent access are not onboarding steps today; exact alarms are surfaced in Background Protection (row + button) and prompted at snooze time, FSI only via system settings.

## Goals / Non-Goals

**Goals:**

- Lock-screen presentation is scoped to the alarm surface only, in both directions (alarm launches present; normal launches do not; presentation ends on dismiss/snooze/complete).
- One canonical copy of each bundled tone in source; native raw copy generated at build.
- Users can pick a device-local audio file as alarm tone (global + per-reminder), stored app-privately and played by the alarm screen, with bundled fallback.
- Onboarding never shows a permission error before the result returns, and the fresh-install requested set is audited to exactly the required permissions.

**Non-Goals:**

- Custom-tone OS notification sounds (channel sound stays bundled default; documented in UI).
- Changing the dual-layer alarm design (native post + Dart claim + AlarmPage takeover) — presentation polish only.
- iOS changes beyond keeping tone/onboarding code compilable.

## Decisions

### 1. Conditional lock-screen flags driven by a native pending-alarm signal

Remove `showWhenLocked`/`turnScreenOn` from the manifest and the unconditional `onCreate` calls (including global `FLAG_KEEP_SCREEN_ON` and unconditional keyguard dismiss). Instead:

- `AlarmNotifier.show()` writes a short-lived signal (`alarm_lock_ui_pending=<reminderId>` in `FlutterSharedPreferences`, same pattern as the existing pending geofence envelope) *before* posting the full-screen notification.
- `MainActivity.onCreate` and `onNewIntent` check the signal early: if present, apply `setShowWhenLocked(true)`, `setTurnScreenOn(true)`, `FLAG_KEEP_SCREEN_ON`, and request keyguard dismiss. This early-native check is required because a full-screen intent launching a cold activity must present over the lock screen before Dart runs.
- Dart clears the signal and disables the flags (`setShowWhenLocked(false)`, `setTurnScreenOn(false)`, clear `FLAG_KEEP_SCREEN_ON`) when the alarm is dismissed, snoozed, or completed (`AlarmPage` actions), and also clears it on normal resume-to-home if the alarm already ended elsewhere.

Alternatives: a dedicated `AlarmActivity` (cleanest isolation but a second Flutter engine/activity hosting mode and launch plumbing for one route — rejected for now); Dart-only flag toggling via MethodChannel (too late for cold FSI launches — rejected as sole mechanism, kept as the clear path).

### 2. One canonical tone source + build-time sync to `res/raw`

Keep bundled tones only under `assets/audio/`. Add a Gradle task in `android/app/build.gradle.kts` (`syncAlarmToneResources`, wired into `preBuild`) that copies the designated default tone (`Daybreak.mp3` → `daybreak.mp3`) into `src/main/res/raw/` before resource processing. Delete the hand-maintained `res/raw/daybreak.mp3` from source control (gitignore the generated path). The native channel and Flutter asset therefore cannot drift: editing the canonical file changes both.

Alternative: keep both copies and document them (rejected: exactly the drift risk that caused this item).

### 3. Custom tones: SAF pick → app-private copy → device-file playback

- Add the `file_picker` dependency; tone pickers (settings global tone, create/edit reminder tone) gain a "Custom file…" entry that invokes `FilePicker.platform.pickFiles(type: FileType.audio)`.
- The picked file is copied into `<app_support>/tones/<name>` (created if needed) and its absolute path is stored where asset paths are stored today, distinguished by path form: values starting with `assets/` are bundled; absolute paths are custom files.
- `AlarmService.playAlarm` plays bundled tones via `AssetSource` (unchanged) and custom tones via `DeviceFileSource`. Missing/unreadable custom files fall back to the bundled default (spec scenario).
- The native/Dart notification channel sound stays the copied bundled default. The picker UI copy states the alarm screen will use the custom sound while the heads-up notification uses the default tone. (Phase-2 option, explicitly deferred: writing the file into MediaStore ringtone space and a per-tone channel — rejected for this change due to scoped-storage/channel-immutability complexity.)

### 4. Permission-result timing in onboarding

In `validation_page.dart`, stop setting `_hasRequestedLocation` synchronously in the button handler. Set it only after the permission request completes (bloc result state consumed by the page), so `isInitial` remains true — and no error widget renders — while the system dialog is pending. Denied/permanently-denied copy renders only for returned statuses. Add a widget test that taps the button with a pending (never-completing) permission future and asserts no denied copy appears, then completes with denied and asserts the guidance appears.

### 5. Fresh-install permission audit as an acceptance test, not new prompts

Keep the onboarding permission set unchanged (location, notifications, battery exemption) unless the audit finds a gate that cannot work without exact-alarm/FSI grants: exact alarms already degrade gracefully (watchdog allow-while-idle + snooze dialog prompt) and FSI denial degrades to a heads-up notification, so neither is a hard onboarding gate; both remain surfaced in Background Protection (FSI row to be added alongside the existing exact-alarm row if the audit shows users cannot find it). The audit itself is a scripted device pass: uninstall → install → walk every onboarding step granting/denying each combination → verify truthful states at each step → create near reminder → trigger → snooze → kill → lock-screen alarm.

## Risks / Trade-offs

- [Cold FSI launch presents before `onCreate` signal check on some OEMs] → Signal is written by the receiver *before* posting the notification, and also checked in `onNewIntent`; worst case falls back to heads-up notification + tap, never a silent alarm.
- [User navigates away from AlarmPage to home while locked, re-exposing the app] → Flags are cleared on dismiss/snooze/complete; if the user backs out of the alarm page to home while locked, `didChangeAppLifecycleState`/route-pop handling clears flags too (treated like dismiss for presentation purposes; audio stop already handled in dispose).
- [Custom tone file is large or an unusual codec] → Copy with a size sanity bound at pick time; playback failure falls back to bundled default (existing try/catch path in AlarmPage) and logs the error.
- [Gradle sync task runs on machines without the canonical file] → Task fails the build loudly if the source tone is missing, rather than silently shipping a silent channel.
- [Removing global keyguard dismiss changes normal locked-launch UX] → Intended: normal launches while locked now require unlock (spec scenario); alarm launches still dismiss via the conditional path.

## Migration Plan

1. Ship native signal + conditional flags and Dart clear-path together in one build; no data migration (custom tone paths are additive values in existing prefs/column).
2. Gradle tone-sync task lands in the same build; delete the tracked `res/raw/daybreak.mp3` and gitignore the generated path.
3. Rollback: reverting restores unconditional flags (manifest + onCreate) and the tracked raw file; stored custom-tone paths degrade to bundled fallback if the reverting build lacks device-file playback — acceptable, no DB schema change involved.

## Open Questions

- Should the exact-alarm/FSI audits promote either permission into onboarding as a hard step, or keep both as diagnostics-only soft gates? Resolve from the fresh-install audit evidence (task group 5) without changing the spec contract either way.
