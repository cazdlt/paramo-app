# AGENTS.md: Páramo

Flutter + native Kotlin Android app (`com.kolibrika.paramo`) for mindful app usage with breathing delays and configurable session time limits. API 24+ (`flutter.minSdkVersion`), `compileSdk` 37, `targetSdk` `flutter.targetSdkVersion` (36).

## Quick Commands
```bash
flutter pub get
flutter gen-l10n                             # After editing lib/l10n/app_*.arb
flutter analyze
./scripts/build_release.sh                   # Signed release .aab + .apk (R8 enabled)
./scripts/install_on_phone.sh                # Build & install release APK on phone
./scripts/install_on_phone.sh --install-only # Install existing release APK
./scripts/check_phone_perf.sh                # Inspect :monitor RAM, CPU, and Usage Access
./scripts/run_app.sh                         # Auto-launches emulator
```

## Core Constraints
- **Process isolation**: Monitoring (`AppMonitorService`, `DelayActivity`, `TimeExpiredActivity`, `PauseScreenStyle`, `SessionSwitchPill`, `StatsDatabase`, `TimeExpirationReceiver`, `BootReceiver`) runs in `android:process=":monitor"`.
- **Cross-process config**: Never read `FlutterSharedPreferences` directly from `:monitor`. Write via `SharedPreferences`, call `AppMonitorService.syncConfig()` so `MainActivity` updates `filesDir/monitor_config.json` atomically, and read via `MonitorConfig.load(context)`.
- **Privacy / Manifest**: No `INTERNET` permission in release, `<queries>` instead of `QUERY_ALL_PACKAGES`, `android:allowBackup="false"`, `FOREGROUND_SERVICE_TYPE_SPECIAL_USE`, optional `POST_NOTIFICATIONS` / `SCHEDULE_EXACT_ALARM`.
- **Localization**: Every user-facing string must be updated in `en`, `es`, and `pt` (`lib/l10n/app_*.arb` + `android/app/src/main/res/values*/strings.xml`).
- **Release builds**: Require `android/key.properties` (gitignored); R8 minification and resource shrinking are enabled.
- **Cloudflare (`site/`)**: Migrated to `cf` (`site/cloudflare.config.ts` + `site/wrangler.config.ts`). Deploy from `site/` with `CLOUDFLARE_ACCOUNT_ID=b25c7dbb5cdb59a9efeb93291b28b094 npm run deploy` (never hardcode the account ID in `package.json`, and never deploy without targeting `strtchy`). On Homebrew, `cf` is installed via `brew install cloudflare-cli` (not `brew install cf`).

## Code Conventions
- **Dart**: camelCase variables, PascalCase classes, `StatefulWidget` with `setState()`, `package:material_ui/material_ui.dart`, Material 3, no comments.
- **Kotlin**: `Handler`/`Looper` or `ExecutorService` (no coroutines), `Log.d(TAG, "message")`, no comments.

## Key Constants
- Delay range: `1–30` seconds (default: `5`).
- Time limit options: default `[2, 5, 10]` minutes (max 3 from `[2, 5, 10, 15, 20, 30]`).
- Adaptive polling (`AppMonitorService`): `250 ms` idle, `500 ms` locked, `1000 ms` active session.
- App icon cache: `96×96` PNG (`4 MB` `LruCache` in `MainActivity`).

## Reference Docs (read when relevant)
- [docs/architecture.md](docs/architecture.md): `:monitor` process, `MonitorConfig.kt`, MethodChannel, session tracking, onboarding flow, theming, i18n, and `site/`.
- [docs/play-store.md](docs/play-store.md): Closed testing status, release signing, assets, Play Console declarations, and EN/ES/PT store listing copy.
- [docs/backlog.md](docs/backlog.md): Post-`v1.0.1` roadmap and tester feedback priorities.
