/// Single source of truth for the version shown in the UI.
///
/// Keep in sync with `version:` in pubspec.yaml — `test/version_test.dart`
/// fails when the two drift apart (the About row used to be hardcoded and
/// showed an old release for three versions).
const String kAppVersion = '1.5.10';
