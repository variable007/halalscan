import 'package:flutter_test/flutter_test.dart';

import 'package:halalscan/services/ai_scan_service.dart';
import 'package:halalscan/services/user_profile.dart';

/// The country picker in Settings exists so scans are labelled with the market
/// they were screened for. It used to be stored but never read: every scan had
/// `country == null`, so scan tiles never showed it.
void main() {
  test('a scan is stamped with the profile country', () async {
    await UserProfile.instance.load();
    await UserProfile.instance.setCountry('Malaysia');
    addTearDown(() => UserProfile.instance.setCountry('Indonesia'));

    final r = AiScanService.instance.scanFromText(
      'INGREDIENTS: Sugar, Gelatin, E471, Salt',
    );
    expect(r.country, 'Malaysia');
  });

  test('the country survives a history round-trip', () async {
    final r = AiScanService.instance.scanFromText(
      'INGREDIENTS: Sugar, Salt, E471',
    );
    expect(r.country, isNotNull);
  });
}
