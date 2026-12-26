import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/context/coach_domain.dart';
import 'package:personal_life_os/core/context/user_context_builder.dart';
import 'package:personal_life_os/core/goals/goal_horizons.dart';
import 'package:personal_life_os/core/modules/module_registry.dart';
import 'package:personal_life_os/core/navigation/nav_model.dart';
import 'package:personal_life_os/core/quit/quit_logic.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/coach/coach_repository.dart';
import 'package:personal_life_os/features/fitness/fitness_repository.dart';
import 'package:personal_life_os/features/goals/goal_repository.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/learning/learning_repository.dart';
import 'package:personal_life_os/features/nutrition/nutrition_repository.dart';
import 'package:personal_life_os/features/quit/quit_repository.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

AppDatabase openTestDb() => AppDatabase.forTesting(NativeDatabase.memory());

/// Minimal [QueryExecutorUser] for seeding a raw database file with
/// plain SQL: drift 2.31 refuses every operation on a raw executor
/// until [QueryExecutor.ensureOpen] has run ("Tried to run an
/// operation without first calling QueryExecutor.ensureOpen()").
/// The seed user runs no migration — the schema is created with raw
/// SQL below — its [schemaVersion] only stamps PRAGMA user_version
/// on a fresh file, which the seed then re-asserts explicitly.
class _SeedUser implements QueryExecutorUser {
  const _SeedUser(this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

void main() {
  // Repositories now read the app language from
  // SharedPreferences (localized display names), which needs
  // the services binding + a mock store even in plain tests.
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({'app_language': 'fa'});
  });

  group('GoalHorizon', () {
    test('storage round-trips for all five horizons', () {
      for (final h in GoalHorizon.values) {
        expect(GoalHorizonData.fromStorage(h.storage), h);
      }
      expect(GoalHorizonData.fromStorage(null), isNull);
      expect(GoalHorizonData.fromStorage('nope'), isNull);
    });

    test('faLabels are Persian and days grow with the horizon', () {
      expect(GoalHorizon.daily.faLabel, 'روزانه');
      expect(GoalHorizon.weekly.faLabel, 'هفتگی');
      expect(GoalHorizon.monthly.faLabel, 'ماهانه');
      expect(GoalHorizon.quarterly.faLabel, 'فصلی');
      expect(GoalHorizon.yearly.faLabel, 'سالانه');
      expect(
        [
          GoalHorizon.daily.days,
          GoalHorizon.weekly.days,
          GoalHorizon.monthly.days,
          GoalHorizon.quarterly.days,
          GoalHorizon.yearly.days,
        ],
        [1, 7, 30, 90, 365],
      );
    });

    test('horizonForTargetDate classifies by days out', () {
      final now = DateTime(2026, 11, 12, 10);
      expect(horizonForTargetDate(DateTime(2026, 11, 12), now: now),
          GoalHorizon.daily);
      expect(horizonForTargetDate(DateTime(2026, 11, 13), now: now),
          GoalHorizon.daily);
      expect(horizonForTargetDate(DateTime(2026, 11, 19), now: now),
          GoalHorizon.weekly);
      expect(horizonForTargetDate(DateTime(2026, 11, 20), now: now),
          GoalHorizon.monthly);
      expect(horizonForTargetDate(DateTime(2026, 12, 13), now: now),
          GoalHorizon.monthly);
      expect(horizonForTargetDate(DateTime(2027, 1, 15), now: now),
          GoalHorizon.quarterly);
      expect(horizonForTargetDate(DateTime(2027, 11, 12), now: now),
          GoalHorizon.yearly);
      // Past dates are daily — never a longer horizon by accident.
      expect(horizonForTargetDate(DateTime(2026, 11, 1), now: now),
          GoalHorizon.daily);
    });

    test('horizonWindow starts today and spans the horizon days', () {
      final now = DateTime(2026, 11, 12, 10, 30);
      final window = horizonWindow(GoalHorizon.weekly, now: now);
      expect(window.start, DateTime(2026, 11, 12));
      expect(window.end, DateTime(2026, 11, 19));
    });
  });

  group('aggregateGoalProgress', () {
    test('empty goal is 0, never 100% by default', () {
      expect(
        aggregateGoalProgress(
          milestones: const [],
          totalTasks: 0,
          completedTasks: 0,
        ),
        0.0,
      );
    });

    test('tasks only: done / total', () {
      expect(
        aggregateGoalProgress(
          milestones: const [],
          totalTasks: 4,
          completedTasks: 3,
        ),
        0.75,
      );
    });

    test('milestones only: mean of milestone fractions', () {
      final milestones = [
        const GoalMilestone(
          id: 'm1',
          goalId: 'g',
          title: 'الف',
          targetValue: 100,
          currentValue: 50,
        ),
        const GoalMilestone(
          id: 'm2',
          goalId: 'g',
          title: 'ب',
          targetValue: 10,
          currentValue: 10,
        ),
      ];
      expect(
        aggregateGoalProgress(
          milestones: milestones,
          totalTasks: 0,
          completedTasks: 0,
        ),
        0.75,
      );
    });

    test('both sides: plain average of the two fractions', () {
      final milestones = [
        const GoalMilestone(
          id: 'm1',
          goalId: 'g',
          title: 'الف',
          targetValue: 100,
          currentValue: 40,
        ),
      ];
      expect(
        aggregateGoalProgress(
          milestones: milestones,
          totalTasks: 2,
          completedTasks: 1,
        ),
        closeTo(0.45, 0.0001),
      );
    });

    test('over-target progress clamps to 1', () {
      final milestones = [
        const GoalMilestone(
          id: 'm1',
          goalId: 'g',
          title: 'الف',
          targetValue: 10,
          currentValue: 25,
        ),
      ];
      expect(
        aggregateGoalProgress(
          milestones: milestones,
          totalTasks: 0,
          completedTasks: 0,
        ),
        1.0,
      );
    });

    test('a milestone with no positive target counts as 0', () {
      const bad = GoalMilestone(
        id: 'm1',
        goalId: 'g',
        title: 'الف',
        targetValue: 0,
        currentValue: 5,
      );
      expect(bad.fraction, 0.0);
      expect(
        aggregateGoalProgress(
          milestones: const [bad],
          totalTasks: 0,
          completedTasks: 0,
        ),
        0.0,
      );
    });
  });

  group('decomposeMilestone', () {
    test('splits a target into equal measurable chunks', () {
      const milestone = GoalMilestone(
        id: 'm1',
        goalId: 'g',
        title: 'خواندن کتاب',
        targetValue: 100,
      );
      final drafts = decomposeMilestone(milestone, chunks: 4);
      expect(drafts.length, 4);
      expect(drafts.map((d) => d.targetValue), [25.0, 25.0, 25.0, 25.0]);
      expect(drafts.map((d) => d.position), [0, 1, 2, 3]);
      expect(drafts.every((d) => d.milestoneId == 'm1'), isTrue);
      expect(drafts.first.title, contains('خواندن کتاب'));
      expect(drafts.first.title, contains('۱ از ۴'));
    });

    test('one chunk is the whole milestone', () {
      const milestone = GoalMilestone(
        id: 'm1',
        goalId: 'g',
        title: 'الف',
        targetValue: 60,
      );
      final drafts = decomposeMilestone(milestone, chunks: 1);
      expect(drafts.length, 1);
      expect(drafts.first.targetValue, 60.0);
    });

    test('invalid chunk count throws', () {
      const milestone = GoalMilestone(
        id: 'm1',
        goalId: 'g',
        title: 'الف',
        targetValue: 10,
      );
      expect(() => decomposeMilestone(milestone, chunks: 0),
          throwsArgumentError);
    });

    test('a milestone with no positive target cannot be split', () {
      const milestone = GoalMilestone(
        id: 'm1',
        goalId: 'g',
        title: 'الف',
        targetValue: 0,
      );
      expect(() => decomposeMilestone(milestone), throwsArgumentError);
    });
  });

  group('milestone validation', () {
    test('empty title and non-positive target are rejected', () {
      expect(validateMilestoneTitle('  '), isNotNull);
      expect(validateMilestoneTitle('خواندن'), isNull);
      expect(validateMilestoneTarget(0), isNotNull);
      expect(validateMilestoneTarget(-5), isNotNull);
      expect(validateMilestoneTarget(10), isNull);
    });
  });

  group('CoachDomain', () {
    test('storage round-trips and labels are Persian', () {
      for (final d in CoachDomain.values) {
        expect(CoachDomainData.fromStorage(d.storage), d);
        expect(d.faLabel.isNotEmpty, isTrue);
      }
      expect(CoachDomainData.fromStorage(null), isNull);
      expect(CoachDomain.fitness.faLabel, 'ورزش');
      expect(CoachDomain.sleep.faLabel, 'خواب');
    });
  });

  group('ModuleRegistry', () {
    test('registers every module (1.5.0 single source)', () {
      final registry = ModuleRegistry();
      expect(registry.all.length, 19);
      expect(
        registry.all.map((m) => m.id),
        [
          'overview', 'home', 'planHub', 'tasks', 'calendar',
          'goals', 'focus', 'money', 'notes', 'gardenHub',
          'habits', 'quit', 'healthHub', 'fitness', 'nutrition',
          'meHub', 'learning', 'coach', 'settings',
        ],
      );
    });

    test('groups match nav_model exactly', () {
      final registry = ModuleRegistry();
      expect(
        registry.byGroup(MobileNavGroup.health).map((m) => m.id),
        ['healthHub', 'fitness', 'nutrition'],
      );
      expect(registry.byGroup(MobileNavGroup.today).length, 2);
      // Every NavPage registered exactly once.
      expect(
        registry.all.map((m) => m.page).toSet().length,
        registry.all.length,
      );
    });

    test('byId, byDomain and byCoach resolve', () {
      final registry = ModuleRegistry();
      expect(registry.byId('nutrition')?.title, 'تغذیه');
      expect(registry.byId('nope'), isNull);
      expect(
        registry.byDomain(CoachDomain.fitness).map((m) => m.id),
        ['fitness'],
      );
      expect(
        registry.byDomain(CoachDomain.water).map((m) => m.id),
        ['nutrition'],
      );
      expect(
        registry.byCoach('central').map((m) => m.id),
        containsAll(['home', 'tasks', 'coach', 'nutrition']),
      );
    });

    test('hide/show only affects the visible view, never the data', () {
      final registry = ModuleRegistry();
      registry.hide('quit');
      expect(registry.visible.map((m) => m.id), isNot(contains('quit')));
      expect(registry.byId('quit'), isNotNull);
      expect(registry.isVisible('quit'), isFalse);
      registry.hide('nope'); // unknown ids are ignored
      expect(registry.visible.length, 18);
      registry.show('quit');
      expect(registry.visible.length, 19);
      registry.hide('quit');
      registry.resetVisibility();
      expect(registry.visible.length, 19);
    });
  });

  group('v8 schema migration', () {
    test('fresh database: ensureReady creates the v8 schema', () async {
      final db = openTestDb();
      addTearDown(db.close);
      await db.ensureReady();
      expect(await db.hasV8Schema(), isTrue);
      expect(await db.hasV7Schema(), isTrue);
      final tables = await db.tableNames();
      for (final name in [
        'goal_milestones',
        'coach_follow_ups',
        'coach_briefings',
        'daily_plans',
        'weekly_plans',
      ]) {
        expect(tables, contains(name));
      }
    });

    test('v7 database upgrades to v8 and keeps its data', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-v7-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/life_os.db');

      // --- Build a genuine v7 database with raw SQL. ---
      // openTestDb() cannot do this: AppDatabase.forTesting runs
      // onCreate on first access, which builds the FULL v10 schema,
      // so hasV8Schema() == false can never be observed that way.
      // A real v7 device has the v1 tables (with the v2/v3 columns
      // already added) + the v2..v7 DDL and user_version = 7 — seed
      // exactly that, following the database_v10_migration_test.dart
      // pattern. DDL is copied verbatim from applyV2..V7Schema.
      final raw = NativeDatabase(file);
      try {
        // Drift 2.31 refuses every operation on a raw executor until
        // ensureOpen has run; the seed user opens the connection
        // without running any migration.
        await raw.ensureOpen(const _SeedUser(7));
        await raw.runCustom('''
          CREATE TABLE profiles (
            id TEXT NOT NULL PRIMARY KEY,
            display_name TEXT NOT NULL DEFAULT '',
            wake_time TEXT NOT NULL DEFAULT '07:00',
            sleep_time TEXT NOT NULL DEFAULT '23:00',
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )''');
        await raw.runCustom('''
          CREATE TABLE settings (
            key TEXT NOT NULL PRIMARY KEY,
            value TEXT NOT NULL
          )''');
        await raw.runCustom('''
          CREATE TABLE tasks (
            id TEXT NOT NULL PRIMARY KEY,
            title TEXT NOT NULL,
            notes TEXT,
            due_at INTEGER,
            priority INTEGER NOT NULL DEFAULT 1,
            status TEXT NOT NULL DEFAULT 'open',
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            deleted_at INTEGER,
            project_id TEXT,
            completed_at INTEGER,
            notify_minutes_before INTEGER NOT NULL DEFAULT 0,
            estimated_minutes INTEGER,
            goal_id TEXT
          )''');
        await raw.runCustom('''
          CREATE TABLE habits (
            id TEXT NOT NULL PRIMARY KEY,
            title TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            deleted_at INTEGER,
            target_per_week INTEGER NOT NULL DEFAULT 7,
            reminder_minutes INTEGER
          )''');
        await raw.runCustom('''
          CREATE TABLE goals (
            id TEXT NOT NULL PRIMARY KEY,
            title TEXT NOT NULL,
            target_date INTEGER,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            deleted_at INTEGER
          )''');
        await raw.runCustom('''
          CREATE TABLE projects (
            id TEXT NOT NULL PRIMARY KEY,
            name TEXT NOT NULL,
            color_index INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            deleted_at INTEGER
          )''');
        await raw.runCustom('''
          CREATE TABLE habit_logs (
            id TEXT NOT NULL PRIMARY KEY,
            habit_id TEXT NOT NULL REFERENCES habits(id)
              ON DELETE CASCADE,
            day_epoch INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            UNIQUE(habit_id, day_epoch)
          )''');
        await raw.runCustom('''
          CREATE TABLE scheduled_notifications (
            id TEXT NOT NULL PRIMARY KEY,
            task_id TEXT REFERENCES tasks(id) ON DELETE SET NULL,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            trigger_at INTEGER NOT NULL,
            status TEXT NOT NULL DEFAULT 'scheduled',
            created_at INTEGER NOT NULL
          )''');
        await raw.runCustom('''
          CREATE TABLE coach_sessions (
            id TEXT NOT NULL PRIMARY KEY,
            type TEXT NOT NULL,
            day_epoch INTEGER NOT NULL,
            summary TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            UNIQUE(type, day_epoch)
          )''');
        await raw.runCustom('''
          CREATE TABLE suggestion_feedback (
            id TEXT NOT NULL PRIMARY KEY,
            suggestion_key TEXT NOT NULL,
            day_epoch INTEGER NOT NULL,
            action TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            UNIQUE(suggestion_key, day_epoch)
          )''');
        await raw.runCustom('''
          CREATE TABLE learning_paths (
            id TEXT NOT NULL PRIMARY KEY,
            title TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            deleted_at INTEGER
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
          CREATE TABLE quiz_attempts (
            id TEXT NOT NULL PRIMARY KEY,
            path_id TEXT NOT NULL REFERENCES learning_paths(id)
              ON DELETE CASCADE,
            score INTEGER NOT NULL,
            total INTEGER NOT NULL,
            created_at INTEGER NOT NULL
          )''');
        await raw.runCustom('''
          CREATE TABLE study_logs (
            id TEXT NOT NULL PRIMARY KEY,
            path_id TEXT NOT NULL REFERENCES learning_paths(id)
              ON DELETE CASCADE,
            day_epoch INTEGER NOT NULL,
            minutes INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            UNIQUE(path_id, day_epoch)
          )''');
        await raw.runCustom('''
          CREATE TABLE review_logs (
            id TEXT NOT NULL PRIMARY KEY,
            step_id TEXT NOT NULL REFERENCES path_steps(id)
              ON DELETE CASCADE,
            day_epoch INTEGER NOT NULL,
            created_at INTEGER NOT NULL
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
          CREATE TABLE quit_rewards (
            id TEXT NOT NULL PRIMARY KEY,
            quit_id TEXT NOT NULL REFERENCES quit_habits(id)
              ON DELETE CASCADE,
            title TEXT NOT NULL,
            cost REAL NOT NULL,
            purchased_at INTEGER,
            created_at INTEGER NOT NULL,
            deleted_at INTEGER
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
          CREATE TABLE weight_logs (
            id TEXT NOT NULL PRIMARY KEY,
            day_epoch INTEGER NOT NULL,
            weight_kg REAL NOT NULL,
            note TEXT,
            created_at INTEGER NOT NULL,
            UNIQUE(day_epoch)
          )''');
        await raw.runCustom('''
          CREATE TABLE water_logs (
            id TEXT NOT NULL PRIMARY KEY,
            day_epoch INTEGER NOT NULL,
            ml INTEGER NOT NULL,
            created_at INTEGER NOT NULL
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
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
          )''');
        await raw.runCustom('''
          CREATE TABLE personal_records (
            id TEXT NOT NULL PRIMARY KEY,
            exercise_id TEXT NOT NULL REFERENCES exercises(id)
              ON DELETE CASCADE,
            kind TEXT NOT NULL,
            value REAL NOT NULL,
            achieved_at INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            UNIQUE(exercise_id, kind)
          )''');
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        await raw.runCustom(
          "INSERT INTO goals (id, title, created_at, updated_at) "
          "VALUES ('g-old', 'هدف قدیمی', $nowMs, $nowMs)",
        );
        await raw.runCustom(
          "INSERT INTO tasks (id, title, status, created_at, "
          "updated_at, goal_id) VALUES ('t-old', 'وظیفه قدیمی', "
          "'open', $nowMs, $nowMs, 'g-old')",
        );
        await raw.runCustom('PRAGMA user_version = 7');

        // Prove the pre-upgrade state on the RAW connection: no v8
        // tables and no v8 columns yet. This check must happen
        // before AppDatabase opens the file — its first access runs
        // the onUpgrade chain.
        final v8Tables = await raw.runSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND "
          "name IN ('goal_milestones', 'coach_follow_ups', "
          "'coach_briefings', 'daily_plans', 'weekly_plans')",
          [],
        );
        expect(v8Tables, isEmpty);
        final goalColumns =
            await raw.runSelect('PRAGMA table_info(goals)', []);
        expect(
          goalColumns.map((row) => row['name']),
          isNot(contains('horizon')),
        );
      } finally {
        await raw.close();
      }

      // --- Open with the current code: onUpgrade v7 -> v10 runs. ---
      final db = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(db.close);

      expect(await db.hasV7Schema(), isTrue);
      expect(await db.hasV8Schema(), isTrue);

      // Old rows survive, with null horizon/domain (never guessed).
      final goals = await GoalRepository(db).listGoals();
      expect(goals.length, 1);
      expect(goals.first.title, 'هدف قدیمی');
      expect(goals.first.horizon, isNull);
      expect(goals.first.domain, isNull);
      expect(goals.first.parentId, isNull);
      final tasks = await TaskRepository(db).listTasks();
      expect(tasks.length, 1);
      expect(tasks.first.goalId, 'g-old');
    });

    test('applyV8Schema is idempotent and keeps data', () async {
      final db = openTestDb();
      addTearDown(db.close);
      await db.ensureReady();
      final goals = GoalRepository(db);
      final goal = await goals.createGoal(
        title: 'هدف',
        horizon: GoalHorizon.yearly,
      );
      await goals.addMilestone(
        goalId: goal.id,
        title: 'مایل‌استون',
        targetValue: 10,
      );
      await db.applyV8Schema();
      await db.applyV8Schema();
      await db.ensureReady();
      expect((await goals.listGoals()).length, 1);
      expect((await goals.listMilestones(goal.id)).length, 1);
      expect(await db.hasV8Schema(), isTrue);
    });

    test('deleteAllLocalData clears the v8 tables too', () async {
      final db = openTestDb();
      addTearDown(db.close);
      await db.ensureReady();
      final goals = GoalRepository(db);
      final goal = await goals.createGoal(title: 'هدف');
      await goals.addMilestone(
        goalId: goal.id,
        title: 'مایل‌استون',
        targetValue: 5,
      );
      await db.deleteAllLocalData();
      expect((await goals.listGoals()).length, 0);
      expect((await goals.listAllMilestones()).length, 0);
      expect(await db.hasV8Schema(), isTrue);
    });
  });

  group('goal milestones repository', () {
    test('create goal with horizon, parent and domain', () async {
      final db = openTestDb();
      addTearDown(db.close);
      await db.ensureReady();
      final goals = GoalRepository(db);
      final parent = await goals.createGoal(
        title: 'یادگیری ژاپنی',
        horizon: GoalHorizon.yearly,
        domain: CoachDomain.learning,
      );
      final child = await goals.createGoal(
        title: 'کانجی N5',
        horizon: GoalHorizon.monthly,
        parentId: parent.id,
        domain: CoachDomain.language,
      );
      final readBack = await goals.getGoal(child.id);
      expect(readBack?.horizon, GoalHorizon.monthly);
      expect(readBack?.parentId, parent.id);
      expect(readBack?.domain, CoachDomain.language);
      // Pre-v8 style goal: horizon/domain stay null.
      final plain = await goals.createGoal(title: 'هدف ساده');
      expect(plain.horizon, isNull);
      expect(plain.domain, isNull);
    });

    test('milestone CRUD and clamped progress', () async {
      final db = openTestDb();
      addTearDown(db.close);
      await db.ensureReady();
      final goals = GoalRepository(db);
      final goal = await goals.createGoal(title: 'هدف');
      final m1 = await goals.addMilestone(
        goalId: goal.id,
        title: 'فصل ۱',
        targetValue: 100,
        position: 0,
      );
      await goals.addMilestone(
        goalId: goal.id,
        title: 'فصل ۲',
        targetValue: 10,
        position: 1,
      );
      expect((await goals.listMilestones(goal.id)).length, 2);
      expect(
        () => goals.addMilestone(
          goalId: goal.id,
          title: '  ',
          targetValue: 5,
        ),
        throwsArgumentError,
      );
      expect(
        () => goals.addMilestone(
          goalId: goal.id,
          title: 'بد',
          targetValue: 0,
        ),
        throwsArgumentError,
      );
      final updated = await goals.updateMilestoneValue(m1.id, 150);
      expect(updated.currentValue, 100.0); // clamped to target
      expect(updated.isComplete, isTrue);
      await goals.deleteMilestone(m1.id);
      expect((await goals.listMilestones(goal.id)).length, 1);
    });
  });

  group('UserContextBuilder', () {
    test('empty database builds an empty context', () async {
      final db = openTestDb();
      addTearDown(db.close);
      await db.ensureReady();
      final ctx = await UserContextBuilder(db).build();
      expect(ctx.isEmpty, isTrue);
      expect(ctx.allTasks, isEmpty);
      expect(ctx.habits, isEmpty);
      expect(ctx.goals, isEmpty);
      expect(ctx.learning, isEmpty);
      expect(ctx.quits, isEmpty);
      expect(ctx.nutrition.foodLogsToday, 0);
      expect(ctx.fitness.workoutsLast7, 0);
      expect(ctx.coach.followUpsDue, isEmpty);
      expect(ctx.coach.briefingsLast7, 0);
      // Default profile hours still give a capacity number.
      expect(ctx.wakeTime, '07:00');
      expect(ctx.sleepTime, '23:00');
      expect(ctx.dailyCapacityMinutes, greaterThan(0));
    });

    test('builds every section from real seeded data', () async {
      final db = openTestDb();
      addTearDown(db.close);
      await db.ensureReady();
      final now = DateTime.now();

      // Profile: 06:30–23:00 → (990 − 90) × 0.8 = 720 min.
      await db.upsertProfile(
        ProfilesCompanion(
          id: const Value('local-profile'),
          displayName: const Value('محمدرضا'),
          wakeTime: const Value('06:30'),
          sleepTime: const Value('23:00'),
          createdAt: Value(now.millisecondsSinceEpoch),
          updatedAt: Value(now.millisecondsSinceEpoch),
        ),
      );

      final goals = GoalRepository(db);
      final goal = await goals.createGoal(
        title: 'یادگیری ژاپنی',
        horizon: GoalHorizon.yearly,
        domain: CoachDomain.learning,
      );
      await goals.addMilestone(
        goalId: goal.id,
        title: '۱۰۰۰ کلمه',
        targetValue: 100,
      );
      final milestones = await goals.listMilestones(goal.id);
      await goals.updateMilestoneValue(milestones.first.id, 40);
      final child = await goals.createGoal(
        title: 'کانجی N5',
        horizon: GoalHorizon.monthly,
        parentId: goal.id,
      );

      final tasks = TaskRepository(db);
      await tasks.createTask(
        title: 'مرور امروز',
        dueAt: now,
        estimatedMinutes: 60,
        goalId: goal.id,
      );
      final doneTask = await tasks.createTask(
        title: 'انجام‌شده',
        dueAt: now,
        goalId: goal.id,
      );
      await tasks.toggleComplete(doneTask);
      await tasks.createTask(
        title: 'عقب‌افتاده',
        dueAt: now.subtract(const Duration(days: 2)),
      );

      final habits = HabitRepository(db);
      final habit = await habits.createHabit(title: 'دویدن صبحگاهی');
      await habits.checkIn(habit.id, day: now);

      final learning = LearningRepository(db);
      final path = await learning.createPath(
        title: 'ژاپنی',
        description: '',
      );
      await learning.addStep(pathId: path.id, title: 'هیراگانا');
      await learning.logStudy(pathId: path.id, minutes: 20, day: now);

      final nutrition = NutritionRepository(db);
      await nutrition.ensureSeedFoods();
      final foods = await nutrition.listFoods();
      expect(foods, isNotEmpty);
      // Alphabetically first seed food is «آب» (0 kcal) — pick a
      // food with real energy so kcalToday is meaningful.
      final food = foods.firstWhere((f) => f.kcalPer100g > 0);
      await nutrition.logFood(
        foodId: food.id,
        amountGrams: 100,
        meal: 'ناهار',
        eatenAt: now,
      );
      await nutrition.addWater(day: now, ml: 250);
      await nutrition.logWeight(
        day: now.subtract(const Duration(days: 1)),
        weightKg: 71,
      );
      await nutrition.logWeight(day: now, weightKg: 70);

      final fitness = FitnessRepository(db);
      final sessionId =
          await fitness.startSession(routineName: 'تست');
      await fitness.finishSession(sessionId);

      final quits = QuitRepository(db);
      await quits.createQuit(
        title: 'تست ترک',
        type: QuitType.behavioral,
      );

      await CoachRepository(db).recordSession('morning', 'test');

      final ctx = await UserContextBuilder(db).build(now: now);

      expect(ctx.isEmpty, isFalse);
      expect(ctx.dailyCapacityMinutes, 720);
      expect(ctx.todayTasks.length, 2);
      expect(ctx.overdueOpenTasks, 1);
      expect(ctx.habits.length, 1);
      expect(ctx.habits.first.streak, 1);
      expect(ctx.habits.first.todayDone, isTrue);
      expect(ctx.habits.first.domain, isNull);

      // Goal: milestone 40% + tasks 1/2 → (0.4 + 0.5) / 2 = 0.45.
      expect(ctx.goals.length, 2);
      final parent = ctx.goals.firstWhere((g) => g.id == goal.id);
      expect(parent.horizon, GoalHorizon.yearly);
      expect(parent.domain, CoachDomain.learning);
      expect(parent.milestones.length, 1);
      expect(parent.totalTasks, 2);
      expect(parent.completedTasks, 1);
      expect(parent.progressFraction, closeTo(0.45, 0.0001));
      expect(parent.childIds, [child.id]);
      expect(ctx.goals.firstWhere((g) => g.id == child.id).parentId,
          goal.id);

      expect(ctx.learning.length, 1);
      expect(ctx.learning.first.stepsTotal, 1);
      expect(ctx.learning.first.studyMinutesLast7, 20);

      expect(ctx.nutrition.foodLogsToday, 1);
      expect(ctx.nutrition.kcalToday, greaterThan(0));
      expect(ctx.nutrition.waterMlToday, 250);
      expect(ctx.nutrition.latestWeightKg, 70);
      expect(ctx.nutrition.weight7DayAverageKg, closeTo(70.5, 0.0001));

      expect(ctx.fitness.workoutsLast7, 1);
      expect(ctx.quits.length, 1);
      expect(ctx.coach.sessionsHeldThisWeek['morning'], 1);
    });
  });
}
