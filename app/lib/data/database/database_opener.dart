/// Phase 1.2 — conditional database opener, replacing
/// `drift_flutter`'s `driftDatabase()` (removed because it depends
/// on `sqlite3_flutter_libs`, whose plugin class collides with
/// `sqlcipher_flutter_libs`).
///
/// Every platform provides the same three functions:
///
/// * `openAppDatabaseConnection()` — the live database.
///   Native: SQLCipher-encrypted file, plaintext v1.0.0 databases
///   migrated in place, fail-closed on any key/cipher problem.
///   Web: **unencrypted preview** (bundled sqlite3.wasm has no
///   SQLCipher; documented in `database_opener_web.dart`).
/// * `openTempVerificationExecutor()` — scratch database for
///   restore verification. Always in-memory, so decrypted backup
///   rows never touch a plaintext file.
/// * `deleteDatabaseEncryptionKeyAfterDataWipe()` — key lifecycle
///   for delete-all-data: refuses while the database file exists.
library;

export 'database_opener_stub.dart'
    if (dart.library.js_interop) 'database_opener_web.dart'
    if (dart.library.ffi) 'database_opener_native.dart';
