import 'package:flutter_test/flutter_test.dart';

import 'package:halalscan/main.dart';

void main() {
  testWidgets('HalalScan app boots', (WidgetTester tester) async {
    await tester.pumpWidget(const HalalScanApp());
    await tester.pump();
    expect(find.byType(HalalScanApp), findsOneWidget);
  });
}