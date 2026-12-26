import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/quit/quit_logic.dart';

void main() {
  group('streaks', () {
    final start = DateTime(2026, 11, 1, 10);
    final now = DateTime(2026, 11, 11, 10);

    test('current streak grows from start with no slips', () {
      final streak = currentStreak(start, const [], now);
      expect(streak.inDays, 10);
      expect(streak.inHours, 240);
    });

    test('a slip resets the current streak to the slip time', () {
      final slip = DateTime(2026, 11, 9, 18);
      final streak = currentStreak(start, [slip], now);
      expect(streak.inDays, 1);
      // Nov 9 18:00 → Nov 11 10:00 is 40 hours (not 16: the
      // earlier expectation forgot a full day).
      expect(streak.inHours, 40);
    });

    test('only the most recent slip matters', () {
      final slips = [
        DateTime(2026, 11, 3, 9),
        DateTime(2026, 11, 9, 18),
      ];
      expect(currentStreak(start, slips, now).inHours, 40);
    });

    test('slip before start is ignored', () {
      final slip = DateTime(2026, 10, 30, 9);
      expect(currentStreak(start, [slip], now).inDays, 10);
    });

    test('best streak keeps the longest segment after a slip', () {
      // 8 days clean, slip, then 2 days: best is 8 days.
      final slip = DateTime(2026, 11, 9, 10);
      expect(bestStreak(start, [slip], now).inDays, 8);
    });

    test('best streak with no slips equals the current streak', () {
      expect(bestStreak(start, const [], now).inDays, 10);
    });

    test('streak is zero when now is before start', () {
      expect(
        currentStreak(start, const [], DateTime(2026, 10, 31)).inSeconds,
        0,
      );
    });
  });

  group('money and time saved', () {
    test('fractional days count proportionally', () {
      // 36 hours = 1.5 days × 100,000 Toman = 150,000.
      final streak = const Duration(hours: 36);
      expect(moneySaved(streak, 100000), 150000);
    });

    test('zero cost means zero money and hidden section', () {
      expect(moneySaved(const Duration(days: 30), 0), 0);
      expect(moneySaved(const Duration(days: 30), -5), 0);
    });

    test('time saved scales with daily minutes', () {
      // 2 days × 90 minutes = 180 minutes.
      expect(timeSavedMinutes(const Duration(days: 2), 90), 180);
    });

    test('zero minutes per day means zero time saved', () {
      expect(timeSavedMinutes(const Duration(days: 30), 0), 0);
    });
  });

  group('milestones', () {
    test('next milestone after 30 hours is 3 days', () {
      final next = nextMilestone(const Duration(hours: 30));
      expect(next?.label, '۳ روز');
    });

    test('no next milestone after 2 years', () {
      expect(nextMilestone(const Duration(days: 800)), isNull);
      expect(milestoneProgress(const Duration(days: 800)), 1.0);
    });

    test('reached milestones carry their reached time', () {
      final start = DateTime(2026, 11, 1, 10);
      final now = DateTime(2026, 11, 11, 10);
      final streak = currentStreak(start, const [], now);
      final reached = reachedMilestones(streak, start, now);
      expect(reached.map((r) => r.milestone.label), [
        '۱ ساعت',
        '۶ ساعت',
        '۱۲ ساعت',
        '۱ روز',
        '۳ روز',
        '۷ روز',
      ]);
      expect(reached.last.reachedAt, DateTime(2026, 11, 8, 10));
    });

    test('milestone progress is 0 at the start of a band', () {
      // Exactly 24h: next is 3 days, progress 0.
      expect(milestoneProgress(const Duration(hours: 24)), 0.0);
    });

    test('milestone progress is halfway at 48h', () {
      // Band 24h..72h, at 48h = 0.5.
      expect(milestoneProgress(const Duration(hours: 48)), 0.5);
    });
  });

  group('formatting', () {
    test('full streak text includes days, hours, minutes, seconds', () {
      final s = const Duration(days: 25, hours: 4, minutes: 12, seconds: 33);
      expect(
        formatStreakFull(s),
        '۲۵ روز، ۴ ساعت، ۱۲ دقیقه، ۳۳ ثانیه',
      );
    });

    test('short streak prefers days, then hours, then minutes', () {
      expect(formatStreakShort(const Duration(days: 25)), '۲۵ روز');
      expect(formatStreakShort(const Duration(hours: 5)), '۵ ساعت');
      expect(formatStreakShort(const Duration(minutes: 40)), '۴۰ دقیقه');
    });

    test('toman formatting groups thousands with ٬', () {
      expect(formatTomanFa(1250000), '۱٬۲۵۰٬۰۰۰ تومان');
      expect(formatTomanFa(0), '۰ تومان');
    });

    test('saved time formats hours and minutes', () {
      expect(formatSavedTimeFa(1341), '۲۲ ساعت، ۲۱ دقیقه');
      expect(formatSavedTimeFa(45), '۴۵ دقیقه');
      expect(formatSavedTimeFa(120), '۲ ساعت');
    });
  });

  group('trigger analysis', () {
    SlipInput slip({
      required DateTime at,
      String? trigger,
      int? mood,
    }) =>
        SlipInput(happenedAt: at, trigger: trigger, moodBefore: mood);

    test('fewer than 3 slips means not enough data', () {
      final slips = [
        slip(at: DateTime(2026, 11, 2, 23), trigger: 'استرس'),
        slip(at: DateTime(2026, 11, 4, 1), trigger: 'تنهایی'),
      ];
      expect(analyzeTriggers(slips), isNull);
    });

    test('top trigger, night slips and average mood', () {
      final slips = [
        slip(
          at: DateTime(2026, 11, 2, 23, 30),
          trigger: 'استرس',
          mood: 2,
        ),
        slip(
          at: DateTime(2026, 11, 4, 14),
          trigger: 'استرس',
          mood: 3,
        ),
        slip(
          at: DateTime(2026, 11, 6, 1),
          trigger: 'شب/بی‌خوابی',
          mood: 1,
        ),
        slip(
          at: DateTime(2026, 11, 8, 10),
          trigger: 'بی‌حوصلگی',
          mood: 4,
        ),
      ];
      final summary = analyzeTriggers(slips)!;
      expect(summary.slipCount, 4);
      expect(summary.topTrigger, 'استرس');
      expect(summary.topTriggerCount, 2);
      expect(summary.nightSlips, 2);
      expect(summary.averageMood, 2.5);
      expect(summary.byTrigger['استرس'], 2);
    });

    test('no trigger recorded means no top trigger', () {
      final slips = [
        slip(at: DateTime(2026, 11, 2, 10)),
        slip(at: DateTime(2026, 11, 4, 10)),
        slip(at: DateTime(2026, 11, 6, 10)),
      ];
      final summary = analyzeTriggers(slips)!;
      expect(summary.topTrigger, isNull);
      expect(summary.averageMood, isNull);
    });
  });

  group('screen-time totals', () {
    test('totals add up across days', () {
      final logs = [
        ScreenLogInput(
          dayEpochValue: dayEpoch(DateTime(2026, 11, 10)),
          phoneMinutes: 300,
          socialMinutes: 120,
          opens: 40,
        ),
        ScreenLogInput(
          dayEpochValue: dayEpoch(DateTime(2026, 11, 11)),
          phoneMinutes: 240,
          socialMinutes: 90,
          opens: 30,
        ),
      ];
      final totals = screenTotals(logs);
      expect(totals.phoneMinutes, 540);
      expect(totals.socialMinutes, 210);
      expect(totals.opens, 70);
      expect(totals.days, 2);
    });

    test('empty logs give honest zeros', () {
      final totals = screenTotals(const []);
      expect(totals.phoneMinutes, 0);
      expect(totals.days, 0);
    });

    test('over-cap days count only social minutes above the cap', () {
      final logs = [
        ScreenLogInput(
          dayEpochValue: 1,
          phoneMinutes: 100,
          socialMinutes: 90,
          opens: 10,
        ),
        ScreenLogInput(
          dayEpochValue: 2,
          phoneMinutes: 100,
          socialMinutes: 60,
          opens: 10,
        ),
        ScreenLogInput(
          dayEpochValue: 3,
          phoneMinutes: 100,
          socialMinutes: 61,
          opens: 10,
        ),
      ];
      expect(overCapDays(logs, 60), 2);
      expect(overCapDays(logs, 0), 0);
    });
  });

  group('PIN hashing', () {
    test('a correct PIN verifies, a wrong one does not', () {
      final salt = generatePinSalt();
      final hash = hashPin('1234', salt);
      expect(verifyPin('1234', salt, hash), isTrue);
      expect(verifyPin('4321', salt, hash), isFalse);
      expect(verifyPin('1234', generatePinSalt(), hash), isFalse);
    });

    test('hashing is deterministic for the same salt', () {
      expect(hashPin('0000', 'abc'), hashPin('0000', 'abc'));
    });

    test('empty inputs never verify', () {
      expect(verifyPin('', 'salt', 'hash'), isFalse);
      expect(verifyPin('1234', '', 'hash'), isFalse);
      expect(verifyPin('1234', 'salt', ''), isFalse);
    });

    test('PIN validity is exactly 4 digits', () {
      expect(isValidPin('1234'), isTrue);
      expect(isValidPin('123'), isFalse);
      expect(isValidPin('12345'), isFalse);
      expect(isValidPin('12a4'), isFalse);
      expect(isValidPin('۱۲۳۴'), isFalse);
    });
  });
}
