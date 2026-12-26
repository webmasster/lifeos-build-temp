import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/challenges/challenge_models.dart';
import 'package:personal_life_os/features/challenges/challenge_store.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/habits/habits_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late HabitRepository habitRepo;
  late ProviderContainer container;
  late ChallengeController controller;

  final earlyMorning = challengeProgramById('early-morning')!;
  final dailyReading = challengeProgramById('daily-reading')!;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
    habitRepo = HabitRepository(db);
    container = ProviderContainer(
      overrides: [habitRepositoryProvider.overrideWithValue(habitRepo)],
    );
    controller = container.read(challengeControllerProvider.notifier);
    await controller.ready;
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('join creates real habits', () {
    test(
      'first challenge free: habit created + enrollment persisted',
      () async {
        final result = await controller.join(earlyMorning, isPremium: false);
        expect(result, ChallengeJoinResult.joined);

        final habits = await habitRepo.listHabits();
        expect(habits, hasLength(1));
        expect(habits.single.title, earlyMorning.habitTitle);

        final state = container.read(challengeControllerProvider);
        expect(state.firstJoinedProgramId, earlyMorning.id);
        final enrollment = state.enrollmentFor(earlyMorning.id)!;
        expect(enrollment.habitId, habits.single.id);
        expect(enrollment.status, ChallengeStatus.active);
        expect(enrollment.startDayEpoch, dayEpoch(DateTime.now()));

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(challengePrefsKey), isNotNull);
      },
    );

    test('second library program is premium for a free user', () async {
      await controller.join(earlyMorning, isPremium: false);
      final result = await controller.join(dailyReading, isPremium: false);
      expect(result, ChallengeJoinResult.premiumRequired);
      // Nothing created for the blocked join.
      expect(await habitRepo.listHabits(), hasLength(1));
      expect(
        container
            .read(challengeControllerProvider)
            .enrollmentFor(dailyReading.id),
        isNull,
      );

      final premium = await controller.join(dailyReading, isPremium: true);
      expect(premium, ChallengeJoinResult.joined);
      expect(await habitRepo.listHabits(), hasLength(2));
    });

    test('rejoining the same active program is a no-op', () async {
      await controller.join(earlyMorning, isPremium: false);
      final again = await controller.join(earlyMorning, isPremium: false);
      expect(again, ChallengeJoinResult.alreadyActive);
      expect(await habitRepo.listHabits(), hasLength(1));
    });
  });

  group('cap interaction', () {
    test('join at the free cap blocks honestly, creates nothing', () async {
      for (var i = 0; i < 5; i++) {
        await habitRepo.createHabit(title: 'عادت $i');
      }
      final result = await controller.join(earlyMorning, isPremium: false);
      expect(result, ChallengeJoinResult.habitCapReached);
      expect(await habitRepo.listHabits(), hasLength(5));
      expect(container.read(challengeControllerProvider).enrollments, isEmpty);

      // Premium lifts the cap.
      final premium = await controller.join(earlyMorning, isPremium: true);
      expect(premium, ChallengeJoinResult.joined);
      expect(await habitRepo.listHabits(), hasLength(6));
    });

    test('pure cap gate: reuse never touches the cap', () {
      expect(
        joinBlockedByHabitCap(
          activeHabitCount: 5,
          isPremium: false,
          reusingExistingHabit: false,
        ),
        isTrue,
      );
      expect(
        joinBlockedByHabitCap(
          activeHabitCount: 5,
          isPremium: false,
          reusingExistingHabit: true,
        ),
        isFalse,
      );
      expect(
        joinBlockedByHabitCap(
          activeHabitCount: 4,
          isPremium: false,
          reusingExistingHabit: false,
        ),
        isFalse,
      );
    });
  });

  group('leave behavior', () {
    test('leave keeps the habit; rejoin reuses it, still free', () async {
      await controller.join(earlyMorning, isPremium: false);
      final habitId = (await habitRepo.listHabits()).single.id;
      await habitRepo.checkIn(habitId);

      await controller.leave(earlyMorning.id);
      var state = container.read(challengeControllerProvider);
      expect(
        state.enrollmentFor(earlyMorning.id)!.status,
        ChallengeStatus.left,
      );
      // The plant remains, check-in intact.
      expect(await habitRepo.listHabits(), hasLength(1));
      expect(await habitRepo.checkedDays(habitId), hasLength(1));

      // Rejoining the first (free) program reuses the same habit —
      // no duplicate plant, no cap hit, no premium needed.
      final rejoined = await controller.join(earlyMorning, isPremium: false);
      expect(rejoined, ChallengeJoinResult.joined);
      expect(await habitRepo.listHabits(), hasLength(1));
      state = container.read(challengeControllerProvider);
      expect(state.enrollmentFor(earlyMorning.id)!.habitId, habitId);
      expect(
        state.enrollmentFor(earlyMorning.id)!.status,
        ChallengeStatus.active,
      );
    });
  });

  group('progress computation', () {
    test('dots fill from real check-ins; missed days never reset', () {
      final today = dayEpoch(DateTime.now());
      final enrollment = ChallengeEnrollment(
        programId: earlyMorning.id,
        habitId: 'h1',
        startDayEpoch: today - 9,
        status: ChallengeStatus.active,
      );
      // Check-ins before the run do not count; gaps are forgiven.
      final progress = challengeProgress(
        program: earlyMorning,
        enrollment: enrollment,
        checkedDays: {today - 20, today - 9, today - 7, today - 1, today},
        todayEpoch: today,
      );
      expect(progress.doneDays, 4);
      expect(progress.totalDays, 7);
      expect(progress.todayDone, isTrue);
      expect(progress.elapsedDays, 10);
      expect(progress.isComplete, isFalse);
    });

    test('completion after N check-in days, badge hook persisted', () async {
      // Mutable fake clock: join 8 days ago, check in on 7 of the
      // days since (one missed day — forgiven), finish today.
      var now = DateTime.now().subtract(const Duration(days: 8));
      final clockContainer = ProviderContainer(
        overrides: [
          habitRepositoryProvider.overrideWithValue(habitRepo),
          challengeControllerProvider.overrideWith(
            (ref) => ChallengeController(ref, clock: () => now),
          ),
        ],
      );
      addTearDown(clockContainer.dispose);
      final clockController = clockContainer.read(
        challengeControllerProvider.notifier,
      );
      await clockController.ready;
      await clockController.join(earlyMorning, isPremium: false);
      final habitId = (await habitRepo.listHabits()).single.id;
      final start = dayEpoch(now);
      for (final offset in [0, 1, 2, 4, 5, 6, 8]) {
        await habitRepo.checkIn(habitId, day: dateFromDayEpoch(start + offset));
      }
      now = DateTime.now();
      final newly = await clockController.syncCompletion(
        earlyMorning,
        checkedDays: await habitRepo.checkedDays(habitId),
      );
      expect(newly, isTrue);
      // Exactly once: a second sync does not re-celebrate.
      expect(
        await clockController.syncCompletion(
          earlyMorning,
          checkedDays: await habitRepo.checkedDays(habitId),
        ),
        isFalse,
      );
      final state = clockContainer.read(challengeControllerProvider);
      expect(
        state.enrollmentFor(earlyMorning.id)!.status,
        ChallengeStatus.completed,
      );
      expect(state.completedProgramIds, [earlyMorning.id]);
      expect(clockContainer.read(completedChallengesProvider), [
        earlyMorning.id,
      ]);
      // Badge hook on disk: plain JSON list of program ids.
      final prefs = await SharedPreferences.getInstance();
      expect(jsonDecode(prefs.getString(challengeCompletionsPrefsKey)!), [
        earlyMorning.id,
      ]);
    });
  });
}
