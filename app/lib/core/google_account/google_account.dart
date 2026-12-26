import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/app_database.dart';
import '../../data/backup/lifeos_backup_codec.dart';
import '../../data/database/backup_service.dart';

/// Google account with silent background sync («حساب گوگل»).
///
/// Owner order (2026-12-15): like professional apps, the user
/// only sees login. There are NO backup buttons, NO auto-backup
/// toggle, NO password prompts and NO backup status in the UI.
/// After sign-in everything happens in the background:
/// * fresh/empty phone + a Drive backup → restored automatically;
/// * phone with data → encrypted backup uploaded in the
///   background (on sign-in, app start, settings open; throttled,
///   retried quietly when offline);
/// * conflict (Drive copy newer, phone also has data) → local
///   data is kept and uploaded as the newest copy; a newer local
///   database is never silently overwritten;
/// * sign-out stops sync and never touches local data.
/// Only login failures are shown to the user. Sync failures are
/// retried quietly — never dialogs, never fake success.
///
/// Session persistence law (owner order 2026-12-15, phone
/// verdict: leaving/re-entering the app logged him out): once
/// signed in, the user stays signed in forever — app closed,
/// phone rebooted — until they explicitly tap «خروج از حساب».
/// Root cause of the logout: every cold start began from a
/// null in-memory account and `refresh()` treated a null/failed
/// `attemptLightweightAuthentication()` (Credential Manager
/// hiccup, no network, Iran reachability, Testing-mode token
/// expiry — lightweight auth hides all of these as plain null)
/// as "signed out", flashing/showing the login button. Fix:
/// the signed-in profile is cached in secure storage and shown
/// immediately on cold start; lightweight restore runs behind
/// it and only ever updates the session — a null or failed
/// restore NEVER clears a cached session. Only explicit
/// sign-out clears the cache.
///
/// Encryption (Phase 4 decision): the random 256-bit sync key
/// lives ONLY in this phone's secure storage — it is never
/// uploaded next to the ciphertext it protects. Drive holds
/// only the AES-256-GCM + Argon2id `.lifeos` backup, so whoever
/// obtains the Drive folder alone gets ciphertext without a
/// key. The trade-off is explicit: a fresh phone needs the
/// recovery key (exportable/importable in account settings)
/// before it can restore; until then the remote backup is left
/// untouched and never overwritten. Legacy installs that still
/// have the old plaintext key file in Drive are migrated once:
/// the old key restores/uploads one last time, then a fresh key
/// is generated, a fresh backup is uploaded under it, and the
/// legacy key file plus old-key backups are deleted. The
/// manual local backup keeps its own user password. This is
/// documented in PRIVACY.md.
///
/// Legacy note: Drive backups made by the previous manual flow
/// were encrypted with a user-chosen password and have no sync
/// key file. They cannot be restored silently (we never guess a
/// password); they are left untouched until normal pruning, and
/// the first silent upload creates a key-based copy.
///
/// Iran honesty: personal Google services may or may not be
/// reachable depending on network/sanctions enforcement. Sync
/// therefore degrades quietly and retries; local data and the
/// manual local backup always keep working.

/// **Web application** OAuth client ID (serverClientId) from the
/// owner's Google Cloud project `personal-life-os-517803`
/// (console setup done 2026-12-15; status in GOOGLE-SETUP.md).
/// A client ID is not a secret. Can still be overridden at build
/// time: `--dart-define=LIFEOS_GOOGLE_WEB_CLIENT_ID=...`
const String googleWebClientIdPlaceholder =
    '948674814881-er33kklcopikj5rdrl8gf8vigcs2nld7.apps.googleusercontent.com';

const String googleWebClientId = String.fromEnvironment(
  'LIFEOS_GOOGLE_WEB_CLIENT_ID',
  defaultValue: googleWebClientIdPlaceholder,
);

/// Optional iOS/macOS OAuth client ID (Android does not need it;
/// Android is recognised by package name + signing SHA-1).
const String googleIosClientId = String.fromEnvironment(
  'LIFEOS_GOOGLE_IOS_CLIENT_ID',
);

const String driveAppDataScope =
    'https://www.googleapis.com/auth/drive.appdata';

bool get googleAccountConfigured => googleWebClientId.trim().isNotEmpty;

enum GoogleAccountErrorKind {
  unconfigured,
  unsupported,
  cancelled,
  unavailable,
  permission,
  quota,
  unknown,
}

class GoogleAccountException implements Exception {
  const GoogleAccountException(this.kind, this.message);

  final GoogleAccountErrorKind kind;

  /// Localization key, safe to show after resolving through
  /// AppStrings.text. Never raw provider text.
  final String message;

  @override
  String toString() => 'GoogleAccountException($kind): $message';
}

const String googleUnavailableMessage = 'googleUnavailable';

@immutable
class GoogleAccountInfo {
  const GoogleAccountInfo({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;

  String get label => (displayName == null || displayName!.trim().isEmpty)
      ? email
      : displayName!.trim();

  Map<String, Object?> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
  };

  static GoogleAccountInfo? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = '${json['id'] ?? ''}';
    final email = '${json['email'] ?? ''}';
    if (id.isEmpty || email.isEmpty) return null;
    String? text(Object? value) {
      final s = value == null ? '' : '$value';
      return s.isEmpty ? null : s;
    }

    return GoogleAccountInfo(
      id: id,
      email: email,
      displayName: text(json['displayName']),
      photoUrl: text(json['photoUrl']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GoogleAccountInfo &&
      other.id == id &&
      other.email == email &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(id, email, displayName, photoUrl);
}

/// Persisted signed-in profile, so a cold start (app closed,
/// phone rebooted) shows the account immediately and never
/// flashes signed-out while lightweight restore runs. Holds
/// profile fields only — no tokens. Cleared ONLY by explicit
/// sign-out.
abstract interface class GoogleSessionStore {
  Future<GoogleAccountInfo?> read();
  Future<void> write(GoogleAccountInfo account);
  Future<void> delete();
}

class SecureGoogleSessionStore implements GoogleSessionStore {
  const SecureGoogleSessionStore([
    this._storage = const FlutterSecureStorage(),
  ]);

  static const String storageKey = 'lifeos_google_session_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<GoogleAccountInfo?> read() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return GoogleAccountInfo.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(GoogleAccountInfo account) =>
      _storage.write(key: storageKey, value: jsonEncode(account.toJson()));

  @override
  Future<void> delete() => _storage.delete(key: storageKey);
}

@immutable
class DriveBackupFile {
  const DriveBackupFile({
    required this.id,
    required this.name,
    required this.modifiedAt,
    required this.sizeBytes,
  });

  final String id;
  final String name;
  final DateTime modifiedAt;
  final int sizeBytes;
}

/// Identity + Drive authorization. Abstracted for tests.
abstract interface class GoogleAuthService {
  bool get configured;

  /// Silent session restore; null when nobody is signed in.
  Future<GoogleAccountInfo?> restoreSession();

  /// Interactive sign-in (user tap only).
  Future<GoogleAccountInfo> signIn();

  /// Drive access token. [interactive] may show the consent UI and
  /// must only be true right after a user sign-in tap; background
  /// sync passes false and retries quietly instead of surprising
  /// the user with a consent screen.
  Future<String> driveAccessToken({required bool interactive});

  Future<void> signOut();
}

class RealGoogleAuthService implements GoogleAuthService {
  RealGoogleAuthService({String webClientId = googleWebClientId})
    : _webClientId = webClientId.trim();

  final String _webClientId;
  GoogleSignInAccount? _account;
  Future<void>? _initializing;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _events;

  @override
  bool get configured => _webClientId.isNotEmpty && !kIsWeb;

  void _requireConfigured() {
    if (_webClientId.isEmpty) {
      throw const GoogleAccountException(
        GoogleAccountErrorKind.unconfigured,
        'googleNotConfiguredYet',
      );
    }
    if (kIsWeb) {
      throw const GoogleAccountException(
        GoogleAccountErrorKind.unsupported,
        'googleWebUnsupported',
      );
    }
  }

  Future<void> _initialize() {
    _requireConfigured();
    final existing = _initializing;
    if (existing != null) return existing;
    final future = () async {
      await GoogleSignIn.instance.initialize(
        clientId: googleIosClientId.isEmpty ? null : googleIosClientId,
        serverClientId: _webClientId,
      );
      // Keep the in-memory account in step with the platform:
      // a lightweight restore that lands after startup, or a
      // platform sign-out, updates _account without any UI.
      _events ??= GoogleSignIn.instance.authenticationEvents.listen(
        (event) {
          switch (event) {
            case GoogleSignInAuthenticationEventSignIn(:final user):
              _account = user;
            case GoogleSignInAuthenticationEventSignOut():
              _account = null;
          }
        },
        onError: (_) {
          // Stream errors are transient platform noise; the
          // cached session in the controller is unaffected.
        },
      );
    }();
    _initializing = future;
    // A failed initialize must not poison every later attempt
    // for the life of the process (another silent-logout root):
    // forget the failed future so the next call retries.
    future.catchError((_) {
      if (identical(_initializing, future)) _initializing = null;
    });
    return future;
  }

  GoogleAccountInfo _info(GoogleSignInAccount account) => GoogleAccountInfo(
    id: account.id,
    email: account.email,
    displayName: account.displayName,
    photoUrl: account.photoUrl,
  );

  GoogleAccountException _mapError(Object error) {
    if (error is GoogleAccountException) return error;
    if (error is GoogleSignInException) {
      return switch (error.code) {
        GoogleSignInExceptionCode.canceled => const GoogleAccountException(
          GoogleAccountErrorKind.cancelled,
          'googleCancelled',
        ),
        GoogleSignInExceptionCode.clientConfigurationError =>
          const GoogleAccountException(
            GoogleAccountErrorKind.unconfigured,
            'googleConfigIncomplete',
          ),
        _ => const GoogleAccountException(
          GoogleAccountErrorKind.unavailable,
          googleUnavailableMessage,
        ),
      };
    }
    return const GoogleAccountException(
      GoogleAccountErrorKind.unavailable,
      googleUnavailableMessage,
    );
  }

  @override
  Future<GoogleAccountInfo?> restoreSession() async {
    if (!configured) return null;
    try {
      await _initialize();
      final account = await GoogleSignIn.instance
          .attemptLightweightAuthentication();
      _account = account;
      return account == null ? null : _info(account);
    } catch (_) {
      // Silent restore must never break settings/startup.
      return null;
    }
  }

  @override
  Future<GoogleAccountInfo> signIn() async {
    _requireConfigured();
    try {
      await _initialize();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw const GoogleAccountException(
          GoogleAccountErrorKind.unsupported,
          'googleDeviceUnsupported',
        );
      }
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const [driveAppDataScope],
      );
      _account = account;
      return _info(account);
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<String> driveAccessToken({required bool interactive}) async {
    _requireConfigured();
    try {
      await _initialize();
      var account = _account;
      // Background sync must NEVER attempt lightweight auth:
      // on Android that can surface the Credential Manager
      // sign-in sheet, so a failing background token request
      // looked like the app retrying Google login over and
      // over (owner phone, 2026-12-15). Only the interactive
      // path (right after the user's sign-in tap) may try it;
      // background sync uses the already-restored account or
      // fails silently into the controller's backoff.
      if (account == null && interactive) {
        account = await GoogleSignIn.instance
            .attemptLightweightAuthentication();
      }
      if (account == null) {
        throw const GoogleAccountException(
          GoogleAccountErrorKind.permission,
          'googleSignInFirst',
        );
      }
      _account = account;
      final client = account.authorizationClient;
      final existing = await client.authorizationForScopes(const [
        driveAppDataScope,
      ]);
      if (existing != null) return existing.accessToken;
      if (!interactive) {
        throw const GoogleAccountException(
          GoogleAccountErrorKind.permission,
          'googleBackupPermissionMissing',
        );
      }
      final granted = await client.authorizeScopes(const [driveAppDataScope]);
      return granted.accessToken;
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> signOut() async {
    _account = null;
    if (!configured) return;
    try {
      await _initialize();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Local sign-out state is already cleared; a provider hiccup
      // must not trap the user in a signed-in UI.
    }
  }
}

/// Drive appDataFolder storage. Abstracted for tests.
abstract interface class DriveBackupStore {
  /// Backup files (`lifeos-backup-*`), newest first.
  Future<List<DriveBackupFile>> list(String accessToken);

  /// Files with exactly [name] (the sync-key file), newest first.
  Future<List<DriveBackupFile>> listByName(String accessToken, String name);

  Future<DriveBackupFile> upload(
    String accessToken, {
    required String name,
    required Uint8List bytes,
  });
  Future<Uint8List> download(String accessToken, String fileId);
  Future<void> delete(String accessToken, String fileId);
}

class HttpDriveBackupStore implements DriveBackupStore {
  HttpDriveBackupStore({http.Client? client, Duration? timeout})
    : _client = client ?? http.Client(),
      _timeout = timeout ?? const Duration(seconds: 45);

  final http.Client _client;
  final Duration _timeout;

  static const String _apiBase = 'https://www.googleapis.com/drive/v3';
  static const String _uploadBase =
      'https://www.googleapis.com/upload/drive/v3';

  Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
  };

  GoogleAccountException _statusError(http.Response response) {
    var reason = '';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['error'] is Map) {
        final errors = (decoded['error'] as Map)['errors'];
        if (errors is List && errors.isNotEmpty && errors.first is Map) {
          reason = '${(errors.first as Map)['reason'] ?? ''}';
        }
      }
    } catch (_) {}
    if (reason == 'storageQuotaExceeded' || response.statusCode == 507) {
      return const GoogleAccountException(
        GoogleAccountErrorKind.quota,
        'googleQuotaFull',
      );
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      return const GoogleAccountException(
        GoogleAccountErrorKind.permission,
        'googleBackupPermissionDenied',
      );
    }
    return const GoogleAccountException(
      GoogleAccountErrorKind.unavailable,
      googleUnavailableMessage,
    );
  }

  Future<http.Response> _send(Future<http.Response> request) async {
    try {
      final response = await request.timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _statusError(response);
      }
      return response;
    } on GoogleAccountException {
      rethrow;
    } catch (_) {
      throw const GoogleAccountException(
        GoogleAccountErrorKind.unavailable,
        googleUnavailableMessage,
      );
    }
  }

  DriveBackupFile _parseFile(Map<String, Object?> json) => DriveBackupFile(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    modifiedAt:
        DateTime.tryParse('${json['modifiedTime'] ?? ''}')?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
    sizeBytes: int.tryParse('${json['size'] ?? 0}') ?? 0,
  );

  Future<List<DriveBackupFile>> _query(String accessToken, String q) async {
    final uri = Uri.parse('$_apiBase/files').replace(
      queryParameters: {
        'spaces': 'appDataFolder',
        'q': q,
        'fields': 'files(id,name,size,modifiedTime)',
        'orderBy': 'modifiedTime desc',
        'pageSize': '10',
      },
    );
    final response = await _send(
      _client.get(uri, headers: _headers(accessToken)),
    );
    final decoded = jsonDecode(response.body);
    final files = decoded is Map ? decoded['files'] : null;
    if (files is! List) return const [];
    return [
      for (final file in files)
        if (file is Map) _parseFile(file.map((k, v) => MapEntry('$k', v))),
    ]..sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
  }

  @override
  Future<List<DriveBackupFile>> list(String accessToken) =>
      _query(accessToken, "name contains 'lifeos-backup-' and trashed = false");

  @override
  Future<List<DriveBackupFile>> listByName(String accessToken, String name) =>
      _query(
        accessToken,
        "name = '${name.replaceAll("'", r"\'")}' and trashed = false",
      );

  @override
  Future<DriveBackupFile> upload(
    String accessToken, {
    required String name,
    required Uint8List bytes,
  }) async {
    const boundary = 'lifeos_drive_backup_boundary';
    final metadata = jsonEncode({
      'name': name,
      'parents': ['appDataFolder'],
      'mimeType': 'application/octet-stream',
      'description': 'Encrypted Personal Life OS backup (.lifeos)',
    });
    final body = BytesBuilder()
      ..add(utf8.encode('--$boundary\r\n'))
      ..add(
        utf8.encode('Content-Type: application/json; charset=UTF-8\r\n\r\n'),
      )
      ..add(utf8.encode(metadata))
      ..add(utf8.encode('\r\n--$boundary\r\n'))
      ..add(utf8.encode('Content-Type: application/octet-stream\r\n\r\n'))
      ..add(bytes)
      ..add(utf8.encode('\r\n--$boundary--\r\n'));
    final uri = Uri.parse('$_uploadBase/files').replace(
      queryParameters: {
        'uploadType': 'multipart',
        'fields': 'id,name,size,modifiedTime',
      },
    );
    final response = await _send(
      _client.post(
        uri,
        headers: {
          ..._headers(accessToken),
          'Content-Type': 'multipart/related; boundary=$boundary',
        },
        body: body.toBytes(),
      ),
    );
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const GoogleAccountException(
        GoogleAccountErrorKind.unavailable,
        googleUnavailableMessage,
      );
    }
    return _parseFile(decoded.map((k, v) => MapEntry('$k', v)));
  }

  @override
  Future<Uint8List> download(String accessToken, String fileId) async {
    final uri = Uri.parse(
      '$_apiBase/files/${Uri.encodeComponent(fileId)}',
    ).replace(queryParameters: {'alt': 'media'});
    final response = await _send(
      _client.get(uri, headers: _headers(accessToken)),
    );
    return response.bodyBytes;
  }

  @override
  Future<void> delete(String accessToken, String fileId) async {
    final uri = Uri.parse('$_apiBase/files/${Uri.encodeComponent(fileId)}');
    await _send(_client.delete(uri, headers: _headers(accessToken)));
  }
}

/// The encrypted-backup operations the controller needs, so tests
/// never touch a real database.
abstract interface class GoogleBackupDataSource {
  /// User-content rows on this phone (excludes seeded
  /// profile/settings rows). Zero means a fresh/empty install.
  Future<int> localItemCount();

  Future<Uint8List> createEncryptedBackup(String passphrase);
  Future<PreparedRestore> prepareRestore(Uint8List bytes, String passphrase);
  Future<void> restore(PreparedRestore prepared);
}

class BackupServiceGoogleDataSource implements GoogleBackupDataSource {
  BackupServiceGoogleDataSource(AppDatabase database)
    : _service = BackupService(database);

  final BackupService _service;

  /// Tables that exist (seeded) even on a fresh install and so
  /// must not count as "the user has data".
  static const Set<String> _seedTables = {
    'profiles',
    'settings',
    'focus_settings',
  };

  @override
  Future<int> localItemCount() async {
    final data = await _service.exportData();
    var total = 0;
    for (final entry in data.entries) {
      if (_seedTables.contains(entry.key)) continue;
      total += entry.value.length;
    }
    return total;
  }

  @override
  Future<Uint8List> createEncryptedBackup(String passphrase) =>
      _service.createEncryptedBackup(passphrase);

  @override
  Future<PreparedRestore> prepareRestore(Uint8List bytes, String passphrase) =>
      _service.prepareRestore(bytes, password: passphrase);

  @override
  Future<void> restore(PreparedRestore prepared) async {
    await _service.restorePrepared(prepared);
  }
}

/// The sync key's only home: this phone's secure storage
/// (Phase 4). It is never uploaded; the user can export it as a
/// recovery key from account settings and import it on a new
/// phone.
abstract interface class GoogleSyncKeyStore {
  Future<String?> read();
  Future<void> write(String key);
  Future<void> delete();
}

class SecureGoogleSyncKeyStore implements GoogleSyncKeyStore {
  const SecureGoogleSyncKeyStore([
    this._storage = const FlutterSecureStorage(),
  ]);

  static const String storageKey = 'lifeos_google_sync_key_v1';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: storageKey);

  @override
  Future<void> write(String key) => _storage.write(key: storageKey, value: key);

  @override
  Future<void> delete() => _storage.delete(key: storageKey);
}

@immutable
class GoogleAccountState {
  const GoogleAccountState({
    required this.configured,
    this.account,
    this.busy = false,
    this.message,
    this.errorKind,
    this.sessionChecked = false,
    this.restoreGeneration = 0,
    this.needsRecoveryKey = false,
    this.syncConflict = false,
    this.lastSyncAt,
    this.accountSwitchBlocked = false,
    this.needsRecoveryPassphrase = false,
  });

  final bool configured;
  final GoogleAccountInfo? account;

  /// True only while an interactive login/sign-out is running.
  /// Background sync never sets this — the user sees nothing.
  final bool busy;

  /// Login failures only. Background sync is silent.
  final String? message;
  final GoogleAccountErrorKind? errorKind;
  final bool sessionChecked;

  /// Increments after a silent restore replaced local data, so
  /// the UI can refresh its providers. Not user-facing.
  final int restoreGeneration;

  /// True when a Drive backup exists but this phone has no sync
  /// key to decrypt it. The backup is left untouched until the
  /// user imports the recovery key.
  final bool needsRecoveryKey;

  /// True when another device uploaded a newer Drive backup
  /// since this phone last synced AND this phone also has data.
  /// Uploads pause until the user explicitly chooses which copy
  /// wins — local data is never silently overwritten and the
  /// other device's copy is never silently superseded.
  final bool syncConflict;

  /// Last successful Drive backup/restore on this phone, shown
  /// in account settings so backup state is never a guess.
  final DateTime? lastSyncAt;

  /// True when this phone's data belongs to a DIFFERENT Google
  /// account than the one now signed in. Sync pauses until the
  /// user explicitly chooses, so two people's data never mixes
  /// and neither copy is silently overwritten.
  final bool accountSwitchBlocked;

  /// True when a passphrase-wrapped recovery key exists in
  /// Drive and this phone has no key yet: entering the recovery
  /// passphrase restores everything, no raw key handling.
  final bool needsRecoveryPassphrase;

  bool get signedIn => account != null;

  GoogleAccountState copyWith({
    GoogleAccountInfo? account,
    bool clearAccount = false,
    bool? busy,
    String? message,
    bool clearMessage = false,
    GoogleAccountErrorKind? errorKind,
    bool clearError = false,
    bool? sessionChecked,
    int? restoreGeneration,
    bool? needsRecoveryKey,
    bool? syncConflict,
    DateTime? lastSyncAt,
    bool clearLastSyncAt = false,
    bool? accountSwitchBlocked,
    bool? needsRecoveryPassphrase,
  }) => GoogleAccountState(
    configured: configured,
    account: clearAccount ? null : (account ?? this.account),
    busy: busy ?? this.busy,
    message: clearMessage ? null : (message ?? this.message),
    errorKind: clearError ? null : (errorKind ?? this.errorKind),
    sessionChecked: sessionChecked ?? this.sessionChecked,
    restoreGeneration: restoreGeneration ?? this.restoreGeneration,
    needsRecoveryKey: needsRecoveryKey ?? this.needsRecoveryKey,
    syncConflict: syncConflict ?? this.syncConflict,
    lastSyncAt: clearLastSyncAt ? null : (lastSyncAt ?? this.lastSyncAt),
    accountSwitchBlocked:
        accountSwitchBlocked ?? this.accountSwitchBlocked,
    needsRecoveryPassphrase:
        needsRecoveryPassphrase ?? this.needsRecoveryPassphrase,
  );
}

class GoogleAccountController extends StateNotifier<GoogleAccountState> {
  GoogleAccountController({
    required GoogleAuthService auth,
    required DriveBackupStore drive,
    required GoogleBackupDataSource data,
    required GoogleSyncKeyStore keyStore,
    GoogleSessionStore? sessionStore,
    SharedPreferences? prefs,
    DateTime Function()? now,
    Duration retryDelay = const Duration(minutes: 15),
  }) : _auth = auth,
       _drive = drive,
       _data = data,
       _keyStore = keyStore,
       _sessionStore = sessionStore,
       _prefs = prefs,
       _now = now ?? DateTime.now,
       _retryDelay = retryDelay,
       super(GoogleAccountState(configured: auth.configured));

  final GoogleAuthService _auth;
  final DriveBackupStore _drive;
  final GoogleBackupDataSource _data;
  final GoogleSyncKeyStore _keyStore;
  final GoogleSessionStore? _sessionStore;
  final SharedPreferences? _prefs;
  final DateTime Function() _now;
  final Duration _retryDelay;

  static const String syncKeyFileName = 'lifeos-sync-key-v1.json';

  /// Passphrase-wrapped recovery key in Drive appdata. The file
  /// is a `.lifeos` envelope (Argon2id + AES-256-GCM) whose
  /// document holds the sync key; without the user's recovery
  /// passphrase it is ciphertext only — never a plaintext key
  /// beside the backup.
  static const String keyEscrowFileName = 'lifeos-key-escrow.lifeos';
  static const int keepRemoteCount = 3;

  /// Background uploads are throttled: at most one per interval
  /// unless the local item count changed since the last upload.
  /// Sign-in always syncs immediately.
  static const Duration uploadThrottle = Duration(hours: 6);

  static const String _prefsAccount = 'google_sync_account';

  /// Which account this phone's local data belongs to. Survives
  /// sign-out on purpose: signing in with a different account
  /// must never silently upload or overwrite the previous
  /// person's data.
  static const String _prefsDataOwner = 'google_data_owner_account';
  static const String _prefsLastSyncAt = 'google_sync_last_at';
  static const String _prefsLastFileId = 'google_sync_last_file';
  static const String _prefsLastCount = 'google_sync_last_count';

  /// Restore-attempt backoff, persisted so reopening the app
  /// cannot re-trigger the lightweight-auth sheet either.
  static const String _prefsRestoreNextAt = 'google_restore_next_at';
  static const String _prefsRestoreFailures = 'google_restore_failures';

  bool _syncing = false;
  Timer? _retryTimer;

  /// Single-flight guard: concurrent [refresh] triggers (app
  /// shell start, profile open, …) share ONE restore attempt.
  Future<void>? _refreshInFlight;

  /// Consecutive background-sync failures, for exponential
  /// retry backoff. Reset by any successful sync / sign-in.
  int _syncFailures = 0;

  /// Backoff delay for the [failures]-th consecutive failure:
  /// base, 2×, 4×, … capped at 32× (15 min → 8 h by default).
  Duration _backoff(int failures) {
    final shift = failures - 1;
    final factor = shift >= 5 ? 32 : 1 << shift;
    return _retryDelay * factor;
  }

  Future<SharedPreferences> _preferences() async =>
      _prefs ?? SharedPreferences.getInstance();

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  /// State read that is safe after dispose. Riverpod's [state]
  /// getter itself throws once the notifier is disposed, so
  /// guarding only the writes was not enough: an async refresh
  /// finishing after the page/provider closed still read
  /// `state.account` / `state.signedIn` and threw. Every
  /// post-await read goes through here.
  GoogleAccountState? get _stateOrNull => mounted ? state : null;

  Future<GoogleAccountInfo?> _readCachedSession() async {
    try {
      return await _sessionStore?.read();
    } catch (_) {
      return null;
    }
  }

  Future<void> _persistSession(GoogleAccountInfo account) async {
    try {
      await _sessionStore?.write(account);
    } catch (_) {
      // Cache is best-effort; the live session still works.
    }
  }

  /// Silent session restore + background sync. Safe on app start
  /// and every settings open; never shows anything.
  ///
  /// Persistence law: the cached profile (secure storage) is
  /// shown immediately, so a cold start never flashes
  /// signed-out. Lightweight restore then runs behind it and
  /// only updates the session. A null/failed restore — network
  /// down, Google unreachable from Iran, Credential Manager
  /// hiccup, expired Testing token — NEVER clears a cached
  /// session and never kicks the user to login; sync simply
  /// retries quietly. Only explicit [signOut] ends the session.
  Future<void> refresh() {
    if (!mounted) return Future<void>.value();
    // One attempt per trigger burst: every concurrent caller
    // shares the in-flight restore instead of each firing its
    // own lightweight-auth attempt (the repeated-login-sheet
    // loop on the owner's phone, 2026-12-15).
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;
    final future = _refreshOnce();
    _refreshInFlight = future;
    future.whenComplete(() {
      if (identical(_refreshInFlight, future)) _refreshInFlight = null;
    });
    return future;
  }

  Future<void> _refreshOnce() async {
    if (!state.configured) {
      if (mounted) {
        state = state.copyWith(sessionChecked: true);
      }
      return;
    }
    if (_stateOrNull?.account == null) {
      final cached = await _readCachedSession();
      if (cached != null) {
        if (mounted) {
        state = state.copyWith(account: cached, sessionChecked: true);
      }
      }
    }
    // Restore backoff: after a failed/empty lightweight
    // restore, do not attempt it again until the persisted
    // deadline passes — not on profile open, not on app
    // reopen. The cached session stays on screen; manual
    // sign-in is never blocked by this.
    final prefs = await _preferences();
    // Surface the persisted last-backup time immediately, so
    // account settings never guess backup state after a restart.
    final lastSync = DateTime.tryParse(
      prefs.getString(_prefsLastSyncAt) ?? '',
    );
    if (lastSync != null && mounted) {
      state = state.copyWith(lastSyncAt: lastSync);
    }
    final nextAt = DateTime.tryParse(
      prefs.getString(_prefsRestoreNextAt) ?? '',
    );
    if (nextAt != null && _now().isBefore(nextAt)) {
      if (mounted) {
        state = state.copyWith(sessionChecked: true);
      }
      return;
    }
    GoogleAccountInfo? restored;
    try {
      restored = await _auth.restoreSession();
    } catch (_) {
      restored = null;
    }
    if (restored != null) {
      if (restored != _stateOrNull?.account) {
        if (mounted) {
        state = state.copyWith(account: restored, sessionChecked: true);
      }
      } else {
        if (mounted) {
        state = state.copyWith(sessionChecked: true);
      }
      }
      await _persistSession(restored);
      await prefs.remove(_prefsRestoreNextAt);
      await prefs.remove(_prefsRestoreFailures);
      unawaited(_sync(restored, interactive: false, force: false));
      return;
    }
    // Restore came back empty/failed. Keep any cached session
    // exactly as-is, record the backoff, and stop: background
    // sync is NOT kicked here, because without a restored
    // platform account its token request can only fail (and
    // must never re-attempt lightweight auth — see
    // driveAccessToken). The retry timer / next refresh after
    // the backoff window tries restore exactly once more.
    final failures = (prefs.getInt(_prefsRestoreFailures) ?? 0) + 1;
    await prefs.setInt(_prefsRestoreFailures, failures);
    await prefs.setString(
      _prefsRestoreNextAt,
      _now().add(_backoff(failures)).toIso8601String(),
    );
    if (mounted) {
        state = state.copyWith(sessionChecked: true);
      }
    if (_stateOrNull?.account != null) {
      // One scheduled re-attempt after the backoff window;
      // refresh() itself re-checks the persisted deadline.
      _retryTimer?.cancel();
      _retryTimer = Timer(_backoff(failures), () {
        // The page/provider may be gone by the time this fires;
        // a dead controller must stay silent, never throw.
        if (_stateOrNull?.account != null) unawaited(refresh());
      });
    }
  }

  /// Interactive login — the only thing the user ever sees.
  /// Consent for the Drive scope is requested as part of this
  /// same tap; afterwards sync runs silently.
  Future<void> signIn() async {
    if (!mounted || state.busy) return;
    if (mounted) {
        state = state.copyWith(busy: true, clearMessage: true, clearError: true);
      }
    try {
      final account = await _auth.signIn();
      if (mounted) {
        state = state.copyWith(account: account, sessionChecked: true);
      }
      await _persistSession(account);
      // A successful manual sign-in clears every backoff.
      _syncFailures = 0;
      _retryTimer?.cancel();
      final prefs = await _preferences();
      await prefs.remove(_prefsRestoreNextAt);
      await prefs.remove(_prefsRestoreFailures);
      await _sync(account, interactive: true, force: true);
    } on GoogleAccountException catch (e) {
      if (!(_stateOrNull?.signedIn ?? false)) {
        if (mounted) {
        state = state.copyWith(message: e.message, errorKind: e.kind);
      }
      }
    } catch (_) {
      if (!(_stateOrNull?.signedIn ?? false)) {
        if (mounted) {
        state = state.copyWith(
          message: googleUnavailableMessage,
          errorKind: GoogleAccountErrorKind.unavailable,
        );
      }
      }
    } finally {
      if (mounted) {
        state = state.copyWith(busy: false);
      }
    }
  }

  /// Sign-out stops sync and clears the session. The sync key
  /// deliberately STAYS in secure storage: since Phase 4 it
  /// exists nowhere else, and deleting it here would make the
  /// Drive backup permanently undecryptable. Local data and the
  /// Drive copies are never touched.
  Future<void> signOut() async {
    if (!mounted || state.busy) return;
    if (mounted) {
        state = state.copyWith(busy: true, clearMessage: true, clearError: true);
      }
    _retryTimer?.cancel();
    try {
      await _auth.signOut();
      // Explicit logout is the ONLY thing that ends the
      // persisted session.
      try {
        await _sessionStore?.delete();
      } catch (_) {}
      final prefs = await _preferences();
      _syncFailures = 0;
      await prefs.remove(_prefsRestoreNextAt);
      await prefs.remove(_prefsRestoreFailures);
      await prefs.remove(_prefsAccount);
      await prefs.remove(_prefsLastSyncAt);
      await prefs.remove(_prefsLastFileId);
      await prefs.remove(_prefsLastCount);
      if (mounted) {
        state = state.copyWith(clearAccount: true, clearLastSyncAt: true);
      }
    } finally {
      if (mounted) {
        state = state.copyWith(busy: false);
      }
    }
  }

  void _scheduleRetry(GoogleAccountInfo account) {
    _syncFailures++;
    _retryTimer?.cancel();
    _retryTimer = Timer(_backoff(_syncFailures), () {
      if (_stateOrNull?.account?.id == account.id) {
        // force: a retry after offline failure must never be
        // swallowed by the upload throttle — recovery lands as
        // soon as connectivity returns.
        unawaited(_sync(account, interactive: false, force: true));
      }
    });
  }

  String _backupName(DateTime at) {
    final utc = at.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return 'lifeos-backup-${utc.year}${two(utc.month)}${two(utc.day)}'
        '-${two(utc.hour)}${two(utc.minute)}${two(utc.second)}.lifeos';
  }

  String _generateKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Legacy plaintext key file from before Phase 4. Read only
  /// to migrate away from it; never written again.
  Future<({String? key, List<DriveBackupFile> files})> _legacyDriveKey(
    String token,
  ) async {
    final files = await _drive.listByName(token, syncKeyFileName);
    if (files.isEmpty) return (key: null, files: files);
    try {
      final bytes = await _drive.download(token, files.first.id);
      final decoded = jsonDecode(utf8.decode(bytes));
      final key = decoded is Map ? '${decoded['key'] ?? ''}' : '';
      return (key: key.isEmpty ? null : key, files: files);
    } catch (_) {
      return (key: null, files: files);
    }
  }

  Future<void> _deleteFiles(String token, Iterable<DriveBackupFile> files) async {
    for (final file in files) {
      try {
        await _drive.delete(token, file.id);
      } catch (_) {
        // Best-effort cleanup; a leftover legacy file is retried
        // on the next sync because its presence forces rotation.
      }
    }
  }

  /// The recovery key for this phone, generating and storing one
  /// if none exists yet. Shown to the user only on explicit
  /// request in account settings; never uploaded.
  Future<String> exportRecoveryKey() async {
    var key = await _keyStore.read();
    if (key == null || key.isEmpty) {
      key = _generateKey();
      await _keyStore.write(key);
    }
    return key;
  }

  /// Imports a recovery key from the user's previous phone and
  /// retries sync, so a waiting Drive backup can restore.
  /// Returns false for a malformed key (nothing is stored).
  Future<bool> importRecoveryKey(String raw) async {
    final key = raw.trim();
    try {
      if (base64Url.decode(base64Url.normalize(key)).length != 32) {
        return false;
      }
    } catch (_) {
      return false;
    }
    await _keyStore.write(key);
    if (mounted) {
        state = state.copyWith(needsRecoveryKey: false, clearMessage: true);
      }
    final account = _stateOrNull?.account;
    if (account != null) {
      await _sync(account, interactive: false, force: true);
    }
    return true;
  }

  /// Conflict resolution, user chose THIS phone: force-upload
  /// local data as the newest copy.
  Future<void> resolveConflictKeepLocal() async {
    final account = _stateOrNull?.account;
    if (account == null) return;
    if (mounted) {
        state = state.copyWith(syncConflict: false, clearMessage: true);
      }
    await _sync(
      account,
      interactive: false,
      force: true,
      bypassConflict: true,
    );
  }

  /// Conflict resolution, user chose the OTHER device: download
  /// and restore the Drive copy (the restore flow snapshots the
  /// current local state first, so this is undoable in-app).
  /// Returns false when no key is available or Drive is
  /// unreachable; local data is untouched then.
  Future<bool> resolveConflictRestoreRemote() async {
    final account = _stateOrNull?.account;
    if (account == null) return false;
    try {
      final token = await _auth.driveAccessToken(interactive: false);
      final files = await _drive.list(token);
      if (files.isEmpty) return false;
      final key = await _keyStore.read();
      if (key == null || key.isEmpty) {
        if (mounted) {
        state = state.copyWith(needsRecoveryKey: true);
      }
        return false;
      }
      final bytes = await _drive.download(token, files.first.id);
      final prepared = await _data.prepareRestore(bytes, key);
      await _data.restore(prepared);
      await _recordSync(account, files.first, await _data.localItemCount());
      if (mounted) {
        state = state.copyWith(
        syncConflict: false,
        clearMessage: true,
        restoreGeneration: (_stateOrNull?.restoreGeneration ?? 0) + 1,
      );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Account-switch choice: upload THIS phone's data into the
  /// newly signed-in account, explicitly. Ownership moves only
  /// after the upload records.
  Future<void> resolveAccountSwitchUploadLocal() async {
    final account = _stateOrNull?.account;
    if (account == null) return;
    if (mounted) {
      state = state.copyWith(accountSwitchBlocked: false, clearMessage: true);
    }
    await _sync(
      account,
      interactive: false,
      force: true,
      bypassConflict: true,
      bypassAccountSwitch: true,
    );
  }

  /// Account-switch choice: replace this phone's data with the
  /// newly signed-in account's Drive backup. The restore flow
  /// snapshots current local state first. Returns false (local
  /// data untouched) when there is no backup or no key.
  Future<bool> resolveAccountSwitchRestoreRemote() async {
    final account = _stateOrNull?.account;
    if (account == null) return false;
    try {
      final token = await _auth.driveAccessToken(interactive: false);
      final files = await _drive.list(token);
      if (files.isEmpty) return false;
      final key = await _keyStore.read();
      if (key == null || key.isEmpty) {
        if (mounted) {
        state = state.copyWith(needsRecoveryKey: true);
      }
        return false;
      }
      final bytes = await _drive.download(token, files.first.id);
      final prepared = await _data.prepareRestore(bytes, key);
      await _data.restore(prepared);
      await _recordSync(account, files.first, await _data.localItemCount());
      if (mounted) {
        state = state.copyWith(
          accountSwitchBlocked: false,
          clearMessage: true,
          restoreGeneration: (_stateOrNull?.restoreGeneration ?? 0) + 1,
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Sets (or replaces) the recovery passphrase: the sync key,
  /// wrapped with Argon2id + AES-256-GCM under the passphrase,
  /// is stored in Drive appdata. After uninstall or on a new
  /// phone, sign-in + this passphrase restores everything.
  /// The passphrase itself is never stored or uploaded.
  Future<bool> setRecoveryPassphrase(String passphrase) async {
    final account = _stateOrNull?.account;
    if (account == null || passphrase.trim().length < 8) return false;
    try {
      var key = await _keyStore.read();
      if (key == null || key.isEmpty) {
        key = _generateKey();
        await _keyStore.write(key);
      }
      final bytes = await const LifeosBackupCodec().encrypt(
        {'kind': 'lifeos-sync-key-escrow', 'syncKey': key},
        password: passphrase,
      );
      final token = await _auth.driveAccessToken(interactive: false);
      final old = await _drive.listByName(token, keyEscrowFileName);
      await _drive.upload(token, name: keyEscrowFileName, bytes: bytes);
      await _deleteFiles(token, old);
      if (mounted) {
        state = state.copyWith(needsRecoveryPassphrase: false);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Unlocks the passphrase-wrapped key from Drive and resumes
  /// sync, which restores the backup automatically. A wrong
  /// passphrase stores nothing and changes nothing.
  Future<bool> unlockWithRecoveryPassphrase(String passphrase) async {
    final account = _stateOrNull?.account;
    if (account == null || passphrase.isEmpty) return false;
    try {
      final token = await _auth.driveAccessToken(interactive: false);
      final files = await _drive.listByName(token, keyEscrowFileName);
      if (files.isEmpty) return false;
      final bytes = await _drive.download(token, files.first.id);
      final document = await const LifeosBackupCodec().decrypt(
        bytes,
        password: passphrase,
      );
      final key = document['syncKey'];
      if (key is! String || key.isEmpty) return false;
      final decoded = base64Url.decode(base64Url.normalize(key));
      if (decoded.length != 32) return false;
      await _keyStore.write(key);
      if (mounted) {
        state = state.copyWith(
          needsRecoveryKey: false,
          needsRecoveryPassphrase: false,
          clearMessage: true,
        );
      }
      await _sync(account, interactive: false, force: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Explicit user choice from the delete-data flow: removes
  /// every Drive backup, any legacy key file, the local sync
  /// key and the sync markers. Returns false when it could not
  /// reach Drive (nothing local is deleted in that case, so the
  /// user can retry instead of believing it is gone).
  Future<bool> deleteRemoteData() async {
    try {
      final token = await _auth.driveAccessToken(interactive: false);
      await _deleteFiles(token, await _drive.list(token));
      final legacy = await _legacyDriveKey(token);
      await _deleteFiles(token, legacy.files);
      await _deleteFiles(
        token,
        await _drive.listByName(token, keyEscrowFileName),
      );
      await _keyStore.delete();
      final prefs = await _preferences();
      await prefs.remove(_prefsAccount);
      await prefs.remove(_prefsLastSyncAt);
      await prefs.remove(_prefsLastFileId);
      await prefs.remove(_prefsLastCount);
      await prefs.remove(_prefsDataOwner);
      if (mounted) {
        state = state.copyWith(
          needsRecoveryKey: false,
          needsRecoveryPassphrase: false,
          accountSwitchBlocked: false,
          clearLastSyncAt: true,
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _recordSync(
    GoogleAccountInfo account,
    DriveBackupFile file,
    int localCount,
  ) async {
    if (_stateOrNull?.syncConflict ?? false) {
      if (mounted) {
        state = state.copyWith(syncConflict: false, clearMessage: true);
      }
    }
    try {
      final prefs = await _preferences();
      await prefs.setString(_prefsAccount, account.id);
      await prefs.setString(_prefsDataOwner, account.id);
      final syncedAt = _now();
      await prefs.setString(_prefsLastSyncAt, syncedAt.toIso8601String());
      if (mounted) {
        state = state.copyWith(lastSyncAt: syncedAt);
      }
      await prefs.setString(_prefsLastFileId, file.id);
      await prefs.setInt(_prefsLastCount, localCount);
    } catch (_) {}
  }

  Future<void> _pruneRemote(String token) async {
    try {
      final files = await _drive.list(token);
      for (final extra in files.skip(keepRemoteCount)) {
        await _drive.delete(token, extra.id);
      }
    } catch (_) {
      // Housekeeping only; the fresh backup already landed.
    }
  }

  /// One-time migration off the legacy plaintext Drive key:
  /// generate a fresh key, upload a fresh backup under it, and
  /// only then delete the legacy key file and every backup that
  /// was encrypted under the exposed key. If the upload fails,
  /// nothing is deleted and the next sync retries.
  Future<void> _rotateKeyAndReupload(
    String token,
    GoogleAccountInfo account, {
    required List<DriveBackupFile> oldBackups,
    required List<DriveBackupFile> legacyFiles,
  }) async {
    final newKey = _generateKey();
    final bytes = await _data.createEncryptedBackup(newKey);
    final uploaded = await _drive.upload(
      token,
      name: _backupName(_now()),
      bytes: bytes,
    );
    await _keyStore.write(newKey);
    await _deleteFiles(token, legacyFiles);
    await _deleteFiles(
      token,
      oldBackups.where((f) => f.id != uploaded.id),
    );
    await _recordSync(account, uploaded, await _data.localItemCount());
  }

  /// The whole background sync. Never throws, never touches UI
  /// state except [GoogleAccountState.restoreGeneration].
  Future<void> _sync(
    GoogleAccountInfo account, {
    required bool interactive,
    required bool force,
    bool bypassConflict = false,
    bool bypassAccountSwitch = false,
  }) async {
    if (_syncing) return;
    _syncing = true;
    var failed = false;
    try {
      final token = await _auth.driveAccessToken(interactive: interactive);
      final remoteFiles = await _drive.list(token);
      final remote = remoteFiles.isEmpty ? null : remoteFiles.first;
      final localCount = await _data.localItemCount();
      final prefs = await _preferences();
      final sameAccount = prefs.getString(_prefsAccount) == account.id;
      final lastFileId = sameAccount ? prefs.getString(_prefsLastFileId) : null;
      final lastSyncAt = sameAccount
          ? DateTime.tryParse(prefs.getString(_prefsLastSyncAt) ?? '')
          : null;
      final lastCount = sameAccount ? prefs.getInt(_prefsLastCount) : null;

      // Account-switch guard: local data owned by another
      // account + a different account signed in = pause and
      // ask. Never upload one person's data into another
      // person's Drive, never restore over it silently.
      final dataOwner = prefs.getString(_prefsDataOwner);
      if (!bypassAccountSwitch &&
          localCount > 0 &&
          dataOwner != null &&
          dataOwner != account.id) {
        if (mounted) {
          state = state.copyWith(
            accountSwitchBlocked: true,
            message: 'accountSwitchMessage',
          );
        }
        return;
      }

      final localKey = await _keyStore.read();
      final legacy = await _legacyDriveKey(token);
      final hasLegacyKeyFile = legacy.files.isNotEmpty;

      // Fresh/empty phone + Drive backup → restore, but only with
      // a key this phone legitimately holds: its own recovery key
      // or, one last time, the legacy Drive key file. With no key
      // the backup is left untouched (never overwritten by an
      // empty phone) and the user is asked for the recovery key.
      if (localCount == 0 && remote != null) {
        final key = (localKey != null && localKey.isNotEmpty)
            ? localKey
            : legacy.key;
        if (key == null) {
          // A passphrase-wrapped key in Drive turns recovery
          // into one passphrase entry after sign-in — still no
          // plaintext key anywhere near the backup.
          final escrow = await _drive.listByName(
            token,
            keyEscrowFileName,
          );
          if (mounted) {
        state = state.copyWith(
            needsRecoveryKey: true,
            needsRecoveryPassphrase: escrow.isNotEmpty,
            message: 'recoveryKeyMissingMessage',
          );
      }
          return;
        }
        if (remote.id == lastFileId && !hasLegacyKeyFile) return;
        final bytes = await _drive.download(token, remote.id);
        final prepared = await _data.prepareRestore(bytes, key);
        await _data.restore(prepared);
        await _keyStore.write(key);
        if (mounted) {
        state = state.copyWith(
          restoreGeneration: (_stateOrNull?.restoreGeneration ?? 0) + 1,
          needsRecoveryKey: false,
          clearMessage: true,
        );
      }
        if (hasLegacyKeyFile) {
          // Migrate off the exposed legacy key immediately:
          // fresh key, fresh backup under it, then delete the
          // legacy key file and every old-key backup.
          await _rotateKeyAndReupload(
            token,
            account,
            oldBackups: remoteFiles,
            legacyFiles: legacy.files,
          );
        } else {
          await _recordSync(account, remote, await _data.localItemCount());
        }
        return;
      }

      if (localCount == 0) return; // Nothing anywhere yet.

      // Two-device conflict (Phase 4): we synced before, the
      // Drive copy changed since (another device uploaded), and
      // this phone has data too. Pause and ask — the old
      // behaviour silently superseded the other device's copy.
      if (!bypassConflict &&
          remote != null &&
          lastFileId != null &&
          remote.id != lastFileId) {
        if (mounted) {
        state = state.copyWith(
          syncConflict: true,
          message: 'syncConflictMessage',
        );
      }
        return;
      }

      // Phone has data: local always wins. Upload in the
      // background (throttled unless forced, count changed, or a
      // legacy key file forces immediate rotation); a newer Drive
      // copy is superseded by this upload, never restored over
      // local data.
      final due =
          force ||
          hasLegacyKeyFile ||
          lastSyncAt == null ||
          _now().difference(lastSyncAt) >= uploadThrottle ||
          lastCount != localCount;
      if (!due) return;
      if (hasLegacyKeyFile) {
        await _rotateKeyAndReupload(
          token,
          account,
          oldBackups: remoteFiles,
          legacyFiles: legacy.files,
        );
        return;
      }
      var key = localKey;
      if (key == null || key.isEmpty) {
        key = _generateKey();
        await _keyStore.write(key);
      }
      final bytes = await _data.createEncryptedBackup(key);
      final uploaded = await _drive.upload(
        token,
        name: _backupName(_now()),
        bytes: bytes,
      );
      await _pruneRemote(token);
      await _recordSync(account, uploaded, localCount);
    } catch (_) {
      // Offline / unreachable Google / quota / consent missing:
      // stay silent and retry later (exponential backoff).
      // Local data is untouched.
      failed = true;
      _scheduleRetry(account);
    } finally {
      if (!failed) _syncFailures = 0;
      _syncing = false;
    }
  }
}

final googleAuthServiceProvider = Provider<GoogleAuthService>(
  (ref) => RealGoogleAuthService(),
);

final driveBackupStoreProvider = Provider<DriveBackupStore>(
  (ref) => HttpDriveBackupStore(),
);

final googleAccountControllerProvider =
    StateNotifierProvider<GoogleAccountController, GoogleAccountState>((ref) {
      return GoogleAccountController(
        auth: ref.watch(googleAuthServiceProvider),
        drive: ref.watch(driveBackupStoreProvider),
        data: BackupServiceGoogleDataSource(ref.watch(appDatabaseProvider)),
        keyStore: const SecureGoogleSyncKeyStore(),
        sessionStore: const SecureGoogleSessionStore(),
      );
    });
