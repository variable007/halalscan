# HalalScan — demo video shot list (≤ 3:00)

Rules say: English or English subtitles, ≤ 3 min, public on YouTube, must show
the app running on Android. Only the first 3 minutes are judged — keep it at
2:40 and use the last 20 s as buffer.

Record on a **real arm64 Android phone** (Nano needs a supported device). Turn on
**Airplane mode for the offline segment** — that is the money shot.

Total planned: **2:35**

---

## 0:00 – 0:15 · Hook (screen recording + voice)

> "Every packaged food tells you what's in it. Almost nothing tells you whether
> you can eat it. This is HalalScan — and it runs the AI on your phone, not in
> a datacenter."

Visual: cold open on the app splash → Home. No logo animation, no intro music
sting. Judges skip intros.

---

## 0:15 – 0:40 · The problem, concretely (narration over Home)

> "E471. E120. E904. Three additives on three ordinary products, and most people
> have no idea what they mean — or that the answer is different depending on
> where you live."

Visual: Home screen, slow pan over the "Ingredients to watch" card. Scroll the
Recent list to show it is a real app with real scans.

---

## 0:40 – 1:15 · Live camera scan — on-device path (the core proof)

**Hold a real product with an ingredients panel.** Tap SCAN, capture.

> "Point it at the panel. Text recognition runs on the device with ML Kit — the
> photo never leaves the phone. Watch the processing screen: three stages, and
> each one reports its real state."

Visual, in order and unhurried:
1. Camera framing the back of a pack.
2. Processing screen — the stage list advancing (read → screen → deep check).
3. Result screen: verdict, the flagged additives, and **the inference-source
   badge**.

**Zoom the badge.** Say it out loud:

> "That badge says ON_DEVICE. That is Gemini Nano, running locally through
> Firebase AI Logic. No network call happened."

Cut to a **log capture or `adb logcat` overlay** showing `hybridInference
source=ON_DEVICE`. One line, two seconds. This is what turns "configured" into
"demonstrated".

---

## 1:15 – 1:45 · Offline segment — the same scan with no network

**This is the segment judges will remember.** Turn on airplane mode on camera.

> "Now the same thing with no connection at all."

Repeat a scan. It must complete normally.

> "Reading, screening and reasoning all still work. The app has not become
> useless — it has become local."

If the result needs the deeper cloud explanation, the card now says the
deep-check is offline instead of spinning:

> "And when the cloud is genuinely needed, it tells the truth instead of
> pretending."

---

## 1:45 – 2:05 · The escalation — cloud, with text only

Airplane mode off. Scan a product whose verdict is unclear.

> "When a label actually needs a plain-language explanation, we escalate to
> Gemini — through the same Firebase AI Logic SDK. And we send the ingredient
> text only. Not the photo. Nothing else about you."

Visual: result card fills in with the cloud explanation; badge reads `IN_CLOUD`.

> "Two engines, one SDK, and the app shows you which one answered."

---

## 2:05 – 2:25 · The rest of the product (fast cuts, no narration pauses)

Four 3-second cuts, each with one voice line:

- Manual entry — "Labels too damaged to photograph? Type them."
- History — "Every scan, grouped by day, searchable, renameable."
- Additive library — "106 additives with notes on what they are and why they
  matter."
- Settings — "Country-aware guidance — BPJPH, JAKIM."

> "This is a finished app, not a demo screen."

---

## 2:25 – 2:35 · Close

Visual: result screen with a clean verdict, then Home.

> "HalalScan. On-device first, cloud when it helps, honest about which is which.
> The code is MIT on GitHub — link below."

End card: repo URL + "MIT licensed".

---

## Production notes

- **Record at 1080p, 30 fps minimum.** Screen recordings of Flutter apps at 60 fps
  look better; do that if the phone allows.
- **Do not use background music louder than -18 LUFS** under narration. Judges
  score on comprehension.
- **No stock footage.** Every second should be the app.
- **Upload early.** YouTube processing can take hours and the deadline is fixed.
- Set the video **Public**, not Unlisted.
- Title: `HalalScan — on-device halal ingredient scanning (Firebase AI Logic)`
- Description: one paragraph + the GitHub link.

## Pre-record checklist

- [ ] Phone is arm64 and Nano shows `AVAILABLE` (open the app once on Wi-Fi first
      so the model can download).
- [ ] `adb logcat -s MainActivity` ready in a terminal window for the badge shot.
- [ ] A product with **clean** ingredients and one with **questionable** ones.
- [ ] Airplane mode toggle rehearsed.
- [ ] Screen recording has no notifications, no battery-percentage clutter.
- [ ] Audio recorded separately (clean mic), not the phone speaker.
