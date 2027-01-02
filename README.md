<div align="center">

<img src="docs/banner.png" alt="Location Reminders — Never miss your stop again" width="100%" />

### Set a destination. Sleep on the way. Wake up at your stop.

[![CI](https://img.shields.io/github/actions/workflow/status/pavan-marthala/location_reminder/ci.yml?branch=main&label=CI&logo=githubactions&logoColor=white)](https://github.com/pavan-marthala/location_reminder/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/pavan-marthala/location_reminder?label=release&logo=github&color=DDA463)](https://github.com/pavan-marthala/location_reminder/releases)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](<https://img.shields.io/badge/Android-7.0%2B%20(API%2024)-3DDC84?logo=android&logoColor=white>)](https://developer.android.com)
[![License](https://img.shields.io/badge/License-Apache%202.0-2E3B86.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-DDA463.svg)](CONTRIBUTING.md)

**[Features](#-features) · [How it works](#-how-it-works) · [Quick start](#-quick-start) · [Install](#-install) · [Permissions](#-permissions) · [Architecture](#-architecture) · [Contribute](#-contributing)**

</div>

---

## ✦ What it is

You board a train, a bus or a cab and fall asleep. Location Reminders watches the route for you. When you are about to reach your stop, it rings an alarm loud enough to wake you, even with the phone locked and the app closed.

It is **open source**, **private by design** (everything stays on your device), and built to survive the things that usually break background apps: Doze, OEM battery managers, swiped-away tasks and reboots.

<div align="center">

| **150 m – 10 km**  |   **Geofence radius**    |    **100**     | **Play Services fence cap** |
| :----------------: | :----------------------: | :------------: | :-------------------------: |
| **2 · 5 · 10 min** |    **Snooze options**    |     **3**      |   **Bundled alarm tones**   |
|       **0**        | **Analytics & trackers** | **Apache 2.0** |         **License**         |

</div>

---

## 🎯 Features

<table>
<tr>
<td width="50%" valign="top">

### 🗺️ Pick a place, set the reach

Tap a place on the Mapbox map and drag the radius handle. The fence is 150 m to 10 km, and the picker, the saved value and the registered fence always agree.

### 🛡️ Arrival that survives everything

Arrival is detected by Google Play Services geofences, owned by the OS. They keep working when the app is killed, swiped away or after a reboot.

### 🔔 Lock-screen alarm

A full-screen alarm rings with your chosen tone and vibration. Snooze for 2, 5 or 10 minutes, or dismiss, without unlocking.

</td>
<td width="50%" valign="top">

### 🎵 Your tone, every time

Choose a bundled tone or any audio file on the device in **Settings → Alarm tone**. The tone you pick is the one that rings for every reminder, with a preview before you commit.

### 📳 Vibration you can feel

Three patterns (Default, Strong, Emergency). Each one plays on the device's vibrator when you select it, and rings with the alarm.

### ⚡ Adaptive sampling

GPS rate follows your distance: coarse while far away, tighter as you approach. That keeps long journeys from draining the battery.

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 🧭 Duplicate detection

You are warned before creating a reminder that overlaps an existing one.

### 🧩 Self-healing monitoring

A native watchdog re-arms every 5 minutes and restarts monitoring if the OS or an OEM stops it. Fences resync on every change, cold start, resume and reboot.

</td>
<td width="50%" valign="top">

### 🧪 Test it before you trust it

**Settings → Play test alarm** runs the same tone and vibration a real alarm uses, with no notification and no effect on monitoring.

### 🔒 Private by design

Reminders live in a local SQLite database. There are no analytics or crash-reporting SDKs. Location is used to match your geofences and to pace monitoring; map tiles are fetched from Mapbox.

</td>
</tr>
</table>

---

## 📸 Screens

<p align="center">
  <img src="assets/illustration_welcome.png" width="30%" alt="Welcome: set a destination, get woken at your stop" />
  <img src="assets/illustration_location.png" width="30%" alt="Location: allow all the time" />
  <img src="assets/illustration_notification.png" width="30%" alt="Notifications: hear the alarm" />
</p>

<p align="center"><sub>Onboarding asks only for what background reliability needs, and explains each step before it asks.</sub></p>

---

## 🧠 How it works

Arrival never depends on the app being alive. The OS detects the geofence, a native receiver rings the alarm, and Flutter catches up when it is available.

```mermaid
flowchart LR
    A([You create a reminder]) --> B[Fence spec saved<br/>SQLite · Drift]
    B --> C{{Play Services geofences<br/>rem_&lt;id&gt;_target<br/>rem_&lt;id&gt;_approach 10 km}}
    C -- ENTER target --> D[GeofenceBroadcastReceiver]
    D --> E[[Native AlarmRinger<br/>alarm notification · tone · vibration]]
    D --> F[[Monitor service<br/>foreground location]]
    E --> G{{Flutter isolate<br/>if alive}}
    G --> H[Conditional DB claim<br/>exactly once]
    H --> I([AlarmPage: Arrived · Snooze · Dismiss])
    C -. ENTER approach .-> F
    W((Watchdog<br/>every 5 min)) -.-> F
```

| Layer                   | Owner                         | Survives                          |
| ----------------------- | ----------------------------- | --------------------------------- |
| **Geofences**           | Google Play Services          | app killed · swiped away · reboot |
| **Native alarm ringer** | Android app process           | screen locked · app closed        |
| **Monitor service**     | Foreground service + watchdog | OEM background kills              |
| **Flutter isolate**     | Dart                          | fallback while the app is alive   |

<details>
<summary><b>Guarantees in detail</b></summary>

- **Exactly once** — geofence hand-off and live evaluation share one conditional database claim, so a restart or a duplicate event can't ring the same reminder twice.
- **Reconciliation** — the active reminder set is fingerprinted. Fences are re-registered only when the fingerprint changes, on every mutation, cold start, resume and reboot.
- **Budget-aware** — Play Services allows 100 geofences per app. Each reminder uses two, so up to 50 active reminders get both fences. Beyond that, only the target fence is registered.
- **Migrations** — database schema v6 raises any stored radius below 150 m to 150 m on upgrade.

</details>

---

## 🚀 Quick start

### Prerequisites

| Tool         | Version                                              | Notes                                                                                                 |
| ------------ | ---------------------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| Flutter      | stable, matching `environment.sdk` in `pubspec.yaml` | Dart 3.10+                                                                                            |
| Android SDK  | API 24+ target                                       | `adb` for device testing                                                                              |
| Mapbox token | public token                                         | Needed for the map picker. Get one at [account.mapbox.com](https://account.mapbox.com/access-tokens/) |

### Run it

```bash
git clone https://github.com/pavan-marthala/location_reminder.git
cd location_reminder
flutter pub get
flutter run --dart-define=MAPBOX_ACCESS_TOKEN=<your-public-token>
```

> 🔑 The token is read at build time from `--dart-define` and is **never** stored in the repository. Don't commit it.

### Build

```bash
flutter build apk --release --split-per-abi \
  --dart-define=MAPBOX_ACCESS_TOKEN=<your-public-token>
```

### Verify

```bash
flutter analyze   # no issues
flutter test      # unit and widget tests
```

---

## 📲 Install

Download the signed APK for your phone from [**Releases**](https://github.com/pavan-marthala/location_reminder/releases). Most modern phones use `arm64-v8a`. Check the download against the attached `checksums.txt`:

```bash
sha256sum -c checksums.txt
```

<details>
<summary><b>Android settings you must check after installing</b></summary>

On OEM skins (ColorOS / OxygenOS, MIUI / HyperOS, One UI and others), background limits are stricter than stock Android. For reliable alarms:

1. **Auto-launch**: allow the app to start in the background.
2. **Battery**: set it to _Unrestricted_ or _Don't optimize_.
3. **Recents**: lock the app in Recent apps so a swipe doesn't stop monitoring.

The in-onboarding steps link you to each setting.

</details>

---

## 🔐 Permissions

Each permission is explained during onboarding before it is requested. Nothing is requested in advance.

| Permission                       | Why                                                                                                                                                  | Onboarding step     |
| -------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------- |
| **Location: Allow all the time** | Detect arrival while the phone is locked or the app is closed. On Android 11+ this must be chosen in system settings, so onboarding links you there. | Location            |
| **Notifications**                | Show and sound the alarm.                                                                                                                            | Notifications       |
| **Full-screen alarm**            | Show the alarm over the lock screen.                                                                                                                 | Full-screen alarms  |
| **Battery exemption**            | Survive Doze and OEM background limits.                                                                                                              | Background activity |

---

## 🧱 Tech stack

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Kotlin](https://img.shields.io/badge/Kotlin-7F52FF?style=for-the-badge&logo=kotlin&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Mapbox](https://img.shields.io/badge/Mapbox-000000?style=for-the-badge&logo=mapbox&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

</div>

| Area                 | Choice                                                     |
| -------------------- | ---------------------------------------------------------- |
| UI & state           | Flutter, `flutter_bloc`, `go_router`                       |
| Persistence          | Drift on SQLite, versioned migrations                      |
| Dependency injection | `get_it` + `injectable`                                    |
| Background           | `flutter_background_service` (foreground location service) |
| Arrival detection    | Google Play Services Geofencing API (Kotlin receivers)     |
| Map                  | `mapbox_maps_flutter`                                      |
| Alarms               | Native `MediaPlayer` ring + full-screen notification       |

---

## 🏗️ Architecture

```
lib/
├── core/                         shared foundation
│   ├── database/                 Drift schema and migrations
│   ├── di/                       get_it / injectable wiring
│   ├── routes/                   route names
│   ├── services/                 alarm, geofence, background, settings, tones
│   ├── theme/                    colour, type and gradient tokens
│   ├── utils/                    toasts, buttons, helpers
│   └── widgets/                  motion, sheets, icons, backgrounds
└── features/
    ├── infrastructure_validation/   bloc, onboarding, permission checks
    ├── reminders/                   list, create/edit, map picker, alarm screen
    │   ├── data/  domain/  presentation/
    ├── settings/                    permissions, monitoring, alarm tone, vibration, about
    └── splash/

android/app/src/main/kotlin/com/pk/reminders/
├── alarm/                        AlarmRinger, AlarmReceiver, scheduler
├── geofence/                     GeofenceManager, broadcast receiver, watchdog, boot
└── MainActivity.kt               method channels to Dart

assets/audio/                     bundled alarm tones (single source of truth)
test/                             unit and widget tests (flutter test)
```

Design rules the codebase follows:

- **Business logic lives in blocs and services.** Widgets render state and forward user intent.
- **Native owns the moments that must not be missed.** Ringing and geofence hand-off never wait on Flutter.
- **One source of truth per value.** The saved tone and vibration pattern are read by both Dart and native code from the same preferences file.

---

## 🧪 Quality

| Check               | Command                                                        |  Runs in CI  |
| ------------------- | -------------------------------------------------------------- | :----------: |
| Static analysis     | `flutter analyze`                                              |      ✅      |
| Unit & widget tests | `flutter test`                                                 |      ✅      |
| Release build       | `flutter build apk --release`                                  | ✅ (on tags) |
| Device verification | real Android device: lock the phone, drive or simulate a route |    manual    |

Background reliability (geofences, Doze, OEM limits) can only be verified on a physical device. See [CONTRIBUTING.md](CONTRIBUTING.md#testing-on-a-physical-device).

---

## 🧯 Troubleshooting

<details>
<summary><b>The alarm didn't ring when I arrived</b></summary>

1. Check **Settings → Permissions**. Every row should read _Granted_.
2. Check that **Background monitoring** is on, with the reminder count you expect.
3. On your phone's battery settings, set the app to _Unrestricted_ and allow auto-launch (see [Install](#-install)).
4. Run **Settings → Play test alarm**. If it doesn't sound, the problem is the phone's sound or vibration settings, not the app.

</details>

<details>
<summary><b>My tone change didn't apply</b></summary>

The tone you choose in **Settings → Alarm tone** applies to every reminder. Pick the tone, then tap **Use this tone**. The preview in the picker plays what you tap.

</details>

<details>
<summary><b>Monitoring turned off by itself</b></summary>

Some OEM battery managers stop background services aggressively. Lock the app in Recent apps and set it to _Unrestricted_. The watchdog restarts monitoring within about five minutes once it's allowed to run.

</details>

---

## 🗺️ Roadmap

- [ ] Fresh-install permission audit (grant and deny paths)
- [ ] Approach-guidance polish for the 10 km approach fence
- [ ] iOS background-location validation (Android-first today)

Have an idea? [Open a feature request](https://github.com/pavan-marthala/location_reminder/issues/new?template=feature_request.md).

---

## 🤝 Contributing

Contributions are welcome, from a typo fix to a new feature. Start with [**CONTRIBUTING.md**](CONTRIBUTING.md), then:

1. Fork the repository and branch from the default branch (`feat/…`, `fix/…`, `docs/…`).
2. Run `flutter analyze` and `flutter test` before you push.
3. Open a pull request using the template. CI must be green.

Please read the [**Code of Conduct**](CODE_OF_CONDUCT.md) first.

<a href="https://github.com/pavan-marthala/location_reminder/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=pavan-marthala/location_reminder" alt="Contributors" />
</a>

---

## 🔒 Security

Please don't report vulnerabilities in public issues. See [**SECURITY.md**](SECURITY.md) for private reporting.

---

## 📄 License

Licensed under the **Apache License, Version 2.0**. See [LICENSE](LICENSE). The app's _About_ screen shows the licence and the open-source libraries it uses.

---

## 👤 Maintainer

**Pawan Kalyan** · [@pavan-marthala](https://github.com/pavan-marthala)

If Location Reminders saved you a missed stop, a ⭐ on the repository helps others find it.

<div align="center">

<sub>Built with Flutter, Kotlin and a lot of time spent on the sleeper's side of the train.</sub>

</div>
