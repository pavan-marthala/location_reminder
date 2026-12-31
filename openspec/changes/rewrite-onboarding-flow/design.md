# Design

## Structure

```
presentation/
  pages/validation_page.dart          entry point: BlocProvider + flow widget
  onboarding/
    onboarding_step.dart              step enum, "requirement met" checks, next-unmet resolver (pure)
    onboarding_snapshot.dart          reads live permission status from services
    onboarding_flow.dart              PageView, routing, bloc listener, lifecycle
    widgets/onboarding_template.dart  shared page layout (hero, text, perks, notice, buttons)
    widgets/onboarding_banner.dart    notice box (info / error styles)
    widgets/onboarding_progress.dart  top progress bar
    widgets/onboarding_perk.dart      one perk row
    steps/welcome_step.dart
    steps/location_step.dart          ask location while in use
    steps/background_location_step.dart  "Allow all the time"
    steps/notification_step.dart
    steps/full_screen_step.dart
    steps/background_activity_step.dart
    steps/finish_step.dart
```

## Routing

Steps are ordered 0 to 6. Each step has a check that says whether its permission is met:

| Step | Met when |
| --- | --- |
| 0 welcome | always (user taps Continue) |
| 1 location | location is while-in-use or always |
| 2 allow all the time | location is always |
| 3 notifications | notifications are enabled |
| 4 full-screen | not Android, or full-screen access granted |
| 5 background activity | not Android, or battery exemption granted |
| 6 finish | not used for routing; tapping Start checks steps 1 to 5 |

Two functions in `onboarding_step.dart` implement the rule:

- `firstUnmetFrom(start, snapshot)`: the first step at or after `start` whose check fails, or finish if none.
- `startStep(snapshot, onboardingCompleted)`: welcome on a fresh install (location denied and not finished), otherwise `firstUnmetFrom(1, snapshot)`.

Movement:

- **On start:** go to `startStep`.
- **On a permission change or return from settings:** if the current step is met now, go to `firstUnmetFrom(current, snapshot)`. This only moves forward. It never jumps back, so a skipped step stays skipped.
- **Skip on notifications:** go to step 5.
- **Start Using App:** if steps 1 to 5 are met, complete onboarding as today. Otherwise show the same toast as today and go to the first unmet step.

## Behaviour kept from the current page

- Same bloc events: `initialize`, `requestLocationPermission`, `requestNotificationPermission`, `openAppSettings`.
- Same native calls: full-screen settings, battery exemption request, location settings deep link with App Info fallback.
- Same listener: on location, notification or error change, refresh location and full-screen, show the error toast, and run the routing check.
- Same resume checks, including the full-screen pending flag.
- Same denied and permanently denied copy on the location step.
- Same completion gating and toast wording.

## Decisions

- **Steps are widgets, not builder methods.** Each step is a `StatelessWidget` that receives its state and callbacks. Steps do not read services themselves.
- **One template for layout.** The template gives the hero image, the text block, perks, notice and buttons fixed slots. A notice sits between the perks and the buttons, so nothing overlaps.
- **No per-step conditionals inside the template.** A step passes only what it needs. The notice is a banner widget, not a nullable slot with inline styling.
- **Snapshot is a value object.** The flow reads one snapshot, then routes from it. The routing functions are pure, so they can be unit tested without a device.

## Out of scope

- Bloc, services, routing configuration and native code are not changed.
- Visual redesign beyond spacing and structure. Colours, typography and illustrations are the existing ones.
