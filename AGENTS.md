# AGENTS.md - Extra Mind Time Development Guide

Flutter + Kotlin Android app for mindful app usage with delay screens and configurable time limits. API 24+ (`flutter.minSdkVersion`). Optimized for Android 15/16 and mid-range devices.

## Quick Commands
```bash
flutter pub get
flutter analyze
flutter build apk --release                 # Release build (with R8 shrinking)
./scripts/install_on_phone.sh               # Build & install on physical phone
./scripts/install_on_phone.sh --install-only # Install existing release APK
./scripts/check_phone_perf.sh               # Inspect :monitor RAM, CPU, and Accessibility state
./scripts/run_app.sh                        # Auto-launches emulator
flutter run -d <device_id>                  # Manual run
```

## Tech Stack
- Flutter 3.50.1+ (`Dart 3.14.0+`, `package:material_ui/material_ui.dart`) + Kotlin (`2.4.20`)
- Android Gradle Plugin `9.3.1`, Gradle `9.5.0`, JDK 17, `compileSdk`/`targetSdk` 36
- Release builds enable R8 minification (`isMinifyEnabled = true`, `isShrinkResources = true`, `android/app/proguard-rules.pro`)
- `MonitorConfig.kt`: Atomic JSON config file (`filesDir/monitor_config.json`) shared across the main Flutter process and the isolated `:monitor` process (with one-time fallback migration from `FlutterSharedPreferences`)
- MethodChannel: `com.example.extra_mind_time/monitor` for Flutter<->Kotlin communication

## Architecture
- **Main process (Flutter UI)**: `lib/` handles permissions, app selection, settings, and writes `FlutterSharedPreferences`, then calls `syncConfig` to atomically update `monitor_config.json` and notify `:monitor`.
- **Isolated `:monitor` process (Kotlin native)**: `AppAccessibilityService.kt`, `AppMonitorService.kt`, `DelayActivity.kt`, `TimeExpiredActivity.kt`, `PauseScreenStyle.kt`, `TimeExpirationReceiver.kt`, and `BootReceiver.kt` all run in `android:process=":monitor"` so Android can evict the Flutter engine when the UI is closed.
- **Event-driven detection**: `AppAccessibilityService` listens exclusively to `TYPE_WINDOW_STATE_CHANGED` (`canRetrieveWindowContent="false"`) with zero background polling, ignoring SystemUI and the active keyboard (IME).
- **Countdown & expiration**: `AppMonitorService` schedules real `AlarmManager` alarms (`TimeExpirationReceiver`) and uses Android's native chronometer notification (`setUsesChronometer(true)` + `setChronometerCountDown(true)` + `setOnlyAlertOnce(true)`), eliminating 1-second loops and per-second `notify()` calls.

## Critical Patterns

### Cross-Process Config (`MonitorConfig.kt`)
- Flutter saves settings to `SharedPreferences` (`selected_apps`, `app_names`, `delay_seconds`, `mindful_message`, `background_color`, `time_limit_options`, `time_expired_message`, `is_monitoring`) and calls `AppMonitorService.syncConfig()`.
- `MainActivity` converts `FlutterSharedPreferences` into `MonitorConfig`, writes `monitor_config.json` atomically, and sends `ACTION_RELOAD_CONFIG` to `AppMonitorService` if monitoring is active.
- `:monitor` components read `MonitorConfig.load(context)` instead of reading `SharedPreferences` directly across processes.

### MethodChannel Methods (`com.example.extra_mind_time/monitor`)
- `startMonitoring`: Syncs config (`isMonitoring = true`) and starts foreground service
- `stopMonitoring`: Syncs config (`isMonitoring = false`) and stops foreground service
- `syncConfig`: Syncs config to `monitor_config.json` and sends `ACTION_RELOAD_CONFIG` if active
- `isAccessibilityEnabled`: Checks `Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES`
- `openAccessibilitySettings`: Opens Android Accessibility Settings
- `getLaunchableApps`: Returns launchable apps (`ACTION_MAIN` + `CATEGORY_LAUNCHER`) on a background executor without bitmaps
- `getAppIcon`: Loads, resizes (`96x96` PNG), and `LruCache`-caches an app icon on demand

### Session Tracking
- User selects time limit -> `SessionData(expiresAtMillis, ...)` starts and `AlarmManager` alarm is scheduled
- User switches to a different monitored app -> current session ends, alarm cancelled, delay screen shows for new app
- User switches to a non-monitored app or screen turns off (`ACTION_SCREEN_OFF`) -> session pauses (`remainingMillisWhenPaused` saved, alarm cancelled) and resumes on return / `ACTION_USER_PRESENT`
- User clicks "Stay Mindful" -> no session started
- Alarm fires (`TimeExpirationReceiver`) -> `AppMonitorService.onSessionExpired()` shows `TimeExpiredActivity`

### Direct Method Calls (within `:monitor`)
- `DelayActivity` calls `AppMonitorService.getInstance()?.onDelayScreenFinished(packageName, appName, timeLimitMinutes, isStayingMindful)` directly
- `TimeExpiredActivity` calls `AppMonitorService.getInstance()?.onTimeLimitExtended(packageName, appName, extraMinutes)` directly

### Broadcast Communication
- `com.example.extra_mind_time.EXTEND_TIME`: User clicked +1 min in countdown notification (package-scoped explicit broadcast)
- `com.example.extra_mind_time.CLEAR_STUCK_STATE`: Fallback broadcast if `DelayActivity` is destroyed without notifying the service

## Android 15 & Reliability
- **Exact Alarms**: Uses `SCHEDULE_EXACT_ALARM` with runtime check `canScheduleExactAlarms()` and fallback to `setAndAllowWhileIdle`.
- **Service Type**: Uses `FOREGROUND_SERVICE_TYPE_SPECIAL_USE` for API 34+ compliance.
- **Persistence**: `START_STICKY` in `onStartCommand`, `AppAccessibilityService.onServiceConnected`, and `BootReceiver` resume monitoring after reboot/restart.
- **Lifecycle**: `DelayActivity` and `TimeExpiredActivity` stop `BreathingHaloView` animations and finish themselves in `onStop`.

## Design System & Theming
- **Palette & Tokens (`lib/theme/app_theme.dart`)**: `MistPalette` (`ThemeExtension`) defines Light (`#EFF2EE` canvas, `#F8FAF7` surface, `#2C463B` accent) and Dark (`#101613` canvas, `#18211D` surface, `#9CC2B0` accent) mineral tokens. No heavy card elevations or decorative icons/emojis.
- **Theme Mode**: `ThemeController` (`ValueNotifier<ThemeMode>`) defaults to `ThemeMode.system` and persists `theme_mode` (`system` | `light` | `dark`) in `SharedPreferences`, configurable in `SettingsScreen`.
- **Typography**: `Plus Jakarta Sans` (`400`, `500`, `600`) bundled offline in `assets/fonts/` (Flutter) and `android/app/src/main/res/font/` (Kotlin overlays).
- **Native Pause Overlays (`PauseScreenStyle.kt`)**: Shared radial gradient background derived from `backgroundColor`, luminance-based foreground contrast, pill `RippleDrawable` buttons, and `BreathingHaloView` (`Canvas` concentric halo + countdown progress arc). Default pause color: Deep Moss (`0xFF1E2E27`).

## Code Conventions
- **Dart**: camelCase variables, PascalCase classes, StatefulWidget with setState(), `package:material_ui/material_ui.dart`, Material 3, no comments
- **Kotlin**: Handler/Looper or ExecutorService (not coroutines), `Log.d(TAG, "message")`, no comments

## Git Operations
- **NEVER commit automatically** unless explicitly asked by the user
- Let the user handle all git operations (add, commit, push, etc.) unless specifically instructed

## Key Constants
- Delay range: 1-30 seconds (default: 5)
- Time limit options: Default [2, 5, 10] minutes (configurable, max 3 options from [2,5,10,15,20,30])
- App icon cache size: 96x96 PNG (4 MB `LruCache` in `MainActivity`)
