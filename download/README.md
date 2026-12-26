# CatChat Android Release & Download Page

This folder provides a mobile-friendly download page and release metadata manifest for **CatChat**.

## Files

- `index.html` — Responsive Android APK download page with progress indicator, install instructions, update checker (`?installed=1.0.0`), and release history table.
- `releases.json` — Release metadata manifest (latest version, date, APK size, SHA-256 checksum, download URL, and release history).

## Generating a New Release APK

Run from the repository root:

```powershell
.\scripts\build-release.ps1 -Version 1.0.0 -BuildNumber 1
```

This script:
1. Mirrors `Source-Code/` into a clean temp folder outside OneDrive (avoiding Gradle 9.5 `ReparsePoint` errors).
2. Runs `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` (optionally passing `--dart-define-from-file`).
3. Copies the built APK into `apk/catchat-<version>.apk` and updates `download/releases.json` with the exact file size and SHA-256 hash.

## Hosting Online

To make the download page directly reachable from Android browsers, host the repository root (or `download/` + `apk/` + `assets/`) via GitHub Pages or any static HTTPS host, and update `apkUrl` in `releases.json` to your HTTPS release URL (e.g. a GitHub Release asset link).
