import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/fitness/seed_exercises.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/fitness/fitness_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FitnessRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
    repo = FitnessRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  // startSession stamps started_at with DateTime.now() at
  // millisecond precision, so two sessions started in one fast
  // test run can tie — and ORDER BY started_at DESC is then
  // nondeterministic. Tests that assert on "newest first" pin
  // distinct timestamps with this helper instead.
  Future<void> setStartedAt(String sessionId, int startedAtMs) async {
    await db.customUpdate(
      'UPDATE workout_sessions SET started_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(startedAtMs),
        Variable.withString(sessionId),
      ],
    );
  }

  group('schema v7 migration', () {
    test('v7 tables exist after ensureReady', () async {
      expect(await db.hasV7Schema(), isTrue);
      // v7 migration still applied; final version is now v10.
      expect(db.schemaVersion, 10);
    });

    test('deleteAllLocalData removes fitness rows', () async {
      await repo.ensureSeedExercises();
      expect(await repo.exerciseCount(), 100);
      await db.deleteAllLocalData();
      expect(await repo.exerciseCount(), 0);
      expect(await repo.listRoutines(), isEmpty);
    });

    test('deleteAllFitnessData deletes the seed flag key (B-08)',
        () async {
      await repo.ensureSeedExercises();
      expect(await repo.exerciseCount(), 100);
      await repo.deleteAllFitnessData();
      expect(await repo.exerciseCount(), 0);
      // The flag key must be GONE, not left behind as '0': absent
      // means "never seeded", so the next refresh re-seeds cleanly.
      final flagRows = await db
          .customSelect(
            'SELECT value FROM settings WHERE key = ?',
            variables: [
              Variable.withString(
                FitnessRepository.keyExercisesSeeded,
              ),
            ],
          )
          .get();
      expect(flagRows, isEmpty);
      expect(await repo.ensureSeedExercises(), 100);
      expect(await repo.exerciseCount(), 100);
    });
  });

  group('seed exercises', () {
    test('ensureSeedExercises inserts 100 exercises and 2 templates',
        () async {
      final inserted = await repo.ensureSeedExercises();
      expect(inserted, 100);
      expect(await repo.exerciseCount(), 100);
      final routines = await repo.listRoutines();
      expect(routines.length, 2);
      expect(routines.every((r) => r.isTemplate), isTrue);
      expect(
        routines.map((r) => r.id),
        containsAll(['seed:rt-fullbody-beginner', 'seed:rt-home-bodyweight']),
      );
    });

    test('seeding is idempotent', () async {
      expect(await repo.ensureSeedExercises(), 100);
      expect(await repo.ensureSeedExercises(), 0);
      expect(await repo.exerciseCount(), 100);
      expect((await repo.listRoutines()).length, 2);
    });

    test('seeded exercise carries coaching content', () async {
      await repo.ensureSeedExercises();
      final bench = await repo.getExercise('ex-001');
      expect(bench, isNotNull);
      expect(bench!.nameFa, 'پرس سینه هالتر');
      expect(bench.nameEn, 'Barbell Bench Press');
      expect(bench.muscle, 'سینه');
      expect(bench.equipment, 'هالتر');
      expect(bench.level, 'مبتدی');
      expect(bench.type, 'مرکب');
      expect(bench.isCompound, isTrue);
      expect(bench.defaultRest, 90);
      expect(bench.steps.length, greaterThanOrEqualTo(3));
      expect(bench.formTips.length, greaterThanOrEqualTo(2));
      expect(bench.commonMistakes.length, greaterThanOrEqualTo(1));
    });

    test('templates have A/B sessions with items', () async {
      await repo.ensureSeedExercises();
      final fullBody =
          await repo.getRoutine('seed:rt-fullbody-beginner');
      expect(fullBody, isNotNull);
      expect(fullBody!.sessionTitles, contains('جلسه A'));
      expect(fullBody.sessionTitles, contains('جلسه B'));
      expect(fullBody.itemsForSession('جلسه A').length,
          greaterThanOrEqualTo(4));
      expect(
        fullBody.itemsForSession('جلسه A').first.sets,
        greaterThanOrEqualTo(1),
      );
    });
  });

  group('library search and filters', () {
    setUp(() async {
      await repo.ensureSeedExercises();
    });

    test('Persian search finds by name', () async {
      final results = await repo.searchExercises('پرس سینه');
      expect(results.map((e) => e.id), contains('ex-001'));
    });

    test('English search finds by Latin name', () async {
      final results = await repo.searchExercises('Bench');
      expect(results.map((e) => e.id), contains('ex-001'));
    });

    test('Arabic ye matches Persian ye in search', () async {
      final results = await repo.searchExercises('پرس سينه');
      expect(results.map((e) => e.id), contains('ex-001'));
    });

    test('empty query returns everything', () async {
      expect((await repo.searchExercises('')).length, 100);
      expect((await repo.searchExercises('   ')).length, 100);
    });

    test('filters narrow the list', () async {
      final chest = await repo.listExercises(muscle: 'سینه');
      expect(chest, isNotEmpty);
      expect(chest.every((e) => e.muscle == 'سینه'), isTrue);
      final bodyweight =
          await repo.listExercises(equipment: 'وزن بدن');
      expect(bodyweight, isNotEmpty);
      expect(bodyweight.every((e) => e.equipment == 'وزن بدن'), isTrue);
      final compound = await repo.listExercises(type: 'مرکب');
      expect(compound, isNotEmpty);
      expect(compound.every((e) => e.type == 'مرکب'), isTrue);
      final beginner = await repo.listExercises(level: 'مبتدی');
      expect(beginner, isNotEmpty);
      expect(beginner.every((e) => e.level == 'مبتدی'), isTrue);
    });
  });

  group('routines', () {
    setUp(() async {
      await repo.ensureSeedExercises();
    });

    test('create + activate + delete a user routine', () async {
      final created = await repo.createRoutine(
        name: 'تست روتین',
        level: 'مبتدی',
        daysPerWeek: 3,
        sessions: {
          'جلسه A': [
            const SeedRoutineItem('ex-001', 3, 8, 12, 90),
          ],
        },
      );
      expect(created.name, 'تست روتین');
      expect(created.isTemplate, isFalse);
      expect(created.items.length, 1);
      expect(created.items.first.exerciseId, 'ex-001');

      expect(await repo.activeRoutine(), isNull);
      await repo.setActiveRoutine(created.id);
      expect((await repo.activeRoutine())!.id, created.id);

      await repo.deleteRoutine(created.id);
      expect(await repo.getRoutine(created.id), isNull);
      expect(await repo.activeRoutine(), isNull);
    });
  });

  group('sessions and personal records', () {
    setUp(() async {
      await repo.ensureSeedExercises();
    });

    test('working set logs a PR; warm-up set does not', () async {
      final sessionId = await repo.startSession(
        routineId: 'seed:rt-fullbody-beginner',
        routineName: 'فول‌بادی مبتدی',
      );
      final warmupPr = await repo.logSet(
        sessionId: sessionId,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 1,
        weightKg: 40,
        reps: 10,
        isWarmup: true,
      );
      expect(warmupPr, isFalse);
      expect(await repo.bestOneRm('ex-001'), isNull);

      final pr = await repo.logSet(
        sessionId: sessionId,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 2,
        weightKg: 60,
        reps: 10,
      );
      expect(pr, isTrue);
      expect(await repo.bestOneRm('ex-001'), closeTo(80, 0.001));

      // A weaker set does not beat the PR.
      final noPr = await repo.logSet(
        sessionId: sessionId,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 3,
        weightKg: 50,
        reps: 8,
      );
      expect(noPr, isFalse);
      expect(await repo.bestOneRm('ex-001'), closeTo(80, 0.001));
    });

    test('finishSession records duration, volume excludes warm-ups',
        () async {
      final sessionId = await repo.startSession(
        routineName: 'تمرین آزاد',
      );
      await repo.logSet(
        sessionId: sessionId,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 1,
        weightKg: 40,
        reps: 10,
        isWarmup: true,
      );
      await repo.logSet(
        sessionId: sessionId,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 2,
        weightKg: 60,
        reps: 10,
      );
      final finished = await repo.finishSession(
        sessionId,
        feedback: 'مناسب',
      );
      expect(finished.isFinished, isTrue);
      expect(finished.durationSeconds, isNotNull);
      expect(finished.volume, 600);
      expect(finished.workingSetCount, 1);
      expect(finished.feedback, 'مناسب');
    });

    test('lastSetsForExercise returns the latest session only',
        () async {
      final baseMs = DateTime.now().millisecondsSinceEpoch;
      final first = await repo.startSession(routineName: 'جلسه ۱');
      await setStartedAt(first, baseMs);
      await repo.logSet(
        sessionId: first,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 1,
        weightKg: 50,
        reps: 10,
      );
      await repo.finishSession(first);
      final second = await repo.startSession(routineName: 'جلسه ۲');
      await setStartedAt(second, baseMs + 1000);
      await repo.logSet(
        sessionId: second,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 1,
        weightKg: 60,
        reps: 10,
      );
      await repo.logSet(
        sessionId: second,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 2,
        weightKg: 60,
        reps: 8,
      );
      await repo.finishSession(second);

      final last = await repo.lastSetsForExercise('ex-001');
      expect(last.length, 2);
      expect(last.first.weightKg, 60);
      expect(await repo.lastSetsForExercise('ex-002'), isEmpty);
    });

    test('history lists newest first and deletes', () async {
      final baseMs = DateTime.now().millisecondsSinceEpoch;
      final first = await repo.startSession(routineName: 'جلسه ۱');
      await setStartedAt(first, baseMs);
      await repo.finishSession(first);
      final second = await repo.startSession(routineName: 'جلسه ۲');
      await setStartedAt(second, baseMs + 1000);
      await repo.finishSession(second);
      final sessions = await repo.listSessions();
      expect(sessions.length, 2);
      expect(sessions.first.routineNameSnapshot, 'جلسه ۲');
      await repo.deleteSession(second);
      final remaining = await repo.listSessions();
      expect(remaining.length, 1);
      expect(remaining.first.routineNameSnapshot, 'جلسه ۱');
    });

    test('personal records list shows the PR with exercise name',
        () async {
      final sessionId = await repo.startSession(routineName: 'تست');
      await repo.logSet(
        sessionId: sessionId,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 1,
        weightKg: 60,
        reps: 10,
      );
      final records = await repo.listPersonalRecords();
      expect(records.length, 1);
      expect(records.first.kind, 'one_rm');
      expect(records.first.exerciseName, 'پرس سینه هالتر');
      expect(records.first.value, closeTo(80, 0.001));
    });
  });

  group('streak and PAR-Q', () {
    test('streak is 0 before any session, 1 after one today', () async {
      await repo.ensureSeedExercises();
      expect(await repo.workoutStreak(), 0);
      final sessionId = await repo.startSession(routineName: 'تست');
      await repo.logSet(
        sessionId: sessionId,
        exerciseId: 'ex-001',
        exerciseName: 'پرس سینه هالتر',
        setNumber: 1,
        weightKg: 60,
        reps: 10,
      );
      await repo.finishSession(sessionId);
      expect(await repo.workoutStreak(), 1);
    });

    test('PAR-Q status persists', () async {
      final initial = await repo.parqStatus();
      expect(initial.done, isFalse);
      expect(initial.consulted, isFalse);
      await repo.setParq(done: true, consulted: true);
      final after = await repo.parqStatus();
      expect(after.done, isTrue);
      expect(after.consulted, isTrue);
    });
  });
}
