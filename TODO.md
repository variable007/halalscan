# TODO HalalScan (catatan, BELUM dieksekusi)

## Keputusan bahasa
- Seluruh app pakai Bahasa Inggris saja (drop/matiin i18n ID/EN yang baru dibuat di v1.0.2 — `lib/services/l10n.dart`). UI copy, labels, verdict text semua EN.

## Referensi UI (ss BrandDrop, 2026-11-26)
- **Splash screen**: logo center atas-tengah, wordmark 2 warna, tagline abu, loading pill bar + text di bawah, bg dengan radial ring halus. Adaptasi HalalScan: bg cream-hijau tema, logo_mark.png, tagline EN, bar amber, "Preparing your halal checker…"
- **Onboarding 3 slide** (paten dari BrandDrop): ilustrasi tengah, headline bold, subtext, dots indicator, "Skip" kanan-atas, CTA gradient bawah ("Mulai Sekarang →" / slide terakhir). HalalScan full EN — slide kandidat:
  1. "Scan smarter. Eat halal." — intro scanner
  2. "Know what's inside." — bahan flagged explanation
  3. "Track your history." — riwayat + negara
- Ilustrasi: pakai logo/assets sendiri (gak copy anime chibi BrandDrop)

## Improvement list (pending)
1. Onboarding pertama — pilih negara sebelum masuk home (bahasa fix EN)
2. Scan history search — filter by nama produk/bahan
3. Offline mode — cache hasil scan terakhir, queue sync
4. Share hasil — export verdict sebagai image buat social
5. Perluas DB bahan (additive_data) — target ratusan entry
6. **Settings menu lebih proper** — sekarang masih basic; rapikan jadi grup section (General: country/language-ish, Scan: default behavior, Data: clear history/export, About: version, privacy, terms). Switch/list tile konsisten, ikon per item
7. **App icon masih default Flutter** — ganti pakai logo HalalScan (assets/images/logo_mark.png) via flutter_launcher_icons: adaptive icon Android (foreground + bg color), monochrome untuk themed icon, update all densities

## ⚠️ HACKATHON COMPLIANCE — #BuildHybridAI 2026 (DEADLINE Nov 30, 2026 2PM PT!)
Rules: https://firebasehybridaihackathon.devpost.com/rules — audit vs code, 2026-11-26

### KRITIS (pass/fail Stage One)
- [ ] **A. Cloud AI BENERAN jalan** — `ai_scan_service.dart:93` cloudDeepCheck masih STUB (`// TODO(FR-05): panggil Gemini via FirebaseAI`). `firebase_ai` ada di pubspec tapi GAK PERNAH DIPANGGIL. Rules: "demonstrate the use of Firebase AI Logic at runtime — imported and actually called, not just named in the README". → Wire FirebaseAI + Gemini via Firebase AI Logic untuk deep-check. Ini inti hackathon-nya.
- [ ] **B. Hybrid inference eksplisit** — challenge-nya "hybrid inference" (on-device Gemini Nano via Firebase AI Logic + cloud fallback). Sekarang on-device cuma ML Kit OCR + lookup DB statis (bukan Gemini Nano). → Pakai Firebase AI Logic on-device path (Gemini Nano) utk triase, cloud fallback utk deep-check — ceritain di README + video.
- [ ] **C. LICENSE file gak ada** — repo harus "have an open source license" (MIT OK).
- [ ] **D. Bahasa EN** — keputusan full EN udah pas, rules wajib min. English. (plus submission materials EN)
- [ ] **E. Judging criteria** (equal weight): Technological Implementation (hybrid AI Logic), Design (complete product, bukan PoC — splash+onboarding+settings proper bantu di sini), Potential Impact (halal check real problem, real audience), Quality of Idea (non-obvious use). Selipkan narasi ini di README/description.

### PENTING (submission reqs)
- [ ] **F. Video demo** — max 3 menit, PUBLIC YouTube, tunjukin app jalan di Android.
- [ ] **G. Text description** — cara pakai Firebase AI Logic + fitur + value proposition (EN).
- [ ] **H. Repo public GitHub** — remote udah ada (variable007/halalscan), push semua + public + README value prop + testing instructions. GAK boleh ada API key/secrets di repo (google-services.json biasanya aman, cek isinya).
- [ ] **I. Test build / demo access** — kasih APK atau hosted demo + testing instructions.
- [ ] **J. Eligibility timing** — project dibuat Nov 25 (sebelum submission period start Nov 11? TIDAK — submission period Nov 11–30, commit pertama Nov 25 masuk periode, AMAN. "significantly updated after start" terpenuhi).
- [ ] **K. Firebase products tambahan** — AppCheck, RemoteConfig, Firestore, Auth "supported" — AppCheck required by AI Logic; pertimbangkan RemoteConfig (DB bahan via Remote Config = gak perlu app update). Nice-to-have, bukan wajib.
- [ ] **L. Google IDE / agent skills** — "Use Google IDEs (Antigravity, Android Studio)" + Firebase agent skills — sebutkan di description kalau dipakai (bukan wajib ketat).

### Catatan deadline
- Deadline: **Senin 30 Nov 2026, 2:00 PM PT** = **Selasa 1 Des 2026, ~05:00 WIB**. Hari ini 26 Nov → sisa ~4 hari kerja.

## Status baseline
- v1.0.2+2003 LIVE build sukses: deliveries/HalalScan-v1.0.2-arm64-release.apk (33.1MB)
- Commit terakhir: b0fc166
