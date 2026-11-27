# HalalScan — Project Map

State snapshot: 27 Nov 2026. Keep this file current; it is the first thing to read
when picking the project back up.

## Identity

| Field | Value |
| --- | --- |
| App | HalalScan |
| Platform | Flutter, Android arm64 release |
| Package | `com.halalscan.id` |
| Firebase project | `halalscan-85198` |
| Root | `/home/ubuntu/halalscan` |
| Remote | `https://github.com/variable007/halalscan` (currently HTTP 404) |
| Target | Firebase Hybrid AI Hackathon, deadline 30 Nov 2026 14:00 PT (1 Des ~05:00 WIB) |

## Version and build state

- `pubspec.yaml`: `1.2.0+2013`
- HEAD: `8ea606e` — "hybrid AI: Gemini Nano on-device via Firebase AI Logic ..."
- `main` is 20 commits ahead of `origin/main`; nothing has been pushed successfully.
- Last successful release build: 26 Nov 15:04 UTC
- Shipped APK: `~/deliveries/HalalScan-v1.2.0-arm64-release.apk` (53,095,840 bytes)
  - sha1 `14f044107a1fbf64817bb91910c9e783ce1bf2c414`
  - byte-identical to `build/app/outputs/flutter-apk/app-release.apk`

### Uncommitted work (not in any APK yet)

Three files were edited on 27 Nov, after the last build:

1. `android/app/src/main/kotlin/com/halalscan/id/MainActivity.kt`
   - `FirebaseAI.getInstance(FirebaseApp.getInstance(), GenerativeBackend.googleAI())`
   - imports moved to `com.google.firebase.ai.type.GenerativeBackend`, added `FlutterActivity`
2. `lib/models/scan_result.dart` — new field `nutritionLikely`
3. `lib/services/ai_scan_service.dart` — `nutritionLikely: false` in the constructor

`nutritionLikely` has no consumer in the UI. Wire it into the result screen or remove it.

## Architecture

```
lib/
  main.dart                 app bootstrap, FirebaseInit.ensure(), App Check activation, theme
  screens/                  home, camera, manual_input, processing, result, history, settings, onboarding
  services/
    ai_scan_service.dart    ML Kit OCR -> local additive triage -> ScanResult;
                            cloudDeepCheck() = Firebase AI Logic Gemini;
                            nanoTriage() = native bridge
    hybrid_ai_service.dart  MethodChannel 'halalscan/hybrid_ai' to Kotlin HybridAi
    history_store.dart      local scan history (SharedPreferences)
    user_profile.dart       display name + country (default Indonesia)
    additive_db.dart, l10n.dart (i18n disabled since v1.0.2)
  data/additive_data.dart   117 additive entries, offline-first ground truth
  models/scan_result.dart   status, confidence, issues, cloudExplanation, nutritionLikely
  theme/tok.dart            design tokens
  widgets/                  app_shell, splash_screen, scan_tile, edu_card, app_logo
android/
  app/src/main/kotlin/com/halalscan/id/MainActivity.kt   HybridAi object + MethodChannel
  app/google-services.json                               present locally, gitignored
test/                       golden + layout + widget tests (11 total)
```

### Hybrid pipeline (the thing the hackathon is judged on)

1. ML Kit text recognition reads the label on-device.
2. `_splitIngredients` + local `kAdditives` match produces a deterministic verdict
   (`aman` / `cekLanjut` / `berisiko`) with confidence.
3. `nanoTriage()` escalates to Gemini Nano on-device via the Kotlin bridge
   (`InferenceMode.PREFER_ON_DEVICE`); the local DB verdict remains ground truth.
4. `cloudDeepCheck()` calls Gemini (`gemini-3.5-flash-lite`) via Firebase AI Logic,
   sending ingredient text only, never photos. Errors surface as `lastCloudError`
   instead of hanging silently.
5. `inferenceSource` (ON_DEVICE / IN_CLOUD / FALLBACK) is shown as a badge on the
   result screen: runtime proof the model actually ran.

## Verify (run these before claiming anything works)

```bash
cd ~/halalscan
git status --short && git log --oneline -5
~/flutter/bin/flutter analyze    # expect: No issues found
~/flutter/bin/flutter test       # expect: All tests passed (11)
~/flutter/bin/flutter build apk --release
```

## Pitfalls

- `google-services.json` is gitignored but required. A fresh clone cannot build a
  working Firebase app without it. Never commit it.
- README "Setup" step 2 says package `id.buildbysan.halalscan`. That is wrong. The
  real package is `com.halalscan.id` in `build.gradle.kts` and google-services.json.
- App Check: the debug token is injected at build time with
  `--dart-define=APP_CHECK_DEBUG_TOKEN=...`. Builds without it fail App Check and
  Firebase AI Logic stays blocked. The token never enters git and is never printed.
- Kotlin bridge imports `com.google.firebase.ai.type.GenerativeBackend`; import
  errors point at a firebase-ai version mismatch (18.2.0 in the Gradle cache).
- `dist/` and `deliveries/` are gitignored. APKs are not in version control.
- UI is English-only by hackathon rule. Do not reinstate `l10n.dart` ID strings.

## Open threads

1. **Push and publish.** `main` has 20 unpushed commits and the GitHub repo returns
   404. `gh` CLI is absent; `GITHUB_TOKEN` exists in env. Create the repo, push,
   make it public.
2. **Rebuild.** Commit the three dirty files, bump the build number, rebuild, copy
   the APK into `~/deliveries`.
3. **Submission assets.** None exist yet: video (<= 3 min, public YouTube), Devpost
   text description, testing instructions.
4. **Decide `nutritionLikely`.** Ship it in the UI or delete it.

## House rules

- Never print credentials: App Check token, `google-services.json` contents, PATs.
- Never force-push `main`.
- Every claim about a build is backed by a real command output, not memory.
