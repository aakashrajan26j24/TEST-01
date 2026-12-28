# Cash Kit — 25 Sequential Build Prompts

Each prompt below builds one small, real increment of **Cash Kit** (Disaster Management — Emergency Cash & Payment Plan) inside `Source-Code/`.

With the repository's 2-commit progression workflow (primary change commit + `docs(changelog): record progression for <hash>`), running all 25 prompts produces **50 new commits** (plus the existing baseline commits, comfortably above the **45-commit minimum**).

> **Standing rule for every prompt:** Run `flutter analyze` and `flutter test` after code changes, exclude secrets/`android/local.properties`/`klog_main.exe`/`*.log`, commit the changes, prepend the progression entry to `CHANGELOG.md` and commit it separately, then push both commits to `origin`.

---

### Prompt 1 — Scaffold Flutter Project
```text
Step 3: Inside Source-Code/, run `flutter create . --project-name cash_kit --org com.example --platforms=android,web`. Add `shared_preferences` in pubspec.yaml, create the lib/ folder skeleton matching IMPLEMENTATION_PLAN.md, verify `flutter analyze` passes with 0 errors, then auto-commit and push (2 commits: change + changelog).
```

### Prompt 2 — Design System & Material 3 Theme
```text
M1.1: Create `lib/core/constants/app_constants.dart`, `lib/core/theme/app_colors.dart`, and `lib/core/theme/app_theme.dart` with Material 3 light and dark themes (deep teal #0F5C5C primary, amber #D97706 accent, coral #DC2626 critical alerts, tabular numerals). Run `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 3 — Models: Settings & Cash Reserve
```text
M1.2: Create `lib/models/app_settings.dart` and `lib/models/cash_reserve_entry.dart` with enums, `copyWith`, `toJson`, and `fromJson` helpers. Run `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 4 — Models: Payments, Channels & Checklist
```text
M1.3: Create `lib/models/critical_payment.dart`, `lib/models/payment_channel.dart`, and `lib/models/checklist_item.dart` with enums, `copyWith`, `toJson`, and `fromJson` helpers. Run `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 5 — Core Utils: Currency & Date Helpers
```text
M1.4: Create `lib/core/utils/currency_formatter.dart` (INR/USD/EUR/GBP formatting with symbols) and `lib/core/utils/date_helpers.dart` (days until due, overdue detection, relative date labels). Add unit tests in `test/core/formatters_test.dart`, run `flutter analyze` and `flutter test`, then auto-commit and push (2 commits).
```

### Prompt 6 — Readiness Calculator & Unit Tests
```text
M1.5: Create `lib/core/utils/readiness_calculator.dart` to compute readiness score (0-100), reserve goal progress, estimated days of coverage, urgent/overdue bill totals, and denomination totals. Add unit tests in `test/core/readiness_calculator_test.dart`, verify `flutter analyze` and `flutter test`, then auto-commit and push (2 commits).
```

### Prompt 7 — Local Storage Service & Seed Data
```text
M2.1: Create `lib/data/local_storage_service.dart` (backed by `shared_preferences` with an in-memory fallback for tests) and `lib/data/seed_data.dart` with realistic disaster-readiness starter data. Verify `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 8 — Repository Layer
```text
M2.2: Create `lib/data/cash_kit_repository.dart` handling offline load/save per collection, full JSON snapshot export/import validation, and reset-to-defaults. Add unit tests in `test/data/cash_kit_repository_test.dart`, run `flutter analyze` and `flutter test`, then auto-commit and push (2 commits).
```

### Prompt 9 — State Controller & Unit Tests
```text
M2.3: Create `lib/state/cash_kit_controller.dart` (`ChangeNotifier`) with CRUD methods for cash entries, critical payments, payment channels, checklist items, and settings updates. Add unit tests in `test/state/cash_kit_controller_test.dart`, run `flutter analyze` and `flutter test`, then auto-commit and push (2 commits).
```

### Prompt 10 — App Entry & 4-Tab Shell
```text
M3.1: Implement `lib/main.dart`, `lib/app.dart`, and `lib/screens/shell/home_shell.dart` with a Material 3 4-tab `NavigationBar` (Home, Cash, Bills, Playbook), theme mode binding, and top-bar buttons for Disaster Mode and Settings. Add placeholder tab screens so the app compiles cleanly. Run `flutter analyze` and `flutter test`, then auto-commit and push (2 commits).
```

### Prompt 11 — Reusable UI Widgets
```text
M3.2: Build reusable widgets in `lib/widgets/`: `readiness_ring.dart`, `metric_card.dart`, `priority_badge.dart`, and `empty_state.dart` with accessible labels and 48dp minimum touch targets. Run `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 12 — Home Dashboard Screen + Screenshot 01
```text
M3.3: Implement `lib/screens/dashboard/dashboard_screen.dart` displaying the readiness score ring, cash reserve vs. target goal, days-of-coverage card, urgent bills preview, and quick button to open Disaster Mode. Run `flutter analyze` and `flutter test`, capture `assets/screenshots/01-dashboard.png` from Chrome (or record "screenshot not captured" if unavailable), then auto-commit and push (2 commits).
```

### Prompt 13 — Cash Reserve Vault Screen
```text
M4.1: Implement `lib/screens/reserve/reserve_screen.dart` showing target goal progress, category breakdown totals, and entries grouped by storage location (Home Safe, Go-Bag, Vehicle, Bank Liquid, Trusted Family) with empty state handling. Run `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 14 — Add/Edit/Delete Cash Entry Sheet
```text
M4.2: Create `lib/widgets/cash_entry_sheet.dart` with form validation, category/location pickers, notes, and delete confirmation. Wire add/edit/delete flows into `reserve_screen.dart`. Run `flutter analyze` and `flutter test`, then auto-commit and push (2 commits).
```

### Prompt 15 — Small-Bill Denomination Calculator + Screenshot 02
```text
M4.3: Create `lib/widgets/denomination_sheet.dart` to break down cash reserves by small bill denominations (e.g., 500, 200, 100, 50, 20, 10) for ATM/change shortages and sync totals back to a cash entry. Run `flutter analyze` and `flutter test`, capture `assets/screenshots/02-cash-reserve.png`, then auto-commit and push (2 commits).
```

### Prompt 16 — Critical Bills & Payments Screen
```text
M5.1: Implement `lib/screens/payments/payments_screen.dart` with priority filter chips (All, Essential, Important, Deferrable), status filters (Upcoming, Paid, Deferred), overdue/grace-period highlights, summary totals, and one-tap status toggles. Run `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 17 — Add/Edit/Delete Payment Sheet + Screenshot 03
```text
M5.2: Create `lib/widgets/payment_entry_sheet.dart` with validation, due date picker, priority, autopay toggle, grace-period days, payment channel dropdown, and delete confirmation. Wire into `payments_screen.dart`. Run `flutter analyze` and `flutter test`, capture `assets/screenshots/03-payments.png`, then auto-commit and push (2 commits).
```

### Prompt 18 — Playbook: Offline Backup Payment Channels
```text
M6.1: Implement the backup payment channels view inside `lib/screens/playbook/playbook_screen.dart` listing channels with works-offline badges, primary indicator, backup instructions, and quick copy action for emergency phone/account info. Run `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 19 — Add/Edit Payment Channel Sheet
```text
M6.2: Create `lib/widgets/payment_channel_sheet.dart` supporting cash, card, bank, mobile wallet, and trusted contact types with works-offline and primary toggles plus delete confirmation. Wire into `playbook_screen.dart`. Run `flutter analyze`, then auto-commit and push (2 commits).
```

### Prompt 20 — Playbook: Disaster Phase Checklist + Screenshot 04
```text
M6.3: Add the interactive Before / During / After disaster cash checklist inside `lib/screens/playbook/playbook_screen.dart` with a completion progress bar, reset-phase button, and add-custom-item dialog. Run `flutter analyze` and `flutter test`, capture `assets/screenshots/04-playbook.png`, then auto-commit and push (2 commits).
```

### Prompt 21 — Disaster Mode Quick-Card + Screenshot 05
```text
M7.1: Implement `lib/screens/disaster_mode/disaster_mode_screen.dart` as a high-contrast, low-battery offline emergency card showing available cash on hand, top 3 urgent bills, critical contacts/channels, and checklist completion. Run `flutter analyze` and `flutter test`, capture `assets/screenshots/05-disaster-mode.png`, then auto-commit and push (2 commits).
```

### Prompt 22 — Settings & Offline Backup + Screenshot 06
```text
M7.2: Implement `lib/screens/settings/settings_screen.dart` with currency selector, monthly essential expense, target reserve months, household size, light/dark/system theme switch, local JSON snapshot export/import dialog, and reset sample data confirmation. Run `flutter analyze` and `flutter test`, capture `assets/screenshots/06-settings.png`, then auto-commit and push (2 commits).
```

### Prompt 23 — Widget & Flow Tests
```text
M8.1: Add widget tests in `test/widget/app_shell_test.dart` and `test/widget/crud_flows_test.dart` covering 4-tab navigation, adding a cash entry, marking a payment paid, checking a checklist item, opening Disaster Mode, and toggling light/dark theme. Remove any unused default counter test. Run `flutter analyze` and `flutter test`, then auto-commit and push (2 commits).
```

### Prompt 24 — Accessibility, Contrast & Responsive Polish
```text
M8.2: Audit and polish dark/light contrast, zero-budget/empty edge cases, large currency figures (no overflow), and narrow-phone vs. wide-web responsive layouts across all Cash Kit screens. Run `flutter analyze` and `flutter test`, then auto-commit and push (2 commits).
```

### Prompt 25 — Final Release Builds & Audit Report
```text
Step 5: Run final `flutter analyze` and `flutter test` with real output. Run `flutter build apk --release` and `flutter build appbundle --release`, copy artifacts to `apk/cash_kit-1.0.0.apk` and `apk/cash_kit-1.0.0.aab` (do NOT commit the binaries), report file sizes, check keylogger status, update README.md with final feature & screenshot index, then auto-commit and push (2 commits) and print the final report.
```
