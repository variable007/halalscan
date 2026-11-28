# HalalScan — bug report user (28 Nov 2026, v1.5.2)

Status: DICATAT, belum diperbaiki. Lokasi penyebab sudah ditelusuri di kode.

## Bug A — Scan selesai, Recent di Home tetap kosong sampai app di-restart

Repro: buka app → tab **Scan** (bukan kartu SCAN di Home) → scan → hasil
muncul → balik ke tab **Home** → Recent masih kosong. Tutup-buka app → baru
muncul. (Bug lama #1 di BUGS-v1.5.1.md cuma ter-fix untuk jalur scan dari
Home, bukan jalur tab Scan.)

Akar masalah:
1. `HomeScreenV2` hidup di dalam `IndexedStack` (`lib/widgets/app_shell.dart`),
   jadi widget-nya TIDAK pernah dibangun ulang saat tab diganti dan TIDAK
   punya hook refresh apa pun selain `initState`.
2. `_refresh()` di `lib/screens/v2/home_screen_v2.dart` hanya dipanggil di
   `initState`, `_openScanner`, `_openGallery`, dan akhir `_runPipeline` —
   semuanya milik jalur Home.
3. Jalur tab Scan ada di `lib/screens/camera_screen.dart::_runPipeline`:
   `HistoryStore.instance.add(result)` lalu `pushReplacement(ResultScreen)`.
   Tidak ada callback ke Home, dan AppShell tidak memberi tahu Home saat
   `_idx` berubah ke 0.
4. Bonus race: `pushReplacement` menyelesaikan future route CameraScreen
   seketika → kode setelah `await` di CameraScreen langsung jalan/return,
   jadi refresh berbasis `await` di situ pun tidak akan pernah mengenai
   ResultScreen yang baru.

Arah perbaikan (pilih satu, rekomendasi #1):
1. Jadikan `HistoryStore` `ChangeNotifier`/`ValueNotifier<List<ScanResult>>`;
   `HomeScreenV2` + `HistoryScreen` listen → semua jalur otomatis segar.
2. `AppShell` passing `onTabChanged: (i) { if (i == 0) homeKey.currentState?.refresh(); }`.
3. `RouteObserver` + `RouteAware` di HomeScreenV2 (`didPopNext`).

File: `lib/services/history_store.dart`, `lib/screens/v2/home_screen_v2.dart`,
`lib/widgets/app_shell.dart`, `lib/screens/camera_screen.dart`.

## Bug B — Deep-check sudah selesai, tapi Analysis Result masih menampilkan "processing cloud"

Repro: scan → layar Proses, step 3 ("Cloud deep-check") selesai → otomatis
masuk Analysis Result → di sana masih ada spinner "Deep check in progress".

Akar masalah (dua celah, keduanya nyata):

1. **Gagal total tapi tidak pernah jadi "failed" yang terlihat.**
   `AiScanService.cloudDeepCheck()` (`lib/services/ai_scan_service.dart:178`)
   punya early-return `if (Firebase.apps.isEmpty) return null;` yang TIDAK
   mengisi `cloudError`. Hasilnya di `ProcessingScreen._runPipeline`:
   `cloudError: explanation == null ? AiScanService.instance.cloudError : null`
   → string kosong, dan `ResultScreen` masuk cabang
   `else if (r.perluCloud && !r.cloudDone)` → spinner "pending" selamanya,
   walau step 3 di layar Proses sudah ditandai selesai/gagal.
2. **Result mengadopsi state live hanya jika `timestamp` identik.**
   `lib/screens/result_screen.dart:55`:
   `(live.timestamp == widget.result.timestamp) ? live : null`.
   `ProcessingScreen` memang publish `cloudResult.value = _result` sebelum
   masuk (timestamp sama), tapi jalur `_runSample` (Home) dan
   `ManualInputScreen` fire-and-forget dengan `copyWith(productName: ...)`
   yang tetap mempertahankan timestamp asli sementara layar menerima
   instance lain — kalau ada satu saja mismatch (mis. result dibuka dari
   History atau dari tile Recent), penjelasan yang sudah jadi tidak akan
   pernah tampil dan spinner pending bertahan.
3. Tambahan: `ScanResult.copyWith` memakai `cloudExplanation ?? this.cloudExplanation`
   dan `cloudError ?? this.cloudError`, jadi field itu tidak bisa dikosongkan
   (tidak berbahaya sekarang, tapi mematikan reset state antar scan).

Arah perbaikan:
- `cloudDeepCheck()` set `cloudError = 'firebase-not-initialized'` (atau
  semacamnya) sebelum `return null`, supaya UI menampilkan kartu offline,
  bukan spinner.
- Ganti kunci identitas result dari `timestamp` ke `scanId` (String UUID)
  yang dibuat di `scanFromText`, dipakai di semua `copyWith` dan di
  perbandingan `ResultScreen`.
- Saat `ResultScreen` dibuka dan status live untuk scan ini `done`, langsung
  ambil `AiScanService.instance.cloudExplanation` sebagai fallback.

File: `lib/services/ai_scan_service.dart`, `lib/models/scan_result.dart`,
`lib/screens/result_screen.dart`, `lib/screens/processing_screen.dart`.

## Catatan rilis
- Tidak ada perubahan kode di commit ini; file ini murni catatan.
- Bug #2–#6 (BUGS-v1.5.1.md) tetap acuan terpisah.
