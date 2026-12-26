import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../backup/auto_backup.dart';
import '../backup/lifeos_backup_codec.dart';
import 'app_database.dart';
import 'database_opener.dart';

/// Thrown when a backup fails validation. [message] is a stable
/// `rm…` message key (resolve with `strings.rmText(message)`
/// before display) — the resolved text never contains technical
/// jargon (no format/table/record/database vocabulary, no raw
/// exception text, no file paths).
class BackupException implements Exception {
  BackupException(this.message);

  final String message;

  @override
  String toString() => 'BackupException: $message';
}

/// What the user sees before confirming a restore: when the
/// backup was made and how much of each kind of thing is inside,
/// in plain Persian. No table/row vocabulary anywhere.
class BackupPreview {
  const BackupPreview({
    required this.createdAt,
    required this.isEncrypted,
    required this.isLegacy,
    required this.counts,
    required this.totalItems,
  });

  /// When the backup was created, if the file says so.
  final DateTime? createdAt;

  /// True for `.lifeos` password backups.
  final bool isEncrypted;

  /// True for a plain backup file from version 1.0.0.
  final bool isLegacy;

  /// Plain-Persian label → how many, only non-zero entries,
  /// in a stable display order.
  final Map<String, int> counts;

  final int totalItems;
}

/// A backup that has been decrypted (if needed) and fully
/// validated, ready for the confirmation step. Holding the
/// document avoids asking for the password / running the KDF
/// twice between preview and restore.
class PreparedRestore {
  const PreparedRestore({required this.preview, required this.document});

  final BackupPreview preview;
  final Map<String, Object?> document;
}

/// Outcome of a completed restore.
class RestoreResult {
  const RestoreResult({
    required this.restoredCounts,
    required this.totalRestored,
    required this.snapshotFile,
  });

  /// Plain-Persian label → how many came back.
  final Map<String, int> restoredCounts;
  final int totalRestored;

  /// The automatic snapshot of the pre-restore state, when one
  /// was written (app-private auto-backup storage).
  final File? snapshotFile;
}

/// Backup / export / restore for the local database (Phase 1.3).
///
/// * Manual backup: [createEncryptedBackup] produces `.lifeos`
///   bytes (gzip + AES-256-GCM, Argon2id from the user's
///   password — see lifeos_backup_codec.dart). The settings UI
///   saves/shares those bytes via the system file picker and
///   share sheet; nothing is pasted as text any more.
/// * Restore: [prepareRestore] decrypts + validates and returns
///   a [PreparedRestore] with a plain-Persian [BackupPreview];
///   [restorePrepared] first snapshots the current state into
///   app-private auto-backup storage, then wipes + refills the
///   live database inside ONE transaction.
/// * Legacy: plain backup files exported by v1.0.0 still import
///   through the same [prepareRestore] path (detected by shape,
///   no password asked).
/// * Auto-backup: [autoBackupManager] exposes the daily
///   silent daily auto-backup for the coordinator's
///   startup wiring in main().
///
/// Validation is strict (allowlisted tables, scalar values,
/// supported schema versions) but every failure message is
/// written for the user, not the developer.
class BackupService {
  BackupService(
    this._db, {
    LifeosBackupCodec codec = const LifeosBackupCodec(),
    AutoBackupManager? autoBackupManager,
    Future<SharedPreferences> Function()? preferencesProvider,
  }) : _codec = codec,
       _autoBackupManager = autoBackupManager,
       _preferencesProvider =
           preferencesProvider ?? SharedPreferences.getInstance;

  final AppDatabase _db;
  final LifeosBackupCodec _codec;
  final AutoBackupManager? _autoBackupManager;
  final Future<SharedPreferences> Function() _preferencesProvider;

  /// Phase 4 — complete, explicit backup scope. The document
  /// carries every database table PLUS these user preferences
  /// (appearance, accessibility, notifications, coach tuning,
  /// personalization, achievements/challenges state, seen
  /// badges, onboarding and consent flags) and daily mood keys
  /// (`garden_mood_YYYY-MM-DD`). Secrets are NEVER exported:
  /// the database key, app-lock record, license, Google session
  /// and sync/recovery key, and the auto-backup device key live
  /// in secure storage, which this service never reads.
  /// Device-local sync/diagnostic markers (Google sync state,
  /// backup timestamps, alarm-reschedule diagnostics, trial
  /// reminders) are deliberately excluded: restoring them on
  /// another phone would be wrong.
  static const Set<String> backupPreferenceKeys = {
    'theme_mode',
    'notifications_enabled',
    'language',
    'reduce_motion',
    'reduce_transparency',
    'performance_mode',
    'particles_enabled',
    'alarm_sound',
    'coach_buffer_percent',
    'coach_meals_minutes',
    'coach_commute_minutes',
    'coach_overdue_days',
    'coach_habit_risk_days',
    'text_scale',
    'personalization_modules',
    'personalization_done',
    'personalization_prompt_seen',
    'personalization_garden_name',
    'onboarding_seen',
    'garden_achievements_v1',
    'garden_challenges_v1',
    'garden_challenge_completions_v1',
    'garden_growth_seen_badges_v1',
    'crash_reporting_consent',
    'notification_priming_seen',
    'money_monthly_budget_toman',
    'app_language',
  };

  static final RegExp _moodKeyPattern = RegExp(
    r'^garden_mood_\d{4}-\d{2}-\d{2}$',
  );

  static bool isBackupPreferenceKey(String key) =>
      backupPreferenceKeys.contains(key) || _moodKeyPattern.hasMatch(key);

  /// Backup document version. Bumped only when the document
  /// shape changes (the `.lifeos` envelope has its own version).
  static const int backupFormatVersion = 1;

  /// Schema versions this importer understands. Older (v9)
  /// backups restore cleanly: v10 only adds indexes + FKs +
  /// cleanup, no column changes, so a v9 file's rows fit the
  /// v10 tables.
  static const Set<int> supportedSchemaVersions = {9, 10, 11, 12, 13, 14, 15};

  /// Every table in the backup, PARENTS FIRST (so a restore
  /// inserts parents before the children that reference them).
  static const List<String> backupTables = [
    'profiles',
    'settings',
    'tasks',
    'habits',
    'goals',
    'projects',
    'learning_paths',
    'foods',
    'exercises',
    'routines',
    'quit_habits',
    'coach_sessions',
    'suggestion_feedback',
    'coach_briefings',
    'coach_follow_ups',
    'daily_plans',
    'weekly_plans',
    'goal_milestones',
    'habit_logs',
    'scheduled_notifications',
    'path_steps',
    'quiz_questions',
    'quiz_attempts',
    'study_logs',
    'review_logs',
    'quit_events',
    'quit_rewards',
    'quit_screen_logs',
    'food_logs',
    'weight_logs',
    'water_logs',
    'routine_items',
    'workout_sessions',
    'session_sets',
    'personal_records',
    'focus_sessions',
    'focus_interruptions',
    'focus_settings',
    'money_transactions',
    'money_category_budgets',
    'money_debts',
    'life_notes',
  ];

  /// Preview label keys (`rm…`, resolve with `strings.rmText`)
  /// in display order. Tables not listed here are grouped under
  /// [_otherLabel].
  static const Map<String, String> _previewLabels = {
    'tasks': 'rmBackupTableTasks',
    'habits': 'rmBackupTableHabits',
    'goals': 'rmBackupTableGoals',
    'projects': 'rmBackupTableProjects',
    'learning_paths': 'rmBackupTableLearningPaths',
    'quit_habits': 'rmBackupTableQuitHabits',
    'food_logs': 'rmBackupTableFoodLogs',
    'weight_logs': 'rmBackupTableWeightLogs',
    'water_logs': 'rmBackupTableWaterLogs',
    'workout_sessions': 'rmBackupTableWorkoutSessions',
    'focus_sessions': 'rmBackupTableFocusSessions',
    'coach_sessions': 'rmBackupTableCoachSessions',
    'daily_plans': 'rmBackupTableDailyPlans',
    'weekly_plans': 'rmBackupTableWeeklyPlans',
    'money_transactions': 'rmBackupTableMoneyTransactions',
    'life_notes': 'rmBackupTableLifeNotes',
  };

  static const String _otherLabel = 'rmBackupTableOther';

  /// The auto-backup manager bound to this database. The
  /// coordinator wires `runStartupCheck()` in main(); settings
  /// uses it for status and the pre-restore snapshot.
  AutoBackupManager get autoBackupManager =>
      _autoBackupManager ??
      AutoBackupManager(documentProvider: buildBackupDocument);

  // ----------------------------------------------------------------
  // Export
  // ----------------------------------------------------------------

  /// Dumps every table. Table names come from [backupTables]
  /// (internal constants, never user input).
  Future<Map<String, List<Map<String, Object?>>>> exportData() async {
    final data = <String, List<Map<String, Object?>>>{};
    for (final table in backupTables) {
      final rows = await _db.customSelect('SELECT * FROM $table').get();
      data[table] = [
        for (final row in rows) Map<String, Object?>.from(row.data),
      ];
    }
    return data;
  }

  /// The full backup document (same shape the legacy v1.0.0
  /// plain export used, so old and new files share one restore
  /// path).
  Future<Map<String, Object?>> buildBackupDocument({DateTime? now}) async {
    final data = await exportData();
    final totalRows = data.values.fold<int>(
      0,
      (sum, rows) => sum + rows.length,
    );
    return {
      'format': 'personal-life-os-backup',
      'formatVersion': backupFormatVersion,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': (now ?? DateTime.now()).toIso8601String(),
      'tableCount': data.length,
      'rowCount': totalRows,
      'tables': data,
      // Omitted entirely when preferences could not be read, so
      // a restore leaves the target phone's prefs untouched
      // instead of clearing them with an empty section.
      if (await _exportPreferences() case final prefs?) 'preferences': prefs,
    };
  }

  Future<Map<String, Object?>?> _exportPreferences() async {
    try {
      final prefs = await _preferencesProvider();
      final result = <String, Object?>{};
      for (final key in prefs.getKeys()) {
        if (!isBackupPreferenceKey(key)) continue;
        final value = prefs.get(key);
        if (value is String || value is bool || value is num) {
          result[key] = value;
        } else if (value is List) {
          result[key] = value.map((e) => '$e').toList();
        }
      }
      return result;
    } catch (_) {
      // Preferences are part of the backup, but a prefs failure
      // must not block backing up the database itself. Null
      // omits the section, and restore then leaves the target
      // phone's preferences untouched.
      return null;
    }
  }

  /// Applies the document's preference section with replace
  /// semantics over the allowlist: keys absent from the backup
  /// are removed, so the restored phone matches the backed-up
  /// one. Absent section (old backups) leaves prefs untouched.
  Future<void> _restorePreferences(Map<String, Object?> document) async {
    final raw = document['preferences'];
    if (raw == null) return;
    final prefs = await _preferencesProvider();
    final incoming = (raw as Map).cast<String, Object?>();
    for (final key in prefs.getKeys().toList()) {
      if (isBackupPreferenceKey(key) && !incoming.containsKey(key)) {
        await prefs.remove(key);
      }
    }
    for (final entry in incoming.entries) {
      final value = entry.value;
      if (value is String) {
        await prefs.setString(entry.key, value);
      } else if (value is bool) {
        await prefs.setBool(entry.key, value);
      } else if (value is int) {
        await prefs.setInt(entry.key, value);
      } else if (value is double) {
        await prefs.setDouble(entry.key, value);
      } else if (value is List) {
        await prefs.setStringList(entry.key, value.map((e) => '$e').toList());
      }
    }
  }

  /// The backup document as a plain JSON string. Kept for the
  /// legacy format and tests; the UI no longer offers unencrypted
  /// export — manual backups go through [createEncryptedBackup].
  Future<String> exportJson() async => jsonEncode(await buildBackupDocument());

  /// Creates a password-protected `.lifeos` backup file's bytes.
  /// The caller saves/shares them; the password is never stored
  /// anywhere, and there is no recovery if it is forgotten.
  Future<Uint8List> createEncryptedBackup(
    String password, {
    DateTime? now,
  }) async {
    final document = await buildBackupDocument(now: now);
    try {
      return await _codec.encrypt(document, password: password, createdAt: now);
    } on BackupFileException catch (e) {
      throw BackupException(e.message);
    }
  }

  /// Suggested file name for a manual backup, e.g.
  /// `life-os-backup-2026-12-12.lifeos`.
  static String suggestedFileName([DateTime? now]) {
    final d = now ?? DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'life-os-backup-${d.year}-${two(d.month)}-${two(d.day)}'
        '.${LifeosBackupCodec.fileExtension}';
  }

  // ----------------------------------------------------------------
  // Restore: prepare (preview) → confirm → restorePrepared
  // ----------------------------------------------------------------

  /// True when [bytes] are a `.lifeos` file that needs a
  /// password before it can be previewed/restored.
  static bool needsPassword(List<int> bytes) =>
      LifeosBackupCodec.looksLikeLifeosFile(bytes);

  /// Decrypts (when [password] is given for a `.lifeos` file)
  /// and fully validates [bytes] — a `.lifeos` backup or a
  /// legacy v1.0.0 plain backup file — without touching the
  /// live data. Returns the preview + document for the
  /// confirmation step. Throws [BackupException] with a friendly
  /// message on any problem.
  Future<PreparedRestore> prepareRestore(
    List<int> bytes, {
    String? password,
  }) async {
    if (LifeosBackupCodec.looksLikeLifeosFile(bytes)) {
      final Map<String, Object?> document;
      try {
        document = await _codec.decrypt(bytes, password: password ?? '');
      } on BackupFileException catch (e) {
        throw BackupException(e.message);
      }
      final validated = validateBackupDocument(document);
      return PreparedRestore(
        preview: _previewFor(validated, isEncrypted: true, isLegacy: false),
        document: validated,
      );
    }
    // Legacy plain backup file (v1.0.0 export).
    final String text;
    try {
      text = utf8.decode(bytes);
    } catch (_) {
      throw BackupException('rmBackupNotOurs');
    }
    final document = parseAndValidateBackup(text);
    return PreparedRestore(
      preview: _previewFor(document, isEncrypted: false, isLegacy: true),
      document: document,
    );
  }

  /// Restores a [PreparedRestore] after the user confirmed the
  /// preview. First writes an automatic snapshot of the CURRENT
  /// state (app-private, device-key encrypted — see
  /// auto_backup.dart) so a mistaken restore can be undone from
  /// inside the app; then wipes + refills inside one
  /// transaction. A failed refill rolls back, leaving live data
  /// untouched.
  Future<RestoreResult> restorePrepared(
    PreparedRestore prepared, {
    bool snapshotCurrentState = true,
  }) async {
    File? snapshot;
    if (snapshotCurrentState) {
      // Phase 3 (data safety): the confirmation dialog promises
      // a snapshot of the current state before anything is
      // replaced. If that snapshot cannot be written, abort
      // BEFORE touching live data instead of proceeding without
      // the promised undo path.
      try {
        final entry = await autoBackupManager.createAutoBackup(
          prefix: 'pre-restore',
        );
        snapshot = entry?.file;
      } catch (_) {
        snapshot = null;
      }
      if (snapshot == null) {
        throw BackupException('rmBackupSnapshotFailed');
      }
    }
    final restoredByTable = await _restoreDocument(prepared.document);
    final counts = _plainCounts(restoredByTable);
    return RestoreResult(
      restoredCounts: counts,
      totalRestored: counts.values.fold<int>(0, (a, b) => a + b),
      snapshotFile: snapshot,
    );
  }

  /// Restores a legacy plain backup JSON string (v1.0.0 format).
  /// Kept for compatibility/tests; the UI uses [prepareRestore]
  /// + [restorePrepared] so the user sees a preview first.
  Future<Map<String, int>> restoreFromJson(String jsonText) async {
    final document = parseAndValidateBackup(jsonText);
    return _restoreDocument(document);
  }

  Future<Map<String, int>> _restoreDocument(
    Map<String, Object?> document,
  ) async {
    final tables = document['tables'] as Map<String, Object?>;
    final rowsByTable = <String, List<Map<String, Object?>>>{
      for (final e in tables.entries)
        e.key: (e.value as List)
            .map((r) => Map<String, Object?>.from(r as Map))
            .toList(),
    };

    // Phase 3 (data safety): a backup row carrying a column this
    // schema does not know must be rejected whole, never restored
    // with that column silently dropped. Same for a row with no
    // known column at all.
    for (final table in backupTables) {
      final rows = rowsByTable[table] ?? const [];
      if (rows.isEmpty) continue;
      final allowed = await _liveColumns(table);
      for (final row in rows) {
        if (row.keys.any((c) => !allowed.contains(c))) {
          throw BackupException('rmBackupNewerPartial');
        }
      }
    }

    if (!kIsWeb) {
      await _verifyInTempDatabase(rowsByTable);
    }

    final restored = <String, int>{};
    await _db.transaction(() async {
      // Wipe children first (reverse of the parents-first order),
      // inside the SAME transaction as the refill.
      for (final table in backupTables.reversed) {
        await _db.customStatement('DELETE FROM $table');
      }
      for (final table in backupTables) {
        final rows = rowsByTable[table] ?? const [];
        if (rows.isEmpty) {
          restored[table] = 0;
          continue;
        }
        var count = 0;
        for (final row in rows) {
          final columns = row.keys.toList(growable: false);
          final placeholders = List.filled(columns.length, '?').join(', ');
          // Plain INSERT (Phase 3): the tables were just wiped in
          // this same transaction, so REPLACE could only hide a
          // duplicate/corrupt backup row by silently overwriting
          // an earlier one. A constraint failure here rolls the
          // whole restore back, leaving live data untouched.
          await _db.customInsert(
            'INSERT INTO $table (${columns.join(', ')}) '
            'VALUES ($placeholders)',
            variables: [for (final c in columns) Variable(row[c])],
          );
          count++;
        }
        restored[table] = count;
      }
    });
    // Preferences only after the database transaction committed:
    // a failed refill must not leave half-restored settings.
    await _restorePreferences(document);
    return restored;
  }

  BackupPreview _previewFor(
    Map<String, Object?> document, {
    required bool isEncrypted,
    required bool isLegacy,
  }) => previewForDocument(
    document,
    isEncrypted: isEncrypted,
    isLegacy: isLegacy,
  );

  /// Builds the plain-Persian preview for an already-validated
  /// [document] (used for auto-backup entries, whose document
  /// comes from the device-key store rather than a picked file).
  static BackupPreview previewForDocument(
    Map<String, Object?> document, {
    required bool isEncrypted,
    required bool isLegacy,
    DateTime? createdAt,
  }) {
    final tables = document['tables'] as Map<String, Object?>;
    final byTable = <String, int>{
      for (final e in tables.entries) e.key: (e.value as List).length,
    };
    final counts = _plainCounts(byTable);
    return BackupPreview(
      createdAt: createdAt ?? DateTime.tryParse('${document['exportedAt']}'),
      isEncrypted: isEncrypted,
      isLegacy: isLegacy,
      counts: counts,
      totalItems: counts.values.fold<int>(0, (a, b) => a + b),
    );
  }

  /// Maps per-table counts to plain-Persian labels, dropping
  /// zeros and grouping unlisted tables under «بقیهٔ اطلاعات».
  static Map<String, int> _plainCounts(Map<String, int> byTable) {
    final counts = <String, int>{};
    var other = 0;
    for (final entry in _previewLabels.entries) {
      final n = byTable[entry.key] ?? 0;
      if (n > 0) counts[entry.value] = n;
    }
    for (final entry in byTable.entries) {
      if (!_previewLabels.containsKey(entry.key)) {
        other += entry.value;
      }
    }
    if (other > 0) counts[_otherLabel] = other;
    return counts;
  }

  // ----------------------------------------------------------------
  // Validation (strict inside, friendly outside)
  // ----------------------------------------------------------------

  /// Parses + validates a legacy plain backup JSON string.
  /// Pure validation — touches no database.
  static Map<String, Object?> parseAndValidateBackup(String jsonText) {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonText);
    } on FormatException {
      throw BackupException('rmBackupNotOurs');
    }
    if (decoded is! Map<String, Object?>) {
      throw BackupException('rmBackupNotOurs');
    }
    return validateBackupDocument(decoded);
  }

  /// Validates a decoded backup document (legacy plain or the
  /// document inside a `.lifeos` file). Every failure is a
  /// [BackupException] with a plain-Persian message.
  static Map<String, Object?> validateBackupDocument(
    Map<String, Object?> document,
  ) {
    if (document['format'] != 'personal-life-os-backup') {
      throw BackupException('rmBackupNotOurs');
    }
    final schemaVersion = document['schemaVersion'];
    if (schemaVersion is! int) {
      throw BackupException('rmBackupCorrupt');
    }
    if (!supportedSchemaVersions.contains(schemaVersion)) {
      // Phase 3: say which direction the mismatch is. Telling a
      // user with an OLD backup to update the app sends them in
      // exactly the wrong direction.
      final oldestSupported = supportedSchemaVersions.reduce(
        (a, b) => a < b ? a : b,
      );
      if (schemaVersion < oldestSupported) {
        throw BackupException('rmBackupTooOld');
      }
      throw BackupException('rmBackupNewerVersion');
    }
    final tables = document['tables'];
    if (tables is! Map<String, Object?>) {
      throw BackupException('rmBackupCorrupt');
    }
    for (final entry in tables.entries) {
      if (!backupTables.contains(entry.key) || entry.value is! List) {
        throw BackupException('rmBackupCorrupt');
      }
      for (final row in entry.value as List) {
        if (row is! Map) {
          throw BackupException('rmBackupCorrupt');
        }
        for (final value in row.values) {
          if (value != null &&
              value is! num &&
              value is! String &&
              value is! bool) {
            throw BackupException('rmBackupCorrupt');
          }
        }
      }
    }
    // Phase 4 preference section: optional for old backups, but
    // when present every key must be on the allowlist (a backup
    // must never smuggle arbitrary preference writes) and every
    // value scalar or a list of strings.
    final preferences = document['preferences'];
    if (preferences != null) {
      if (preferences is! Map) {
        throw BackupException('rmBackupCorrupt');
      }
      for (final entry in preferences.entries) {
        final value = entry.value;
        final validValue =
            value is String ||
            value is bool ||
            value is num ||
            (value is List && value.every((e) => e is String));
        if (entry.key is! String ||
            !isBackupPreferenceKey(entry.key as String) ||
            !validValue) {
          throw BackupException('rmBackupCorrupt');
        }
      }
    }
    return document;
  }

  /// Restores the rows into a scratch database and checks the
  /// counts. A failure here aborts before the live database is
  /// touched. Phase 1.2: the scratch database is in-memory
  /// (previously a named on-disk database), so decrypted backup
  /// rows never land in a plaintext file.
  Future<void> _verifyInTempDatabase(
    Map<String, List<Map<String, Object?>>> rowsByTable,
  ) async {
    final tmp = AppDatabase(await openTempVerificationExecutor());
    try {
      await tmp.ensureReady();
      for (final table in backupTables) {
        await tmp.customStatement('DELETE FROM $table');
      }
      for (final table in backupTables) {
        final rows = rowsByTable[table] ?? const [];
        if (rows.isEmpty) continue;
        for (final row in rows) {
          final columns = row.keys.toList(growable: false);
          final placeholders = List.filled(columns.length, '?').join(', ');
          try {
            await tmp.customInsert(
              'INSERT INTO $table (${columns.join(', ')}) '
              'VALUES ($placeholders)',
              variables: [for (final c in columns) Variable(row[c])],
            );
          } catch (_) {
            // Duplicate key, foreign-key or type failure in the
            // scratch copy: reject the whole backup before the
            // live database is touched.
            throw BackupException('rmBackupCorruptUntouched');
          }
        }
        final countRow = await tmp
            .customSelect('SELECT COUNT(*) AS c FROM $table')
            .getSingle();
        if (countRow.read<int>('c') != rows.length) {
          throw BackupException('rmBackupCorrupt');
        }
      }
    } finally {
      await tmp.close();
    }
  }

  Future<Set<String>> _liveColumns(String table) => _columnsOf(_db, table);

  Future<Set<String>> _columnsOf(AppDatabase db, String table) async {
    final rows = await db.customSelect('PRAGMA table_info($table)').get();
    return rows.map((r) => r.read<String>('name')).toSet();
  }
}
