import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:safar_vazheha/art.dart';
import 'package:safar_vazheha/speaking_portrait.dart';
import 'package:safar_vazheha/toon.dart';

void main() {
  testWidgets('toon mouth visemes change while speaking', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SpeakingPortrait(
            speaker: Speaker.rahi,
            size: 220,
            line: 'سلام مسافر، به سفر واژه‌ها خوش آمدی!',
            playToken: 1,
            speaking: true,
          ),
        ),
      ),
    );
    final opens = <double>{};
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 120));
      final toon = tester.widget<ToonCharacter>(find.byType(ToonCharacter));
      opens.add((toon.mouthOpen ?? 0).toStringAsFixed(2).hashCode.toDouble());
    }
    expect(opens.length, greaterThanOrEqualTo(4),
        reason: 'mouth openness must vary with visemes');
    expect(tester.takeException(), isNull);
  });
}
