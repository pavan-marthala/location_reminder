# Location Reminders

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)
[![CI](https://github.com/pavan-marthala/location_reminder/actions/workflows/ci.yml/badge.svg)](https://github.com/pavan-marthala/location_reminder/actions/workflows/ci.yml)

A Flutter location-reminder app for Android: create a reminder, pick a place and a geofence radius on the map, and the app alerts you when you arrive — even hours later, with the phone locked, and even if the OS or OEM battery manager killed the app in between.

> **Status:** Android is the supported platform. iOS/macOS/desktop/web scaffolding exists in the repo, but background geofencing is Android-only and iOS behavior is not yet validated.

## Features

- **Destination reminders with a visual geofence picker** — tap a place on the Mapbox map and drag the radius handle (150 m – 10 km).
- **Reliable background arrival detection** — Play Services geofences (target + 10 km "approach" fence per reminder) detect arrival even after the process is killed; a location foreground service provides live tracking and approach guidance while alive.
- **Adaptive sampling** — GPS accuracy/rate scale with distance to the nearest reminder (far → mid → near) to save battery on long trips.
- **Audible, lock-screen alarms** — full-screen alarm notification with bundled sound works without opening the app; the alarm screen takes over with looping audio, vibration, snooze (2/5/10 min) and dismiss.
- **Custom alarm tones** — pick any audio file from your device in Settings; new reminders inherit the selected tone.
- **Duplicate detection** — warned when a new reminder overlaps an existing one.
- **Onboarding readiness gates** — "Allow all the time" location, notifications, and battery-optimization exemption are enforced, with an in-app **Background Protection** page and **Developer Tools** diagnostics (fence count, heartbeat, last events/errors).

## How it works

```
Play Services geofences (survive process death & reboot)
        │  ENTER transition
        ▼
GeofenceBroadcastReceiver ──► native alarm notification (sound, full-screen)
        │                     + starts foreground service
        ▼
Flutter background isolate ──► exactly-once trigger claim (SQLite)
        └─► live distance evaluation (adaptive GPS) as fallback
```

- Fences are reconciled deterministically from the reminder set (fingerprint dedupe) on every mutation, cold start, resume, and after reboot/package replacement.
- A lightweight native **watchdog** (AlarmManager, ~5 min cadence, aligned to snooze expiry) respawns the monitor if the OS/OEM kills it — detection itself never depends on our process being alive.
- Arrival is claimed exactly once via a conditional DB update shared by the geofence hand-off and the live evaluator, so duplicate detectors/restarts can never double-fire.

## Geofence radius

- Supported range: **150 m to 10 km**. The picker constrains the handle to this range, and the same value is stored and registered as the Android geofence.
- Upgrading from an earlier version runs a one-time migration (database schema version 6) that raises any stored radius below 150 m to 150 m.
- Play Services allows at most 100 geofences per app, so with more than 50 active reminders only the target fence per reminder is registered (the 10 km approach fence is skipped).

## Getting started

### Prerequisites

- Flutter (stable) + Android SDK (`adb` for device testing)
- A [Mapbox access token](https://account.mapbox.com/access-tokens/) — supplied at build time only, never committed

### Run

```bash
flutter pub get
flutter run --dart-define=MAPBOX_ACCESS_TOKEN=<your-token>
```

### Build a release APK

```bash
flutter build apk --release --dart-define=MAPBOX_ACCESS_TOKEN=<your-token>
```

### Permissions the app needs (and why)

| Permission | Why | Where it's requested |
|---|---|---|
| Location — "Allow all the time" | Detect arrival while locked/closed | Onboarding (guided to system Settings) |
| Notifications | Show/make sound the alarm | Onboarding step |
| Battery-optimization exemption | Survive Doze/OEM background kills | Onboarding final step |
| Exact alarms (optional) | On-time snoozes | Background Protection / snooze prompt |
| Full-screen intents (optional) | Alarm over the lock screen | System Settings (Background Protection links there) |

On aggressive OEM skins (ColorOS/OxygenOS etc.), also enable **auto-launch** and **unrestricted battery** for the app in system settings — the in-app Background Protection page explains this.

## Tech stack

- **Flutter** (Dart) UI + BLoC state management
- **Drift (SQLite)** local persistence, schema migrations
- **`flutter_background_service`** location foreground service
- **Google Play Services Geofencing API** (`play-services-location`)
- **Mapbox Maps Flutter** for picking locations
- **flutter_local_notifications** + bundled raw alarm tone for OS-owned alarm sound

## Project structure

```
lib/
  core/            # DI, database, services (background, geofence, notifications, permissions)
  features/
    reminders/     # list, create/edit, location picker, alarm screen
    settings/      # settings, background protection, developer tools
    infrastructure_validation/  # onboarding / permission readiness
android/           # native geofence receivers/manager, watchdog, alarm notifier
assets/audio/      # bundled alarm tones (single canonical source)
test/              # unit/widget tests (flutter test)
```

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for setup, standards, and the PR process, and our [Code of Conduct](CODE_OF_CONDUCT.md). Security issues: see [SECURITY.md](SECURITY.md) — please don't open public issues for vulnerabilities.

## License

Licensed under the [Apache License 2.0](LICENSE). Copyright the Location Reminders contributors.
