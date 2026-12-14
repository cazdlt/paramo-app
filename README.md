# Extra Mind Time - Mindful App Usage Manager

A Flutter + native Kotlin Android app that helps you be more intentional with your app usage by showing a mindful delay screen when you open selected apps, followed by configurable time limits. Optimized for Android 15 and low overhead on mid-range devices.

## Features

- **Permission Management**: Guided setup for Accessibility Service, Display Over Other Apps, Notifications, and Exact Alarms, with automatic refresh on return from Settings.
- **Fast App Selection**: Lists launchable apps cleanly and loads resized icons lazily on demand.
- **Mindful Delay**: Customizable countdown with a mindful message before opening monitored apps.
- **Time Limits**: Select time limits (2, 5, 10, 15, 20, or 30 minutes) for monitored apps.
- **Native Countdown Notification**: Persistent low-priority notification uses Android's native chronometer countdown without background polling or per-second notification updates.
- **Quick Extensions**: Add +1 minute to your time limit directly from the notification.
- **Customizable UI**: Set background colors and personalized messages for delay and expiration screens.
- **Smart Session Management**: Pauses your timer when switching to unmonitored apps or turning off the screen, and ends sessions when switching to another monitored app.
- **Process-Isolated Native Monitoring**: Monitoring runs in a lightweight native `:monitor` process so Android can reclaim the Flutter UI memory when closed.

## How It Works

1. **Grant Permissions**: Enable the Accessibility Service (plus overlay, notifications, and exact alarms).
2. **Select Apps**: Choose which launchable apps you want to add mindful limits to.
3. **Configure Settings**: Set your delay duration, time limit options, and custom messages.
4. **Start Monitoring**: Enable the monitoring service.
5. **Mindful Pause**: When you open a selected app, the Accessibility Service detects the window change instantly and shows your delay screen.
6. **Choose Time Limit**: After the pause, select how long you want to use the app.
7. **Track Time**: A native chronometer notification tracks remaining time and `AlarmManager` triggers `TimeExpiredActivity` precisely when time runs out.

## Permissions Required

- **Accessibility Service**: To detect foreground app switches (`TYPE_WINDOW_STATE_CHANGED`) instantly without polling or reading screen content. On Android 13+ sideloaded APKs, open App Info -> 3-dot menu -> Allow restricted settings if the toggle is greyed out.
- **Display Over Other Apps**: To show the delay and time-expired screens over other applications.
- **Notifications**: To run the background monitoring service and display the active timer notification.
- **Exact Alarms**: To trigger time-limit expiration accurately via `AlarmManager`.
- **Run at Startup**: To resume monitoring automatically after a device reboot.

## Installation

### Prerequisites

- Flutter SDK (^3.9.2)
- Android SDK (API level 22 or higher)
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

Or use the provided script:
```bash
./scripts/run_app.sh
```

## Technical Details

### Architecture

- **Flutter (UI, main process)**: Handles permissions, settings, and app selection, syncing configuration atomically to `monitor_config.json`.
- **Kotlin (`:monitor` process)**:
  - `AppAccessibilityService`: Event-driven foreground app detection (`TYPE_WINDOW_STATE_CHANGED`, `canRetrieveWindowContent="false"`).
  - `AppMonitorService`: Foreground service (`specialUse`) managing session state, screen-off pause/resume, native chronometer notifications, and `AlarmManager` scheduling.
  - `TimeExpirationReceiver`: `BroadcastReceiver` triggered by `AlarmManager` when a session expires.
  - `DelayActivity` / `TimeExpiredActivity`: Lightweight native full-screen overlay UIs receiving configuration via Intent extras.

## License

This project is open source and available under the MIT License.

---

**Note**: This app is designed for Android and requires minimum API level 22 (Android 5.1).
