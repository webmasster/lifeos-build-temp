import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/l10n/app_locale.dart';
import '../../core/logic/dates.dart';
import '../habits/habits_controller.dart';
import 'challenge_models.dart';

/// Challenge persistence + join/leave orchestration.
///
/// Storage: SharedPreferences, no schema migration (same pattern
/// as the mood store). The habits themselves live in the real
/// database via [HabitRepository]; only the enrollment path
/// (program, habit id, start day, status) lives here. «Delete
/// local data» clears every pref, so enrollments are wiped with
/// everything else. Enrollments are NOT in the encrypted backup:
/// after a restore the habits return but a challenge path must be
/// rejoined (it reuses the restored habit by title match only if
/// the enrollment survived — it does not, so a fresh habit would
/// be created; documented for the coordinator).
///
/// Badge hook (badges are another workstream): every completion
/// is also persisted as a plain JSON list of program ids under
/// [challengeCompletionsPrefsKey], and exposed in-memory as
/// [ChallengeState.completedProgramIds] /
/// [completedChallengesProvider]. The badges system can read
/// either without depending on this file's enrollment shape.
const String challengePrefsKey = 'garden_challenges_v1';
const String challengeCompletionsPrefsKey = 'garden_challenge_completions_v1';

class ChallengeState {
  const ChallengeState({
    this.loaded = false,
    this.enrollments = const [],
    this.firstJoinedProgramId,
    this.completedProgramIds = const [],
  });

  final bool loaded;
  final List<ChallengeEnrollment> enrollments;

  /// The first program this user ever joined — their free one.
  final String? firstJoinedProgramId;

  /// Badge hook: programs completed at least once, in order.
  final List<String> completedProgramIds;

  ChallengeEnrollment? enrollmentFor(String programId) {
    for (final enrollment in enrollments) {
      if (enrollment.programId == programId) return enrollment;
    }
    return null;
  }

  ChallengeEnrollment? get activeEnrollment {
    for (final enrollment in enrollments) {
      if (enrollment.status == ChallengeStatus.active) return enrollment;
    }
    return null;
  }

  ChallengeState copyWith({
    bool? loaded,
    List<ChallengeEnrollment>? enrollments,
    String? firstJoinedProgramId,
    List<String>? completedProgramIds,
  }) {
    return ChallengeState(
      loaded: loaded ?? this.loaded,
      enrollments: enrollments ?? this.enrollments,
      firstJoinedProgramId: firstJoinedProgramId ?? this.firstJoinedProgramId,
      completedProgramIds: completedProgramIds ?? this.completedProgramIds,
    );
  }
}

enum ChallengeJoinResult {
  joined,

  /// Free user, not their first challenge: show the paywall.
  premiumRequired,

  /// Joining would create a habit past the free cap: show the
  /// existing habit-cap paywall moment. Nothing was created.
  habitCapReached,

  /// Already on this path (or another active challenge).
  alreadyActive,
}

class ChallengeController extends StateNotifier<ChallengeState> {
  ChallengeController(this._ref, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const ChallengeState()) {
    _ready = _load();
  }

  final Ref _ref;
  final DateTime Function() _clock;
  late final Future<void> _ready;

  /// Completes when the persisted state has loaded. Mutations
  /// await it internally; tests await it before asserting.
  Future<void> get ready => _ready;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(challengePrefsKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) {
          final enrollments = <ChallengeEnrollment>[];
          final rawEnrollments = decoded['enrollments'];
          if (rawEnrollments is List) {
            for (final item in rawEnrollments) {
              if (item is Map<String, Object?>) {
                final enrollment = ChallengeEnrollment.fromJson(item);
                if (enrollment != null) enrollments.add(enrollment);
              }
            }
          }
          final completed = <String>[];
          final rawCompleted = decoded['completedProgramIds'];
          if (rawCompleted is List) {
            completed.addAll(rawCompleted.whereType<String>());
          }
          final first = decoded['firstJoinedProgramId'];
          if (mounted) {
            state = ChallengeState(
              loaded: true,
              enrollments: enrollments,
              firstJoinedProgramId: first is String ? first : null,
              completedProgramIds: completed,
            );
            return;
          }
        }
      }
    } catch (_) {
      // Persistence unavailable/corrupt: start empty in-memory,
      // never throw into the UI (mood-store contract).
    }
    if (mounted) state = state.copyWith(loaded: true);
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        challengePrefsKey,
        jsonEncode({
          'enrollments': [for (final e in state.enrollments) e.toJson()],
          'firstJoinedProgramId': state.firstJoinedProgramId,
          'completedProgramIds': state.completedProgramIds,
        }),
      );
      // Badge hook: plain list, readable without this file.
      await prefs.setString(
        challengeCompletionsPrefsKey,
        jsonEncode(state.completedProgramIds),
      );
    } catch (_) {
      // Best-effort: in-memory state still drives this session.
    }
  }

  /// Joins [program]: creates a REAL habit via the habit
  /// repository (or reuses the previous run's habit when it still
  /// exists) and starts a fresh path today. Gates are checked
  /// BEFORE anything is created, so a blocked join leaves no
  /// orphan habit and no enrollment.
  Future<ChallengeJoinResult> join(
    ChallengeProgram program, {
    required bool isPremium,
  }) async {
    await _ready;
    // Several paths may run at once; only rejoining the SAME
    // active program is a no-op.
    if (state.enrollmentFor(program.id)?.status == ChallengeStatus.active) {
      return ChallengeJoinResult.alreadyActive;
    }
    if (!canJoinChallengeLibrary(
      programId: program.id,
      isPremium: isPremium,
      firstJoinedProgramId: state.firstJoinedProgramId,
    )) {
      return ChallengeJoinResult.premiumRequired;
    }

    final habitRepo = _ref.read(habitRepositoryProvider);
    final habits = await habitRepo.listHabits();
    final previous = state.enrollmentFor(program.id);
    final reusableHabitId =
        previous != null && habits.any((h) => h.id == previous.habitId)
        ? previous.habitId
        : null;
    if (joinBlockedByHabitCap(
      activeHabitCount: habits.length,
      isPremium: isPremium,
      reusingExistingHabit: reusableHabitId != null,
    )) {
      return ChallengeJoinResult.habitCapReached;
    }

    // Habit title in the current UI language; programHabit falls
    // back to the id for unknown programs, so keep the Persian
    // reference title in that case instead of storing the id.
    final localizedHabitTitle = _ref
        .read(appStringsProvider)
        .programHabit(program.id);
    final habitId =
        reusableHabitId ??
        (await habitRepo.createHabit(
          title: localizedHabitTitle == program.id
              ? program.habitTitle
              : localizedHabitTitle,
          targetPerWeek: program.targetPerWeek,
        )).id;
    final enrollment = ChallengeEnrollment(
      programId: program.id,
      habitId: habitId,
      startDayEpoch: dayEpoch(_clock()),
      status: ChallengeStatus.active,
    );
    state = state.copyWith(
      enrollments: [
        for (final e in state.enrollments)
          if (e.programId != program.id) e,
        enrollment,
      ],
      firstJoinedProgramId: state.firstJoinedProgramId ?? program.id,
    );
    await _persist();
    // The new plant shows in the garden immediately.
    await _ref.read(habitsControllerProvider.notifier).refresh();
    return ChallengeJoinResult.joined;
  }

  /// Leaves the active challenge with no penalty. The created
  /// habit REMAINS in the garden; the user can keep watering it
  /// or delete it like any habit.
  Future<void> leave(String programId) async {
    await _ready;
    state = state.copyWith(
      enrollments: [
        for (final e in state.enrollments)
          if (e.programId == programId && e.status == ChallengeStatus.active)
            e.copyWith(status: ChallengeStatus.left)
          else
            e,
      ],
    );
    await _persist();
  }

  /// Recomputes completion from the habit's real [checkedDays].
  /// Returns true exactly once — the call that crosses the finish
  /// line — so the page can celebrate. Also writes the badge
  /// hook ([challengeCompletionsPrefsKey]).
  Future<bool> syncCompletion(
    ChallengeProgram program, {
    required Set<int> checkedDays,
  }) async {
    await _ready;
    final enrollment = state.enrollmentFor(program.id);
    if (enrollment == null || enrollment.status != ChallengeStatus.active) {
      return false;
    }
    final progress = challengeProgress(
      program: program,
      enrollment: enrollment,
      checkedDays: checkedDays,
      todayEpoch: dayEpoch(_clock()),
    );
    if (!progress.isComplete) return false;
    state = state.copyWith(
      enrollments: [
        for (final e in state.enrollments)
          if (e.programId == program.id)
            e.copyWith(
              status: ChallengeStatus.completed,
              completedDayEpoch: dayEpoch(_clock()),
              celebrationSeen: false,
            )
          else
            e,
      ],
      completedProgramIds: state.completedProgramIds.contains(program.id)
          ? state.completedProgramIds
          : [...state.completedProgramIds, program.id],
    );
    await _persist();
    return true;
  }

  Future<void> markCelebrationSeen(String programId) async {
    await _ready;
    state = state.copyWith(
      enrollments: [
        for (final e in state.enrollments)
          if (e.programId == programId)
            e.copyWith(celebrationSeen: true)
          else
            e,
      ],
    );
    await _persist();
  }
}

final challengeControllerProvider =
    StateNotifierProvider<ChallengeController, ChallengeState>(
      (ref) => ChallengeController(ref),
    );

/// Badge hook for other workstreams: program ids completed at
/// least once. Backed by [challengeCompletionsPrefsKey] on disk.
final completedChallengesProvider = Provider<List<String>>((ref) {
  return ref.watch(challengeControllerProvider).completedProgramIds;
});
