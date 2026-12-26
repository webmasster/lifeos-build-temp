import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/l10n/app_locale.dart';
import 'package:personal_life_os/core/l10n/strings_ux.dart';
import 'package:personal_life_os/core/version.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/money/money_repository.dart';
import 'package:personal_life_os/features/notes/notes_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// UX round 1.4.0+16 + metadata-error fix: exact-restore undo
/// for money/notes deletes, six-language UX strings, and
/// cross-surface metadata consistency (pubspec / version.dart /
/// AndroidManifest label / web manifest).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
  });

  tearDown(() async => db.close());

  test('money delete + restore brings back the exact row', () async {
    final repo = MoneyRepository(db);
    final at = DateTime(2026, 12, 20, 10, 30);
    final id = await repo.add(
      kind: MoneyKind.expense,
      amountToman: 50000,
      category: 'خوراک',
      note: 'ناهار',
      occurredAt: at,
    );
    final tx = (await repo.list()).single;
    await repo.delete(id);
    expect(await repo.list(), isEmpty);
    await repo.restore(tx);
    final back = (await repo.list()).single;
    expect(back.id, id);
    expect(back.kind, MoneyKind.expense);
    expect(back.amountToman, 50000);
    expect(back.category, 'خوراک');
    expect(back.note, 'ناهار');
    expect(back.occurredAt, at);
  });

  test('note delete + restore brings back the exact row', () async {
    final repo = NotesRepository(db);
    final id = await repo.add(body: 'ژورنال امروز\nخوب بود', isJournal: true);
    final note = (await repo.list()).single;
    await repo.delete(id);
    expect(await repo.list(), isEmpty);
    await repo.restore(note);
    final back = (await repo.list()).single;
    expect(back.id, id);
    expect(back.title, note.title);
    expect(back.body, note.body);
    expect(back.isJournal, isTrue);
    expect(back.createdAt, note.createdAt);
    expect(back.updatedAt, note.updatedAt);
  });

  test('UX strings exist and differ across all six languages', () {
    final deleted = <String>{};
    for (final language in AppLanguage.values) {
      final s = AppStrings(language);
      for (final value in [
        s.uxTransactionDeleted,
        s.uxNoteDeleted,
        s.uxAmountRequired,
        s.uxNoteRequired,
        s.uxAddFirstTransaction,
        s.uxWriteFirstNote,
        s.uxQuickActions,
        s.uxAddTask,
        s.uxStartPomodoro,
        s.uxOpenPomodoro,
        s.uxWriteJournal,
        s.uxAddExpense,
        s.uxAddWater(s.number(250)),
        s.uxWaterAdded(s.number(250)),
      ]) {
        expect(value.trim(), isNotEmpty, reason: '$language');
        expect(value, isNot(contains('{0}')), reason: '$language');
      }
      deleted.add(s.uxTransactionDeleted);
    }
    expect(deleted.length, AppLanguage.values.length);
    // Persian numerals in fa quick actions.
    const fa = AppStrings(AppLanguage.fa);
    expect(fa.uxAddWater(fa.number(250)), contains('۲۵۰'));
  });

  test('metadata surfaces agree on name and version', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('android:label="سیستم زندگی شخصی"'));
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));

    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: ${AppVersion.version}'));
    expect(pubspec, isNot(contains('Phase 3')));
    expect(AppVersion.displayFa, '۱٫۵٫۰');

    final web =
        jsonDecode(File('web/manifest.json').readAsStringSync())
            as Map<String, Object?>;
    expect(web['description'], isNot(contains('A new Flutter project')));
    expect(web['theme_color'], isNot('#0175C2'));
  });
}
