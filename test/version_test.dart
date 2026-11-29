import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:halalscan/app_info.dart';

/// The About row shows [kAppVersion]; it must never drift from the build
/// version, otherwise the app advertises an older release than it is.
void main() {
  test('kAppVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final m = RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)', multiLine: true)
        .firstMatch(pubspec);
    expect(m, isNotNull, reason: 'pubspec.yaml has no version: line');
    expect(kAppVersion, m!.group(1));
  });
}
