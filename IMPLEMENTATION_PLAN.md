# BudgetFlow Implementation Plan

## Goal

Build **BudgetFlow**, an offline-first student budget app in Flutter tailored for irregular pocket money, allowances, daily spending, split bills, and flexible savings stashes.

**Done when**: Opening the app displays **Total Cash Available (₹)** and **Daily Safe-to-Spend**, lets the user add **Spent / Received** entries via an inline calculator keypad, **split bills & track IOUs**, receive **smart alerts**, and manage **savings stashes** — all backed by local offline persistence with `flutter analyze` clean and tests passing.

## Screens

1. **Dashboard**: Total Cash Available (`₹`), Daily Safe-to-Spend hero card, cash-vs-stashes breakdown, recent transactions, quick actions (Add Entry, Split Bill, Add Stash), and active alert banner.
2. **Calc / Add**: In-app calculator keypad (digits, `+ - × ÷`, `C`, backspace, `=`) with Spent / Received toggle, category chips, date picker, optional note, live evaluated preview, and Save guard.
3. **Track**: Chronological transaction ledger grouped by day, search & filter (All / Spent / Received / Transfers), inline swipe/button delete with Undo, and quick link to Split Bill & IOUs.
4. **Alerts**: Smart, rule-based alerts derived offline (daily safe-to-spend exceeded, low cash buffer, high spending velocity, overdue/pending IOUs, stash goal reached) with read/dismiss state.
5. **Goals / Stashes**: Flexible savings stashes with progress rings/bars, target amount & optional deadline, instant Deposit / Withdraw (adjusts Total Cash Available vs Stashed), and create/edit/delete flows.
6. **Split Bill**: Create shared expenses (equal or exact custom split across friends), exact paise remainder distribution, track **Who Owes Me / Who I Owe** IOUs, and one-tap **Settle Up** (records settlement transaction).

*(Theme mode toggle, cycle end date / allowance settings, alert thresholds, and JSON data reset live in a lightweight Settings sheet/screen opened from the Dashboard app bar.)*

## Bottom Navigation Items

Material 3 `NavigationBar` with 5 primary destinations:

1. **Home** — Dashboard
2. **Track** — Transaction ledger (with quick access to Split Bill & IOUs)
3. **Add** — Calc / Add keypad screen
4. **Goals** — Savings Stashes
5. **Alerts** — Smart Alerts (with unread badge count)

**Split Bill** is reached directly from the Dashboard quick-action card and the Track screen's Split Bill / IOUs action chip so the bottom bar stays clean within Material 3's 5-tab guideline.

## Offline-First Data Model & Persistence

All amounts are stored as **integer paise** (`int`, where `₹1 = 100 paise`) to prevent floating-point rounding drift. No backend, login, or network call is required.

- **`TransactionEntry`**: `id`, `type` (`spent` | `received` | `stashDeposit` | `stashWithdraw` | `iouSettlement`), `amountPaise`, `category`, `note`, `occurredAt` (ISO-8601), `createdAt`, optional `stashId`, optional `splitBillId`.
- **`SavingsStash`**: `id`, `name`, `targetPaise`, `savedPaise`, `colorHex`, `iconName`, `deadline` (optional), `createdAt`, `updatedAt`.
- **`SplitParticipant`**: `id`, `name`, `sharePaise`, `isPayer`, `isSettled`, `settledAt` (optional).
- **`SplitBill`**: `id`, `title`, `totalPaise`, `splitMode` (`equal` | `custom`), `paidBySelf`, `payerName`, `participants`, `occurredAt`, `note`.
- **`AlertState`**: `id`, `kind` (`lowCash` | `overDailyLimit` | `highVelocity` | `pendingIou` | `stashMilestone`), `severity` (`info` | `warning` | `critical`), `title`, `message`, `createdAt`, `dismissed`. *(Rules compute fresh alerts on launch/mutation; dismissed IDs persist.)*
- **`AppPreferences`**: `schemaVersion`, `themeMode` (`system` | `light` | `dark`), `cycleEndDate` (ISO-8601 local date for Daily Safe-to-Spend horizon), `lowBalanceThresholdPaise`, `dailyLimitOverridePaise` (optional), `alertsEnabled`.

### Persistence Strategy (`shared_preferences`)

- Single versioned repository service (`StorageService`) reading/writing structured JSON strings under namespaced keys:
  - `bf_v1_transactions`
  - `bf_v1_stashes`
  - `bf_v1_splits`
  - `bf_v1_dismissed_alerts`
  - `bf_v1_preferences`
- **Corruption & error resilience**: Every load wraps `jsonDecode` in `try/catch`, logs diagnostics in debug mode, preserves raw corrupt payloads before falling back to empty defaults (never silently wipes healthy keys), and surfaces a non-blocking snackbar/error banner when a write fails.
- **Deterministic cash math**:
  - `Total Cash Available` = sum(`received` + `stashWithdraw` + settled incoming IOUs) − sum(`spent` + `stashDeposit` + settled outgoing IOUs).
  - `Daily Safe-to-Spend` = `max(0, Total Cash Available) ÷ remainingDaysInclusive` (using local calendar date, minimum 1 day).
- **Backup safety**: Writes update in-memory state only after `SharedPreferences.setString` returns `true` (or roll back on failure).

## Theme (Material 3 Light + Dark)

- Material 3 (`useMaterial3: true`) with consistent light and dark `ColorScheme.fromSeed`.
- Primary seed: deep emerald-teal (`#0F766E`) — calm, high-contrast student-finance aesthetic.
- Semantic palette extensions (`ThemeExtension<BudgetColors>`):
  - Income / Received: emerald (`#15803D` light / `#4ADE80` dark)
  - Spent / Outflow: coral-rose (`#BE123C` light / `#FB7185` dark)
  - Warning / Alert: amber (`#B45309` light / `#FBBF24` dark)
  - Stash / Savings: indigo-teal (`#0E7490` light / `#22D3EE` dark)
- Typography: tabular numerals (`FontFeature.tabularFigures()`) on all `₹` currency values, balances, and keypad readouts; clear visual hierarchy; 48×48 dp minimum touch targets.
- Note: Template `Source-Code/pubspec.yaml` currently pins `material_ui: ^1.14.0` and `shared_preferences: ^2.5.3` on Flutter `3.50.4` / Dart `3.14.4`; compatibility will be validated during M1 setup.

## Folder-by-Folder `lib/` Structure

```text
Source-Code/lib/
├── main.dart                     # App bootstrap, binding init, StorageService load
├── app.dart                      # MaterialApp (light/dark/system), state scope, 5-tab shell
├── theme/
│   └── app_theme.dart            # Material 3 light/dark ThemeData & BudgetColors extension
├── models/
│   ├── transaction_entry.dart    # Spent/Received/Transfer ledger model + JSON codecs
│   ├── savings_stash.dart        # Flexible stash model + progress helpers
│   ├── split_bill.dart           # SplitBill & SplitParticipant / IOU models
│   ├── smart_alert.dart          # Alert model, severity enum & rule identifiers
│   └── app_preferences.dart      # Theme, cycle end date, thresholds, schemaVersion
├── services/
│   ├── storage_service.dart      # Versioned SharedPreferences JSON persistence + error handling
│   └── calculator_engine.dart    # Safe arithmetic parser (+ - × ÷, precedence, paise rounding)
├── providers/
│   └── budget_controller.dart    # ChangeNotifier holding state, derivations, CRUD, alert engine
├── utils/
│   ├── currency_formatter.dart   # Indian numbering format (₹1,23,456.78), paise <-> display
│   ├── date_utils.dart           # Local-midnight normalization, remaining cycle days, grouping
│   └── id_generator.dart         # Collision-safe offline local IDs
├── screens/
│   ├── dashboard_screen.dart     # Hero balance, Safe-to-Spend, quick actions, recent list
│   ├── calc_add_screen.dart      # Calculator keypad, Spent/Received entry form, Save guard
│   ├── track_screen.dart         # Filterable ledger, search, delete + Undo, Split Bill link
│   ├── alerts_screen.dart        # Smart alerts feed, dismiss/clear, rule context
│   ├── goals_screen.dart         # Savings stashes list, create/edit, deposit/withdraw sheet
│   ├── split_bill_screen.dart    # Bill splitter, equal/custom shares, IOU tracker & settle
│   └── settings_sheet.dart       # Theme switcher, cycle date, thresholds, reset confirmation
└── widgets/
    ├── balance_hero_card.dart    # Total Cash Available (₹) & Daily Safe-to-Spend card
    ├── calculator_keypad.dart    # Reusable 4×5 keypad with haptic/visual press feedback
    ├── transaction_tile.dart     # Category icon, tabular ₹ amount, timestamp, swipe delete
    ├── stash_card.dart           # Progress bar/ring, deposit/withdraw quick buttons
    ├── alert_card.dart           # Severity styling, action CTA, dismiss control
    └── empty_state.dart          # Friendly offline-first empty views with primary CTA
```

## Milestones M1–M6 Mapped to Prompts 1–24

| Milestone | Prompts | Deliverable |
|---|---|---|
| **Audit & Plan** | 1–2 | Template audit, baseline state report, `IMPLEMENTATION_PLAN.md`, `budgetflow` branch setup on `24BCS054.git`. |
| **M1 — Foundation & App Shell** | 3–6 | Rebrand `Source-Code/` from template to `budgetflow`, create folder skeleton, Material 3 light/dark theme, 5-tab `NavigationBar` shell, Indian `₹` & local-date utilities, baseline navigation tests. |
| **M2 — Calc / Add & Keypad Engine** | 7–10 | Integer-paise `CalculatorEngine` (`+ - × ÷`, validation, div-by-zero), `TransactionEntry` model, `CalcAddScreen` with Spent/Received toggle, categories, double-tap Save guard, and unit/widget tests. |
| **M3 — Persistence & Track Ledger** | 11–14 | Offline `StorageService` (`shared_preferences`), `BudgetController` CRUD with rollback on write failure, `TrackScreen` grouped by local day, search/filter chips, delete with Undo, persistence tests. |
| **M4 — Dashboard & Safe-to-Spend** | 15–18 | `DashboardScreen` with Total Cash Available (`₹`), Daily Safe-to-Spend (local midnight-safe rollover), cycle end-date config, recent transactions, quick actions, empty states, and formula tests. |
| **M5 — Goals / Stashes & Split Bill / IOUs** | 19–21 | `SavingsStash` models & `GoalsScreen` (create, deposit, withdraw, target progress); `SplitBillScreen` (equal/custom paise-exact splits, remainder distribution, IOU tracking, one-tap Settle Up). |
| **M6 — Smart Alerts, Settings & Release** | 22–24 | Offline rule-based `AlertsScreen` with unread badge & dismiss persistence, `SettingsSheet` (theme mode, thresholds, reset data), full `flutter analyze` + `flutter test` verification, release APK/AAB build checks, keylogger status check, final report. |

## Screenshot Mapping (`assets/screenshots/`)

| Milestone | Screenshot Path | What It Captures |
|---|---|---|
| M1 | `assets/screenshots/01-app-shell.png` | Material 3 BudgetFlow app shell with 5-tab bottom navigation |
| M2 | `assets/screenshots/02-calc-add.png` | Calc / Add screen with active calculator keypad expression & Spent/Received toggle |
| M3 | `assets/screenshots/03-track-ledger.png` | Track screen showing persisted grouped transactions & filter chips |
| M4 | `assets/screenshots/04-dashboard.png` | Dashboard displaying Total Cash Available (`₹`) and Daily Safe-to-Spend |
| M5 | `assets/screenshots/05-goals-and-splits.png` | Savings Stashes progress cards (or Split Bill IOU summary) |
| M6 | `assets/screenshots/06-alerts-and-settings.png` | Smart Alerts feed with unread/severity states & polished dark/light theme |

*(Note: `assets/screenshots/01-app-shell.png` currently holds the copied template screenshot from RainWater Calculator; it will be overwritten with a real BudgetFlow capture during M1.)*

## Verification Plan

- **After every milestone**:
  - Run `flutter analyze` in `Source-Code/` → must report **0 errors** (and address warnings).
  - Run `flutter test` in `Source-Code/` → all unit & widget tests passing; paste real command output.
  - Run `flutter run -d chrome --web-port=8080`, verify interactive flows, and capture the milestone screenshot into `assets/screenshots/NN-short-name.png` when requested.
- **Targeted automated test coverage**:
  - `currency_formatter_test.dart`: Indian grouping (`₹1,00,000.50`), negative values, zero, paise rounding.
  - `calculator_engine_test.dart`: operator precedence, chained ops, divide-by-zero, trailing operators, max-length overflow, half-up rounding to paise.
  - `date_utils_test.dart`: midnight rollover, month/year boundaries, leap year Feb 29, remaining-days clamp (min 1).
  - `budget_controller_test.dart`: cash balance invariants, Daily Safe-to-Spend updates, double-tap Save idempotency, stash deposit/withdraw conservation, Split Bill paise remainder summing exactly to total, smart alert triggers & dismiss persistence.
  - `storage_service_test.dart`: round-trip JSON persistence with `SharedPreferences.setMockInitialValues`, corrupt JSON recovery, write-failure rollback.
  - Widget tests: 5-tab navigation shell, keypad entry + save flow, ledger filtering & Undo delete, stash creation, split bill settlement, alert dismissal.
- **Final release check (M6)**:
  - `flutter build apk --release` → copy to `apk/budgetflow-1.0.0.apk` (do not commit binary).
  - `flutter build appbundle --release` → copy to `apk/budgetflow-1.0.0.aab` (do not commit binary).
  - Check Windows keylogger status via `setup\keylogger\Windows\check.ps1`.

## Risks & Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| **Currency rounding drift** | Totals/splits off by `₹0.01` over time | Store all money strictly as **integer paise**; round calculator results once on evaluation (`half-up`); distribute equal-split remainder paise deterministically (`+1` paisa to first `N % k` shares) so shares always sum to `totalPaise`. |
| **Midnight rollover** | Stale "Today" group or wrong Daily Safe-to-Spend if app stays open across 00:00 | Compute date keys & `remainingDays` from local `DateTime(y, m, d)` (not UTC or cached `now`), listen to `AppLifecycleState.resumed`, and trigger a midnight tick/recompute when the calendar day changes. |
| **Double-tap Save** | Duplicate Spent/Received/Stash/Settlement entries | Guard save handlers with an `_isSaving` flag and disabled button state until persistence completes, plus immediate form reset / unique submission ID per draft. |
| **Storage errors / corrupt JSON** | App crash on startup or silent data loss | Wrap every `SharedPreferences` read/write and `jsonDecode` in `try/catch`, validate schema & field types defensively, keep backups of unreadable blobs before fallback, and revert in-memory mutations if `setString` fails. |
| **Tooling & repo layout** | Script/build friction on this machine | Use `py` (Python 3.14.2) instead of `python` (Microsoft Store alias); `adb` is not on PATH so UI previews use Chrome until Android tools/device are available; run `flutter` from `D:\BudgetFlow\Source-Code` and never stage the leftover `test-application/` folder into `24BCS054.git`. |
