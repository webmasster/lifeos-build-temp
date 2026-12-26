import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safar_vazheha/art.dart';
import 'package:safar_vazheha/comedy.dart';
import 'package:safar_vazheha/services/audio.dart';
import 'package:safar_vazheha/state.dart';

void main() {
  test('cat sprites and original audio assets exist', () {
    for (final asset in [
      SvArt.catSit,
      SvArt.catWave,
      SvArt.catSleep,
      SvArt.catStretch,
      SvArt.catPortrait,
    ]) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
    for (final track in SvAudio.tracks) {
      expect(File('assets/${track.asset}').existsSync(), isTrue,
          reason: track.asset);
    }
    for (final name in [
      'tile', 'swipe', 'correct', 'wrong', 'coin', 'chest', 'star',
      'unlock', 'button', 'bubble', 'win', 'meow', 'camel',
    ]) {
      expect(File('assets/audio/sfx/$name.ogg').existsSync(), isTrue,
          reason: name);
    }
  });

  test('comedy duo has catchphrases and alternating banter', () {
    expect(SvComedy.catName, 'پنجه‌طلا');
    expect(SvComedy.banter.length, greaterThanOrEqualTo(12));
    expect(SvComedy.banter.first.$1, isTrue);
    expect(SvComedy.banter[1].$1, isFalse);
    expect(SvComedy.wrongTeasing, isNotEmpty);
    expect(SvComedy.winLines, isNotEmpty);
  });

  test('audio settings persist in game state', () async {
    SharedPreferences.setMockInitialValues({});
    final state = GameState();
    await state.load();
    expect(state.musicTrack, 0);
    state.setMusicTrack(2);
    state.setMusicVolume(0.4);
    state.setSfxOn(false);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final reloaded = GameState();
    await reloaded.load();
    expect(reloaded.musicTrack, 2);
    expect(reloaded.musicVolume, closeTo(0.4, 0.001));
    expect(reloaded.sfxOn, isFalse);
  });

  testWidgets('cat-camel banter card renders and advances on tap',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CatCamelBanter()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('پنجه‌طلا'), findsWidgets);
    expect(find.text(SvComedy.banter.first.$2), findsOneWidget);
    await tester.tap(find.byType(CatCamelBanter));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(SvComedy.banter[1].$2), findsOneWidget);
    // Flush the audio timeout timer in fake-async test time.
    await tester.pump(const Duration(seconds: 3));
  });
}
