import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fitness/seed_exercises.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import 'fitness_repository.dart';

/// Which section of the fitness tab is shown: 0 = today,
/// 1 = exercise library, 2 = routines, 3 = history.
final selectedFitnessSectionProvider = StateProvider<int>((ref) => 0);

/// Everything the fitness tab renders, from real data only.
class FitnessState {
  const FitnessState({
    required this.exerciseCount,
    required this.routines,
    required this.activeRoutine,
    required this.sessions,
    required this.records,
    required this.streak,
    required this.parqDone,
    required this.parqConsulted,
  });

  /// Number of exercises in the local database.
  final int exerciseCount;

  /// All routines (templates first, then user routines).
  final List<Routine> routines;

  /// The active routine, or null when none is active.
  final Routine? activeRoutine;

  /// Past sessions, newest first.
  final List<WorkoutSession> sessions;

  /// Personal records, newest first.
  final List<PersonalRecord> records;

  /// Consecutive training days.
  final int streak;

  /// PAR-Q screening answered.
  final bool parqDone;

  /// User confirmed they consulted a doctor after a yes answer —
  /// or answered "no" to every PAR-Q question (the PAR-Q sheet
  /// stores consulted=true for the all-no path, so this flag
  /// alone gates starting a program).
  final bool parqConsulted;

  /// True when the user may start a program: PAR-Q answered and
  /// (no yes answers, or doctor consulted).
  bool get mayStartProgram => parqDone && parqConsulted;
}

/// Loads fitness data; seeds the exercise database once.
class FitnessController extends StateNotifier<AsyncValue<FitnessState>> {
  FitnessController(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Ref _ref;

  Future<void> refresh() async {
    try {
      final repo = _ref.read(fitnessRepositoryProvider);
      await repo.ensureSeedExercises();
      final parq = await repo.parqStatus();
      state = AsyncValue.data(
        FitnessState(
          exerciseCount: await repo.exerciseCount(),
          routines: await repo.listRoutines(),
          activeRoutine: await repo.activeRoutine(),
          sessions: await repo.listSessions(),
          records: await repo.listPersonalRecords(),
          streak: await repo.workoutStreak(),
          parqDone: parq.done,
          parqConsulted: parq.consulted,
        ),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<List<Exercise>> searchExercises(String query) {
    return _ref.read(fitnessRepositoryProvider).searchExercises(query);
  }

  Future<List<Exercise>> listExercises({
    String? muscle,
    String? equipment,
    String? level,
    String? type,
  }) {
    return _ref
        .read(fitnessRepositoryProvider)
        .listExercises(
          muscle: muscle,
          equipment: equipment,
          level: level,
          type: type,
        );
  }

  Future<Routine> createRoutine({
    required String name,
    String description = '',
    String level = FfStored.levelBeginner,
    int daysPerWeek = 3,
    required Map<String, List<SeedRoutineItem>> sessions,
  }) async {
    final routine = await _ref
        .read(fitnessRepositoryProvider)
        .createRoutine(
          name: name,
          description: description,
          level: level,
          daysPerWeek: daysPerWeek,
          sessions: sessions,
        );
    await refresh();
    return routine;
  }

  Future<void> setActiveRoutine(String id) async {
    await _ref.read(fitnessRepositoryProvider).setActiveRoutine(id);
    await refresh();
  }

  Future<void> deleteRoutine(String id) async {
    await _ref.read(fitnessRepositoryProvider).deleteRoutine(id);
    await refresh();
  }

  /// Undo for [deleteRoutine].
  Future<void> restoreRoutine(String id) async {
    await _ref.read(fitnessRepositoryProvider).restoreRoutine(id);
    await refresh();
  }

  Future<String> startSession({
    String? routineId,
    required String routineName,
  }) {
    return _ref
        .read(fitnessRepositoryProvider)
        .startSession(routineId: routineId, routineName: routineName);
  }

  /// Logs one set; returns true when it set a new personal record.
  Future<bool> logSet({
    required String sessionId,
    required String exerciseId,
    required String exerciseName,
    required int setNumber,
    required double weightKg,
    required int reps,
    int? rpe,
    bool isWarmup = false,
  }) {
    return _ref
        .read(fitnessRepositoryProvider)
        .logSet(
          sessionId: sessionId,
          exerciseId: exerciseId,
          exerciseName: exerciseName,
          setNumber: setNumber,
          weightKg: weightKg,
          reps: reps,
          rpe: rpe,
          isWarmup: isWarmup,
        );
  }

  Future<WorkoutSession> finishSession(
    String id, {
    String? feedback,
    String? note,
  }) async {
    final session = await _ref
        .read(fitnessRepositoryProvider)
        .finishSession(id, feedback: feedback, note: note);
    await refresh();
    return session;
  }

  Future<void> deleteSession(String id) async {
    await _ref.read(fitnessRepositoryProvider).deleteSession(id);
    await refresh();
  }

  /// Undo for [deleteSession].
  Future<void> restoreSession(String id) async {
    await _ref.read(fitnessRepositoryProvider).restoreSession(id);
    await refresh();
  }

  Future<List<SessionSet>> lastSetsForExercise(String exerciseId) {
    return _ref.read(fitnessRepositoryProvider).lastSetsForExercise(exerciseId);
  }

  Future<double?> bestOneRm(String exerciseId) {
    return _ref.read(fitnessRepositoryProvider).bestOneRm(exerciseId);
  }

  Future<void> setParq({required bool done, required bool consulted}) async {
    await _ref
        .read(fitnessRepositoryProvider)
        .setParq(done: done, consulted: consulted);
    await refresh();
  }
}

final fitnessControllerProvider =
    StateNotifierProvider<FitnessController, AsyncValue<FitnessState>>(
      (ref) => FitnessController(ref),
    );
