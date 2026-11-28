# HalalScan — bug report dari user (28 Nov 2026, v1.5.1)

Status: DICATAT, belum diperbaiki. Setiap item menyertakan dugaan lokasi penyebab
agar bisa langsung dikerjakan.

## Bug 1 — Scan pertama tidak muncul di Recent (harus restart app)
Repro: buka app (belum pernah scan) → scan pertama → hasil muncul → kembali ke
Home → Recent masih kosong. Tutup app, buka lagi → hasil scan baru muncul.
Dugaan: `HomeScreenV2` memuat `_recent` sekali di initState dan tidak pernah
refresh setelah kembali dari `ResultScreen`/`ProcessingScreen`. Perlu
`await` pada navigasi lalu `_loadRecent()` (atau dengar HistoryStore sebagai
ChangeNotifier / ValueNotifier).
File: `lib/screens/v2/home_screen_v2.dart` (`_recent`, `_openScanner`,
`_openGallery`, `_recentSection`).

## Bug 2 — Icon di Analysis Result belum sama dengan Recent/History
Repro: buka hasil scan → kartu produk di layar Analysis Result masih memakai
icon lama (emoji), beda dengan kartu Recent di Home dan kartu History.
Dugaan: `ResultScreen` merender `ScanTile` (widget lama, `lib/widgets/scan_tile.dart`)
yang masih memakai emoji, bukan `V2HistoryCard.categoryIconOf(r)`.
File: `lib/screens/result_screen.dart` (bagian product card),
`lib/widgets/scan_tile.dart`.

## Bug 3 — Setelah 3 langkah analyzing selesai, harus klik "VIEW EARLY RESULT"
Repro: semua langkah (read → triage → cloud) selesai, layar tetap diam di
processing; user harus menekan tombol untuk masuk ke detail.
Dugaan: `ProcessingScreen` tidak pernah auto-navigate setelah `_step` mencapai
akhir / cloud selesai. Perlu auto-push ResultScreen setelah jeda singkat, dan
tombol tetap ada sebagai jalan pintas.
File: `lib/screens/processing_screen.dart`.

## Bug 4 — Tag RISKY/SAFE/CHECK di Recent terlalu ke tengah
Repro: pill status di kartu Recent scan (Home) posisinya di tengah, harusnya
menempel ke kanan seperti di History.
Dugaan: `ScanTileV2` membungkus pill dengan `Flexible`, sehingga pill tidak
dipaksa rata kanan saat judul pendek. Ganti ke `Spacer()` sebelum pill atau
hapus `Flexible` dan beri `mainAxisAlignment`/`TextOverflow` yang benar.
File: `lib/screens/v2/scan_tile_v2.dart`.

## Bug 5 — "See all" ke History menampilkan tampilan berbeda dari tab History
Repro: dari Home klik "See all" → History terbuka, tapi tampilannya beda
(padding/header/empty state) dibanding masuk lewat tab History di bottom nav.
Dugaan: Home melakukan `Navigator.push(HistoryScreen())` sebagai route berdiri
sendiri (punya AppBar/back button), sementara tab History dirender di dalam
`AppShell` (tanpa AppBar, dengan padding berbeda). Perlu satu widget History
yang sama, atau navigasi "See all" memindahkan tab alih-alih push route baru.
File: `lib/screens/v2/home_screen_v2.dart` (See all), `lib/widgets/app_shell.dart`,
`lib/screens/history_screen.dart`.

## Bug 6 — UI harus jalan di semua resolusi (HP kecil, besar, dan tablet)
Repro: tata letak dipastikan pada 390dp (Xiaomi 12 Lite). Belum diverifikasi di
layar kecil (<360dp), besar (>420dp), landscape, dan tablet (600–900dp).
Kebutuhan:
- Tidak ada overflow / teks terpotong di 320dp lebar (HP kecil ekstrem).
- Tidak ada elemen yang melar / terlalu renggang di tablet — konten dibatasi
  max width (mis. 520dp) dan tetap di tengah, bukan meregang penuh.
- Layout landscape tidak menggeser elemen penting keluar layar.
- Text scale 1.3 (aksesibilitas) tetap aman, tidak overflow.
Dugaan lokasi yang perlu diaudit: `home_screen_v2.dart` (header + edu card),
`history_screen.dart` (summary bar + filter chips), `result_screen.dart`
(verdict bar + flagged cards), `processing_screen.dart` (3 step list),
`scan_tile_v2.dart` + `v2_history_card.dart` (row: icon + title + pill).
Verifikasi: golden test 320dp + 800dp (tablet) + textScale 1.3, dan audit manual
`LayoutBuilder`/`MediaQuery` yang mengasumsikan lebar tetap.
