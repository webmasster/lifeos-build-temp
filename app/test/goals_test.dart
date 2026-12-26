import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/coach/coach_repository.dart';
import 'package:personal_life_os/features/goals/goal_repository.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';

Future<(AppDatabase, GoalRepository, TaskRepository, CoachRepository)>
    openRepos() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  return (db, GoalRepository(db), TaskRepository(db), CoachRepository(db));
}

void main() {
  group('v3 schema', () {
    test('coach tables and task columns exist after ensureReady', () async {
      final (db, _, _, _) = await openRepos();
      expect(await db.hasV3Schema(), isTrue);
      expect(await db.hasV2Schema(), isTrue);
    });

    test('ensureReady stays idempotent with v3', () async {
      final (db, goals, _, _) = await openRepos();
      await goals.createGoal(title: 'یادگیری ژاپنی');
      await db.ensureReady();
      await db.ensureReady();
      expect((await goals.listGoals()).length, 1);
    });
  });

  group('goal repository CRUD', () {
    test('create, read, update, soft-delete', () async {
      final (_, goals, _, _) = await openRepos();
      final goal = await goals.createGoal(
        title: 'یادگیری ژاپنی',
        targetDate: DateTime(2026, 12, 20),
      );
      expect(goal.title, 'یادگیری ژاپنی');

      final read = await goals.getGoal(goal.id);
      expect(read?.targetDate, DateTime(2026, 12, 20));

      await goals.updateGoal(goal.copyWith(title: 'ژاپنی N5'));
      expect(
        (await goals.getGoal(goal.id))?.title,
        'ژاپنی N5',
      );

      await goals.deleteGoal(goal.id);
      expect(await goals.listGoals(), isEmpty);
      expect(await goals.getGoal(goal.id), isNull);
    });

    test('empty title is rejected', () async {
      final (_, goals, _, _) = await openRepos();
      expect(
        () => goals.createGoal(title: '   '),
        throwsArgumentError,
      );
    });
  });

  group('goal progress from linked tasks', () {
    test('progress is computed from real tasks, never stored', () async {
      final (_, goals, tasks, _) = await openRepos();
      final goal = await goals.createGoal(title: 'خواندن');
      var progress = await goals.progressFor(goal.id);
      expect(progress.totalTasks, 0);
      expect(progress.fraction, 0.0);
      expect(progress.isComplete, isFalse);

      final t1 = await tasks.createTask(
        title: 'کتاب ۱',
        goalId: goal.id,
      );
      await tasks.createTask(title: 'کتاب ۲', goalId: goal.id);
      await tasks.createTask(title: 'بدون هدف');
      progress = await goals.progressFor(goal.id);
      expect(progress.totalTasks, 2);
      expect(progress.completedTasks, 0);
      expect(progress.fraction, 0.0);

      await tasks.toggleComplete(t1);
      progress = await goals.progressFor(goal.id);
      expect(progress.completedTasks, 1);
      expect(progress.fraction, 0.5);

      final t2 = (await tasks.tasksForGoal(goal.id))
          .firstWhere((t) => t.title == 'کتاب ۲');
      await tasks.toggleComplete(t2);
      progress = await goals.progressFor(goal.id);
      expect(progress.fraction, 1.0);
      expect(progress.isComplete, isTrue);
    });

    test('tasksForGoal only returns linked live tasks', () async {
      final (_, goals, tasks, _) = await openRepos();
      final goal = await goals.createGoal(title: 'ورزش');
      final linked = await tasks.createTask(
        title: 'دویدن',
        goalId: goal.id,
      );
      await tasks.createTask(title: 'دیگر');
      await tasks.deleteTask(linked.id);
      expect(await tasks.tasksForGoal(goal.id), isEmpty);
    });

    test('estimated minutes round-trip through the repository',
        () async {
      final (_, _, tasks, _) = await openRepos();
      final created = await tasks.createTask(
        title: 'تمرین',
        estimatedMinutes: 45,
      );
      final read = await tasks.getTask(created.id);
      expect(read?.estimatedMinutes, 45);
      await tasks.updateTask(
        created.copyWith(clearEstimatedMinutes: true),
      );
      expect(
        (await tasks.getTask(created.id))?.estimatedMinutes,
        isNull,
      );
    });
  });

  group('coach repository: sessions + feedback', () {
    test('recordSession is idempotent per day and type', () async {
      final (_, _, _, repo) = await openRepos();
      await repo.recordSession('morning', 'خلاصه');
      await repo.recordSession('morning', 'خلاصه دوباره');
      await repo.recordSession('evening', 'خلاصه عصر');
      final held = await repo.sessionsHeldLast7Days();
      expect(held['morning'], 1);
      expect(held['evening'], 1);
      expect(await repo.sessionCountLast7Days(), 2);
    });

    test('feedback: dismiss then accept overwrites, counts work',
        () async {
      final (_, _, _, repo) = await openRepos();
      await repo.recordFeedback(
        'overload_1',
        action: 'dismissed',
      );
      expect(
        await repo.feedbackForToday('overload_1'),
        'dismissed',
      );
      await repo.recordFeedback('overload_1', action: 'accepted');
      expect(
        await repo.feedbackForToday('overload_1'),
        'accepted',
      );
      await repo.recordFeedback('habit_2', action: 'dismissed');
      final counts = await repo.feedbackCountsLast7Days();
      expect(counts.accepted, 1);
      expect(counts.dismissed, 1);
      expect(await repo.feedbackForToday('missing'), isNull);
    });
  });
}
