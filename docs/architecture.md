# Páramo: Architecture

Technical reference for Páramo's Flutter + native Kotlin Android architecture.

## Process Isolation

Páramo splits execution into two Android processes so the OS can reclaim the Flutter engine memory when the UI is closed:

- **Main process (Flutter UI)**: `lib/` handles onboarding, permissions, app selection, settings (via `SettingsRepository`), and local stats views. Writes settings to `FlutterSharedPreferences`, then calls `syncConfig` to update `monitor_config.json` atomically and notify `:monitor`.
  - Shared UI modules include `lib/widgets/permissions_hints.dart` (permission guide cards and steps) and `lib/widgets/settings/` (`settings_core_sections.dart`, `pause_customization_section.dart`, `settings_collapsible_card.dart`).
  - App icon file paths are stored separately in `MonitorSettings.iconPaths` (`app_icon_paths` key) instead of inside `monitor_config.json`.
  - Kotlin bridge: `MainActivity.kt` (MethodChannel host, launchable app query on background executor, `96x96` PNG icon `LruCache`, stats queries).
- **Isolated `:monitor` process (Kotlin native)**: declared with `android:process=":monitor"` in `AndroidManifest.xml`:
  - `AppMonitorService.kt`: `specialUse` foreground service, adaptive polling, native chronometer notification, `AlarmManager` scheduling.
  - `SessionManager.kt`: tracks active/paused session state, expiry, and usage flushing across monitored apps.
  - `BasePauseActivity.kt`: shared base activity for the full-screen native pause overlays.
  - `DelayActivity.kt`: full-screen breathing pause overlay.
  - `TimeExpiredActivity.kt`: full-screen session expiration overlay.
  - `PauseScreenStyle.kt`: shared radial gradient background, luminance-based contrast, pill `RippleDrawable` buttons, and `BreathingHaloView` (`Canvas`).
  - `SessionSwitchPill.kt`: brief non-interactive floating pill reminder when switching apps during an active session.
  - `StatsDatabase.kt`: local SQLite database (`mindful_stats.db`) recording pauses, avoided opens, and session usage history.
  - `TimeExpirationReceiver.kt`: `BroadcastReceiver` triggered by `AlarmManager` when a session expires.
  - `BootReceiver.kt`: resumes monitoring on `BOOT_COMPLETED` / `QUICKBOOT_POWERON` if `isMonitoring` is enabled.
- **Shared config**: `MonitorConfig.kt` is used by both processes to read/write `filesDir/monitor_config.json`.

## Cross-Process Config (`MonitorConfig.kt`)

`:monitor` components must never read `FlutterSharedPreferences` directly across processes.

1. Flutter saves settings to `SharedPreferences` and calls `AppMonitorService.syncConfig()`.
2. `MainActivity` converts `FlutterSharedPreferences` into `MonitorConfig`, writes `monitor_config.json.tmp`, renames atomically to `monitor_config.json`, and sends `ACTION_RELOAD_CONFIG` to `AppMonitorService` if active.
3. `:monitor` reads `MonitorConfig.load(context)` (with one-time fallback migration from `FlutterSharedPreferences` if the JSON file does not exist yet).

Fields in `MonitorConfig`:
- `selectedApps` (`Set<String>`)
- `appNames` (`Map<String, String>`)
- `delaySeconds` (`Int`, default `5`, range `1–30`)
- `mindfulMessage` (`String`)
- `backgroundColor` (`Int`, default Deep Moss `0xFF1E2E27`)
- `timeLimitOptions` (`List<Int>`, default `[2, 5, 10]`, max 3 from `[2, 5, 10, 15, 20, 30]`)
- `timeExpiredMessage` (`String`)
- `isMonitoring` (`Boolean`, default `false`)
- `pauseTimerOnLeave` (`Boolean`, default `false`)

## MethodChannel (`com.kolibrika.paramo/monitor`)

| Method | Purpose |
| --- | --- |
| `startMonitoring` | Syncs config (`isMonitoring = true`) and starts foreground service |
| `stopMonitoring` | Syncs config (`isMonitoring = false`) and stops foreground service |
| `syncConfig` | Atomically writes `monitor_config.json` and sends `ACTION_RELOAD_CONFIG` if active |
| `isUsageAccessGranted` | Checks `AppOpsManager.OPSTR_GET_USAGE_STATS` |
| `openUsageAccessSettings` | Opens Android Usage Access Settings |
| `getLaunchableApps` | Returns launchable apps (`ACTION_MAIN` + `CATEGORY_LAUNCHER`) on a background executor without bitmaps |
| `getAppIcon` | Loads, resizes (`96x96` PNG), and caches an app icon (`4 MB` `LruCache`) on demand |
| `getStats` | Queries `StatsDatabase` (`mindful_stats.db`) since `sinceMillis` |
| `resetStats` | Clears all local rows in `StatsDatabase` |

## Foreground Detection & Session Tracking

- **Adaptive polling**: `AppMonitorService` polls `UsageStatsManager.queryEvents()` on a background `HandlerThread` (`MonitorPoller`, `THREAD_PRIORITY_BACKGROUND`):
  - `250 ms` idle (`POLL_IDLE_INTERVAL_MS`)
  - `500 ms` while locked (`POLL_LOCKED_INTERVAL_MS`)
  - `1000 ms` during an active session (`POLL_SESSION_INTERVAL_MS`)
  - Paused on `ACTION_SCREEN_OFF`, resumed on `ACTION_USER_PRESENT`
  - Ignores SystemUI and the active keyboard (IME).
- **Countdown & expiration**: Schedules real `AlarmManager` alarms (`TimeExpirationReceiver`) and uses Android's native chronometer notification (`setUsesChronometer(true)`, `setChronometerCountDown(true)`, `setOnlyAlertOnce(true)`), avoiding 1-second loops and per-second `notify()` calls.
- **Session lifecycle**:
  - Time limit selected -> `SessionData(expiresAtMillis, ...)` starts and alarm is scheduled.
  - Switch to another monitored app -> keeps the shared session active, flushes usage for the previous app, updates the notification, and shows `SessionSwitchPill`.
  - Switch to non-monitored app or screen off -> if `pauseTimerOnLeave` is enabled, session pauses (`remainingMillisWhenPaused` saved, alarm cancelled) and resumes on return / `ACTION_USER_PRESENT`.
  - "Stay Mindful" selected -> no session started, avoided open recorded in `StatsDatabase`.
  - Alarm fires -> `AppMonitorService.onSessionExpired()` launches `TimeExpiredActivity`.
- **In-process communication (`:monitor`)**:
  - `DelayActivity` confirms presentation in `onCreate` via `AppMonitorService.getInstance()?.onDelayScreenPresented(...)`; unconfirmed launches retry after `1.5 s` (up to `3` attempts) while polling stays at `250 ms`, and confirmed screens use the `60 s` stuck timeout.
  - `DelayActivity` calls `AppMonitorService.getInstance()?.onDelayScreenFinished(...)`.
  - `TimeExpiredActivity` calls `AppMonitorService.getInstance()?.onTimeLimitExtended(...)`.
  - Fallback broadcast: `com.kolibrika.paramo.CLEAR_STUCK_STATE` if `DelayActivity` is destroyed without notifying the service.

## Onboarding & Permissions UX

Flow: `IntroScreen` → `PermissionsBridgeScreen` → `PermissionsScreen` → `AppSelectionScreen` → `OnboardingDoneScreen` → `HomeScreen`.

- Smooth `AnimatedSwitcher` transitions in `InitialScreen` (`lib/main.dart`) and `PermissionsScreen`.
- Only the **2 required permissions** appear in onboarding, with human purpose-first titles:
  1. **Usage Access**: 2-step visual guide (toggle → go back to Páramo), brief `750 ms` confirmation, then completed anchor at top of step 2.
  2. **Display Over Other Apps**: 3-step visual guide (find Páramo in app list → toggle → go back to Páramo).
- **Optional permissions** (`Notifications`, `Exact Alarms`) live outside onboarding in a dismissible banner on `HomeScreen` (`optional_permissions_banner_dismissed`) and under `SettingsScreen` → Advanced.
- **App Selection (`AppSelectionScreen`)**: Ranked relevance search (exact name > startsWith > word startsWith > name contains > package contains) and popular picks suggestions during onboarding. Editable from both `HomeScreen` and `SettingsScreen`.
- **Done screen (`OnboardingDoneScreen`)**: Instructs the user to leave Páramo and open a chosen app to experience the real pause, with `Go to home` persisting `has_seen_intro = true`.

## Android 15/16 & Privacy Compliance

- **No `INTERNET` permission in release**: Only present in Flutter's `debug` and `profile` manifests.
- **Package visibility**: Uses `<queries>` (`ACTION_MAIN` + `CATEGORY_LAUNCHER`) instead of `QUERY_ALL_PACKAGES`.
- **Backup disabled**: `android:allowBackup="false"` keeps data strictly local and prevents restoring `is_monitoring = true` onto a device without permissions.
- **Exact alarms**: Uses `SCHEDULE_EXACT_ALARM` with runtime `canScheduleExactAlarms()` check and fallback to `setAndAllowWhileIdle`.
- **Service type & icon**: `FOREGROUND_SERVICE_TYPE_SPECIAL_USE` (`PROPERTY_SPECIAL_USE_FGS_SUBTYPE` declared) and monochrome vector notification icon `res/drawable/ic_stat_paramo.xml`.
- **Persistence & lifecycle**: `START_STICKY` in `onStartCommand` and `BootReceiver` resume monitoring after reboot. `DelayActivity` and `TimeExpiredActivity` stop `BreathingHaloView` animations and finish in `onStop`.
- **Release shrinking & signing**: R8 enabled (`isMinifyEnabled = true`, `isShrinkResources = true`); `android/app/proguard-rules.pro` keeps only the 6 Android entry points and strips `Log.v`/`Log.d`. `scripts/build_release.sh` verifies AAB signatures with `jarsigner` and APK signatures with `apksigner`.

## Design System & Theming

- **Palette & tokens (`lib/theme/app_theme.dart`)**: `MistPalette` (`ThemeExtension`) defines Light (`#EFF2EE` canvas, `#F8FAF7` surface, `#2C463B` accent) and Dark (`#101613` canvas, `#18211D` surface, `#9CC2B0` accent) mineral tokens.
- **Theme mode**: `ThemeController` (`ValueNotifier<ThemeMode>`) defaults to `ThemeMode.system` and persists `theme_mode` (`system` | `light` | `dark`) in `SharedPreferences`.
- **Typography**: `Plus Jakarta Sans` (`400`, `500`, `600`) bundled offline in `assets/fonts/` (Flutter) and `android/app/src/main/res/font/` (Kotlin overlays).
- **Native pause overlays**: Default background is Deep Moss (`0xFF1E2E27`).

## Localization (i18n)

- **Flutter**: Configured via `l10n.yaml` (`arb-dir: lib/l10n`, `template-arb-file: app_en.arb`, `generate: true`). Locales: `en` (`app_en.arb`), `es` (`app_es.arb`), `pt` (`app_pt.arb`, Brazilian Portuguese). Run `flutter gen-l10n` after editing ARB files.
- **Android native (`:monitor`)**: Strings live in `android/app/src/main/res/values/strings.xml` (EN), `values-es/strings.xml` (ES), and `values-pt/strings.xml` (PT), using `<plurals>` for app counts and referenced via `R.string` / `R.plurals`.

## Website & Privacy Policy

Static assets hosted on Cloudflare Workers Static Assets (`paramo-site`) under the `strtchy` account (`b25c7dbb5cdb59a9efeb93291b28b094`, not `Cazdlt@gmail.com's Account`). Source is in `site/public/`, configured via `site/cloudflare.config.ts` and `site/wrangler.config.ts` (no JS Worker):

- Landing: `https://paramo.kolibrika.com/` (EN default with browser language auto-detect), `/es` (ES), `/pt` (PT-BR); `/en` redirects 301 to `/`.
- Privacy Policy: `https://paramo.kolibrika.com/privacy` (ES), `/privacy/en` (EN), `/privacy/pt` (PT-BR)

Deploy from `site/` with `cf` (pass `CLOUDFLARE_ACCOUNT_ID` in the shell rather than hardcoding it in `package.json`):

```bash
cd site && CLOUDFLARE_ACCOUNT_ID=b25c7dbb5cdb59a9efeb93291b28b094 npm run deploy
```

Always pass `CLOUDFLARE_ACCOUNT_ID` (or configure a dedicated `cf` profile) so the deploy targets `strtchy` instead of creating a duplicate Worker in the other account. `site/package.json` holds only local `devDependencies` (`cf`, `wrangler`, `typescript`); only `site/public/` is uploaded. On macOS Homebrew, install the CLI with `brew install cloudflare-cli` (not `brew install cf`, which is an unrelated timestamp tool).

Keep `/privacy*` aligned with `AndroidManifest.xml` (currently `<queries>`, optional `POST_NOTIFICATIONS` / `SCHEDULE_EXACT_ALARM`, no `INTERNET` in release, `android:allowBackup="false"`).
