import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../backup/auto_backup.dart';
import '../backup/lifeos_backup_codec.dart';
import 'app_database.dart';
import 'database_opener.dart';

/// Thrown when a backup fails validation. [message] is plain,
/// warm Persian and safe to show to the user as-is — it never
/// contains technical jargon (no format/table/record/database
/// vocabulary, no raw exception text, no file paths).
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
  }) : _codec = codec,
       _autoBackupManager = autoBackupManager;

  final AppDatabase _db;
  final LifeosBackupCodec _codec;
  final AutoBackupManager? _autoBackupManager;

  /// Backup document version. Bumped only when the document
  /// shape changes (the `.lifeos` envelope has its own version).
  static const int backupFormatVersion = 1;

  /// Schema versions this importer understands. Older (v9)
  /// backups restore cleanly: v10 only adds indexes + FKs +
  /// cleanup, no column changes, so a v9 file's rows fit the
  /// v10 tables.
  static const Set<int> supportedSchemaVersions = {9, 10};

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
    'focus_settings',
  ];

  /// Plain-Persian names for the preview, in display order.
  /// Tables not listed here are grouped under «بقیهٔ اطلاعات».
  static const Map<String, String> _previewLabels = {
    'tasks': 'وظیفه',
    'habits': 'عادت',
    'goals': 'هدف',
    'projects': 'پروژه',
    'learning_paths': 'مسیر یادگیری',
    'quit_habits': 'ترک عادت',
    'food_logs': 'وعدهٔ غذایی',
    'weight_logs': 'ثبت وزن',
    'water_logs': 'ثبت آب',
    'workout_sessions': 'جلسهٔ ورزش',
    'focus_sessions': 'جلسهٔ تمرکز',
    'coach_sessions': 'گفت‌وگو با مربی',
    'daily_plans': 'برنامهٔ روزانه',
    'weekly_plans': 'برنامهٔ هفتگی',
  };

  static const String _otherLabel = 'بقیهٔ اطلاعات';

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
    };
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
      throw BackupException(
        'این فایل پشتیبان این برنامه نیست. فایلی رو انتخاب کن که '
        'از همین برنامه پشتیبان گرفتی.',
      );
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
      try {
        final entry = await autoBackupManager.createAutoBackup(
          prefix: 'pre-restore',
        );
        snapshot = entry?.file;
      } catch (_) {
        // Snapshot is a safety net, not a gate: if it cannot be
        // written (e.g. secure storage unavailable) the restore
        // the user explicitly confirmed still proceeds, and the
        // result honestly reports snapshotFile == null.
        snapshot = null;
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
        final allowed = await _liveColumns(table);
        var count = 0;
        for (final row in rows) {
          final columns = row.keys
              .where((c) => allowed.contains(c))
              .toList(growable: false);
          if (columns.isEmpty) continue;
          final placeholders = List.filled(columns.length, '?').join(', ');
          await _db.customInsert(
            'INSERT OR REPLACE INTO $table (${columns.join(', ')}) '
            'VALUES ($placeholders)',
            variables: [for (final c in columns) Variable(row[c])],
          );
          count++;
        }
        restored[table] = count;
      }
    });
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
      throw BackupException(
        'این فایل پشتیبان این برنامه نیست. فایلی رو انتخاب کن که '
        'از همین برنامه پشتیبان گرفتی.',
      );
    }
    if (decoded is! Map<String, Object?>) {
      throw BackupException(
        'این فایل پشتیبان این برنامه نیست. فایلی رو انتخاب کن که '
        'از همین برنامه پشتیبان گرفتی.',
      );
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
      throw BackupException(
        'این فایل پشتیبان این برنامه نیست. فایلی رو انتخاب کن که '
        'از همین برنامه پشتیبان گرفتی.',
      );
    }
    final schemaVersion = document['schemaVersion'];
    if (schemaVersion is! int) {
      throw BackupException(
        'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
      );
    }
    if (!supportedSchemaVersions.contains(schemaVersion)) {
      throw BackupException(
        'این پشتیبان با نسخهٔ جدیدتری از برنامه ساخته شده. '
        'اول برنامه رو به‌روز کن، بعد دوباره تلاش کن.',
      );
    }
    final tables = document['tables'];
    if (tables is! Map<String, Object?>) {
      throw BackupException(
        'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
      );
    }
    for (final entry in tables.entries) {
      if (!backupTables.contains(entry.key) || entry.value is! List) {
        throw BackupException(
          'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
        );
      }
      for (final row in entry.value as List) {
        if (row is! Map) {
          throw BackupException(
            'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
          );
        }
        for (final value in row.values) {
          if (value != null &&
              value is! num &&
              value is! String &&
              value is! bool) {
            throw BackupException(
              'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
            );
          }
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
        final allowed = await _columnsOf(tmp, table);
        for (final row in rows) {
          final columns = row.keys
              .where((c) => allowed.contains(c))
              .toList(growable: false);
          if (columns.isEmpty) continue;
          final placeholders = List.filled(columns.length, '?').join(', ');
          await tmp.customInsert(
            'INSERT OR REPLACE INTO $table (${columns.join(', ')}) '
            'VALUES ($placeholders)',
            variables: [for (final c in columns) Variable(row[c])],
          );
        }
        final countRow = await tmp
            .customSelect('SELECT COUNT(*) AS c FROM $table')
            .getSingle();
        if (countRow.read<int>('c') != rows.length) {
          throw BackupException(
            'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.',
          );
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
