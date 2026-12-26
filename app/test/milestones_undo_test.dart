import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/focus/focus_logic.dart';
import 'package:personal_life_os/core/quit/quit_logic.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/coach/coach_repository.dart';
import 'package:personal_life_os/features/fitness/fitness_repository.dart';
import 'package:personal_life_os/features/focus/focus_repository.dart';
import 'package:personal_life_os/features/goals/goal_detail_page.dart';
import 'package:personal_life_os/features/goals/goal_repository.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/habits/habits_page.dart';
import 'package:personal_life_os/features/learning/learning_repository.dart';
import 'package:personal_life_os/features/learning/path_detail_page.dart';
import 'package:personal_life_os/features/nutrition/nutrition_repository.dart';
import 'package:personal_life_os/features/quit/quit_repository.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_life_os/core/design_system/garden_icons.dart';

/// Track A1: milestone CRUD (create/edit/delete/done) and the
/// app-wide delete+Undo pattern. Real in-memory database, real
/// repositories and controllers — Undo must bring back the exact
/// row (same id), including hard-deleted children (habit logs,
/// quit events/screen logs) via snapshots.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late SettingsRepository settingsRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    settingsRepo = SettingsRepository(prefs);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: page),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('milestone repository CRUD', () {
    test('create, edit (clamped), done, delete + exact restore', () async {
      final goals = GoalRepository(db);
      final goal = await goals.createGoal(title: 'خواندن کتاب');
      final milestone = await goals.addMilestone(
        goalId: goal.id,
        title: '۱۰۰ صفحه',
        targetValue: 100,
        dueDate: DateTime(2027, 1, 10),
        position: 0,
      );
      expect(milestone.currentValue, 0);
      expect(milestone.isComplete, isFalse);

      // Edit: retitle, lower target below progress -> clamped to
      // complete, clear the due date.
      await goals.updateMilestoneValue(milestone.id, 40);
      final edited = await goals.updateMilestone(
        milestone.copyWith(
          title: '۵۰ صفحهٔ اول',
          targetValue: 30,
          currentValue: 40,
          clearDueDate: true,
        ),
      );
      expect(edited.title, '۵۰ صفحهٔ اول');
      expect(edited.currentValue, 30);
      expect(edited.isComplete, isTrue);
      expect(edited.dueDate, isNull);

      final listed = await goals.listMilestones(goal.id);
      expect(listed.single.id, milestone.id);
      expect(listed.single.fraction, 1.0);

      // Delete + Undo restores the exact row.
      await goals.deleteMilestone(milestone.id);
      expect(await goals.listMilestones(goal.id), isEmpty);
      await goals.restoreMilestone(milestone.id);
      final restored = (await goals.listMilestones(goal.id)).single;
      expect(restored.id, milestone.id);
      expect(restored.title, '۵۰ صفحهٔ اول');
      expect(restored.targetValue, 30);
      expect(restored.currentValue, 30);
    });

    test('invalid milestone edits are rejected', () async {
      final goals = GoalRepository(db);
      final goal = await goals.createGoal(title: 'هدف');
      final milestone = await goals.addMilestone(
        goalId: goal.id,
        title: 'نشونه',
        targetValue: 10,
      );
      expect(
        () => goals.updateMilestone(milestone.copyWith(title: '  ')),
        throwsArgumentError,
      );
      expect(
        () => goals.updateMilestone(milestone.copyWith(targetValue: 0)),
        throwsArgumentError,
      );
    });

    test('goal delete + restore keeps milestones and identity', () async {
      final goals = GoalRepository(db);
      final goal = await goals.createGoal(title: 'کوه');
      await goals.addMilestone(
        goalId: goal.id,
        title: 'نیمهٔ راه',
        targetValue: 5,
      );
      await goals.deleteGoal(goal.id);
      expect(await goals.listGoals(), isEmpty);
      await goals.restoreGoal(goal.id);
      expect((await goals.listGoals()).single.id, goal.id);
      expect(await goals.listMilestones(goal.id), hasLength(1));
    });
  });

  group('undo restores exact rows in other modules', () {
    test('task + project', () async {
      final tasks = TaskRepository(db);
      final project = await tasks.createProject(name: 'پروژه');
      final task = await tasks.createTask(title: 'کار', projectId: project.id);
      await tasks.toggleComplete(task);
      await tasks.deleteTask(task.id);
      await tasks.deleteProject(project.id);
      expect(await tasks.listTasks(), isEmpty);
      expect(await tasks.listProjects(), isEmpty);
      await tasks.restoreTask(task.id);
      await tasks.restoreProject(project.id);
      final restored = (await tasks.listTasks()).single;
      expect(restored.id, task.id);
      expect(restored.completed, isTrue);
      expect(restored.projectId, project.id);
      expect((await tasks.listProjects()).single.id, project.id);
    });

    test('habit delete snapshot restores exact check-in logs', () async {
      final habits = HabitRepository(db);
      final habit = await habits.createHabit(title: 'مطالعه');
      final today = DateTime.now();
      await habits.checkIn(habit.id, day: today);
      await habits.checkIn(
        habit.id,
        day: today.subtract(const Duration(days: 1)),
      );
      final daysBefore = await habits.checkedDays(habit.id);
      expect(daysBefore, hasLength(2));

      final snapshot = await habits.snapshotHabitDelete(habit.id);
      await habits.deleteHabit(habit.id);
      expect(await habits.listHabits(), isEmpty);
      expect(await habits.checkedDays(habit.id), isEmpty);

      await habits.restoreHabit(snapshot);
      expect((await habits.listHabits()).single.id, habit.id);
      expect(await habits.checkedDays(habit.id), daysBefore);
    });

    test('learning path cascade restore; earlier deletions stay', () async {
      final learning = LearningRepository(db);
      final path = await learning.createPath(title: 'ژاپنی');
      final step1 = await learning.addStep(pathId: path.id, title: 'هیراگانا');
      final step2 = await learning.addStep(pathId: path.id, title: 'کاتاکانا');
      final question = await learning.addQuestion(
        pathId: path.id,
        question: 'あ؟',
        answer: 'a',
      );
      // Deleted individually BEFORE the path: must stay deleted.
      await learning.deleteStep(step2.id);
      // Ensure a different deleted_at stamp than the cascade.
      await Future<void>.delayed(const Duration(milliseconds: 2));

      await learning.deletePath(path.id);
      expect(await learning.getPath(path.id), isNull);
      expect(await learning.listSteps(path.id), isEmpty);
      expect(await learning.listQuestions(path.id), isEmpty);

      await learning.restorePath(path.id);
      expect((await learning.getPath(path.id))?.id, path.id);
      expect((await learning.listSteps(path.id)).map((s) => s.id), [step1.id]);
      expect((await learning.listQuestions(path.id)).single.id, question.id);

      // Step/question single undo.
      await learning.deleteStep(step1.id);
      await learning.restoreStep(step1.id);
      expect(await learning.listSteps(path.id), hasLength(1));
      await learning.deleteQuestion(question.id);
      await learning.restoreQuestion(question.id);
      expect(await learning.listQuestions(path.id), hasLength(1));
    });

    test('quit snapshot restores events, screen logs, rewards', () async {
      final quits = QuitRepository(db);
      final quit = await quits.createQuit(
        title: 'موبایل',
        type: QuitType.screen,
      );
      await quits.recordEvent(quitId: quit.id, kind: 'urge');
      await quits.logScreen(
        quitId: quit.id,
        day: DateTime.now(),
        phoneMinutes: 90,
        socialMinutes: 30,
        opens: 12,
      );
      final reward = await quits.addReward(
        quitId: quit.id,
        title: 'کتاب',
        cost: 1000,
      );
      final goneReward = await quits.addReward(
        quitId: quit.id,
        title: 'حذف‌شدهٔ قبلی',
        cost: 500,
      );
      await quits.deleteReward(goneReward.id);
      await Future<void>.delayed(const Duration(milliseconds: 2));

      final snapshot = await quits.snapshotQuitDelete(quit.id);
      await quits.deleteQuit(quit.id);
      expect(await quits.listQuits(), isEmpty);
      expect(await quits.listEvents(quit.id), isEmpty);
      expect(await quits.listScreenLogs(quit.id), isEmpty);
      expect(await quits.listRewards(quit.id), isEmpty);

      await quits.restoreQuit(snapshot);
      expect((await quits.listQuits()).single.id, quit.id);
      expect(await quits.listEvents(quit.id), hasLength(1));
      final screen = (await quits.listScreenLogs(quit.id)).single;
      expect(screen.phoneMinutes, 90);
      // Only the cascade-deleted reward returns.
      expect((await quits.listRewards(quit.id)).map((r) => r.id), [reward.id]);

      // Reward single undo.
      await quits.deleteReward(reward.id);
      await quits.restoreReward(reward.id);
      expect(await quits.listRewards(quit.id), hasLength(1));
    });

    test('nutrition log, custom food and water log', () async {
      final nutrition = NutritionRepository(db);
      final food = await nutrition.addCustomFood(
        name: 'غذای من',
        category: 'میوه',
        kcalPer100g: 100,
        proteinPer100g: 10,
        carbsPer100g: 10,
        fatPer100g: 2,
      );
      final log = await nutrition.logFood(
        foodId: food.id,
        amountGrams: 150,
        meal: 'ناهار',
        eatenAt: DateTime.now(),
      );
      await nutrition.deleteLog(log.id);
      await nutrition.restoreLog(log.id);
      final logs = await nutrition.listLogsForDay(log.dayEpochValue);
      expect(logs.single.id, log.id);

      expect(await nutrition.deleteFood(food.id), isTrue);
      await nutrition.restoreFood(food.id);
      expect((await nutrition.getFood(food.id))?.id, food.id);

      await nutrition.addWater(day: DateTime.now(), ml: 250);
      final water = (await nutrition.listWaterLogs(log.dayEpochValue)).single;
      final snapshot = await nutrition.getWaterLog(water.id);
      await nutrition.deleteWaterLog(water.id);
      expect(await nutrition.listWaterLogs(log.dayEpochValue), isEmpty);
      await nutrition.restoreWaterLog(snapshot!);
      expect(
        (await nutrition.listWaterLogs(log.dayEpochValue)).single.id,
        water.id,
      );
    });

    test('fitness routine/session and focus session', () async {
      final fitness = FitnessRepository(db);
      final routineA = await fitness.createRoutine(
        name: 'برنامهٔ الف',
        sessions: const {},
      );
      final routineB = await fitness.createRoutine(
        name: 'برنامهٔ ب',
        sessions: const {},
      );
      await fitness.setActiveRoutine(routineA.id);
      await fitness.deleteRoutine(routineA.id);
      // Another routine becomes active while A is deleted.
      await fitness.setActiveRoutine(routineB.id);
      await fitness.restoreRoutine(routineA.id);
      final routines = await fitness.listRoutines();
      expect(
        routines.map((r) => r.id),
        containsAll([routineA.id, routineB.id]),
      );
      // Never two active routines: A was active, so A wins back.
      expect(routines.where((r) => r.isActive).single.id, routineA.id);

      final sessionId = await fitness.startSession(routineName: 'تمرین');
      await fitness.deleteSession(sessionId);
      await fitness.restoreSession(sessionId);
      final sessions = await fitness.listSessions();
      expect(sessions.map((s) => s.id), contains(sessionId));

      final focus = FocusRepository(db);
      final focusId = await focus.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
      );
      await focus.deleteSession(focusId);
      expect(
        (await focus.listSessions()).map((s) => s.id),
        isNot(contains(focusId)),
      );
      await focus.restoreSession(focusId);
      expect((await focus.listSessions()).map((s) => s.id), contains(focusId));
    });

    test('coach dismiss undo restores previous answer', () async {
      final coach = CoachRepository(db);
      await coach.recordFeedback('key1', action: 'accepted');
      final previous = await coach.feedbackForToday('key1');
      await coach.recordFeedback('key1', action: 'dismissed');
      expect(await coach.feedbackForToday('key1'), 'dismissed');
      await coach.restoreFeedbackToday('key1', previousAction: previous);
      expect(await coach.feedbackForToday('key1'), 'accepted');

      await coach.recordFeedback('key2', action: 'dismissed');
      await coach.restoreFeedbackToday('key2', previousAction: null);
      expect(await coach.feedbackForToday('key2'), isNull);
    });
  });

  group('milestone UI on goal detail', () {
    testWidgets('create, edit with done toggle, delete + undo', (tester) async {
      final goals = GoalRepository(db);
      final goal = await goals.createGoal(title: 'یادگیری ژاپنی');
      final progress = await goals.progressFor(goal.id);
      await pumpPage(tester, GoalDetailPage(progress: progress));

      // Empty state invites creating the first milestone.
      expect(find.text(Fa.addMilestone), findsWidgets);
      await tester.tap(find.text(Fa.addMilestone).first);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, Fa.milestoneTitleLabel),
        'خوندن ۱۰۰ صفحه',
      );
      await tester.enterText(
        find.widgetWithText(TextField, Fa.milestoneTargetLabel),
        '۱۰۰',
      );
      await tester.enterText(
        find.widgetWithText(TextField, Fa.milestoneCurrentLabel),
        '۲۵',
      );
      await tester.tap(find.text(Fa.save));
      await tester.pumpAndSettle();

      expect(find.text('خوندن ۱۰۰ صفحه'), findsOneWidget);
      expect(find.text('۲۵٪'), findsOneWidget);
      var milestones = await goals.listMilestones(goal.id);
      expect(milestones.single.targetValue, 100);
      expect(milestones.single.currentValue, 25);

      // Edit: rename + done toggle -> 100%. Scroll first: the
      // card may not be built yet below the fold, and the app
      // bar's edit icon must not be tapped instead.
      await tester.scrollUntilVisible(
        find.text('خوندن ۱۰۰ صفحه'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byTooltip('${Fa.editMilestone} «خوندن ۱۰۰ صفحه»'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, Fa.milestoneTitleLabel),
        'خوندن کتاب',
      );
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Fa.save));
      await tester.pumpAndSettle();

      expect(find.text('خوندن کتاب'), findsOneWidget);
      expect(find.text('۱۰۰٪'), findsOneWidget);
      milestones = await goals.listMilestones(goal.id);
      expect(milestones.single.isComplete, isTrue);

      // Delete from the card: no confirmation, SnackBar Undo.
      // Bounded pumps: pumpAndSettle would advance fake time past
      // the SnackBar's 6s while the reload spinner animates.
      await tester.scrollUntilVisible(
        find.text('خوندن کتاب'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('${Fa.delete} «خوندن کتاب»'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(Fa.milestoneDeletedMessage), findsOneWidget);
      expect(await goals.listMilestones(goal.id), isEmpty);

      await tester.tap(find.text(Fa.undoAction));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('خوندن کتاب'), findsOneWidget);
      milestones = await goals.listMilestones(goal.id);
      expect(milestones.single.title, 'خوندن کتاب');
      expect(milestones.single.isComplete, isTrue);
    });

    testWidgets('invalid milestone shows an honest error', (tester) async {
      final goals = GoalRepository(db);
      final goal = await goals.createGoal(title: 'هدف');
      final progress = await goals.progressFor(goal.id);
      await pumpPage(tester, GoalDetailPage(progress: progress));

      await tester.tap(find.text(Fa.addMilestone).first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, Fa.milestoneTitleLabel),
        'بدون مقدار',
      );
      await tester.tap(find.text(Fa.save));
      await tester.pumpAndSettle();
      expect(find.text(Fa.milestoneTargetInvalid), findsOneWidget);
      expect(await goals.listMilestones(goal.id), isEmpty);
    });
  });

  group('delete + undo UI in other modules', () {
    testWidgets('habit delete from menu, undo restores it', (tester) async {
      final habits = HabitRepository(db);
      final habit = await habits.createHabit(title: 'آب خوردن');
      await habits.checkIn(habit.id);
      await pumpPage(tester, const HabitsPage());
      expect(find.text('آب خوردن'), findsOneWidget);

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Fa.delete));
      await tester.pumpAndSettle();

      // Trim-compare: the localized habitDeletedMessage carries a
      // trailing space ('عادت حذف شد. ') while Fa's copy does not.
      expect(
        find.byWidgetPredicate(
          (w) => w is Text && w.data?.trim() == Fa.habitDeletedMessage,
        ),
        findsOneWidget,
      );
      expect(await habits.listHabits(), isEmpty);

      await tester.tap(find.text(Fa.undoAction));
      await tester.pumpAndSettle();
      expect(find.text('آب خوردن'), findsOneWidget);
      expect(await habits.checkedDays(habit.id), hasLength(1));
    });

    testWidgets('learning step delete, undo restores it', (tester) async {
      final learning = LearningRepository(db);
      final path = await learning.createPath(title: 'ژاپنی');
      await learning.addStep(pathId: path.id, title: 'هیراگانا');
      await pumpPage(tester, PathDetailPage(pathId: path.id));
      expect(find.text('هیراگانا'), findsOneWidget);

      // Bounded pumps (see the milestone delete test): settling
      // would run fake time past the SnackBar while reloading.
      await tester.scrollUntilVisible(
        find.text('هیراگانا'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.widgetWithText(CheckboxListTile, 'هیراگانا'),
          matching: find.byWidgetPredicate((w) => w is GardenIcon && w.icon == GardenIcons.deleteOutlined),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(Fa.stepDeletedMessage), findsOneWidget);
      expect(await learning.listSteps(path.id), isEmpty);

      await tester.tap(find.text(Fa.undoAction));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('هیراگانا'), findsOneWidget);
      expect(await learning.listSteps(path.id), hasLength(1));
    });
  });
}
