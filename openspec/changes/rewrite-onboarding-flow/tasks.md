# Tasks

## 1. Routing and state

- [x] 1.1 Create `onboarding/onboarding_step.dart` with the step enum, the per-step "met" checks, `firstUnmetFrom` and `startStep`
- [x] 1.2 Create `onboarding/onboarding_snapshot.dart` that reads location, notifications, full-screen and battery status from the existing services
- [x] 1.3 Create `onboarding/onboarding_flow.dart` with the PageView, the bloc listener, the start resolution, resume and permission-change routing, and the Skip and Start actions

## 2. Shared widgets

- [x] 2.1 Create `widgets/onboarding_template.dart` with fixed slots for hero, headline, description, perks, notice and buttons
- [x] 2.2 Create `widgets/onboarding_banner.dart` (info and error styles, same copy as today)
- [x] 2.3 Create `widgets/onboarding_progress.dart` and `widgets/onboarding_perk.dart`

## 3. Steps

- [x] 3.1 `steps/welcome_step.dart`
- [x] 3.2 `steps/location_step.dart`: request location while in use, denied and permanently denied states
- [x] 3.3 `steps/background_location_step.dart`: "Allow all the time", opens location settings
- [x] 3.4 `steps/notification_step.dart`: request notifications, Skip For Now
- [x] 3.5 `steps/full_screen_step.dart`: open full-screen settings, refresh on return
- [x] 3.6 `steps/background_activity_step.dart`: launch the battery exemption request only, no automatic settings fallback
- [x] 3.7 `steps/finish_step.dart`: gated Start Using App with the existing toasts

## 4. Entry point

- [x] 4.1 Reduce `pages/validation_page.dart` to the BlocProvider and the flow widget; keep the `ValidationPage` class name so the router is unchanged

## 5. Verification

- [x] 5.1 `flutter analyze` on the new files; no new issues
- [x] 5.2 Unit test the routing functions in `onboarding_step.dart` for: fresh install, location while in use, location always with notifications missing, everything granted except battery
- [ ] 5.3 On the CPH2491, fresh install, all seven steps in order, each advancing on its own
- [ ] 5.4 On the CPH2491, restart mid-flow: opens at the first unmet step
- [ ] 5.5 On the CPH2491, Skip For Now on notifications goes to background activity
- [ ] 5.6 On the CPH2491, Start Using App with background activity missing stays in onboarding
- [ ] 5.7 Layout check on the CPH2491: no overlap on any step, including the denied and permanently denied states
