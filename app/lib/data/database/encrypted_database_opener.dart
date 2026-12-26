/// Phase 1.2 — prepares the on-disk database for an encrypted open:
/// classifies the existing file, manages the key, migrates a
/// plaintext v1.0.0 database in place, and recovers from a crash
/// mid-migration. Returns the key Drift's `setup` must apply.
///
/// Invariants (fail closed, never plaintext):
///
/// * If SQLCipher is not actually loaded, nothing is opened,
///   created or migrated — [DatabaseEncryptionFailure
///   .cipherUnavailable] is thrown before any file is touched.
/// * An encrypted file is never overwritten, and its key is never
///   replaced: missing/unreadable/invalid/wrong key all throw with
///   the file byte-for-byte untouched.
/// * A plaintext file is migrated only after (1) an integrity-
///   checked snapshot, (2) a consistent plaintext backup copy in
///   the same app-private directory, and (3) a verified encrypted
///   export (integrity + `user_version` + every table's row count)
///   in a temp file in the same directory. The swap is two renames
///   in that directory; any failure restores/leaves the original.
/// * The plaintext backup/rollback copies exist only for the
///   duration of the migration. Keeping one forever would defeat
///   the encryption, so they are deleted once the encrypted file
///   is in place and re-verified — and a later launch that finds
///   them next to a healthy encrypted database (crash during
///   cleanup) deletes them then. Long-term recovery is the
///   encrypted `.lifeos` backup (Phase 1.3), not a plaintext copy.
library;

import 'dart:io';

import 'cipher_database_engine.dart';
import 'database_encryption.dart';

/// File names used next to the database during migration. All live
/// in the same app-private directory as the database itself, which
/// is what makes the renames atomic and keeps every copy inside
/// the app sandbox.
class EncryptedDatabaseFiles {
  EncryptedDatabaseFiles(this.databaseFile);

  /// The live database file (`personal_life_os.sqlite` in the
  /// application documents directory — the exact path
  /// `drift_flutter` used before Phase 1.2, so existing installs
  /// are found and migrated).
  final File databaseFile;

  String get _base => databaseFile.path;

  /// Encrypted export target, verified before the swap.
  File get migrationTempFile => File('$_base.sqlcipher-tmp');

  /// The original plaintext file, held only across the swap.
  File get rollbackFile => File('$_base.pre-encryption-rollback');

  /// Consistent plaintext copy taken before migration starts.
  File get backupFile => File('$_base.pre-encryption-backup');

  /// SQLite sidecars of the live file. After the swap these belong
  /// to the old plaintext database and must not be replayed into
  /// the encrypted one.
  List<File> get sidecarFiles => [
    File('$_base-wal'),
    File('$_base-shm'),
    File('$_base-journal'),
  ];
}

/// The migration/opening state machine. Engine and key store are
/// injected so every branch is unit-testable with fakes and real
/// temp files.
class EncryptedDatabasePreparer {
  EncryptedDatabasePreparer({
    required this.files,
    required this.keyStore,
    required this.engine,
  });

  final EncryptedDatabaseFiles files;
  final DatabaseKeyStore keyStore;
  final CipherDatabaseEngine engine;

  /// Runs recovery + classification + (when needed) migration and
  /// returns the key for the database at [EncryptedDatabaseFiles
  /// .databaseFile]. On return the file is either absent (fresh
  /// install — Drift creates it encrypted via the setup key) or a
  /// verified SQLCipher file. Throws [DatabaseEncryptionException]
  /// otherwise, with the original data untouched.
  Future<DatabaseKey> prepare() async {
    if (!engine.cipherAvailable) {
      throw const DatabaseEncryptionException(
        DatabaseEncryptionFailure.cipherUnavailable,
      );
    }
    _recoverInterruptedSwap();

    switch (_classify(files.databaseFile)) {
      case DatabaseFileKind.absent:
        return _prepareFresh();
      case DatabaseFileKind.plaintext:
        return _migratePlaintext();
      case DatabaseFileKind.encryptedOrUnknown:
        return _prepareEncrypted();
    }
  }

  // -- crash recovery -------------------------------------------------

  /// A crash between the two swap renames leaves the live name
  /// absent with the plaintext original in the rollback slot (and
  /// possibly an encrypted temp). Restore the original so the
  /// normal plaintext path re-runs the whole migration. A crash
  /// after the swap leaves plaintext copies next to a healthy
  /// encrypted file; [_prepareEncrypted] deletes those after
  /// verifying the live file.
  void _recoverInterruptedSwap() {
    if (_classify(files.databaseFile) != DatabaseFileKind.absent) return;
    if (files.rollbackFile.existsSync()) {
      _deleteIfExists(files.databaseFile); // zero-length placeholder
      files.rollbackFile.renameSync(files.databaseFile.path);
      _deleteIfExists(files.migrationTempFile);
    } else if (files.backupFile.existsSync() &&
        _classify(files.backupFile) == DatabaseFileKind.plaintext) {
      // Live file and rollback both gone but the pre-migration
      // backup remains: restore it rather than starting empty.
      _deleteIfExists(files.databaseFile);
      files.backupFile.renameSync(files.databaseFile.path);
      _deleteIfExists(files.migrationTempFile);
    }
  }

  // -- fresh install ----------------------------------------------------

  Future<DatabaseKey> _prepareFresh() async {
    // A zero-length file is not a database; remove it so Drift
    // creates the encrypted file from the first write.
    _deleteIfExists(files.databaseFile);
    _deleteIfExists(files.migrationTempFile);
    final stored = await _readStoredKey();
    if (stored != null) {
      // Key stored by a launch that crashed before creating the
      // file: reuse it, the database it belongs to does not exist
      // yet. An invalid stored key protects nothing when no
      // database exists, so it is safe to replace below.
      try {
        return DatabaseKey.parse(stored);
      } on DatabaseEncryptionException {
        // fall through to regeneration
      }
    }
    return _generateAndStoreKey();
  }

  // -- existing encrypted database --------------------------------------

  Future<DatabaseKey> _prepareEncrypted() async {
    final key = await _requireStoredKey();
    // Prove the key decrypts this exact file (integrity + snapshot)
    // before Drift opens it; a wrong key throws here with the file
    // untouched instead of failing obscurely inside Drift.
    engine.inspectEncrypted(files.databaseFile.path, key);
    // Migration finished in a previous launch but cleanup was
    // interrupted: the plaintext copies must not linger.
    _deleteMigrationCopies();
    return key;
  }

  // -- plaintext migration ------------------------------------------------

  Future<DatabaseKey> _migratePlaintext() async {
    final before = engine.inspectPlaintext(files.databaseFile.path);
    final key = await _existingOrGeneratedKey();

    _deleteIfExists(files.migrationTempFile);
    _deleteIfExists(files.backupFile);
    _deleteIfExists(files.rollbackFile);
    try {
      engine.createPlaintextBackupCopy(
        files.databaseFile.path,
        files.backupFile.path,
      );
      final backupSnapshot = engine.inspectPlaintext(files.backupFile.path);
      if (!backupSnapshot.matches(before)) {
        throw const DatabaseEncryptionException(
          DatabaseEncryptionFailure.migrationFailed,
        );
      }

      engine.exportPlaintextToEncrypted(
        files.databaseFile.path,
        files.migrationTempFile.path,
        key,
      );
      final exported = engine.inspectEncrypted(
        files.migrationTempFile.path,
        key,
      );
      if (!exported.matches(before)) {
        throw const DatabaseEncryptionException(
          DatabaseEncryptionFailure.migrationFailed,
        );
      }
    } catch (error) {
      // Original file was never touched; remove the copies so no
      // extra plaintext lingers, then fail closed (the app must
      // not continue on the plaintext database).
      _deleteIfExists(files.migrationTempFile);
      _deleteIfExists(files.backupFile);
      throw _asMigrationFailure(error);
    }

    _swapInEncryptedFile(before, key);
    _deleteMigrationCopies();
    return key;
  }

  /// Two same-directory renames (atomic on Android/Linux), then a
  /// final verification of the file under its live name. Any
  /// failure puts the plaintext original back.
  void _swapInEncryptedFile(DatabaseSnapshot before, DatabaseKey key) {
    try {
      files.databaseFile.renameSync(files.rollbackFile.path);
      try {
        files.migrationTempFile.renameSync(files.databaseFile.path);
      } catch (_) {
        files.rollbackFile.renameSync(files.databaseFile.path);
        rethrow;
      }
      // Sidecars belong to the plaintext database; the export
      // already folded WAL content in (checkpoint before export).
      for (final sidecar in files.sidecarFiles) {
        _deleteIfExists(sidecar);
      }
      final live = engine.inspectEncrypted(files.databaseFile.path, key);
      if (!live.matches(before)) {
        throw const DatabaseEncryptionException(
          DatabaseEncryptionFailure.migrationFailed,
        );
      }
    } catch (error) {
      // Restore the original if the encrypted file is in place (or
      // the live name is missing) and the rollback copy exists.
      if (files.rollbackFile.existsSync()) {
        _deleteIfExists(files.databaseFile);
        files.rollbackFile.renameSync(files.databaseFile.path);
      }
      _deleteIfExists(files.migrationTempFile);
      _deleteIfExists(files.backupFile);
      throw _asMigrationFailure(error);
    }
  }

  // -- key handling -------------------------------------------------------

  /// Reads the stored key hex; null only when genuinely absent.
  /// Storage errors become [DatabaseEncryptionFailure
  /// .keyUnreadable] — never silently treated as "missing", which
  /// could lead to generating a replacement key.
  Future<String?> _readStoredKey() async {
    try {
      return await keyStore.read();
    } catch (error) {
      throw DatabaseEncryptionException(
        DatabaseEncryptionFailure.keyUnreadable,
        cause: error,
      );
    }
  }

  /// The stored key, required: an encrypted database exists, so
  /// missing/invalid/unreadable all fail closed and nothing is
  /// overwritten.
  Future<DatabaseKey> _requireStoredKey() async {
    final stored = await _readStoredKey();
    if (stored == null) {
      throw const DatabaseEncryptionException(
        DatabaseEncryptionFailure.keyMissing,
      );
    }
    return DatabaseKey.parse(stored);
  }

  /// For the plaintext path: reuse a valid stored key (a previous
  /// migration attempt may have stored one), otherwise generate.
  /// A stored-but-invalid or unreadable key fails closed instead of
  /// being overwritten — the plaintext data is still intact and the
  /// storage problem may be recoverable.
  Future<DatabaseKey> _existingOrGeneratedKey() async {
    final stored = await _readStoredKey();
    if (stored != null) return DatabaseKey.parse(stored);
    return _generateAndStoreKey();
  }

  /// Generates, stores and reads back a fresh key. The read-back
  /// proves the value that will be needed on the next launch is
  /// really retrievable before any file is encrypted with it.
  Future<DatabaseKey> _generateAndStoreKey() async {
    final key = DatabaseKey.generate();
    try {
      await keyStore.write(key.hex);
    } catch (error) {
      throw DatabaseEncryptionException(
        DatabaseEncryptionFailure.keyUnreadable,
        cause: error,
      );
    }
    final readBack = await _readStoredKey();
    if (readBack != key.hex) {
      throw const DatabaseEncryptionException(
        DatabaseEncryptionFailure.keyUnreadable,
      );
    }
    return key;
  }

  // -- helpers --------------------------------------------------------------

  DatabaseFileKind _classify(File file) {
    if (!file.existsSync()) return DatabaseFileKind.absent;
    final raf = file.openSync();
    try {
      return classifyDatabaseHeader(raf.readSync(16));
    } finally {
      raf.closeSync();
    }
  }

  void _deleteMigrationCopies() {
    _deleteIfExists(files.migrationTempFile);
    _deleteIfExists(files.rollbackFile);
    _deleteIfExists(files.backupFile);
  }

  void _deleteIfExists(File file) {
    if (file.existsSync()) file.deleteSync();
  }

  DatabaseEncryptionException _asMigrationFailure(Object error) {
    if (error is DatabaseEncryptionException) return error;
    return DatabaseEncryptionException(
      DatabaseEncryptionFailure.migrationFailed,
      cause: error,
    );
  }
}
