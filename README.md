# Páramo: Mindful Screen Time

A Flutter + native Kotlin Android app that interrupts automatic app opening with a breathing pause and simple session time limits. Offline, open source (AGPL-3.0), and free.

> **Status:** `v1.0.1` (`1.0.1+2`, `com.kolibrika.paramo`) in repo; `v1.0.0` (`1.0.0+1`) submitted to **Google Play Closed testing**.
> Links: [Website](https://paramo.kolibrika.com) · [Google Play](https://play.google.com/store/apps/details?id=com.kolibrika.paramo) · [GitHub](https://github.com/cazdlt/paramo-app) · Privacy Policy: [ES](https://paramo.kolibrika.com/privacy) · [EN](https://paramo.kolibrika.com/privacy/en) · [PT-BR](https://paramo.kolibrika.com/privacy/pt)

## Features

- **Guided Onboarding**: Breathing intro, transition bridge, 2 required permissions (`Usage Access` and `Display Over Other Apps`) with visual step-by-step guides, app selection with popular picks, and a closing screen.
- **Optional Permissions Banner**: `Notifications` and `Exact Alarms` stay out of onboarding and appear as dismissible suggestions in Home and Settings -> Advanced.
- **Breathing Pause**: Customizable `1-30 s` countdown with an animated halo and custom message before opening selected apps.
- **Session Time Limits**: Choose up to 3 quick options from `2, 5, 10, 15, 20, or 30` minutes.
- **Native Countdown Notification**: Uses Android's native chronometer countdown with zero per-second polling.
- **Switch Reminder**: Brief, non-interactive floating pill reminder when switching apps during an active session.
- **Local Stats**: On-device SQLite database (`mindful_stats.db`) tracking pauses, avoided opens, and sessions, clearable anytime from Settings.
- **Themes & Localization**: System / Light / Dark themes, mineral pause backgrounds, bundled `Plus Jakarta Sans` typography, and English, Spanish, and Portuguese (Brazil).
- **Privacy**: No `INTERNET` permission in release, no `AccessibilityService`, no `QUERY_ALL_PACKAGES`, no accounts, no ads, no analytics, and `android:allowBackup="false"`.
- **Process-Isolated Monitoring**: Native `:monitor` process allows Android to reclaim Flutter UI memory when closed.

## Permissions

- **Usage Access** *(required)*: Detects foreground app switches locally via `UsageStatsManager.queryEvents()`.
- **Display Over Other Apps** *(required)*: Shows the breathing pause, time-expired overlays, and floating session reminder pill.
- **Notifications** *(optional)*: Displays the ongoing session countdown notification.
- **Exact Alarms** *(optional)*: Triggers session expiration accurately via `AlarmManager` (falls back to `setAndAllowWhileIdle`).
- **Run at Startup**: Resumes monitoring after reboot when enabled.

## Getting Started

### Prerequisites

- Flutter SDK `3.50.1+` / Dart `3.13.0+`
- JDK 17
- Android SDK (`minSdk 24`, `targetSdk 36`, `compileSdk 37`)
- Android device or emulator

### Run Locally

```bash
flutter pub get
flutter gen-l10n
./scripts/run_app.sh
```

### Testing

```bash
flutter test
cd android && ./gradlew :app:testDebugUnitTest
```

### Build & Install on a Physical Phone

Release builds require `android/key.properties` (see [docs/play-store.md](docs/play-store.md#release-build--signing)).

```bash
./scripts/install_on_phone.sh                # Build & install release APK
./scripts/install_on_phone.sh --install-only # Install existing APK
./scripts/install_on_phone.sh -s <device_id> # Target a specific device
./scripts/check_phone_perf.sh                # Check :monitor RAM, CPU, and Usage Access
```

## Architecture Overview

- **Main process (Flutter UI)**: `lib/` manages onboarding, settings, app selection, and local stats, syncing changes atomically to `filesDir/monitor_config.json`.
- **Native `:monitor` process (Kotlin)**: `AppMonitorService` (`specialUse` foreground service) uses adaptive `UsageStatsManager` polling (`250 ms` idle, `500 ms` locked, `1000 ms` active session, paused on screen off), `AlarmManager` expiration (`TimeExpirationReceiver`), `StatsDatabase` (`mindful_stats.db`), `SessionSwitchPill`, and native overlay screens (`DelayActivity`, `TimeExpiredActivity`).
- **Release Optimization**: Built with R8 minification and resource shrinking.

## Documentation

- [docs/architecture.md](docs/architecture.md): Process isolation, `MonitorConfig.kt`, MethodChannel, onboarding UX, theming, i18n, and website setup.
- [docs/play-store.md](docs/play-store.md): Play Console status, release signing, graphic assets, declarations, and EN/ES/PT listing copy.
- [docs/backlog.md](docs/backlog.md): Post-`v1.0.1` roadmap and tester feedback priorities.
- [AGENTS.md](AGENTS.md): Guide for coding agents.

## License

This project is open source under the [GNU Affero General Public License v3.0 (AGPL-3.0)](LICENSE).
