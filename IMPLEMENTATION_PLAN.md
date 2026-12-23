# CatChat — Implementation Plan

## 1. Goal

**App name:** CatChat (`catchat`, package ID: `com.example.catchat`)  
**Working folder:** `Source-Code/` (all Flutter commands run from here)

**Statement:** A cat behaviour and wellness guide that helps cat owners interpret body language, meows, and litter habits. It tracks play, feeding, and litter-box patterns, flags unusual changes that may signal illness, and offers enrichment ideas such as DIY toys to keep indoor cats active and happy.

**Outcome:** Cat owners understand body language, meows, and litter habits; tracking play, feeding, and litter patterns flags potential illness early, and DIY enrichment ideas keep indoor cats active.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Bar (5 Material 3 destinations)

1. **Home** (`HomeScreen`) — Daily wellness snapshot with cat profile greeting, today's play/feeding/litter totals, active alert banner, quick-log buttons, and a featured DIY idea.
2. **Decode** (`DecodeScreen`) — Tabbed reference hub for **Body Language**, **Meow Decoder**, and **Litter Habits** with search, category filter chips, and rich detail bottom sheets.
3. **Track** (`TrackScreen`) — Daily logger and timeline for **Play**, **Feeding**, and **Litter-Box** events with add/edit/delete sheets and a 7-day pattern summary chart.
4. **Alerts** (`AlertsScreen`) — Wellness warning dashboard comparing recent activity against the cat's baseline to flag unusual changes, with severity tiers and vet-visit guidance.
5. **Play** (`EnrichmentScreen`) — DIY enrichment and toy ideas library for indoor cats with filters (difficulty, duration, household materials), step-by-step cards, favorites, and completion tracking.

### Supporting Screens / Modals

- **Onboarding** (`OnboardingScreen`) — First-launch 2-page intro where owners enter their cat's name, age group, indoor status, and baseline daily targets (play minutes, meals, litter visits).
- **Guide Detail Sheet** (`GuideDetailSheet`) — Displays meaning, context cues, "What to do," and "When to call a vet" notes for any body-language, meow, or litter entry.
- **Log Entry Sheet** (`LogEntrySheet`) — Quick modal form to create or edit a play, feeding, or litter-box record (timestamp, duration/amount, type/quality tags, optional note).
- **DIY Idea Detail Screen/Sheet** (`EnrichmentDetailSheet`) — Materials checklist, numbered build steps, supervised-play safety note, favorite toggle, and "Mark Tried" button.
- **Settings & Profile** (`SettingsScreen`) — Accessible from the top AppBar icon; lets owners edit the cat profile, switch Light/Dark/System theme, load/clear sample data for testing, and reset local storage.

---

## 3. Data Model & Offline-First Persistence

CatChat is **100% offline-first** with no login or backend required. All runtime data is stored locally using `shared_preferences` (JSON-serialized collections), ensuring seamless compatibility on both **Android** and **Chrome Web**.

### Core Models (`lib/models/`)

- **`CatProfile`**: `id`, `name`, `ageYears`, `weightKg` (optional), `isIndoor`, `targetPlayMinutesPerDay`, `targetMealsPerDay`, `targetLitterVisitsPerDay`, `onboardingCompleted`
- **`GuideItem`**: `id`, `category` (`bodyLanguage | meow | litter`), `title`, `summary`, `signalCue`, `moodOrMeaning`, `recommendedAction`, `vetFlag`, `severityLevel` (`normal | watch | urgent`), `tags`
- **`CareLogEntry`**: `id`, `type` (`play | feeding | litter`), `timestamp`, `durationMinutes` (play), `amountLabel` / `appetiteLevel` (feeding), `litterStatus` (`normal | soft | hard | straining | infrequent | frequent | bloodOrUnusual`), `note`
- **`WellnessAlert`**: `id`, `metricType` (`play | feeding | litter | symptom`), `severity` (`info | watch | urgent`), `title`, `explanation`, `baselineValue`, `recentValue`, `recommendedStep`, `detectedAt`, `acknowledged`
- **`EnrichmentIdea`**: `id`, `title`, `category` (`diyToy | puzzleFeeder | climbing | sensory`), `difficulty` (`easy | medium`), `durationMinutes`, `materials`, `steps`, `safetyTip`, `energyLevel`, `isFavorite`, `timesCompleted`

### Persistence Keys (`LocalStorageService`)

- `catchat_profile_v1` — JSON object (`CatProfile`)
- `catchat_logs_v1` — JSON array (`List<CareLogEntry>`)
- `catchat_alerts_ack_v1` — JSON array of acknowledged alert IDs
- `catchat_enrichment_state_v1` — JSON map of `{ ideaId: { isFavorite, timesCompleted } }`
- `catchat_theme_mode_v1` — `light | dark | system`

### Static Seed Content (`lib/data/`)

- Curated offline reference lists for Body Language, Meow Decoder, and Litter Habits.
- Curated offline library of indoor DIY toy & enrichment ideas (using safe household items like cardboard boxes, paper bags, toilet-paper rolls, and puzzle mats).
- Deterministic optional sample-data generator (10–14 days of realistic logs including subtle anomalies) triggered only from Settings for testing/demo screenshots.

---

## 4. Theme & Folder Structure (`Source-Code/lib/`)

### Material 3 Theme (`lib/core/theme/app_theme.dart`)

- **Design system:** Material 3 (`useMaterial3: true`), rounded cards (16–20 px radius), generous touch targets, clear visual hierarchy for quick daily logging.
- **Seed palette:** Warm calming teal/sage primary (`#2A7F78`) paired with soft terracotta/amber accent (`#D97B48`) for play & alerts, muted neutrals for reading comfort.
- **Light & Dark modes:** Both `ThemeData` variants built from `ColorScheme.fromSeed`, with semantic colors for alert severities (`normal`, `watch`, `urgent`) tuned for accessible contrast in both themes.
- **Motion & feedback:** Subtle animated progress indicators, filter chip transitions, snackbars on save/delete, and empty-state guidance cards.

### Folder-by-Folder File Structure

```text
Source-Code/
  pubspec.yaml
  lib/
    main.dart                       # App bootstrap, local storage init, ChangeNotifier root
    app/
      catchat_app.dart              # MaterialApp with Material 3 light/dark themes & routing
      app_shell.dart                # Scaffold with 5-item NavigationBar & IndexedStack
    core/
      constants/
        app_constants.dart          # Storage keys, default targets, disclaimer text
      theme/
        app_theme.dart              # Light & dark ThemeData, semantic status colors
      utils/
        date_utils.dart             # Day bucketing, relative labels, 7/14-day windows
    models/
      cat_profile.dart
      guide_item.dart
      care_log_entry.dart
      wellness_alert.dart
      enrichment_idea.dart
    data/
      body_language_seed.dart       # Tail, ears, eyes, posture, purring cues
      meow_decoder_seed.dart        # Vocalization types, contexts & responses
      litter_habits_seed.dart       # Normal vs warning litter patterns
      enrichment_seed.dart          # DIY toys, puzzle feeders, sensory ideas
      sample_logs_seed.dart         # Optional demo history for testing/preview
    services/
      local_storage_service.dart    # shared_preferences JSON read/write/reset wrapper
      anomaly_detector_service.dart # Rule-based baseline vs recent pattern engine
    state/
      catchat_controller.dart       # ChangeNotifier managing profile, logs, alerts, theme
    screens/
      onboarding_screen.dart
      home_screen.dart
      decode_screen.dart
      track_screen.dart
      alerts_screen.dart
      enrichment_screen.dart
      settings_screen.dart
    widgets/
      summary_metric_card.dart      # Today's Play / Feeding / Litter stat tile
      guide_item_card.dart          # Compact reference row with severity pill
      guide_detail_sheet.dart       # Modal sheet for cue details & vet guidance
      log_entry_card.dart           # Logged event card with edit/delete actions
      log_entry_sheet.dart          # Add/edit form for play, feeding, litter logs
      weekly_pattern_chart.dart     # Custom lightweight 7-day bar chart (no heavy deps)
      alert_card.dart               # Anomaly card with baseline vs recent metrics
      enrichment_card.dart          # DIY card with difficulty chip & favorite icon
      enrichment_detail_sheet.dart  # Steps checklist, materials, safety tip
      empty_state_view.dart         # Reusable empty-state widget with CTA
  test/
    anomaly_detector_test.dart      # Unit tests for illness/pattern warning rules
    storage_serialization_test.dart # Model JSON round-trip & persistence tests
    widget_test.dart                # Smoke tests for shell navigation, tracking & decode
```

---

## 5. Milestones (M1 – M6)

Each milestone is a single working, compilable, commit-ready increment verified with `flutter analyze` and `flutter test`, followed by one real Chrome screenshot saved to `assets/screenshots/`.

| Milestone | Scope & Deliverables | Screenshot |
| :--- | :--- | :--- |
| **M1 — App Shell, Theme, Navigation & Home** | Create Flutter project in `Source-Code/` (`flutter create . --project-name catchat --org com.example --platforms=android,web`), configure `shared_preferences`, build Material 3 light/dark theme, 5-tab `NavigationBar` shell, first-launch `OnboardingScreen`, `SettingsScreen` (theme toggle + profile editor), and `HomeScreen` with today's metric cards and quick-log stubs. | `assets/screenshots/01-home-shell.png` |
| **M2 — Reference Guides (Decode)** | Add curated offline datasets for **Body Language**, **Meow Decoder**, and **Litter Habits**; implement tabbed `DecodeScreen` with live search, filter chips, severity badges, and `GuideDetailSheet` ("What it means", "What to do", "When to call a vet"). | `assets/screenshots/02-decode-guides.png` |
| **M3 — Daily Tracker (Play, Feeding, Litter)** | Build `CareLogEntry` CRUD flow via `LogEntrySheet` and `TrackScreen`; add day switcher, type filter chips, edit/delete with undo snackbar, live updates to `HomeScreen` counters, and a custom lightweight 7-day `WeeklyPatternChart`. | `assets/screenshots/03-daily-tracker.png` |
| **M4 — Anomaly & Illness Warning Flags** | Implement `AnomalyDetectorService` comparing the last 3 days against the prior 7–14 day baseline (or cat profile targets when history is short): detect sharp drops in play, missed/reduced meals, frequent/infrequent litter visits, and urgent litter flags (`straining`, `bloodOrUnusual`). Build `AlertsScreen` with severity cards, acknowledge/dismiss persistence, Home alert banner, and veterinary disclaimer. | `assets/screenshots/04-wellness-alerts.png` |
| **M5 — DIY Enrichment & Toy Ideas Library** | Seed indoor enrichment library (DIY wand/cardboard toys, puzzle feeders, sensory games, climbing setups); implement `EnrichmentScreen` with category/difficulty/duration filters, search, favorites, `EnrichmentDetailSheet` (materials, steps, safety tip), and "Mark Tried" counter synced with `HomeScreen`'s featured idea. | `assets/screenshots/05-diy-enrichment.png` |
| **M6 — Persistence, Testing, Polish & APK/AAB Build** | Harden `LocalStorageService` error handling and schema versioning; add optional sample-data loader and reset flow in Settings; polish spacing, dark-mode contrast, empty states, and accessibility semantics; write unit + widget test suite; run final `flutter analyze` and `flutter test`; capture final polished screenshot; build release APK (`apk/catchat-1.0.0.apk`) and AAB (`apk/catchat-1.0.0.aab`) once Flutter/Android SDK are available. | `assets/screenshots/06-final-polish.png` |

### Target Commit Checkpoints (Two-Commit Changelog Workflow)

Per `PROMPT.md` and `setup/AGENTS.md`, each checkpoint creates a primary commit plus a separate `docs(changelog): record progression for <hash>` commit via `commit-progression-changelog-builder`:

- Step 1 (Baseline / Template Restore): done (`3776ca9`)
- Step 2 (`IMPLEMENTATION_PLAN.md`): 2 commits
- Step 3 (`Source-Code/` Flutter skeleton & `lib/` structure): 2 commits
- M1 – M6 (6 milestones): 12 commits (6 screenshots in `assets/screenshots/01..06`)
- Step 5 (Final verification & release artifacts report): 2 commits

---

## 6. Verification Strategy (Every Milestone)

1. From `Source-Code/`, run `flutter analyze` — target: **0 errors, 0 warnings**.
2. From `Source-Code/`, run `flutter test` — all unit and widget tests passing.
3. Run the app on Chrome (`flutter run -d chrome --web-port=8080`), inspect the new milestone flow visually, and capture the corresponding screenshot into `assets/screenshots/NN-short-name.png`.
4. Commit changes via the `commit-progression-changelog-builder` workflow (primary commit + separate `CHANGELOG.md` commit referencing the screenshot, then push to `origin`).

*(Release artifacts in M6 / Step 5: copy `build/app/outputs/flutter-apk/app-release.apk` → `apk/catchat-1.0.0.apk` and `build/app/outputs/bundle/release/app-release.aab` → `apk/catchat-1.0.0.aab`. Do **not** commit large `.apk`/`.aab` binaries unless explicitly requested.)*

---

## 7. Anomaly Detection Rules (Initial Thresholds)

- **Urgent (`urgent`)**: Any litter log marked `straining` or `bloodOrUnusual` within 48 hours; **0 feeding logs** in the last 24 hours; **0 litter visits** in the last 36 hours (when tracking is active).
- **Watch (`watch`)**: Average daily play minutes drop **≥ 40%** vs 7-day baseline; daily meals drop **≥ 33%** (or appetite repeatedly logged low) over 2+ days; litter visits change **≥ 50%** (up or down) or `soft`/`hard` logged 2+ times in 3 days.
- **Info (`info`)**: Positive streak reminders (e.g., meeting play target 5 days in a row) or gentle prompts when fewer than 3 days of logs exist for baseline calibration.
- **Disclaimer**: Always display a clear note that CatChat is an informational wellness aid and **not** a substitute for veterinary diagnosis.

---

## 8. Risks & Open Questions

1. **Missing build tools on this machine (from Step 1 Audit):**
   - `flutter` and `adb` / Android SDK are currently **not installed** or not on `PATH`. Steps 3–5 (running `flutter create`, `flutter analyze`, `flutter test`, Chrome preview/screenshots, and APK/AAB builds) require installing Flutter + Android Studio/SDK first.
   - OpenCode CLI is not installed (no blocker if continuing directly in this chat).
   - Bare `python` resolves to the WindowsApps stub ahead of `C:\Users\LENOVO\AppData\Local\Python\bin\python.exe` (Python 3.14.2); invoke the full path or fix PATH order when running `update_changelog.py`.
2. **Charting dependency trade-off:** Planning a lightweight custom `CustomPainter`/Widget bar chart (`WeeklyPatternChart`) avoids extra third-party package issues on both Android and Web while keeping tests deterministic. Let me know if you prefer `fl_chart`.
3. **Medical accuracy & vet guidance:** Alert thresholds are conservative general-wellness heuristics; confirm wording keeps clear non-diagnostic disclaimers.
4. **Multi-cat support:** Scope assumes **one primary cat profile** for simplicity in M1–M6 (keeps offline storage and UI focused). Confirm if you want multi-cat switching in v1.
5. **Release binaries in Git:** Per `PROMPT.md`, `.apk` and `.aab` files will be built into `apk/` and reported by size, but **not** committed unless you explicitly request it.
