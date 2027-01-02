# Design

## Current behaviour (root cause)

All in `validation_page.dart`:

1. `_buildNotificationStep` decides the button from two inputs: `!bloc.state.isNotificationPermissionGranted` and `_canUseFullScreenIntent`.
2. `needsFullScreen` is true only when notifications are granted and full-screen is not. When both are granted, `needsFullScreen` is false and the code falls through to the "Allow Notifications" button.
3. Tapping that button calls `requestNotificationPermission`. Android returns "granted" at once with no dialog, the bloc state does not change, so the `BlocListener` does not fire, and nothing happens.
4. `_maybeAutoAdvance` (which moves step 2 to step 3) runs only inside the `BlocListener`, and only when the notification, location or error flags change. `_onResumed` auto-advances only from step 1. So after returning from full-screen settings with both permissions granted, nothing moves the user on.

## Target behaviour

- Step 2 treats "notifications granted AND full-screen granted" as complete and advances immediately, the same way step 1 advances once background location is granted.
- The notification button is shown only when notifications are not granted. The full-screen button is shown only when notifications are granted and full-screen is not.
- Step 2 is checked for completion on resume as well as on bloc changes.

## Decisions

- **Advance check runs in one place.** `_maybeAutoAdvance` is called from both the `BlocListener` and `_onResumed`, after the permission status has been refreshed. Keeping one rule avoids the two paths drifting apart.
- **Live status, not cached state.** The "both granted" check uses `isNotificationPermissionGranted` from the bloc (refreshed by `initialize` on resume) and `_canUseFullScreenIntent` (refreshed by `_refreshFullScreenIntent`). Both are read after their refresh has completed, so the check does not act on stale values.
- **No "Continue" state.** The step has no CTA once both permissions are granted; it moves on. This matches the location step.
- **"Skip For Now" stays.** The secondary button still works, so a user can skip without granting.

## Out of scope

- Permission services, the validation bloc, and native Android code are not changed.
- The location step and its deep-link fallback are not changed.
- The snooze alarm bug is a separate change.

## Verification

- On the CPH2491 (Android 16), run onboarding from a fresh install with notifications not yet granted, and confirm: Allow Notifications, then Allow Full-Screen, then automatic advance to the completion step with no second Allow Notifications.
- Also check the case where full-screen is granted first (before notifications), so the step still moves on.
