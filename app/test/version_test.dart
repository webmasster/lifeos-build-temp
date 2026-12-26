import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/version.dart';

/// T-03: the version shown in About must be the pubspec version.
/// Reads pubspec.yaml at test time and asserts the AppVersion const
/// matches it, so a future version bump that forgets version.dart
/// fails the suite instead of drifting silently (as ۰٫۵٫۱ did).
void main() {
  test('AppVersion matches pubspec.yaml version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull, reason: 'pubspec.yaml has no version: line');
    expect(AppVersion.version, match!.group(1));
    expect(AppVersion.version, '1.6.1+19');
    expect(AppVersion.versionName, '1.6.1');
    expect(AppVersion.buildNumber, 18);
    expect(AppVersion.displayFa, '۱٫۶٫۰');
  });

  test('Fa.versionValue is composed from AppVersion, not hardcoded', () {
    expect(Fa.versionValue, startsWith(AppVersion.displayFa));
    expect(Fa.versionValue, contains('ترک عادت'));
    expect(Fa.versionValue, isNot(contains('۰٫۵٫۱')));
  });
}
