import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/fitness/fitness_logic.dart';

void main() {
  group('estimateOneRepMax (Epley)', () {
    test('100kg x 10 = 133.33', () {
      expect(estimateOneRepMax(weightKg: 100, reps: 10), closeTo(133.33, 0.01));
    });

    test('1 rep returns the weight itself', () {
      expect(estimateOneRepMax(weightKg: 80, reps: 1), 80.0);
    });

    test('0 reps returns 0', () {
      expect(estimateOneRepMax(weightKg: 100, reps: 0), 0.0);
    });

    test('negative reps returns 0', () {
      expect(estimateOneRepMax(weightKg: 100, reps: -3), 0.0);
    });

    test('negative weight returns 0', () {
      expect(estimateOneRepMax(weightKg: -50, reps: 10), 0.0);
    });

    test('zero weight returns 0', () {
      expect(estimateOneRepMax(weightKg: 0, reps: 10), 0.0);
    });

    test('60kg x 5 = 70', () {
      expect(estimateOneRepMax(weightKg: 60, reps: 5), closeTo(70.0, 0.001));
    });
  });

  group('setVolume', () {
    test('weight x reps', () {
      expect(setVolume(weightKg: 100, reps: 10), 1000.0);
    });

    test('0 reps returns 0', () {
      expect(setVolume(weightKg: 100, reps: 0), 0.0);
    });

    test('negative weight returns 0', () {
      expect(setVolume(weightKg: -10, reps: 10), 0.0);
    });
  });

  group('sessionVolume', () {
    test('sums all set volumes', () {
      expect(
        sessionVolume([
          (weightKg: 100.0, reps: 10),
          (weightKg: 80.0, reps: 8),
          (weightKg: 60.0, reps: 12),
        ]),
        1000.0 + 640.0 + 720.0,
      );
    });

    test('empty list returns 0', () {
      expect(sessionVolume([]), 0.0);
    });

    test('single set', () {
      expect(
        sessionVolume([(weightKg: 50.0, reps: 5)]),
        250.0,
      );
    });
  });

  group('bestSet', () {
    test('empty list returns null', () {
      expect(bestSet([]), isNull);
    });

    test('picks max 1RM, not max weight', () {
      // 100kg x 1 -> 1RM 100; 80kg x 10 -> 1RM ~106.67 (wins despite less weight).
      final result = bestSet([
        (weightKg: 100.0, reps: 1),
        (weightKg: 80.0, reps: 10),
      ]);
      expect(result, (weightKg: 80.0, reps: 10));
    });

    test('single set returns that set', () {
      expect(
        bestSet([(weightKg: 70.0, reps: 8)]),
        (weightKg: 70.0, reps: 8),
      );
    });

    test('tie returns the first set', () {
      final result = bestSet([
        (weightKg: 60.0, reps: 6),
        (weightKg: 60.0, reps: 6),
        (weightKg: 50.0, reps: 5),
      ]);
      expect(result, (weightKg: 60.0, reps: 6));
    });
  });

  group('isNewPr', () {
    test('no previous best -> true', () {
      expect(isNewPr(newOneRm: 100, previousBestOneRm: null), isTrue);
    });

    test('greater than previous -> true', () {
      expect(isNewPr(newOneRm: 120, previousBestOneRm: 100), isTrue);
    });

    test('equal to previous -> false', () {
      expect(isNewPr(newOneRm: 100, previousBestOneRm: 100), isFalse);
    });

    test('smaller than previous -> false', () {
      expect(isNewPr(newOneRm: 90, previousBestOneRm: 100), isFalse);
    });
  });

  group('defaultRestSeconds', () {
    test('compound -> 90', () {
      expect(defaultRestSeconds(isCompound: true), 90);
    });

    test('isolation -> 60', () {
      expect(defaultRestSeconds(isCompound: false), 60);
    });
  });

  group('repRangeLabel', () {
    test('range uses an en dash', () {
      expect(repRangeLabel(8, 12), '8–12');
    });

    test('single rep renders as just the number', () {
      expect(repRangeLabel(5, 5), '5');
    });
  });

  group('formatRestSeconds', () {
    test('0 -> 00:00', () {
      expect(formatRestSeconds(0), '00:00');
    });

    test('90 -> 01:30', () {
      expect(formatRestSeconds(90), '01:30');
    });

    test('65 -> 01:05', () {
      expect(formatRestSeconds(65), '01:05');
    });

    test('3600 -> 60:00', () {
      expect(formatRestSeconds(3600), '60:00');
    });

    test('59 -> 00:59', () {
      expect(formatRestSeconds(59), '00:59');
    });
  });

  group('filter label lists', () {
    test('muscles list has 12 entries starting with سینه', () {
      expect(fitnessMuscles.length, 12);
      expect(fitnessMuscles.first, 'سینه');
    });

    test('equipments list has 7 entries', () {
      expect(fitnessEquipments.length, 7);
    });

    test('levels list is مبتدی/متوسط/پیشرفته', () {
      expect(fitnessLevels, ['مبتدی', 'متوسط', 'پیشرفته']);
    });

    test('types list has 5 entries', () {
      expect(fitnessTypes.length, 5);
      expect(fitnessTypes.first, 'مرکب');
    });
  });
}
