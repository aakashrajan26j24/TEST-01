# Cash Kit — Implementation Plan

## 1. Goal
- **App name:** Cash Kit (`cash_kit`)
- **Domain:** Disaster Management
- **Topic:** Emergency Cash and Payment Plan
- **Statement:** An offline-first Flutter mobile app that helps individuals and households plan, track, and access emergency cash reserves, critical bills, backup payment channels, and disaster payment checklists when power or networks fail.
- **Outcome:** Opening the app shows a clear, high-contrast readiness dashboard with target vs. saved emergency cash, upcoming essential payments due during an outage, offline backup payment methods, and a step-by-step disaster cash playbook — all working offline with Material 3 light and dark themes.

## 2. Navigation & Screens

Bottom navigation bar (4 tabs, Material 3 `NavigationBar`):
1. **Home (`DashboardScreen`)** — Readiness score ring, emergency cash total vs. target goal, days-of-coverage estimate, urgent bills due soon, and quick jump to Disaster Mode card.
2. **Cash (`ReserveScreen`)** — Emergency cash vault tracker (cash on hand, go-bag envelope, family split, liquid reserve), add/edit/delete entries, and small-bill denomination calculator (critical when ATMs/change are scarce).
3. **Bills (`PaymentsScreen`)** — Critical recurring payment schedule (utilities, rent, insurance, medicine, fuel), priority tags (`Essential` / `Important` / `Deferrable`), mark paid/deferred, grace-period tracking, and payment filter chips.
4. **Playbook (`PlaybookScreen`)** — Offline backup payment channels (cash, prepaid card, secondary bank, trusted contact), emergency contacts directory, and disaster-phase checklist (`Before` / `During` / `After` a disaster).

Secondary screens / sheets:
- **Disaster Mode Quick-Card (`DisasterModeScreen`)** — Full-screen, high-contrast offline summary card (available cash, critical contacts, top 3 urgent payments, go-bag checklist progress) designed for low-battery, high-stress use.
- **Settings & Backup (`SettingsScreen`)** — Currency selector (`INR`, `USD`, `EUR`, `GBP`, etc.), household size & target months of expenses, theme mode (`System` / `Light` / `Dark`), local JSON snapshot export/import dialog, and reset sample data.
- **Add/Edit Cash Entry Sheet (`CashEntrySheet`)** — Form with validation for label, storage location, amount, category, and notes.
- **Add/Edit Payment Sheet (`PaymentEntrySheet`)** — Form with validation for title, amount, due day/date, priority, payment method, autopay flag, and grace-period days.
- **Add/Edit Channel Sheet (`PaymentChannelSheet`)** — Form for offline-accessible payment method or emergency financial contact.

## 3. Data Model & Offline-First Persistence

All data lives locally on device with zero login and zero network dependency:
- **`AppSettings`** — `currencyCode`, `currencySymbol`, `monthlyEssentialExpense`, `targetMonths`, `householdMembers`, `themeMode`.
- **`CashReserveEntry`** — `id`, `title`, `location` (`Home Safe`, `Go-Bag`, `Vehicle`, `Bank Liquid`, `Trusted Family`), `amount`, `category` (`Cash`, `Bank`, `Prepaid`, `Other`), `denominations` (`Map<int, int>`), `updatedAt`, `note`.
- **`CriticalPayment`** — `id`, `title`, `amount`, `dueDate`, `priority` (`essential`, `important`, `deferrable`), `status` (`upcoming`, `paid`, `deferred`), `autopay`, `paymentChannel`, `gracePeriodDays`, `note`.
- **`PaymentChannel`** — `id`, `name`, `type` (`cash`, `card`, `bank`, `mobileWallet`, `trustedContact`), `providerOrPhone`, `worksOffline`, `backupNote`, `isPrimary`.
- **`ChecklistItem`** — `id`, `phase` (`before`, `during`, `after`), `title`, `detail`, `isDone`.

**Persistence layer:**
- `LocalStore` abstraction backed by `shared_preferences` (JSON-encoded snapshots per collection) with graceful in-memory fallback for widget/unit tests.
- Deterministic, realistic starter seed data loaded only on first launch so the app looks immediately useful out of the box (with a clear reset option in Settings).
- Pure calculation helpers in `core/readiness_calculator.dart` compute readiness score (0–100), cash goal progress, estimated coverage days, overdue/urgent bill totals, and denomination totals.

## 4. Theme & Design System

- **Material 3** (`useMaterial3: true`) with full **Light** and **Dark** `ColorScheme`s.
- **Palette:** Deep emergency teal (`#0F5C5C`) primary, warm amber (`#D97706`) warning/action accent, crisp alert coral (`#DC2626`) for critical/overdue items, neutral slate surfaces.
- **Typography:** Clear hierarchy with tabular lining numerals (`FontFeature.tabularFigures()`) for every currency figure so amounts align cleanly.
- **Accessibility:** Minimum 48dp touch targets, strong contrast ratios, icon + text labels (never color alone for priority/status).

## 5. Folder Structure (`Source-Code/lib/`)

```text
lib/
  main.dart
  app.dart
  core/
    constants/
      app_constants.dart
    theme/
      app_theme.dart
      app_colors.dart
    utils/
      currency_formatter.dart
      date_helpers.dart
      readiness_calculator.dart
  models/
    app_settings.dart
    cash_reserve_entry.dart
    critical_payment.dart
    payment_channel.dart
    checklist_item.dart
  data/
    local_storage_service.dart
    seed_data.dart
    cash_kit_repository.dart
  state/
    cash_kit_controller.dart
  screens/
    shell/
      home_shell.dart
    dashboard/
      dashboard_screen.dart
    reserve/
      reserve_screen.dart
    payments/
      payments_screen.dart
    playbook/
      playbook_screen.dart
    disaster_mode/
      disaster_mode_screen.dart
    settings/
      settings_screen.dart
  widgets/
    readiness_ring.dart
    metric_card.dart
    empty_state.dart
    cash_entry_sheet.dart
    denomination_sheet.dart
    payment_entry_sheet.dart
    payment_channel_sheet.dart
    priority_badge.dart
```

## 6. Commit-by-Commit Milestone Plan (Target: 45+ Real Commits)

Current local repository has **7 commits**. Merging `origin/main` adds **1 merge commit** (total **8**). Each checkpoint below adds **2 commits** (primary change commit + `docs(changelog): record progression for <hash>`), so **20 meaningful checkpoints** deliver **48 real commits total** — zero empty or padded commits.

| # | Checkpoint | Delivers | Commits Added (Running Total) | Screenshot |
|---|---|---|---|---|
| 0 | Merge `origin/main` | Sync `TEST-01` history cleanly (no force-push) | +1 (8) | — |
| 1 | Step 2 — Plan | `IMPLEMENTATION_PLAN.md` + updated `README.md` context | +2 (10) | — |
| 2 | Step 3 — Scaffold | `flutter create` (`cash_kit`, `com.example`, `android,web`), `shared_preferences`, `lib/` skeleton | +2 (12) | — |
| 3 | M1.1 — Theme | Material 3 light/dark theme, color tokens, constants | +2 (14) | — |
| 4 | M1.2 — Models | `AppSettings`, `CashReserveEntry`, `CriticalPayment`, `PaymentChannel`, `ChecklistItem` + JSON serialization | +2 (16) | — |
| 5 | M1.3 — Core Utils | `CurrencyFormatter`, `DateHelpers`, `ReadinessCalculator` + unit tests | +2 (18) | — |
| 6 | M2.1 — Persistence | `LocalStorageService`, `SeedData`, `CashKitRepository` | +2 (20) | — |
| 7 | M2.2 — State | `CashKitController` (`ChangeNotifier`) + CRUD methods + state unit tests | +2 (22) | — |
| 8 | M3.1 — App Shell | `app.dart`, `HomeShell` with 4-tab Material 3 `NavigationBar`, `Settings` entry | +2 (24) | — |
| 9 | M3.2 — Dashboard | `DashboardScreen`, `ReadinessRing`, `MetricCard`, urgent bills preview | +2 (26) | `01-dashboard.png` |
| 10 | M4.1 — Reserve Tab | `ReserveScreen` showing locations, totals, goal bar, empty state | +2 (28) | — |
| 11 | M4.2 — Cash Sheets | `CashEntrySheet` (add/edit/delete) + `DenominationSheet` calculator | +2 (30) | `02-cash-reserve.png` |
| 12 | M5.1 — Payments Tab | `PaymentsScreen`, `PriorityBadge`, filter chips, status toggles | +2 (32) | — |
| 13 | M5.2 — Payment Sheet | `PaymentEntrySheet` (add/edit/delete, grace-period & autopay fields) | +2 (34) | `03-payments.png` |
| 14 | M6.1 — Playbook Channels | `PlaybookScreen` backup payment channels + `PaymentChannelSheet` | +2 (36) | — |
| 15 | M6.2 — Disaster Checklist | Before / During / After disaster checklist with progress meter & persistence | +2 (38) | `04-playbook.png` |
| 16 | M7.1 — Disaster Mode | `DisasterModeScreen` high-contrast offline emergency card | +2 (40) | `05-disaster-mode.png` |
| 17 | M7.2 — Settings & Backup | `SettingsScreen` (theme toggle, currency, target goal, JSON export/import, reset) | +2 (42) | `06-settings.png` |
| 18 | M8.1 — Widget Tests | Widget & integration flow tests for tabs, CRUD sheets, and persistence | +2 (44) | — |
| 19 | M8.2 — Accessibility & Polish | Edge-case validation, dark-mode contrast checks, responsive web/mobile layout polish | +2 (46) | — |
| 20 | Step 5 — Release & Audit | Final `flutter analyze` / `flutter test`, APK & AAB builds (uncommitted binaries), final report | +2 (48) | — |

## 7. Verification Strategy

At every code milestone:
1. Run `flutter analyze` from `Source-Code/` → target **0 errors** (and 0 warnings).
2. Run `flutter test` from `Source-Code/` → all unit and widget tests pass.
3. For screenshot milestones, run `flutter run -d chrome --web-port=8080` and capture into `assets/screenshots/NN-short-name.png`. (If GUI/screen capture is unavailable in the environment, record `"screenshot not captured"` honestly.)

## 8. Risks & Open Questions

- **Python CLI missing:** Only the 0-byte Windows Store alias exists for `python`, so changelog updates are applied directly in the exact format produced by `update_changelog.py`.
- **`adb` missing:** Android builds (`flutter build apk/appbundle`) can be run once Android SDK is verified, but deploying to a physical device requires `adb`.
- **Untracked local files:** `setup/keylogger/Windows/klog_main.exe` and `setup/keylogger/Windows/logs/*.log` are local-only files and are excluded from every commit.
- **Default currency:** Defaulting to `INR (₹)` with instant switching in Settings (`USD`, `EUR`, `GBP`, etc.) — adjust if another default is preferred.
- **Release binaries:** `apk/cash_kit-1.0.0.apk` and `apk/cash_kit-1.0.0.aab` will be built and measured in Step 5, but **not** committed to Git unless explicitly requested.
