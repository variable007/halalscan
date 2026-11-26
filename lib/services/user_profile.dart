import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User profile: display name + country for localised screening.
/// Defaults: empty name (nameless greeting), country = Indonesia.
class UserProfile extends ChangeNotifier {
  UserProfile._();
  static final UserProfile instance = UserProfile._();

  static const _nameKey = 'user_display_name';
  static const _countryKey = 'user_country';

  static const countries = [
    'Indonesia',
    'Malaysia',
    'Singapore',
    'United Arab Emirates',
    'Saudi Arabia',
    'United States',
    'United Kingdom',
    'Australia',
    'Other',
  ];

  String _name = '';
  String _country = 'Indonesia';
  String get name => _name;
  bool get hasName => _name.trim().isNotEmpty;
  String get country => _country;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _name = prefs.getString(_nameKey) ?? '';
      _country = prefs.getString(_countryKey) ?? 'Indonesia';
      notifyListeners();
    } catch (_) {
      // Prefs failed → keep defaults, app must keep running.
    }
  }

  Future<void> setName(String value) async {
    final clean = value.trim();
    if (_name == clean) return;
    _name = clean;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_nameKey, clean);
    } catch (_) {
      // Persist failed → only this session changes.
    }
  }

  Future<void> setCountry(String value) async {
    if (_country == value) return;
    _country = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_countryKey, value);
    } catch (_) {
      // Persist failed → only this session changes.
    }
  }
}
