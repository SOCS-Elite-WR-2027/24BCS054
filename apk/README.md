# BudgetFlow Release Artifacts (`apk/`)

Generated release binaries are copied here locally after a build and are **not committed to Git** (they exceed standard repo size best practices).

## Latest Release Build (`1.0.0+1`)

| Artifact | Path | Exact Size | Notes |
|---|---|---|---|
| **Android APK** | `apk/budgetflow-1.0.0.apk` | `56,121,195 bytes` (53.5 MB) | App label: **BudgetFlow**, ID: `com.example.budgetflow`, updated BF logo |
| **Android App Bundle** | `apk/budgetflow-1.0.0.aab` | `55,261,333 bytes` (52.7 MB) | App label: **BudgetFlow**, ID: `com.example.budgetflow`, updated BF logo |

*Rebuilt on 2026-12-29 with the updated 2048×2048 BF BudgetFlow logo (`#0F172A` adaptive/web icon background), `android:label="BudgetFlow"`, and `applicationId = "com.example.budgetflow"`.*

## Rebuild Commands

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\apk\budgetflow-1.0.0.apk -Force

flutter build appbundle --release
Copy-Item .\build\app\outputs\bundle\release\app-release.aab ..\apk\budgetflow-1.0.0.aab -Force
```

Install on a connected Android device with `adb install -r ..\apk\budgetflow-1.0.0.apk` or `flutter install` from `Source-Code/`.

*Note: Release builds currently use the Flutter debug signing config and `kotlin.incremental=false` in `Source-Code/android/gradle.properties` to avoid Windows Kotlin incremental cache lock failures. Configure a production keystore before publishing to a store.*
