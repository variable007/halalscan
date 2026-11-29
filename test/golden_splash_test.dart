import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:halalscan/widgets/splash_screen.dart';

/// The splash mark must render as a bare transparent logo on the brand
/// background — no tile, no card, no border behind it.
Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    final bytes = File(p).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadFont('PlusJakartaSans', [
      'assets/fonts/PlusJakartaSans-Regular.ttf',
      'assets/fonts/PlusJakartaSans-Medium.ttf',
      'assets/fonts/PlusJakartaSans-SemiBold.ttf',
      'assets/fonts/PlusJakartaSans-Bold.ttf',
      'assets/fonts/PlusJakartaSans-ExtraBold.ttf',
    ]);
  });

  testWidgets('splash renders the mark with no container behind it',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    // Golden tests do not decode asset images by default, so the logo would
    // render as an empty box. Precache it inside runAsync (real async I/O) and
    // pump again so the painted frame contains the artwork.
    await tester.runAsync(() async {
      final bytes = File('assets/images/logo_mark.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      addTearDown(frame.image.dispose);
    });

    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/logo_mark.png'),
        tester.element(find.byType(SplashScreen)),
      );
    });
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // The single Image.asset of the mark, and no decoration around it.
    final images = find.byType(Image);
    expect(images, findsOneWidget);
    final img = tester.widget<Image>(images);
    expect((img.image as AssetImage).assetName, 'assets/images/logo_mark.png');
    expect(img.width, 132);
    expect(img.height, 132);

    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/splash.png'));
  });

  test('the mark PNG really has an alpha channel (no baked background)', () {
    final bytes = File('assets/images/logo_mark.png').readAsBytesSync();
    // PNG IHDR: 8-byte signature, 4-byte length, "IHDR", w(4) h(4) depth(1)
    // colourType(1). Colour type 6 = RGBA.
    expect(bytes.sublist(12, 16), equals('IHDR'.codeUnits));
    final colourType = bytes[25];
    expect(colourType, 6,
        reason: 'logo_mark.png must be RGBA, found colour type $colourType');
  });
}
