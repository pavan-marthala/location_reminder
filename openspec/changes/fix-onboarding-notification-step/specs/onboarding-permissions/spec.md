# Spec Delta

## Purpose
Onboarding permission steps move the user forward on their own once the permissions they are asked for are granted, so that no step asks for a permission the user has already given or leaves the user stuck on a button that does nothing.

## ADDED Requirements

### Requirement: Notification step advances when notifications and full-screen access are granted
The notification onboarding step SHALL advance to the next onboarding step automatically once both normal notifications and full-screen notification access are granted. It SHALL NOT show a Continue button for this case.

#### Scenario: Both permissions granted in sequence
- **WHEN** the user grants notifications and then grants full-screen notification access
- **THEN** the onboarding moves to the next step without further input

#### Scenario: Full-screen access returned from settings with notifications already granted
- **WHEN** the user returns from system settings with notifications granted and full-screen access now granted
- **THEN** the onboarding moves to the next step without further input

### Requirement: Granted notification permission is not requested again
The notification onboarding step SHALL NOT show an "Allow Notifications" action once notifications are granted.

#### Scenario: Notifications already granted
- **WHEN** the notification step is shown and notifications are already granted
- **THEN** the step shows the full-screen access action, or advances if full-screen access is also granted, and does not show an "Allow Notifications" action

### Requirement: Skip remains available
The notification onboarding step SHALL keep a "Skip For Now" action that moves to the next step without granting either permission.

#### Scenario: User skips
- **WHEN** the user selects "Skip For Now" on the notification step
- **THEN** the onboarding moves to the next step without granting any permission

### Requirement: Background activity request does not open unrelated settings
The completion step's "Allow Background Activity" action SHALL open only the system request for battery optimisation exemption. It SHALL NOT open the general battery-optimisation settings list, or any other settings page, unless the request itself cannot be launched. The step SHALL show its current status when the user returns, based on the real exemption state.

#### Scenario: Request dialog shown and dismissed
- **WHEN** the user taps "Allow Background Activity" and then dismisses the system request without accepting
- **THEN** the step stays in place with the same action available, and no settings page is opened automatically

#### Scenario: Request accepted
- **WHEN** the user taps "Allow Background Activity" and accepts the system request
- **THEN** the step shows the exemption as granted when the user returns to the app

### Requirement: Onboarding resumes at the first step still needing permission
When the onboarding is opened again before it is finished, it SHALL start at the first permission step that is not yet satisfied, not at the welcome step. A step whose permission is already granted SHALL NOT be shown again.

#### Scenario: Restart after location granted
- **WHEN** the user has granted location and not yet notifications, then closes and reopens the app during onboarding
- **THEN** onboarding opens at the notification step

#### Scenario: Restart after location granted and notifications granted
- **WHEN** the user has granted location and notifications, and reopens the app before finishing
- **THEN** onboarding opens at the battery-activity step
