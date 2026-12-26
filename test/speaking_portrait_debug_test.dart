import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:safar_vazheha/art.dart';
import 'package:safar_vazheha/speaking_portrait.dart';

void main() {
  testWidgets('viseme image changes while speaking', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SpeakingPortrait(
            speaker: Speaker.rahi,
            size: 120,
            line: 'سلام مسافر، به سفر واژه‌ها خوش آمدی!',
            playToken: 1,
            speaking: true,
          ),
        ),
      ),
    );
    final seen = <String>{};
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 120));
      for (final img in tester.widgetList<Image>(find.byType(Image))) {
        final provider = img.image;
        if (provider is AssetImage) seen.add(provider.assetName);
      }
    }
    // ignore: avoid_print
    print('SEEN ASSETS: $seen');
    expect(
      seen.where((a) => a.contains('mouth_')).length,
      greaterThanOrEqualTo(3),
    );
  });
}
