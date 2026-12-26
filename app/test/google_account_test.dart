import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personal_life_os/core/google_account/google_account.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
import 'package:personal_life_os/features/profile/google_account_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuth implements GoogleAuthService {
  FakeAuth({this.configured = true, this.account});

  @override
  final bool configured;
  GoogleAccountInfo? account;
  var signedOut = false;
  Object? signInError;
  Object? restoreError;
  var restoreCalls = 0;
  var tokenCalls = 0;

  @override
  Future<GoogleAccountInfo?> restoreSession() async {
    restoreCalls++;
    if (restoreError != null) throw restoreError!;
    return account;
  }

  @override
  Future<GoogleAccountInfo> signIn() async {
    if (signInError != null) throw signInError!;
    return account!;
  }

  @override
  Future<String> driveAccessToken({required bool interactive}) async {
    tokenCalls++;
    return 'fake-token';
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
    account = null;
  }
}

class FakeDrive implements DriveBackupStore {
  FakeDrive([List<DriveBackupFile>? files]) : files = [...?files];

  final List<DriveBackupFile> files;
  final Map<String, Uint8List> contents = {};
  Object? listError;
  var listFailuresLeft = 0;
  var uploads = 0;

  @override
  Future<List<DriveBackupFile>> list(String accessToken) async {
    if (listFailuresLeft > 0) {
      listFailuresLeft--;
      throw const GoogleAccountException(
        GoogleAccountErrorKind.unavailable,
        googleUnavailableMessage,
      );
    }
    if (listError != null) throw listError!;
    return files.where((f) => f.name.startsWith('lifeos-backup-')).toList()
      ..sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
  }

  @override
  Future<List<DriveBackupFile>> listByName(
    String accessToken,
    String name,
  ) async =>
      files.where((f) => f.name == name).toList()
        ..sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));

  @override
  Future<DriveBackupFile> upload(
    String accessToken, {
    required String name,
    required Uint8List bytes,
  }) async {
    uploads++;
    final file = DriveBackupFile(
      id: 'uploaded-$uploads',
      name: name,
      modifiedAt: DateTime(2026, 12, 15, 10, uploads),
      sizeBytes: bytes.length,
    );
    files.add(file);
    contents[file.id] = bytes;
    return file;
  }

  @override
  Future<Uint8List> download(String accessToken, String fileId) async =>
      contents[fileId] ?? Uint8List.fromList(utf8.encode('encrypted-bytes'));

  @override
  Future<void> delete(String accessToken, String fileId) async {
    files.removeWhere((f) => f.id == fileId);
    contents.remove(fileId);
  }

  void seedKey(String key) {
    const id = 'key-file';
    files.add(
      DriveBackupFile(
        id: id,
        name: GoogleAccountController.syncKeyFileName,
        modifiedAt: DateTime(2026, 12, 14),
        sizeBytes: 60,
      ),
    );
    contents[id] = Uint8List.fromList(
      utf8.encode(jsonEncode({'v': 1, 'key': key})),
    );
  }
}

class FakeData implements GoogleBackupDataSource {
  FakeData({this.itemCount = 5});

  int itemCount;
  var created = 0;
  var restored = 0;
  String? lastPassphrase;

  @override
  Future<int> localItemCount() async => itemCount;

  @override
  Future<Uint8List> createEncryptedBackup(String passphrase) async {
    created++;
    lastPassphrase = passphrase;
    return Uint8List.fromList(utf8.encode('ciphertext'));
  }

  @override
  Future<PreparedRestore> prepareRestore(
    Uint8List bytes,
    String passphrase,
  ) async {
    lastPassphrase = passphrase;
    return PreparedRestore(
      preview: BackupPreview(
        createdAt: DateTime(2026, 12, 14),
        isEncrypted: true,
        isLegacy: false,
        counts: const {'وظیفه': 3},
        totalItems: 3,
      ),
      document: const {},
    );
  }

  @override
  Future<void> restore(PreparedRestore prepared) async {
    restored++;
    itemCount = 3;
  }
}

class FakeSessionStore implements GoogleSessionStore {
  GoogleAccountInfo? value;

  @override
  Future<GoogleAccountInfo?> read() async => value;

  @override
  Future<void> write(GoogleAccountInfo account) async => value = account;

  @override
  Future<void> delete() async => value = null;
}

class FakeKeyStore implements GoogleSyncKeyStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String key) async => value = key;

  @override
  Future<void> delete() async => value = null;
}

const account = GoogleAccountInfo(
  id: 'google-user-1',
  email: 'user@example.com',
  displayName: 'کاربر نمونه',
);

DriveBackupFile remote(String id, DateTime at) => DriveBackupFile(
  id: id,
  name: 'lifeos-backup-$id.lifeos',
  modifiedAt: at,
  sizeBytes: 2048,
);

Future<GoogleAccountController> controller({
  FakeAuth? auth,
  FakeDrive? drive,
  FakeData? data,
  FakeKeyStore? keys,
  FakeSessionStore? session,
  Map<String, Object> prefs = const {},
  // Long by default so a backoff timer can never fire inside a
  // test that is not about retries — the 10ms default raced the
  // failed-restore test (passed full, failed targeted). Only
  // retry tests opt into a short delay explicitly.
  Duration retryDelay = const Duration(hours: 1),
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  return GoogleAccountController(
    auth: auth ?? FakeAuth(account: account),
    drive: drive ?? FakeDrive(),
    data: data ?? FakeData(),
    keyStore: keys ?? FakeKeyStore(),
    sessionStore: session ?? FakeSessionStore(),
    prefs: await SharedPreferences.getInstance(),
    now: () => DateTime(2026, 12, 15, 10),
    retryDelay: retryDelay,
  );
}

Future<void> loadFonts() async {
  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var added = false;
    for (final path in paths) {
      final file = File(path);
      if (file.existsSync()) {
        loader.addFont(
          file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
        added = true;
      }
    }
    if (added) await loader.load();
  }

  await loadFamily('Pinar', [
    'assets/fonts/Pinar-Regular.ttf',
    'assets/fonts/Pinar-Medium.ttf',
    'assets/fonts/Pinar-SemiBold.ttf',
    'assets/fonts/Pinar-Bold.ttf',
  ]);
  await loadFamily('Leila', [
    'assets/fonts/Leila-Light.ttf',
    'assets/fonts/Leila-Regular.ttf',
  ]);
  await loadFamily('Vazirmatn', [
    'assets/fonts/Vazirmatn-Regular.ttf',
    'assets/fonts/Vazirmatn-Bold.ttf',
  ]);
  // Material icon glyphs from the SDK cache; without this the
  // golden renders hollow tofu squares for Material icons.
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate =
        '${dir.path}/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(candidate).existsSync()) {
      await loadFamily('MaterialIcons', [candidate]);
      break;
    }
    dir = dir.parent;
  }
}

void main() {
  setUpAll(loadFonts);

  test('fresh phone + legacy Drive key file: restores once with '
      'the old key, then rotates and deletes it', () async {
    final drive = FakeDrive([remote('r1', DateTime(2026, 12, 14, 9))])
      ..seedKey('drive-key');
    final data = FakeData(itemCount: 0);
    final keys = FakeKeyStore();
    final c = await controller(drive: drive, data: data, keys: keys);
    await c.signIn();
    expect(c.state.signedIn, isTrue);
    expect(data.restored, 1);
    expect(c.state.restoreGeneration, 1);
    expect(c.state.message, isNull);
    // Phase 4: the exposed legacy key is retired immediately —
    // fresh key locally, one fresh backup, no key file and no
    // old-key backup left in Drive.
    expect(keys.value, isNotNull);
    expect(keys.value, isNot('drive-key'));
    expect(data.lastPassphrase, keys.value);
    expect(drive.uploads, 1);
    expect(
      drive.files.where(
        (f) => f.name == GoogleAccountController.syncKeyFileName,
      ),
      isEmpty,
    );
    expect(
      drive.files.where((f) => f.name.startsWith('lifeos-backup-')).length,
      1,
    );
  });

  test('fresh phone + Drive backup + no key anywhere: backup '
      'untouched, recovery key requested, import restores',
      () async {
    final drive = FakeDrive([remote('r1', DateTime(2026, 12, 14, 9))]);
    final data = FakeData(itemCount: 0);
    final keys = FakeKeyStore();
    final c = await controller(drive: drive, data: data, keys: keys);
    await c.signIn();
    expect(data.restored, 0);
    expect(drive.uploads, 0);
    expect(c.state.needsRecoveryKey, isTrue);
    expect(c.state.message, contains('recoveryKeyMissingMessage'));
    // Malformed key is refused and stores nothing.
    expect(await c.importRecoveryKey('not-a-key!!'), isFalse);
    expect(keys.value, isNull);
    // The real recovery key from the old phone restores.
    final recovery = List<int>.generate(32, (i) => i);
    final encoded = base64UrlEncode(recovery);
    expect(await c.importRecoveryKey(encoded), isTrue);
    expect(data.restored, 1);
    expect(data.lastPassphrase, encoded);
    expect(c.state.needsRecoveryKey, isFalse);
  });

  test('fresh phone + legacy password backup (no key file): '
      'never guessed, never overwritten', () async {
    final drive = FakeDrive([remote('r1', DateTime(2026, 12, 14, 9))]);
    final data = FakeData(itemCount: 0);
    final c = await controller(drive: drive, data: data);
    await c.signIn();
    expect(data.restored, 0);
    expect(drive.files.where((f) => f.name.contains('backup-')).length, 1);
    // Phase 4: the user is told a recovery key is needed instead
    // of silence; the backup itself stays untouched.
    expect(c.state.needsRecoveryKey, isTrue);
    expect(c.state.message, contains('recoveryKeyMissingMessage'));
  });

  test('existing data + legacy key file: rotates to a fresh '
      'local key, old-key backups deleted, local kept', () async {
    final drive = FakeDrive([
      remote('old1', DateTime(2026, 12, 10)),
      remote('old2', DateTime(2026, 12, 11)),
      remote('old3', DateTime(2026, 12, 12)),
    ])..seedKey('drive-key');
    final data = FakeData(itemCount: 7);
    final c = await controller(drive: drive, data: data);
    await c.signIn();
    expect(data.restored, 0);
    expect(data.created, 1);
    expect(data.lastPassphrase, isNot('drive-key'));
    // Only the fresh backup under the new key remains; the three
    // old-key backups and the legacy key file are gone.
    expect(
      drive.files.where((f) => f.name.startsWith('lifeos-backup-')).length,
      1,
    );
    expect(
      drive.files.where(
        (f) => f.name == GoogleAccountController.syncKeyFileName,
      ),
      isEmpty,
    );
    expect(c.state.message, isNull);
  });

  test('conflict: newer Drive copy + local data pauses and '
      'asks, never auto-uploads', () async {
    final drive = FakeDrive([remote('newer', DateTime(2026, 12, 15, 9))])
      ..seedKey('drive-key');
    final data = FakeData(itemCount: 4);
    final c = await controller(
      drive: drive,
      data: data,
      prefs: {
        'google_sync_account': account.id,
        'google_sync_last_at': DateTime(2026, 12, 13).toIso8601String(),
        'google_sync_last_file': 'older',
        'google_sync_last_count': 4,
      },
    );
    await c.refresh();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    // Phase 4 contract: neither copy is silently overwritten;
    // upload waits for the user's explicit choice.
    expect(data.restored, 0);
    expect(data.created, 0);
    expect(c.state.syncConflict, isTrue);
    await c.resolveConflictKeepLocal();
    expect(data.created, 1);
    expect(c.state.syncConflict, isFalse);
    expect(c.state.lastSyncAt, isNotNull);
  });

  test('two-device conflict: remote changed since last sync + '
      'local data pauses upload until the user chooses', () async {
    final drive = FakeDrive([remote('other-device', DateTime(2026, 12, 15, 9))]);
    final data = FakeData(itemCount: 4);
    final c = await controller(
      drive: drive,
      data: data,
      keys: FakeKeyStore()..value = 'local-key',
      prefs: {
        'google_sync_account': account.id,
        'google_sync_last_at': DateTime(2026, 12, 14).toIso8601String(),
        'google_sync_last_file': 'my-last-upload',
        'google_sync_last_count': 4,
      },
    );
    await c.signIn();
    // Nothing overwritten in either direction.
    expect(c.state.syncConflict, isTrue);
    expect(data.created, 0);
    expect(data.restored, 0);
    expect(drive.uploads, 0);
    // User keeps this phone: upload proceeds, conflict clears.
    await c.resolveConflictKeepLocal();
    expect(c.state.syncConflict, isFalse);
    expect(data.created, 1);
    expect(drive.uploads, 1);
  });

  test('refresh and retry after dispose stay silent, never throw',
      () async {
    final c = await controller(
      auth: FakeAuth(account: account),
      data: FakeData(itemCount: 1),
      prefs: {'google_sync_account': account.id},
    );
    // Page/provider closed while async work may still complete:
    // every continuation and the retry timer must be inert.
    c.dispose();
    await c.refresh();
    await c.signIn();
    await Future<void>.delayed(const Duration(milliseconds: 30));
  });

  test('throttle: recent sync with same count does not re-upload', () async {
    final drive = FakeDrive([remote('r1', DateTime(2026, 12, 15, 9))]);
    final data = FakeData(itemCount: 4);
    final c = await controller(
      drive: drive,
      data: data,
      keys: FakeKeyStore()..value = 'local-key',
      prefs: {
        'google_sync_account': account.id,
        'google_sync_last_at': DateTime(2026, 12, 15, 9, 30).toIso8601String(),
        'google_sync_last_file': 'r1',
        'google_sync_last_count': 4,
      },
    );
    await c.refresh();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(data.created, 0);
    expect(drive.uploads, 0);
  });

  test('offline sync is silent and retries until it lands', () async {
    final drive = FakeDrive()..listFailuresLeft = 1;
    final data = FakeData(itemCount: 2);
    // Root cause of the repeated failure: the helper default
    // retryDelay became one hour (stage 6 race fix) and this
    // older test never opted into the short delay, so its fixed
    // 80ms wait could never see the retry. Opt in explicitly
    // and poll with a generous bound instead of one fixed sleep.
    final c = await controller(
      drive: drive,
      data: data,
      retryDelay: const Duration(milliseconds: 10),
    );
    await c.signIn();
    expect(c.state.signedIn, isTrue);
    expect(c.state.message, isNull);
    expect(data.created, 0);
    for (var i = 0; i < 100 && data.created == 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(data.created, 1);
    expect(c.state.message, isNull);
    c.dispose();
  });

  test('deleteRemoteData removes Drive backups, legacy key '
      'file and local key (explicit delete choice)', () async {
    final drive = FakeDrive([remote('r1', DateTime(2026, 12, 14, 9))])
      ..seedKey('drive-key');
    final keys = FakeKeyStore()..value = 'local-key';
    final c = await controller(drive: drive, keys: keys);
    await c.signIn();
    expect(await c.deleteRemoteData(), isTrue);
    expect(drive.files, isEmpty);
    expect(keys.value, isNull);
  });

  test('sign-out stops sync, keeps device recovery key, '
      'local untouched', () async {
    final auth = FakeAuth(account: account);
    final data = FakeData(itemCount: 3);
    final keys = FakeKeyStore()..value = 'cached';
    final session = FakeSessionStore();
    final c = await controller(
      auth: auth,
      data: data,
      keys: keys,
      session: session,
    );
    await c.signIn();
    expect(session.value, account);
    await c.signOut();
    expect(auth.signedOut, isTrue);
    expect(c.state.signedIn, isFalse);
    // Phase 4: the key exists only on this phone; sign-out must
    // not destroy the only way to decrypt the Drive backup.
    expect(keys.value, 'cached');
    // Explicit logout is the only thing that clears the
    // persisted session.
    expect(session.value, isNull);
    expect(data.restored, 0);
    expect(c.state.message, isNull);
  });

  // Session persistence law (owner phone verdict 2026-12-15:
  // leaving/re-entering logged him out). Once signed in, stay
  // signed in across cold starts/reboots until explicit logout.
  test('cold start: cached session shown, lightweight restore '
      'returning null never logs out', () async {
    final session = FakeSessionStore()..value = account;
    // Platform restore finds nothing (Credential Manager
    // hiccup / expired Testing token hides as plain null).
    final c = await controller(auth: FakeAuth(account: null), session: session);
    await c.refresh();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(c.state.signedIn, isTrue);
    expect(c.state.account, account);
    expect(session.value, account);
    expect(c.state.message, isNull);
    c.dispose();
  });

  test('cold start: network failure during restore keeps '
      'cached session, no login kick', () async {
    final session = FakeSessionStore()..value = account;
    final auth = FakeAuth(account: null)
      ..restoreError = const GoogleAccountException(
        GoogleAccountErrorKind.unavailable,
        googleUnavailableMessage,
      );
    final c = await controller(auth: auth, session: session);
    await c.refresh();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(c.state.signedIn, isTrue);
    expect(c.state.account, account);
    expect(session.value, account);
    expect(c.state.message, isNull);
    c.dispose();
  });

  test('cold start: successful lightweight restore updates '
      'and persists the session', () async {
    final session = FakeSessionStore();
    final c = await controller(session: session);
    await c.refresh();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(c.state.signedIn, isTrue);
    expect(session.value, account);
    c.dispose();
  });

  test('no cached session + restore null stays signed out '
      '(first run)', () async {
    final c = await controller(auth: FakeAuth(account: null));
    await c.refresh();
    expect(c.state.signedIn, isFalse);
    expect(c.state.sessionChecked, isTrue);
    c.dispose();
  });

  // Repeated-login loop (owner phone 2026-12-15): a signed-in
  // user saw Google login retried every few seconds. Root:
  // refresh() had no single-flight/cooldown and every trigger
  // (shell start + settings section init) fired its own
  // lightweight-auth attempt, then background sync attempted
  // lightweight auth AGAIN for its token.
  test('concurrent refresh triggers share ONE restore attempt', () async {
    final auth = FakeAuth(account: account);
    final c = await controller(auth: auth);
    await Future.wait([for (var i = 0; i < 5; i++) c.refresh()]);
    expect(auth.restoreCalls, 1);
    c.dispose();
  });

  test('failed restore backs off: repeated refresh does not '
      're-attempt login, cached session stays, no token try', () async {
    final session = FakeSessionStore()..value = account;
    final auth = FakeAuth(account: null);
    final c = await controller(auth: auth, session: session);
    await c.refresh();
    await c.refresh();
    await c.refresh();
    // No wall-clock wait: refresh() is fully awaited and the
    // retry timer is an hour out in tests, so this is exact.
    expect(auth.restoreCalls, 1);
    // Background sync is not kicked without a restored
    // platform account, so no second login attempt hides in
    // the token request.
    expect(auth.tokenCalls, 0);
    expect(c.state.signedIn, isTrue);
    expect(c.state.account, account);
    c.dispose();
  });

  test('restore backoff persists across app reopen', () async {
    final session = FakeSessionStore()..value = account;
    final auth = FakeAuth(account: null);
    final c = await controller(
      auth: auth,
      session: session,
      prefs: {
        'google_restore_next_at': DateTime(2026, 12, 15, 11).toIso8601String(),
        'google_restore_failures': 2,
      },
    );
    await c.refresh();
    expect(auth.restoreCalls, 0);
    expect(c.state.signedIn, isTrue);
    c.dispose();
  });

  test('sync retries back off exponentially, then land', () async {
    final drive = FakeDrive()..listFailuresLeft = 3;
    final data = FakeData(itemCount: 2);
    final c = await controller(
      drive: drive,
      data: data,
      retryDelay: const Duration(milliseconds: 10),
    );
    await c.signIn();
    // Delays: 10ms, 20ms, 40ms — after 25ms the third retry
    // has not fired yet, so nothing uploaded.
    await Future<void>.delayed(const Duration(milliseconds: 25));
    expect(data.created, 0);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(data.created, 1);
    expect(c.state.message, isNull);
    c.dispose();
  });

  test('login failure is shown; nothing else is', () async {
    final auth = FakeAuth(account: account)
      ..signInError = const GoogleAccountException(
        GoogleAccountErrorKind.unavailable,
        googleUnavailableMessage,
      );
    final c = await controller(auth: auth);
    await c.signIn();
    expect(c.state.signedIn, isFalse);
    expect(c.state.message, contains('googleUnavailable'));
  });

  test('Drive REST store lists appDataFolder + key file, uploads '
      'multipart, downloads, deletes, maps quota', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET' && request.url.path.endsWith('/files')) {
        expect(request.url.queryParameters['spaces'], 'appDataFolder');
        return http.Response(
          jsonEncode({
            'files': [
              {
                'id': 'f1',
                'name': 'lifeos-backup-x.lifeos',
                'size': '123',
                'modifiedTime': '2026-12-14T09:00:00Z',
              },
            ],
          }),
          200,
        );
      }
      if (request.method == 'POST') {
        expect(request.body, contains('"parents":["appDataFolder"]'));
        expect(request.body, contains('ciphertext'));
        return http.Response(
          jsonEncode({
            'id': 'f2',
            'name': 'lifeos-backup-y.lifeos',
            'size': '10',
            'modifiedTime': '2026-12-15T09:00:00Z',
          }),
          200,
        );
      }
      if (request.method == 'GET') {
        return http.Response.bytes(utf8.encode('ciphertext'), 200);
      }
      return http.Response('', 204);
    });
    final store = HttpDriveBackupStore(client: client);
    expect((await store.list('token')).single.id, 'f1');
    expect(
      (await store.listByName(
        'token',
        GoogleAccountController.syncKeyFileName,
      )).single.id,
      'f1',
    );
    expect(
      requests[1].url.queryParameters['q'],
      contains(GoogleAccountController.syncKeyFileName),
    );
    final uploaded = await store.upload(
      'token',
      name: 'lifeos-backup-y.lifeos',
      bytes: Uint8List.fromList(utf8.encode('ciphertext')),
    );
    expect(uploaded.id, 'f2');
    expect(utf8.decode(await store.download('token', 'f2')), 'ciphertext');
    await store.delete('token', 'f1');
    expect(requests.length, 5);

    final quotaStore = HttpDriveBackupStore(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {
              'errors': [
                {'reason': 'storageQuotaExceeded'},
              ],
            },
          }),
          403,
        ),
      ),
    );
    await expectLater(
      quotaStore.list('token'),
      throwsA(
        isA<GoogleAccountException>().having(
          (e) => e.kind,
          'kind',
          GoogleAccountErrorKind.quota,
        ),
      ),
    );
  });

  Widget card(GoogleAccountController c, ThemeData theme) {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return ProviderScope(
      overrides: [
        googleAccountControllerProvider.overrideWith((ref) => c),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa', 'IR'),
        theme: theme,
        home: GardenEffectsScope(
          reduceMotion: true,
          performanceMode: PerformanceMode.on,
          particlesEnabled: false,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ProfileIdentityHeader(
                    onRestored: () async {},
                    planLabel: 'رایگان',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('signed-in card is account-only $name', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final drive = FakeDrive([remote('r1', DateTime(2026, 12, 14, 9))])
        ..seedKey('drive-key');
      final c = await controller(drive: drive);
      // The app shell triggers the one silent restore at
      // start; the section itself never refreshes on open.
      await c.refresh();
      await tester.pumpWidget(card(c, theme));
      await tester.pumpAndSettle();
      // Big-app profile header, identity exactly once:
      // avatar + name + email + plan chip. The duplicate
      // «حساب گوگل» email row and the sign-out row moved to
      // edit-profile (owner screenshot 2026-12-15).
      expect(find.text('کاربر نمونه'), findsOneWidget);
      expect(find.text('user@example.com'), findsOneWidget);
      expect(find.text('رایگان'), findsOneWidget);
      expect(find.text('حساب گوگل'), findsNothing);
      expect(find.text('خروج از حساب'), findsNothing);
      expect(find.text('ورود با گوگل'), findsNothing);
      // No backup UI anywhere.
      expect(find.textContaining('پشتیبان'), findsNothing);
      expect(find.byType(SwitchListTile), findsNothing);
      await expectLater(
        find.byType(ProfileIdentityHeader),
        matchesGoldenFile('goldens/google_account_card_$name.png'),
      );
    });

    testWidgets('signed-out card is login-only $name', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = await controller(auth: FakeAuth(account: null));
      await tester.pumpWidget(card(c, theme));
      await tester.pumpAndSettle();
      expect(find.text('ورود با گوگل'), findsOneWidget);
      expect(find.text('خروج از حساب'), findsNothing);
      await expectLater(
        find.byType(ProfileIdentityHeader),
        matchesGoldenFile('goldens/google_account_signed_out_$name.png'),
      );
    });
  }

  testWidgets('unconfigured card is honest and sign-in disabled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = await controller(auth: FakeAuth(configured: false));
    await tester.pumpWidget(card(c, AppTheme.light));
    await tester.pumpAndSettle();
    expect(find.textContaining('هنوز تنظیم نشده'), findsOneWidget);
    expect(find.text('ورود با گوگل'), findsOneWidget);
  });

  // ---- Phase 7 acceptance: one login, persistent session,
  // Google-account-based recovery, no account bugs. ----
  group('phase7 account acceptance', () {
    const otherAccount = GoogleAccountInfo(
      id: 'other-user',
      email: 'other@example.com',
      displayName: 'Other',
    );

    test('login once: session survives simulated restart and '
        'no repeated login is requested', () async {
      final session = FakeSessionStore();
      final auth = FakeAuth(account: account);
      final first = await controller(auth: auth, session: session);
      await first.signIn();
      expect(first.state.signedIn, isTrue);
      first.dispose();

      // Simulated app close/reopen + phone reboot: brand-new
      // controller, same secure session store, lightweight
      // restore even failing (offline/token hiccup).
      final auth2 = FakeAuth(account: null)
        ..restoreError = const GoogleAccountException(
          GoogleAccountErrorKind.unavailable,
          googleUnavailableMessage,
        );
      final second = await controller(auth: auth2, session: session);
      await second.refresh();
      await second.refresh();
      expect(second.state.signedIn, isTrue);
      expect(second.state.account, account);
      expect(second.state.message, isNull);
      second.dispose();
    });

    test('account switch never mixes data: sync pauses until '
        'explicit choice', () async {
      final drive = FakeDrive();
      final data = FakeData(itemCount: 4);
      final c = await controller(
        auth: FakeAuth(account: otherAccount),
        drive: drive,
        data: data,
        keys: FakeKeyStore()..value = 'local-key',
        prefs: {'google_data_owner_account': account.id},
      );
      await c.signIn();
      expect(c.state.accountSwitchBlocked, isTrue);
      expect(data.created, 0);
      expect(data.restored, 0);
      expect(drive.uploads, 0);
      // Explicit choice moves ownership and uploads.
      await c.resolveAccountSwitchUploadLocal();
      expect(c.state.accountSwitchBlocked, isFalse);
      expect(data.created, 1);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('google_data_owner_account'), otherAccount.id);
      c.dispose();
    });

    test('reinstall/new phone: sign-in + recovery passphrase '
        'restores from the Google account, wrong passphrase '
        'changes nothing', () async {
      final drive = FakeDrive();
      final oldData = FakeData(itemCount: 5);
      final oldKeys = FakeKeyStore();
      final oldPhone = await controller(
        drive: drive,
        data: oldData,
        keys: oldKeys,
      );
      await oldPhone.signIn();
      expect(oldData.created, 1);
      expect(await oldPhone.setRecoveryPassphrase('correct horse 9'), isTrue);
      // The escrow file is ciphertext, never the plaintext key.
      final escrow = drive.files.singleWhere(
        (f) => f.name == GoogleAccountController.keyEscrowFileName,
      );
      final escrowText = utf8.decode(drive.contents[escrow.id]!);
      expect(escrowText.contains(oldKeys.value!), isFalse);
      oldPhone.dispose();

      // Fresh install: empty local data, no key, no session.
      final newData = FakeData(itemCount: 0);
      final newKeys = FakeKeyStore();
      final newPhone = await controller(
        drive: drive,
        data: newData,
        keys: newKeys,
      );
      await newPhone.signIn();
      expect(newPhone.state.needsRecoveryKey, isTrue);
      expect(newPhone.state.needsRecoveryPassphrase, isTrue);
      expect(newData.restored, 0);
      expect(await newPhone.unlockWithRecoveryPassphrase('wrong pass 1'),
          isFalse);
      expect(newData.restored, 0);
      expect(newKeys.value, isNull);
      expect(
        await newPhone.unlockWithRecoveryPassphrase('correct horse 9'),
        isTrue,
      );
      expect(newData.restored, 1);
      expect(newKeys.value, oldKeys.value);
      expect(newPhone.state.needsRecoveryKey, isFalse);
      newPhone.dispose();
    });

    test('sign-out then sign-in again restores/keeps data and '
        'never asks twice', () async {
      final drive = FakeDrive();
      final data = FakeData(itemCount: 3);
      final session = FakeSessionStore();
      final auth = FakeAuth(account: account);
      final c = await controller(
        auth: auth,
        drive: drive,
        data: data,
        session: session,
        keys: FakeKeyStore()..value = 'local-key',
      );
      await c.signIn();
      expect(data.created, 1);
      await c.signOut();
      expect(c.state.signedIn, isFalse);
      expect(session.value, isNull);
      auth.account = account;
      await c.signIn();
      expect(c.state.signedIn, isTrue);
      expect(c.state.accountSwitchBlocked, isFalse);
      expect(data.restored, 0);
      c.dispose();
    });

    test('offline sign-in failure is clear, data untouched, '
        'retry after reconnect lands', () async {
      final drive = FakeDrive()..listFailuresLeft = 1;
      final data = FakeData(itemCount: 2);
      final c = await controller(
        drive: drive,
        data: data,
        keys: FakeKeyStore()..value = 'local-key',
        retryDelay: const Duration(milliseconds: 10),
      );
      await c.signIn();
      expect(c.state.signedIn, isTrue);
      expect(data.created, 0);
      // Poll with a generous bound instead of one fixed sleep:
      // wall-clock waits are the flake source, the assertion is
      // that recovery lands without another user action.
      for (var i = 0; i < 100 && data.created == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(data.created, 1);
      c.dispose();
    });
  });
}
