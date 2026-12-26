import 'package:drift/drift.dart';

import '../../core/logic/dates.dart';
import '../../core/quit/quit_logic.dart' as quit_logic;
import '../../data/database/app_database.dart';
import 'garden_xp.dart';

/// Settings key holding the badge ids whose celebration has
/// already been shown (comma-separated). This is the only state
/// the level/badge feature persists, and it lives in the existing
/// key-value `settings` table — no schema change, no migration.
/// XP, levels and earned badges themselves are always derived
/// from real rows (see garden_xp.dart).
const String seenBadgesSettingsKey = 'garden_growth_seen_badges_v1';

/// Reads the real aggregates behind XP/badges and remembers
/// which badge celebrations have been shown.
class GardenGrowthRepository {
  GardenGrowthRepository(this._db);

  final AppDatabase _db;

  Future<int> _count(String sql) async {
    final row = await _db.customSelect(sql).getSingle();
    return row.read<int>('c');
  }

  /// Lifetime aggregates from existing tables only. The queries
  /// are independent, so they run together.
  Future<GardenGrowthStats> loadStats({DateTime? now}) async {
    final moment = now ?? DateTime.now();
    final results = await Future.wait<Object>([
      _count(
        "SELECT COUNT(*) AS c FROM tasks "
        "WHERE status = 'done' AND deleted_at IS NULL",
      ),
      _count('SELECT COUNT(*) AS c FROM habits WHERE deleted_at IS NULL'),
      // habit_logs rows are hard-deleted with their habit, so a
      // plain count is the lifetime watering-day total.
      _count('SELECT COUNT(*) AS c FROM habit_logs'),
      _count(
        "SELECT COUNT(*) AS c FROM focus_sessions "
        "WHERE type IN ('focus', 'flow') "
        "AND status IN ('complete', 'partial') AND deleted_at IS NULL",
      ),
      _count(
        "SELECT COALESCE(SUM(real_minutes), 0) AS c FROM focus_sessions "
        "WHERE type IN ('focus', 'flow') "
        "AND status IN ('complete', 'partial') AND deleted_at IS NULL",
      ),
      _count(
        'SELECT COUNT(*) AS c FROM review_logs r '
        'JOIN path_steps s ON s.id = r.step_id '
        'JOIN learning_paths p ON p.id = s.path_id '
        'WHERE s.deleted_at IS NULL AND p.deleted_at IS NULL',
      ),
      _learningActivityDays(),
      _bestQuitCleanDays(moment),
      _bestHabitStreakDays(),
      _count(
        'SELECT COUNT(*) AS c FROM path_steps s '
        'JOIN learning_paths p ON p.id = s.path_id '
        'WHERE s.completed_at IS NOT NULL '
        'AND s.deleted_at IS NULL AND p.deleted_at IS NULL',
      ),
      _count(
        'SELECT COALESCE(SUM(sl.minutes), 0) AS c FROM study_logs sl '
        'JOIN learning_paths p ON p.id = sl.path_id '
        'WHERE p.deleted_at IS NULL',
      ),
      _activeDays(),
    ]);
    return GardenGrowthStats(
      completedTasks: results[0] as int,
      habitCount: results[1] as int,
      wateringDays: results[2] as int,
      focusSessions: results[3] as int,
      focusMinutes: results[4] as int,
      learningReviews: results[5] as int,
      longestLearningStreakDays: longestConsecutiveDays(results[6] as Set<int>),
      bestQuitCleanDays: results[7] as int,
      bestHabitStreakDays: results[8] as int,
      learningStepsDone: results[9] as int,
      studyMinutes: results[10] as int,
      activeDays: results[11] as int,
    );
  }

  /// Longest consecutive watering run of any single habit, ever.
  Future<int> _bestHabitStreakDays() async {
    final rows = await _db
        .customSelect('SELECT habit_id, day_epoch FROM habit_logs')
        .get();
    final byHabit = <String, Set<int>>{};
    for (final row in rows) {
      byHabit
          .putIfAbsent(row.read<String>('habit_id'), () => {})
          .add(row.read<int>('day_epoch'));
    }
    var best = 0;
    for (final days in byHabit.values) {
      final run = longestConsecutiveDays(days);
      if (run > best) best = run;
    }
    return best;
  }

  /// Distinct day epochs with any real activity: watering,
  /// learning (study/review), a completed task or a finished
  /// focus session. Timestamp columns are converted with the
  /// same [dayEpoch] the rest of the app uses.
  Future<int> _activeDays() async {
    final days = <int>{};
    final epochRows = await _db
        .customSelect(
          'SELECT day_epoch FROM habit_logs '
          'UNION SELECT day_epoch FROM study_logs '
          'UNION SELECT day_epoch FROM review_logs',
        )
        .get();
    days.addAll(epochRows.map((r) => r.read<int>('day_epoch')));
    final stampRows = await _db
        .customSelect(
          "SELECT completed_at AS ts FROM tasks "
          "WHERE status = 'done' AND deleted_at IS NULL "
          'AND completed_at IS NOT NULL '
          'UNION ALL '
          'SELECT COALESCE(ended_at, started_at) AS ts '
          'FROM focus_sessions '
          "WHERE type IN ('focus', 'flow') "
          "AND status IN ('complete', 'partial') "
          'AND deleted_at IS NULL',
        )
        .get();
    for (final row in stampRows) {
      days.add(
        dayEpoch(DateTime.fromMillisecondsSinceEpoch(row.read<int>('ts'))),
      );
    }
    return days.length;
  }

  /// Distinct learning-activity day epochs: study logs plus
  /// review days on live paths/steps.
  Future<Set<int>> _learningActivityDays() async {
    final rows = await _db
        .customSelect(
          'SELECT day_epoch FROM study_logs sl '
          'JOIN learning_paths p ON p.id = sl.path_id '
          'WHERE p.deleted_at IS NULL '
          'UNION '
          'SELECT r.day_epoch FROM review_logs r '
          'JOIN path_steps s ON s.id = r.step_id '
          'JOIN learning_paths p ON p.id = s.path_id '
          'WHERE s.deleted_at IS NULL AND p.deleted_at IS NULL',
        )
        .get();
    return rows.map((r) => r.read<int>('day_epoch')).toSet();
  }

  /// Longest clean stretch (whole days) of any live quit habit,
  /// ever — best segment between start/slips/now, reusing the
  /// quit module's own rule so badges agree with the quit page.
  Future<int> _bestQuitCleanDays(DateTime now) async {
    final quits = await _db
        .customSelect(
          'SELECT id, start_at FROM quit_habits '
          'WHERE deleted_at IS NULL',
        )
        .get();
    if (quits.isEmpty) return 0;
    final slips = await _db
        .customSelect(
          "SELECT quit_id, happened_at FROM quit_events "
          "WHERE kind = 'slip'",
        )
        .get();
    final slipsByQuit = <String, List<DateTime>>{};
    for (final row in slips) {
      slipsByQuit
          .putIfAbsent(row.read<String>('quit_id'), () => [])
          .add(
            DateTime.fromMillisecondsSinceEpoch(row.read<int>('happened_at')),
          );
    }
    var best = 0;
    for (final quit in quits) {
      final startAt = DateTime.fromMillisecondsSinceEpoch(
        quit.read<int>('start_at'),
      );
      final days = quit_logic
          .bestStreak(
            startAt,
            slipsByQuit[quit.read<String>('id')] ?? const [],
            now,
          )
          .inDays;
      if (days > best) best = days;
    }
    return best;
  }

  /// Badge ids whose celebration has already been shown.
  /// Null means the key was never written (first visit ever) —
  /// the UI celebrates at most one badge then, instead of an
  /// avalanche for a garden that already has history.
  Future<Set<String>?> loadSeenBadgeIds() async {
    final rows = await _db
        .customSelect(
          'SELECT value FROM settings WHERE key = ?',
          variables: [Variable.withString(seenBadgesSettingsKey)],
        )
        .get();
    if (rows.isEmpty) return null;
    final value = rows.first.read<String>('value');
    if (value.isEmpty) return <String>{};
    return value.split(',').where((id) => id.isNotEmpty).toSet();
  }

  /// Records [ids] as celebrated so each badge celebrates once.
  Future<void> saveSeenBadgeIds(Set<String> ids) async {
    await _db.customInsert(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      variables: [
        Variable.withString(seenBadgesSettingsKey),
        Variable.withString((ids.toList()..sort()).join(',')),
      ],
    );
  }
}
