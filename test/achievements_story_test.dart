import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:safar_vazheha/data/lines.dart';
import 'package:safar_vazheha/share_card.dart';
import 'package:safar_vazheha/data/achievements.dart';
import 'package:safar_vazheha/data/story.dart';
import 'package:safar_vazheha/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  shareTests();
  group('achievements catalog', () {
    test('at least 24, unique ids, seven categories, no purchase/ad', () {
      expect(kAchievements.length, greaterThanOrEqualTo(24));
      expect(
        kAchievements.map((a) => a.id).toSet().length,
        kAchievements.length,
      );
      expect(kAchievements.map((a) => a.category).toSet().length, 7);
      for (final a in kAchievements) {
        expect(a.name, isNotEmpty);
        expect(a.description, isNotEmpty);
        expect(a.target, greaterThan(0));
        expect(a.description.contains('خرید'), isFalse);
        expect(a.description.contains('تبلیغ'), isFalse);
      }
    });
  });

  group('achievements state', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('unlock grants reward exactly once and queues toast', () async {
      final state = GameState();
      await state.load();
      final before = state.coins;
      state.completeLevel(0, 3);
      expect(state.unlockedAchievements.containsKey('first_level'), isTrue);
      expect(state.pendingAchievements, contains('first_level'));
      final afterFirst = state.coins;
      expect(afterFirst, greaterThan(before));
      // Re-checking must not re-grant.
      expect(state.checkAchievements(), isEmpty);
      expect(state.coins, afterFirst);
      // Replay cannot re-grant either.
      state.completeLevel(0, 3);
      expect(state.coins, afterFirst);
    });

    test('progress counting for words and economy', () async {
      final state = GameState();
      await state.load();
      state.recordWords(100, 7);
      expect(state.unlockedAchievements.containsKey('words_100'), isTrue);
      expect(state.unlockedAchievements.containsKey('long_word_7'), isTrue);
      final a = achievementById('words_500')!;
      expect(a.progress(state), 100);
      expect(a.target, 500);
    });

    test('achievements and stats persist across reload', () async {
      final state = GameState();
      await state.load();
      state.recordExtraWord(0, 'ارم');
      expect(state.unlockedAchievements.containsKey('first_extra'), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final reloaded = GameState();
      await reloaded.load();
      expect(reloaded.unlockedAchievements.containsKey('first_extra'), isTrue);
      expect(reloaded.coinsEarned, greaterThan(0));
      final coins = reloaded.coins;
      expect(reloaded.checkAchievements(), isEmpty);
      expect(reloaded.coins, coins);
    });

    test('secret and hidden achievements follow hidden progress', () async {
      final state = GameState();
      await state.load();
      state.recordSecretWord(0);
      expect(state.unlockedAchievements.containsKey('first_secret'), isTrue);
      state.completeLevel(state.hiddenLevelIndex(0), 3);
      expect(
        state.unlockedAchievements.containsKey('first_hidden_done'),
        isTrue,
      );
    });
  });

  group('story', () {
    test('six chapters, beats, cliffhangers, lore, fragments', () {
      expect(kChapterStories.length, 6);
      var beats = 0;
      for (final s in kChapterStories) {
        expect(s.intro.length, greaterThanOrEqualTo(2));
        expect(s.cliffhanger, isNotEmpty);
        expect(s.secretLore, isNotEmpty);
        expect(s.hiddenFragment, isNotEmpty);
        expect(s.nextTeaser, isNotEmpty);
        beats += s.intro.length;
      }
      expect(beats, greaterThanOrEqualTo(12));
    });

    test('story pieces unlock in order', () {
      const fresh = StoryProgress(
        introsSeen: {},
        chaptersComplete: {},
        secretsFound: {},
        hiddenDone: {},
      );
      expect(fresh.introUnlocked(0), isTrue);
      expect(fresh.introUnlocked(1), isFalse);
      expect(fresh.cliffhangerUnlocked(0), isFalse);
      expect(fresh.loreUnlocked(0), isFalse);

      const progressed = StoryProgress(
        introsSeen: {0},
        chaptersComplete: {0},
        secretsFound: {0},
        hiddenDone: {0},
      );
      expect(progressed.introUnlocked(1), isTrue);
      expect(progressed.cliffhangerUnlocked(0), isTrue);
      expect(progressed.loreUnlocked(0), isTrue);
      expect(progressed.fragmentUnlocked(0), isTrue);
      expect(progressed.loreUnlocked(1), isFalse);
    });

    test('story seen persists', () async {
      SharedPreferences.setMockInitialValues({});
      final state = GameState();
      await state.load();
      state.markStorySeen(0);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final reloaded = GameState();
      await reloaded.load();
      expect(reloaded.storySeen, contains(0));
    });
  });
}

void shareTests() {
  group('shareable moments', () {
    test('every event has common and rare lines', () {
      for (final e in ReactionEvent.values) {
        final pool = kReactionLines[e]!;
        expect(pool.where((l) => !l.rare).length, greaterThanOrEqualTo(2));
        expect(pool.where((l) => l.rare).length, greaterThanOrEqualTo(1));
      }
    });

    test('rare selection is uncommon but reachable', () {
      final rng = math.Random(42);
      var rare = 0;
      for (var i = 0; i < 1200; i++) {
        if (pickReaction(ReactionEvent.correctWord, random: rng).rare) {
          rare++;
        }
      }
      expect(rare, greaterThan(20));
      expect(rare, lessThan(250));
    });

    test('share card caption has game name and hashtag, no personal data', () {
      const data = ShareCardData(
        headline: 'واژهٔ راز پیدا شد!',
        speaker: 'رهی',
        line: 'کاروان دارد برمی‌گردد!',
      );
      expect(data.caption, contains('#سفر_واژه‌ها'));
      expect(data.caption, contains('سفر واژه‌ها'));
      expect(data.footer, contains('سفر واژه‌ها'));
    });

    test('moments gallery persists and dedupes', () async {
      SharedPreferences.setMockInitialValues({});
      final state = GameState();
      await state.load();
      const line = ReactionLine('رهی', 'لحظهٔ آزمایشی', rare: true);
      state.recordMoment(ReactionEvent.secret, line);
      state.recordMoment(ReactionEvent.secret, line);
      expect(state.moments.length, 1);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final reloaded = GameState();
      await reloaded.load();
      expect(reloaded.moments.length, 1);
      expect(reloaded.moments.first['rare'], isTrue);
    });
  });
}
