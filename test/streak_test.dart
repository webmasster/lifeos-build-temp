import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/logic/habit_logic.dart';
import 'package:shamsi_date/shamsi_date.dart';

void main() {
  // Fixed "now": Wednesday 2026-11-11, 10:00.
  final now = DateTime(2026, 11, 11, 10);
  final today = dayEpoch(now);
  Set<int> days(List<int> offsets) =>
      offsets.map((o) => today + o).toSet();

  group('currentStreak', () {
    test('three consecutive days including today', () {
      expect(currentStreak(days([0, -1, -2]), now: now), 3);
    });

    test('today not checked yet: streak counts from yesterday', () {
      expect(currentStreak(days([-1, -2]), now: now), 2);
    });

    test('broken streak stops at the gap', () {
      // Today + two days ago, yesterday missing.
      expect(currentStreak(days([0, -2, -3]), now: now), 1);
    });

    test('empty check-ins: streak is 0', () {
      expect(currentStreak(<int>{}, now: now), 0);
    });

    test('only an old check-in: streak is 0', () {
      expect(currentStreak(days([-5]), now: now), 0);
    });

    test('long streak survives a same-week gap far back', () {
      expect(
        currentStreak(days([0, -1, -2, -3, -4, -5, -6]), now: now),
        7,
      );
    });
  });

  group('Jalali week', () {
    test('week starts on Saturday', () {
      final start = jalaliWeekStartEpoch(now: now);
      // 2026-11-11 is a Wednesday; the week started Saturday 2026-11-07.
      expect(dateFromDayEpoch(start), DateTime(2026, 11, 7));
      expect(Jalali.fromDateTime(dateFromDayEpoch(start)).weekDay, 1);
    });

    test('completionsThisWeek counts only this week', () {
      // Last Saturday + Sunday + today; last week's Friday excluded.
      final checked = days([-4, -3, 0, -7]);
      expect(completionsThisWeek(checked, now: now), 3);
    });
  });

  group('weeklyProgress', () {
    test('3 of 5 target = 0.6', () {
      final checked = days([-4, -3, 0]);
      expect(
        weeklyProgress(
          checkedDays: checked,
          targetPerWeek: 5,
          now: now,
        ),
        closeTo(0.6, 0.001),
      );
    });

    test('target met clamps at 1.0', () {
      final checked = days([-4, -3, -2, -1, 0]);
      expect(
        weeklyProgress(
          checkedDays: checked,
          targetPerWeek: 5,
          now: now,
        ),
        1.0,
      );
    });

    test('target 0 means every day (7)', () {
      final checked = days([0]);
      expect(
        weeklyProgress(
          checkedDays: checked,
          targetPerWeek: 0,
          now: now,
        ),
        closeTo(1 / 7, 0.001),
      );
    });
  });
}
