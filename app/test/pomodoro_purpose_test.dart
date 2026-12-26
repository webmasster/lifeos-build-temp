import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/focus/focus_logic.dart';
import 'package:personal_life_os/core/l10n/app_locale.dart';
import 'package:personal_life_os/core/l10n/strings_fitness_focus.dart';
import 'package:personal_life_os/core/navigation/nav_model.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/focus/focus_repository.dart';

/// Pomodoro purpose/standalone (schema v14): Pomodoro is a timer
/// for whatever the user sets — study, work, exercise, reading,
/// a custom label, optionally linked to a task — in its own
/// section, not a focus sub-tool of learning.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('purpose logic', () {
    test('parse round-trips every purpose, unknown falls back', () {
      for (final purpose in PomodoroPurpose.values) {
        expect(parsePomodoroPurpose(purpose.name), purpose);
      }
      expect(parsePomodoroPurpose(null), PomodoroPurpose.focus);
      expect(parsePomodoroPurpose(''), PomodoroPurpose.focus);
      expect(parsePomodoroPurpose('nonsense'), PomodoroPurpose.focus);
    });

    test('custom label normalisation', () {
      expect(
        normalizePurposeLabel(PomodoroPurpose.custom, '  پیانو  '),
        'پیانو',
      );
      expect(normalizePurposeLabel(PomodoroPurpose.custom, '   '), isNull);
      expect(normalizePurposeLabel(PomodoroPurpose.custom, null), isNull);
      // A label never survives on a named purpose.
      expect(normalizePurposeLabel(PomodoroPurpose.study, 'پیانو'), isNull);
    });

    test('aggregate stats per purpose + per custom label', () {
      final stats = aggregatePurposeStats([
        (
          purpose: 'study',
          purposeLabel: null,
          status: 'complete',
          realMinutes: 25,
        ),
        (
          purpose: 'study',
          purposeLabel: null,
          status: 'partial',
          realMinutes: 10,
        ),
        (
          purpose: 'study',
          purposeLabel: null,
          status: 'voided',
          realMinutes: 5,
        ),
        (
          purpose: 'exercise',
          purposeLabel: null,
          status: 'complete',
          realMinutes: 50,
        ),
        (
          purpose: 'custom',
          purposeLabel: 'پیانو',
          status: 'complete',
          realMinutes: 25,
        ),
        (
          purpose: 'custom',
          purposeLabel: 'نقاشی',
          status: 'complete',
          realMinutes: 25,
        ),
        // Skipped/running rows never count.
        (
          purpose: 'work',
          purposeLabel: null,
          status: 'skipped',
          realMinutes: 25,
        ),
        // Legacy/unknown purpose reads as general focus.
        (
          purpose: '???',
          purposeLabel: null,
          status: 'complete',
          realMinutes: 15,
        ),
      ]);
      expect(stats.length, 5);
      // Sorted by minutes desc: exercise 50, study 35, customs 25, focus 15.
      expect(stats.first.purpose, PomodoroPurpose.exercise);
      final study = stats.firstWhere((s) => s.purpose == PomodoroPurpose.study);
      expect(study.sessions, 2);
      expect(study.minutes, 35); // voided minutes excluded
      expect(study.complete, 1);
      expect(study.partial, 1);
      expect(study.voided, 1);
      expect(study.rate, closeTo(1 / 3, 0.0001));
      final customs = stats
          .where((s) => s.purpose == PomodoroPurpose.custom)
          .toList();
      expect(customs.length, 2);
      expect(
        customs.map((s) => s.purposeLabel),
        containsAll(['پیانو', 'نقاشی']),
      );
      expect(stats.last.purpose, PomodoroPurpose.focus);
      expect(stats.last.minutes, 15);
    });

    test('purpose labels exist in all six languages', () {
      for (final language in AppLanguage.values) {
        final str = AppStrings(language);
        for (final purpose in PomodoroPurpose.values) {
          expect(str.ffPurposeLabel(purpose), isNotEmpty);
          expect(str.ffPurposeLabel(purpose), isNot(contains('ffPomo')));
        }
        expect(str.ffPomodoroWord, isNotEmpty);
        expect(str.ffPomoPurposeTitle, isNot(contains('ffPomo')));
        expect(str.ffPurposeLabel(PomodoroPurpose.custom, 'پیانو'), 'پیانو');
      }
    });
  });

  group('repository', () {
    late AppDatabase db;
    late FocusRepository repo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.ensureReady();
      repo = FocusRepository(db);
    });

    tearDown(() async => db.close());

    test('schema v14', () {
      expect(db.schemaVersion, 15);
    });

    test('session purpose + custom label round-trip', () async {
      final id = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        endsAt: DateTime.now().add(const Duration(minutes: 25)),
        purpose: PomodoroPurpose.exercise,
      );
      var session = await repo.getSession(id);
      expect(session!.purpose, PomodoroPurpose.exercise);
      expect(session.purposeLabel, isNull);

      final customId = await repo.startSession(
        type: 'flow',
        phase: FocusPhase.flowFocus,
        plannedMinutes: 0,
        purpose: PomodoroPurpose.custom,
        purposeLabel: '  تمرین پیانو ',
      );
      session = await repo.getSession(customId);
      expect(session!.purpose, PomodoroPurpose.custom);
      expect(session.purposeLabel, 'تمرین پیانو');

      // Default (no purpose passed) stays general focus, and a
      // stray label on a named purpose is dropped.
      final plainId = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
        purpose: PomodoroPurpose.reading,
        purposeLabel: 'stale',
      );
      session = await repo.getSession(plainId);
      expect(session!.purpose, PomodoroPurpose.reading);
      expect(session.purposeLabel, isNull);
    });

    test('default purpose persists in settings', () async {
      expect((await repo.getSettings()).defaultPurpose, PomodoroPurpose.focus);
      await repo.saveSettings(
        FocusSettings.defaults().copyWith(
          defaultPurpose: PomodoroPurpose.custom,
          defaultPurposeLabel: 'نقاشی',
        ),
      );
      var loaded = await repo.getSettings();
      expect(loaded.defaultPurpose, PomodoroPurpose.custom);
      expect(loaded.defaultPurposeLabel, 'نقاشی');
      // Switching back to a named purpose clears the label.
      await repo.saveSettings(
        loaded.copyWith(
          defaultPurpose: PomodoroPurpose.work,
          clearDefaultPurposeLabel: true,
        ),
      );
      loaded = await repo.getSettings();
      expect(loaded.defaultPurpose, PomodoroPurpose.work);
      expect(loaded.defaultPurposeLabel, isNull);
    });

    test('history filter + per-purpose stats from real rows', () async {
      Future<void> finish(
        PomodoroPurpose purpose,
        int minutes, {
        String? label,
        String status = 'complete',
        String type = 'focus',
      }) async {
        final id = await repo.startSession(
          type: type,
          phase: FocusPhase.focus,
          plannedMinutes: minutes,
          purpose: purpose,
          purposeLabel: label,
        );
        await repo.finishSession(id, status: status, realMinutes: minutes);
      }

      await finish(PomodoroPurpose.study, 25);
      await finish(PomodoroPurpose.study, 25);
      await finish(PomodoroPurpose.exercise, 40);
      await finish(PomodoroPurpose.custom, 20, label: 'پیانو');
      // A break carrying a purpose never counts as purpose time.
      await finish(PomodoroPurpose.study, 5, type: 'break');

      final studyOnly = await repo.listSessions(purpose: PomodoroPurpose.study);
      expect(studyOnly.length, 3); // 2 focus + the break row
      expect(
        studyOnly.every((s) => s.purpose == PomodoroPurpose.study),
        isTrue,
      );
      final piano = await repo.listSessions(
        purpose: PomodoroPurpose.custom,
        purposeLabel: 'پیانو',
      );
      expect(piano.single.purposeLabel, 'پیانو');

      final stats = await repo.perPurposeStats();
      expect(stats.length, 3);
      final study = stats.firstWhere((s) => s.purpose == PomodoroPurpose.study);
      expect(study.sessions, 2);
      expect(study.minutes, 50);
      expect(study.rate, 1.0);
      expect(stats.first.purpose, PomodoroPurpose.study); // most minutes
      final custom = stats.firstWhere(
        (s) => s.purpose == PomodoroPurpose.custom,
      );
      expect(custom.purposeLabel, 'پیانو');
      expect(custom.minutes, 20);
    });
  });

  group('migration v13 -> v14', () {
    test('rows preserved, purpose defaults to focus', () async {
      final dir = await Directory.systemTemp.createTemp('pomo_v14_');
      final file = File('${dir.path}/lifeos.db');
      try {
        // Build a v14 database, then roll it back to the exact
        // v13 shape (drop the four v14 columns, stamp 13) with
        // real rows in place — the shape a v13 install has.
        var db = AppDatabase.forTesting(NativeDatabase(file));
        await db.ensureReady();
        final repo = FocusRepository(db);
        final id = await repo.startSession(
          type: 'focus',
          phase: FocusPhase.focus,
          taskTitleSnapshot: 'Old session',
          plannedMinutes: 25,
          purpose: PomodoroPurpose.study,
        );
        await repo.finishSession(id, status: 'complete', realMinutes: 25);
        await repo.saveSettings(FocusSettings.defaults());
        await db.customStatement(
          'ALTER TABLE focus_sessions DROP COLUMN purpose',
        );
        await db.customStatement(
          'ALTER TABLE focus_sessions DROP COLUMN purpose_label',
        );
        await db.customStatement(
          'ALTER TABLE focus_settings DROP COLUMN default_purpose',
        );
        await db.customStatement(
          'ALTER TABLE focus_settings DROP COLUMN default_purpose_label',
        );
        await db.customStatement('PRAGMA user_version = 13');
        await db.close();

        // Reopen: onUpgrade 13 -> 14 must add the columns back
        // without touching the rows.
        db = AppDatabase.forTesting(NativeDatabase(file));
        await db.ensureReady();
        final version = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(version.read<int>('user_version'), 15);
        final migrated = FocusRepository(db);
        final sessions = await migrated.listSessions();
        expect(sessions.single.taskTitleSnapshot, 'Old session');
        expect(sessions.single.realMinutes, 25);
        expect(sessions.single.purpose, PomodoroPurpose.focus);
        expect(sessions.single.purposeLabel, isNull);
        final settings = await migrated.getSettings();
        expect(settings.defaultPurpose, PomodoroPurpose.focus);
        expect(settings.defaultPurposeLabel, isNull);
        // Idempotent: a second ensureReady changes nothing.
        await db.ensureReady();
        expect((await migrated.listSessions()).length, 1);
        await db.close();
      } finally {
        await dir.delete(recursive: true);
      }
    });
  });

  group('standalone section', () {
    test('pomodoro owns the focus page, learning does not', () {
      expect(superAppOfPage(NavPage.focus), SuperApp.pomodoro);
      expect(SuperApp.pomodoro.pages, const [NavPage.focus]);
      expect(SuperApp.pomodoro.homePage, NavPage.focus);
      expect(SuperApp.learning.pages, isNot(contains(NavPage.focus)));
      expect(SuperApp.values.length, 6);
      for (final language in AppLanguage.values) {
        final str = AppStrings(language);
        expect(NavPage.focus.labelFor(str), str.ffPomodoroWord);
        expect(SuperApp.pomodoro.labelFor(str), str.ffPomodoroWord);
        expect(SuperApp.pomodoro.shortLabelFor(str), str.ffPomodoroWord);
      }
    });
  });
}
