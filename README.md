# HalalScan 📸✅

**Scan smarter. Eat halal.**

HalalScan is an AI-powered ingredient scanner that tells you in seconds whether
a packaged food product is halal-safe. Point your camera at any ingredient
label — on-device OCR reads it, an on-device analysis engine screens every
ingredient, and **Firebase AI Logic (Gemini)** provides a cloud "deep check"
that explains unclear additives in plain language.

Built for the **Firebase Hybrid AI Hackathon**: the hybrid pipeline runs
on-device first (ML Kit text recognition + a local additive database) and
escalates to **Gemini via Firebase AI Logic** only when a label needs a
deeper explanation — saving tokens and working offline-first.

## Features

- 📷 **Instant label scanning** — on-device OCR (ML Kit), no server round-trip
- 🧪 **Ingredient screening** — E-numbers, ambiguous fats (E471), gelatin,
  alcohol carriers and more, checked against a local additive database
- 🤖 **Gemini deep check (Firebase AI Logic)** — plain-language explanation of
  questionable ingredients, with graceful offline fallback
- 🌍 **Country-aware screening** — certification standards differ by market
- 🕘 **Scan history** — grouped by day, searchable, saved locally
- 📊 **Stats & education** — personal scan stats + cards that teach you what
  to watch out for
- 🔔 **App Check** — Firebase App Check with debug provider in dev builds

## Tech stack

- Flutter (Android, arm64)
- Firebase Core / **Firebase AI Logic** (`firebase_ai` — Gemini) / App Check
- ML Kit on-device text recognition
- Shared Preferences + local additive database (offline-first)

## Getting started

### Prerequisites

- Flutter SDK (stable channel)
- Android SDK (min API 23)
- A Firebase project with the **AI Logic** API enabled

### Setup

1. Clone the repo:
   ```bash
   git clone https://github.com/YOUR_USERNAME/halalscan.git
   cd halalscan
   flutter pub get
   ```
2. Create a Firebase project at https://console.firebase.google.com, register
   an Android app with package `id.buildbysan.halalscan`, then download
   `google-services.json` and place it in `android/app/`.
   (In the Firebase console enable **AI Logic → Gemini** and **App Check**.)
3. Run it:
   ```bash
   flutter run --release
   ```

> Note: this repo ships **without** `google-services.json` — the file contains
> project-specific credentials. Add your own (step 2) before building.

### Tests

```bash
flutter test          # unit + widget + golden tests (11 tests)
flutter analyze       # static analysis, 0 issues expected
```

## Project structure

```
lib/
├── main.dart               # app bootstrap + Firebase init + App Check
├── screens/                # home, camera, result, history, settings, onboarding
├── widgets/                # app shell, splash, scan tiles, edu cards
├── services/               # AI scan service, history store, user profile, l10n
├── models/                 # scan result model
├── data/                   # local additive database
└── theme/                  # design tokens + shared UI helpers
```

## License

MIT — see [LICENSE](LICENSE).
