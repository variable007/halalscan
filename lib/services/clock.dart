/// Single source of "now" for anything the UI renders.
///
/// Widget goldens must be reproducible: if a card prints the wall clock the
/// image changes every minute and the golden fails for no reason. Tests swap
/// [now] for a fixed instant; production never touches it.
class AppClock {
  AppClock._();

  static DateTime Function() now = DateTime.now;

  /// Restore the real clock. Call from `tearDown` in tests that override it.
  static void reset() => now = DateTime.now;
}
