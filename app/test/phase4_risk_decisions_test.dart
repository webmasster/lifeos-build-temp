import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/app_shell.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phase 4 risk decisions, backup-scope half:
///
/// * the backup document carries the allowlisted user
///   preferences + daily mood keys, and nothing else — sync
///   markers and diagnostics stay device-local, secrets are
///   never read from secure storage at all;
/// * restore replaces the allowlisted preferences, while an
///   old backup without a preference section leaves them alone;
/// * a backup smuggling a non-allowlisted preference key is
///   rejected whole;
/// * the web preview banner renders nothing off-web (on web it
///   is always visible; kIsWeb cannot be flipped in a test, so
///   the visible half is verified by code inspection + the
///   golden run in a real web build).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppDatabase> freshDb() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureReady();
    return db;
  }

  test('backup exports allowlisted prefs + mood, excludes markers',
      () async {
    SharedPreferences.setMockInitialValues({
      'theme_mode': 'dark',
      'text_scale': 1.3,
      'personalization_modules': ['tasks', 'habits'],
      'garden_mood_2026-12-24': 'good',
      'google_sync_last_at': '2026-12-24T00:00:00Z',
      'backup_last_auto_at': '2026-12-24T00:00:00Z',
      'last_alarm_reschedule_reason': 'boot',
    });
    final db = await freshDb();
    final document = await BackupService(db).buildBackupDocument();
    final prefs = (document['preferences'] as Map).cast<String, Object?>();
    expect(prefs['theme_mode'], 'dark');
    expect(prefs['text_scale'], 1.3);
    expect(prefs['personalization_modules'], ['tasks', 'habits']);
    expect(prefs['garden_mood_2026-12-24'], 'good');
    expect(prefs.containsKey('google_sync_last_at'), isFalse);
    expect(prefs.containsKey('backup_last_auto_at'), isFalse);
    expect(prefs.containsKey('last_alarm_reschedule_reason'), isFalse);
  });

  test('restore replaces allowlisted prefs; absent section keeps them',
      () async {
    SharedPreferences.setMockInitialValues({
      'theme_mode': 'light',
      'garden_mood_2026-12-20': 'low',
      'google_sync_account': 'keep-me',
    });
    final db = await freshDb();
    final service = BackupService(db);

    String doc(Map<String, Object?> extra) => jsonEncode({
      'format': 'personal-life-os-backup',
      'formatVersion': 1,
      'schemaVersion': 10,
      'tables': {'tasks': []},
      ...extra,
    });

    // Old backup, no preference section: prefs untouched.
    await service.restoreFromJson(doc({}));
    var prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'light');
    expect(prefs.getString('garden_mood_2026-12-20'), 'low');

    // New backup: allowlisted prefs replaced wholesale (the old
    // mood key absent from the backup is removed), device-local
    // markers untouched.
    await service.restoreFromJson(
      doc({
        'preferences': {
          'theme_mode': 'dark',
          'garden_mood_2026-12-24': 'great',
        },
      }),
    );
    prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'dark');
    expect(prefs.getString('garden_mood_2026-12-24'), 'great');
    expect(prefs.getString('garden_mood_2026-12-20'), isNull);
    expect(prefs.getString('google_sync_account'), 'keep-me');
  });

  test('smuggled preference key rejects the whole backup', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'light'});
    final db = await freshDb();
    final service = BackupService(db);
    final bad = jsonEncode({
      'format': 'personal-life-os-backup',
      'formatVersion': 1,
      'schemaVersion': 10,
      'tables': {'tasks': []},
      'preferences': {'google_sync_account': 'attacker'},
    });
    await expectLater(
      service.restoreFromJson(bad),
      throwsA(isA<BackupException>()),
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'light');
  });

  testWidgets('web preview banner is invisible off-web', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: WebPreviewBanner())),
    );
    expect(find.textContaining('پیش‌نمایش وب'), findsNothing);
  });
}
