import 'package:flutter_test/flutter_test.dart';
import 'package:safar_vazheha/data/dictionary.dart';
import 'package:safar_vazheha/data/levels.dart';
import 'package:safar_vazheha/game_logic.dart';

void main() {
  group('levels', () {
    test('has 100 levels', () {
      expect(kLevels.length, 100);
    });

    test('chapters cover all levels exactly once', () {
      var covered = 0;
      for (final c in kChapters) {
        expect(c.endLevel, greaterThan(c.startLevel));
        covered += c.levelCount;
      }
      expect(covered, kLevels.length);
      expect(kChapters.first.startLevel, 0);
      expect(kChapters.last.endLevel, kLevels.length);
    });

    test('every target and extra is constructible from level letters', () {
      for (var i = 0; i < kLevels.length; i++) {
        final level = kLevels[i];
        for (final w in [...level.targets, ...level.extras]) {
          expect(
            isConstructible(w, level.letters),
            isTrue,
            reason:
                'level ${i + 1}: "$w" not constructible from "${level.letters}"',
          );
        }
      }
    });

    test('no duplicate targets, targets are 3+ letters, sane counts', () {
      for (var i = 0; i < kLevels.length; i++) {
        final level = kLevels[i];
        expect(
          level.targets.toSet().length,
          level.targets.length,
          reason: 'level ${i + 1} duplicate target',
        );
        expect(
          level.targets.length,
          inInclusiveRange(3, 8),
          reason: 'level ${i + 1} target count',
        );
        expect(
          level.letters.length,
          inInclusiveRange(5, 8),
          reason: 'level ${i + 1} letter count',
        );
        for (final w in level.targets) {
          expect(
            normalizeFa(w).length,
            greaterThanOrEqualTo(3),
            reason: 'level ${i + 1} short target "$w"',
          );
          expect(
            level.extras.contains(w),
            isFalse,
            reason: 'level ${i + 1} target also in extras',
          );
        }
      }
    });

    test('all level words exist in the dictionary', () {
      final dict = kDictionary.map(normalizeFa).toSet();
      for (var i = 0; i < kLevels.length; i++) {
        for (final w in [...kLevels[i].targets, ...kLevels[i].extras]) {
          expect(
            dict.contains(normalizeFa(w)),
            isTrue,
            reason: 'level ${i + 1}: "$w" missing from dictionary',
          );
        }
      }
    });

    test('difficulty does not collapse: later chapters use longer letters', () {
      double avgLetters(ChapterData c) {
        final slice = kLevels.sublist(c.startLevel, c.endLevel);
        return slice.fold(0, (a, l) => a + l.letters.length) / slice.length;
      }

      expect(
        avgLetters(kChapters.last),
        greaterThan(avgLetters(kChapters.first)),
      );
    });
  });
}
