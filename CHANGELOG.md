# Changelog

All notable changes to this project are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- Settings is one scrolling page: background monitoring, permissions, alarm tone, vibration, test alarm and About.
- The chosen alarm tone rings for every reminder.
- Vibration patterns (Default, Strong, Emergency) are distinct and play on selection.
- Test alarm and tone preview play sound and vibration only. They post no notification and do not start monitoring.

### Fixed
- Closing the alarm screen after a cold start no longer leaves the app on the splash screen.

### Removed
- Developer Tools and Background Protection pages, removed from the Settings screen.

## [1.0.0]

Initial release: geofence arrival detection, lock-screen alarms with snooze, custom alarm tones, adaptive GPS sampling, duplicate-reminder warnings, and onboarding for the permissions background reliability needs.
