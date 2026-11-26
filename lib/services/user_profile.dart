import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Nama pengguna untuk sapaan di Beranda. Default kosong → sapaan tanpa nama
/// (nggak ada placeholder "Rina" yang bikin bingung saat demo).
class UserProfile extends ChangeNotifier {
  UserProfile._();
  static final UserProfile instance = UserProfile._();

  static const _prefsKey = 'user_display_name';

  String _name = '';
  String get name => _name;
  bool get hasName => _name.trim().isNotEmpty;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _name = prefs.getString(_prefsKey) ?? '';
      notifyListeners();
    } catch (_) {
      // Prefs gagal → tetap tanpa nama, app harus jalan.
    }
  }

  Future<void> setName(String value) async {
    final clean = value.trim();
    if (_name == clean) return;
    _name = clean;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, clean);
    } catch (_) {
      // Simpan gagal → hanya sesi ini yang berubah.
    }
  }
}
