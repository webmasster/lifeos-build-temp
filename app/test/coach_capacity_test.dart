import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/coach/capacity.dart';
import 'package:personal_life_os/core/coach/coach_models.dart';
import 'package:personal_life_os/core/coach/coach_thresholds.dart';

void main() {
  const defaults = CoachThresholds();

  group('daily capacity formula', () {
    test('wake 07:00 sleep 23:00 -> 16h waking, 90m meals, 20% buffer',
        () {
      // Waking 960m − 90m meals = 870m; 80% = 696m.
      expect(
        dailyCapacityMinutes(
          wakeTime: '07:00',
          sleepTime: '23:00',
          thresholds: defaults,
        ),
        696,
      );
    });

    test('buffer 0 keeps the full usable time', () {
      expect(
        dailyCapacityMinutes(
          wakeTime: '07:00',
          sleepTime: '23:00',
          thresholds: const CoachThresholds(
            overloadBufferPercent: 0,
          ),
        ),
        870,
      );
    });

    test('commute subtracts from usable time', () {
      expect(
        dailyCapacityMinutes(
          wakeTime: '07:00',
          sleepTime: '23:00',
          thresholds: const CoachThresholds(commuteMinutes: 60),
        ),
        648, // (960 − 90 − 60) * 0.8 = 648
      );
    });

    test('overnight sleep (wake 06:00, sleep 01:00) wraps past midnight',
        () {
      // Waking 19h = 1140m − 90 = 1050; 80% = 840.
      expect(
        dailyCapacityMinutes(
          wakeTime: '06:00',
          sleepTime: '01:00',
          thresholds: defaults,
        ),
        840,
      );
    });

    test('meals longer than waking time -> capacity 0, never negative',
        () {
      expect(
        dailyCapacityMinutes(
          wakeTime: '07:00',
          sleepTime: '08:00',
          thresholds: const CoachThresholds(mealsMinutes: 300),
        ),
        0,
      );
    });

    test('invalid time strings do not crash', () {
      expect(
        dailyCapacityMinutes(
          wakeTime: 'xx',
          sleepTime: 'yy',
          thresholds: defaults,
        ),
        0,
      );
    });
  });

  group('estimated load', () {
    CoachTaskInput task({int? minutes, bool done = false}) =>
        CoachTaskInput(
          dueDayEpoch: 0,
          completed: done,
          estimatedMinutes: minutes,
        );

    test('tasks without estimate count as the default (30m)', () {
      expect(
        estimatedLoadMinutes([task(), task()], defaults),
        60,
      );
    });

    test('explicit estimates are summed', () {
      expect(
        estimatedLoadMinutes(
          [task(minutes: 15), task(minutes: 90)],
          defaults,
        ),
        105,
      );
    });

    test('completed tasks do not count towards the load', () {
      expect(
        estimatedLoadMinutes(
          [task(minutes: 120), task(minutes: 60, done: true)],
          defaults,
        ),
        120,
      );
    });

    test('empty list -> 0', () {
      expect(estimatedLoadMinutes([], defaults), 0);
    });
  });

  group('threshold clamping', () {
    test('out-of-range values are clamped', () {
      const wild = CoachThresholds(
        overloadBufferPercent: 99,
        mealsMinutes: -5,
        overdueDays: 0,
        habitRiskDays: 100,
      );
      final clamped = wild.clamped();
      expect(clamped.overloadBufferPercent, 50);
      expect(clamped.mealsMinutes, 0);
      expect(clamped.overdueDays, 1);
      expect(clamped.habitRiskDays, 14);
    });
  });

  group('formatMinutesFa', () {
    test('minutes only, hours only, mixed', () {
      expect(formatMinutesFa(45), '۴۵ دقیقه');
      expect(formatMinutesFa(120), '۲ ساعت');
      expect(formatMinutesFa(90), '۱ ساعت و ۳۰ دقیقه');
      expect(formatMinutesFa(0), '۰ دقیقه');
    });
  });
}
