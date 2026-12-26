import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lifeos_backup_codec.dart';

/// Daily local auto-backup, fully silent. (Owner order
/// 2026-12-15: the weekly manual-backup reminder was removed
/// entirely — backup happens in the background, the user is
/// never nudged about it.)
///
/// ## Encryption / threat model (honest)
///
/// Auto-backups must run unattended, so they cannot ask for the
/// user's backup password, and we never store that password.
/// Instead each auto-backup is encrypted with the SAME
/// `.lifeos` codec (AES-256-GCM) using a random 256-bit
/// **device key** generated once and kept in
/// `flutter_secure_storage` (Android Keystore-backed). The files
/// live in app-private storage (`getApplicationSupportDirectory`
/// → `auto_backups/`), which other apps cannot read on a
/// non-rooted phone, and `allowBackup=false` keeps them out of
/// cloud device backups.
///
/// What this does and does not protect against:
/// * Protects: another app / a copied file on its own — without
///   the Keystore key the file is unreadable, exactly like a
///   password backup whose password nobody knows.
/// * Does NOT protect: someone with the unlocked phone, or a
///   rooted phone — the app itself can read the key, by design,
///   so the auto-backup can be restored from inside the app.
///   That is the same trust level as the live database itself.
/// * Auto-backups are therefore a safety net against accidental
///   deletion / a bad restore / app data corruption on THIS
///   phone. They do not survive losing the phone — that is what
///   the silent Google-account sync and the password-protected
///   manual backup + share sheet are for.
///
/// If secure storage is unavailable or fails, auto-backup
/// silently does nothing rather than writing plaintext — a
/// missing safety net is better than a plaintext copy of
/// everything. (Callers get `null`/false, never an exception
/// with raw text for the UI.)

/// Where the device key lives. Abstracted so tests can use an
/// in-memory store and the coordinator can swap implementations.
abstract interface class BackupKeyStore {
  Future<String?> readDeviceKey();
  Future<void> writeDeviceKey(String base64Key);
  Future<void> deleteDeviceKey();
}

/// Production key store: Android Keystore via secure storage.
class SecureBackupKeyStore implements BackupKeyStore {
  const SecureBackupKeyStore([this._storage = const FlutterSecureStorage()]);

  static const String storageKey = 'lifeos_auto_backup_device_key_v1';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readDeviceKey() => _storage.read(key: storageKey);

  @override
  Future<void> writeDeviceKey(String base64Key) =>
      _storage.write(key: storageKey, value: base64Key);

  @override
  Future<void> deleteDeviceKey() => _storage.delete(key: storageKey);
}

/// One auto-backup file on disk.
class AutoBackupEntry {
  const AutoBackupEntry({required this.file, required this.createdAt});

  final File file;
  final DateTime createdAt;
}

/// Result of a startup auto-backup check, for the coordinator
/// wiring in main() and for the settings UI.
class AutoBackupStatus {
  const AutoBackupStatus({
    required this.lastAutoBackupAt,
    required this.createdNow,
  });

  final DateTime? lastAutoBackupAt;

  /// True when this check actually wrote a new auto-backup.
  final bool createdNow;
}

/// Builds the backup document to encrypt. Kept as a callback so
/// this file does not depend on the database layer (and tests
/// can feed a fixed document).
typedef BackupDocumentProvider = Future<Map<String, Object?>> Function();

class AutoBackupManager {
  AutoBackupManager({
    required BackupDocumentProvider documentProvider,
    BackupKeyStore keyStore = const SecureBackupKeyStore(),
    Future<Directory> Function()? directoryProvider,
    SharedPreferences? prefs,
    LifeosBackupCodec codec = const LifeosBackupCodec(),
    DateTime Function()? now,
  }) : _documentProvider = documentProvider,
       _keyStore = keyStore,
       _directoryProvider = directoryProvider ?? _defaultDirectory,
       _prefs = prefs,
       _codec = codec,
       _now = now ?? DateTime.now;

  final BackupDocumentProvider _documentProvider;
  final BackupKeyStore _keyStore;
  final Future<Directory> Function() _directoryProvider;
  final SharedPreferences? _prefs;
  final LifeosBackupCodec _codec;
  final DateTime Function() _now;

  /// How many daily auto-backups are kept.
  static const int keepCount = 7;

  /// Minimum gap between auto-backups.
  static const Duration autoBackupInterval = Duration(hours: 24);

  static const String _prefsLastAuto = 'backup_last_auto_at';

  /// Legacy keys of the removed manual-backup reminder; only
  /// cleared by [clearAll] so no stale state survives a wipe.
  static const String _prefsLastManual = 'backup_last_manual_at';
  static const String _prefsReminderDismissed = 'backup_reminder_dismissed_at';

  static Future<Directory> _defaultDirectory() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/auto_backups');
  }

  Future<SharedPreferences> _preferences() async =>
      _prefs ?? SharedPreferences.getInstance();

  // ----------------------------------------------------------------
  // Coordinator API (main() startup wiring)
  // ----------------------------------------------------------------

  /// Call once at startup (after the database is ready). Creates
  /// today's auto-backup if the last one is ≥24h old (or none
  /// exists) and prunes to the newest [keepCount]. Fully silent:
  /// no banner, no snackbar, no reminder of any kind.
  ///
  /// Never throws: every failure is swallowed into the status,
  /// because a backup hiccup must never block app startup.
  Future<AutoBackupStatus> runStartupCheck() async {
    var created = false;
    try {
      created = await maybeCreateDailyBackup();
    } catch (_) {
      created = false;
    }
    return status(createdNow: created);
  }

  /// Current state without creating anything (settings UI).
  Future<AutoBackupStatus> status({bool createdNow = false}) async {
    DateTime? lastAuto;
    try {
      final prefs = await _preferences();
      lastAuto = _readTime(prefs, _prefsLastAuto);
    } catch (_) {
      // Preferences unreadable: report "unknown".
    }
    return AutoBackupStatus(lastAutoBackupAt: lastAuto, createdNow: createdNow);
  }

  // ----------------------------------------------------------------
  // Auto-backup files
  // ----------------------------------------------------------------

  /// Creates an auto-backup when due (none yet, or the newest is
  /// ≥[autoBackupInterval] old). Returns true when a file was
  /// written. Prunes to [keepCount] afterwards.
  Future<bool> maybeCreateDailyBackup() async {
    final existing = await listAutoBackups();
    final now = _now();
    if (existing.isNotEmpty &&
        now.difference(existing.first.createdAt) < autoBackupInterval) {
      return false;
    }
    final entry = await createAutoBackup();
    return entry != null;
  }

  /// Writes one auto-backup now (also used for the automatic
  /// pre-restore snapshot, with [prefix] `pre-restore`), prunes
  /// the daily set to [keepCount], and returns the entry.
  /// Returns null when the device key cannot be obtained —
  /// never writes plaintext.
  Future<AutoBackupEntry?> createAutoBackup({String prefix = 'auto'}) async {
    final password = await _devicePassword();
    if (password == null) return null;
    final now = _now();
    final document = await _documentProvider();
    final bytes = await _codec.encrypt(
      document,
      password: password,
      createdAt: now,
      // The device key is 256 random bits, so a heavy KDF adds
      // nothing against brute force; keep it light so the daily
      // backup and pre-restore snapshot stay fast. The file
      // header records these parameters honestly.
      kdfMemoryKiB: 1024,
      kdfIterations: 1,
      kdfParallelism: 1,
    );
    final dir = await _directoryProvider();
    await dir.create(recursive: true);
    final stamp = now.toIso8601String().replaceAll(RegExp(r'[:.]'), '-');
    final file = File('${dir.path}/$prefix-$stamp.lifeos');
    await file.writeAsBytes(bytes, flush: true);
    if (prefix == 'auto') {
      try {
        final prefs = await _preferences();
        await prefs.setString(_prefsLastAuto, now.toIso8601String());
      } catch (_) {}
      await pruneAutoBackups();
    }
    return AutoBackupEntry(file: file, createdAt: now);
  }

  /// All daily auto-backups, newest first. The timestamp is
  /// read from the (AAD-bound) header, falling back to the
  /// file's modification time for unreadable files.
  Future<List<AutoBackupEntry>> listAutoBackups() async {
    final dir = await _directoryProvider();
    if (!await dir.exists()) return const [];
    final entries = <AutoBackupEntry>[];
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (!name.startsWith('auto-') || !name.endsWith('.lifeos')) {
        continue;
      }
      DateTime created;
      try {
        created = LifeosBackupCodec.readHeader(
          await entity.readAsBytes(),
        ).createdAt.toLocal();
      } catch (_) {
        created = (await entity.stat()).modified;
      }
      entries.add(AutoBackupEntry(file: entity, createdAt: created));
    }
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  /// Deletes all but the newest [keepCount] daily auto-backups.
  /// Pre-restore snapshots are never pruned here.
  Future<void> pruneAutoBackups() async {
    final entries = await listAutoBackups();
    for (final entry in entries.skip(keepCount)) {
      try {
        await entry.file.delete();
      } catch (_) {}
    }
  }

  /// Decrypts an auto-backup / pre-restore snapshot with the
  /// device key and returns the backup document. Throws
  /// [BackupFileException] (friendly) when the key is missing
  /// or the file is unreadable.
  Future<Map<String, Object?>> readAutoBackup(File file) async {
    final password = await _devicePassword(createIfMissing: false);
    if (password == null) {
      throw const BackupFileException(
        BackupFileError.corrupt,
        'این پشتیبان خودکار روی این گوشی باز نمی‌شه. '
        'از یه پشتیبان دیگه استفاده کن.',
      );
    }
    return _codec.decrypt(await file.readAsBytes(), password: password);
  }

  /// Deletes every auto-backup and pre-restore snapshot, the
  /// device key, and legacy reminder state. Called from the
  /// delete-all-data flow: "delete everything" must not leave a
  /// restorable copy behind. Best-effort, never throws.
  Future<void> clearAll() async {
    try {
      final dir = await _directoryProvider();
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (entity is File && entity.path.endsWith('.lifeos')) {
            try {
              await entity.delete();
            } catch (_) {}
          }
        }
      }
    } catch (_) {}
    try {
      await _keyStore.deleteDeviceKey();
    } catch (_) {}
    try {
      final prefs = await _preferences();
      await prefs.remove(_prefsLastAuto);
      await prefs.remove(_prefsLastManual);
      await prefs.remove(_prefsReminderDismissed);
    } catch (_) {}
  }

  /// The device key as a base64 "password" for the codec.
  /// Generated once (256 random bits) and stored in secure
  /// storage. Returns null on any storage failure.
  Future<String?> _devicePassword({bool createIfMissing = true}) async {
    try {
      final existing = await _keyStore.readDeviceKey();
      if (existing != null && existing.isNotEmpty) return existing;
      if (!createIfMissing) return null;
      final key = await AesGcm.with256bits().newSecretKey();
      final bytes = await key.extractBytes();
      final encoded = base64Encode(bytes);
      await _keyStore.writeDeviceKey(encoded);
      // Read back: only trust the key once it is really stored,
      // otherwise the backup we are about to write could never
      // be opened again.
      final stored = await _keyStore.readDeviceKey();
      return stored == encoded ? encoded : null;
    } catch (_) {
      return null;
    }
  }

  DateTime? _readTime(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    return raw == null ? null : DateTime.tryParse(raw);
  }
}
