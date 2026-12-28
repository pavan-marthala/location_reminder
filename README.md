<div align="center">

# 📍 Location Reminders

**Never miss your stop again.**

Set a destination, pick a place and a geofence radius on the map — and get loudly alerted the moment you arrive. Even hours later, with the phone locked, and even if Android or the OEM battery manager killed the app in between.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Android](https://img.shields.io/badge/Android-8.0%2B-3DDC84?logo=android&logoColor=white)](https://developer.android.com)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)
[![CI](https://github.com/pavan-marthala/location_reminder/actions/workflows/ci.yml/badge.svg)](https://github.com/pavan-marthala/location_reminder/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/pavan-marthala/location_reminder?label=Release)](https://github.com/pavan-marthala/location_reminder/releases)

[Features](#-features) · [How it works](#-how-it-works) · [Get started](#-getting-started) · [Permissions](#-permissions-explained) · [Tech stack](#-tech-stack) · [Contributing](#-contributing)

</div>

---

## ✨ Features

| | |
|---|---|
| 🎯 **Visual geofence picker** | Tap a place on the Mapbox map and drag the radius handle to resize the fence (150 m – 10 km). |
| 🛡️ **Kill-proof arrival detection** | Play Services geofences (target + 10 km *approach* fence per reminder) detect arrival even if the process was killed, the phone rebooted, or the app was swiped away. |
| 🔊 **Lock-screen alarms** | Full-screen alarm with sound and vibration — no need to open the app. Snooze (2/5/10 min) or dismiss right from the alarm screen. |
| 🎵 **Custom alarm tones** | Pick any audio file from your device in Settings, or choose a bundled tone. New reminders inherit your selection. |
| ⚡ **Adaptive sampling** | GPS accuracy/rate scale with distance (far → mid → near) to sip battery on long trips instead of draining it. |
| 🧭 **Duplicate warnings** | Warned before creating a reminder that overlaps an existing one. |
| 🔋 **Background Protection** | In-app checklist for location, notifications, battery exemption, exact alarms and OEM settings — plus one-tap links to fix each. |
| 🛠️ **Developer diagnostics** | Fence counts, sync times, heartbeat, last events/errors — so a missed alarm is attributable, not guesswork. |

## 📸 Screens

Onboarding guides you through exactly the permissions the app needs — nothing more:

<p align="center">
  <img src="assets/illustration_welcome.png" width="30%" alt="Welcome" />
  <img src="assets/illustration_location.png" width="30%" alt="Allow all the time" />
  <img src="assets/illustration_notification.png" width="30%" alt="Notifications" />
</p>

## 🧠 How it works

Arrival detection never depends on our process being alive. Two layers cooperate with a strict exactly-once contract:

```
┌──────────────────────────────────────────────────────────────┐
│  Play Services geofences  (survive death, reboot, swipes)    │
│  rem_<id>_target  +  rem_<id>_approach (10 km)               │
└──────────────────────────┬───────────────────────────────────┘
                           │  ENTER transition
                           ▼
        ┌──────────────────────────────────────────┐
        │  GeofenceBroadcastReceiver               │
        │  ├─► native alarm notification (sound +  │  ← audible even
        │  │    full-screen, posted in ~10 ms)     │    with zero Flutter
        │  └─► starts foreground location service  │    engine running
        └──────────────────┬───────────────────────┘
                           ▼
        ┌──────────────────────────────────────────┐
        │  Flutter background isolate              │
        │  ├─► consumes pending arrival            │
        │  ├─► conditional DB claim (once only)    │
        │  └─► live GPS evaluation (adaptive)      │  ← fallback while alive
        └──────────────────┬───────────────────────┘
                           ▼
             AlarmPage takes over: cancels the
             notification, loops the chosen tone
```

- **Reconciliation** — fences are recomputed from the active reminder set (fingerprint dedupe) on every mutation, cold start, resume, and after reboot/package replacement.
- **Watchdog** — a tiny native AlarmManager receiver (~5 min cadence, aligned to snooze expiry) respawns the monitor if the OS/OEM kills it.
- **Exactly-once** — geofence hand-off and the live evaluator share one conditional claim, so restarts and duplicate detectors can never double-fire (or ring stale alarms).

### ⭕ Geofence radius

- Supported range: **150 m – 10 km**; the picker, the stored value, and the registered fence always agree.
- Upgrading runs a one-time migration (DB schema v6) raising stored radii below 150 m to 150 m.
- Play Services caps apps at 100 fences — beyond 50 active reminders only target fences are registered.

## 🚀 Getting started

### Prerequisites

- **Flutter** (stable) + **Android SDK** (`adb` for device testing)
- A [Mapbox access token](https://account.mapbox.com/access-tokens/) — supplied at build time only, **never committed**

### Run

```bash
flutter pub get
flutter run --dart-define=MAPBOX_ACCESS_TOKEN=<your-token>
```

### Install a release

Grab the signed APK for your phone from [**Releases**](https://github.com/pavan-marthala/location_reminder/releases), open it, and allow installs when prompted. Most modern phones use the `arm64-v8a` build. Verify downloads against the attached SHA-256 `checksums.txt`.

### Build from source

```bash
flutter build apk --release --dart-define=MAPBOX_ACCESS_TOKEN=<your-token>
```

## 🔐 Permissions, explained

Location Reminders asks only for what background reliability requires — each is explained in onboarding before it's requested:

| Permission | Why it's needed | Asked where |
|---|---|---|
| **Location — “Allow all the time”** | Detect arrival while locked/closed (Android 11+ requires choosing this in Settings — onboarding deep-links you there) | Onboarding step 2 |
| **Notifications** | Show and sound the alarm | Onboarding step 3 |
| **Battery-optimization exemption** | Survive Doze and OEM background kills | Onboarding final step |
| **Exact alarms** *(optional)* | Snoozes fire on time | Background Protection page |
| **Full-screen intents** *(optional)* | Alarm over the lock screen | System Settings (linked from Background Protection) |

> 💡 **OEM skins** (ColorOS/OxygenOS, MIUI, …): also enable **auto-launch** and **unrestricted battery** for the app in system settings, and lock it in Recents. The in-app Background Protection page walks you through it.

## 🧱 Tech stack

- **Flutter / Dart** UI with BLoC state management
- **Drift (SQLite)** persistence with versioned migrations
- **`flutter_background_service`** — location foreground service
- **Google Play Services Geofencing API** — system-owned arrival detection
- **Mapbox Maps Flutter** — the geofence picker
- **`flutter_local_notifications`** + bundled raw tone — OS-owned alarm sound that plays even with the process dead

## 🗂️ Project structure

```
lib/
├── core/                     # DI, database, and shared services
│   ├── services/             # background, geofence, notifications, permissions…
│   └── database/             # Drift schema & migrations
└── features/
    ├── reminders/            # list, create/edit, map picker, alarm screen
    ├── settings/             # settings, background protection, developer tools
    └── infrastructure_validation/   # onboarding & readiness gates
android/                      # native geofence manager/receivers, watchdog, alarm notifier
assets/audio/                 # bundled alarm tones (single canonical source)
test/                         # unit & widget tests — `flutter test`
```

## 🗺️ Roadmap

- [ ] Complete fresh-install permission audit (grant + deny paths)
- [ ] Approaching-guidance polish for the 10 km approach fence
- [ ] iOS background-location validation (Android-first today)

## 🤝 Contributing

Contributions are welcome! Please read **[CONTRIBUTING.md](CONTRIBUTING.md)** for setup, standards, and the PR process — and our [Code of Conduct](CODE_OF_CONDUCT.md). Security issues: see **[SECURITY.md](SECURITY.md)** (please don't open public issues for vulnerabilities).

## 📄 License

Licensed under the [Apache License 2.0](LICENSE).

---

<div align="center">
  <sub>Built with Flutter · Geofencing by Play Services · Maps by Mapbox</sub>
</div>
