# Backlog

Roadmap and ideas after `v1.0.1` (`1.0.0+1` submitted to Google Play Closed testing).

## Near Term (Closed Testing → Production)

- Address onboarding and permission UX feedback reported by testers across Android OEMs (Motorola, Pixel, Samsung, Xiaomi).
- Polish any edge cases in foreground detection, lock/unlock transitions, and battery optimization behavior reported during the 14-day test.
- Ship `1.0.x` patch if needed before requesting Production access.

## Pause Types (Configurable Friction)

- **Breathing** *(current)*: countdown with animated breathing halo.
- **Quick intention**: briefly choose why you are opening the app before continuing.
- **Confirmation phrase**: type a short phrase to raise friction for high-habit apps.
- **Temporary lockout**: keep an app paused for a scheduled window or duration without an option to enter.

## Optional Per-App Overrides

- Keep global defaults so adding new apps stays instant.
- Allow optional per-app overrides for:
  - Pause duration.
  - Pause type.
  - Session time limit options.
  - Active schedules.

## Maintenance / DX

- Unit tests are in place under `test/` (Flutter) and `android/app/src/test/` (Kotlin), verified via GitHub Actions CI.
- Expand coverage as new pause types and per-app overrides are added.
- Update `store_assets/screenshots/` after onboarding and UI refinements stabilize.
