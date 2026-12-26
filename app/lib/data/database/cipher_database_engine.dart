/// Phase 1.2 — the synchronous SQLCipher operations behind the
/// plaintext→encrypted migration, isolated behind
/// [CipherDatabaseEngine] so the migration state machine
/// (`encrypted_database_opener.dart`) can be unit-tested with a fake
/// on a host that has no SQLCipher library.
///
/// Everything here runs on the calling isolate. That is deliberate
/// for the one-time migration (it must finish before Drift opens
/// the file, and the database is small); the steady-state database
/// still runs in Drift's background isolate.
library;

import 'dart:io';

import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart';

import 'database_encryption.dart';

/// A verifiable summary of a database file: schema version plus the
/// row count of every user table. Migration is only accepted when
/// the encrypted copy's snapshot equals the plaintext original's.
class DatabaseSnapshot {
  const DatabaseSnapshot({
    required this.userVersion,
    required this.applicationId,
    required this.tableRowCounts,
  });

  final int userVersion;
  final int applicationId;

  /// Table name → row count, for every table except SQLite's own
  /// internal `sqlite_%` tables.
  final Map<String, int> tableRowCounts;

  bool matches(DatabaseSnapshot other) {
    if (userVersion != other.userVersion ||
        applicationId != other.applicationId ||
        tableRowCounts.length != other.tableRowCounts.length) {
      return false;
    }
    for (final entry in tableRowCounts.entries) {
      if (other.tableRowCounts[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  String toString() =>
      'DatabaseSnapshot(userVersion: $userVersion, '
      'tables: ${tableRowCounts.length})';
}

/// The native operations the migration needs. Implementations throw
/// [DatabaseEncryptionException]; raw SQLite errors never escape.
abstract interface class CipherDatabaseEngine {
  /// True when the loaded library really is SQLCipher
  /// (`PRAGMA cipher_version` non-empty). Plain SQLite silently
  /// ignores `PRAGMA key`, so this must be checked before trusting
  /// any encryption. Throws [DatabaseEncryptionFailure
  /// .cipherUnavailable] when the library cannot even be loaded.
  bool get cipherAvailable;

  /// Integrity-checks a plaintext database and snapshots it.
  /// Throws [DatabaseEncryptionFailure.migrationFailed] when the
  /// file is corrupt or unreadable.
  DatabaseSnapshot inspectPlaintext(String path);

  /// Writes a consistent plaintext copy of [sourcePath] to
  /// [destPath] (`VACUUM INTO`, so WAL content is included). The
  /// destination must not exist.
  void createPlaintextBackupCopy(String sourcePath, String destPath);

  /// Exports the plaintext database at [sourcePath] into a new
  /// SQLCipher-encrypted file at [destPath] via
  /// `ATTACH ... KEY` + `sqlcipher_export`, preserving
  /// `user_version`/`application_id` (which `sqlcipher_export`
  /// does not copy). The destination must not exist.
  void exportPlaintextToEncrypted(
    String sourcePath,
    String destPath,
    DatabaseKey key,
  );

  /// Opens an encrypted database with [key], integrity-checks it
  /// and snapshots it. Throws
  /// [DatabaseEncryptionFailure.wrongKeyOrCorrupt] when the key
  /// does not decrypt the file or the file is corrupt.
  DatabaseSnapshot inspectEncrypted(String path, DatabaseKey key);
}

/// Points `package:sqlite3` at the SQLCipher library shipped by
/// `sqlcipher_flutter_libs` and (optionally) at an app-private temp
/// directory, since Android has no writable `/tmp`.
///
/// Must run in **every** isolate that opens the database: the main
/// isolate (migration + key probe) and Drift's background isolate
/// (via `isolateSetup`, a top-level tear-off of this function).
/// Idempotent.
void configureSqlCipherLibrary({String? tempDirectoryPath}) {
  if (Platform.isAndroid) {
    // The sqlite3 package would otherwise dlopen the system
    // libsqlite3.so (plaintext). openCipherOnAndroid loads the
    // bundled libsqlcipher.so, with the old-Android full-path
    // fallback built in.
    open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
  }
  // iOS/macOS: SQLCipher is linked into the process by the pod, and
  // the default loader falls back to the process symbols.
  // Windows/Linux: sqlcipher_flutter_libs bundles the library next
  // to the executable (sqlite3.dll / plugin .so), which the default
  // loader finds. On every platform the cipher_version probe is
  // the real guard: if a plaintext library is ever loaded instead,
  // opening fails closed rather than writing plaintext.
  if (tempDirectoryPath != null) {
    sqlite3.tempDirectory = tempDirectoryPath;
  }
}

/// Applies the raw key to a freshly opened connection and proves
/// the library is SQLCipher before Drift runs any statement.
/// Used as Drift's `setup` callback in the background isolate; the
/// closure capturing [keyHex] (a plain String) is sendable.
void applyEncryptionKeyToConnection(Database database, String keyHex) {
  // Re-validate at the point of interpolation: pragmas cannot take
  // bound parameters, so the strict hex check is the injection
  // defence. DatabaseKey.parse throws keyInvalid on anything else.
  final key = DatabaseKey.parse(keyHex);
  if (!_cipherVersion(database)) {
    throw const DatabaseEncryptionException(
      DatabaseEncryptionFailure.cipherUnavailable,
    );
  }
  database.execute('PRAGMA key = "x\'${key.hex}\'"');
  // Keep intermediate b-trees in RAM so no plaintext temp file can
  // appear next to the encrypted database.
  database.execute('PRAGMA temp_store = MEMORY');
}

bool _cipherVersion(Database database) {
  final rows = database.select('PRAGMA cipher_version');
  if (rows.isEmpty) return false;
  final value = rows.first.values.first;
  return value is String && value.isNotEmpty;
}

/// [CipherDatabaseEngine] over `package:sqlite3` + SQLCipher.
class SqlCipherEngine implements CipherDatabaseEngine {
  bool? _cipherAvailable;

  @override
  bool get cipherAvailable {
    final cached = _cipherAvailable;
    if (cached != null) return cached;
    final Database probe;
    try {
      probe = sqlite3.openInMemory();
    } catch (error) {
      throw DatabaseEncryptionException(
        DatabaseEncryptionFailure.cipherUnavailable,
        cause: error,
      );
    }
    try {
      return _cipherAvailable = _cipherVersion(probe);
    } finally {
      probe.dispose();
    }
  }

  @override
  DatabaseSnapshot inspectPlaintext(String path) {
    final db = _open(path, DatabaseEncryptionFailure.migrationFailed);
    try {
      return _snapshot(db, failure: DatabaseEncryptionFailure.migrationFailed);
    } finally {
      db.dispose();
    }
  }

  @override
  void createPlaintextBackupCopy(String sourcePath, String destPath) {
    final db = _open(sourcePath, DatabaseEncryptionFailure.migrationFailed);
    try {
      // Fold any WAL content into the main file first so the copy
      // (and the later export) sees every committed row.
      db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      db.execute("VACUUM INTO '${_escapeSqlString(destPath)}'");
    } on SqliteException catch (error) {
      throw DatabaseEncryptionException(
        DatabaseEncryptionFailure.migrationFailed,
        cause: error,
      );
    } finally {
      db.dispose();
    }
  }

  @override
  void exportPlaintextToEncrypted(
    String sourcePath,
    String destPath,
    DatabaseKey key,
  ) {
    final db = _open(sourcePath, DatabaseEncryptionFailure.migrationFailed);
    try {
      db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      final userVersion = _pragmaInt(db, 'user_version');
      final applicationId = _pragmaInt(db, 'application_id');
      // ATTACH path/key cannot be bound parameters in a pragma-like
      // position across SQLCipher versions, so both are escaped /
      // strictly validated instead: the path has its quotes doubled
      // and the key is proven 64-char hex by DatabaseKey.
      db.execute(
        "ATTACH DATABASE '${_escapeSqlString(destPath)}' "
        "AS encrypted KEY \"x'${key.hex}'\"",
      );
      try {
        db.select('SELECT sqlcipher_export(\'encrypted\')');
        // sqlcipher_export copies schema + data but not the header
        // fields Drift relies on; carry them over explicitly.
        db.execute('PRAGMA encrypted.user_version = $userVersion');
        db.execute('PRAGMA encrypted.application_id = $applicationId');
      } finally {
        db.execute('DETACH DATABASE encrypted');
      }
    } on SqliteException catch (error) {
      throw DatabaseEncryptionException(
        DatabaseEncryptionFailure.migrationFailed,
        cause: error,
      );
    } finally {
      db.dispose();
    }
  }

  @override
  DatabaseSnapshot inspectEncrypted(String path, DatabaseKey key) {
    final db = _open(path, DatabaseEncryptionFailure.wrongKeyOrCorrupt);
    try {
      if (!_cipherVersion(db)) {
        throw const DatabaseEncryptionException(
          DatabaseEncryptionFailure.cipherUnavailable,
        );
      }
      db.execute('PRAGMA key = "x\'${key.hex}\'"');
      db.execute('PRAGMA temp_store = MEMORY');
      return _snapshot(
        db,
        failure: DatabaseEncryptionFailure.wrongKeyOrCorrupt,
      );
    } on SqliteException catch (error) {
      // Wrong key and corrupt file both surface here (SQLCipher
      // reports SQLITE_NOTADB on first read). The file is untouched.
      throw DatabaseEncryptionException(
        DatabaseEncryptionFailure.wrongKeyOrCorrupt,
        cause: error,
      );
    } finally {
      db.dispose();
    }
  }

  Database _open(String path, DatabaseEncryptionFailure failure) {
    try {
      // readWrite (no create): inspecting/exporting must never
      // create a file where the caller believes one exists.
      return sqlite3.open(path, mode: OpenMode.readWrite);
    } catch (error) {
      throw DatabaseEncryptionException(failure, cause: error);
    }
  }

  DatabaseSnapshot _snapshot(
    Database db, {
    required DatabaseEncryptionFailure failure,
  }) {
    try {
      final integrity = db.select('PRAGMA integrity_check');
      final ok = integrity.length == 1 && integrity.first.values.first == 'ok';
      if (!ok) {
        throw DatabaseEncryptionException(failure);
      }
      final tables = db.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' "
        "AND name NOT LIKE 'sqlite_%' ORDER BY name",
      );
      final counts = <String, int>{};
      for (final row in tables) {
        final name = row['name'] as String;
        final count = db.select(
          'SELECT COUNT(*) AS c FROM "${_escapeIdentifier(name)}"',
        );
        counts[name] = count.first['c'] as int;
      }
      return DatabaseSnapshot(
        userVersion: _pragmaInt(db, 'user_version'),
        applicationId: _pragmaInt(db, 'application_id'),
        tableRowCounts: counts,
      );
    } on SqliteException catch (error) {
      throw DatabaseEncryptionException(failure, cause: error);
    }
  }

  int _pragmaInt(Database db, String pragma) {
    final rows = db.select('PRAGMA $pragma');
    final value = rows.first.values.first;
    return value is int ? value : 0;
  }

  static String _escapeSqlString(String value) => value.replaceAll("'", "''");

  static String _escapeIdentifier(String value) => value.replaceAll('"', '""');
}
