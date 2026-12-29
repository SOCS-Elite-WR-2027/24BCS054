<p align="center">
  <img src="assets/logo/budgetflow_logo.png" alt="BudgetFlow logo" width="112" height="112" />
</p>

<h1 align="center">BudgetFlow</h1>

<p align="center">
  An offline-first Flutter student budget tracker built for irregular pocket money, allowances, daily spending, split bills, and flexible savings stashes (INR <code>₹</code>).
</p>

<p align="center">
  <img alt="Flutter 3.50.4" src="https://img.shields.io/badge/Flutter-3.50.4-02569B?logo=flutter&logoColor=white" />
  <img alt="Dart 3.14.4" src="https://img.shields.io/badge/Dart-3.14.4-0175C2?logo=dart&logoColor=white" />
  <img alt="Material 3" src="https://img.shields.io/badge/Material%203-Light%20%26%20Dark-0F766E" />
  <img alt="Offline First" src="https://img.shields.io/badge/Offline--First-shared__preferences-15803D" />
</p>

---

## Overview

**BudgetFlow** helps college and school students stay in control of irregular pocket money and allowances without accounts, cloud sync, or internet access. Every monetary amount is stored strictly as **integer paise** (`₹1 = 100 paise`) to prevent rounding drift across calculations and split bills.

## Key Features

- **Balance & Safe-to-Spend Dashboard**: Prominent **Total Cash Available (`₹`)** card with **Received / Spent / Stashed** summary pills and a **Daily Safe-to-Spend** guide calculated from remaining days in the active budget cycle (with midnight & month-end rollover handling).
- **Custom Calculator Keypad**: Add or edit **Spent / Received** entries with an inline `+`, `-`, `=`, `C`, and backspace keypad, category chips (`Food`, `Travel`, `Hostel`, `Books`, `Allowance`, `Freelance`), date picker, notes, and double-tap Save protection.
- **Offline Persistence (`shared_preferences`)**: All transactions, savings stashes, split bills, dismissed alerts, and theme/budget preferences are saved locally via versioned JSON keys (`bf_v1_*`) with a serialized write queue and corrupt-JSON backup recovery.
- **Grouped Transaction History**: **Track** screen groups entries into **Today**, **Yesterday**, and **Earlier** with a **Spent vs Received** summary bar, case-insensitive search, type & category filter chips, tap-to-edit, swipe/icon delete confirmation, and **Undo** snackbar.
- **Split-Bill & IOU Tracker**: Equal-split calculator for 2–12 participants with exact remainder-paise distribution, **Owed to Me / I Owe** balance card, `All / Pending / Settled` filters, and per-person or bill-level **Mark Settled** confirmation flows.
- **Flexible Savings Stashes**: Create custom goals with emojis, accent colors, and optional deadlines; animate progress bars smoothly; deposit, withdraw (with overdraft guard), edit, or delete anytime.
- **Smart Alerts Engine**: Rule-based offline alerts for **Low Daily Safe-to-Spend**, **Low Cash Buffer**, **High Spending Category**, **Pending IOUs**, and **Stash Milestones**, complete with unread navigation badge and dismiss/restore states.
- **Light & Dark Theme**: Full Material 3 theme (`BudgetColors` semantic extension + tabular numerals for `₹` alignment) with header theme toggles, consistent empty states, pull-to-refresh, and smooth UI animations.

## Tech Stack

- **Framework**: Flutter `3.50.4` (stable) · Dart `3.14.4`
- **State Management**: `provider` (`ChangeNotifier` + `MultiProvider`)
- **UI & Design**: Material 3 (`material_ui`), custom `ThemeExtension` palette, `flutter_launcher_icons`
- **Local Storage**: `shared_preferences` (JSON-serialized, offline-first)
- **Testing**: `flutter_test` (20 passing unit & widget tests, `flutter analyze`: 0 issues)

## Screenshots

| Home Dashboard | Add Entry Keypad | Track History |
| :---: | :---: | :---: |
| ![Home Dashboard](assets/screenshots/01-home-dashboard.png) | ![Add Entry Keypad](assets/screenshots/02-add-entry-keypad.png) | ![Track History](assets/screenshots/03-track-history.png) |

| Split Bill & IOUs | Savings Stashes | Smart Alerts & Polish |
| :---: | :---: | :---: |
| ![Split Bill & IOUs](assets/screenshots/04-split-bill-ious.png) | ![Savings Stashes](assets/screenshots/05-savings-stashes.png) | ![Smart Alerts & Polish](assets/screenshots/06-alerts-polish.png) |

## Getting Started

All Flutter commands run from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Web preview
flutter run                             # Connected Android device/emulator
```

## Release Builds

Latest `1.0.0+1` release binaries (rebuilt with the updated BudgetFlow logo and adaptive Android launcher icons) are kept locally inside `apk/` and excluded from Git — see [apk/README.md](apk/README.md) for rebuild and install instructions:

- **Android APK**: `apk/budgetflow-1.0.0.apk` (`53,109,951` bytes / `50.6 MB`)
- **Android App Bundle**: `apk/budgetflow-1.0.0.aab` (`52,718,381` bytes / `50.3 MB`)

## Repository Structure

```text
BudgetFlow/
├── Source-Code/              # Flutter application (Android + Web)
│   ├── assets/logo/          # Bundled app logo asset
│   ├── lib/                  # Screens, widgets, models, provider, storage, theme, utils
│   └── test/                 # Unit and widget test suites (20/20 passing)
├── apk/                      # Local release APK/AAB outputs + apk/README.md
├── assets/
│   ├── logo/                 # BudgetFlow logo PNG (1024×1024)
│   └── screenshots/          # Development screenshots (01–06)
├── setup/                    # Commit-progression skill, AGENTS.md, and keylogger scripts
├── IMPLEMENTATION_PLAN.md    # Architecture, milestones M1–M6, and risk mitigation plan
└── CHANGELOG.md              # Commit-by-commit progression changelog
```

## Keylogger Status Note

`setup/keylogger/Windows/klog_main.cpp` is **source-only** on this setup (no MSVC C++ toolchain / `cl.exe` installed for `build.ps1`), and `setup/keylogger/Windows/check.ps1` reports `BUILT: no`, `RUNNING: no`, `LOGGING: no`. Session logs under `setup/keylogger/Windows/logs/` and generated executables remain gitignored.
