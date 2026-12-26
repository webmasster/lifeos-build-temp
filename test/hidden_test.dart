import 'package:flutter_test/flutter_test.dart';
import 'package:safar_vazheha/data/dictionary.dart';
import 'package:safar_vazheha/data/hidden.dart';
import 'package:safar_vazheha/data/levels.dart';
import 'package:safar_vazheha/game_logic.dart';
import 'package:safar_vazheha/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('hidden content data', () {
    test('one secret word per chapter, constructible, not a target', () {
      expect(kSecrets.length, kChapters.length);
      for (final s in kSecrets) {
        final chapter = kChapters[s.chapterIndex];
        expect(
          s.levelIndex,
          inInclusiveRange(chapter.startLevel, chapter.endLevel - 1),
        );
        final level = kLevels[s.levelIndex];
        expect(
          isConstructible(s.word, level.letters),
          isTrue,
          reason: '${s.word} in level ${s.levelIndex}',
        );
        expect(level.targets.contains(s.word), isFalse);
        expect(normalizeFa(s.word), s.word);
      }
    });

    test('one hidden level per chapter, fully valid', () {
      expect(kHiddenLevels.length, kChapters.length);
      final dict = kDictionary.map(normalizeFa).toSet();
      for (final level in kHiddenLevels) {
        expect(level.targets.toSet().length, level.targets.length);
        for (final w in [...level.targets, ...level.extras]) {
          expect(isConstructible(w, level.letters), isTrue, reason: w);
          expect(dict.contains(normalizeFa(w)), isTrue, reason: w);
        }
        expect(level.extras.any(level.targets.contains), isFalse);
      }
    });

    test(
      'treasury extras exist across the game and never duplicate targets',
      () {
        var total = 0;
        for (final level in kLevels) {
          total += level.extras.length;
          expect(level.extras.any(level.targets.contains), isFalse);
        }
        expect(total, greaterThan(100));
      },
    );
  });

  group('hidden content state', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('extra word pays once only, persists across reload', () async {
      final state = GameState();
      await state.load();
      final before = state.coins;
      expect(state.recordExtraWord(0, 'ارم'), kExtraWordCoins);
      expect(state.recordExtraWord(0, 'ارم'), 0);
      // + bronze «اولین گنج» achievement reward (30).
      expect(state.coins, before + kExtraWordCoins + 30);
      expect(state.extrasFoundIn(0), 1);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      final reloaded = GameState();
      await reloaded.load();
      expect(reloaded.extrasFoundIn(0), 1);
      expect(reloaded.recordExtraWord(0, 'ارم'), 0);
    });

    test('secret word pays once, unlocks hidden level, persists', () async {
      final state = GameState();
      await state.load();
      expect(state.hiddenUnlocked(0), isFalse);
      expect(state.isUnlocked(state.hiddenLevelIndex(0)), isFalse);
      final before = state.coins;
      expect(state.recordSecretWord(0), kSecretWordCoins);
      expect(state.recordSecretWord(0), 0);
      // + silver «رازگشا» achievement reward (60).
      expect(state.coins, before + kSecretWordCoins + 60);
      expect(state.hiddenUnlocked(0), isTrue);
      expect(state.isUnlocked(state.hiddenLevelIndex(0)), isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      final reloaded = GameState();
      await reloaded.load();
      expect(reloaded.hiddenUnlocked(0), isTrue);
      expect(reloaded.recordSecretWord(0), 0);
    });

    test(
      'hidden level first completion pays more, replay cannot farm',
      () async {
        final state = GameState();
        await state.load();
        state.recordSecretWord(0);
        final hidden = state.hiddenLevelIndex(0);
        expect(state.completeLevel(hidden, 3), kHiddenLevelBaseCoins + 60);
        expect(state.completeLevel(hidden, 3), 0);
        expect(state.hiddenDone(0), isTrue);
        // Hidden completion must not inflate main progress count.
        expect(state.completedLevels, 0);
      },
    );

    test('daily secret pays once per day', () async {
      final state = GameState();
      await state.load();
      final day = DateTime(2026, 12, 26);
      expect(state.claimDailySecret(day), kDailySecretCoins);
      expect(state.claimDailySecret(day), 0);
      expect(
        state.claimDailySecret(day.add(const Duration(days: 1))),
        kDailySecretCoins,
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final reloaded = GameState();
      await reloaded.load();
      expect(reloaded.claimDailySecret(day.add(const Duration(days: 1))), 0);
    });
  });
}
