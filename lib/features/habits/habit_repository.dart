import 'package:drift/drift.dart';

import '../../core/context/coach_domain.dart';
import '../../core/logic/dates.dart';
import '../../data/database/app_database.dart';
import '../garden_growth/reserve_drops.dart';
import '../tasks/task_repository.dart' show newLocalId;

/// A habit. [targetPerWeek] is 1..7 (7 = every day).
class HabitItem {
  const HabitItem({
    required this.id,
    required this.title,
    this.targetPerWeek = 7,
    this.reminderMinutes,
    this.domain,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final int targetPerWeek;

  /// Minutes after local midnight to remind; null = no reminder.
  final int? reminderMinutes;

  /// Explicit domain (Super Core, Phase A — schema v8), or null
  /// when not classified yet. Never guessed from the title.
  final CoachDomain? domain;

  final DateTime createdAt;
  final DateTime updatedAt;

  HabitItem copyWith({
    String? title,
    int? targetPerWeek,
    int? reminderMinutes,
    bool clearReminderMinutes = false,
    CoachDomain? domain,
    bool clearDomain = false,
  }) {
    return HabitItem(
      id: id,
      title: title ?? this.title,
      targetPerWeek: targetPerWeek ?? this.targetPerWeek,
      reminderMinutes: clearReminderMinutes
          ? null
          : (reminderMinutes ?? this.reminderMinutes),
      domain: clearDomain ? null : (domain ?? this.domain),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// A habit with its live progress, computed from real check-ins.
class HabitProgress {
  const HabitProgress({
    required this.habit,
    required this.checkedDays,
    required this.todayDone,
    required this.streak,
    required this.weekDone,
    this.reserve = ReserveDropState.empty,
  });

  final HabitItem habit;

  /// Day epochs with a check-in.
  final Set<int> checkedDays;
  final bool todayDone;

  /// Forgiving streak: covered days (watered + reserve-drop
  /// protected) in the current chain. Missed days inside the
  /// thirsty grace do not break it — see reserve_drops.dart.
  final int streak;
  final int weekDone;

  /// Reserve drops «قطره ذخیره» derived from the check-in
  /// history: balance, protected days, cumulative watering days.
  final ReserveDropState reserve;

  /// Lifetime watering days («روزهای آبیاری»); never decreases
  /// when days are missed.
  int get cumulativeWateringDays => reserve.cumulativeWateringDays;

  /// Alias used by the UI: check-ins this week.
  int get completedThisWeek => weekDone;

  /// Weekly progress as a 0.0–1.0 fraction of the habit's target.
  double get weeklyFraction {
    final target = habit.targetPerWeek <= 0 ? 7 : habit.targetPerWeek;
    if (weekDone >= target) return 1.0;
    return weekDone / target;
  }
}

/// Everything [HabitRepository.deleteHabit] removes besides the
/// habit row itself: its check-in logs, which are hard-deleted
/// (habit_logs has no deleted_at column). Captured before the
/// delete so Undo can re-insert the exact rows — same ids, same
/// day epochs, same created_at timestamps.
class HabitDeleteSnapshot {
  const HabitDeleteSnapshot({required this.habitId, required this.logs});

  final String habitId;

  /// Raw habit_logs rows (id, habit_id, day_epoch, created_at).
  final List<Map<String, Object?>> logs;
}

HabitItem _habitFromRow(QueryRow row) {
  return HabitItem(
    id: row.read<String>('id'),
    title: row.read<String>('title'),
    targetPerWeek: row.read<int>('target_per_week'),
    reminderMinutes: row.readNullable<int>('reminder_minutes'),
    domain: CoachDomainData.fromStorage(row.readNullable<String>('domain')),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

/// Habit persistence: habits + one row per check-in day in
/// `habit_logs`. A habit can only be checked once per day — the
/// UNIQUE(habit_id, day_epoch) constraint enforces it.
class HabitRepository {
  HabitRepository(this._db);

  final AppDatabase _db;

  Future<List<HabitItem>> listHabits() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM habits WHERE deleted_at IS NULL '
          'ORDER BY created_at ASC',
        )
        .get();
    return rows.map(_habitFromRow).toList();
  }

  Future<HabitItem> createHabit({
    required String title,
    int targetPerWeek = 7,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('نام عادت نمی‌تواند خالی باشد.');
    }
    final now = DateTime.now();
    final habit = HabitItem(
      id: newLocalId(),
      title: trimmed,
      targetPerWeek: targetPerWeek.clamp(1, 7),
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO habits (id, title, created_at, updated_at, deleted_at, '
      'target_per_week, reminder_minutes) VALUES (?, ?, ?, ?, NULL, ?, NULL)',
      variables: [
        Variable.withString(habit.id),
        Variable.withString(habit.title),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(habit.targetPerWeek),
      ],
    );
    return habit;
  }

  Future<void> updateHabit(HabitItem habit) async {
    final trimmed = habit.title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('نام عادت نمی‌تواند خالی باشد.');
    }
    await _db.customUpdate(
      'UPDATE habits SET title = ?, target_per_week = ?, '
      'reminder_minutes = ?, updated_at = ? '
      'WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(trimmed),
        Variable.withInt(habit.targetPerWeek.clamp(1, 7)),
        Variable(habit.reminderMinutes),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(habit.id),
      ],
    );
  }

  /// Captures the check-in logs [deleteHabit] is about to
  /// hard-delete, for Undo. Call before deleting.
  Future<HabitDeleteSnapshot> snapshotHabitDelete(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM habit_logs WHERE habit_id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    return HabitDeleteSnapshot(
      habitId: id,
      logs: rows.map((r) => Map<String, Object?>.from(r.data)).toList(),
    );
  }

  Future<void> deleteHabit(String id) async {
    await _db.customUpdate(
      'UPDATE habits SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
    await _db.customUpdate(
      'DELETE FROM habit_logs WHERE habit_id = ?',
      variables: [Variable.withString(id)],
    );
  }

  /// Undo for [deleteHabit]: un-soft-deletes the habit row and
  /// re-inserts the snapshotted check-in logs exactly as they
  /// were, in one transaction.
  Future<void> restoreHabit(HabitDeleteSnapshot snapshot) async {
    await _db.transaction(() async {
      await _db.customUpdate(
        'UPDATE habits SET deleted_at = NULL WHERE id = ?',
        variables: [Variable.withString(snapshot.habitId)],
      );
      for (final log in snapshot.logs) {
        await _db.customInsert(
          'INSERT OR IGNORE INTO habit_logs '
          '(id, habit_id, day_epoch, created_at) VALUES (?, ?, ?, ?)',
          variables: [
            Variable.withString(log['id']! as String),
            Variable.withString(log['habit_id']! as String),
            Variable.withInt(log['day_epoch']! as int),
            Variable.withInt(log['created_at']! as int),
          ],
        );
      }
    });
  }

  /// Check in [habitId] for the given day (defaults to today).
  /// Idempotent: checking twice does not create a second row.
  Future<void> checkIn(String habitId, {DateTime? day}) async {
    final epoch = dayEpoch(day ?? DateTime.now());
    await _db.customInsert(
      'INSERT OR IGNORE INTO habit_logs (id, habit_id, day_epoch, '
      'created_at) VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString('${habitId}_$epoch'),
        Variable.withString(habitId),
        Variable.withInt(epoch),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
      ],
    );
  }

  Future<void> uncheck(String habitId, {DateTime? day}) async {
    final epoch = dayEpoch(day ?? DateTime.now());
    await _db.customUpdate(
      'DELETE FROM habit_logs WHERE habit_id = ? AND day_epoch = ?',
      variables: [Variable.withString(habitId), Variable.withInt(epoch)],
    );
  }

  Future<bool> isChecked(String habitId, {DateTime? day}) async {
    final epoch = dayEpoch(day ?? DateTime.now());
    final rows = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM habit_logs '
          'WHERE habit_id = ? AND day_epoch = ?',
          variables: [Variable.withString(habitId), Variable.withInt(epoch)],
        )
        .getSingle();
    return rows.read<int>('c') > 0;
  }

  /// All checked day epochs for one habit.
  Future<Set<int>> checkedDays(String habitId) async {
    final rows = await _db
        .customSelect(
          'SELECT day_epoch FROM habit_logs WHERE habit_id = ?',
          variables: [Variable.withString(habitId)],
        )
        .get();
    return rows.map((r) => r.read<int>('day_epoch')).toSet();
  }
}
