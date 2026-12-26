import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fitness/fitness_logic.dart';
import '../../core/fitness/seed_exercises.dart';
import '../../core/logic/dates.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/nutrition/nutrition_logic.dart' show foodMatchesQuery;
import '../../data/database/app_database.dart';
import '../tasks/task_repository.dart' show newLocalId;

/// One exercise in the local database (seeded or custom).
class Exercise {
  const Exercise({
    required this.id,
    required this.nameFa,
    this.nameEn,
    required this.muscle,
    required this.secondaryMuscles,
    required this.equipment,
    required this.level,
    required this.type,
    required this.steps,
    required this.formTips,
    required this.commonMistakes,
    required this.isCustom,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String nameFa;
  final String? nameEn;
  final String muscle;
  final List<String> secondaryMuscles;
  final String equipment;
  final String level;
  final String type;

  /// Step-by-step execution, Persian, in order.
  final List<String> steps;

  /// 2–3 form tips.
  final List<String> formTips;

  /// 1–2 common mistakes.
  final List<String> commonMistakes;
  final bool isCustom;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// True for compound lifts (90s default rest), false otherwise.
  bool get isCompound => type == FfStored.typeCompound;

  /// Default rest for this exercise (90s compound, 60s isolation).
  int get defaultRest => defaultRestSeconds(isCompound: isCompound);
}

/// One item of a routine: an exercise with its set/rep/rest plan.
class RoutineItem {
  const RoutineItem({
    required this.id,
    required this.routineId,
    required this.exerciseId,
    required this.sessionTitle,
    required this.position,
    required this.sets,
    required this.minReps,
    required this.maxReps,
    required this.restSeconds,
    required this.exercise,
  });

  final String id;
  final String routineId;
  final String exerciseId;
  final String sessionTitle;
  final int position;
  final int sets;
  final int minReps;
  final int maxReps;
  final int restSeconds;

  /// The exercise row (null when a custom exercise was deleted).
  final Exercise? exercise;
}

/// One routine: a named plan with alternating sessions
/// ('جلسه A' / 'جلسه B').
class Routine {
  const Routine({
    required this.id,
    required this.name,
    required this.description,
    required this.level,
    required this.daysPerWeek,
    required this.isTemplate,
    required this.isActive,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String level;
  final int daysPerWeek;
  final bool isTemplate;
  final bool isActive;

  /// Items in session order (grouped by [RoutineItem.sessionTitle]
  /// by the UI).
  final List<RoutineItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Distinct session titles in first-appearance order.
  List<String> get sessionTitles {
    final seen = <String>[];
    for (final item in items) {
      if (!seen.contains(item.sessionTitle)) seen.add(item.sessionTitle);
    }
    return seen;
  }

  List<RoutineItem> itemsForSession(String title) =>
      items.where((i) => i.sessionTitle == title).toList();
}

/// One logged set inside a workout session.
class SessionSet {
  const SessionSet({
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.exerciseNameSnapshot,
    required this.setNumber,
    required this.weightKg,
    required this.reps,
    this.rpe,
    required this.isWarmup,
    required this.createdAt,
  });

  final String id;
  final String sessionId;
  final String exerciseId;
  final String exerciseNameSnapshot;
  final int setNumber;
  final double weightKg;
  final int reps;

  /// Perceived effort 1–10, optional.
  final int? rpe;
  final bool isWarmup;
  final DateTime createdAt;

  /// Warm-up sets do not count toward volume or PRs.
  double get volume => isWarmup ? 0 : setVolume(weightKg: weightKg, reps: reps);
}

/// One workout session: a finished (or in-progress) training.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    this.routineId,
    required this.routineNameSnapshot,
    required this.startedAt,
    this.endedAt,
    this.durationSeconds,
    this.feedback,
    this.note,
    required this.sets,
    required this.createdAt,
  });

  final String id;
  final String? routineId;
  final String routineNameSnapshot;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int? durationSeconds;

  /// 'آسان' / 'مناسب' / 'سخت' or null.
  final String? feedback;
  final String? note;
  final List<SessionSet> sets;
  final DateTime createdAt;

  bool get isFinished => endedAt != null;

  /// Working volume (warm-up sets excluded).
  double get volume => sets.fold(0.0, (sum, s) => sum + s.volume);

  /// Working sets only (warm-ups excluded).
  int get workingSetCount => sets.where((s) => !s.isWarmup).length;
}

/// One personal record: best estimated 1RM / best weight /
/// best reps for one exercise.
class PersonalRecord {
  const PersonalRecord({
    required this.id,
    required this.exerciseId,
    required this.kind,
    required this.value,
    required this.achievedAt,
    this.exerciseName,
  });

  final String id;
  final String exerciseId;

  /// 'one_rm' | 'best_weight' | 'best_reps'.
  final String kind;
  final double value;
  final DateTime achievedAt;
  final String? exerciseName;
}

List<String> _splitLines(String raw) =>
    raw.isEmpty ? const [] : raw.split('\n');

Exercise _exerciseFromRow(QueryRow row) {
  return Exercise(
    id: row.read<String>('id'),
    nameFa: row.read<String>('name_fa'),
    nameEn: row.readNullable<String>('name_en'),
    muscle: row.read<String>('muscle'),
    secondaryMuscles: _splitLines(row.read<String>('secondary_muscles')),
    equipment: row.read<String>('equipment'),
    level: row.read<String>('level'),
    type: row.read<String>('type'),
    steps: _splitLines(row.read<String>('steps')),
    formTips: _splitLines(row.read<String>('form_tips')),
    commonMistakes: _splitLines(row.read<String>('mistakes')),
    isCustom: row.read<int>('is_custom') == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

SessionSet _setFromRow(QueryRow row) {
  return SessionSet(
    id: row.read<String>('id'),
    sessionId: row.read<String>('session_id'),
    exerciseId: row.read<String>('exercise_id'),
    exerciseNameSnapshot: row.read<String>('exercise_name_snapshot'),
    setNumber: row.read<int>('set_number'),
    weightKg: row.read<double>('weight_kg'),
    reps: row.read<int>('reps'),
    rpe: row.readNullable<int>('rpe'),
    isWarmup: row.read<int>('is_warmup') == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
  );
}

/// Fitness persistence on the Drift v7 tables. All queries
/// exclude soft-deleted rows. No network calls, ever.
class FitnessRepository {
  FitnessRepository(this._db);

  final AppDatabase _db;

  static const String keyExercisesSeeded = 'fitness_exercises_seeded';
  static const String keyParqDone = 'fitness_parq_done';
  static const String keyParqConsulted = 'fitness_parq_consulted';

  Future<String?> _setting(String key) async {
    final rows = await _db
        .customSelect(
          'SELECT value FROM settings WHERE key = ?',
          variables: [Variable.withString(key)],
        )
        .get();
    if (rows.isEmpty) return null;
    return rows.first.read<String>('value');
  }

  Future<void> _setSetting(String key, String value) async {
    await _db.customInsert(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      variables: [Variable.withString(key), Variable.withString(value)],
    );
  }

  // ---------- Seeded exercise database ----------

  /// Inserts the ~100 seeded exercises + 2 routine templates once
  /// (idempotent via flag). Returns how many exercises were
  /// inserted (0 when already seeded). One [GeneratedDatabase.batch]
  /// (P2, like nutrition's batched seeding): the old code awaited
  /// ~100 separate round-trips plus one per routine item.
  Future<int> ensureSeedExercises() async {
    final seeded = await _setting(keyExercisesSeeded);
    if (seeded != null) return 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.batch((b) {
      for (final seed in seedExercises) {
        b.customStatement(
          'INSERT OR IGNORE INTO exercises (id, name_fa, name_en, '
          'muscle, secondary_muscles, equipment, level, type, steps, '
          'form_tips, mistakes, is_custom, created_at, updated_at, '
          'deleted_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, '
          '?, NULL)',
          [
            seed.id,
            seed.nameFa,
            seed.nameEn,
            seed.muscle,
            seed.secondaryMuscles.join('\n'),
            seed.equipment,
            seed.level,
            seed.type,
            seed.steps.join('\n'),
            seed.formTips.join('\n'),
            seed.commonMistakes.join('\n'),
            now,
            now,
          ],
        );
      }
      for (final template in seedRoutines) {
        final routineId = 'seed:${template.id}';
        b.customStatement(
          'INSERT OR IGNORE INTO routines (id, name, description, '
          'level, days_per_week, is_template, is_active, created_at, '
          'updated_at, deleted_at) VALUES (?, ?, ?, ?, ?, 1, 0, ?, ?, '
          'NULL)',
          [
            routineId,
            template.name,
            template.description,
            template.level,
            template.daysPerWeek,
            now,
            now,
          ],
        );
        var position = 0;
        for (final session in template.sessions) {
          for (final item in session.items) {
            b.customStatement(
              'INSERT OR IGNORE INTO routine_items (id, routine_id, '
              'exercise_id, session_title, position, sets, min_reps, '
              'max_reps, rest_seconds, created_at) VALUES (?, ?, ?, ?, '
              '?, ?, ?, ?, ?, ?)',
              [
                '$routineId:${item.exerciseId}:$position',
                routineId,
                item.exerciseId,
                session.title,
                position,
                item.sets,
                item.minReps,
                item.maxReps,
                item.restSeconds,
                now,
              ],
            );
            position++;
          }
        }
      }
    });
    await _setSetting(keyExercisesSeeded, '1');
    return seedExercises.length;
  }

  Future<int> exerciseCount() async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM exercises WHERE deleted_at IS NULL',
        )
        .getSingle();
    return row.read<int>('c');
  }

  Future<List<Exercise>> listExercises({
    String? muscle,
    String? equipment,
    String? level,
    String? type,
  }) async {
    final conditions = <String>['deleted_at IS NULL'];
    final vars = <Variable>[];
    if (muscle != null) {
      conditions.add('muscle = ?');
      vars.add(Variable.withString(muscle));
    }
    if (equipment != null) {
      conditions.add('equipment = ?');
      vars.add(Variable.withString(equipment));
    }
    if (level != null) {
      conditions.add('level = ?');
      vars.add(Variable.withString(level));
    }
    if (type != null) {
      conditions.add('type = ?');
      vars.add(Variable.withString(type));
    }
    final rows = await _db
        .customSelect(
          'SELECT * FROM exercises WHERE ${conditions.join(' AND ')} '
          'ORDER BY name_fa ASC',
          variables: vars,
        )
        .get();
    return rows.map(_exerciseFromRow).toList();
  }

  Future<Exercise?> getExercise(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM exercises WHERE id = ? AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _exerciseFromRow(rows.first);
  }

  /// Persian search (normalized ي/ك, ZWNJ, spaces) over the Persian
  /// and English names. Empty query returns all exercises. SQL LIKE
  /// narrows the rows first (P2: the old code loaded every exercise,
  /// then filtered in memory); the normalized Dart matcher still
  /// decides the final result, with a full-list fallback when the
  /// pre-filter finds nothing (normalization can hide a true match
  /// from LIKE, e.g. ي vs ی).
  Future<List<Exercise>> searchExercises(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return listExercises();
    final like = '%$trimmed%';
    final rows = await _db
        .customSelect(
          'SELECT * FROM exercises WHERE deleted_at IS NULL AND '
          '(name_fa LIKE ? OR name_en LIKE ?) ORDER BY name_fa ASC',
          variables: [Variable.withString(like), Variable.withString(like)],
        )
        .get();
    final candidates = rows.isEmpty
        ? await listExercises()
        : rows.map(_exerciseFromRow).toList();
    return candidates.where((e) {
      if (foodMatchesQuery(e.nameFa, query)) return true;
      if (e.nameEn != null && foodMatchesQuery(e.nameEn!, query)) {
        return true;
      }
      return false;
    }).toList();
  }

  // ---------- Routines ----------

  Future<List<Routine>> listRoutines() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM routines WHERE deleted_at IS NULL '
          'ORDER BY is_template DESC, name ASC',
        )
        .get();
    if (rows.isEmpty) return const [];
    // P2 N+1 fix: items + exercises for ALL routines in two queries
    // ([_itemsByRoutine]), instead of one item query per routine
    // plus one exercise query per item.
    final itemsByRoutine = await _itemsByRoutine(
      rows.map((r) => r.read<String>('id')).toSet(),
    );
    return rows.map((row) => _routineFromRow(row, itemsByRoutine)).toList();
  }

  Future<Routine?> getRoutine(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM routines WHERE id = ? AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _routineFromRow(rows.first, await _itemsByRoutine({id}));
  }

  Future<Routine?> activeRoutine() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM routines WHERE is_active = 1 '
          'AND deleted_at IS NULL LIMIT 1',
        )
        .get();
    if (rows.isEmpty) return null;
    return _routineFromRow(
      rows.first,
      await _itemsByRoutine({rows.first.read<String>('id')}),
    );
  }

  /// Loads the items (with their exercises) for [routineIds] in two
  /// queries total. Shared by [listRoutines], [getRoutine] and
  /// [activeRoutine] so no path does one query per item.
  Future<Map<String, List<RoutineItem>>> _itemsByRoutine(
    Set<String> routineIds,
  ) async {
    if (routineIds.isEmpty) return const {};
    final placeholders = List.filled(routineIds.length, '?').join(', ');
    final itemRows = await _db
        .customSelect(
          'SELECT * FROM routine_items WHERE routine_id IN '
          '($placeholders) ORDER BY routine_id ASC, position ASC',
          variables: [for (final id in routineIds) Variable.withString(id)],
        )
        .get();
    final exerciseIds = itemRows
        .map((r) => r.read<String>('exercise_id'))
        .toSet()
        .toList();
    final exercises = <String, Exercise?>{};
    if (exerciseIds.isNotEmpty) {
      final exPlaceholders = List.filled(exerciseIds.length, '?').join(', ');
      final exRows = await _db
          .customSelect(
            'SELECT * FROM exercises WHERE id IN ($exPlaceholders) '
            'AND deleted_at IS NULL',
            variables: [for (final id in exerciseIds) Variable.withString(id)],
          )
          .get();
      for (final r in exRows) {
        final ex = _exerciseFromRow(r);
        exercises[ex.id] = ex;
      }
      for (final id in exerciseIds) {
        exercises.putIfAbsent(id, () => null);
      }
    }
    final itemsByRoutine = <String, List<RoutineItem>>{};
    for (final itemRow in itemRows) {
      final routineId = itemRow.read<String>('routine_id');
      final exerciseId = itemRow.read<String>('exercise_id');
      (itemsByRoutine[routineId] ??= []).add(
        RoutineItem(
          id: itemRow.read<String>('id'),
          routineId: routineId,
          exerciseId: exerciseId,
          sessionTitle: itemRow.read<String>('session_title'),
          position: itemRow.read<int>('position'),
          sets: itemRow.read<int>('sets'),
          minReps: itemRow.read<int>('min_reps'),
          maxReps: itemRow.read<int>('max_reps'),
          restSeconds: itemRow.read<int>('rest_seconds'),
          exercise: exercises[exerciseId],
        ),
      );
    }
    return itemsByRoutine;
  }

  Routine _routineFromRow(
    QueryRow row,
    Map<String, List<RoutineItem>> itemsByRoutine,
  ) {
    final id = row.read<String>('id');
    return Routine(
      id: id,
      name: row.read<String>('name'),
      description: row.read<String>('description'),
      level: row.read<String>('level'),
      daysPerWeek: row.read<int>('days_per_week'),
      isTemplate: row.read<int>('is_template') == 1,
      isActive: row.read<int>('is_active') == 1,
      items: itemsByRoutine[id] ?? const [],
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('created_at'),
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('updated_at'),
      ),
    );
  }

  /// Creates a user routine from picked exercises. [sessions] maps
  /// a session title ('جلسه A') to its items in order. One
  /// transaction (B-04): the routine row and all its items succeed
  /// or fail together — a half-created routine must never exist.
  Future<Routine> createRoutine({
    required String name,
    String description = '',
    String level = FfStored.levelBeginner,
    int daysPerWeek = 3,
    required Map<String, List<SeedRoutineItem>> sessions,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = newLocalId();
    await _db.transaction(() async {
      await _db.customInsert(
        'INSERT INTO routines (id, name, description, level, '
        'days_per_week, is_template, is_active, created_at, '
        'updated_at, deleted_at) VALUES (?, ?, ?, ?, ?, 0, 0, ?, ?, '
        'NULL)',
        variables: [
          Variable.withString(id),
          Variable.withString(name.trim()),
          Variable.withString(description),
          Variable.withString(level),
          Variable.withInt(daysPerWeek),
          Variable.withInt(now),
          Variable.withInt(now),
        ],
      );
      var position = 0;
      for (final entry in sessions.entries) {
        for (final item in entry.value) {
          await _db.customInsert(
            'INSERT INTO routine_items (id, routine_id, exercise_id, '
            'session_title, position, sets, min_reps, max_reps, '
            'rest_seconds, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, '
            '?, ?)',
            variables: [
              Variable.withString(newLocalId()),
              Variable.withString(id),
              Variable.withString(item.exerciseId),
              Variable.withString(entry.key),
              Variable.withInt(position),
              Variable.withInt(item.sets),
              Variable.withInt(item.minReps),
              Variable.withInt(item.maxReps),
              Variable.withInt(item.restSeconds),
              Variable.withInt(now),
            ],
          );
          position++;
        }
      }
    });
    final created = await getRoutine(id);
    if (created == null) {
      throw StateError('routine $id not found after create');
    }
    return created;
  }

  /// Marks one routine active (and deactivates the rest).
  /// One transaction (B-04): there must never be a moment with
  /// zero or two active routines visible to another reader.
  Future<void> setActiveRoutine(String id) async {
    await _db.transaction(() async {
      await _db.customUpdate(
        'UPDATE routines SET is_active = 0 WHERE deleted_at IS NULL',
      );
      await _db.customUpdate(
        'UPDATE routines SET is_active = 1 WHERE id = ?',
        variables: [Variable.withString(id)],
      );
    });
  }

  Future<void> deleteRoutine(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customUpdate(
      'UPDATE routines SET deleted_at = ? WHERE id = ?',
      variables: [Variable.withInt(now), Variable.withString(id)],
    );
  }

  /// Undo for [deleteRoutine]: the exact same routine row comes
  /// back (its items were never touched). If it was the active
  /// routine, it becomes the single active one again — another
  /// routine activated in the meantime is deactivated, so there
  /// are never two active routines.
  Future<void> restoreRoutine(String id) async {
    await _db.transaction(() async {
      final rows = await _db
          .customSelect(
            'SELECT is_active FROM routines WHERE id = ?',
            variables: [Variable.withString(id)],
          )
          .get();
      if (rows.isEmpty) return;
      final wasActive = rows.first.read<int>('is_active') == 1;
      await _db.customUpdate(
        'UPDATE routines SET deleted_at = NULL WHERE id = ?',
        variables: [Variable.withString(id)],
      );
      if (wasActive) {
        await _db.customUpdate(
          'UPDATE routines SET is_active = 0 '
          'WHERE deleted_at IS NULL AND id != ?',
          variables: [Variable.withString(id)],
        );
      }
    });
  }

  // ---------- Sessions ----------

  /// Starts a session (warm-up block first, see the runner UI).
  Future<String> startSession({
    String? routineId,
    required String routineName,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = newLocalId();
    await _db.customInsert(
      'INSERT INTO workout_sessions (id, routine_id, '
      'routine_name_snapshot, started_at, ended_at, '
      'duration_seconds, feedback, note, created_at, deleted_at) '
      'VALUES (?, ?, ?, ?, NULL, NULL, NULL, NULL, ?, NULL)',
      variables: [
        Variable.withString(id),
        Variable<String>(routineId),
        Variable.withString(routineName),
        Variable.withInt(now),
        Variable.withInt(now),
      ],
    );
    return id;
  }

  /// Logs one set. Returns true when it sets a new personal record
  /// (best estimated 1RM for that exercise). Warm-up sets never
  /// count toward PRs or volume. The set insert and the PR update
  /// run in one transaction (B-04): a logged set must never exist
  /// without its PR check, or vice versa.
  Future<bool> logSet({
    required String sessionId,
    required String exerciseId,
    required String exerciseName,
    required int setNumber,
    required double weightKg,
    required int reps,
    int? rpe,
    bool isWarmup = false,
  }) async {
    return _db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await _db.customInsert(
        'INSERT INTO session_sets (id, session_id, exercise_id, '
        'exercise_name_snapshot, set_number, weight_kg, reps, rpe, '
        'is_warmup, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(newLocalId()),
          Variable.withString(sessionId),
          Variable.withString(exerciseId),
          Variable.withString(exerciseName),
          Variable.withInt(setNumber),
          Variable.withReal(weightKg),
          Variable.withInt(reps),
          Variable<int>(rpe),
          Variable.withInt(isWarmup ? 1 : 0),
          Variable.withInt(now),
        ],
      );
      if (isWarmup || reps <= 0 || weightKg <= 0) return false;
      return _updatePrIfNeeded(
        exerciseId: exerciseId,
        kind: 'one_rm',
        value: estimateOneRepMax(weightKg: weightKg, reps: reps),
        achievedAt: now,
      );
    });
  }

  /// Updates the stored PR when [value] beats it (or no PR exists
  /// yet). Returns true when the record changed.
  Future<bool> _updatePrIfNeeded({
    required String exerciseId,
    required String kind,
    required double value,
    required int achievedAt,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT value FROM personal_records WHERE exercise_id = ? '
          'AND kind = ?',
          variables: [
            Variable.withString(exerciseId),
            Variable.withString(kind),
          ],
        )
        .get();
    final previous = rows.isEmpty ? null : rows.first.read<double>('value');
    if (!isNewPr(newOneRm: value, previousBestOneRm: previous)) {
      return false;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customInsert(
      'INSERT INTO personal_records (id, exercise_id, kind, value, '
      'achieved_at, created_at) VALUES (?, ?, ?, ?, ?, ?) '
      'ON CONFLICT(exercise_id, kind) DO UPDATE SET value = '
      'excluded.value, achieved_at = excluded.achieved_at',
      variables: [
        Variable.withString(newLocalId()),
        Variable.withString(exerciseId),
        Variable.withString(kind),
        Variable.withReal(value),
        Variable.withInt(achievedAt),
        Variable.withInt(now),
      ],
    );
    return true;
  }

  /// Best estimated 1RM for an exercise, or null when never logged.
  Future<double?> bestOneRm(String exerciseId) async {
    final rows = await _db
        .customSelect(
          'SELECT value FROM personal_records WHERE exercise_id = ? '
          "AND kind = 'one_rm'",
          variables: [Variable.withString(exerciseId)],
        )
        .get();
    if (rows.isEmpty) return null;
    return rows.first.read<double>('value');
  }

  /// The sets of the most recent finished session containing this
  /// exercise ("last time" display next to each exercise).
  Future<List<SessionSet>> lastSetsForExercise(String exerciseId) async {
    final rows = await _db
        .customSelect(
          'SELECT ss.* FROM session_sets ss '
          'JOIN workout_sessions ws ON ws.id = ss.session_id '
          'WHERE ss.exercise_id = ? AND ws.ended_at IS NOT NULL '
          'AND ws.deleted_at IS NULL '
          'ORDER BY ws.started_at DESC, ss.set_number ASC',
          variables: [Variable.withString(exerciseId)],
        )
        .get();
    if (rows.isEmpty) return const [];
    final latestSessionId = rows.first.read<String>('session_id');
    return rows
        .where((r) => r.read<String>('session_id') == latestSessionId)
        .map(_setFromRow)
        .toList();
  }

  /// Finishes a session and returns it with all sets.
  Future<WorkoutSession> finishSession(
    String id, {
    String? feedback,
    String? note,
  }) async {
    final session = await getSession(id);
    if (session == null) {
      throw StateError('workout session $id not found');
    }
    final endedAt = DateTime.now();
    final duration = endedAt.difference(session.startedAt).inSeconds;
    await _db.customUpdate(
      'UPDATE workout_sessions SET ended_at = ?, '
      'duration_seconds = ?, feedback = ?, note = ? WHERE id = ?',
      variables: [
        Variable.withInt(endedAt.millisecondsSinceEpoch),
        Variable.withInt(duration),
        Variable<String>(feedback),
        Variable<String>(note),
        Variable.withString(id),
      ],
    );
    final finished = await getSession(id);
    if (finished == null) {
      throw StateError('workout session $id not found after finish');
    }
    return finished;
  }

  Future<WorkoutSession?> getSession(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM workout_sessions WHERE id = ? '
          'AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    final setRows = await _db
        .customSelect(
          'SELECT * FROM session_sets WHERE session_id = ? '
          'ORDER BY created_at ASC',
          variables: [Variable.withString(id)],
        )
        .get();
    final row = rows.first;
    return WorkoutSession(
      id: row.read<String>('id'),
      routineId: row.readNullable<String>('routine_id'),
      routineNameSnapshot: row.read<String>('routine_name_snapshot'),
      startedAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('started_at'),
      ),
      endedAt: row.readNullable<int>('ended_at') == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.read<int>('ended_at')),
      durationSeconds: row.readNullable<int>('duration_seconds'),
      feedback: row.readNullable<String>('feedback'),
      note: row.readNullable<String>('note'),
      sets: setRows.map(_setFromRow).toList(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('created_at'),
      ),
    );
  }

  /// Past sessions, newest first (finished and in-progress).
  /// P2 N+1 fix: one query for the sessions and one for ALL their
  /// sets, instead of one getSession() (session + sets queries)
  /// per row.
  Future<List<WorkoutSession>> listSessions({int limit = 50}) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM workout_sessions WHERE deleted_at IS NULL '
          'ORDER BY started_at DESC LIMIT ?',
          variables: [Variable.withInt(limit)],
        )
        .get();
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.read<String>('id')).toList();
    final placeholders = List.filled(ids.length, '?').join(', ');
    final setRows = await _db
        .customSelect(
          'SELECT * FROM session_sets WHERE session_id IN '
          '($placeholders) ORDER BY created_at ASC',
          variables: [for (final id in ids) Variable.withString(id)],
        )
        .get();
    final setsBySession = <String, List<SessionSet>>{};
    for (final r in setRows) {
      (setsBySession[r.read<String>('session_id')] ??= []).add(_setFromRow(r));
    }
    return rows.map((row) {
      final id = row.read<String>('id');
      return WorkoutSession(
        id: id,
        routineId: row.readNullable<String>('routine_id'),
        routineNameSnapshot: row.read<String>('routine_name_snapshot'),
        startedAt: DateTime.fromMillisecondsSinceEpoch(
          row.read<int>('started_at'),
        ),
        endedAt: row.readNullable<int>('ended_at') == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(row.read<int>('ended_at')),
        durationSeconds: row.readNullable<int>('duration_seconds'),
        feedback: row.readNullable<String>('feedback'),
        note: row.readNullable<String>('note'),
        sets: setsBySession[id] ?? const [],
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row.read<int>('created_at'),
        ),
      );
    }).toList();
  }

  Future<void> deleteSession(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customUpdate(
      'UPDATE workout_sessions SET deleted_at = ? WHERE id = ?',
      variables: [Variable.withInt(now), Variable.withString(id)],
    );
  }

  /// Undo for [deleteSession]: the exact same session row comes
  /// back (its sets were never touched).
  Future<void> restoreSession(String id) async {
    await _db.customUpdate(
      'UPDATE workout_sessions SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  /// All personal records, newest first, with exercise names.
  Future<List<PersonalRecord>> listPersonalRecords() async {
    final rows = await _db
        .customSelect(
          'SELECT pr.*, e.name_fa AS exercise_name '
          'FROM personal_records pr LEFT JOIN exercises e '
          'ON e.id = pr.exercise_id '
          'ORDER BY pr.achieved_at DESC',
        )
        .get();
    return rows
        .map(
          (row) => PersonalRecord(
            id: row.read<String>('id'),
            exerciseId: row.read<String>('exercise_id'),
            kind: row.read<String>('kind'),
            value: row.read<double>('value'),
            achievedAt: DateTime.fromMillisecondsSinceEpoch(
              row.read<int>('achieved_at'),
            ),
            exerciseName: row.readNullable<String>('exercise_name'),
          ),
        )
        .toList();
  }

  /// Consecutive days (ending today or yesterday) with at least
  /// one finished session. 0 when never trained.
  Future<int> workoutStreak() async {
    final rows = await _db
        .customSelect(
          'SELECT started_at FROM workout_sessions '
          'WHERE ended_at IS NOT NULL AND deleted_at IS NULL',
        )
        .get();
    if (rows.isEmpty) return 0;
    final days = rows
        .map(
          (r) => dayEpoch(
            DateTime.fromMillisecondsSinceEpoch(r.read<int>('started_at')),
          ),
        )
        .toSet();
    var cursor = dayEpoch(DateTime.now());
    var streak = 0;
    // A streak counts from today, or from yesterday when today
    // has no session yet.
    if (!days.contains(cursor)) cursor -= 1;
    while (days.contains(cursor)) {
      streak++;
      cursor -= 1;
    }
    return streak;
  }

  // ---------- PAR-Q screening (§0, mandatory) ----------

  /// PAR-Q state: whether the user answered, and whether they
  /// confirmed they consulted a doctor after answering yes.
  Future<({bool done, bool consulted})> parqStatus() async {
    final done = await _setting(keyParqDone);
    final consulted = await _setting(keyParqConsulted);
    return (done: done == '1', consulted: consulted == '1');
  }

  Future<void> setParq({required bool done, required bool consulted}) async {
    // One transaction (B-04/P2): the two flags belong together.
    await _db.transaction(() async {
      await _setSetting(keyParqDone, done ? '1' : '0');
      await _setSetting(keyParqConsulted, consulted ? '1' : '0');
    });
  }

  Future<void> _deleteSetting(String key) async {
    await _db.customUpdate(
      'DELETE FROM settings WHERE key = ?',
      variables: [Variable.withString(key)],
    );
  }

  /// Deletes all fitness rows (used by "delete local data").
  /// One transaction (B-04), children first. B-08 fix: the seed
  /// flag key is DELETED, not written as '0' — the old code left a
  /// '0' row behind, so the wipe was not a wipe and the flag's
  /// meaning ("absent = never seeded") was inverted.
  Future<void> deleteAllFitnessData() async {
    await _db.transaction(() async {
      await _db.customUpdate('DELETE FROM session_sets');
      await _db.customUpdate('DELETE FROM workout_sessions');
      await _db.customUpdate('DELETE FROM routine_items');
      await _db.customUpdate('DELETE FROM personal_records');
      await _db.customUpdate('DELETE FROM routines');
      await _db.customUpdate('DELETE FROM exercises');
      await _deleteSetting(keyExercisesSeeded);
    });
  }
}

final fitnessRepositoryProvider = Provider<FitnessRepository>((ref) {
  return FitnessRepository(ref.watch(appDatabaseProvider));
});
