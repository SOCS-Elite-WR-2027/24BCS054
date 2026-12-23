# 24BCS054 — CatChat

Student repository — Sivatharini MS (`24BCS054`)

## Overview

**CatChat** is an offline-first Flutter mobile and web application designed to help cat owners understand body language, vocalizations, and litter-box habits; track daily play, feeding, and litter routines; spot unusual pattern changes early; and keep indoor cats active with safe, low-cost DIY enrichment ideas.

- **Package ID:** `com.example.catchat` (`catchat`)
- **Working Folder:** `Source-Code/`
- **Architecture:** Material 3 (light & dark themes), `ChangeNotifier` state management, `shared_preferences` JSON persistence (no login or backend required)

---

## Features

1. **Onboarding & Home Shell (M1)**
   - First-launch 2-page onboarding to set up your cat's name, age, indoor status, and daily baseline targets.
   - Warm sage/teal & terracotta Material 3 palette supporting Light, System, and Dark modes.
   - 5-tab `NavigationBar` (`Home`, `Decode`, `Track`, `Alerts`, `Play`) with live summary cards and quick actions.
2. **Behaviour & Wellness Guides — Decode (M2)**
   - Offline reference guides for **Body Language** (12 cues), **Meow Decoder** (10 vocalizations), and **Litter Habits** (10 patterns).
   - Live keyword search, severity filter chips (`Normal`, `Watch`, `Urgent`), detail bottom sheets, and "When to call a vet" guidance.
3. **Daily Tracker — Track (M3)**
   - Quick logging for **Play** (duration presets), **Feeding** (portion size & appetite), and **Litter-Box** visits (normal/watch/urgent statuses) with date/time pickers and notes.
   - Day switcher, timeline view with edit & delete (Undo snackbar), live Home counter sync, and a lightweight 7-day bar chart.
4. **Wellness Anomaly Alerts — Alerts (M4)**
   - Deterministic, non-alarmist pattern analysis comparing recent activity against your cat's baseline (urgent litter straining/blood flags, missed meals/output, play/feeding drops, irregular litter clusters, calibration prompt, and play streaks).
   - Baseline vs Recent comparisons, calm next-step guidance, vet-contact checklist, persisted "Mark reviewed" state, live Home banner, and Alerts tab badge.
5. **DIY Enrichment Library — Play (M5)**
   - 12 low-cost indoor DIY toys and play ideas across **Food Puzzles**, **Chase Toys**, **Climbing & Hiding**, and **Sensory**.
   - Search, category/favorites filters, checkable materials list, numbered step-by-step instructions, highlighted safety tips, favorites, and `Mark Tried` tracking.
6. **Offline Persistence, Data Tools & Polish (M6)**
   - Local JSON storage (`shared_preferences`, schema v1) with corrupt-data resilience covering profile, theme, logs, reviewed alerts, and DIY favorites/counts.
   - Settings tools to load a 10-day sample history (to preview charts and alerts), clear tracker logs, re-run onboarding, or reset all local data.
   - Cohesive `EmptyStateView` across all screens plus unit and widget test suites.

---

## Folder Structure

```text
.
├── CHANGELOG.md                  # Commit-by-commit progression & keylogger reports
├── IMPLEMENTATION_PLAN.md        # Milestone plan (M1–M6), data model & risks
├── PROMPT.md                     # Build workflow instructions
├── README.md                     # Project overview & run/build guide
├── opencode.json                 # Agent/skill wiring
├── apk/                          # Release APK/AAB output folder (binaries not committed)
├── assets/
│   └── screenshots/              # Development screenshots (01..06)
├── setup/                        # Commit skill, AGENTS.md, keylogger scripts
└── Source-Code/                  # Flutter project root
    ├── pubspec.yaml
    ├── analysis_options.yaml
    ├── lib/
    │   ├── main.dart
    │   ├── app/                  # CatChatApp & 5-tab AppShell
    │   ├── core/                 # Constants, Material 3 theme, date utilities
    │   ├── models/               # CatProfile, GuideItem, CareLogEntry, WellnessAlert, EnrichmentIdea
    │   ├── data/                 # Offline seeds (guides, DIY ideas, optional sample logs)
    │   ├── services/             # LocalStorageService, AnomalyDetectorService
    │   ├── state/                # CatChatController (ChangeNotifier)
    │   ├── screens/              # Onboarding, Home, Decode, Track, Alerts, Enrichment, Settings
    │   └── widgets/              # Cards, sheets, 7-day chart, EmptyStateView
    └── test/
        ├── decode_guide_test.dart
        ├── tracker_test.dart
        ├── anomaly_detector_test.dart
        ├── enrichment_test.dart
        ├── storage_serialization_test.dart
        └── widget_test.dart
```

---

## Running & Building (Once Flutter Is Installed)

All Flutter commands run from **`Source-Code/`** (Flutter 3.27+ recommended):

```powershell
cd Source-Code

# One-time platform scaffolding (preserves existing lib/, test/, and pubspec.yaml)
flutter create . --project-name catchat --org com.example --platforms=android,web

# Fetch packages, analyze, and run all unit & widget tests
flutter pub get
flutter analyze
flutter test

# Preview in Chrome
flutter run -d chrome --web-port=8080

# Run on a connected Android device/emulator
flutter run
```

### Release Build Artifacts

```powershell
cd Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\catchat-1.0.0.apk

flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\catchat-1.0.0.aab
```

> **Note:** Large `.apk` and `.aab` binaries are generated locally into `apk/` and intentionally excluded from Git commits unless explicitly requested.

---

## Disclaimer

CatChat is an informational wellness guide and is **not** a substitute for professional veterinary diagnosis or emergency care. Contact a veterinarian promptly if your cat strains in the litter box, shows blood in urine or stool, refuses food for 24+ hours, or breathes with an open mouth.
