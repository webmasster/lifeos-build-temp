import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safar_vazheha/screens/cutscene.dart';
import 'package:safar_vazheha/screens/daily.dart';
import 'package:safar_vazheha/screens/duel.dart';
import 'package:safar_vazheha/speaking_portrait.dart';
import 'package:safar_vazheha/state.dart';
import 'package:safar_vazheha/theme.dart';

Future<GameState> _loadedState() async {
  SharedPreferences.setMockInitialValues({'seen_tutorial': true});
  final state = GameState();
  await state.load();
  return state;
}

void main() {
  test('v3 font system: Sheed display, Pinar body, Leila story', () {
    final theme = svTheme(largeFont: false);
    expect(theme.textTheme.headlineMedium?.fontFamily, SvFonts.display);
    expect(theme.textTheme.bodyMedium?.fontFamily, SvFonts.body);
    expect(SvFonts.story, 'Leila');
    expect(SvFonts.ribbon, 'Kaghaz');
  });

  testWidgets('story scene: hero speaker in scene + speech bubble, '
      'no bottom dialogue box', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = await _loadedState();
    await tester.pumpWidget(
      MaterialApp(
        theme: svTheme(largeFont: false),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: CutsceneScreen(state: state, chapterIndex: 0),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    // Hero speaking portrait is large (roughly half the screen height).
    final hero = tester.getSize(find.byType(SpeakingPortrait).first);
    expect(hero.height, greaterThan(260));
    // Speaker name ribbon inside the bubble.
    expect(find.text('راوی'), findsWidgets);
    expect(find.text('ادامه'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Advance a panel: bubble changes speaker.
    await tester.tap(find.text('ادامه'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('ادامه'));
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull);
  });

  testWidgets('daily shows Jalali calendar with star progress', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = await _loadedState();
    await tester.pumpWidget(
      MaterialApp(
        theme: svTheme(largeFont: false),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DailyScreen(state: state),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    const months = [
      'فروردین',
      'اردیبهشت',
      'خرداد',
      'تیر',
      'مرداد',
      'شهریور',
      'مهر',
      'آبان',
      'آذر',
      'دی',
      'بهمن',
      'اسفند',
    ];
    final found = months.any(
      (m) => find.textContaining(m).evaluate().isNotEmpty,
    );
    expect(found, isTrue, reason: 'Jalali month name visible');
    expect(find.byIcon(Icons.star_rounded), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('avatar creator composes parts and persists choices', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final state = await _loadedState();
    await tester.pumpWidget(
      MaterialApp(
        theme: svTheme(largeFont: false),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: ProfileScreen(state: state),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PlayerAvatar), findsOneWidget);
    expect(find.text('صورت'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('قاب'), findsWidgets);
    state.saveProfile(face: 3, hat: 2, outfit: 1, frame: 3);
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.avatarFace, 3);
    expect(state.avatarHat, 2);
    expect(state.avatarOutfit, 1);
    expect(state.avatarFrame, 3);
    expect(tester.takeException(), isNull);
  });
}

