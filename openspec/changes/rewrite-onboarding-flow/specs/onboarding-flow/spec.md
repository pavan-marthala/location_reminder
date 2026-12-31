# Spec Delta

## Purpose
Onboarding guides the user through the permissions the app needs, in a fixed order, and moves on by itself once each permission is granted. A restart resumes where the user stopped.

## ADDED Requirements

### Requirement: Onboarding order
Onboarding SHALL present these steps in this order: welcome, location while in use, "Allow all the time" location, notifications, full-screen notifications, background activity, and a final step that starts the app.

#### Scenario: Full order on a fresh install
- **WHEN** the user opens the app for the first time
- **THEN** the welcome step is shown first, and each later step appears only after the one before it

### Requirement: Automatic advance on grant
A permission step SHALL move to the next unmet step by itself once its permission is granted, and SHALL NOT show a button for a permission that is already granted.

#### Scenario: Location granted while in use
- **WHEN** the user grants location while in use
- **THEN** onboarding moves to the "Allow all the time" step

#### Scenario: Notifications and full-screen granted
- **WHEN** the user grants notifications and then full-screen notifications
- **THEN** onboarding moves to the background activity step with no further input

### Requirement: Resume position
When onboarding is opened again before it is finished, it SHALL start at the first step whose permission is not yet granted. A fresh install SHALL start at the welcome step.

#### Scenario: Restart after notifications granted
- **WHEN** the user has granted location and notifications, closes the app, and reopens it before finishing
- **THEN** onboarding opens at the full-screen notifications step

### Requirement: Skip on notifications
The notification step SHALL offer "Skip For Now", which moves onboarding to the background activity step without granting anything.

#### Scenario: User skips notifications
- **WHEN** the user selects "Skip For Now" on the notification step
- **THEN** onboarding moves to the background activity step

### Requirement: Finish is gated
The final step SHALL start the app only when location is "Allow all the time" and background activity is allowed. Otherwise it SHALL show why it cannot finish and take the user to the first step still missing.

#### Scenario: Finish with background activity missing
- **WHEN** the user selects "Start Using App" while background activity is not allowed
- **THEN** the app shows a message and stays in onboarding at the background activity step

### Requirement: Background activity request
The background activity action SHALL only launch the system request. It SHALL NOT open the general battery-optimisation list, and it SHALL show the real status when the user returns.

#### Scenario: Request dismissed
- **WHEN** the user dismisses the system request without accepting
- **THEN** the step stays in place and the action remains available

### Requirement: Layout does not overlap
Each step SHALL show its headline, description, perks, notice and buttons in separate, non-overlapping areas, without cramped spacing.

#### Scenario: Step with a notice
- **WHEN** a step shows a notice about a denied or missing permission
- **THEN** the notice sits between the perks and the buttons, and does not overlap them
