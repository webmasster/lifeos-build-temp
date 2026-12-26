import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
import 'package:personal_life_os/features/money/money_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late MoneyRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
    repo = MoneyRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('money quick capture parser', () {
    test('Persian digits and thousand multiplier', () {
      final parsed = parseMoneyQuickText('۵۰ هزار ناهار');
      expect(parsed?.amountToman, 50000);
      expect(parsed?.note, 'ناهار');
    });

    test('million salary and plain toman', () {
      expect(parseMoneyQuickText('2 میلیون حقوق')?.amountToman, 2000000);
      expect(
        parseMoneyQuickText('۱۲۰۰۰۰ تومان تاکسی')?.amountToman,
        120000,
      );
    });

    test('no amount never invents a number', () {
      expect(parseMoneyQuickText('ناهار'), isNull);
      expect(parseMoneyQuickText(''), isNull);
      expect(parseMoneyQuickText('۰ تومان'), isNull);
    });
  });

  group('money ledger on schema v11', () {
    test('schema is v11 and the ledger round-trips', () async {
      expect(db.schemaVersion, 15);
      final id = await repo.add(
        kind: MoneyKind.expense,
        amountToman: 50000,
        category: 'خوراک',
        note: 'ناهار',
      );
      await repo.add(
        kind: MoneyKind.income,
        amountToman: 2000000,
        category: 'حقوق',
      );
      final all = await repo.list();
      expect(all.length, 2);
      await repo.delete(id);
      expect((await repo.list()).length, 1);
    });

    test('month summary and category totals are exact', () async {
      final at = DateTime(2026, 12, 15);
      await repo.add(
        kind: MoneyKind.income,
        amountToman: 3000000,
        category: 'حقوق',
        occurredAt: at,
      );
      await repo.add(
        kind: MoneyKind.expense,
        amountToman: 50000,
        category: 'خوراک',
        occurredAt: at,
      );
      await repo.add(
        kind: MoneyKind.expense,
        amountToman: 20000,
        category: 'خوراک',
        occurredAt: at,
      );
      final summary = await repo.summaryBetween(
        DateTime(2026, 12, 1),
        DateTime(2027, 1, 1),
      );
      expect(summary.incomeToman, 3000000);
      expect(summary.expenseToman, 70000);
      expect(summary.balanceToman, 2930000);
      expect(summary.byCategory['خوراک'], 70000);
    });

    test('ledger is inside backup, export and local deletion',
        () async {
      await repo.add(
        kind: MoneyKind.expense,
        amountToman: 50000,
        category: 'خوراک',
        note: 'ناهار',
      );
      expect(BackupService.backupTables, contains('money_transactions'));
      expect(BackupService.supportedSchemaVersions, contains(11));
      final document = await BackupService(db).buildBackupDocument();
      final tables = document['tables'] as Map<String, Object?>;
      expect((tables['money_transactions'] as List).length, 1);
      final csv = await repo.exportCsv();
      expect(csv, contains('expense,50000'));
      expect(csv, contains('ناهار'));
      await db.deleteAllLocalData();
      expect(await repo.list(), isEmpty);
    });

    test('non-positive amount is rejected', () async {
      await expectLater(
        repo.add(
          kind: MoneyKind.expense,
          amountToman: 0,
          category: 'خوراک',
        ),
        throwsArgumentError,
      );
    });
  });
}
