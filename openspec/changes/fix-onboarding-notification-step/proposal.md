# Proposal

## Why

On the onboarding notification step, a user who has already granted notifications and full-screen notification access is shown an "Allow Notifications" button instead of moving on. Tapping it does nothing, because Android reports the permission as already granted. The user is stuck until they press "Skip For Now". The location step already advances automatically once its permission is granted, so the notification step is the inconsistent one.

## What Changes

- The notification step advances automatically to the next onboarding step once both normal notifications and full-screen notification access are granted, with no Continue button.
- Once both are granted, the step never shows "Allow Notifications" again.
- The step re-checks the live permission state when the user returns from system settings, not only when the permission state changes inside the bloc.
- The location step's behaviour and permission logic are unchanged.

## Capabilities

### New Capabilities
- `onboarding-permissions`: how the onboarding permission steps advance once the permissions they ask for are granted, and when they stop asking.

### Modified Capabilities
<!-- None. No existing capability specs exist under openspec/specs/ yet. -->

## Impact

- `lib/features/infrastructure_validation/presentation/pages/validation_page.dart`: the notification step's button logic (`_buildNotificationStep`), the resume handler (`_onResumed`), and the auto-advance rule (`_maybeAutoAdvance`).
- No changes to permission services, the validation bloc, or native Android code.
- Verification on the test device (CPH2491, Android 16) through the full onboarding flow.
