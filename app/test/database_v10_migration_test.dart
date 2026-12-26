import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/data/database/app_database.dart';

/// v10 migration tests (B-03, B-09).
///
/// Seeds a REAL v1 database on disk (raw SQLite, user_version = 1),
/// then opens it with the current AppDatabase and asserts the real
/// onUpgrade chain (v1 -> v10) keeps the rows and lands the full
/// schema. Also proves onCreate builds the full v10 schema without
/// ensureReady().
///
/// Requires libsqlite3 loadable by Drift FFI (on the dev VM:
/// LD_LIBRARY_PATH with a libsqlite3.so symlink to the system
/// libsqlite3.so.0). The full every-version upgrade matrix lives
/// in database_migration_test.dart.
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
  test('fresh onCreate builds the full v10 schema (no ensureReady)', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    // Deliberately NO ensureReady() call: B-09 requires onCreate
    // alone to produce the whole schema.
    expect(db.schemaVersion, 15);
    expect(await db.hasV10Schema(), isTrue);
    expect(await db.hasV9Schema(), isTrue);
  });

  test('v1 database upgrades to v10 with rows intact', () async {
    final dir = await Directory.systemTemp.createTemp('lifeos-v1-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/life_os.db');

    // --- Build a genuine v1 database with raw SQL. ---
    final raw = NativeDatabase(file);
    try {
      // Drift 2.31 refuses every operation on a raw executor until
      // ensureOpen has run; the seed user opens the connection
      // without running any migration.
      await raw.ensureOpen(const _SeedUser(1));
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
          deleted_at INTEGER
        )''');
      await raw.runCustom('''
        CREATE TABLE habits (
          id TEXT NOT NULL PRIMARY KEY,
          title TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER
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
      final now = DateTime.now().millisecondsSinceEpoch;
      await raw.runCustom(
        "INSERT INTO tasks (id, title, status, created_at, updated_at) "
        "VALUES ('task-1', 'وظیفه قدیمی', 'open', $now, $now)",
      );
      await raw.runCustom(
        "INSERT INTO habits (id, title, created_at, updated_at) "
        "VALUES ('habit-1', 'عادت قدیمی', $now, $now)",
      );
      await raw.runCustom(
        "INSERT INTO goals (id, title, created_at, updated_at) "
        "VALUES ('goal-1', 'هدف قدیمی', $now, $now)",
      );
      await raw.runCustom('PRAGMA user_version = 1');
    } finally {
      await raw.close();
    }

    // --- Open with the current code: onUpgrade v1 -> v10 runs. ---
    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    expect(db.schemaVersion, 15);
    expect(await db.hasV10Schema(), isTrue);

    // The v1 rows survived every migration step.
    final counts = await db.counts();
    expect((counts.tasks, counts.habits, counts.goals), (1, 1, 1));
    final taskRows = await db
        .customSelect(
          'SELECT title FROM tasks WHERE id = ?',
          variables: [Variable.withString('task-1')],
        )
        .get();
    expect(taskRows.first.read<String>('title'), 'وظیفه قدیمی');

    // All v2–v9 tables exist (onCreate parity for upgraded DBs).
    final tables = await db.tableNames();
    for (final name in [
      'projects',
      'habit_logs',
      'scheduled_notifications',
      'coach_sessions',
      'learning_paths',
      'quit_habits',
      'foods',
      'exercises',
      'goal_milestones',
      'focus_sessions',
      'focus_settings',
    ]) {
      expect(tables, contains(name));
    }
  });

  test('v10 orphan cleanup removes dangling children at convergence', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureReady();
    final now = DateTime.now().millisecondsSinceEpoch;

    // Orphans can only exist in a database whose old DDL has no
    // REFERENCES clauses — a fresh FK-enforced database refuses
    // these inserts with SQLITE_CONSTRAINT_FOREIGNKEY (787) before
    // the cleanup ever runs. So seed with foreign_keys OFF (the
    // state an upgraded pre-v10 database is effectively in), then
    // turn enforcement back on before running the cleanup.
    await db.customStatement('PRAGMA foreign_keys = OFF');

    // Orphan habit log (no such habit) + orphan focus session
    // (no such task) + a task pointing at a missing goal.
    await db.customInsert(
      'INSERT INTO habit_logs (id, habit_id, day_epoch, created_at) '
      'VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString('log-orphan'),
        Variable.withString('ghost-habit'),
        Variable.withInt(20000),
        Variable.withInt(now),
      ],
    );
    await db.customInsert(
      'INSERT INTO focus_sessions (id, type, task_id, phase, '
      'started_at, planned_minutes, status, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString('focus-orphan'),
        Variable.withString('focus'),
        Variable.withString('ghost-task'),
        Variable.withString('focus'),
        Variable.withInt(now),
        Variable.withInt(25),
        Variable.withString('complete'),
        Variable.withInt(now),
      ],
    );
    await db.customInsert(
      'INSERT INTO tasks (id, title, goal_id, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?)',
      variables: [
        Variable.withString('task-dangling'),
        Variable.withString('وظیفه با هدف گمشده'),
        Variable.withString('ghost-goal'),
        Variable.withInt(now),
        Variable.withInt(now),
      ],
    );

    // Phase 3: orphan cleanup is gated to the first v10
    // convergence, so simulate a pre-convergence database by
    // removing the marker the fresh install just wrote.
    await db.customStatement(
      'DELETE FROM settings WHERE key = ?',
      [AppDatabase.v10ConvergedSettingKey],
    );

    // Re-run the v10 migration: CASCADE orphans (habit log) go,
    // but SET NULL orphans (focus session) and the task stay with
    // NULL references — a completed focus session is user history
    // and must not be deleted just because its task is gone.
    // Enforcement back on first, so the cleanup runs under the
    // same FK regime as production.
    await db.customStatement('PRAGMA foreign_keys = ON');
    await db.applyV10Schema();
    final logs = await db
        .customSelect('SELECT COUNT(*) AS c FROM habit_logs')
        .getSingle();
    expect(logs.read<int>('c'), 0);
    final focus = await db
        .customSelect(
          'SELECT task_id FROM focus_sessions WHERE id = ?',
          variables: [Variable.withString('focus-orphan')],
        )
        .getSingle();
    expect(focus.readNullable<String>('task_id'), isNull);
    final task = await db
        .customSelect(
          'SELECT goal_id FROM tasks WHERE id = ?',
          variables: [Variable.withString('task-dangling')],
        )
        .getSingle();
    expect(task.readNullable<String>('goal_id'), isNull);
  });
}
