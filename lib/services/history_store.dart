import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/scan_result.dart';

/// Penyimpanan riwayat lokal (FR-08). Tidak ada data yang keluar perangkat.
///
/// It is a [ChangeNotifier]: Home and History live inside an IndexedStack and
/// are never rebuilt by navigation, so they must be told when a scan lands.
/// Without this, a scan started from the Scan tab only appeared in Recent
/// after an app restart.
class HistoryStore extends ChangeNotifier {
  HistoryStore._();
  static final HistoryStore instance = HistoryStore._();

  static const _key = 'halalscan_history_v1';

  final List<ScanResult> _items = [];
  bool _loaded = false;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final list = jsonDecode(raw) as List<dynamic>;
      _items
        ..clear()
        ..addAll(list.map((e) => _fromJson(e as Map<String, dynamic>)));
    } catch (_) {
      // Riwayat korup → mulai kosong, jangan crash.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode(_items.map(_toJson).toList()),
      );
    } catch (_) {
      // Penyimpanan penuh → biarkan sesi ini tetap jalan.
    }
  }

  bool _sameRecord(ScanResult a, ScanResult b) => a.isSameScan(b);

  List<ScanResult> all() => List.unmodifiable(_items);

  /// Muat riwayat dari disk dan kembalikan salinan (dipakai UI saat init).
  Future<List<ScanResult>> load() async {
    await _ensureLoaded();
    return List.unmodifiable(_items);
  }

  Future<void> add(ScanResult r) async {
    await _ensureLoaded();
    // Both CameraScreen and ResultScreen save the same scan (the result screen
    // auto-saves on open). Upsert on identity instead of inserting twice.
    final i = _items.indexWhere((x) => _sameRecord(x, r));
    if (i >= 0) {
      _items[i] = r;
    } else {
      _items.insert(0, r);
      if (_items.length > 100) _items.removeRange(100, _items.length);
    }
    await _persist();
    notifyListeners();
  }

  /// Re-insert at a specific index (undo after delete).
  Future<void> insertAt(ScanResult r, int index) async {
    await _ensureLoaded();
    if (_items.any((x) => _sameRecord(x, r))) return;
    final i = index.clamp(0, _items.length);
    _items.insert(i, r);
    await _persist();
    notifyListeners();
  }

  Future<void> remove(ScanResult r) async {
    await _ensureLoaded();
    _items.removeWhere((x) => _sameRecord(x, r));
    await _persist();
    notifyListeners();
  }

  /// Rename a stored scan. The user's name wins over every later process
  /// (heuristic, deep-check); an empty name returns to "Unnamed scan".
  /// Returns the updated record, or null when the scan is not stored.
  Future<ScanResult?> rename(DateTime timestamp, String name) async {
    await _ensureLoaded();
    final i = _items.indexWhere((x) => x.timestamp == timestamp);
    if (i < 0) return null;
    final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    final updated = _items[i].copyWith(
      resetName: clean.isEmpty,
      productName: clean.isEmpty ? null : clean,
      nameLocked: true,
    );
    _items[i] = updated;
    await _persist();
    notifyListeners();
    return updated;
  }

  Future<void> clear() async {
    await _ensureLoaded();
    _items.clear();
    await _persist();
    notifyListeners();
  }

  // ---- serialisasi ----

  Map<String, dynamic> _toJson(ScanResult r) => {
        'timestamp': r.timestamp.toIso8601String(),
        'productName': r.productName,
        'status': r.status.name,
        'confidence': r.confidence,
        'isOnDevicePath': r.isOnDevicePath,
        'cloudExplanation': r.cloudExplanation,
        'cloudDone': r.cloudDone,
        'rawText': r.rawText,
        'perluCloud': r.perluCloud,
        'country': r.country,
        'ingredients': r.ingredients,
        'nameLocked': r.nameLocked,
        'scanId': r.scanId,
        // Without these two, a failed capture ("no ingredient list") reloaded
        // from History as a normal SAFE verdict.
        'outcome': r.outcome.name,
        'nutritionLikely': r.nutritionLikely,
        'issues': r.issues
            .map((i) => {
                  'name': i.name,
                  'reason': i.reason,
                  'issueStatus': i.issueStatus.name,
                })
            .toList(),
      };

  ScanResult _fromJson(Map<String, dynamic> j) => ScanResult(
        timestamp: DateTime.parse(j['timestamp'] as String),
        productName: j['productName'] as String?,
        status: ScanStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => ScanStatus.cekLanjut,
        ),
        confidence: (j['confidence'] as num?)?.toDouble() ?? 0.0,
        isOnDevicePath: j['isOnDevicePath'] as bool? ?? true,
        cloudExplanation: j['cloudExplanation'] as String?,
        cloudDone: j['cloudDone'] as bool? ?? false,
        rawText: j['rawText'] as String?,
        perluCloud: j['perluCloud'] as bool? ?? false,
        country: j['country'] as String?,
        nameLocked: j['nameLocked'] as bool? ?? false,
        scanId: j['scanId'] as String?,
        outcome: ScanOutcome.values.firstWhere(
          (o) => o.name == j['outcome'],
          orElse: () => ScanOutcome.ok,
        ),
        nutritionLikely: j['nutritionLikely'] as bool? ?? false,
        ingredients: (j['ingredients'] as List<dynamic>? ?? [])
            .map((e) => e as String)
            .toList(),
        issues: (j['issues'] as List<dynamic>? ?? [])
            .map((e) => IngredientIssue(
                  name: (e as Map<String, dynamic>)['name'] as String? ?? '',
                  reason: e['reason'] as String? ?? '',
                  issueStatus: ScanStatus.values.firstWhere(
                    (s) => s.name == e['issueStatus'],
                    orElse: () => ScanStatus.cekLanjut,
                  ),
                ))
            .toList(),
      );
}