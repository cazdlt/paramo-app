# Páramo - Mindful Screen Time

A Flutter + native Kotlin Android app that helps you be more intentional with your app usage by showing a mindful delay screen when you open selected apps, followed by configurable time limits. Optimized for Android 15 and low overhead on mid-range devices.

## Features

- **Guided Onboarding**: Breathing intro, transition bridge, 2 required permissions (`Usage Access` and `Display Over Other Apps`), app selection with popular picks, and a closing screen with an interactive 5-second pause preview.
- **Optional Permissions Banner**: `Notifications` and `Exact Alarms` stay out of onboarding and appear as dismissible suggestions in Home and Settings → Advanced.
- **Fast App Selection**: Lists launchable apps cleanly and loads resized icons lazily on demand.
- **Mindful Delay**: Customizable countdown with a mindful message before opening monitored apps.
- **Time Limits**: Select time limits (2, 5, 10, 15, 20, or 30 minutes) for monitored apps.
- **Native Countdown Notification**: Persistent low-priority notification uses Android's native chronometer countdown without background polling or per-second notification updates.
- **Quick Extensions**: Add +1 minute to your time limit directly from the notification.
- **Customizable UI**: System, Light, and Dark themes; curated mineral pause backgrounds with live preview; and personalized messages for delay and expiration screens.
- **Smart Session Management**: Pauses your timer when switching to unmonitored apps or turning off the screen, and ends sessions when switching to another monitored app.
- **Process-Isolated Native Monitoring**: Monitoring runs in a lightweight native `:monitor` process so Android can reclaim the Flutter UI memory when closed.

## How It Works

1. **Grant Required Permissions**: Enable Usage Access and Display Over Other Apps via the guided 2-step flow (Notifications and Exact Alarms are optional and can be enabled later from Home or Settings).
2. **Select Apps**: Choose which launchable apps you want to add mindful limits to, starting from suggested popular apps or the full list.
3. **Preview & Start**: Try the interactive 5-second pause preview or go straight to Home with monitoring enabled by default.
4. **Configure Settings**: Edit selected apps, delay duration, time limit options, and custom messages from Settings.
5. **Mindful Pause**: When you open a selected app, adaptive `UsageStatsManager` polling detects the foreground switch and shows your delay screen.
6. **Choose Time Limit**: After the pause, select how long you want to use the app.
7. **Track Time**: A native chronometer notification tracks remaining time and `AlarmManager` triggers `TimeExpiredActivity` precisely when time runs out.

## Permissions Required

- **Usage Access**: To detect foreground app switches via `UsageStatsManager.queryEvents()` locally without reading screen content.
- **Display Over Other Apps**: To show the delay/time-expired screens and floating session reminder pill over other applications.
- **Notifications**: To run the background monitoring service and display the active timer notification.
- **Exact Alarms**: To trigger time-limit expiration accurately via `AlarmManager`.
- **Run at Startup**: To resume monitoring automatically after a device reboot.

## Installation

### Prerequisites

- Flutter SDK (3.50.1+ / Dart 3.14.0+)
- JDK 17
- Android SDK (API level 24+ runtime, `compileSdk`/`targetSdk` 36)
- Android device or emulator

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd extra_mind_time
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

Or use the provided scripts:
```bash
./scripts/run_app.sh
```

### Installing on a Physical Phone

Connect your Android phone with USB debugging enabled and run:
```bash
./scripts/install_on_phone.sh
```

Useful flags:
- `./scripts/install_on_phone.sh --install-only` installs the already-built `app-release.apk` without rebuilding.
- `./scripts/install_on_phone.sh -s <device_id>` targets a specific `adb` serial when multiple devices are connected.

After starting monitoring, you can verify process isolation, `:monitor` memory footprint, CPU usage, and Usage Access state with:
```bash
./scripts/check_phone_perf.sh
```

## Technical Details

### Architecture

- **Flutter (UI, main process)**: Uses `package:material_ui/material_ui.dart` for permissions, settings, and app selection, syncing configuration atomically to `monitor_config.json`.
- **Kotlin (`:monitor` process)**:
  - `AppMonitorService`: Foreground service (`specialUse`) with adaptive `UsageStatsManager` polling (`400 ms` idle, `1000 ms` during an active session, paused on screen off), session state, native chronometer notifications, and `AlarmManager` scheduling.
  - `SessionSwitchPill`: Non-interactive floating pill reminder when switching apps during an active session.
  - `StatsDatabase`: Local SQLite database (`mindful_stats.db`) for pauses, avoided opens, and session usage history.
  - `TimeExpirationReceiver`: `BroadcastReceiver` triggered by `AlarmManager` when a session expires.
  - `DelayActivity` / `TimeExpiredActivity` / `PauseScreenStyle`: Lightweight native full-screen overlay UIs with a `Canvas` breathing halo, luminance-aware contrast, and bundled `Plus Jakarta Sans` typography, receiving configuration via Intent extras.
- **Release Optimization**: Release APKs are built with R8 code minification and resource shrinking (`isMinifyEnabled = true`, `isShrinkResources = true`).

## License

This project is open source and available under the MIT License.

---

**Note**: This app is designed for Android and requires minimum API level 24 (Android 7.0).
