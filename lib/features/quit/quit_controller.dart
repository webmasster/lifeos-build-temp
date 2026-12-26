import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/quit/quit_logic.dart';
import '../../core/quit/replacement_catalog.dart';
import '../../data/database/app_database.dart';
import '../habits/habit_repository.dart';
import '../habits/habits_controller.dart';
import 'quit_repository.dart';
import 'replacement_linker.dart';

/// Which section of the quit tab is shown: 0 = quits,
/// 1 = screen time, 2 = statistics (trigger analysis).
final selectedQuitSectionProvider = StateProvider<int>((ref) => 0);

final quitRepositoryProvider = Provider<QuitRepository>((ref) {
  return QuitRepository(ref.watch(appDatabaseProvider));
});

/// Everything the quit tab renders, from real data only.
class QuitState {
  const QuitState({
    required this.stats,
    required this.discreet,
    required this.hasPin,
    required this.unlocked,
    required this.lockRemaining,
    required this.triggerSummaries,
    required this.screenTotals,
  });

  /// Stats per quit habit (in creation order).
  final List<QuitStats> stats;

  /// Discreet mode (ON by default): neutral names, money/time
  /// hidden in lists.
  final bool discreet;

  /// True when a PIN is set for the module.
  final bool hasPin;

  /// True when the module is unlocked for this app session
  /// (always true when no PIN is set).
  final bool unlocked;

  /// Remaining PIN lockout, or null when not locked.
  final Duration? lockRemaining;

  /// Trigger-pattern summaries by quit id (only when ≥3 slips).
  final Map<String, TriggerSummary> triggerSummaries;

  /// Last-7-day screen totals by quit id (screen type only).
  final Map<
    String,
    ({int phoneMinutes, int socialMinutes, int opens, int days})
  >
  screenTotals;

  int get quitCount => stats.length;

  /// Neutral dashboard line: never a habit name.
  String get dashboardLine {
    if (stats.isEmpty) return '';
    return '$quitCount عادت در حال ترک';
  }

  int get longestStreakDays {
    if (stats.isEmpty) return 0;
    return stats.map((s) => s.current.inDays).fold(0, (a, b) => a > b ? a : b);
  }
}

/// Loads quit data; seeds the starter templates once.
/// The PIN lock is in-memory only: the module re-locks on restart.
class QuitController extends StateNotifier<AsyncValue<QuitState>> {
  QuitController(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Ref _ref;
  bool _unlocked = false;

  Future<void> refresh() async {
    try {
      final repo = _ref.read(quitRepositoryProvider);
      await repo.ensureQuitTemplates();
      final now = DateTime.now();
      final stats = await repo.allStats(now);
      final discreet = await repo.isDiscreet();
      final hasPin = await repo.hasPin();
      final lockRemaining = await repo.pinLockRemaining();
      final summaries = <String, TriggerSummary>{};
      final totals =
          <
            String,
            ({int phoneMinutes, int socialMinutes, int opens, int days})
          >{};
      for (final s in stats) {
        final summary = await repo.triggerSummary(s.quit.id);
        if (summary != null) summaries[s.quit.id] = summary;
        if (s.quit.type == QuitType.screen) {
          totals[s.quit.id] = await repo.screenTotalsLast7(s.quit.id, now);
        }
      }
      state = AsyncValue.data(
        QuitState(
          stats: stats,
          discreet: discreet,
          hasPin: hasPin,
          unlocked: !hasPin || _unlocked,
          lockRemaining: lockRemaining,
          triggerSummaries: summaries,
          screenTotals: totals,
        ),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<QuitHabit> createQuit({
    required String title,
    required QuitType type,
    DateTime? startAt,
    double costPerDay = 0,
    int minutesPerDay = 0,
    int dailyCapMinutes = 0,
    String reasons = '',
    String? replacementHabitId,
    String? replacementPathId,
  }) async {
    final quit = await _ref
        .read(quitRepositoryProvider)
        .createQuit(
          title: title,
          type: type,
          startAt: startAt,
          costPerDay: costPerDay,
          minutesPerDay: minutesPerDay,
          dailyCapMinutes: dailyCapMinutes,
          reasons: reasons,
          replacementHabitId: replacementHabitId,
          replacementPathId: replacementPathId,
        );
    await refresh();
    return quit;
  }

  Future<void> updateQuit(QuitHabit quit) async {
    await _ref.read(quitRepositoryProvider).updateQuit(quit);
    await refresh();
  }

  ReplacementLinker get _linker => ReplacementLinker(
    quitRepository: _ref.read(quitRepositoryProvider),
    habitRepository: _ref.read(habitRepositoryProvider),
  );

  /// Links a replacement good habit to a quit (or unlinks when
  /// [choice] is null). Catalog/custom choices create a REAL
  /// positive habit first; unlinking never deletes the habit.
  /// Returns the linked habit, or null when unlinked.
  Future<HabitItem?> setReplacement({
    required String quitId,
    ReplacementChoice? choice,
  }) async {
    final habit = await _linker.link(quitId: quitId, choice: choice);
    await _ref.read(habitsControllerProvider.notifier).refresh();
    await refresh();
    return habit;
  }

  /// Creates a quit and links a replacement good habit to it in
  /// one step (used by the editor for new quits).
  Future<QuitHabit> createQuitWithReplacement({
    required String title,
    required QuitType type,
    DateTime? startAt,
    double costPerDay = 0,
    int minutesPerDay = 0,
    int dailyCapMinutes = 0,
    String reasons = '',
    String? replacementPathId,
    ReplacementChoice? replacement,
  }) async {
    final quit = await createQuit(
      title: title,
      type: type,
      startAt: startAt,
      costPerDay: costPerDay,
      minutesPerDay: minutesPerDay,
      dailyCapMinutes: dailyCapMinutes,
      reasons: reasons,
      replacementPathId: replacementPathId,
    );
    if (replacement != null) {
      await setReplacement(quitId: quit.id, choice: replacement);
      final updated = await _ref.read(quitRepositoryProvider).getQuit(quit.id);
      return updated ?? quit;
    }
    return quit;
  }

  /// Checks in the replacement good habit for today (quick
  /// check-in from the quit detail / urge page). The quit itself
  /// is untouched — only the good habit's streak grows.
  Future<void> checkInReplacement(String habitId) async {
    await _ref.read(habitRepositoryProvider).checkIn(habitId);
    await _ref.read(habitsControllerProvider.notifier).refresh();
  }

  /// Deletes a quit and returns the snapshot Undo needs
  /// (its events/screen logs are hard-deleted with it).
  Future<QuitDeleteSnapshot> deleteQuit(String id) async {
    final repo = _ref.read(quitRepositoryProvider);
    final snapshot = await repo.snapshotQuitDelete(id);
    await repo.deleteQuit(id);
    await refresh();
    return snapshot;
  }

  /// Undo for [deleteQuit]: quit + rewards + exact
  /// events/screen logs back.
  Future<void> restoreQuit(QuitDeleteSnapshot snapshot) async {
    await _ref.read(quitRepositoryProvider).restoreQuit(snapshot);
    await refresh();
  }

  Future<void> recordSlip({
    required String quitId,
    DateTime? happenedAt,
    String? trigger,
    String? triggerNote,
    int? moodBefore,
    String? lesson,
    double? moneySpent,
    int? minutesSpent,
  }) async {
    await _ref
        .read(quitRepositoryProvider)
        .recordEvent(
          quitId: quitId,
          kind: 'slip',
          happenedAt: happenedAt,
          trigger: trigger,
          triggerNote: triggerNote,
          moodBefore: moodBefore,
          lesson: lesson,
          moneySpent: moneySpent,
          minutesSpent: minutesSpent,
        );
    await refresh();
  }

  /// Records a resisted urge — a win, not a slip.
  Future<void> recordUrge({required String quitId}) async {
    await _ref
        .read(quitRepositoryProvider)
        .recordEvent(quitId: quitId, kind: 'urge');
    await refresh();
  }

  Future<void> addReward({
    required String quitId,
    required String title,
    required double cost,
  }) async {
    await _ref
        .read(quitRepositoryProvider)
        .addReward(quitId: quitId, title: title, cost: cost);
    await refresh();
  }

  Future<void> purchaseReward(String rewardId) async {
    await _ref.read(quitRepositoryProvider).purchaseReward(rewardId);
    await refresh();
  }

  Future<void> deleteReward(String rewardId) async {
    await _ref.read(quitRepositoryProvider).deleteReward(rewardId);
    await refresh();
  }

  /// Undo for [deleteReward].
  Future<void> restoreReward(String rewardId) async {
    await _ref.read(quitRepositoryProvider).restoreReward(rewardId);
    await refresh();
  }

  Future<void> logScreen({
    required String quitId,
    required DateTime day,
    required int phoneMinutes,
    required int socialMinutes,
    required int opens,
  }) async {
    await _ref
        .read(quitRepositoryProvider)
        .logScreen(
          quitId: quitId,
          day: day,
          phoneMinutes: phoneMinutes,
          socialMinutes: socialMinutes,
          opens: opens,
        );
    await refresh();
  }

  Future<void> setDiscreet(bool discreet) async {
    await _ref.read(quitRepositoryProvider).setDiscreet(discreet);
    await refresh();
  }

  Future<void> setPin(String pin) async {
    await _ref.read(quitRepositoryProvider).setPin(pin);
    _unlocked = true;
    await refresh();
  }

  Future<void> clearPin() async {
    await _ref.read(quitRepositoryProvider).clearPin();
    _unlocked = false;
    await refresh();
  }

  /// Tries the PIN. On success the module unlocks for this session.
  Future<bool> unlock(String pin) async {
    final ok = await _ref.read(quitRepositoryProvider).verifyPinAttempt(pin);
    if (ok) _unlocked = true;
    await refresh();
    return ok;
  }

  /// Deletes ALL quit data (hard delete, two-step confirmed in UI).
  Future<void> deleteAllQuitData() async {
    await _ref.read(quitRepositoryProvider).deleteAllQuitData();
    _unlocked = false;
    await refresh();
  }
}

final quitControllerProvider =
    StateNotifierProvider<QuitController, AsyncValue<QuitState>>(
      (ref) => QuitController(ref),
    );
