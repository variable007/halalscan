import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:halalscan/main.dart';

void main() {
  testWidgets('HalalScan app boots', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HalalScanApp());
    // Splash runs a ~1.65s warm-up timeline; advance past it.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(HalalScanApp), findsOneWidget);
    // Splash hands off to onboarding on first run — either screen is fine.
    final onboardingOrHome = find.text('Skip').evaluate().isNotEmpty ||
        find.text('Home').evaluate().isNotEmpty;
    expect(onboardingOrHome, isTrue);
  });
}
