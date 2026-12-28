# Spec Delta

## ADDED Requirements

### Requirement: Permission prompts report results truthfully
Onboarding SHALL NOT display a denied/error state for a permission before the system permission result for that request has returned. Error and permanently-denied guidance SHALL appear only for the actual returned status.

#### Scenario: First location request
- **WHEN** the user taps the location permission button for the first time on a fresh install
- **THEN** no denied error is shown while the system dialog is pending; after the result returns, the UI shows the granted-next-step or the denied guidance matching the returned status

#### Scenario: Denied then re-requested
- **WHEN** the user denies location permission and taps again
- **THEN** the denied guidance is shown only while the returned status is denied, and a subsequent grant advances the flow without stale error copy

### Requirement: Fresh-install permission set matches requirements
On a fresh install with all data cleared, onboarding SHALL request exactly the permissions background reliability requires — location (guiding "Allow all the time" in system settings), notifications, and battery-optimization exemption — and SHALL surface exact-alarm and full-screen-intent access in the protection diagnostics with a direct path to grant each. No permission beyond this set SHALL be requested during onboarding.

#### Scenario: Fresh-install onboarding walkthrough
- **WHEN** the app is installed fresh (no prior data or grants) and onboarding is completed step by step
- **THEN** each required permission is requested exactly once at its step, granting each one advances the flow, and denying leaves the user on a truthful remediation path without marking monitoring healthy

#### Scenario: Prerequisite restored
- **WHEN** the user grants a previously missing prerequisite and returns to the app
- **THEN** readiness is re-evaluated and monitoring resumes automatically without a full app reinstall or manual restart
