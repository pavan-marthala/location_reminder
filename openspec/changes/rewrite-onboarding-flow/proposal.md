# Proposal

## Why

The onboarding page has grown into one large file that mixes the flow, the routing, the permission checks and the layout of every step. Routing is split across several places, so each fix has broken another step. The screens are also cramped. We need one clear flow with one routing rule, and each step as its own widget.

## What Changes

- Onboarding is a seven-step flow, in this order:
  0. Welcome: what the app does.
  1. Location: ask for location while the app is in use.
  2. Allow all the time: ask for background ("Allow all the time") location.
  3. Notifications: ask for notification permission.
  4. Full-screen notifications: ask for full-screen notification access.
  5. Background activity: ask for battery-optimisation exemption.
  6. Start Using App: finish onboarding, once everything above is satisfied.
- Routing is one rule. Each step has a "requirement met" check. On start, onboarding opens at the first step not yet met. On return from settings and on permission changes, it advances only past steps that are now met.
- Each step is its own widget. The page and flow are separate from the step content.
- Layout uses one shared template with clear spacing, so text, perks, banners and buttons do not overlap.
- Existing behaviour is kept: the same permission requests and system screens, the same fallbacks, the same toasts, and the same "Skip For Now" on the notification step. Skip moves on to background activity.
- Existing services and the validation bloc are not changed.

## Capabilities

### New Capabilities
- `onboarding-flow`: the seven-step onboarding order, the single routing rule, and the layout rules. It supersedes the requirements of `onboarding-permissions` from `fix-onboarding-notification-step` once both changes are archived.

### Modified Capabilities
<!-- None. The main specs folder has no capabilities yet. -->

## Impact

- `lib/features/infrastructure_validation/presentation/pages/validation_page.dart`: reduced to the entry point.
- New files under `lib/features/infrastructure_validation/presentation/onboarding/` for the flow, the step rules, the permission snapshot, the shared template and banner, and one file per step.
- No changes to the validation bloc, services, routing configuration, or native Android code.
