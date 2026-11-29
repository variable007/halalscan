# HalalScan

**Scan smarter. Eat halal.**

HalalScan is a hybrid-AI ingredient scanner for Android. Point the camera at the
ingredients panel of a packaged food product; the app reads the label on-device,
screens every ingredient against a local additive database, and escalates to
**Gemini through Firebase AI Logic** only when a label needs a plain-language
explanation.

Built for the **Firebase Hybrid AI Hackathon**.

## How the pipeline works

1. **Read** — ML Kit text recognition (Latin script) extracts the label text on
   the device. Phone status-bar chrome and the nutrition panel are stripped
   before anything else looks at the text.
2. **Screen** — the ingredient list is split into tokens, OCR-mangled E-numbers
   are recovered (chemical name first, tolerant digit scan second), and every
   token is matched against 145 local additive entries (safe / syubhat / risky).
3. **Deep check** — only when the verdict is not clean, or confidence is low,
   the *ingredient text only* (never the photo) goes to Gemini via Firebase AI
   Logic for a plain-language explanation. Offline, the on-device verdict
   stands and the UI says so.

## Features

- Instant on-device scanning with no server round-trip
- E-number recovery from noisy OCR, plus chemical-name lookup
- Additive library with per-entry notes (what it is, why it matters)
- Scan history: grouped by day, searchable, renameable, saved locally
- Honest naming: a composition-only capture is "Unnamed scan", never a raw OCR
  fragment; any scan can be renamed and the name is never overwritten
- Graceful offline behaviour: cloud failure never blocks the local verdict
- Country-aware screening copy (BPJPH, JAKIM, …)

## Tech stack

- Flutter (Android, `com.halalscan.id`, minSdk 26)
- Firebase Core, **Firebase AI Logic** (`firebase_ai`, Gemini) and App Check
- ML Kit on-device text recognition
- `shared_preferences` for local history; additive data shipped as Dart source

## Getting started

```bash
git clone https://github.com/variable007/halalscan.git
cd halalscan
flutter pub get
```

1. Create a Firebase project and register the Android app `com.halalscan.id`.
2. Download `google-services.json` into `android/app/` and enable **AI Logic
   (Gemini)** plus **App Check** in the console.
3. Add `android/key.properties` and a release keystore for a signed build
   (`key.properties.example` shows the expected keys).
4. Provide the App Check debug token at build time:

```bash
flutter build apk --release --split-per-abi \
  --dart-define=APP_CHECK_DEBUG_TOKEN="<your-debug-token>"
```

Without that define, Firebase AI Logic rejects every request and the app falls
back to the on-device verdict (it does not crash, it just cannot deep-check).

`google-services.json`, the keystore and `key.properties` are gitignored — this
repository ships without credentials.

## Tests

```bash
flutter analyze     # 0 issues expected
flutter test        # 53 unit, widget and golden tests
```

The golden images live in `test/goldens/` and are generated from a fixed clock
(`AppClock`) so they never drift with the wall clock. The parser suite runs a
recorded real-world OCR dump (`test/fixtures_ocr_scan.txt`).

## Project structure

```
lib/
├── main.dart                 # bootstrap, Firebase init, App Check
├── models/scan_result.dart   # one scan: verdict, issues, name, cloud state
├── screens/                  # onboarding, home (v2), camera, processing,
│                             # result, history, settings, additive library
├── screens/v2/               # v2 design system widgets (cards, sheet, tokens)
├── services/                 # scan service (OCR + triage + cloud), history
│                             # store, hybrid bridge, clock, l10n, profile
├── data/additive_data.dart   # 145-entry local additive database
├── theme/                    # design tokens + shared UI helpers
└── widgets/                  # app shell, splash, scan tiles, icons

test/                         # parser, naming, sync, responsive + golden tests
docs/                         # design mockup for the v2 home screen
.github/workflows/release.yml # CI: analyze, test, build, verify, upload APK
```

## Continuous integration

`.github/workflows/release.yml` runs on every push to `main` (and on manual
dispatch): it restores the keystore and Firebase config from repository
secrets, runs `flutter analyze` and `flutter test`, builds an arm64 release APK,
verifies that the App Check token is embedded in `libapp.so`, and uploads the
APK as a workflow artifact.

Required repository secrets: `KEYSTORE_BASE64`, `KEYSTORE_STORE_PASSWORD`,
`KEYSTORE_KEY_ALIAS`, `KEYSTORE_KEY_PASSWORD`, `GOOGLE_SERVICES_BASE64`,
`APP_CHECK_DEBUG_TOKEN`.

## Privacy

- Photos never leave the device. OCR runs locally with ML Kit.
- The cloud deep-check receives **only the ingredient text** of a label, and
  only when the on-device verdict is inconclusive.
- Scan history is stored on the device with `shared_preferences`; there is no
  account and no sync.

## Disclaimer

HalalScan is an informational tool, not a religious ruling. It flags ingredients
that commonly need a source check and points to the official certification mark
of your country (BPJPH, JAKIM, …). Always verify with the certifier for a final
decision.

## License

MIT — see [LICENSE](LICENSE).




