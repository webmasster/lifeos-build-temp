import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logic/dates.dart';
import '../../core/logic/habit_logic.dart';
import '../../data/database/app_database.dart';
import '../garden_growth/reserve_drops.dart';
import 'habit_repository.dart';

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository(ref.watch(appDatabaseProvider));
});

/// Holds habits with live progress (streak, today check-in, weekly
/// count), computed from real check-in rows.
class HabitsController extends StateNotifier<AsyncValue<List<HabitProgress>>> {
  HabitsController(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Ref _ref;

  HabitRepository get _repo => _ref.read(habitRepositoryProvider);

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final habits = await _repo.listHabits();
      final now = DateTime.now();
      final todayEpoch = dayEpoch(now);
      final progress = <HabitProgress>[];
      for (final habit in habits) {
        final days = await _repo.checkedDays(habit.id);
        final reserve = resolveReserveDrops(
          checkedDays: days,
          targetPerWeek: habit.targetPerWeek,
          now: now,
        );
        progress.add(
          HabitProgress(
            habit: habit,
            checkedDays: days,
            todayDone: days.contains(todayEpoch),
            // Forgiving streak (covered days in the chain), not
            // the fragile consecutive-day count.
            streak: reserve.forgivingStreak,
            weekDone: completionsThisWeek(days, now: now),
            reserve: reserve,
          ),
        );
      }
      state = AsyncValue.data(progress);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createHabit({
    required String title,
    int targetPerWeek = 7,
  }) async {
    await _repo.createHabit(title: title, targetPerWeek: targetPerWeek);
    await refresh();
  }

  Future<void> updateHabit(HabitItem habit) async {
    await _repo.updateHabit(habit);
    await refresh();
  }

  /// Deletes a habit and returns the snapshot Undo needs
  /// (its check-in logs are hard-deleted with it).
  Future<HabitDeleteSnapshot> deleteHabit(String id) async {
    final snapshot = await _repo.snapshotHabitDelete(id);
    await _repo.deleteHabit(id);
    await refresh();
    return snapshot;
  }

  /// Undo for [deleteHabit]: habit + exact check-in logs back.
  Future<void> restoreHabit(HabitDeleteSnapshot snapshot) async {
    await _repo.restoreHabit(snapshot);
    await refresh();
  }

  /// Toggles today's check-in for a habit.
  Future<void> toggleToday(HabitProgress progress) async {
    if (progress.todayDone) {
      await undoCheckInToday(progress);
    } else {
      await checkInToday(progress);
    }
  }

  /// Checks [progress]'s habit in for today — the garden's
  /// watering tap. Optimistic: the in-memory progress (checked
  /// days, streak, weekly count) updates immediately from the
  /// real day set, with no loading flash, so the plant can grow
  /// and the watering animation can play in place. The write
  /// itself is the same idempotent repository check-in; on
  /// failure the previous state is restored and the error is
  /// rethrown for the caller to surface.
  Future<void> checkInToday(HabitProgress progress) async {
    if (progress.todayDone) return;
    await _setToday(progress, done: true);
  }

  /// Undoes today's check-in (the garden snackbar's Undo, or
  /// tapping an already-watered plant). Same optimistic contract
  /// as [checkInToday].
  Future<void> undoCheckInToday(HabitProgress progress) async {
    if (!progress.todayDone) return;
    await _setToday(progress, done: false);
  }

  Future<void> _setToday(HabitProgress progress, {required bool done}) async {
    final snapshot = state.valueOrNull;
    if (snapshot != null) {
      final now = DateTime.now();
      final days = {...progress.checkedDays};
      if (done) {
        days.add(dayEpoch(now));
      } else {
        days.remove(dayEpoch(now));
      }
      final reserve = resolveReserveDrops(
        checkedDays: days,
        targetPerWeek: progress.habit.targetPerWeek,
        now: now,
      );
      final updated = HabitProgress(
        habit: progress.habit,
        checkedDays: days,
        todayDone: done,
        streak: reserve.forgivingStreak,
        weekDone: completionsThisWeek(days, now: now),
        reserve: reserve,
      );
      state = AsyncValue.data([
        for (final item in snapshot)
          if (item.habit.id == progress.habit.id) updated else item,
      ]);
    }
    try {
      if (done) {
        await _repo.checkIn(progress.habit.id);
      } else {
        await _repo.uncheck(progress.habit.id);
      }
    } catch (_) {
      if (snapshot != null) state = AsyncValue.data(snapshot);
      rethrow;
    }
    if (snapshot == null) await refresh();
  }
}

final habitsControllerProvider =
    StateNotifierProvider<HabitsController, AsyncValue<List<HabitProgress>>>(
      (ref) => HabitsController(ref),
    );
