import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
import 'package:personal_life_os/features/notes/notes_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late NotesRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
    repo = NotesRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('notes and journal round-trip on schema v12', () async {
    expect(db.schemaVersion, 15);
    final id = await repo.add(body: 'ایدهٔ فردا\nجزئیاتش اینجاست');
    await repo.add(body: 'امروز خوب گذشت', isJournal: true);
    final all = await repo.list();
    expect(all.length, 2);
    expect(all.where((n) => n.isJournal).length, 1);
    expect(
      all.firstWhere((n) => n.id == id).title,
      'ایدهٔ فردا',
    );
    await repo.delete(id);
    expect((await repo.list()).length, 1);
  });

  test('notes are inside backup, export and local deletion',
      () async {
    await repo.add(body: 'یادداشت خصوصی');
    expect(BackupService.backupTables, contains('life_notes'));
    expect(BackupService.supportedSchemaVersions, contains(12));
    final document = await BackupService(db).buildBackupDocument();
    final tables = document['tables'] as Map<String, Object?>;
    expect((tables['life_notes'] as List).length, 1);
    expect(await repo.exportText(), contains('یادداشت خصوصی'));
    await db.deleteAllLocalData();
    expect(await repo.list(), isEmpty);
  });

  test('empty note is rejected, never stored blank', () async {
    await expectLater(repo.add(body: '  '), throwsArgumentError);
    expect(await repo.list(), isEmpty);
  });
}
