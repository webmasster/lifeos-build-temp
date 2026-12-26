import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/data/database/app_database.dart';

/// Phase 1.1 migration tests.
///
/// For every schema version v1–v10 this seeds a REAL database file
/// (v11 money / v12 notes tables arrive empty on upgrade)
/// from the checked-in sqlite_master snapshot in test/schema/
/// (the schema that version actually shipped: no REFERENCES
/// clauses and no v10 indexes before v10), inserts representative
/// user rows into every table that existed at that version, stamps
/// `PRAGMA user_version`, and then opens the file with the current
/// [AppDatabase]. It asserts that:
///  * every seeded row survives the upgrade,
///  * the upgraded schema is equivalent to a fresh install —
///    same tables, columns (name/type/nullability/default/PK, in
///    order), foreign keys, unique constraints and indexes,
///  * `PRAGMA foreign_key_check` is clean and enforcement is ON,
///  * ensureReady() is idempotent afterwards.
///
/// Plus: the already-stamped-v10-but-no-foreign-keys shape the
/// previous release produced on upgraded installs, a v12 reopen,
/// an interrupted-migration shape, and the rebuild safety refusal.
///
/// Requires libsqlite3 loadable by Drift FFI (on the dev VM:
/// LD_LIBRARY_PATH with a libsqlite3.so symlink to the system
/// libsqlite3.so.0).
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

const _now = 1700000000000;
const _day = 20000;

/// Tables introduced in each version (v1 = the original five).
const _tablesByVersion = <int, List<String>>{
  1: ['profiles', 'settings', 'tasks', 'habits', 'goals'],
  2: ['projects', 'habit_logs', 'scheduled_notifications'],
  3: ['coach_sessions', 'suggestion_feedback'],
  4: [
    'learning_paths',
    'path_steps',
    'quiz_questions',
    'quiz_attempts',
    'study_logs',
    'review_logs',
  ],
  5: ['quit_habits', 'quit_events', 'quit_rewards', 'quit_screen_logs'],
  6: ['foods', 'food_logs', 'weight_logs', 'water_logs'],
  7: [
    'exercises',
    'routines',
    'routine_items',
    'workout_sessions',
    'session_sets',
    'personal_records',
  ],
  8: [
    'goal_milestones',
    'coach_follow_ups',
    'coach_briefings',
    'daily_plans',
    'weekly_plans',
  ],
  9: ['focus_sessions', 'focus_settings'],
  10: [],
  11: ['money_transactions'],
  12: ['life_notes'],
};

List<String> _snapshotStatements(int version) {
  final text = File(
    'test/schema/sqlite_schema_v$version.sql',
  ).readAsStringSync();
  return text
      .split('\n')
      .where((line) => !line.trimLeft().startsWith('--'))
      .join('\n')
      .split(';\n')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

/// One representative row per table, tagged with the first version
/// whose schema can hold it. Parents come before children.
const _seedRows = <(int, String)>[
  (
    1,
    "INSERT INTO profiles VALUES ('p1', 'محمدرضا', '06:30', '23:00', "
        '$_now, $_now)',
  ),
  (1, "INSERT INTO settings VALUES ('theme', 'dark')"),
  (
    1,
    "INSERT INTO tasks (id, title, notes, due_at, priority, status, "
        "created_at, updated_at) VALUES ('t1', 'وظیفهٔ مهم', 'یادداشت', "
        '$_now, 2, \'open\', $_now, $_now)',
  ),
  (
    1,
    "INSERT INTO habits (id, title, created_at, updated_at) "
        "VALUES ('h1', 'مطالعه', $_now, $_now)",
  ),
  (
    1,
    "INSERT INTO goals (id, title, target_date, created_at, updated_at) "
        "VALUES ('g1', 'هدف بزرگ', $_now, $_now, $_now)",
  ),
  (2, "INSERT INTO projects VALUES ('pr1', 'پروژه', 3, $_now, $_now, NULL)"),
  (2, "INSERT INTO habit_logs VALUES ('hl1', 'h1', $_day, $_now)"),
  (
    2,
    "INSERT INTO scheduled_notifications VALUES ('sn1', 't1', 'یادآوری', "
        "'متن', $_now, 'scheduled', $_now)",
  ),
  (
    2,
    "UPDATE tasks SET project_id = 'pr1', notify_minutes_before = 15 "
        "WHERE id = 't1'",
  ),
  (
    2,
    "UPDATE habits SET target_per_week = 5, reminder_minutes = 480 "
        "WHERE id = 'h1'",
  ),
  (
    3,
    "INSERT INTO coach_sessions VALUES ('cs1', 'morning', $_day, "
        "'خلاصه', $_now)",
  ),
  (
    3,
    "INSERT INTO suggestion_feedback VALUES ('sf1', 'key-1', $_day, "
        "'accepted', $_now)",
  ),
  (
    3,
    "UPDATE tasks SET estimated_minutes = 45, goal_id = 'g1' "
        "WHERE id = 't1'",
  ),
  (
    4,
    "INSERT INTO learning_paths (id, title, description, created_at, "
        "updated_at) VALUES ('lp1', 'مسیر یادگیری', 'توضیح', $_now, $_now)",
  ),
  (
    4,
    "INSERT INTO path_steps (id, path_id, title, created_at, updated_at) "
        "VALUES ('ps1', 'lp1', 'گام اول', $_now, $_now)",
  ),
  (
    4,
    "INSERT INTO quiz_questions (id, path_id, question, answer, "
        "created_at, updated_at) VALUES ('qq1', 'lp1', 'پرسش؟', 'پاسخ', "
        '$_now, $_now)',
  ),
  (4, "INSERT INTO quiz_attempts VALUES ('qa1', 'lp1', 8, 10, $_now)"),
  (4, "INSERT INTO study_logs VALUES ('sl1', 'lp1', $_day, 30, $_now)"),
  (4, "INSERT INTO review_logs VALUES ('rl1', 'ps1', $_day, $_now)"),
  (
    5,
    "INSERT INTO quit_habits (id, title, display_name, type, start_at, "
        'cost_per_day, replacement_habit_id, replacement_path_id, '
        "created_at, updated_at) VALUES ('qh1', 'ترک', 'ترک عادت', 'custom', "
        "$_now, 5000.0, 'h1', 'lp1', $_now, $_now)",
  ),
  (
    5,
    "INSERT INTO quit_events (id, quit_id, kind, happened_at, created_at) "
        "VALUES ('qe1', 'qh1', 'urge', $_now, $_now)",
  ),
  (
    5,
    "INSERT INTO quit_rewards (id, quit_id, title, cost, created_at) "
        "VALUES ('qr1', 'qh1', 'جایزه', 100000.0, $_now)",
  ),
  (
    5,
    "INSERT INTO quit_screen_logs (id, quit_id, day_epoch, created_at) "
        "VALUES ('qsl1', 'qh1', $_day, $_now)",
  ),
  (
    6,
    "INSERT INTO foods (id, name_fa, category, kcal_per_100g, "
        'protein_per_100g, carbs_per_100g, fat_per_100g, created_at, '
        "updated_at) VALUES ('f1', 'برنج', 'غلات', 130.0, 2.7, 28.0, 0.3, "
        '$_now, $_now)',
  ),
  (
    6,
    "INSERT INTO food_logs (id, food_id, food_name_snapshot, "
        "amount_grams, meal, day_epoch, eaten_at, created_at) VALUES "
        "('fl1', 'f1', 'برنج', 200.0, 'lunch', $_day, $_now, $_now)",
  ),
  (6, "INSERT INTO weight_logs VALUES ('wl1', $_day, 80.5, NULL, $_now)"),
  (6, "INSERT INTO water_logs VALUES ('wa1', $_day, 500, $_now)"),
  (
    7,
    "INSERT INTO exercises (id, name_fa, muscle, equipment, level, "
        "type, created_at, updated_at) VALUES ('ex1', 'اسکوات', 'پا', "
        "'بدون وسیله', 'مبتدی', 'قدرتی', $_now, $_now)",
  ),
  (
    7,
    "INSERT INTO routines (id, name, created_at, updated_at) "
        "VALUES ('ro1', 'برنامهٔ تمرین', $_now, $_now)",
  ),
  (
    7,
    "INSERT INTO routine_items VALUES ('ri1', 'ro1', 'ex1', 'جلسه A', "
        '0, 3, 8, 12, 60, $_now)',
  ),
  (
    7,
    "INSERT INTO workout_sessions (id, routine_id, "
        "routine_name_snapshot, started_at, created_at) VALUES "
        "('ws1', 'ro1', 'برنامهٔ تمرین', $_now, $_now)",
  ),
  (
    7,
    "INSERT INTO session_sets (id, session_id, exercise_id, "
        "exercise_name_snapshot, set_number, weight_kg, reps, created_at) "
        "VALUES ('ss1', 'ws1', 'ex1', 'اسکوات', 1, 40.0, 10, $_now)",
  ),
  (
    7,
    "INSERT INTO personal_records VALUES ('prec1', 'ex1', 'max_weight', "
        '60.0, $_now, $_now)',
  ),
  (
    8,
    "INSERT INTO goal_milestones (id, goal_id, title, target_value, "
        "current_value, created_at, updated_at) VALUES ('gm1', 'g1', "
        "'نقطهٔ عطف', 100.0, 25.0, $_now, $_now)",
  ),
  (
    8,
    "INSERT INTO coach_follow_ups (id, suggestion_key, due_day, "
        "created_at, updated_at) VALUES ('cfu1', 'key-1', $_day, "
        '$_now, $_now)',
  ),
  (
    8,
    "INSERT INTO coach_briefings (id, day_epoch, summary, created_at) "
        "VALUES ('cb1', $_day, 'جمع‌بندی', $_now)",
  ),
  (
    8,
    "INSERT INTO daily_plans (id, day_epoch, items_json, created_at, "
        "updated_at) VALUES ('dp1', $_day, '[{\"title\":\"کار\"}]', "
        '$_now, $_now)',
  ),
  (
    8,
    "INSERT INTO weekly_plans (id, week_start_day, created_at, "
        "updated_at) VALUES ('wp1', $_day, $_now, $_now)",
  ),
  (8, "UPDATE goals SET horizon = 'year', domain = 'health' WHERE id = 'g1'"),
  (8, "UPDATE habits SET domain = 'mind' WHERE id = 'h1'"),
  (8, "UPDATE learning_paths SET domain = 'skill' WHERE id = 'lp1'"),
  (8, "UPDATE tasks SET milestone_id = 'gm1' WHERE id = 't1'"),
  (
    9,
    "INSERT INTO focus_sessions (id, type, task_id, project_id, "
        'goal_id, task_title_snapshot, phase, started_at, planned_minutes, '
        "status, created_at) VALUES ('fs1', 'focus', 't1', 'pr1', 'g1', "
        "'وظیفهٔ مهم', 'focus', $_now, 25, 'complete', $_now)",
  ),
  (9, "INSERT INTO focus_settings (id, updated_at) VALUES ('fset1', $_now)"),
];

Future<void> _seedFile(
  File file,
  int snapshotVersion, {
  required int stampVersion,
  bool withV10Indexes = false,
  List<String> extraStatements = const [],
}) async {
  final raw = NativeDatabase(file);
  try {
    await raw.ensureOpen(_SeedUser(stampVersion));
    for (final statement in _snapshotStatements(snapshotVersion)) {
      await raw.runCustom(statement);
    }
    if (withV10Indexes) {
      for (final ddl in lifeOsV10IndexDdl) {
        await raw.runCustom(ddl);
      }
    }
    for (final (minVersion, sql) in _seedRows) {
      if (minVersion <= snapshotVersion) {
        await raw.runCustom(sql);
      }
    }
    for (final sql in extraStatements) {
      await raw.runCustom(sql);
    }
    await raw.runCustom('PRAGMA user_version = $stampVersion');
  } finally {
    await raw.close();
  }
}

Future<int> _count(AppDatabase db, String table) async {
  final row = await db
      .customSelect('SELECT COUNT(*) AS c FROM $table')
      .getSingle();
  return row.read<int>('c');
}

Future<void> _expectSeededRowsSurvive(AppDatabase db, int version) async {
  for (final entry in _tablesByVersion.entries) {
    for (final table in entry.value) {
      if (table == 'settings') continue; // checked explicitly below
      expect(
        await _count(db, table),
        entry.key <= version ? 1 : 0,
        reason: 'row count of $table after upgrading from v$version',
      );
    }
  }
  // Settings holds one seeded USER row ('theme') plus, after the
  // one-time v10 convergence, one SYSTEM row (the convergence
  // marker). Count them separately so the system row can never
  // mask a lost user setting — and vice versa.
  final userSettings = await db
      .customSelect(
        'SELECT COUNT(*) AS c FROM settings WHERE key != ?',
        variables: [Variable.withString(AppDatabase.v10ConvergedSettingKey)],
      )
      .getSingle();
  expect(
    userSettings.read<int>('c'),
    1,
    reason: 'seeded user setting survives upgrading from v$version',
  );
  final theme = await db
      .customSelect("SELECT value FROM settings WHERE key = 'theme'")
      .getSingle();
  expect(theme.read<String>('value'), 'dark');
  final marker = await db
      .customSelect(
        'SELECT COUNT(*) AS c FROM settings WHERE key = ?',
        variables: [Variable.withString(AppDatabase.v10ConvergedSettingKey)],
      )
      .getSingle();
  expect(
    marker.read<int>('c'),
    lessThanOrEqualTo(1),
    reason: 'at most one v10 convergence marker row',
  );
  final profile = await db.getLocalProfile();
  expect(profile?.displayName, 'محمدرضا');
  expect(profile?.wakeTime, '06:30');
  final task = await db
      .customSelect(
        'SELECT title, project_id, goal_id, milestone_id, '
        'notify_minutes_before, estimated_minutes FROM tasks '
        "WHERE id = 't1'",
      )
      .getSingle();
  expect(task.read<String>('title'), 'وظیفهٔ مهم');
  if (version >= 2) {
    expect(task.readNullable<String>('project_id'), 'pr1');
    expect(task.read<int>('notify_minutes_before'), 15);
  }
  if (version >= 3) {
    expect(task.readNullable<String>('goal_id'), 'g1');
    expect(task.readNullable<int>('estimated_minutes'), 45);
  }
  if (version >= 8) {
    expect(task.readNullable<String>('milestone_id'), 'gm1');
  }
  if (version >= 6) {
    final log = await db
        .customSelect(
          'SELECT amount_grams, food_name_snapshot FROM food_logs '
          "WHERE id = 'fl1'",
        )
        .getSingle();
    expect(log.read<double>('amount_grams'), 200.0);
    expect(log.read<String>('food_name_snapshot'), 'برنج');
  }
  if (version >= 9) {
    final focus = await db
        .customSelect(
          "SELECT status, planned_minutes FROM focus_sessions "
          "WHERE id = 'fs1'",
        )
        .getSingle();
    expect(focus.read<String>('status'), 'complete');
    expect(focus.read<int>('planned_minutes'), 25);
  }
}

String? _normalizeDefault(Object? value) {
  if (value == null) return null;
  var text = value.toString().trim();
  while (text.startsWith('(') && text.endsWith(')')) {
    text = text.substring(1, text.length - 1).trim();
  }
  final number = num.tryParse(text);
  if (number != null) {
    return number == number.roundToDouble()
        ? number.round().toString()
        : number.toString();
  }
  return text;
}

/// Canonical, comparable description of the whole schema: tables,
/// columns in order (name/type/nullability/default/PK), foreign
/// keys, and indexes (explicit names; autoindexes by shape only,
/// since their generated names depend on creation order).
Future<Map<String, Object?>> _normalizedSchema(AppDatabase db) async {
  final result = <String, Object?>{};
  final tables = await db.tableNames();
  for (final table in tables.where((t) => t != 'sqlite_sequence')) {
    final columns = await db.customSelect('PRAGMA table_info($table)').get();
    final foreignKeys = await db
        .customSelect('PRAGMA foreign_key_list($table)')
        .get();
    final indexes = await db.customSelect('PRAGMA index_list($table)').get();
    final indexShapes = <String>[];
    for (final index in indexes) {
      final name = index.read<String>('name');
      final origin = index.read<String>('origin');
      final info = await db.customSelect('PRAGMA index_info($name)').get();
      final indexColumns =
          (info.toList()..sort(
                (a, b) => a.read<int>('seqno').compareTo(b.read<int>('seqno')),
              ))
              .map((r) => r.readNullable<String>('name'))
              .join(',');
      indexShapes.add(
        '${origin == 'c' ? name : ''}|${index.read<int>('unique')}|'
        '$origin|$indexColumns',
      );
    }
    indexShapes.sort();
    result[table] = {
      'columns': [
        for (final c in columns)
          [
            c.read<String>('name'),
            c.read<String>('type').toUpperCase(),
            c.read<int>('notnull'),
            _normalizeDefault(c.data['dflt_value']),
            c.read<int>('pk'),
          ],
      ],
      'foreignKeys':
          (foreignKeys
              .map(
                (fk) => [
                  fk.read<String>('from'),
                  fk.read<String>('table'),
                  fk.readNullable<String>('to'),
                  fk.read<String>('on_update'),
                  fk.read<String>('on_delete'),
                ].join('|'),
              )
              .toList()
            ..sort()),
      'indexes': indexShapes,
    };
  }
  return result;
}

Future<void> _expectConverged(
  AppDatabase db,
  Map<String, Object?> freshSchema,
) async {
  expect(db.schemaVersion, 15);
  final version = await db.customSelect('PRAGMA user_version').getSingle();
  expect(version.read<int>('user_version'), 15);
  final fkOn = await db.customSelect('PRAGMA foreign_keys').getSingle();
  expect(fkOn.read<int>('foreign_keys'), 1, reason: 'FK enforcement ON');
  final violations = await db.customSelect('PRAGMA foreign_key_check').get();
  expect(violations, isEmpty, reason: 'foreign_key_check clean');
  expect(await db.hasV10Schema(), isTrue);
  expect(await _normalizedSchema(db), equals(freshSchema));
}

void main() {
  late Map<String, Object?> freshSchema;

  setUpAll(() async {
    final fresh = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await fresh.ensureReady();
      freshSchema = await _normalizedSchema(fresh);
      expect(freshSchema.length, 42, reason: 'fresh install table count');
    } finally {
      await fresh.close();
    }
  });

  for (var version = 1; version <= 10; version++) {
    test('v$version database upgrades to v13 (current): rows survive, '
        'schema equals fresh install', () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-v$version-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/life_os.db');
      await _seedFile(file, version, stampVersion: version);

      final db = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(db.close);
      await _expectSeededRowsSurvive(db, version);
      await _expectConverged(db, freshSchema);

      // Idempotent: repeated ensureReady changes nothing.
      await db.ensureReady();
      await db.ensureReady();
      await _expectSeededRowsSurvive(db, version);
      await _expectConverged(db, freshSchema);

      // Enforcement is real, not just DDL text: orphan inserts
      // are refused, CASCADE deletes children, SET NULL keeps
      // the referencing row.
      await expectLater(
        db.customInsert(
          'INSERT INTO habit_logs VALUES (?, ?, ?, ?)',
          variables: [
            Variable.withString('hl-orphan'),
            Variable.withString('ghost-habit'),
            Variable.withInt(_day + 1),
            Variable.withInt(_now),
          ],
        ),
        throwsA(anything),
        reason: 'orphan habit_log must be refused by the FK',
      );
      await db.customStatement("DELETE FROM tasks WHERE id = 't1'");
      if (version >= 2) {
        final sn = await db
            .customSelect(
              "SELECT task_id FROM scheduled_notifications "
              "WHERE id = 'sn1'",
            )
            .getSingle();
        expect(sn.readNullable<String>('task_id'), isNull);
      }
      if (version >= 9) {
        final fs = await db
            .customSelect("SELECT task_id FROM focus_sessions WHERE id = 'fs1'")
            .getSingle();
        expect(fs.readNullable<String>('task_id'), isNull);
      }
      await db.customStatement("DELETE FROM habits WHERE id = 'h1'");
      expect(await _count(db, 'habit_logs'), 0, reason: 'CASCADE');
      if (version >= 5) {
        final qh = await db
            .customSelect(
              'SELECT replacement_habit_id FROM quit_habits '
              "WHERE id = 'qh1'",
            )
            .getSingle();
        expect(qh.readNullable<String>('replacement_habit_id'), isNull);
      }
    });
  }

  test('v10 database from the previous release (stamped 10, no foreign '
      'keys) converges on ensureReady without losing rows', () async {
    final dir = await Directory.systemTemp.createTemp('lifeos-v10old-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/life_os.db');
    // The shape an upgraded install had after the previous
    // release: v9 tables (no REFERENCES), v10 indexes, stamped
    // user_version = 10, plus orphan rows the old schema allowed.
    await _seedFile(
      file,
      9,
      stampVersion: 10,
      withV10Indexes: true,
      extraStatements: const [
        "INSERT INTO habit_logs VALUES ('hl-orphan', 'ghost', "
            '$_day, $_now)',
        "INSERT INTO scheduled_notifications VALUES ('sn-orphan', "
            "'ghost-task', 'یادآوری', 'متن', $_now, 'scheduled', $_now)",
        "INSERT INTO focus_sessions (id, type, task_id, phase, "
            "started_at, status, created_at) VALUES ('fs-orphan', "
            "'focus', 'ghost-task', 'focus', $_now, 'complete', $_now)",
        "INSERT INTO path_steps (id, path_id, title, created_at, "
            "updated_at) VALUES ('ps-orphan', 'ghost-path', 'گام', "
            '$_now, $_now)',
        "INSERT INTO review_logs VALUES ('rl-orphan', 'ps-orphan', "
            '$_day, $_now)',
        "INSERT INTO quit_events (id, quit_id, kind, happened_at, "
            "created_at) VALUES ('qe-orphan', 'ghost-quit', 'urge', "
            '$_now, $_now)',
        "INSERT INTO workout_sessions (id, routine_id, "
            "routine_name_snapshot, started_at, created_at) VALUES "
            "('ws-orphan', 'ghost-routine', 'تمرین', $_now, $_now)",
        "INSERT INTO tasks (id, title, goal_id, created_at, "
            "updated_at) VALUES ('t-dangling', 'وظیفه', 'ghost-goal', "
            '$_now, $_now)',
      ],
    );

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    // Opening migrates v10 -> v12 (money/notes tables) but the
    // v10 foreign-key convergence has not run yet.
    expect(await db.hasV10Schema(), isFalse);

    await db.ensureReady();
    await _expectConverged(db, freshSchema);

    // Valid seeded rows all survived (tasks has the extra
    // dangling row, kept with a NULL goal).
    expect(await _count(db, 'tasks'), 2);
    final dangling = await db
        .customSelect("SELECT goal_id FROM tasks WHERE id = 't-dangling'")
        .getSingle();
    expect(dangling.readNullable<String>('goal_id'), isNull);
    // CASCADE orphans removed, SET NULL orphans preserved.
    expect(await _count(db, 'habit_logs'), 1);
    expect(await _count(db, 'path_steps'), 1);
    expect(await _count(db, 'review_logs'), 1);
    expect(await _count(db, 'quit_events'), 1);
    expect(await _count(db, 'scheduled_notifications'), 2);
    expect(await _count(db, 'focus_sessions'), 2);
    expect(await _count(db, 'workout_sessions'), 2);
    final snOrphan = await db
        .customSelect(
          'SELECT task_id FROM scheduled_notifications '
          "WHERE id = 'sn-orphan'",
        )
        .getSingle();
    expect(snOrphan.readNullable<String>('task_id'), isNull);

    // Second ensureReady is a no-op.
    await db.ensureReady();
    await _expectConverged(db, freshSchema);
    expect(await _count(db, 'tasks'), 2);
  });

  test('fresh v12 database reopened keeps rows', () async {
    final dir = await Directory.systemTemp.createTemp('lifeos-reopen-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/life_os.db');

    final first = AppDatabase.forTesting(NativeDatabase(file));
    await first.ensureReady();
    await first.customStatement(
      "INSERT INTO habits (id, title, created_at, updated_at) "
      "VALUES ('h1', 'مطالعه', $_now, $_now)",
    );
    await first.customStatement(
      "INSERT INTO habit_logs VALUES ('hl1', 'h1', $_day, $_now)",
    );
    await first.close();

    final second = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(second.close);
    await second.ensureReady();
    await second.ensureReady();
    expect(await _count(second, 'habits'), 1);
    expect(await _count(second, 'habit_logs'), 1);
    await _expectConverged(second, freshSchema);
  });

  test('interrupted migration shape (later table already exists) '
      'still upgrades without losing its rows', () async {
    final dir = await Directory.systemTemp.createTemp('lifeos-partial-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/life_os.db');
    // Stamped v7, but a previous interrupted run already created
    // the v9 focus_sessions table (with a row) before dying.
    // Migrator.createTable would throw here; the idempotent raw
    // DDL must not.
    await _seedFile(
      file,
      7,
      stampVersion: 7,
      extraStatements: [
        lifeOsTableDdlByVersion[9]!.first,
        "INSERT INTO focus_sessions (id, type, phase, started_at, "
            "status, created_at) VALUES ('fs-early', 'focus', 'focus', "
            '$_now, \'complete\', $_now)',
      ],
    );

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    await db.ensureReady();
    await _expectConverged(db, freshSchema);
    expect(await _count(db, 'focus_sessions'), 1);
    // The v7 seeded rows survived too (focus_sessions is the one
    // table _expectSeededRowsSurvive would expect empty at v7).
    expect(await _count(db, 'tasks'), 1);
    expect(await _count(db, 'exercises'), 1);
    expect((await db.getLocalProfile())?.displayName, 'محمدرضا');
  });

  test(
    'rebuild refuses to drop an unknown column and leaves data intact',
    () async {
      final dir = await Directory.systemTemp.createTemp('lifeos-unknown-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/life_os.db');
      await _seedFile(
        file,
        9,
        stampVersion: 9,
        extraStatements: const [
          'ALTER TABLE habit_logs ADD COLUMN mystery TEXT',
          "UPDATE habit_logs SET mystery = 'keep-me' WHERE id = 'hl1'",
        ],
      );

      final db = AppDatabase.forTesting(NativeDatabase(file));
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(isA<StateError>()),
      );
      await db.close();

      // The failed upgrade stamped nothing and dropped nothing.
      final raw = NativeDatabase(file);
      try {
        await raw.ensureOpen(const _SeedUser(9));
        final version = await raw.runSelect('PRAGMA user_version', const []);
        expect(version.single['user_version'], 9);
        final rows = await raw.runSelect(
          'SELECT mystery FROM habit_logs WHERE id = ?',
          const ['hl1'],
        );
        expect(rows.single['mystery'], 'keep-me');
      } finally {
        await raw.close();
      }
    },
  );

  test('snapshot files cover every version with expected shape', () {
    const expectedTables = [5, 8, 10, 16, 20, 24, 30, 35, 37, 37];
    for (var version = 1; version <= 10; version++) {
      final text = File(
        'test/schema/sqlite_schema_v$version.sql',
      ).readAsStringSync();
      expect(
        'CREATE TABLE'.allMatches(text).length,
        expectedTables[version - 1],
        reason: 'table count in v$version snapshot',
      );
      if (version < 10) {
        expect(
          text.contains('REFERENCES'),
          isFalse,
          reason: 'pre-v10 snapshots shipped without foreign keys',
        );
        expect(
          text.contains('CREATE INDEX'),
          isFalse,
          reason: 'indexes arrived in v10',
        );
      } else {
        expect('CREATE INDEX'.allMatches(text).length, 49);
        expect('REFERENCES'.allMatches(text).length, 22);
      }
    }
  });

  test('drift_dev v10 snapshot lists all 37 tables and 49 indexes', () {
    final decoded =
        jsonDecode(File('test/schema/drift_schema_v10.json').readAsStringSync())
            as Map<String, Object?>;
    final entities = (decoded['entities']! as List<Object?>)
        .cast<Map<String, Object?>>();
    final tableNames = {
      for (final entity in entities)
        if (entity['type'] == 'table')
          (entity['data']! as Map<String, Object?>)['name']! as String,
    };
    expect(tableNames, {
      for (final entry in _tablesByVersion.entries)
        if (entry.key <= 10) ...entry.value,
    });
    expect(entities.where((entity) => entity['type'] == 'index').length, 49);
  });
}
