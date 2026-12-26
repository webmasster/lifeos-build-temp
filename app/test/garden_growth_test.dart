import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/features/garden_growth/garden_xp.dart';
import 'package:personal_life_os/features/garden_growth/reserve_drops.dart';

/// Reserve drops «قطره ذخیره», garden level and badges.
/// All rules are pure derivations from real records — these tests
/// pin the exact earn/spend/cap/grace behaviour and the XP table.
void main() {
  final now = DateTime(2026, 12, 12, 10);
  final today = dayEpoch(now);

  /// Day epochs at [offsets] from today (0 = today, -1 = yesterday).
  Set<int> days(List<int> offsets) => offsets.map((o) => today + o).toSet();

  /// [count] consecutive watering days ending at [endOffset].
  Set<int> run(int count, {int endOffset = 0}) =>
      days([for (var i = 0; i < count; i++) endOffset - i]);

  ReserveDropState resolve(
    Set<int> checked, {
    int targetPerWeek = 7,
    DateTime? at,
  }) => resolveReserveDrops(
    checkedDays: checked,
    targetPerWeek: targetPerWeek,
    now: at ?? now,
  );

  group('reserve drops — earning', () {
    test('7 cumulative watering days earn exactly 1 drop', () {
      final state = resolve(run(7));
      expect(state.cumulativeWateringDays, 7);
      expect(state.balance, 1);
      expect(state.earnedTotal, 1);
      expect(state.spentTotal, 0);
      expect(state.forgivingStreak, 7);
      expect(state.wateringDaysToNextDrop, 7);
    });

    test('6 watering days earn nothing yet, 1 to go', () {
      final state = resolve(run(6));
      expect(state.balance, 0);
      expect(state.earnedTotal, 0);
      expect(state.wateringDaysToNextDrop, 1);
    });

    test('cumulative count never decreases after a long absence', () {
      final checked = run(7, endOffset: -40);
      final state = resolve(checked);
      expect(state.cumulativeWateringDays, 7);
      expect(state.chainAlive, isFalse);
      expect(state.forgivingStreak, 0);
    });

    test('future check-ins mint no drops (clock skew)', () {
      expect(resolve(days([5])).cumulativeWateringDays, 0);
      final state = resolve(days([0, 7, 14]));
      expect(state.cumulativeWateringDays, 1);
      expect(state.balance, 0);
    });

    test('empty history is the empty state', () {
      final state = resolve(<int>{});
      expect(state.balance, 0);
      expect(state.forgivingStreak, 0);
      expect(state.wateringDaysToNextDrop, wateringDaysPerDrop);
    });
  });

  group('reserve drops — grace interaction', () {
    test('missed days inside the grace spend nothing, break nothing', () {
      // Watered 7 days ending 3 days ago; missed 2 days (grace=2
      // for a daily habit), today not watered yet: gap is exactly
      // grace+1 today, so use yesterday as "now" for the pure
      // grace case and today for the protection case below.
      final checked = run(7, endOffset: -3);
      final yesterday = resolve(
        checked,
        at: now.subtract(const Duration(days: 1)),
      );
      expect(yesterday.balance, 1);
      expect(yesterday.spentTotal, 0);
      expect(yesterday.forgivingStreak, 7);
      expect(yesterday.chainAlive, isTrue);
    });

    test('a drop protects the would-be thirsty day', () {
      final checked = run(7, endOffset: -3);
      final state = resolve(checked);
      expect(state.protectsToday(now: now), isTrue);
      expect(state.balance, 0);
      expect(state.spentTotal, 1);
      // The protected day counts in the forgiving streak.
      expect(state.forgivingStreak, 8);
      expect(state.chainAlive, isTrue);
    });

    test('watering today keeps the drop (provisional spend)', () {
      final checked = {...run(7, endOffset: -3), today};
      final state = resolve(checked);
      expect(state.protectedDays, isEmpty);
      expect(state.balance, 1);
      expect(state.spentTotal, 0);
      expect(state.forgivingStreak, 8);
      expect(state.cumulativeWateringDays, 8);
    });

    test('grace days neither break nor inflate the streak', () {
      // Watered 2 days ago and today: one grace day between.
      expect(resolve(days([-2, 0])).forgivingStreak, 2);
      // Watered 3 days ago and today: today was the would-be
      // thirsty day, but watering it keeps the chain.
      expect(resolve(days([-3, 0])).forgivingStreak, 2);
    });

    test('without a drop the chain ends on the thirsty day', () {
      // One watering 10 days ago, no drop earned.
      final state = resolve(days([-10]));
      expect(state.chainAlive, isFalse);
      expect(state.forgivingStreak, 0);
      expect(state.balance, 0);
      expect(state.spentTotal, 0);
      // Watering again starts a fresh, welcome chain.
      final back = resolve(days([-10, 0]));
      expect(back.forgivingStreak, 1);
      expect(back.cumulativeWateringDays, 2);
    });

    test('target 3/week: grace 4, drop protects day 5', () {
      expect(thirstyGraceDays(3), 4);
      // 7 waterings every 3 days, last one 5 days ago.
      final checked = days([-23, -20, -17, -14, -11, -8, -5]);
      final state = resolve(checked, targetPerWeek: 3);
      expect(state.earnedTotal, 1);
      expect(state.protectsToday(now: now), isTrue);
      expect(state.balance, 0);
      expect(state.forgivingStreak, 8);
    });

    test('target 1/week: grace 8 keeps the chain a full week', () {
      expect(thirstyGraceDays(1), 8);
      expect(resolve(days([-8]), targetPerWeek: 1).chainAlive, isTrue);
      expect(resolve(days([-8]), targetPerWeek: 1).forgivingStreak, 1);
      expect(resolve(days([-9]), targetPerWeek: 1).chainAlive, isFalse);
    });

    test('daily grace matches the plant rule', () {
      expect(thirstyGraceDays(7), 2);
      expect(thirstyGraceDays(0), 2); // clamped to daily
    });
  });

  group('reserve drops — cap and pending credits', () {
    test('balance caps at 3, overflow waits as pending', () {
      final state = resolve(run(28));
      expect(state.earnedTotal, 4);
      expect(state.balance, reserveDropCap);
      expect(state.pendingCredits, 1);
      expect(state.spentTotal, 0);
    });

    test('pending credit refills the reserve after a spend', () {
      // 28 waterings ending 3 days ago, today would be thirsty.
      final state = resolve(run(28, endOffset: -3));
      expect(state.spentTotal, 1);
      expect(state.pendingCredits, 0);
      expect(state.balance, reserveDropCap);
      expect(state.forgivingStreak, 29);
    });

    test('long absence spends each drop once, never negative', () {
      // 14 waterings (2 drops) ending 60 days ago.
      final state = resolve(run(14, endOffset: -60));
      expect(state.earnedTotal, 2);
      expect(state.spentTotal, 2);
      expect(state.protectedDays, hasLength(2));
      expect(state.balance, 0);
      expect(state.chainAlive, isFalse);
    });

    test('invariants hold across deterministic patterns', () {
      final patterns = <Set<int>>[
        run(50),
        run(50, endOffset: -30),
        days([for (var i = 0; i < 200; i += 3) -i]),
        days([for (var i = 0; i < 200; i += 5) -i]),
        days([-100, -90, -3, -2, 0]),
        run(21, endOffset: -9),
      ];
      for (final target in [1, 2, 3, 5, 7]) {
        for (final pattern in patterns) {
          final state = resolve(pattern, targetPerWeek: target);
          expect(state.balance, inInclusiveRange(0, reserveDropCap));
          expect(state.pendingCredits, greaterThanOrEqualTo(0));
          expect(
            state.earnedTotal,
            state.balance + state.pendingCredits + state.spentTotal,
          );
          expect(state.spentTotal, state.protectedDays.length);
          expect(
            state.earnedTotal,
            state.cumulativeWateringDays ~/ wateringDaysPerDrop,
          );
        }
      }
    });
  });

  group('garden XP', () {
    test('XP table: task 10, watering 10, focus minute 1, review 5', () {
      const stats = GardenGrowthStats(
        completedTasks: 3,
        wateringDays: 10,
        focusMinutes: 45,
        learningReviews: 4,
      );
      expect(stats.totalXp, 30 + 100 + 45 + 20);
    });

    test('empty stats are 0 XP at level دانه', () {
      const stats = GardenGrowthStats();
      expect(stats.totalXp, 0);
      final level = resolveGardenLevel(stats.totalXp);
      expect(level.current.name, 'دانه');
      expect(level.current.level, 1);
      expect(level.xpForNextLevel, 100);
      expect(level.progress, 0);
    });

    test('no negative XP, ever', () {
      final level = resolveGardenLevel(-500);
      expect(level.totalXp, 0);
      expect(level.current.level, 1);
    });
  });

  group('garden levels', () {
    test('thresholds are exact at every boundary', () {
      for (var i = 0; i < gardenLevels.length; i++) {
        final at = resolveGardenLevel(gardenLevels[i].xpThreshold);
        expect(at.current.level, gardenLevels[i].level);
        expect(at.xpIntoLevel, 0);
        if (i > 0) {
          final below = resolveGardenLevel(gardenLevels[i].xpThreshold - 1);
          expect(below.current.level, gardenLevels[i - 1].level);
          expect(below.xpForNextLevel, 1);
        }
      }
    });

    test('stage names run دانه to جنگل کهن', () {
      expect(gardenLevels.map((l) => l.name).toList(), [
        'دانه',
        'جوانه',
        'نهال',
        'درختچه',
        'باغچه',
        'باغ',
        'باغ پرگل',
        'جنگل',
        'جنگل کهن',
      ]);
    });

    test('progress and XP-to-next inside a level', () {
      final level = resolveGardenLevel(195);
      expect(level.current.name, 'جوانه');
      expect(level.next?.name, 'نهال');
      expect(level.xpIntoLevel, 95);
      expect(level.xpForNextLevel, 105);
      expect(level.progress, closeTo(95 / 200, 0.001));
    });

    test('top level: progress full, XP keeps counting', () {
      final level = resolveGardenLevel(99999);
      expect(level.current.name, 'جنگل کهن');
      expect(level.next, isNull);
      expect(level.progress, 1.0);
      expect(level.xpForNextLevel, 0);
      expect(level.totalXp, 99999);
    });
  });

  group('garden badges', () {
    GardenBadge badge(List<GardenBadge> badges, String id) =>
        badges.firstWhere((b) => b.id == id);

    test('nothing earned with no real activity', () {
      final badges = resolveGardenBadges(const GardenGrowthStats());
      expect(badges, hasLength(9));
      expect(badges.every((b) => !b.earned), isTrue);
      expect(badges.every((b) => b.current == 0), isTrue);
    });

    test('first seed: planting or first watering earns it', () {
      expect(
        badge(
          resolveGardenBadges(const GardenGrowthStats(habitCount: 1)),
          GardenBadgeId.firstSeed,
        ).earned,
        isTrue,
      );
      expect(
        badge(
          resolveGardenBadges(const GardenGrowthStats(wateringDays: 1)),
          GardenBadgeId.firstSeed,
        ).earned,
        isTrue,
      );
    });

    test('watering badges at 7/30/100 with locked progress', () {
      final badges = resolveGardenBadges(
        const GardenGrowthStats(wateringDays: 45),
      );
      expect(badge(badges, GardenBadgeId.watering7).earned, isTrue);
      final month = badge(badges, GardenBadgeId.watering30);
      expect(month.earned, isTrue);
      expect(month.current, 30); // capped for display
      final hundred = badge(badges, GardenBadgeId.watering100);
      expect(hundred.earned, isFalse);
      expect(hundred.current, 45);
      expect(hundred.progress, closeTo(0.45, 0.001));
    });

    test('focus badges: first session and 10 hours', () {
      final badges = resolveGardenBadges(
        const GardenGrowthStats(focusSessions: 3, focusMinutes: 599),
      );
      expect(badge(badges, GardenBadgeId.focusFirst).earned, isTrue);
      final tenHours = badge(badges, GardenBadgeId.focus10h);
      expect(tenHours.earned, isFalse);
      expect(tenHours.current, 599);
      expect(
        badge(
          resolveGardenBadges(
            const GardenGrowthStats(focusSessions: 9, focusMinutes: 600),
          ),
          GardenBadgeId.focus10h,
        ).earned,
        isTrue,
      );
    });

    test('quit badges use the best clean stretch, 7 and 30', () {
      final badges = resolveGardenBadges(
        const GardenGrowthStats(bestQuitCleanDays: 7),
      );
      expect(badge(badges, GardenBadgeId.quit7).earned, isTrue);
      final month = badge(badges, GardenBadgeId.quit30);
      expect(month.earned, isFalse);
      expect(month.current, 7);
      expect(month.progress, closeTo(7 / 30, 0.001));
    });

    test('learning badge needs a 7-day streak', () {
      expect(
        badge(
          resolveGardenBadges(
            const GardenGrowthStats(longestLearningStreakDays: 6),
          ),
          GardenBadgeId.learning7,
        ).earned,
        isFalse,
      );
      expect(
        badge(
          resolveGardenBadges(
            const GardenGrowthStats(longestLearningStreakDays: 12),
          ),
          GardenBadgeId.learning7,
        ).earned,
        isTrue,
      );
    });

    test('a full garden earns every badge', () {
      final badges = resolveGardenBadges(
        const GardenGrowthStats(
          completedTasks: 50,
          habitCount: 3,
          wateringDays: 120,
          focusSessions: 40,
          focusMinutes: 900,
          learningReviews: 80,
          longestLearningStreakDays: 9,
          bestQuitCleanDays: 45,
        ),
      );
      expect(badges.every((b) => b.earned), isTrue);
    });
  });

  group('longestConsecutiveDays', () {
    test('empty and single', () {
      expect(longestConsecutiveDays(<int>{}), 0);
      expect(longestConsecutiveDays({10}), 1);
    });

    test('longest run wins, gaps reset', () {
      expect(longestConsecutiveDays({1, 2, 3, 7, 8, 20}), 3);
      expect(longestConsecutiveDays({5, 4, 3, 2, 1}), 5);
    });
  });
}
