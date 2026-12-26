import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/quit/quit_logic.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/quit/quit_repository.dart';

Future<(AppDatabase, QuitRepository)> openRepos() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  return (db, QuitRepository(db));
}

void main() {
  group('v5 schema', () {
    test('quit tables exist after ensureReady', () async {
      final (db, _) = await openRepos();
      expect(await db.hasV5Schema(), isTrue);
      expect(await db.hasV4Schema(), isTrue);
    });

    test('ensureReady stays idempotent with v5', () async {
      final (db, repo) = await openRepos();
      await repo.createQuit(title: 'سیگار', type: QuitType.substance);
      await db.ensureReady();
      await db.ensureReady();
      expect((await repo.listQuits()).length, 1);
    });
  });

  group('quit CRUD', () {
    test('create, read, update, delete with cascade', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'سیگار',
        type: QuitType.substance,
        costPerDay: 50000,
        minutesPerDay: 60,
      );
      expect(quit.title, 'سیگار');
      expect(quit.displayName, 'عادت ۱');
      expect(quit.costPerDay, 50000);

      await repo.recordEvent(quitId: quit.id, kind: 'slip');
      await repo.addReward(quitId: quit.id, title: 'کتاب', cost: 200000);
      await repo.logScreen(
        quitId: quit.id,
        day: DateTime.now(),
        phoneMinutes: 10,
        socialMinutes: 5,
        opens: 3,
      );

      await repo.updateQuit(quit.copyWith(title: 'سیگار و قلیان'));
      final updated = await repo.getQuit(quit.id);
      expect(updated?.title, 'سیگار و قلیان');

      await repo.deleteQuit(quit.id);
      expect(await repo.listQuits(), isEmpty);
      expect(await repo.listEvents(quit.id), isEmpty);
      expect(await repo.listRewards(quit.id), isEmpty);
      expect(await repo.listScreenLogs(quit.id), isEmpty);
    });

    test('empty title is rejected', () async {
      final (_, repo) = await openRepos();
      expect(
        () => repo.createQuit(title: '  ', type: QuitType.behavioral),
        throwsArgumentError,
      );
    });

    test('display names increment per quit', () async {
      final (_, repo) = await openRepos();
      final a = await repo.createQuit(
        title: 'الف',
        type: QuitType.behavioral,
      );
      final b = await repo.createQuit(
        title: 'ب',
        type: QuitType.behavioral,
      );
      expect(a.displayName, 'عادت ۱');
      expect(b.displayName, 'عادت ۲');
    });
  });

  group('events and stats', () {
    test('slip resets current streak but keeps best', () async {
      final (_, repo) = await openRepos();
      final start = DateTime(2026, 11, 1, 10);
      final quit = await repo.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
        startAt: start,
        costPerDay: 0,
        minutesPerDay: 30,
      );
      await repo.recordEvent(
        quitId: quit.id,
        kind: 'slip',
        happenedAt: DateTime(2026, 11, 9, 10),
        trigger: 'استرس',
        lesson: 'وقتی استرس دارم پیاده‌روی کنم',
      );
      final now = DateTime(2026, 11, 11, 10);
      final stats = await repo.statsFor(quit, now);
      expect(stats.current.inDays, 2);
      expect(stats.best.inDays, 8);
      expect(stats.slipCount, 1);
      // 2 days × 30 minutes = 60 minutes saved since the slip.
      expect(stats.timeSavedMinutesNow, 60);
      expect(stats.moneySavedNow, 0);
      expect(stats.next?.label, '۳ روز');
    });

    test('money saved uses fractional days', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'سیگار',
        type: QuitType.substance,
        startAt: DateTime(2026, 11, 10, 10),
        costPerDay: 100000,
      );
      final stats = await repo.statsFor(
        quit,
        DateTime(2026, 11, 11, 22),
      );
      // 36 hours = 1.5 days × 100,000 = 150,000.
      expect(stats.moneySavedNow, 150000);
    });

    test('urge events count as wins, not slips', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
      );
      await repo.recordEvent(quitId: quit.id, kind: 'urge');
      await repo.recordEvent(quitId: quit.id, kind: 'urge');
      final stats = await repo.statsFor(quit, DateTime.now());
      expect(stats.urgeCount, 2);
      expect(stats.slipCount, 0);
    });

    test('invalid event kind and trigger are rejected', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'الف',
        type: QuitType.behavioral,
      );
      expect(
        () => repo.recordEvent(quitId: quit.id, kind: 'bogus'),
        throwsArgumentError,
      );
      expect(
        () => repo.recordEvent(
          quitId: quit.id,
          kind: 'slip',
          trigger: 'ماشه ناموجود',
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.recordEvent(
          quitId: quit.id,
          kind: 'slip',
          moodBefore: 9,
        ),
        throwsArgumentError,
      );
    });
  });

  group('trigger summary', () {
    test('needs at least 3 slips', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'الف',
        type: QuitType.behavioral,
      );
      await repo.recordEvent(
        quitId: quit.id,
        kind: 'slip',
        trigger: 'استرس',
      );
      await repo.recordEvent(
        quitId: quit.id,
        kind: 'slip',
        trigger: 'استرس',
      );
      expect(await repo.triggerSummary(quit.id), isNull);
      await repo.recordEvent(
        quitId: quit.id,
        kind: 'slip',
        trigger: 'تنهایی',
        happenedAt: DateTime(2026, 11, 5, 23),
      );
      final summary = await repo.triggerSummary(quit.id);
      expect(summary, isNotNull);
      expect(summary!.topTrigger, 'استرس');
      expect(summary.topTriggerCount, 2);
    });
  });

  group('rewards', () {
    test('progress comes from real money saved', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'سیگار',
        type: QuitType.substance,
        startAt: DateTime(2026, 11, 1, 10),
        costPerDay: 100000,
      );
      final reward = await repo.addReward(
        quitId: quit.id,
        title: 'کفش',
        cost: 1000000,
      );
      final stats = await repo.statsFor(
        quit,
        DateTime(2026, 11, 11, 10),
      );
      // 10 days × 100,000 = 1,000,000 saved = exactly the reward.
      expect(reward.progress(stats.moneySavedNow), 1.0);
      expect(reward.purchased, isFalse);
      await repo.purchaseReward(reward.id);
      final bought = await repo.listRewards(quit.id);
      expect(bought.first.purchased, isTrue);
    });

    test('zero or negative reward cost is rejected', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'الف',
        type: QuitType.behavioral,
      );
      expect(
        () => repo.addReward(quitId: quit.id, title: 'x', cost: 0),
        throwsArgumentError,
      );
    });
  });

  group('screen logs', () {
    test('same-day re-log replaces values', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'موبایل',
        type: QuitType.screen,
        dailyCapMinutes: 60,
      );
      final day = DateTime(2026, 11, 11);
      await repo.logScreen(
        quitId: quit.id,
        day: day,
        phoneMinutes: 300,
        socialMinutes: 120,
        opens: 40,
      );
      await repo.logScreen(
        quitId: quit.id,
        day: day,
        phoneMinutes: 200,
        socialMinutes: 50,
        opens: 20,
      );
      final logs = await repo.listScreenLogs(quit.id);
      expect(logs.length, 1);
      expect(logs.first.socialMinutes, 50);
      final totals = await repo.screenTotalsLast7(
        quit.id,
        DateTime(2026, 11, 11),
      );
      expect(totals.socialMinutes, 50);
      expect(totals.days, 1);
    });

    test('negative minutes are rejected', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'موبایل',
        type: QuitType.screen,
      );
      expect(
        () => repo.logScreen(
          quitId: quit.id,
          day: DateTime.now(),
          phoneMinutes: -1,
          socialMinutes: 0,
          opens: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('templates', () {
    test('three editable templates are seeded once', () async {
      final (_, repo) = await openRepos();
      final first = await repo.ensureQuitTemplates();
      expect(first.length, 3);
      expect(first.map((q) => q.title), [
        'پورن',
        'خودارضایی',
        'موبایل و سوشیال‌مدیا',
      ]);
      expect(first.map((q) => q.displayName), [
        'عادت ۱',
        'عادت ۲',
        'عادت ۳',
      ]);
      expect(first.every((q) => q.isTemplate), isTrue);
      expect(first[2].type, QuitType.screen);
      expect(first[2].dailyCapMinutes, 60);
      expect(first.every((q) => q.costPerDay == 0), isTrue);
      final second = await repo.ensureQuitTemplates();
      expect(second, isEmpty);
      expect((await repo.listQuits()).length, 3);
    });
  });

  group('privacy', () {
    test('discreet mode is ON by default', () async {
      final (_, repo) = await openRepos();
      expect(await repo.isDiscreet(), isTrue);
      await repo.setDiscreet(false);
      expect(await repo.isDiscreet(), isFalse);
    });

    test('PIN set, verify, wrong attempts and lockout', () async {
      final (_, repo) = await openRepos();
      expect(await repo.hasPin(), isFalse);
      await repo.setPin('1234');
      expect(await repo.hasPin(), isTrue);
      expect(await repo.verifyPinAttempt('1234'), isTrue);
      // 5 wrong attempts lock the module for 5 minutes.
      for (var i = 0; i < 5; i++) {
        expect(await repo.verifyPinAttempt('0000'), isFalse);
      }
      final remaining = await repo.pinLockRemaining();
      expect(remaining, isNotNull);
      expect(remaining!.inMinutes, greaterThanOrEqualTo(4));
      // Even the right PIN does not work while locked.
      expect(await repo.verifyPinAttempt('1234'), isFalse);
      await repo.clearPin();
      expect(await repo.hasPin(), isFalse);
    });

    test('invalid PIN is rejected', () async {
      final (_, repo) = await openRepos();
      expect(() => repo.setPin('123'), throwsArgumentError);
      expect(() => repo.setPin('abcd'), throwsArgumentError);
    });

    test('new PINs are stored as PBKDF2 v2, never FNV-1a', () async {
      final (db, repo) = await openRepos();
      await repo.setPin('1234');
      final rows = await db
          .customSelect(
            'SELECT value FROM settings WHERE key = ?',
            variables: [Variable.withString(QuitRepository.keyPinHash)],
          )
          .get();
      expect(rows.first.read<String>('value'), startsWith('v2:100000:'));
      expect(await repo.verifyPinAttempt('1234'), isTrue);
    });

    test('legacy FNV-1a hash unlocks once and migrates to PBKDF2',
        () async {
      final (db, repo) = await openRepos();
      // Simulate a pre-migration install: legacy hash + salt stored
      // directly, exactly as the old setPin() wrote them.
      const salt = '00112233445566778899aabbccddeeff';
      await db.customInsert(
        'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
        variables: [
          Variable.withString(QuitRepository.keyPinSalt),
          Variable.withString(salt),
        ],
      );
      await db.customInsert(
        'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
        variables: [
          Variable.withString(QuitRepository.keyPinHash),
          Variable.withString(hashPin('1234', salt)),
        ],
      );
      expect(await repo.verifyPinAttempt('1234'), isTrue);
      // The successful unlock re-hashed to PBKDF2 v2 in place.
      final rows = await db
          .customSelect(
            'SELECT value FROM settings WHERE key = ?',
            variables: [Variable.withString(QuitRepository.keyPinHash)],
          )
          .get();
      final stored = rows.first.read<String>('value');
      expect(stored, startsWith('v2:100000:'));
      expect(await repo.verifyPinAttempt('1234'), isTrue);
      expect(await repo.verifyPinAttempt('4321'), isFalse);
    });

    test('deleteAllQuitData wipes everything quit-related', () async {
      final (_, repo) = await openRepos();
      await repo.ensureQuitTemplates();
      final quits = await repo.listQuits();
      await repo.recordEvent(quitId: quits.first.id, kind: 'slip');
      await repo.setPin('1234');
      await repo.deleteAllQuitData();
      expect(await repo.listQuits(), isEmpty);
      expect(await repo.hasPin(), isFalse);
      expect(await repo.isDiscreet(), isTrue);
      // Templates can seed again after a wipe.
      expect((await repo.ensureQuitTemplates()).length, 3);
    });
  });

  group('weekly quit counts', () {
    test('counts slips, urges and milestones in the last 7 days', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'پورن',
        type: QuitType.behavioral,
        startAt: DateTime(2026, 11, 1, 10),
      );
      final now = DateTime(2026, 11, 11, 10);
      await repo.recordEvent(
        quitId: quit.id,
        kind: 'slip',
        happenedAt: DateTime(2026, 11, 10, 10),
      );
      await repo.recordEvent(
        quitId: quit.id,
        kind: 'urge',
        happenedAt: DateTime(2026, 11, 11, 9),
      );
      // Old slip (outside the week) must not count.
      await repo.recordEvent(
        quitId: quit.id,
        kind: 'slip',
        happenedAt: DateTime(2026, 10, 20, 10),
      );
      final counts = await repo.weeklyQuitCounts(now);
      expect(counts.slips, 1);
      expect(counts.urges, 1);
      // Milestones reached in the last 7 days: the current streak
      // started Nov 10, so the 1h/6h/12h/1d milestones count.
      expect(counts.milestones, 4);
    });
  });

  group('coach inputs', () {
    test('inputs carry streak, urges and screen minutes', () async {
      final (_, repo) = await openRepos();
      final quit = await repo.createQuit(
        title: 'موبایل',
        type: QuitType.screen,
        startAt: DateTime(2026, 11, 10, 10),
        dailyCapMinutes: 60,
      );
      final now = DateTime(2026, 11, 11, 10);
      // The urge must be recorded at the fixed test `now`, not at
      // the real clock — otherwise urgesToday counts it on the
      // wrong day once the real date moves past Nov 11.
      await repo.recordEvent(
        quitId: quit.id,
        kind: 'urge',
        happenedAt: now,
      );
      await repo.logScreen(
        quitId: quit.id,
        day: now,
        phoneMinutes: 200,
        socialMinutes: 90,
        opens: 25,
      );
      final inputs = await repo.quitCoachInputs(now);
      expect(inputs.length, 1);
      final input = inputs.first;
      expect(input.urgesToday, 1);
      expect(input.urgeDaysLast3, contains(dayEpoch(now)));
      expect(input.screenMinutesToday, 90);
      expect(input.screenCapMinutes, 60);
      expect(input.currentStreak.inDays, 1);
    });
  });
}
