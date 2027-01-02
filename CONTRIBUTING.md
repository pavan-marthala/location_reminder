# Contributing to Location Reminders

Thanks for your interest in contributing! This document explains how to set up the project, propose changes, and get them merged.

Please read our [Code of Conduct](CODE_OF_CONDUCT.md) before participating. By contributing, you agree that your contributions are licensed under the [Apache License 2.0](LICENSE).

## Getting Started

### Prerequisites

- **Flutter SDK** on the stable channel, matching the Dart constraint in `pubspec.yaml` (`environment.sdk`).
- **Android SDK** with platform tools (`adb`) for device/emulator testing.
- A **Mapbox access token** for the map picker. The app reads it at build time — never commit a real token to the repo.

### Setup

```bash
git clone https://github.com/pavan-marthala/location_reminder.git
cd location_reminder
flutter pub get
```

### Run (debug)

```bash
flutter run -d <device-id> --dart-define=MAPBOX_ACCESS_TOKEN=<your-token>
```

### Build a release APK

```bash
flutter build apk --release --dart-define=MAPBOX_ACCESS_TOKEN=<your-token>
```

> ⚠️ Never commit a Mapbox token (or any secret) to the repository. Tokens are supplied only via `--dart-define` at build time.

## Development Workflow

1. **Fork** the repository and create a short-lived feature branch from `main` (GitHub Flow: one default branch, PRs merged back, branches deleted after merge):
   ```bash
   git checkout -b feat/short-description
   ```
2. Make your changes in small, focused commits.
3. Run the checks below and fix everything they flag.
4. Open a **pull request** against `main` using the PR template, describing what changed and how you verified it. CI (analyze + tests) must be green before merge.

### Releasing

Maintainers cut releases by tagging: bump `version:` in `pubspec.yaml`, then

```bash
git tag v<version>
git push origin v<version>
```

The Release workflow builds a signed APK (keystore from GitHub Secrets — see `release.yml`) and publishes it as a GitHub Release asset. Never publish debug-signed builds.

### Before opening a PR

```bash
flutter pub get
flutter analyze        # must report 0 errors
flutter test           # all tests must pass
flutter build apk --debug
```

### Coding standards

- Follow the existing style in `analysis_options.yaml` (includes `flutter_lints`).
- Keep changes consistent with the surrounding architecture: **Drift/SQLite** for persistence, **`flutter_background_service`** + Play Services geofencing for background monitoring, **Mapbox** for maps.
- Prefer small, focused diffs. Do not reformat unrelated files.
- Add or update tests for behavior changes (unit tests under `test/` run with `flutter test`).
- Do not commit `build/` outputs, generated files unrelated to your change, signing keys (`*.jks`, `key.properties`), local env files, or tokens. These patterns are git-ignored, but check `git status` before you commit.

### Commit messages

Use short, imperative subjects, prefixed where helpful:

```
feat: add expiry-aligned watchdog tick for snooze alarms
fix: stop default denied flash during onboarding permission request
docs: expand README with setup and architecture notes
```

## Testing on a Physical Device

Background reliability (foreground service, geofences, Doze/OEM behavior) can only be verified on a real Android device:

1. Enable **USB debugging** (or wireless debugging) and connect the device.
2. Run with `flutter run -d <device-id>` so logs stream live.
3. Grant **Location → "Allow all the time"**, **Notifications**, and the **battery-optimization exemption** when onboarding asks — monitoring will not work reliably without them.
4. On aggressive OEM skins (e.g. ColorOS), also enable auto-launch / unrestricted battery for the app in system settings.

## Reporting Issues

- **Bugs:** use the bug-report template — include device model, Android/ColorOS version, steps to reproduce, and relevant logcat lines (tags like `flutter`, `GeofenceManager`).
- **Features:** use the feature-request template.
- **Security vulnerabilities:** do **not** open a public issue — follow [SECURITY.md](SECURITY.md).

## Licensing

By submitting a pull request, you agree that your contribution is licensed under the Apache License 2.0 and that you have the right to submit it.
