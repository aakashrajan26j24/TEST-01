# Cash Kit (`cash_kit`)

Offline-first Flutter mobile and web application for **Disaster Management — Emergency Cash and Payment Plan**.

Built from the `Common-Template` repository layout (`Source-Code/`, `assets/`, `apk/`, `setup/`). Zero login, zero network dependency, and full Material 3 light/dark themes with tabular lining numerals.

See [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) for architecture and data models, [PROMPTS_25.md](PROMPTS_25.md) for the sequential build log, and [CHANGELOG.md](CHANGELOG.md) for commit-by-commit progression history.

## Features

- **Home Readiness Dashboard (`DashboardScreen`)** — Circular 0–100 `ReadinessRing`, goal progress bar, offline-ready reserve ratio, days-of-coverage metric, urgent bills preview with grace-period indicators, playbook snapshot, and direct jump to Disaster Mode.
- **Cash Reserve Vault (`ReserveScreen`)** — Tracks emergency reserves across `Home Safe`, `Go-Bag`, `Vehicle`, `Bank Liquid`, and `Trusted Family`; category breakdown shares; add/edit/delete bottom sheet (`CashEntrySheet`); small-bill denomination calculator (`DenominationSheet`) with live total sync.
- **Critical Bills & Payments (`PaymentsScreen`)** — Recurring/upcoming bills schedule with priority filter chips (`Essential`, `Important`, `Deferrable`), status filters (`Upcoming`, `Paid`, `Deferred`), overdue/grace highlights, one-tap status cycling, and add/edit/delete sheet (`PaymentEntrySheet`).
- **Disaster Playbook (`PlaybookScreen`)** — Offline backup payment channels & trusted contacts with `Works offline` / `Primary` badges, quick copy action, CRUD sheet (`PaymentChannelSheet`), and interactive `Before` / `During` / `After` checklist with progress meter, reset-phase confirmation, and custom step dialog.
- **Disaster Mode Quick-Card (`DisasterModeScreen`)** — High-contrast, low-battery (`#0A0A0A` / `#FBBF24`) offline summary card displaying spendable offline cash, coverage days, top 3 urgent bills, critical contacts, and checklist completion.
- **Settings & Offline Backup (`SettingsScreen`)** — System/Light/Dark theme toggle, multi-currency switcher (`INR`, `USD`, `EUR`, `GBP`, `AUD`, `CAD`), monthly essentials & target-month goal settings, household size stepper, validated JSON snapshot export/import dialogs, and reset sample data confirmation.

## Verification & Release Builds

- **Static analysis:** `flutter analyze --no-pub` — `No issues found!`
- **Automated tests:** `flutter test --no-pub` — `32/32 All tests passed!`
  - Unit tests: formatters, date helpers, readiness calculator, repository persistence & snapshot validation, controller CRUD & metrics
  - Widget tests: 4-tab shell navigation, Disaster Mode & Settings theme switching, CRUD flows, zero-expense edge case, narrow 320px overflow checks, and 1280px wide web layout
- **Release binaries (built locally, not committed to Git):**
  - `apk/cash_kit-1.0.0.apk` (Android APK, debug-signed release build)
  - `apk/cash_kit-1.0.0.aab` (Android App Bundle, debug-signed release build)

## Screenshot Index

| # | Target File | Screen | Status |
|---|---|---|---|
| 1 | `assets/screenshots/01-dashboard.png` | Home Readiness Dashboard | Screenshot not captured |
| 2 | `assets/screenshots/02-cash-reserve.png` | Cash Reserve & Denomination Sheet | Screenshot not captured |
| 3 | `assets/screenshots/03-payments.png` | Critical Bills & Payment Sheet | Screenshot not captured |
| 4 | `assets/screenshots/04-playbook.png` | Backup Channels & Checklist | Screenshot not captured |
| 5 | `assets/screenshots/05-disaster-mode.png` | Disaster Mode Quick-Card | Screenshot not captured |
| 6 | `assets/screenshots/06-settings.png` | Settings & JSON Backup | Screenshot not captured |

## Run Locally

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
```

## Build Release Artifacts

```powershell
cd Source-Code
flutter build apk --release --no-pub
flutter build appbundle --release --no-pub
```

> **Note:** `Source-Code/android/gradle.properties` sets `kotlin.incremental=false` to avoid Kotlin incremental cache close failures on Windows when the pub cache resides on a different drive.
