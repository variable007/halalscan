# HalalScan — Devpost submission text

Platform selected: **Android** (Gemini Nano 4 via Firebase AI Logic)
Repo: https://github.com/variable007/halalscan (MIT)
APK: HalalScan-v1.5.9-arm64-release.apk (arm64-v8a, minSdk 26)

---

## Inspiration

For 1.9 billion Muslims, "is this halal?" is a daily question answered by
squinting at a 6-point ingredient list printed in a font designed to make you
give up. Doubtful additives like E471, E120 (carmine) or E904 (shellac) hide
behind names most people cannot decode, and the answer usually requires a
religious ruling that a phone cannot issue.

Two facts shaped the design:

1. **The decision is private.** People scan food in supermarkets, in their
   kitchen, at a friend's house. A photo of a label should not become somebody
   else's data.
2. **The device is often offline.** Basement aisles, imported goods, cheap data
   plans. An app that needs a round-trip before answering is an app people stop
   opening.

So HalalScan answers **on the device first**, and only asks the cloud when a
label genuinely needs an explanation in plain language.

## What it does

Point the camera at an ingredients panel. In under two seconds the app:

1. **Reads** the label with ML Kit text recognition, entirely on-device. Phone
   status-bar chrome is stripped, and the text is cut at the first nutrition
   panel anchor so "Serving size 30 g" never becomes a product name.
2. **Screens** every ingredient against a bundled 106-entry additive database
   (71 flagged `aman`, 35 `syubhat`). OCR-mangled E-numbers are recovered —
   chemical name first, tolerant digit scan second (`Z→2`, `O→0`, `I→1` inside
   the candidate only). A real-world label that reported "133 other
   ingredients" now reports **33**.
3. **Reasons** with **Gemini Nano 4 on-device** through Firebase AI Logic
   (`OnDeviceConfig(mode = PREFER_ON_DEVICE)`, called from Kotlin over a
   `MethodChannel`). Nano turns the local DB findings into a structured verdict
   suggestion in plain language.
4. **Escalates** to Gemini in the cloud *only* when the verdict is not clean or
   confidence is low — and sends **only the ingredient text, never the photo**.

Every path — camera, manual typing, and the bundled sample label — runs the same
on-device triage, so the app behaves identically however a user gets there.

## How Firebase AI Logic is used (hybrid, not decoration)

HalalScan uses Firebase AI Logic for **both** inference paths.

**On-device — Gemini Nano 4.** `MainActivity.kt` builds the model with
`FirebaseAI.getInstance(...).generativeModel(modelName = CLOUD_MODEL,
onDeviceConfig = OnDeviceConfig(mode = InferenceMode.PREFER_ON_DEVICE))`.
Model status is checked at app start (`FirebaseAIOnDevice.checkStatus()`) and a
`DOWNLOADABLE` model is downloaded in the background, so first-run users are not
blocked. Flutter reaches it through the `halalscan/hybrid_ai` MethodChannel
(`lib/services/hybrid_ai_service.dart`), with a 20 s timeout.

**In the cloud — Gemini via the same SDK.** `lib/services/ai_scan_service.dart`
calls `FirebaseAI.googleAI().generativeModel(model:
'gemini-3.5-flash-lite', systemInstruction: ..., generationConfig:
temperature 0.2 / maxOutputTokens 450)` and sends the ingredient text only.

**The routing is honest and visible.** The native call returns its
`inferenceSource` (`ON_DEVICE` / `IN_CLOUD`), which surfaces as a badge on the
result card and is logged. The badge is the proof: a judge can see which engine
answered, per scan, at runtime.

**Degradation is graceful in both directions.** Nano unavailable → the
deterministic local DB verdict stands, and the UI says the deep-check is offline
instead of spinning forever. Firebase unreachable → the local verdict stands
unchanged. There is no state in which the app is unusable.

Firebase App Check is enabled (debug token supplied at build time via
`--dart-define`, validated inside `libapp.so` by CI before the artifact is
published). No keys, keystores or `google-services.json` exist in the repo.

## The privacy model

This is the reason hybrid inference is the right architecture here, not a
checkbox:

- **Photos never leave the device.** OCR is ML Kit, locally.
- **The cloud receives text only, and only when needed.** If the local verdict
  is clean, no network call happens at all.
- **No account, no sync, no analytics.** Scan history lives in
  `shared_preferences` on the phone.

A user scanning a label in a shop is not creating a record anywhere.

## Design — a finished product, not a demo

HalalScan is a complete Android app: onboarding, a rebuilt Home, camera, a
three-stage processing screen that reports the real state of each stage, result,
searchable history grouped by day with rename and delete, an additive library
screen, and settings. Brand mark is the studio's own; adaptive launcher icon
generated from it; dark-aware theming; English UI.

Honesty was treated as a design constraint. A composition-only capture is titled
"Unnamed scan", never a raw OCR fragment. A user rename is locked and never
overwritten. Any scan can be renamed. When the deep-check fails the card says so
instead of pretending.

Quality is enforced by **53 tests** (parser, naming, history sync, responsive,
and golden screenshots rendered from a fixed clock so they never drift) plus
`flutter analyze` at zero issues, both gated in CI on every push, with the CI
pipeline also rebuilding the signed APK and verifying the App Check token is
embedded before uploading.

## Potential impact

The audience is specific and large: observant Muslims in Indonesia (the world's
largest Muslim population), Malaysia, the Gulf, Turkey, and diaspora communities
everywhere. They currently rely on scattered WhatsApp PDFs, Facebook groups, and
memorised E-number lists.

HalalScan gives them a sub-two-second, offline-capable first pass that points to
the official certifier (BPJPH, JAKIM, …) for the final ruling, which the app
explicitly defers to. That is the honest scope: it is an informational triage
tool, not a fatwa.

The hybrid economics matter too: every scan answered on-device is a cloud call
that never happens, which is what makes the app viable at zero marginal cost for
a small studio.

## What was built during the submission period

Everything. The repository's first commit is `798e897` (25 Nov 2026), inside the
#BuildHybridAI window; all 63 commits were made during the submission period
(25–29 Nov 2026). The app was built from scratch for this hackathon.

Highlights from the build window:

- Parser rewritten against a recorded real-world OCR dump (chrome stripping,
  nutrition anchoring, E-number recovery by chemical name, junk rejection).
- History and naming model reworked: `ScanResult.scanId` + `isSameScan()`
  replace timestamp matching; camera save and result auto-save no longer
  duplicate; `HistoryStore` became a `ChangeNotifier` so the Home list refreshes
  without a restart.
- Cloud pending state made truthful: `cloudDeepCheck()` sets `cloudError` when
  Firebase is unavailable, and the spinner renders only while the service is
  genuinely waiting for that scan.
- Hybrid coverage completed so manual entry and the sample flow run the same
  on-device Nano triage as the camera path (previously only the camera path did,
  leaving the inference badge empty elsewhere).
- Release engineering: reproducible CI builds, rotated signing key, App Check
  token verified inside the shipped `.so`, arm64-only APK checked for a valid
  signature and a single ABI.

## Built with

`flutter` · `dart` · `firebase_ai` · `firebase-ai-ondevice` (Kotlin) ·
`firebase_app_check` · `firebase_core` · `google_mlkit_text_recognition` ·
`shared_preferences` · `image_picker` · GitHub Actions

## Try it

- Repo: https://github.com/variable007/halalscan (MIT)
- APK: `~/deliveries/HalalScan-v1.5.9-arm64-release.apk` — arm64-v8a, Android 8.0+
- Build: `flutter build apk --release --split-per-abi --dart-define=APP_CHECK_DEBUG_TOKEN="<token>"`

## Disclaimer

HalalScan flags ingredients that commonly need a source check and points to the
official certification mark of your country. It is an informational tool, not a
religious ruling. Always verify with the certifier for a final decision.
