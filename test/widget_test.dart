import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safar_vazheha/data/levels.dart';
import 'package:safar_vazheha/main.dart';
import 'package:safar_vazheha/alive.dart';
import 'package:safar_vazheha/mascot.dart';
import 'package:safar_vazheha/screens/game.dart';
import 'package:safar_vazheha/state.dart';

Future<GameState> _loadedState() async {
  SharedPreferences.setMockInitialValues({'seen_tutorial': true});
  final state = GameState();
  await state.load();
  return state;
}

void main() {
  testWidgets('home shows title, journey map and mascot', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = await _loadedState();
    await tester.pumpWidget(SafarVazhehaApp(state: state));
    await tester.pump(const Duration(milliseconds: 300));
    // Splash: tap to continue into home.
    await tester.tapAt(const Offset(195, 500));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('سفر واژه‌ها'), findsWidgets);
    // v4 full-scene home: chunky section buttons + round dock.
    expect(find.text('شروع بازی'), findsWidgets);
    expect(find.text('بازی روزانه'), findsWidgets);
    expect(find.text('استاد واژه‌ها'), findsWidgets);
    expect(find.text('دکان'), findsWidgets);
    expect(find.text('سکهٔ رایگان'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('بخش‌های بازی'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('بخش‌های بازی'), findsOneWidget);
    // Story/level mode only: no free mode anywhere on home.
    expect(find.textContaining('بازی آزاد'), findsNothing);
    expect(find.byType(WalkSprite), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('نقشهٔ سفر').first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('نقشهٔ سفر'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gameplay: tapping letters builds a word and submit works', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = await _loadedState();
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: GameScreen(state: state, levelIndex: 0),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));

    // Build the shortest target word by tapping its letters in the tray.
    final level = kLevels[0];
    final target =
        (level.targets.toList()..sort((a, b) => a.length.compareTo(b.length)))
            .first;
    final usedPos = <int>{};
    for (final ch in target.split('')) {
      var pos = -1;
      for (var i = 0; i < level.letters.length; i++) {
        if (level.letters[i] == ch && !usedPos.contains(i)) {
          pos = i;
          break;
        }
      }
      expect(pos, greaterThanOrEqualTo(0), reason: 'letter $ch not in tray');
      usedPos.add(pos);
      await tester.tap(find.byKey(ValueKey('letter-tile-$pos')));
      await tester.pump(const Duration(milliseconds: 150));
    }

    // Fully automatic: forming the word submits it, no confirm button.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('ثبت واژه'), findsNothing);
    expect(find.text('پاک کن'), findsNothing);
    expect(find.textContaining('درست است'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mascot renders in every mood without exceptions', (
    tester,
  ) async {
    for (final mood in MascotMood.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(child: Mascot(mood: mood, size: 160)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull, reason: 'mood $mood');
    }
  });
}
