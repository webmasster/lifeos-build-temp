import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import 'goal_repository.dart';

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository(ref.watch(appDatabaseProvider));
});

/// Holds the live goal list with real progress. Every mutation
/// reloads from the database.
class GoalsController extends StateNotifier<AsyncValue<List<GoalProgress>>> {
  GoalsController(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Ref _ref;

  GoalRepository get _repo => _ref.read(goalRepositoryProvider);

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      state = AsyncValue.data(await _repo.listWithProgress());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<GoalItem> createGoal({
    required String title,
    DateTime? targetDate,
  }) async {
    final goal = await _repo.createGoal(title: title, targetDate: targetDate);
    await refresh();
    return goal;
  }

  Future<void> updateGoal(GoalItem goal) async {
    await _repo.updateGoal(goal);
    await refresh();
  }

  Future<void> deleteGoal(String id) async {
    await _repo.deleteGoal(id);
    await refresh();
  }

  /// Undo for [deleteGoal].
  Future<void> restoreGoal(String id) async {
    await _repo.restoreGoal(id);
    await refresh();
  }
}

final goalsControllerProvider =
    StateNotifierProvider<GoalsController, AsyncValue<List<GoalProgress>>>(
      (ref) => GoalsController(ref),
    );
