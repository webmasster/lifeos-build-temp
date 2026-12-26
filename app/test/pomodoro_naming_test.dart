import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Owner law (1.5.0): Pomodoro is not only for focus, so no
/// start-action copy may say «شروع تمرکز» / "Start focus" (or the
/// ar/es/de/fr equivalents) in any shipped language. Input
/// aliases («تمرکز» as a coach command) are exempt — they live
/// outside lib/core/l10n.
void main() {
  test('no focus-only Pomodoro start copy in l10n', () {
    const banned = [
      'شروع تمرکز',
      'Start focus',
      'بدء التركيز',
      'Iniciar enfoque',
      'Iniciar concentración',
      'Fokus starten',
      'Commencer la concentration',
    ];
    final dir = Directory('lib/core/l10n');
    for (final file in dir.listSync().whereType<File>()) {
      final text = file.readAsStringSync();
      for (final phrase in banned) {
        expect(
          text.contains(phrase),
          isFalse,
          reason: '${file.path} still contains "$phrase"',
        );
      }
    }
  });
}
