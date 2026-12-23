# AGENTS.md - Páramo Development Guide

Flutter + Kotlin Android app for mindful app usage with delay screens and configurable time limits. API 24+ (`flutter.minSdkVersion`). Optimized for Android 15/16 and mid-range devices.

## Quick Commands
```bash
flutter pub get
flutter analyze
flutter build apk --release                 # Release build (with R8 shrinking)
./scripts/install_on_phone.sh               # Build & install on physical phone
./scripts/install_on_phone.sh --install-only # Install existing release APK
./scripts/check_phone_perf.sh               # Inspect :monitor RAM, CPU, and Usage Access state
./scripts/run_app.sh                        # Auto-launches emulator
flutter run -d <device_id>                  # Manual run
```

## Tech Stack
- Flutter 3.50.1+ (`Dart 3.14.0+`, `package:material_ui/material_ui.dart`) + Kotlin (`2.4.20`)
- Android Gradle Plugin `9.3.1`, Gradle `9.5.0`, JDK 17, `compileSdk` 37 / `targetSdk` `flutter.targetSdkVersion` (36)
- Release builds require `android/key.properties` (explicit `GradleException` if missing) and enable R8 minification (`isMinifyEnabled = true`, `isShrinkResources = true`, `android/app/proguard-rules.pro` keeps only the 6 Android entry points and strips `Log.v`/`Log.d`)
- `MonitorConfig.kt`: Atomic JSON config file (`filesDir/monitor_config.json`) shared across the main Flutter process and the isolated `:monitor` process (with one-time fallback migration from `FlutterSharedPreferences`)
- MethodChannel: `com.kolibrika.paramo/monitor` for Flutter<->Kotlin communication

## Architecture
- **Main process (Flutter UI)**: `lib/` handles permissions, app selection, settings, and writes `FlutterSharedPreferences`, then calls `syncConfig` to atomically update `monitor_config.json` and notify `:monitor`.
- **Isolated `:monitor` process (Kotlin native)**: `AppMonitorService.kt`, `DelayActivity.kt`, `TimeExpiredActivity.kt`, `PauseScreenStyle.kt`, `TimeExpirationReceiver.kt`, and `BootReceiver.kt` all run in `android:process=":monitor"` so Android can evict the Flutter engine when the UI is closed.
- **Adaptive foreground detection**: `AppMonitorService` polls `UsageStatsManager.queryEvents()` on a background `HandlerThread` (`250 ms` idle, `1000 ms` during an active session, paused on `ACTION_SCREEN_OFF`), ignoring SystemUI and the active keyboard (IME).
- **Countdown & expiration**: `AppMonitorService` schedules real `AlarmManager` alarms (`TimeExpirationReceiver`) and uses Android's native chronometer notification (`setUsesChronometer(true)` + `setChronometerCountDown(true)` + `setOnlyAlertOnce(true)`), eliminating 1-second loops and per-second `notify()` calls.

## Critical Patterns

### Cross-Process Config (`MonitorConfig.kt`)
- Flutter saves settings to `SharedPreferences` (`selected_apps`, `app_names`, `delay_seconds`, `mindful_message`, `background_color`, `time_limit_options`, `time_expired_message`, `is_monitoring`) and calls `AppMonitorService.syncConfig()`.
- `MainActivity` converts `FlutterSharedPreferences` into `MonitorConfig`, writes `monitor_config.json` atomically, and sends `ACTION_RELOAD_CONFIG` to `AppMonitorService` if monitoring is active.
- `:monitor` components read `MonitorConfig.load(context)` instead of reading `SharedPreferences` directly across processes.

### MethodChannel Methods (`com.kolibrika.paramo/monitor`)
- `startMonitoring`: Syncs config (`isMonitoring = true`) and starts foreground service
- `stopMonitoring`: Syncs config (`isMonitoring = false`) and stops foreground service
- `syncConfig`: Syncs config to `monitor_config.json` and sends `ACTION_RELOAD_CONFIG` if active
- `isUsageAccessGranted`: Checks `AppOpsManager.OPSTR_GET_USAGE_STATS`
- `openUsageAccessSettings`: Opens Android Usage Access Settings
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
- `com.kolibrika.paramo.CLEAR_STUCK_STATE`: Fallback broadcast if `DelayActivity` is destroyed without notifying the service

## Android 15 & Reliability
- **Onboarding & Permissions UX**: Flow is `IntroScreen` → `PermissionsBridgeScreen` → `PermissionsScreen` (only the 2 required permissions: `Usage Access` with 2-step toggle → go-back hint + brief 750 ms confirmation + completed anchor, `Display Over Other Apps` with 3-step list → toggle → go-back hint; human *purpose* titles) → `AppSelectionScreen` (onboarding header + popular picks suggestions) → `OnboardingDoneScreen` (instructs user to leave Páramo and open a chosen app, with `Go to home` persisting `has_seen_intro = true`). Steps transition smoothly via `AnimatedSwitcher` in `InitialScreen` and `PermissionsScreen`. Optional permissions (`Notifications`, `Exact Alarms`) live in a dismissible banner on `HomeScreen` (`optional_permissions_banner_dismissed`) and under `SettingsScreen` → Advanced. Selected apps are editable from both `HomeScreen` and `SettingsScreen`.
- **Package Visibility & Backup**: Uses `<queries>` (`ACTION_MAIN` + `CATEGORY_LAUNCHER`) instead of `QUERY_ALL_PACKAGES`, `android:roundIcon="@mipmap/ic_launcher_round"`, and `android:allowBackup="false"` (100% local, avoids restoring `is_monitoring = true` on a new device without permissions).
- **Exact Alarms**: Uses `SCHEDULE_EXACT_ALARM` with runtime check `canScheduleExactAlarms()` and fallback to `setAndAllowWhileIdle`.
- **Service Type & Notification**: Uses `FOREGROUND_SERVICE_TYPE_SPECIAL_USE` for API 34+ compliance and monochrome vector icon `res/drawable/ic_stat_paramo.xml`.
- **Persistence**: `START_STICKY` in `onStartCommand` and `BootReceiver` resume monitoring after reboot/restart.
- **Lifecycle**: `DelayActivity` and `TimeExpiredActivity` stop `BreathingHaloView` animations and finish themselves in `onStop`.
- **App Search (`AppSelectionScreen`)**: Ranked relevance matching (exact name > startsWith > word startsWith > name contains > package contains).

## Website & Privacy Policy (Cloudflare Workers Static Assets)
- **Worker**: `paramo-site` (Cloudflare account `strtchy`, zone `kolibrika.com`), source versioned in `site/public/` and `site/wrangler.jsonc` (pure static assets, no JS Worker).
- **URLs**: `https://paramo.kolibrika.com/` (ES landing), `/en` (EN landing), `/pt` (PT-BR landing), `/privacy` (ES), `/privacy/en` (EN), `/privacy/pt` (PT-BR).
- Keep `/privacy*` aligned with `AndroidManifest.xml` (currently `<queries>` instead of `QUERY_ALL_PACKAGES`, optional `POST_NOTIFICATIONS` / `SCHEDULE_EXACT_ALARM`, and `android:allowBackup="false"`).

## Design System & Theming
- **Palette & Tokens (`lib/theme/app_theme.dart`)**: `MistPalette` (`ThemeExtension`) defines Light (`#EFF2EE` canvas, `#F8FAF7` surface, `#2C463B` accent) and Dark (`#101613` canvas, `#18211D` surface, `#9CC2B0` accent) mineral tokens. No heavy card elevations or decorative icons/emojis.
- **Theme Mode**: `ThemeController` (`ValueNotifier<ThemeMode>`) defaults to `ThemeMode.system` and persists `theme_mode` (`system` | `light` | `dark`) in `SharedPreferences`, configurable in `SettingsScreen`.
- **Typography**: `Plus Jakarta Sans` (`400`, `500`, `600`) bundled offline in `assets/fonts/` (Flutter) and `android/app/src/main/res/font/` (Kotlin overlays).
- **Native Pause Overlays (`PauseScreenStyle.kt`)**: Shared radial gradient background derived from `backgroundColor`, luminance-based foreground contrast, pill `RippleDrawable` buttons, and `BreathingHaloView` (`Canvas` concentric halo + countdown progress arc). Default pause color: Deep Moss (`0xFF1E2E27`).

## Localization (i18n)
- **Flutter**: Configured via `l10n.yaml` (`arb-dir: lib/l10n`, `template-arb-file: app_en.arb`, `generate: true` in `pubspec.yaml`). Supported locales: `en` (`app_en.arb`), `es` (`app_es.arb`), and `pt` (`app_pt.arb`, Brazilian Portuguese copy covering `pt-*`). Generated `AppLocalizations` is wired in `lib/main.dart` (`localizationsDelegates`, `supportedLocales`, `onGenerateTitle`).
- **Android native (`:monitor`)**: All notification, channel, and overlay strings live in `android/app/src/main/res/values/strings.xml` (EN), `android/app/src/main/res/values-es/strings.xml` (ES), and `android/app/src/main/res/values-pt/strings.xml` (PT), using `<plurals>` for app counts and referenced via `R.string` / `R.plurals` (plus `@string/app_name` in `AndroidManifest.xml`).
- **Maintenance**: Run `flutter gen-l10n` after editing ARB files.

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
