/// Single source of truth for the app version (T-03).
///
/// Pure Dart, no flutter imports — verifiable with plain `dart run`.
///
/// The value MUST match `version:` in pubspec.yaml (1.0.0+12). The
/// About/settings display composes it at runtime via
/// [Fa.versionValue] (see fa_strings.dart); do NOT hardcode a version
/// string anywhere else — the old hardcoded '۰٫۵٫۱' drifted while
/// pubspec was already at 0.9.0+11. `test/version_test.dart` reads
/// pubspec.yaml and asserts the const matches.
abstract final class AppVersion {
  /// Full pubspec version, e.g. '1.0.0+12'.
  static const String version = '1.0.0+12';

  /// Version name without the build number, e.g. '1.0.0'.
  static const String versionName = '1.0.0';

  /// Build number after the '+', e.g. 12.
  static const int buildNumber = 12;

  /// Version name rendered in Persian digits for the UI, e.g. '۱٫۰٫۰'.
  static const String displayFa = '۱٫۰٫۰';
}
