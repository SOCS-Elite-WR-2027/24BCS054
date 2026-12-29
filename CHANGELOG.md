# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [47b2aff] - 2026-12-29 21:07:59 IST

- **Progression**: `2b2ab93` --> `b2b4dda` --> `47b2aff`
- **Old Commit Hash**: `2b2ab93` (changelog commit: `b2b4dda`)
- **New Commit Hash**: `47b2aff`
- **Timestamp (IST)**: `2026-12-29 21:07:59 IST`
- **Commit Message**: `fix(android): update launcher icons with BF logo and rebuild APK/AAB`

### Progression Summary
Synced the custom 2048x2048 BF BudgetFlow logo to both Source-Code/assets/logo/ and assets/logo/.
Updated adaptive Android and Web background/theme color to #0F172A and regenerated all launcher icons via flutter_launcher_icons.
Rebuilt apk/budgetflow-1.0.0.apk (56,121,195 B / 53.5 MB) and apk/budgetflow-1.0.0.aab (55,261,333 B / 52.7 MB) with BudgetFlow label and com.example.budgetflow ID.

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this BF logo rebuild commit.
Only verified metadata from the log directory is reported here.

---

## [2b2ab93] - 2026-12-29 20:54:41 IST

- **Progression**: `b75edd5` --> `f9b2a72` --> `2b2ab93`
- **Old Commit Hash**: `b75edd5` (changelog commit: `f9b2a72`)
- **New Commit Hash**: `2b2ab93`
- **Timestamp (IST)**: `2026-12-29 20:54:41 IST`
- **Commit Message**: `fix(android): rename app label to BudgetFlow and rebuild APK/AAB`

### Progression Summary
Renamed Android label to BudgetFlow, updated applicationId and namespace to com.example.budgetflow, and moved MainActivity.kt accordingly.
Regenerated Android and Web launcher icons with flutter_launcher_icons and verified merged release manifest.
Rebuilt and updated apk/budgetflow-1.0.0.apk (53,109,943 B / 50.6 MB), apk/budgetflow-1.0.0.aab (52,719,095 B / 50.3 MB), and apk/README.md.

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this Android rename commit.
Only verified metadata from the log directory is reported here.

---

## [b75edd5] - 2026-12-29 19:21:45 IST

- **Progression**: `8ee7218` --> `b75edd5`
- **Old Commit Hash**: `8ee7218`
- **New Commit Hash**: `b75edd5`
- **Timestamp (IST)**: `2026-12-29 19:21:45 IST`
- **Commit Message**: `docs(readme): update root README for BudgetFlow`

### Progression Summary
Replaced Common-Template placeholder in root README.md with full BudgetFlow documentation.
Added logo header, offline-first overview, key features, tech stack, embedded 6-screenshot showcase, and repo layout.
Documented exact release APK/AAB sizes (50.6 MB / 50.3 MB) and Windows keylogger source-only status.

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows/logs/ for this README commit.
Only verified metadata from the log directory is reported here.

---

## [685f825] - 2026-12-29 18:59:46 IST

- **Progression**: `5e9678d` --> `d9fbc26` --> `685f825`
- **Old Commit Hash**: `5e9678d` (changelog commit: `d9fbc26`)
- **New Commit Hash**: `685f825`
- **Timestamp (IST)**: `2026-12-29 18:59:46 IST`
- **Commit Message**: `chore(release): rebuild APK and AAB with new logo`

### Progression Summary
Rebuilt release APK (53,109,951 B / 50.6 MB) and AAB (52,718,381 B / 50.3 MB) with the updated BudgetFlow logo and adaptive Android launcher icons.
Updated apk/README.md with the exact new artifact sizes and rebuild metadata.
Kept .apk and .aab binaries untracked locally.

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this release rebuild commit.
Only verified metadata from the log directory is reported here.

---

## [5e9678d] - 2026-12-29 18:49:22 IST

- **Progression**: `b28c705` --> `188ea5b` --> `5e9678d`
- **Old Commit Hash**: `b28c705` (changelog commit: `188ea5b`)
- **New Commit Hash**: `5e9678d`
- **Timestamp (IST)**: `2026-12-29 18:49:22 IST`
- **Commit Message**: `chore(assets): update BudgetFlow app logo and launcher icons`

### Progression Summary
Generated 1024x1024 BudgetFlow PNG logo (emerald-teal wallet/INR motif) in assets/logo/ and Source-Code/assets/logo/.
Configured flutter_launcher_icons 0.14.4 for Android adaptive and Web icons, updated web manifest/title, and displayed the logo in Home header and startup screen.
Verified dart run flutter_launcher_icons succeeded, flutter analyze reported 0 issues, and flutter test passed (20/20).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this logo/icons commit.
Only verified metadata from the log directory is reported here.

---

## [b28c705] - 2026-12-29 17:29:22 IST

- **Progression**: `d2f4508` --> `2fd83bc` --> `b28c705`
- **Old Commit Hash**: `d2f4508` (changelog commit: `2fd83bc`)
- **New Commit Hash**: `b28c705`
- **Timestamp (IST)**: `2026-12-29 17:29:22 IST`
- **Commit Message**: `chore(release): finalize BudgetFlow release documentation`

### Progression Summary
Updated apk/README.md with exact release build paths, sizes (APK 51,895,199 B / AAB 51,484,003 B), and rebuild commands.
Recorded kotlin.incremental=false in Source-Code/android/gradle.properties to resolve Windows Kotlin cache lock during release builds.
Excluded .apk and .aab binary artifacts from Git tracking.

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this release docs commit.
Only verified metadata from the log directory is reported here.

---

## [d2f4508] - 2026-12-29 17:20:11 IST

- **Progression**: `3647d09` --> `f4311b6` --> `d2f4508`
- **Old Commit Hash**: `3647d09` (changelog commit: `f4311b6`)
- **New Commit Hash**: `d2f4508`
- **Timestamp (IST)**: `2026-12-29 17:20:11 IST`
- **Commit Message**: `test(unit): add unit tests for helpers and budget calculations`

### Progression Summary
Added 18 unit tests across currency_utils_test.dart, date_utils_test.dart, and budget_calculations_test.dart (20/20 total tests passing).
Covered INR formatting/rounding/parsing, leap-year and midnight date helpers, split-bill remainder math, calculator expression evaluation, Safe-to-Spend, stash overdraft guards, IOUs, alerts, and corrupt JSON recovery.
Verified flutter analyze passes with 0 issues.

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this unit-test commit.
Only verified metadata from the log directory is reported here.

---

## [3647d09] - 2026-12-29 17:17:50 IST

- **Progression**: `ab80e00` --> `ced73cf` --> `3647d09`
- **Old Commit Hash**: `ab80e00` (changelog commit: `ced73cf`)
- **New Commit Hash**: `3647d09`
- **Timestamp (IST)**: `2026-12-29 17:17:50 IST`
- **Commit Message**: `fix(core): resolve top 3 edge-case bugs from review`

### Progression Summary
Fixed midnight and month-end Safe-to-Spend rollover with WidgetsBindingObserver, midnight Timer, and refreshForCalendarDay().
Added _isSaving double-tap guard on Goals _AdjustStashSheet and serialized FIFO _writeQueue in BudgetProvider for safe async persistence.
Added FittedBox/Wrap/ellipsis overflow guards for large INR amounts and long titles (flutter analyze: 0 issues, 2/2 tests passing).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this bug-fix commit.
Only verified metadata from the log directory is reported here.

---

## [ab80e00] - 2026-12-29 17:14:43 IST

- **Progression**: `4b10aaf` --> `f97b726` --> `ab80e00`
- **Old Commit Hash**: `4b10aaf` (changelog commit: `f97b726`)
- **New Commit Hash**: `ab80e00`
- **Timestamp (IST)**: `2026-12-29 17:14:43 IST`
- **Commit Message**: `feat(polish): add empty states, theme toggle, and animations`

### Progression Summary
Created shared animated EmptyStateCard and adopted it across Home, Track, Goals, Split Bill, and Alerts screens.
Added light/dark theme toggle on Alerts, RefreshIndicator pull-to-refresh across main tabs, AnimatedSwitcher/AnimatedSize transitions.
Captured verified 1920x1200 Chrome screenshot at assets/screenshots/06-alerts-polish.png (flutter analyze: 0 issues, 2/2 tests passing).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this UI polish commit.
Only verified metadata from the log directory is reported here.

---

## [4b10aaf] - 2026-12-29 17:10:08 IST

- **Progression**: `c25c19f` --> `edb9f67` --> `4b10aaf`
- **Old Commit Hash**: `c25c19f` (changelog commit: `edb9f67`)
- **New Commit Hash**: `4b10aaf`
- **Timestamp (IST)**: `2026-12-29 17:10:08 IST`
- **Commit Message**: `feat(alerts): add smart spending and IOU alerts screen`

### Progression Summary
Added SmartAlert model and offline rule-based alerts engine in BudgetProvider (low daily safe, low cash, high category, pending IOUs, stash milestones).
Built AlertsScreen with unread/dismissed filters, alerts toggle, Mark read/Restore actions, and unread Badge.count on Alerts nav tab.
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this Alerts commit.
Only verified metadata from the log directory is reported here.

---

## [c25c19f] - 2026-12-29 17:07:39 IST

- **Progression**: `072c3ce` --> `5535b33` --> `c25c19f`
- **Old Commit Hash**: `072c3ce` (changelog commit: `5535b33`)
- **New Commit Hash**: `c25c19f`
- **Timestamp (IST)**: `2026-12-29 17:07:39 IST`
- **Commit Message**: `feat(goals): add deposit, withdraw, and edit flows for stashes`

### Progression Summary
Added adjustStashBalance to BudgetProvider with non-negative guard and offline persistence.
Upgraded GoalsScreen with animated progress bars, Add Money / Withdraw sheets (with quick INR chips), Edit goal, and Delete confirmation dialog.
Captured verified 1920x1200 Chrome screenshot at assets/screenshots/05-savings-stashes.png (flutter analyze: 0 issues, 2/2 tests passing).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this Goals actions commit.
Only verified metadata from the log directory is reported here.

---

## [072c3ce] - 2026-12-29 16:59:05 IST

- **Progression**: `8b7f18f` --> `2fed1e7` --> `072c3ce`
- **Old Commit Hash**: `8b7f18f` (changelog commit: `2fed1e7`)
- **New Commit Hash**: `072c3ce`
- **Timestamp (IST)**: `2026-12-29 16:59:05 IST`
- **Commit Message**: `feat(ui): add Savings Stashes goals screen`

### Progression Summary
Built GoalsScreen with Total Stashed summary card, Savings Stash cards (emoji, saved vs target INR, progress bar, deadline), and empty state.
Added floating + New Stash button opening a bottom sheet with emoji, accent color, deadline, and offline save via BudgetProvider.
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this Goals UI commit.
Only verified metadata from the log directory is reported here.

---

## [8b7f18f] - 2026-12-29 16:56:31 IST

- **Progression**: `b1cf361` --> `bf31f1e` --> `8b7f18f`
- **Old Commit Hash**: `b1cf361` (changelog commit: `bf31f1e`)
- **New Commit Hash**: `8b7f18f`
- **Timestamp (IST)**: `2026-12-29 16:56:31 IST`
- **Commit Message**: `feat(split): add IOU tracking and settle status`

### Progression Summary
Added IOU balance summary (owedToMePaise, iOwePaise, pending/settled counts) and toggle settlement methods in BudgetProvider.
Upgraded SplitBillScreen with IOU Balance card, All/Pending/Settled filter chips, participant settlement chips, Mark Settled/Reopen and delete confirmation dialogs.
Captured verified 1920x1200 Chrome screenshot at assets/screenshots/04-split-bill-ious.png (flutter analyze: 0 issues, 2/2 tests passing).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this IOU commit.
Only verified metadata from the log directory is reported here.

---

## [b1cf361] - 2026-12-29 16:51:28 IST

- **Progression**: `6c7123e` --> `96e7c32` --> `b1cf361`
- **Old Commit Hash**: `6c7123e` (changelog commit: `96e7c32`)
- **New Commit Hash**: `b1cf361`
- **Timestamp (IST)**: `2026-12-29 16:51:28 IST`
- **Commit Message**: `feat(ui): add Split-Bill calculator screen`

### Progression Summary
Built SplitBillScreen equal-split calculator with title, total INR input, Paid by me toggle, 2-12 participant stepper, and editable friend names.
Wired live exact integer-paise share previews with remainder verification banner and Save Split Bill persistence via BudgetProvider.
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this Split-Bill UI commit.
Only verified metadata from the log directory is reported here.

---

## [6c7123e] - 2026-12-29 16:49:11 IST

- **Progression**: `698b388` --> `847f17f` --> `6c7123e`
- **Old Commit Hash**: `698b388` (changelog commit: `847f17f`)
- **New Commit Hash**: `6c7123e`
- **Timestamp (IST)**: `2026-12-29 16:49:11 IST`
- **Commit Message**: `feat(track): support editing and deleting transactions`

### Progression Summary
Added tap-to-edit (opening AddEntryScreen pre-filled) and swipe/icon delete with AlertDialog confirmation and Undo snackbar on TrackScreen.
Captured verified 1920x1200 Chrome screenshot at assets/screenshots/03-track-history.png showing populated grouped history and summary bar.
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this Track edit/delete commit.
Only verified metadata from the log directory is reported here.

---

## [698b388] - 2026-12-29 16:43:11 IST

- **Progression**: `2e48237` --> `0b77c74` --> `698b388`
- **Old Commit Hash**: `2e48237` (changelog commit: `0b77c74`)
- **New Commit Hash**: `698b388`
- **Timestamp (IST)**: `2026-12-29 16:43:11 IST`
- **Commit Message**: `feat(track): add search and filter chips to history`

### Progression Summary
Added case-insensitive search bar (title, category, notes) to TrackScreen with quick clear button.
Added type filter chips (All, Spent, Received) and dynamic category filter chips with filtered summary bar and Clear filters state.
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this Track filter commit.
Only verified metadata from the log directory is reported here.

---

## [2e48237] - 2026-12-29 16:39:18 IST

- **Progression**: `76bc6df` --> `c05520a` --> `2e48237`
- **Old Commit Hash**: `76bc6df` (changelog commit: `c05520a`)
- **New Commit Hash**: `2e48237`
- **Timestamp (IST)**: `2026-12-29 16:39:18 IST`
- **Commit Message**: `feat(ui): add grouped transaction history on Track screen`

### Progression Summary
Built TrackScreen with Spent vs Received summary bar, net pill, and green/red ratio indicator.
Grouped offline transactions into Today, Yesterday, and Earlier with group counts, net totals, category badges, and Split Bill link.
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this Track-screen commit.
Only verified metadata from the log directory is reported here.

---

## [76bc6df] - 2026-12-29 16:33:45 IST

- **Progression**: `eaebbe9` --> `e269028` --> `76bc6df`
- **Old Commit Hash**: `eaebbe9` (changelog commit: `e269028`)
- **New Commit Hash**: `76bc6df`
- **Timestamp (IST)**: `2026-12-29 16:33:45 IST`
- **Commit Message**: `feat(storage): persist BudgetFlow data offline with shared_preferences`

### Progression Summary
Added versioned StorageService (shared_preferences JSON keys) with corrupt-data backup and safe error handling.
Updated BudgetProvider for offline auto-persistence across transactions, stashes, splits, alerts, and settings plus startup loading screen.
Captured verified 1920x1200 Chrome screenshot at assets/screenshots/02-add-entry-keypad.png (flutter analyze: 0 issues, 2/2 tests passing).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this storage commit.
Only verified metadata from the log directory is reported here.

---

## [eaebbe9] - 2026-12-29 16:30:29 IST

- **Progression**: `3e3b587` --> `ee31bb5` --> `eaebbe9`
- **Old Commit Hash**: `3e3b587` (changelog commit: `ee31bb5`)
- **New Commit Hash**: `eaebbe9`
- **Timestamp (IST)**: `2026-12-29 16:30:29 IST`
- **Commit Message**: `feat(state): implement BudgetProvider and add entry flow`

### Progression Summary
Implemented BudgetProvider ChangeNotifier CRUD (addTransaction, updateTransaction, deleteTransaction), totals, spentTodayPaise, and safeToSpend helpers.
Wired AddEntryScreen Save button with validation (amount > 0, category required, optional title defaulted to category) and return-to-Home callback.
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this state commit.
Only verified metadata from the log directory is reported here.

---

## [3e3b587] - 2026-12-29 16:26:42 IST

- **Progression**: `b53e4a4` --> `b4430fd` --> `3e3b587`
- **Old Commit Hash**: `b53e4a4` (changelog commit: `b4430fd`)
- **New Commit Hash**: `3e3b587`
- **Timestamp (IST)**: `2026-12-29 16:26:42 IST`
- **Commit Message**: `feat(ui): add entry screen with custom calculator keypad`

### Progression Summary
Built KeypadWidget with custom 4x4 Material 3 layout and pure integer-paise CalculatorExpression (+, -, =, C, backspace).
Built AddEntryScreen with Spent/Received toggle, live INR readout, category chips, title, date picker, notes, and double-tap Save guard.
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this entry-screen commit.
Only verified metadata from the log directory is reported here.

---

## [b53e4a4] - 2026-12-29 16:22:45 IST

- **Progression**: `09a128b` --> `4743402` --> `b53e4a4`
- **Old Commit Hash**: `09a128b` (changelog commit: `4743402`)
- **New Commit Hash**: `b53e4a4`
- **Timestamp (IST)**: `2026-12-29 16:22:45 IST`
- **Commit Message**: `feat(ui): add Home dashboard with balance and safe-to-spend`

### Progression Summary
Built gradient BalanceCard displaying Total Cash Available (INR) and Received/Spent/Stashed pills.
Implemented HomeScreen with header, today's date, theme toggle, Daily Safe-to-Spend card, Quick Actions (Add Spent, Add Received, Split Bill), and empty-state demo preview.
Captured verified 1920x1200 Chrome screenshot at assets/screenshots/01-home-dashboard.png (flutter analyze: 0 issues, 2/2 tests passing).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this dashboard commit.
Only verified metadata from the log directory is reported here.

---

## [09a128b] - 2026-12-29 16:16:40 IST

- **Progression**: `5427f2b` --> `e332268` --> `09a128b`
- **Old Commit Hash**: `5427f2b` (changelog commit: `e332268`)
- **New Commit Hash**: `09a128b`
- **Timestamp (IST)**: `2026-12-29 16:16:40 IST`
- **Commit Message**: `feat(models): add transaction, stash, and split-bill models`

### Progression Summary
Implemented integer-paise TransactionItem, StashGoal, and SplitBill/SplitParticipant models with safe JSON codecs and copyWith.
Added equalSharesPaise remainder distribution on SplitBill so shares always sum exactly to totalPaise.
Updated lib/utils/sample_data.dart with realistic student pocket money, canteen, travel, stash, and split-bill fixtures relative to today.

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this models commit.
Only verified metadata from the log directory is reported here.

---

## [5427f2b] - 2026-12-29 16:12:49 IST

- **Progression**: `f0fbb92` --> `2d6a4f7` --> `5427f2b`
- **Old Commit Hash**: `f0fbb92` (changelog commit: `2d6a4f7`)
- **New Commit Hash**: `5427f2b`
- **Timestamp (IST)**: `2026-12-29 16:12:49 IST`
- **Commit Message**: `feat(utils): add INR currency and date helpers`

### Progression Summary
Implemented pure INR formatting and safe half-up rounding helpers in lib/utils/currency_utils.dart (formatINR, roundToPaise, parseRupeesToPaise).
Implemented pure local-calendar date helpers in lib/utils/date_utils.dart (startOfDay, daysLeftInMonth, formatShortDate, isToday, friendlyDayLabel).
Verified flutter analyze passes with 0 issues and widget tests pass (2/2).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this utilities commit.
Only verified metadata from the log directory is reported here.

---

## [f0fbb92] - 2026-12-29 16:09:42 IST

- **Progression**: `0c9377b` --> `bc566de` --> `f0fbb92`
- **Old Commit Hash**: `0c9377b` (changelog commit: `bc566de`)
- **New Commit Hash**: `f0fbb92`
- **Timestamp (IST)**: `2026-12-29 16:09:42 IST`
- **Commit Message**: `feat(nav): add app shell and bottom navigation bar`

### Progression Summary
Added provider 6.1.6 and wired main.dart with MultiProvider and ChangeNotifierProvider<BudgetProvider>.
Replaced template app.dart with BudgetFlowApp and BudgetFlowShell (Material 3 light/dark themes, 5-tab NavigationBar, /split-bill route).
Updated widget_test.dart to cover all 5 tabs and Split Bill route navigation (2/2 passing, 0 analyze issues).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were recorded in D:\BudgetFlow\setup\keylogger\Windows\logs/ for this navigation commit.
Only verified metadata from the existing log directory is reported here.

---

## [0c9377b] - 2026-12-29 16:05:59 IST

- **Progression**: `a8846de` --> `7ec3ea1` --> `0c9377b`
- **Old Commit Hash**: `a8846de` (changelog commit: `7ec3ea1`)
- **New Commit Hash**: `0c9377b`
- **Timestamp (IST)**: `2026-12-29 16:05:59 IST`
- **Commit Message**: `feat(theme): add Material 3 light and dark theme`

### Progression Summary
Expanded Source-Code/lib/theme/theme.dart with BudgetColors ThemeExtension (primary, background, card, text, mutedText, success, warning, danger, stash).
Added AppSpacing, AppRadii, tabular-figure typography scale, and Material 3 component themes for light and dark modes.
Verified flutter analyze passes with 0 issues.

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ remains 2026-12-29__15-52-40.log (460 B, unchanged since 15:53:45 IST).
No new keylogger entries were written to D:\BudgetFlow\setup\keylogger\Windows\logs/ for this theme commit.
Only verified metadata from the log directory is reported here.

---

## [a8846de] - 2026-12-29 16:02:28 IST

- **Progression**: `bebe352` --> `49397b2` --> `a8846de`
- **Old Commit Hash**: `bebe352` (changelog commit: `49397b2`)
- **New Commit Hash**: `a8846de`
- **Timestamp (IST)**: `2026-12-29 16:02:28 IST`
- **Commit Message**: `chore(init): scaffold Flutter project and lib structure`

### Progression Summary
Created 18 compiling BudgetFlow skeleton files under Source-Code/lib/ (theme, models, utils, providers, widgets, screens).
Skipped flutter create because Source-Code/ already holds the copied Flutter template files.
Verified flutter analyze reported 0 issues and flutter test passed (1/1).

### Keylogger Report
Newest file in setup/keylogger/Windows/logs/ is still 2026-12-29__15-52-40.log (460 B, last modified 15:53:45 IST).
No new keylogger entries were recorded into D:\BudgetFlow\setup\keylogger\Windows\logs/ for commit a8846de.
Only verified metadata from the existing log directory is reported here.

---

## [bebe352] - 2026-12-29 15:58:01 IST

- **Progression**: `None (Initial Commit)` --> `bebe352`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `bebe352`
- **Timestamp (IST)**: `2026-12-29 15:58:01 IST`
- **Commit Message**: `docs(plan): add BudgetFlow implementation plan`

### Progression Summary
Copied template layout (Source-Code, setup, assets, apk, config) into D:\BudgetFlow on branch budgetflow.
Added IMPLEMENTATION_PLAN.md detailing BudgetFlow screens, 5-tab nav, integer-paise offline model, M1-M6 milestones, screenshots, tests, and risks.
Excluded nested test-application/.git, keylogger binaries/logs, and android/local.properties from version control.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-29__15-52-40.log (460 B) covers this session between 15:52:40 and 15:53:21 IST.
It records copy/paste and backspace shortcuts between Microsoft Edge and VS Code (BudgetFlow).
This aligns with pasting the plan approval and instructions into the assistant chat.

---

## [e30188f] - 2026-12-29 12:09:10 IST

- **Progression**: `66c7859` --> `d0e0a08` --> `e30188f`
- **Old Commit Hash**: `d0e0a08`
- **New Commit Hash**: `e30188f`
- **Timestamp (IST)**: `2026-12-29 12:09:10 IST`
- **Commit Message**: `feat(ui): add app shell and navigation`

### Progression Summary
Created the Flutter Android and web scaffold for the RainWater Calculator.
Added a Material 3 app shell with bottom navigation and light/dark theme foundations.
Captured the first working dashboard state and added a navigation widget test.

### Keylogger Report
No keylogger log file is currently available in setup/keylogger/Windows/logs/.
No keylogger activity could be compared with this M1 app-shell checkpoint.
The keylogger remains source-only and is not being reported as running or logging.

---

## [66c7859] - 2026-12-29 12:09:10 IST

- **Progression**: `050b375` --> `66c7859`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `66c7859`
- **Timestamp (IST)**: `2026-12-29 12:09:10 IST`
- **Commit Message**: `docs: add RainWater Calculator implementation plan`

### Progression Summary
Defined the RainWater Calculator goal, screens, navigation, and offline persistence model.
Added milestones for the app shell, calculator, history, dashboard, guide, settings, and verification.
Recorded the target six screenshots and identified Flutter SDK and Android toolchain as setup risks.

### Keylogger Report
No keylogger log file is currently available in setup/keylogger/Windows/logs/.
No keylogger activity could be compared with this documentation-only checkpoint.
The keylogger remains source-only and is not being reported as running or logging.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
