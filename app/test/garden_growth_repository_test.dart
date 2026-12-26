import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/garden_growth/garden_growth_repository.dart';

/// GardenGrowthRepository against a real in-memory database:
/// XP aggregates come from existing rows only, and the seen-badge
/// memory lives in the existing settings key-value table.
void main() {
  late AppDatabase db;
  late GardenGrowthRepository repo;
  final now = DateTime(2026, 12, 12, 10);
  final today = dayEpoch(now);
  final ms = now.millisecondsSinceEpoch;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = GardenGrowthRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insert(String sql) => db.customStatement(sql);

  test('empty garden: all aggregates zero, seen badges null', () async {
    final stats = await repo.loadStats(now: now);
    expect(stats.totalXp, 0);
    expect(stats.wateringDays, 0);
    expect(await repo.loadSeenBadgeIds(), isNull);
  });

  test('aggregates read real rows across modules', () async {
    // 2 done tasks, 1 open, 1 done-but-deleted.
    await insert(
      "INSERT INTO tasks (id, title, status, created_at, updated_at) "
      "VALUES ('t1', 'الف', 'done', $ms, $ms), "
      "('t2', 'ب', 'done', $ms, $ms), "
      "('t3', 'ج', 'open', $ms, $ms)",
    );
    await insert(
      "INSERT INTO tasks (id, title, status, created_at, updated_at, "
      "deleted_at) VALUES ('t4', 'د', 'done', $ms, $ms, $ms)",
    );
    // 1 habit, 3 watering days.
    await insert(
      "INSERT INTO habits (id, title, created_at, updated_at) "
      "VALUES ('h1', 'ورزش', $ms, $ms)",
    );
    for (var i = 0; i < 3; i++) {
      await insert(
        "INSERT INTO habit_logs (id, habit_id, day_epoch, created_at) "
        "VALUES ('hl$i', 'h1', ${today - i}, $ms)",
      );
    }
    // Focus: 25 complete + 10 partial count; break/running do not.
    await insert(
      "INSERT INTO focus_sessions (id, type, phase, started_at, "
      "planned_minutes, real_minutes, status, created_at) VALUES "
      "('f1', 'focus', 'focus', $ms, 25, 25, 'complete', $ms), "
      "('f2', 'flow', 'focus', $ms, 0, 10, 'partial', $ms), "
      "('f3', 'break', 'break', $ms, 5, 5, 'complete', $ms), "
      "('f4', 'focus', 'focus', $ms, 25, NULL, 'running', $ms)",
    );
    // Learning: 2 reviews + study days making a 4-day streak.
    await insert(
      "INSERT INTO learning_paths (id, title, created_at, updated_at) "
      "VALUES ('p1', 'زبان', $ms, $ms)",
    );
    await insert(
      "INSERT INTO path_steps (id, path_id, title, created_at, "
      "updated_at) VALUES ('s1', 'p1', 'درس', $ms, $ms)",
    );
    await insert(
      "INSERT INTO review_logs (id, step_id, day_epoch, created_at) "
      "VALUES ('r1', 's1', $today, $ms), "
      "('r2', 's1', ${today - 1}, $ms)",
    );
    await insert(
      "INSERT INTO study_logs (id, path_id, day_epoch, minutes, "
      "created_at) VALUES ('sl1', 'p1', ${today - 2}, 20, $ms), "
      "('sl2', 'p1', ${today - 3}, 20, $ms)",
    );
    // Quit: started 40 days ago, one slip 10 days ago, so the
    // best clean stretch is 30 days (not the current 10).
    final startMs = now
        .subtract(const Duration(days: 40))
        .millisecondsSinceEpoch;
    final slipMs = now
        .subtract(const Duration(days: 10))
        .millisecondsSinceEpoch;
    await insert(
      "INSERT INTO quit_habits (id, title, display_name, type, "
      "start_at, created_at, updated_at) VALUES "
      "('q1', 'سیگار', 'سیگار', 'substance', $startMs, $ms, $ms)",
    );
    await insert(
      "INSERT INTO quit_events (id, quit_id, kind, happened_at, "
      "created_at) VALUES ('e1', 'q1', 'slip', $slipMs, $ms)",
    );

    final stats = await repo.loadStats(now: now);
    expect(stats.completedTasks, 2);
    expect(stats.habitCount, 1);
    expect(stats.wateringDays, 3);
    expect(stats.focusSessions, 2);
    expect(stats.focusMinutes, 35);
    expect(stats.learningReviews, 2);
    expect(stats.longestLearningStreakDays, 4);
    expect(stats.bestQuitCleanDays, 30);
    // 2*10 + 3*10 + 35*1 + 2*5 = 95.
    expect(stats.totalXp, 95);
  });

  test('seen badges round-trip through the settings table', () async {
    await repo.saveSeenBadgeIds({'watering_7', 'first_seed'});
    expect(await repo.loadSeenBadgeIds(), {'first_seed', 'watering_7'});
    await repo.saveSeenBadgeIds({});
    expect(await repo.loadSeenBadgeIds(), isEmpty);
  });
}
