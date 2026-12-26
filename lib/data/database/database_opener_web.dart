/// Phase 1.2 — web opener: **unencrypted preview only**.
///
/// The bundled `sqlite3.wasm` (served locally from `web/`, no CDN)
/// is plain SQLite without SQLCipher, so the web build cannot
/// encrypt its database. This is a deliberate, documented preview
/// limitation — the shipped Android app is always encrypted — and
/// no key is generated or stored on web, so nothing here can be
/// mistaken for protection. If the web build ever becomes a real
/// product surface, it needs a SQLCipher Wasm build before it may
/// hold real user data.
library;

import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:sqlite3/wasm.dart';

const String _databaseName = 'personal_life_os';

/// Opens the preview database exactly as `drift_flutter` did
/// (OPFS/IndexedDB via the drift worker), minus the dependency.
Future<DatabaseConnection> openAppDatabaseConnection() async {
  final result = await WasmDatabase.open(
    databaseName: _databaseName,
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
  );
  return result.resolvedExecutor;
}

/// Scratch executor for restore verification: in-memory Wasm
/// database, so checked rows are never persisted (the pre-1.2
/// code used a named, persistent scratch database).
Future<QueryExecutor> openTempVerificationExecutor() async {
  final sqlite3 = await WasmSqlite3.loadFromUrl(Uri.parse('sqlite3.wasm'));
  sqlite3.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
  return WasmDatabase.inMemory(sqlite3);
}

/// No key exists on web (see library doc), so there is nothing to
/// delete. Kept so settings/coordinator code is platform-agnostic.
Future<bool> deleteDatabaseEncryptionKeyAfterDataWipe() async => false;
