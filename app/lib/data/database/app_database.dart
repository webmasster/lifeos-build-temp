import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database_opener.dart';

part 'app_database.g.dart';

/// Schema versions:
/// * v1 — profiles, settings, tasks, habits, goals (Phase 1).
/// * v2 — Phase 2: new columns on tasks/habits + three new tables
///   (projects, habit_logs, scheduled_notifications).
/// * v3 — Phase 3: coach_sessions + suggestion_feedback tables,
///   tasks.estimated_minutes + tasks.goal_id columns.
/// * v4 — Phase 4: learning_paths, path_steps, quiz_questions,
///   quiz_attempts, study_logs, review_logs tables.
/// * v5 — Quit Tracker module: quit_habits, quit_events, quit_rewards,
///   quit_screen_logs tables.
/// * v6 — Nutrition Core (5-الف): foods, food_logs, weight_logs,
///   water_logs tables (REVIEW.md §6). Targets live in settings
///   (nutrition.target.kcal / .protein / .carbs / .fat / .water_ml),
///   so no target table is needed.
/// * v7 — Fitness Core (6-الف): exercises, routines, routine_items,
///   workout_sessions, session_sets, personal_records tables.
///   Weight is NOT duplicated here: body weight reuses the nutrition
///   `weight_logs` table (REVIEW.md §5-الف).
/// * v8 — Super Core (Phase A): `goals.horizon` + `goals.parent_id`
///   + `goals.domain`, `tasks.milestone_id`, `habits.domain`,
///   `learning_paths.domain` columns + five new tables
///   (goal_milestones, coach_follow_ups, coach_briefings,
///   daily_plans, weekly_plans). Plan items live as JSON in the
///   plan row (`items_json`: [{title, reason, kind, refId, position,
///   done}]) — a draft plan is one row, never a half-written set of
///   item rows. Nothing is dropped, ever.
/// * v9 — Focus Core (Pomodoro, 6-الف): focus_sessions +
///   focus_settings tables. The session row IS the wall-clock store
///   for a running phase (phase / started_at / ends_at /
///   paused_remaining_seconds), so the timer survives an app kill.
///   `paused_remaining_seconds` holds remaining seconds for
///   countdown phases and elapsed seconds for a paused Flow phase.
/// * v10 — Data-layer hardening (B-02–B-09): foreign keys ON
///   (`PRAGMA foreign_keys = ON`), REFERENCES clauses on the child
///   tables, indexes on every filtered column, orphan cleanup, and
///   the full schema in onCreate.
/// * v14 — Pomodoro purpose: `focus_sessions.purpose` /
///   `purpose_label` + `focus_settings.default_purpose` /
///   `default_purpose_label`. Pomodoro is a standalone timer for
///   any purpose (study, work, exercise, reading, custom, …),
///   not only focus; pre-v14 rows default to 'focus'.
///
/// Phase 1.1 migration hardening (no schema change, still v10 —
/// deliberately NO version bump: the schema itself did not change,
/// so existing v10 installs and the backup importer's supported
/// schema versions {9, 10} are unaffected):
/// * Every one of the 37 tables now has a Drift table definition
///   below (previously only the five v1 tables did; the other 32
///   existed only as raw `CREATE TABLE` strings). Fresh installs
///   build the whole schema from these definitions via
///   `Migrator.createAll`, including the v10 indexes (declared with
///   `@TableIndex`). Data classes are named `…Row` so they cannot
///   clash with the identically named repository model classes
///   (LearningPath, Food, FocusSession, …) in files that import
///   both this library and a repository.
/// * Upgrades still run the idempotent raw DDL in
///   [lifeOsTableDdlByVersion] / [lifeOsColumnsByVersion] instead of
///   `Migrator.createTable`/`addColumn`: those throw if the object
///   already exists, which would brick an install whose previous
///   migration was interrupted after creating a table but before
///   Drift stamped the new `user_version`, or whose schema was
///   already converged by [AppDatabase.ensureReady]. The raw DDL
///   and the Drift definitions are proven equivalent (columns,
///   types, defaults, primary/unique keys, foreign keys, indexes)
///   by `test/database_migration_test.dart`, which upgrades seeded
///   databases from every version v1–v10.
/// * Pre-v10 databases were created without any REFERENCES clauses
///   (verified against git history: 0 occurrences before the v10
///   hardening commit), and SQLite cannot add a foreign key to an
///   existing table. [AppDatabase.applyV10Schema] therefore
///   rebuilds any table whose live foreign keys do not match
///   [lifeOsExpectedForeignKeys] — this converges upgraded installs
///   (including ones already stamped v10, via ensureReady) to the
///   exact fresh-install schema. Rebuilds run with foreign keys
///   OFF inside one transaction and are verified with
///   `PRAGMA foreign_key_check` before commit.
/// * Columns that shipped without a REFERENCES clause stay plain
///   columns in the Drift definitions too (tasks.project_id /
///   goal_id / milestone_id, goals.parent_id, food_logs.food_id):
///   adding a foreign key there would change the schema of fresh
///   installs relative to upgraded ones. food_logs.food_id is
///   intentionally FK-free so a log survives its food's deletion
///   via `food_name_snapshot`.
/// * Schema snapshots live in `test/schema/` (see its README):
///   a drift_dev dump of the Drift-defined v10 schema plus
///   sqlite_master snapshots for every version v1–v10. Historical
///   Drift definitions for v2–v9 never existed, so no drift_dev
///   dump can be produced for them; the sqlite_master snapshots
///   are the reconstructable record (v8/v9 cross-checked against
///   git history).
/// * Repositories still query the v2–v10 tables with raw SQL.
///   Converting them to the generated Drift query API is a
///   separate, per-repository change; the table definitions here
///   are the canonical schema regardless of how rows are read.
@TableIndex(name: 'idx_tasks_deleted_at', columns: {#deletedAt})
@TableIndex(name: 'idx_tasks_goal_id', columns: {#goalId})
@TableIndex(name: 'idx_tasks_project_id', columns: {#projectId})
@TableIndex(name: 'idx_tasks_milestone_id', columns: {#milestoneId})
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  IntColumn get dueAt => integer().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(1))();
  TextColumn get status => text().withDefault(const Constant('open'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  // v2 columns (plain, no REFERENCES — see the file doc comment).
  TextColumn get projectId => text().nullable()();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get notifyMinutesBefore =>
      integer().withDefault(const Constant(0))();
  // v3 columns.
  IntColumn get estimatedMinutes => integer().nullable()();
  TextColumn get goalId => text().nullable()();
  // v8 column.
  TextColumn get milestoneId => text().nullable()();
  // v13 column (complete Pomodoro estimate).
  IntColumn get estimatedPomodoros => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class Profiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().withDefault(const Constant(''))();
  TextColumn get wakeTime => text().withDefault(const Constant('07:00'))();
  TextColumn get sleepTime => text().withDefault(const Constant('23:00'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@TableIndex(name: 'idx_habits_deleted_at', columns: {#deletedAt})
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  // v2 columns.
  IntColumn get targetPerWeek => integer().withDefault(const Constant(7))();
  IntColumn get reminderMinutes => integer().nullable()();
  // v8 column.
  TextColumn get domain => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_goals_deleted_at', columns: {#deletedAt})
class Goals extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get targetDate => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  // v8 columns (parent_id is plain, no REFERENCES — see file doc).
  TextColumn get horizon => text().nullable()();
  TextColumn get parentId => text().nullable()();
  TextColumn get domain => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// v2 tables
// ---------------------------------------------------------------------------

@DataClassName('ProjectRow')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('HabitLogRow')
@TableIndex(name: 'idx_habit_logs_habit_id', columns: {#habitId})
@TableIndex(name: 'idx_habit_logs_day_epoch', columns: {#dayEpoch})
class HabitLogs extends Table {
  TextColumn get id => text()();
  TextColumn get habitId =>
      text().references(Habits, #id, onDelete: KeyAction.cascade)();
  IntColumn get dayEpoch => integer()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {habitId, dayEpoch},
  ];
}

@DataClassName('ScheduledNotificationRow')
@TableIndex(name: 'idx_sched_notif_task_id', columns: {#taskId})
@TableIndex(name: 'idx_sched_notif_trigger_at', columns: {#triggerAt})
class ScheduledNotifications extends Table {
  TextColumn get id => text()();
  TextColumn get taskId =>
      text().nullable().references(Tasks, #id, onDelete: KeyAction.setNull)();
  TextColumn get title => text()();
  TextColumn get body => text()();
  IntColumn get triggerAt => integer()();
  TextColumn get status => text().withDefault(const Constant('scheduled'))();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// v3 tables
// ---------------------------------------------------------------------------

@DataClassName('CoachSessionRow')
@TableIndex(name: 'idx_coach_sessions_day_epoch', columns: {#dayEpoch})
class CoachSessions extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get dayEpoch => integer()();
  TextColumn get summary => text()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {type, dayEpoch},
  ];
}

@DataClassName('SuggestionFeedbackRow')
@TableIndex(name: 'idx_suggestion_feedback_key', columns: {#suggestionKey})
class SuggestionFeedback extends Table {
  TextColumn get id => text()();
  TextColumn get suggestionKey => text()();
  IntColumn get dayEpoch => integer()();
  TextColumn get action => text()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {suggestionKey, dayEpoch},
  ];
}

// ---------------------------------------------------------------------------
// v4 tables
// ---------------------------------------------------------------------------

@DataClassName('LearningPathRow')
@TableIndex(name: 'idx_learning_paths_deleted_at', columns: {#deletedAt})
class LearningPaths extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  // v8 column.
  TextColumn get domain => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PathStepRow')
@TableIndex(name: 'idx_path_steps_path_id', columns: {#pathId})
class PathSteps extends Table {
  TextColumn get id => text()();
  TextColumn get pathId =>
      text().references(LearningPaths, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get position => integer().withDefault(const Constant(0))();
  IntColumn get completedAt => integer().nullable()();
  IntColumn get reviewLevel => integer().withDefault(const Constant(0))();
  IntColumn get nextReviewDay => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuizQuestionRow')
@TableIndex(name: 'idx_quiz_questions_path_id', columns: {#pathId})
class QuizQuestions extends Table {
  TextColumn get id => text()();
  TextColumn get pathId =>
      text().references(LearningPaths, #id, onDelete: KeyAction.cascade)();
  TextColumn get question => text()();
  TextColumn get answer => text()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuizAttemptRow')
@TableIndex(name: 'idx_quiz_attempts_path_id', columns: {#pathId})
class QuizAttempts extends Table {
  TextColumn get id => text()();
  TextColumn get pathId =>
      text().references(LearningPaths, #id, onDelete: KeyAction.cascade)();
  IntColumn get score => integer()();
  IntColumn get total => integer()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StudyLogRow')
@TableIndex(name: 'idx_study_logs_path_id', columns: {#pathId})
@TableIndex(name: 'idx_study_logs_day_epoch', columns: {#dayEpoch})
class StudyLogs extends Table {
  TextColumn get id => text()();
  TextColumn get pathId =>
      text().references(LearningPaths, #id, onDelete: KeyAction.cascade)();
  IntColumn get dayEpoch => integer()();
  IntColumn get minutes => integer()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {pathId, dayEpoch},
  ];
}

@DataClassName('ReviewLogRow')
@TableIndex(name: 'idx_review_logs_step_id', columns: {#stepId})
@TableIndex(name: 'idx_review_logs_day_epoch', columns: {#dayEpoch})
class ReviewLogs extends Table {
  TextColumn get id => text()();
  TextColumn get stepId =>
      text().references(PathSteps, #id, onDelete: KeyAction.cascade)();
  IntColumn get dayEpoch => integer()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// v5 tables
// ---------------------------------------------------------------------------

@DataClassName('QuitHabitRow')
@TableIndex(name: 'idx_quit_habits_deleted_at', columns: {#deletedAt})
class QuitHabits extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get displayName => text()();
  TextColumn get type => text()();
  TextColumn get iconKey => text().withDefault(const Constant('shield'))();
  IntColumn get startAt => integer()();
  RealColumn get costPerDay => real().withDefault(const Constant(0))();
  IntColumn get minutesPerDay => integer().withDefault(const Constant(0))();
  IntColumn get dailyCapMinutes => integer().withDefault(const Constant(0))();
  TextColumn get reasons => text().withDefault(const Constant(''))();
  TextColumn get replacementHabitId =>
      text().nullable().references(Habits, #id, onDelete: KeyAction.setNull)();
  TextColumn get replacementPathId => text().nullable().references(
    LearningPaths,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get isTemplate => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuitEventRow')
@TableIndex(name: 'idx_quit_events_quit_id', columns: {#quitId})
@TableIndex(name: 'idx_quit_events_happened_at', columns: {#happenedAt})
class QuitEvents extends Table {
  TextColumn get id => text()();
  TextColumn get quitId =>
      text().references(QuitHabits, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  IntColumn get happenedAt => integer()();
  TextColumn get triggerName => text().nullable()();
  TextColumn get triggerNote => text().nullable()();
  IntColumn get moodBefore => integer().nullable()();
  TextColumn get lesson => text().nullable()();
  RealColumn get moneySpent => real().nullable()();
  IntColumn get minutesSpent => integer().nullable()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuitRewardRow')
@TableIndex(name: 'idx_quit_rewards_quit_id', columns: {#quitId})
class QuitRewards extends Table {
  TextColumn get id => text()();
  TextColumn get quitId =>
      text().references(QuitHabits, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  RealColumn get cost => real()();
  IntColumn get purchasedAt => integer().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuitScreenLogRow')
@TableIndex(name: 'idx_quit_screen_logs_quit_id', columns: {#quitId})
@TableIndex(name: 'idx_quit_screen_logs_day_epoch', columns: {#dayEpoch})
class QuitScreenLogs extends Table {
  TextColumn get id => text()();
  TextColumn get quitId =>
      text().references(QuitHabits, #id, onDelete: KeyAction.cascade)();
  IntColumn get dayEpoch => integer()();
  IntColumn get phoneMinutes => integer().withDefault(const Constant(0))();
  IntColumn get socialMinutes => integer().withDefault(const Constant(0))();
  IntColumn get opens => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {quitId, dayEpoch},
  ];
}

// ---------------------------------------------------------------------------
// v6 tables. Columns match the repository's SQL exactly (foods uses
// name_fa/name_en; food_logs has NO updated_at — the repository never
// inserts it, so a NOT NULL column there would break every insert).
// `foods.source` records where a value came from ('USDA', a Persian
// source, 'تخمینی', or 'سفارشی'); `food_logs.food_name_snapshot`
// keeps the food name even if a custom food is deleted later, which
// is why food_id deliberately has no foreign key.
// ---------------------------------------------------------------------------

@DataClassName('FoodRow')
@TableIndex(name: 'idx_foods_deleted_at', columns: {#deletedAt})
class Foods extends Table {
  TextColumn get id => text()();
  TextColumn get nameFa => text()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get category => text()();
  // .named(): Drift's snake_case would produce kcal_per100g, but
  // the shipped column is kcal_per_100g.
  RealColumn get kcalPer100g => real().named('kcal_per_100g')();
  RealColumn get proteinPer100g => real().named('protein_per_100g')();
  RealColumn get carbsPer100g => real().named('carbs_per_100g')();
  RealColumn get fatPer100g => real().named('fat_per_100g')();
  RealColumn get fiberPer100g => real().nullable().named('fiber_per_100g')();
  RealColumn get sodiumMgPer100g =>
      real().nullable().named('sodium_mg_per_100g')();
  RealColumn get pieceGrams => real().nullable()();
  TextColumn get source => text().nullable()();
  IntColumn get isEstimated => integer().withDefault(const Constant(0))();
  IntColumn get isCustom => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FoodLogRow')
@TableIndex(name: 'idx_food_logs_food_id', columns: {#foodId})
@TableIndex(name: 'idx_food_logs_day_epoch', columns: {#dayEpoch})
class FoodLogs extends Table {
  TextColumn get id => text()();
  // No REFERENCES on purpose (see the v6 comment above).
  TextColumn get foodId => text()();
  TextColumn get foodNameSnapshot => text()();
  RealColumn get amountGrams => real()();
  TextColumn get meal => text()();
  IntColumn get dayEpoch => integer()();
  IntColumn get eatenAt => integer()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WeightLogRow')
@TableIndex(name: 'idx_weight_logs_day_epoch', columns: {#dayEpoch})
class WeightLogs extends Table {
  TextColumn get id => text()();
  IntColumn get dayEpoch => integer()();
  RealColumn get weightKg => real()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {dayEpoch},
  ];
}

@DataClassName('WaterLogRow')
@TableIndex(name: 'idx_water_logs_day_epoch', columns: {#dayEpoch})
class WaterLogs extends Table {
  TextColumn get id => text()();
  IntColumn get dayEpoch => integer()();
  IntColumn get ml => integer()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// v7 tables. Columns match the repository's SQL exactly.
// `exercises.secondary_muscles`, `.steps`, `.form_tips` and
// `.mistakes` are stored as '\n'-joined Persian text; the repository
// splits them back into lists. `routine_items` carries
// `session_title` ('جلسه A' / 'جلسه B') so one routine can hold
// alternating sessions. `personal_records` keeps one row per
// (exercise, kind); `workout_sessions.feedback` is one of
// 'آسان' / 'مناسب' / 'سخت' or null.
// ---------------------------------------------------------------------------

@DataClassName('ExerciseRow')
@TableIndex(name: 'idx_exercises_deleted_at', columns: {#deletedAt})
class Exercises extends Table {
  TextColumn get id => text()();
  TextColumn get nameFa => text()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get muscle => text()();
  TextColumn get secondaryMuscles => text().withDefault(const Constant(''))();
  TextColumn get equipment => text()();
  TextColumn get level => text()();
  TextColumn get type => text()();
  TextColumn get steps => text().withDefault(const Constant(''))();
  TextColumn get formTips => text().withDefault(const Constant(''))();
  TextColumn get mistakes => text().withDefault(const Constant(''))();
  IntColumn get isCustom => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RoutineRow')
@TableIndex(name: 'idx_routines_deleted_at', columns: {#deletedAt})
class Routines extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get level => text().withDefault(const Constant('مبتدی'))();
  IntColumn get daysPerWeek => integer().withDefault(const Constant(3))();
  IntColumn get isTemplate => integer().withDefault(const Constant(0))();
  IntColumn get isActive => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RoutineItemRow')
@TableIndex(name: 'idx_routine_items_routine_id', columns: {#routineId})
@TableIndex(name: 'idx_routine_items_exercise_id', columns: {#exerciseId})
class RoutineItems extends Table {
  TextColumn get id => text()();
  TextColumn get routineId =>
      text().references(Routines, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get sessionTitle => text()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  IntColumn get sets => integer()();
  IntColumn get minReps => integer()();
  IntColumn get maxReps => integer()();
  IntColumn get restSeconds => integer()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('WorkoutSessionRow')
@TableIndex(name: 'idx_workout_sessions_deleted_at', columns: {#deletedAt})
@TableIndex(name: 'idx_workout_sessions_routine_id', columns: {#routineId})
@TableIndex(name: 'idx_workout_sessions_started_at', columns: {#startedAt})
class WorkoutSessions extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().nullable().references(
    Routines,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get routineNameSnapshot => text()();
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  TextColumn get feedback => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SessionSetRow')
@TableIndex(name: 'idx_session_sets_session_id', columns: {#sessionId})
@TableIndex(name: 'idx_session_sets_exercise_id', columns: {#exerciseId})
class SessionSets extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId =>
      text().references(WorkoutSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseNameSnapshot => text()();
  IntColumn get setNumber => integer()();
  RealColumn get weightKg => real().withDefault(const Constant(0))();
  IntColumn get reps => integer()();
  IntColumn get rpe => integer().nullable()();
  IntColumn get isWarmup => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PersonalRecordRow')
@TableIndex(name: 'idx_personal_records_exercise_id', columns: {#exerciseId})
class PersonalRecords extends Table {
  TextColumn get id => text()();
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  RealColumn get value => real()();
  IntColumn get achievedAt => integer()();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {exerciseId, kind},
  ];
}

// ---------------------------------------------------------------------------
// v8 tables. New v8 columns are NULL by default — a pre-v8 goal,
// habit or path has no horizon/domain until the user or the backfill
// sets one; nothing is guessed.
// ---------------------------------------------------------------------------

@DataClassName('GoalMilestoneRow')
@TableIndex(name: 'idx_goal_milestones_goal_id', columns: {#goalId})
class GoalMilestones extends Table {
  TextColumn get id => text()();
  TextColumn get goalId =>
      text().references(Goals, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  RealColumn get targetValue => real()();
  RealColumn get currentValue => real().withDefault(const Constant(0))();
  IntColumn get dueDate => integer().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CoachFollowUpRow')
class CoachFollowUps extends Table {
  TextColumn get id => text()();
  TextColumn get suggestionKey => text()();
  IntColumn get dueDay => integer()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get nextAction => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {suggestionKey, dueDay},
  ];
}

@DataClassName('CoachBriefingRow')
@TableIndex(name: 'idx_coach_briefings_day_epoch', columns: {#dayEpoch})
class CoachBriefings extends Table {
  TextColumn get id => text()();
  IntColumn get dayEpoch => integer()();
  // .named(): Drift's snake_case would produce action1, but the
  // shipped column is action_1.
  TextColumn get action1 => text().nullable().named('action_1')();
  TextColumn get action2 => text().nullable().named('action_2')();
  TextColumn get action3 => text().nullable().named('action_3')();
  TextColumn get summary => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {dayEpoch},
  ];
}

@DataClassName('DailyPlanRow')
@TableIndex(name: 'idx_daily_plans_day_epoch', columns: {#dayEpoch})
class DailyPlans extends Table {
  TextColumn get id => text()();
  IntColumn get dayEpoch => integer()();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get itemsJson => text().withDefault(const Constant('[]'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {dayEpoch},
  ];
}

@DataClassName('WeeklyPlanRow')
@TableIndex(name: 'idx_weekly_plans_week_start', columns: {#weekStartDay})
class WeeklyPlans extends Table {
  TextColumn get id => text()();
  IntColumn get weekStartDay => integer()();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  TextColumn get itemsJson => text().withDefault(const Constant('[]'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {weekStartDay},
  ];
}

// ---------------------------------------------------------------------------
// v9 tables. Columns match the repository's SQL exactly.
// `focus_sessions.phase` is the FocusPhase name ('focus',
// 'shortBreak', 'longBreak', 'flowFocus', 'flowBreak'); `type` is
// 'focus' | 'break' | 'flow'; `status` is 'running' | 'paused' |
// 'complete' | 'partial' | 'skipped'. Flow focus sessions count up,
// so they have no `ends_at` and `planned_minutes` 0.
// The table class is FocusSettingsTable (not FocusSettings) because
// the focus repository already exports a FocusSettings model class.
// ---------------------------------------------------------------------------

@DataClassName('FocusSessionRow')
@TableIndex(name: 'idx_focus_sessions_deleted_at', columns: {#deletedAt})
@TableIndex(name: 'idx_focus_sessions_task_id', columns: {#taskId})
@TableIndex(name: 'idx_focus_sessions_goal_id', columns: {#goalId})
@TableIndex(name: 'idx_focus_sessions_started_at', columns: {#startedAt})
class FocusSessions extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get taskId =>
      text().nullable().references(Tasks, #id, onDelete: KeyAction.setNull)();
  TextColumn get projectId => text().nullable().references(
    Projects,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get goalId =>
      text().nullable().references(Goals, #id, onDelete: KeyAction.setNull)();
  TextColumn get taskTitleSnapshot => text().nullable()();
  TextColumn get phase => text()();
  IntColumn get startedAt => integer()();
  IntColumn get endsAt => integer().nullable()();
  IntColumn get endedAt => integer().nullable()();
  IntColumn get plannedMinutes => integer().withDefault(const Constant(0))();
  IntColumn get realMinutes => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('running'))();
  IntColumn get pausedRemainingSeconds => integer().nullable()();
  IntColumn get distractions => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get deletedAt => integer().nullable()();
  // v13 column (void reason for abandoned pomodoros).
  TextColumn get voidReason => text().nullable()();
  // v14 columns (what the session is for; label only for custom).
  TextColumn get purpose => text().withDefault(const Constant('focus'))();
  TextColumn get purposeLabel => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FocusSettingsRow')
class FocusSettingsTable extends Table {
  @override
  String get tableName => 'focus_settings';
  TextColumn get id => text()();
  IntColumn get focusMinutes => integer().withDefault(const Constant(25))();
  IntColumn get shortBreakMinutes => integer().withDefault(const Constant(5))();
  IntColumn get longBreakMinutes => integer().withDefault(const Constant(15))();
  IntColumn get sessionsBeforeLong =>
      integer().withDefault(const Constant(4))();
  IntColumn get autoStartBreak => integer().withDefault(const Constant(1))();
  IntColumn get autoStartFocus => integer().withDefault(const Constant(0))();
  IntColumn get dailyGoalSessions => integer().withDefault(const Constant(4))();
  TextColumn get mode => text().withDefault(const Constant('pomodoro'))();
  IntColumn get cycleCompleted => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  // v13 columns (strict mode + vibrate on phase end).
  IntColumn get strictMode => integer().withDefault(const Constant(0))();
  IntColumn get vibrateOnEnd => integer().withDefault(const Constant(1))();
  // v14 columns (the purpose new sessions start with).
  TextColumn get defaultPurpose =>
      text().withDefault(const Constant('focus'))();
  TextColumn get defaultPurposeLabel => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Canonical raw DDL, shared by the upgrade path, the foreign-key
// rebuild in applyV10Schema, and the schema-snapshot generator test
// (test/schema_snapshot_generator_test.dart). These statements must
// stay semantically identical to the Drift table definitions above;
// test/database_migration_test.dart proves that equivalence against
// a fresh install. Table and column names are internal constants —
// never user input.
// ---------------------------------------------------------------------------

/// The five v1 tables as originally created (before the v2+ columns
/// were appended to tasks/habits/goals).
const List<String> lifeOsV1TableDdl = [
  '''
      CREATE TABLE profiles (
        id TEXT NOT NULL PRIMARY KEY,
        display_name TEXT NOT NULL DEFAULT '',
        wake_time TEXT NOT NULL DEFAULT '07:00',
        sleep_time TEXT NOT NULL DEFAULT '23:00',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )''',
  '''
      CREATE TABLE settings (
        key TEXT NOT NULL PRIMARY KEY,
        value TEXT NOT NULL
      )''',
  '''
      CREATE TABLE tasks (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        notes TEXT,
        due_at INTEGER,
        priority INTEGER NOT NULL DEFAULT 1,
        status TEXT NOT NULL DEFAULT 'open',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
  '''
      CREATE TABLE habits (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
  '''
      CREATE TABLE goals (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        target_date INTEGER,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
];

/// CREATE TABLE statements for the tables introduced in each schema
/// version, in creation order (parents before children). The
/// REFERENCES clauses are the v10 form; pre-v10 installs created
/// these tables without them (see the file doc comment).
const Map<int, List<String>> lifeOsTableDdlByVersion = {
  2: [
    '''
      CREATE TABLE projects (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        color_index INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE habit_logs (
        id TEXT NOT NULL PRIMARY KEY,
        habit_id TEXT NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
        day_epoch INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        UNIQUE(habit_id, day_epoch)
      )''',
    '''
      CREATE TABLE scheduled_notifications (
        id TEXT NOT NULL PRIMARY KEY,
        task_id TEXT REFERENCES tasks(id) ON DELETE SET NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        trigger_at INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'scheduled',
        created_at INTEGER NOT NULL
      )''',
  ],
  3: [
    '''
      CREATE TABLE coach_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        type TEXT NOT NULL,
        day_epoch INTEGER NOT NULL,
        summary TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        UNIQUE(type, day_epoch)
      )''',
    '''
      CREATE TABLE suggestion_feedback (
        id TEXT NOT NULL PRIMARY KEY,
        suggestion_key TEXT NOT NULL,
        day_epoch INTEGER NOT NULL,
        action TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        UNIQUE(suggestion_key, day_epoch)
      )''',
  ],
  4: [
    '''
      CREATE TABLE learning_paths (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE path_steps (
        id TEXT NOT NULL PRIMARY KEY,
        path_id TEXT NOT NULL REFERENCES learning_paths(id)
          ON DELETE CASCADE,
        title TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT '',
        position INTEGER NOT NULL DEFAULT 0,
        completed_at INTEGER,
        review_level INTEGER NOT NULL DEFAULT 0,
        next_review_day INTEGER,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE quiz_questions (
        id TEXT NOT NULL PRIMARY KEY,
        path_id TEXT NOT NULL REFERENCES learning_paths(id)
          ON DELETE CASCADE,
        question TEXT NOT NULL,
        answer TEXT NOT NULL,
        position INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE quiz_attempts (
        id TEXT NOT NULL PRIMARY KEY,
        path_id TEXT NOT NULL REFERENCES learning_paths(id)
          ON DELETE CASCADE,
        score INTEGER NOT NULL,
        total INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )''',
    '''
      CREATE TABLE study_logs (
        id TEXT NOT NULL PRIMARY KEY,
        path_id TEXT NOT NULL REFERENCES learning_paths(id)
          ON DELETE CASCADE,
        day_epoch INTEGER NOT NULL,
        minutes INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        UNIQUE(path_id, day_epoch)
      )''',
    '''
      CREATE TABLE review_logs (
        id TEXT NOT NULL PRIMARY KEY,
        step_id TEXT NOT NULL REFERENCES path_steps(id)
          ON DELETE CASCADE,
        day_epoch INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )''',
  ],
  5: [
    '''
      CREATE TABLE quit_habits (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        display_name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_key TEXT NOT NULL DEFAULT 'shield',
        start_at INTEGER NOT NULL,
        cost_per_day REAL NOT NULL DEFAULT 0,
        minutes_per_day INTEGER NOT NULL DEFAULT 0,
        daily_cap_minutes INTEGER NOT NULL DEFAULT 0,
        reasons TEXT NOT NULL DEFAULT '',
        replacement_habit_id TEXT REFERENCES habits(id)
          ON DELETE SET NULL,
        replacement_path_id TEXT REFERENCES learning_paths(id)
          ON DELETE SET NULL,
        is_template INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE quit_events (
        id TEXT NOT NULL PRIMARY KEY,
        quit_id TEXT NOT NULL REFERENCES quit_habits(id)
          ON DELETE CASCADE,
        kind TEXT NOT NULL,
        happened_at INTEGER NOT NULL,
        trigger_name TEXT,
        trigger_note TEXT,
        mood_before INTEGER,
        lesson TEXT,
        money_spent REAL,
        minutes_spent INTEGER,
        created_at INTEGER NOT NULL
      )''',
    '''
      CREATE TABLE quit_rewards (
        id TEXT NOT NULL PRIMARY KEY,
        quit_id TEXT NOT NULL REFERENCES quit_habits(id)
          ON DELETE CASCADE,
        title TEXT NOT NULL,
        cost REAL NOT NULL,
        purchased_at INTEGER,
        created_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE quit_screen_logs (
        id TEXT NOT NULL PRIMARY KEY,
        quit_id TEXT NOT NULL REFERENCES quit_habits(id)
          ON DELETE CASCADE,
        day_epoch INTEGER NOT NULL,
        phone_minutes INTEGER NOT NULL DEFAULT 0,
        social_minutes INTEGER NOT NULL DEFAULT 0,
        opens INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        UNIQUE(quit_id, day_epoch)
      )''',
  ],
  6: [
    '''
      CREATE TABLE foods (
        id TEXT NOT NULL PRIMARY KEY,
        name_fa TEXT NOT NULL,
        name_en TEXT,
        category TEXT NOT NULL,
        kcal_per_100g REAL NOT NULL,
        protein_per_100g REAL NOT NULL,
        carbs_per_100g REAL NOT NULL,
        fat_per_100g REAL NOT NULL,
        fiber_per_100g REAL,
        sodium_mg_per_100g REAL,
        piece_grams REAL,
        source TEXT,
        is_estimated INTEGER NOT NULL DEFAULT 0,
        is_custom INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE food_logs (
        id TEXT NOT NULL PRIMARY KEY,
        food_id TEXT NOT NULL,
        food_name_snapshot TEXT NOT NULL,
        amount_grams REAL NOT NULL,
        meal TEXT NOT NULL,
        day_epoch INTEGER NOT NULL,
        eaten_at INTEGER NOT NULL,
        note TEXT,
        created_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE weight_logs (
        id TEXT NOT NULL PRIMARY KEY,
        day_epoch INTEGER NOT NULL,
        weight_kg REAL NOT NULL,
        note TEXT,
        created_at INTEGER NOT NULL,
        UNIQUE(day_epoch)
      )''',
    '''
      CREATE TABLE water_logs (
        id TEXT NOT NULL PRIMARY KEY,
        day_epoch INTEGER NOT NULL,
        ml INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )''',
  ],
  7: [
    '''
      CREATE TABLE exercises (
        id TEXT NOT NULL PRIMARY KEY,
        name_fa TEXT NOT NULL,
        name_en TEXT,
        muscle TEXT NOT NULL,
        secondary_muscles TEXT NOT NULL DEFAULT '',
        equipment TEXT NOT NULL,
        level TEXT NOT NULL,
        type TEXT NOT NULL,
        steps TEXT NOT NULL DEFAULT '',
        form_tips TEXT NOT NULL DEFAULT '',
        mistakes TEXT NOT NULL DEFAULT '',
        is_custom INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE routines (
        id TEXT NOT NULL PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        level TEXT NOT NULL DEFAULT 'مبتدی',
        days_per_week INTEGER NOT NULL DEFAULT 3,
        is_template INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE routine_items (
        id TEXT NOT NULL PRIMARY KEY,
        routine_id TEXT NOT NULL REFERENCES routines(id)
          ON DELETE CASCADE,
        exercise_id TEXT NOT NULL REFERENCES exercises(id)
          ON DELETE CASCADE,
        session_title TEXT NOT NULL,
        position INTEGER NOT NULL DEFAULT 0,
        sets INTEGER NOT NULL,
        min_reps INTEGER NOT NULL,
        max_reps INTEGER NOT NULL,
        rest_seconds INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )''',
    '''
      CREATE TABLE workout_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        routine_id TEXT REFERENCES routines(id) ON DELETE SET NULL,
        routine_name_snapshot TEXT NOT NULL,
        started_at INTEGER NOT NULL,
        ended_at INTEGER,
        duration_seconds INTEGER,
        feedback TEXT,
        note TEXT,
        created_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE session_sets (
        id TEXT NOT NULL PRIMARY KEY,
        session_id TEXT NOT NULL REFERENCES workout_sessions(id)
          ON DELETE CASCADE,
        exercise_id TEXT NOT NULL REFERENCES exercises(id)
          ON DELETE CASCADE,
        exercise_name_snapshot TEXT NOT NULL,
        set_number INTEGER NOT NULL,
        weight_kg REAL NOT NULL DEFAULT 0,
        reps INTEGER NOT NULL,
        rpe INTEGER,
        is_warmup INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )''',
    '''
      CREATE TABLE personal_records (
        id TEXT NOT NULL PRIMARY KEY,
        exercise_id TEXT NOT NULL REFERENCES exercises(id)
          ON DELETE CASCADE,
        kind TEXT NOT NULL,
        value REAL NOT NULL,
        achieved_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        UNIQUE(exercise_id, kind)
      )''',
  ],
  8: [
    '''
      CREATE TABLE goal_milestones (
        id TEXT NOT NULL PRIMARY KEY,
        goal_id TEXT NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        target_value REAL NOT NULL,
        current_value REAL NOT NULL DEFAULT 0,
        due_date INTEGER,
        position INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''',
    '''
      CREATE TABLE coach_follow_ups (
        id TEXT NOT NULL PRIMARY KEY,
        suggestion_key TEXT NOT NULL,
        due_day INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        next_action TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        UNIQUE(suggestion_key, due_day)
      )''',
    '''
      CREATE TABLE coach_briefings (
        id TEXT NOT NULL PRIMARY KEY,
        day_epoch INTEGER NOT NULL,
        action_1 TEXT,
        action_2 TEXT,
        action_3 TEXT,
        summary TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL,
        UNIQUE(day_epoch)
      )''',
    '''
      CREATE TABLE daily_plans (
        id TEXT NOT NULL PRIMARY KEY,
        day_epoch INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'draft',
        items_json TEXT NOT NULL DEFAULT '[]',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        UNIQUE(day_epoch)
      )''',
    '''
      CREATE TABLE weekly_plans (
        id TEXT NOT NULL PRIMARY KEY,
        week_start_day INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'draft',
        items_json TEXT NOT NULL DEFAULT '[]',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        UNIQUE(week_start_day)
      )''',
  ],
  9: [
    '''
      CREATE TABLE focus_sessions (
        id TEXT NOT NULL PRIMARY KEY,
        type TEXT NOT NULL,
        task_id TEXT REFERENCES tasks(id) ON DELETE SET NULL,
        project_id TEXT REFERENCES projects(id) ON DELETE SET NULL,
        goal_id TEXT REFERENCES goals(id) ON DELETE SET NULL,
        task_title_snapshot TEXT,
        phase TEXT NOT NULL,
        started_at INTEGER NOT NULL,
        ends_at INTEGER,
        ended_at INTEGER,
        planned_minutes INTEGER NOT NULL DEFAULT 0,
        real_minutes INTEGER,
        status TEXT NOT NULL DEFAULT 'running',
        paused_remaining_seconds INTEGER,
        distractions INTEGER NOT NULL DEFAULT 0,
        note TEXT,
        created_at INTEGER NOT NULL,
        deleted_at INTEGER,
        void_reason TEXT,
        purpose TEXT NOT NULL DEFAULT 'focus',
        purpose_label TEXT
      )''',
    '''
      CREATE TABLE focus_settings (
        id TEXT NOT NULL PRIMARY KEY,
        focus_minutes INTEGER NOT NULL DEFAULT 25,
        short_break_minutes INTEGER NOT NULL DEFAULT 5,
        long_break_minutes INTEGER NOT NULL DEFAULT 15,
        sessions_before_long INTEGER NOT NULL DEFAULT 4,
        auto_start_break INTEGER NOT NULL DEFAULT 1,
        auto_start_focus INTEGER NOT NULL DEFAULT 0,
        daily_goal_sessions INTEGER NOT NULL DEFAULT 4,
        mode TEXT NOT NULL DEFAULT 'pomodoro',
        cycle_completed INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL,
        strict_mode INTEGER NOT NULL DEFAULT 0,
        vibrate_on_end INTEGER NOT NULL DEFAULT 1,
        default_purpose TEXT NOT NULL DEFAULT 'focus',
        default_purpose_label TEXT
      )''',
  ],
};

/// Columns appended to existing tables in each schema version, as
/// (table, column, definition) records in append order. Column order
/// matters: fresh installs declare these columns in the same order
/// in the Drift table definitions, so fresh and upgraded databases
/// have identical column order.
const Map<int, List<(String, String, String)>> lifeOsColumnsByVersion = {
  2: [
    ('tasks', 'project_id', 'TEXT'),
    ('tasks', 'completed_at', 'INTEGER'),
    ('tasks', 'notify_minutes_before', 'INTEGER NOT NULL DEFAULT 0'),
    ('habits', 'target_per_week', 'INTEGER NOT NULL DEFAULT 7'),
    ('habits', 'reminder_minutes', 'INTEGER'),
  ],
  3: [('tasks', 'estimated_minutes', 'INTEGER'), ('tasks', 'goal_id', 'TEXT')],
  8: [
    ('goals', 'horizon', 'TEXT'),
    ('goals', 'parent_id', 'TEXT'),
    ('goals', 'domain', 'TEXT'),
    ('tasks', 'milestone_id', 'TEXT'),
    ('habits', 'domain', 'TEXT'),
    ('learning_paths', 'domain', 'TEXT'),
  ],
  13: [
    ('tasks', 'estimated_pomodoros', 'INTEGER'),
    ('focus_sessions', 'void_reason', 'TEXT'),
    ('focus_settings', 'strict_mode', 'INTEGER NOT NULL DEFAULT 0'),
    ('focus_settings', 'vibrate_on_end', 'INTEGER NOT NULL DEFAULT 1'),
  ],
  14: [
    ('focus_sessions', 'purpose', "TEXT NOT NULL DEFAULT 'focus'"),
    ('focus_sessions', 'purpose_label', 'TEXT'),
    ('focus_settings', 'default_purpose', "TEXT NOT NULL DEFAULT 'focus'"),
    ('focus_settings', 'default_purpose_label', 'TEXT'),
  ],
};

/// The v10 indexes: every column the repositories filter or sort on
/// (deleted_at, habit_id, day_epoch, task_id, goal_id, routine_id,
/// session_id, exercise_id, path_id, started_at, trigger_at, plus
/// the other filtered keys). Declared identically as `@TableIndex`
/// annotations on the Drift table definitions, so fresh installs
/// create them via createAll and upgraded installs via
/// [AppDatabase.applyV10Schema]; `IF NOT EXISTS` keeps both paths
/// idempotent.
const List<String> lifeOsV10IndexDdl = [
  // Soft-delete filters (every list query).
  'CREATE INDEX IF NOT EXISTS idx_tasks_deleted_at ON tasks(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_habits_deleted_at ON habits(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_goals_deleted_at ON goals(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_learning_paths_deleted_at '
      'ON learning_paths(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_quit_habits_deleted_at '
      'ON quit_habits(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_foods_deleted_at ON foods(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_exercises_deleted_at '
      'ON exercises(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_routines_deleted_at '
      'ON routines(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_workout_sessions_deleted_at '
      'ON workout_sessions(deleted_at)',
  'CREATE INDEX IF NOT EXISTS idx_focus_sessions_deleted_at '
      'ON focus_sessions(deleted_at)',
  // Foreign-key / join columns.
  'CREATE INDEX IF NOT EXISTS idx_habit_logs_habit_id '
      'ON habit_logs(habit_id)',
  'CREATE INDEX IF NOT EXISTS idx_sched_notif_task_id '
      'ON scheduled_notifications(task_id)',
  'CREATE INDEX IF NOT EXISTS idx_path_steps_path_id '
      'ON path_steps(path_id)',
  'CREATE INDEX IF NOT EXISTS idx_quiz_questions_path_id '
      'ON quiz_questions(path_id)',
  'CREATE INDEX IF NOT EXISTS idx_quiz_attempts_path_id '
      'ON quiz_attempts(path_id)',
  'CREATE INDEX IF NOT EXISTS idx_study_logs_path_id '
      'ON study_logs(path_id)',
  'CREATE INDEX IF NOT EXISTS idx_review_logs_step_id '
      'ON review_logs(step_id)',
  'CREATE INDEX IF NOT EXISTS idx_quit_events_quit_id '
      'ON quit_events(quit_id)',
  'CREATE INDEX IF NOT EXISTS idx_quit_rewards_quit_id '
      'ON quit_rewards(quit_id)',
  'CREATE INDEX IF NOT EXISTS idx_quit_screen_logs_quit_id '
      'ON quit_screen_logs(quit_id)',
  'CREATE INDEX IF NOT EXISTS idx_food_logs_food_id ON food_logs(food_id)',
  'CREATE INDEX IF NOT EXISTS idx_routine_items_routine_id '
      'ON routine_items(routine_id)',
  'CREATE INDEX IF NOT EXISTS idx_routine_items_exercise_id '
      'ON routine_items(exercise_id)',
  'CREATE INDEX IF NOT EXISTS idx_workout_sessions_routine_id '
      'ON workout_sessions(routine_id)',
  'CREATE INDEX IF NOT EXISTS idx_session_sets_session_id '
      'ON session_sets(session_id)',
  'CREATE INDEX IF NOT EXISTS idx_session_sets_exercise_id '
      'ON session_sets(exercise_id)',
  'CREATE INDEX IF NOT EXISTS idx_personal_records_exercise_id '
      'ON personal_records(exercise_id)',
  'CREATE INDEX IF NOT EXISTS idx_goal_milestones_goal_id '
      'ON goal_milestones(goal_id)',
  'CREATE INDEX IF NOT EXISTS idx_focus_sessions_task_id '
      'ON focus_sessions(task_id)',
  'CREATE INDEX IF NOT EXISTS idx_focus_sessions_goal_id '
      'ON focus_sessions(goal_id)',
  'CREATE INDEX IF NOT EXISTS idx_tasks_goal_id ON tasks(goal_id)',
  'CREATE INDEX IF NOT EXISTS idx_tasks_project_id ON tasks(project_id)',
  'CREATE INDEX IF NOT EXISTS idx_tasks_milestone_id '
      'ON tasks(milestone_id)',
  // Day / time filters.
  'CREATE INDEX IF NOT EXISTS idx_habit_logs_day_epoch '
      'ON habit_logs(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_coach_sessions_day_epoch '
      'ON coach_sessions(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_study_logs_day_epoch '
      'ON study_logs(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_review_logs_day_epoch '
      'ON review_logs(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_quit_screen_logs_day_epoch '
      'ON quit_screen_logs(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_food_logs_day_epoch '
      'ON food_logs(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_weight_logs_day_epoch '
      'ON weight_logs(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_water_logs_day_epoch '
      'ON water_logs(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_workout_sessions_started_at '
      'ON workout_sessions(started_at)',
  'CREATE INDEX IF NOT EXISTS idx_focus_sessions_started_at '
      'ON focus_sessions(started_at)',
  'CREATE INDEX IF NOT EXISTS idx_sched_notif_trigger_at '
      'ON scheduled_notifications(trigger_at)',
  'CREATE INDEX IF NOT EXISTS idx_quit_events_happened_at '
      'ON quit_events(happened_at)',
  'CREATE INDEX IF NOT EXISTS idx_suggestion_feedback_key '
      'ON suggestion_feedback(suggestion_key)',
  'CREATE INDEX IF NOT EXISTS idx_coach_briefings_day_epoch '
      'ON coach_briefings(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_daily_plans_day_epoch '
      'ON daily_plans(day_epoch)',
  'CREATE INDEX IF NOT EXISTS idx_weekly_plans_week_start '
      'ON weekly_plans(week_start_day)',
];

/// The foreign keys every table must carry at v10, as
/// (fromColumn, parentTable, parentColumn, onDelete) records.
/// Tables not listed here must have no foreign keys. This is the
/// checklist [AppDatabase.applyV10Schema] uses to detect pre-v10
/// tables that need rebuilding; it mirrors the REFERENCES clauses
/// in [lifeOsTableDdlByVersion] and the Drift definitions.
const Map<String, List<(String, String, String, String)>>
lifeOsExpectedForeignKeys = {
  'habit_logs': [('habit_id', 'habits', 'id', 'CASCADE')],
  'scheduled_notifications': [('task_id', 'tasks', 'id', 'SET NULL')],
  'path_steps': [('path_id', 'learning_paths', 'id', 'CASCADE')],
  'quiz_questions': [('path_id', 'learning_paths', 'id', 'CASCADE')],
  'quiz_attempts': [('path_id', 'learning_paths', 'id', 'CASCADE')],
  'study_logs': [('path_id', 'learning_paths', 'id', 'CASCADE')],
  'review_logs': [('step_id', 'path_steps', 'id', 'CASCADE')],
  'quit_habits': [
    ('replacement_habit_id', 'habits', 'id', 'SET NULL'),
    ('replacement_path_id', 'learning_paths', 'id', 'SET NULL'),
  ],
  'quit_events': [('quit_id', 'quit_habits', 'id', 'CASCADE')],
  'quit_rewards': [('quit_id', 'quit_habits', 'id', 'CASCADE')],
  'quit_screen_logs': [('quit_id', 'quit_habits', 'id', 'CASCADE')],
  'routine_items': [
    ('routine_id', 'routines', 'id', 'CASCADE'),
    ('exercise_id', 'exercises', 'id', 'CASCADE'),
  ],
  'workout_sessions': [('routine_id', 'routines', 'id', 'SET NULL')],
  'session_sets': [
    ('session_id', 'workout_sessions', 'id', 'CASCADE'),
    ('exercise_id', 'exercises', 'id', 'CASCADE'),
  ],
  'personal_records': [('exercise_id', 'exercises', 'id', 'CASCADE')],
  'goal_milestones': [('goal_id', 'goals', 'id', 'CASCADE')],
  'focus_sessions': [
    ('task_id', 'tasks', 'id', 'SET NULL'),
    ('project_id', 'projects', 'id', 'SET NULL'),
    ('goal_id', 'goals', 'id', 'SET NULL'),
  ],
};

@DriftDatabase(
  tables: [
    Profiles,
    Settings,
    Tasks,
    Habits,
    Goals,
    Projects,
    HabitLogs,
    ScheduledNotifications,
    CoachSessions,
    SuggestionFeedback,
    LearningPaths,
    PathSteps,
    QuizQuestions,
    QuizAttempts,
    StudyLogs,
    ReviewLogs,
    QuitHabits,
    QuitEvents,
    QuitRewards,
    QuitScreenLogs,
    Foods,
    FoodLogs,
    WeightLogs,
    WaterLogs,
    Exercises,
    Routines,
    RoutineItems,
    WorkoutSessions,
    SessionSets,
    PersonalRecords,
    GoalMilestones,
    CoachFollowUps,
    CoachBriefings,
    DailyPlans,
    WeeklyPlans,
    FocusSessions,
    FocusSettingsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Phase 1.2: the default executor is the conditional opener in
  /// `database_opener.dart` — native opens the SQLCipher-encrypted
  /// file (migrating a plaintext v1.0.0 database in place, key in
  /// secure storage, fail-closed on any key/cipher problem); web
  /// is the documented unencrypted preview. Opening is delayed
  /// until the first query, so a typed
  /// `DatabaseEncryptionException` surfaces from [ensureReady] at
  /// startup, where main.dart's guarded zone shows the friendly
  /// error page. Tests keep passing an explicit executor.
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ?? DatabaseConnection.delayed(openAppDatabaseConnection()),
      );

  AppDatabase.forTesting(super.executor);

  /// Still 10 after Phase 1.1: the schema did not change, only its
  /// definitions, snapshots, tests and the foreign-key convergence
  /// in [applyV10Schema]. Bumping the version would needlessly
  /// invalidate the backup importer's supported schema versions.
  @override
  int get schemaVersion => 15;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // Phase 3 (data safety): fail closed on downgrade. A
      // database written by a NEWER schema must never be opened
      // by this older build — silently running old code against
      // a newer shape is how rows get mangled. Nothing is
      // written before this check.
      final before = details.versionBefore;
      if (before != null && before > schemaVersion) {
        throw StateError(
          'Database schema v$before is newer than this build '
          '(v$schemaVersion). Refusing to open it with an older '
          'app version; update the app instead.',
        );
      }
      // Enforce foreign keys on every connection, so the
      // REFERENCES clauses actually constrain deletes instead of
      // being documentation. Note Drift runs this callback AFTER
      // onCreate/onUpgrade, so those callbacks enable the pragma
      // themselves before doing any work.
      await customStatement('PRAGMA foreign_keys = ON');
      // Phase 3: a committed transaction must survive the app
      // being killed / the phone losing power immediately after
      // saving. FULL synchronous is the crash-safe setting; the
      // write volume of a personal life-os is tiny.
      await customStatement('PRAGMA synchronous = FULL');
    },
    // onCreate builds the FULL current schema from the Drift
    // table definitions (all 37 tables + the v10 indexes). The
    // applyV* calls afterwards are idempotent no-ops that keep
    // fresh installs on exactly the same convergence path as
    // upgrades (orphan cleanup + foreign-key check). A fresh
    // install must never depend on ensureReady() being called
    // from main().
    onCreate: (Migrator m) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await m.createAll();
      await applyV2Schema();
      await applyV3Schema();
      await applyV4Schema();
      await applyV5Schema();
      await applyV6Schema();
      await applyV7Schema();
      await applyV8Schema();
      await applyV9Schema();
      await applyV10Schema();
      await applyV11Schema();
      await applyV12Schema();
      await applyV13Schema();
      await applyV14Schema();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from > to) {
        throw StateError(
          'Database schema v$from is newer than this build '
          '(v$to). Refusing to downgrade; update the app instead.',
        );
      }
      await customStatement('PRAGMA foreign_keys = ON');
      if (from < 2) {
        await applyV2Schema();
      }
      if (from < 3) {
        await applyV3Schema();
      }
      if (from < 4) {
        await applyV4Schema();
      }
      if (from < 5) {
        await applyV5Schema();
      }
      if (from < 6) {
        await applyV6Schema();
      }
      if (from < 7) {
        await applyV7Schema();
      }
      if (from < 8) {
        await applyV8Schema();
      }
      if (from < 9) {
        await applyV9Schema();
      }
      if (from < 10) {
        await applyV10Schema();
      }
      if (from < 11) {
        await applyV11Schema();
      }
      if (from < 12) {
        await applyV12Schema();
      }
      if (from < 13) {
        await applyV13Schema();
      }
      if (from < 14) {
        await applyV14Schema();
      }
      if (from < 15) {
        await applyV15Schema();
      }
    },
  );

  /// Runs the migration eagerly (drift otherwise migrates lazily) and
  /// applies the v2–v10 schemas idempotently, so a fresh install ends
  /// up with the same tables as an upgraded database, and an install
  /// that was already stamped v10 before its tables gained foreign
  /// keys converges via the rebuild in [applyV10Schema].
  /// Belt-and-braces only: onCreate already builds the full schema;
  /// this stays so an old database opened without a version bump
  /// still converges. Safe to call repeatedly; never drops data
  /// (the v10 orphan cleanup only removes child rows whose parent
  /// is already gone, and NULLs dangling nullable references).
  Future<void> ensureReady() async {
    await customSelect('SELECT 1').get();
    await applyV2Schema();
    await applyV3Schema();
    await applyV4Schema();
    await applyV5Schema();
    await applyV6Schema();
    await applyV7Schema();
    await applyV8Schema();
    await applyV9Schema();
    await applyV10Schema();
    await applyV11Schema();
    await applyV12Schema();
    await applyV13Schema();
    await applyV14Schema();
    await applyV15Schema();
  }

  /// v15 (1.5.0 commercial depth): notes gain folder/tags/pin;
  /// money gains per-category monthly budgets and debts /
  /// installments. Raw SQL, idempotent, never drops data; all
  /// inside the same encrypted DB + backup + deletion flows.
  Future<void> applyV15Schema() async {
    await _addColumnIfMissing(
      'life_notes',
      'folder',
      "TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'life_notes',
      'tags',
      "TEXT NOT NULL DEFAULT ''",
    );
    await _addColumnIfMissing(
      'life_notes',
      'pinned',
      'INTEGER NOT NULL DEFAULT 0',
    );
    await customStatement(
      'CREATE TABLE IF NOT EXISTS money_category_budgets ('
      'category TEXT NOT NULL PRIMARY KEY, '
      'monthly_limit_toman INTEGER NOT NULL '
      'CHECK (monthly_limit_toman > 0), '
      'updated_at INTEGER NOT NULL)',
    );
    await customStatement(
      'CREATE TABLE IF NOT EXISTS money_debts ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'title TEXT NOT NULL, '
      'total_toman INTEGER NOT NULL CHECK (total_toman > 0), '
      'paid_toman INTEGER NOT NULL DEFAULT 0 '
      'CHECK (paid_toman >= 0), '
      'due_at INTEGER, '
      'created_at INTEGER NOT NULL, '
      'updated_at INTEGER NOT NULL)',
    );
  }

  /// v14 (Pomodoro purpose/standalone): what a session is for
  /// (focus/study/work/exercise/reading/writing/language/music/
  /// meditation/custom + free-text label) on the session row,
  /// and the user's default purpose on the settings row.
  /// Existing rows default to 'focus' — exactly what they were.
  /// Raw SQL, idempotent, never drops data; the columns ride the
  /// generic SELECT * backup dump like every other column.
  Future<void> applyV14Schema() async {
    await _addColumnIfMissing(
      'focus_sessions',
      'purpose',
      "TEXT NOT NULL DEFAULT 'focus'",
    );
    await _addColumnIfMissing('focus_sessions', 'purpose_label', 'TEXT');
    await _addColumnIfMissing(
      'focus_settings',
      'default_purpose',
      "TEXT NOT NULL DEFAULT 'focus'",
    );
    await _addColumnIfMissing(
      'focus_settings',
      'default_purpose_label',
      'TEXT',
    );
  }

  /// v13 (complete Pomodoro): interruption log (internal/external,
  /// Cirillo), void reason on sessions, strict-mode + vibrate
  /// settings, explicit per-task pomodoro estimate. Raw SQL,
  /// idempotent, never drops data; same encrypted DB + backup.
  Future<void> applyV13Schema() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS focus_interruptions (
        id TEXT NOT NULL PRIMARY KEY,
        session_id TEXT REFERENCES focus_sessions(id) ON DELETE SET NULL,
        kind TEXT NOT NULL DEFAULT 'internal',
        note TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL,
        deleted_at INTEGER
      )''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_focus_interruptions_session '
      'ON focus_interruptions (session_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_focus_interruptions_created '
      'ON focus_interruptions (created_at)',
    );
    await _addColumnIfMissing('focus_sessions', 'void_reason', 'TEXT');
    await _addColumnIfMissing(
      'focus_settings',
      'strict_mode',
      'INTEGER NOT NULL DEFAULT 0',
    );
    await _addColumnIfMissing(
      'focus_settings',
      'vibrate_on_end',
      'INTEGER NOT NULL DEFAULT 1',
    );
    await _addColumnIfMissing('tasks', 'estimated_pomodoros', 'INTEGER');
  }

  /// v12 (superapp P0 notes & journal): the user's own words.
  /// Raw-SQL table, idempotent, never drops data; inside the
  /// same encrypted database, backup, export and deletion.
  Future<void> applyV12Schema() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS life_notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        is_journal INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_life_notes_updated_at '
      'ON life_notes (updated_at DESC)',
    );
  }

  /// v11 (superapp money module): the personal money ledger.
  /// Raw-SQL table (no Drift codegen dependency for this stage);
  /// idempotent, never drops data. Rows live in the same
  /// encrypted database and inside the encrypted backup.
  Future<void> applyV11Schema() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS money_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kind TEXT NOT NULL CHECK (kind IN ('income', 'expense')),
        amount_toman INTEGER NOT NULL CHECK (amount_toman > 0),
        category TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        occurred_at INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )''');
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_money_occurred_at '
      'ON money_transactions (occurred_at DESC)',
    );
  }

  /// Creates the tables and columns introduced in [version] if they
  /// are missing. Safe to call repeatedly; never drops or rewrites
  /// existing data.
  Future<void> _applyVersionSchema(int version) async {
    for (final ddl in lifeOsTableDdlByVersion[version] ?? const <String>[]) {
      await customStatement(
        ddl.replaceFirst('CREATE TABLE ', 'CREATE TABLE IF NOT EXISTS '),
      );
    }
    for (final (table, column, definition)
        in lifeOsColumnsByVersion[version] ??
            const <(String, String, String)>[]) {
      await _addColumnIfMissing(table, column, definition);
    }
  }

  /// v2 tables and columns. Safe to call repeatedly.
  Future<void> applyV2Schema() => _applyVersionSchema(2);

  /// v3 tables and columns. Safe to call repeatedly.
  Future<void> applyV3Schema() => _applyVersionSchema(3);

  /// v4 tables (Phase 4: learning). Safe to call repeatedly.
  Future<void> applyV4Schema() => _applyVersionSchema(4);

  /// v5 tables (Quit Tracker). Safe to call repeatedly.
  Future<void> applyV5Schema() => _applyVersionSchema(5);

  /// v6 tables (Nutrition Core, 5-الف). Safe to call repeatedly.
  Future<void> applyV6Schema() => _applyVersionSchema(6);

  /// v7 tables (Fitness Core, 6-الف). Safe to call repeatedly.
  Future<void> applyV7Schema() => _applyVersionSchema(7);

  /// v8 tables and columns (Super Core, Phase A). Safe to call
  /// repeatedly.
  Future<void> applyV8Schema() => _applyVersionSchema(8);

  /// v9 tables (Focus Core, Pomodoro, 6-الف). Safe to call
  /// repeatedly.
  Future<void> applyV9Schema() => _applyVersionSchema(9);

  /// v10 data-layer hardening. Safe to call repeatedly; this is the
  /// convergence point that makes every install — fresh, upgraded
  /// from any older version, or already stamped v10 by the previous
  /// release — end up with the identical schema.
  ///
  /// * Indexes on every filtered column ([lifeOsV10IndexDdl]).
  /// * Orphan cleanup: child rows whose parent no longer exists
  ///   are deleted when their foreign key is ON DELETE CASCADE
  ///   (there is no parent to reattach them to), and dangling
  ///   nullable references are NULLed instead of deleting the row
  ///   (a task/focus session/notification outlives its goal/task).
  ///   Defensive `NOT EXISTS` checks — nothing with a live parent
  ///   is touched.
  /// * Foreign-key rebuild: pre-v10 tables have no REFERENCES
  ///   clauses and SQLite cannot add them in place, so any table
  ///   whose live foreign keys differ from
  ///   [lifeOsExpectedForeignKeys] is rebuilt with the canonical
  ///   DDL, preserving every row. See
  ///   [_rebuildTablesWithMissingForeignKeys].
  /// * `food_logs.food_id` deliberately has NO foreign key:
  ///   `food_name_snapshot` exists precisely so a log survives its
  ///   food's deletion, and food rows are soft-deleted anyway.
  ///
  /// Precondition: the v2–v9 tables exist (onCreate/onUpgrade/
  /// ensureReady guarantee this ordering).
  /// Settings key marking that the one-time v10 convergence
  /// (orphan cleanup + foreign-key rebuild) has completed.
  static const String v10ConvergedSettingKey = 'schema_v10_converged';

  Future<bool> _v10AlreadyConverged() async {
    final table = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name = 'settings'",
    ).get();
    if (table.isEmpty) return false;
    final rows = await customSelect(
      'SELECT value FROM settings WHERE key = ?',
      variables: [Variable.withString(v10ConvergedSettingKey)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<void> applyV10Schema() async {
    for (final sql in lifeOsV10IndexDdl) {
      await customStatement(sql);
    }

    // Phase 3 (data safety): orphan cleanup DELETES rows, so it
    // must not run silently on every startup forever. It runs
    // until the first successful v10 convergence and is then
    // gated off by a settings marker. With foreign keys enforced
    // afterwards, new orphans cannot be created through the app;
    // a restored backup either carries the marker (and its rows
    // passed FK checks on insert) or does not (and gets exactly
    // one cleanup pass). Indexes above stay idempotent.
    if (await _v10AlreadyConverged()) return;

    // Orphan cleanup, CASCADE children first (parents are never
    // deleted here). path_steps goes before review_logs so review
    // logs of a removed step are caught by their own check below.
    const orphanDeletes = [
      'DELETE FROM habit_logs WHERE NOT EXISTS '
          '(SELECT 1 FROM habits h WHERE h.id = habit_logs.habit_id)',
      'DELETE FROM path_steps WHERE NOT EXISTS '
          '(SELECT 1 FROM learning_paths p WHERE p.id = '
          'path_steps.path_id)',
      'DELETE FROM quiz_questions WHERE NOT EXISTS '
          '(SELECT 1 FROM learning_paths p WHERE p.id = '
          'quiz_questions.path_id)',
      'DELETE FROM quiz_attempts WHERE NOT EXISTS '
          '(SELECT 1 FROM learning_paths p WHERE p.id = '
          'quiz_attempts.path_id)',
      'DELETE FROM study_logs WHERE NOT EXISTS '
          '(SELECT 1 FROM learning_paths p WHERE p.id = '
          'study_logs.path_id)',
      'DELETE FROM review_logs WHERE NOT EXISTS '
          '(SELECT 1 FROM path_steps s WHERE s.id = review_logs.step_id)',
      'DELETE FROM quit_events WHERE NOT EXISTS '
          '(SELECT 1 FROM quit_habits q WHERE q.id = '
          'quit_events.quit_id)',
      'DELETE FROM quit_rewards WHERE NOT EXISTS '
          '(SELECT 1 FROM quit_habits q WHERE q.id = '
          'quit_rewards.quit_id)',
      'DELETE FROM quit_screen_logs WHERE NOT EXISTS '
          '(SELECT 1 FROM quit_habits q WHERE q.id = '
          'quit_screen_logs.quit_id)',
      'DELETE FROM routine_items WHERE NOT EXISTS '
          '(SELECT 1 FROM routines r WHERE r.id = '
          'routine_items.routine_id) OR NOT EXISTS '
          '(SELECT 1 FROM exercises e WHERE e.id = '
          'routine_items.exercise_id)',
      'DELETE FROM session_sets WHERE NOT EXISTS '
          '(SELECT 1 FROM workout_sessions s WHERE s.id = '
          'session_sets.session_id) OR NOT EXISTS '
          '(SELECT 1 FROM exercises e WHERE e.id = '
          'session_sets.exercise_id)',
      'DELETE FROM personal_records WHERE NOT EXISTS '
          '(SELECT 1 FROM exercises e WHERE e.id = '
          'personal_records.exercise_id)',
      'DELETE FROM goal_milestones WHERE NOT EXISTS '
          '(SELECT 1 FROM goals g WHERE g.id = '
          'goal_milestones.goal_id)',
    ];
    for (final sql in orphanDeletes) {
      await customStatement(sql);
    }
    // Dangling nullable references: NULL them instead of deleting
    // the row, matching the ON DELETE SET NULL foreign keys (and,
    // for the plain tasks columns, preserving the task itself).
    const orphanNulls = [
      'UPDATE scheduled_notifications SET task_id = NULL '
          'WHERE task_id IS NOT NULL AND NOT EXISTS '
          '(SELECT 1 FROM tasks t WHERE t.id = '
          'scheduled_notifications.task_id)',
      'UPDATE workout_sessions SET routine_id = NULL '
          'WHERE routine_id IS NOT NULL AND NOT EXISTS '
          '(SELECT 1 FROM routines r WHERE r.id = '
          'workout_sessions.routine_id)',
      'UPDATE focus_sessions SET task_id = NULL '
          'WHERE task_id IS NOT NULL AND NOT EXISTS '
          '(SELECT 1 FROM tasks t WHERE t.id = focus_sessions.task_id)',
      'UPDATE focus_sessions SET project_id = NULL '
          'WHERE project_id IS NOT NULL AND NOT EXISTS '
          '(SELECT 1 FROM projects p WHERE p.id = '
          'focus_sessions.project_id)',
      'UPDATE focus_sessions SET goal_id = NULL '
          'WHERE goal_id IS NOT NULL AND NOT EXISTS '
          '(SELECT 1 FROM goals g WHERE g.id = focus_sessions.goal_id)',
      'UPDATE tasks SET goal_id = NULL WHERE goal_id IS NOT NULL '
          'AND NOT EXISTS '
          '(SELECT 1 FROM goals g WHERE g.id = tasks.goal_id)',
      'UPDATE tasks SET project_id = NULL WHERE project_id IS NOT NULL '
          'AND NOT EXISTS '
          '(SELECT 1 FROM projects p WHERE p.id = tasks.project_id)',
      'UPDATE tasks SET milestone_id = NULL WHERE milestone_id IS NOT NULL '
          'AND NOT EXISTS '
          '(SELECT 1 FROM goal_milestones m WHERE m.id = '
          'tasks.milestone_id)',
      'UPDATE quit_habits SET replacement_habit_id = NULL '
          'WHERE replacement_habit_id IS NOT NULL AND NOT EXISTS '
          '(SELECT 1 FROM habits h WHERE h.id = '
          'quit_habits.replacement_habit_id)',
      'UPDATE quit_habits SET replacement_path_id = NULL '
          'WHERE replacement_path_id IS NOT NULL AND NOT EXISTS '
          '(SELECT 1 FROM learning_paths p WHERE p.id = '
          'quit_habits.replacement_path_id)',
    ];
    for (final sql in orphanNulls) {
      await customStatement(sql);
    }

    await _rebuildTablesWithMissingForeignKeys();

    // Rebuilding a table drops its indexes; recreate any that went
    // away (the rest are IF NOT EXISTS no-ops).
    for (final sql in lifeOsV10IndexDdl) {
      await customStatement(sql);
    }

    // Mark convergence complete so later startups skip the
    // destructive cleanup above. Written last: if anything above
    // threw, the next launch retries the whole convergence.
    final settingsTable = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name = 'settings'",
    ).get();
    if (settingsTable.isNotEmpty) {
      await customStatement(
        'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
        [v10ConvergedSettingKey, '1'],
      );
    }
  }

  /// Tables whose live foreign keys do not exactly match
  /// [lifeOsExpectedForeignKeys] (missing table counts as mismatch
  /// only if it exists without the keys; a nonexistent table yields
  /// an empty pragma result and is reported too, so callers must
  /// create the v2–v9 tables first).
  Future<List<String>> _tablesNeedingForeignKeyRebuild() async {
    final needing = <String>[];
    for (final entry in lifeOsExpectedForeignKeys.entries) {
      final rows = await customSelect(
        'PRAGMA foreign_key_list(${entry.key})',
      ).get();
      final actual = rows
          .map(
            (r) => (
              r.read<String>('from'),
              r.read<String>('table'),
              r.readNullable<String>('to') ?? 'id',
              r.read<String>('on_delete').toUpperCase(),
            ),
          )
          .toSet();
      final expected = entry.value.toSet();
      if (actual.length != expected.length || !actual.containsAll(expected)) {
        needing.add(entry.key);
      }
    }
    return needing;
  }

  /// Rebuilds every table whose foreign keys are missing or wrong
  /// (the pre-v10 shape) with its canonical DDL, preserving all
  /// rows. No-op when the schema already matches, which is the
  /// steady state after the first convergence.
  ///
  /// The rebuild must run with `PRAGMA foreign_keys = OFF`: with
  /// enforcement ON, renaming a parent table rewrites the
  /// REFERENCES clauses of its children to the temporary name and
  /// dropping the old table cascade-deletes child rows. The pragma
  /// is a no-op inside a transaction, so it is toggled before
  /// BEGIN and verified; if it cannot be turned off (the caller is
  /// already inside a transaction with enforcement ON) this throws
  /// instead of risking data loss. All rebuilds plus a
  /// `foreign_key_check` run in one transaction: any failure rolls
  /// everything back to the pre-rebuild schema.
  Future<void> _rebuildTablesWithMissingForeignKeys() async {
    final toRebuild = await _tablesNeedingForeignKeyRebuild();
    if (toRebuild.isEmpty) return;

    final canonicalDdl = <String, String>{};
    for (final statements in lifeOsTableDdlByVersion.values) {
      for (final ddl in statements) {
        final name = RegExp(r'CREATE TABLE (\w+)').firstMatch(ddl)?.group(1);
        if (name != null) canonicalDdl[name] = ddl;
      }
    }

    await customStatement('PRAGMA foreign_keys = OFF');
    // Renaming a parent table must not rewrite child FK
    // references to the temporary rebuild name (focus_interruptions
    // -> focus_sessions is the v13 case): legacy_alter_table keeps
    // references pointing at the canonical name, which the rebuilt
    // table takes immediately after.
    await customStatement('PRAGMA legacy_alter_table = ON');
    try {
      final pragma = await customSelect('PRAGMA foreign_keys').getSingle();
      if (pragma.read<int>('foreign_keys') != 0) {
        throw StateError(
          'Cannot rebuild tables $toRebuild to add foreign keys: '
          'PRAGMA foreign_keys could not be turned OFF (applyV10Schema '
          'was called inside a transaction with enforcement ON). '
          'Refusing to rebuild with enforcement ON, which could '
          'cascade-delete child rows.',
        );
      }
      await transaction(() async {
        for (final table in toRebuild) {
          await _rebuildTable(table, canonicalDdl[table]!);
        }
        final violations = await customSelect('PRAGMA foreign_key_check').get();
        if (violations.isNotEmpty) {
          throw StateError(
            'Foreign-key rebuild of $toRebuild left '
            '${violations.length} violation(s); rolling back.',
          );
        }
      });
    } finally {
      await customStatement('PRAGMA legacy_alter_table = OFF');
      await customStatement('PRAGMA foreign_keys = ON');
    }
  }

  /// One table rebuild: rename the old table aside, create the
  /// canonical table, copy the shared columns, drop the old table.
  /// Refuses (throwing, so the surrounding transaction rolls back)
  /// if the live table has columns the canonical schema does not
  /// know about — copying a subset would silently drop that data.
  Future<void> _rebuildTable(String table, String canonicalDdl) async {
    final info = await customSelect('PRAGMA table_info($table)').get();
    final existingColumns = info.map((r) => r.read<String>('name')).toList();
    final canonicalColumns = allTables
        .firstWhere((t) => t.actualTableName == table)
        .$columns
        .map((c) => c.name)
        .toList();
    final unknown = existingColumns
        .where((c) => !canonicalColumns.contains(c))
        .toList();
    if (unknown.isNotEmpty) {
      throw StateError(
        'Cannot rebuild table $table: it has unknown column(s) '
        '$unknown that are not in the canonical schema. Refusing '
        'to drop their data.',
      );
    }
    final sharedColumns = canonicalColumns
        .where(existingColumns.contains)
        .join(', ');
    final oldName = '${table}__lifeos_rebuild_old';
    await customStatement('ALTER TABLE $table RENAME TO $oldName');
    await customStatement(canonicalDdl);
    await customStatement(
      'INSERT INTO $table ($sharedColumns) '
      'SELECT $sharedColumns FROM $oldName',
    );
    await customStatement('DROP TABLE $oldName');
  }

  /// True when the v10 schema is fully present (used by tests):
  /// v9 schema + the v10 indexes + every expected foreign key
  /// (i.e. the foreign-key convergence has happened, not just the
  /// version stamp).
  Future<bool> hasV10Schema() async {
    if (!await hasV9Schema()) return false;
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'index' "
      "AND name LIKE 'idx_%'",
    ).get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    for (final name in [
      'idx_tasks_deleted_at',
      'idx_habit_logs_habit_id',
      'idx_habit_logs_day_epoch',
      'idx_sched_notif_task_id',
      'idx_sched_notif_trigger_at',
      'idx_focus_sessions_started_at',
      'idx_focus_sessions_task_id',
      'idx_session_sets_session_id',
      'idx_routine_items_routine_id',
      'idx_goal_milestones_goal_id',
      'idx_quit_events_quit_id',
      'idx_food_logs_day_epoch',
      'idx_path_steps_path_id',
    ]) {
      if (!names.contains(name)) return false;
    }
    return (await _tablesNeedingForeignKeyRebuild()).isEmpty;
  }

  /// True when the v9 schema is fully present (used by tests).
  Future<bool> hasV9Schema() async {
    if (!await hasV8Schema()) return false;
    final tables = await tableNames();
    for (final name in ['focus_sessions', 'focus_settings']) {
      if (!tables.contains(name)) return false;
    }
    return true;
  }

  /// True when the v8 schema is fully present (used by tests).
  Future<bool> hasV8Schema() async {
    if (!await hasV7Schema()) return false;
    final tables = await tableNames();
    for (final name in [
      'goal_milestones',
      'coach_follow_ups',
      'coach_briefings',
      'daily_plans',
      'weekly_plans',
    ]) {
      if (!tables.contains(name)) return false;
    }
    for (final spec in {
      'goals': ['horizon', 'parent_id', 'domain'],
      'tasks': ['milestone_id'],
      'habits': ['domain'],
      'learning_paths': ['domain'],
    }.entries) {
      final rows = await customSelect('PRAGMA table_info(${spec.key})').get();
      final names = rows.map((r) => r.read<String>('name')).toSet();
      if (!names.containsAll(spec.value)) return false;
    }
    return true;
  }

  /// True when the v7 schema is fully present (used by tests).
  Future<bool> hasV7Schema() async {
    if (!await hasV6Schema()) return false;
    final tables = await tableNames();
    for (final name in [
      'exercises',
      'routines',
      'routine_items',
      'workout_sessions',
      'session_sets',
      'personal_records',
    ]) {
      if (!tables.contains(name)) return false;
    }
    return true;
  }

  /// True when the v6 schema is fully present (used by tests).
  Future<bool> hasV6Schema() async {
    if (!await hasV5Schema()) return false;
    final tables = await tableNames();
    for (final name in ['foods', 'food_logs', 'weight_logs', 'water_logs']) {
      if (!tables.contains(name)) return false;
    }
    return true;
  }

  /// True when the v5 schema is fully present (used by tests).
  Future<bool> hasV5Schema() async {
    if (!await hasV4Schema()) return false;
    final tables = await tableNames();
    for (final name in [
      'quit_habits',
      'quit_events',
      'quit_rewards',
      'quit_screen_logs',
    ]) {
      if (!tables.contains(name)) return false;
    }
    return true;
  }

  /// True when the v4 schema is fully present (used by tests).
  Future<bool> hasV4Schema() async {
    if (!await hasV3Schema()) return false;
    final tables = await tableNames();
    for (final name in [
      'learning_paths',
      'path_steps',
      'quiz_questions',
      'quiz_attempts',
      'study_logs',
      'review_logs',
    ]) {
      if (!tables.contains(name)) return false;
    }
    return true;
  }

  /// True when the v3 schema is fully present (used by tests).
  Future<bool> hasV3Schema() async {
    if (!await hasV2Schema()) return false;
    final tables = await tableNames();
    for (final name in ['coach_sessions', 'suggestion_feedback']) {
      if (!tables.contains(name)) return false;
    }
    final rows = await customSelect('PRAGMA table_info(tasks)').get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    return names.containsAll(['estimated_minutes', 'goal_id']);
  }

  Future<void> _addColumnIfMissing(
    String table,
    String column,
    String definition,
  ) async {
    final rows = await customSelect('PRAGMA table_info($table)').get();
    final exists = rows.any((row) => row.read<String>('name') == column);
    if (!exists) {
      await customStatement(
        'ALTER TABLE $table ADD COLUMN $column $definition',
      );
    }
  }

  /// True when the v2 schema is fully present (used by tests).
  Future<bool> hasV2Schema() async {
    final tables = await tableNames();
    for (final name in ['projects', 'habit_logs', 'scheduled_notifications']) {
      if (!tables.contains(name)) return false;
    }
    for (final spec in {
      'tasks': ['project_id', 'completed_at', 'notify_minutes_before'],
      'habits': ['target_per_week', 'reminder_minutes'],
    }.entries) {
      final rows = await customSelect('PRAGMA table_info(${spec.key})').get();
      final names = rows.map((r) => r.read<String>('name')).toSet();
      if (!names.containsAll(spec.value)) return false;
    }
    return true;
  }

  Future<Profile?> getLocalProfile() =>
      (select(profiles)..limit(1)).getSingleOrNull();

  Future<void> upsertProfile(ProfilesCompanion entry) =>
      into(profiles).insertOnConflictUpdate(entry);

  /// Live (non-deleted) counts, from the real database.
  Future<({int tasks, int habits, int goals})> counts() async {
    final t = await customSelect(
      'SELECT COUNT(*) AS c FROM tasks WHERE deleted_at IS NULL',
    ).getSingle();
    final h = await customSelect(
      'SELECT COUNT(*) AS c FROM habits WHERE deleted_at IS NULL',
    ).getSingle();
    final g = await customSelect(
      'SELECT COUNT(*) AS c FROM goals WHERE deleted_at IS NULL',
    ).getSingle();
    return (
      tasks: t.read<int>('c'),
      habits: h.read<int>('c'),
      goals: g.read<int>('c'),
    );
  }

  Future<List<String>> tableNames() async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
    ).get();
    return rows.map((r) => r.read<String>('name')).toList();
  }

  /// Deletes all local rows (used by "delete local data" in Settings).
  /// One transaction: a partial wipe must never happen.
  /// Children are deleted before parents, so the foreign keys
  /// (enforced via `PRAGMA foreign_keys = ON`) never block the wipe.
  Future<void> deleteAllLocalData() async {
    // Make sure the full schema exists before deleting from the
    // later tables (a database opened without ensureReady may only
    // have run its migration).
    await ensureReady();
    await transaction(() async {
      await customStatement('DELETE FROM life_notes');
      await customStatement('DELETE FROM money_transactions');
      await customStatement('DELETE FROM money_category_budgets');
      await customStatement('DELETE FROM money_debts');
      await customStatement('DELETE FROM session_sets');
      await customStatement('DELETE FROM routine_items');
      await customStatement('DELETE FROM workout_sessions');
      await customStatement('DELETE FROM personal_records');
      await customStatement('DELETE FROM food_logs');
      await customStatement('DELETE FROM quit_events');
      await customStatement('DELETE FROM quit_rewards');
      await customStatement('DELETE FROM quit_screen_logs');
      await customStatement('DELETE FROM review_logs');
      await customStatement('DELETE FROM study_logs');
      await customStatement('DELETE FROM quiz_attempts');
      await customStatement('DELETE FROM quiz_questions');
      await customStatement('DELETE FROM path_steps');
      await customStatement('DELETE FROM habit_logs');
      await customStatement('DELETE FROM scheduled_notifications');
      await customStatement('DELETE FROM focus_interruptions');
      await customStatement('DELETE FROM focus_sessions');
      await customStatement('DELETE FROM focus_settings');
      await customStatement('DELETE FROM goal_milestones');
      await customStatement('DELETE FROM coach_follow_ups');
      await customStatement('DELETE FROM coach_briefings');
      await customStatement('DELETE FROM daily_plans');
      await customStatement('DELETE FROM weekly_plans');
      await customStatement('DELETE FROM coach_sessions');
      await customStatement('DELETE FROM suggestion_feedback');
      await customStatement('DELETE FROM learning_paths');
      await customStatement('DELETE FROM quit_habits');
      await customStatement('DELETE FROM foods');
      await customStatement('DELETE FROM weight_logs');
      await customStatement('DELETE FROM water_logs');
      await customStatement('DELETE FROM exercises');
      await customStatement('DELETE FROM routines');
      await customStatement('DELETE FROM projects');
      await delete(settings).go();
      await delete(profiles).go();
      await delete(tasks).go();
      await delete(habits).go();
      await delete(goals).go();
    });
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('AppDatabase must be overridden in main()');
});
