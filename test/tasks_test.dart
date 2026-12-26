import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/task_logic.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';

Future<TaskRepository> openRepo() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  return TaskRepository(db);
}

void main() {
  group('overdue detection', () {
    test('due yesterday, not completed -> overdue', () {
      final yesterday =
          DateTime.now().subtract(const Duration(days: 1));
      expect(
        isOverdue(dueAt: yesterday, completed: false),
        isTrue,
      );
    });

    test('due yesterday but completed -> not overdue', () {
      final yesterday =
          DateTime.now().subtract(const Duration(days: 1));
      expect(
        isOverdue(dueAt: yesterday, completed: true),
        isFalse,
      );
    });

    test('no due date -> never overdue', () {
      expect(isOverdue(dueAt: null, completed: false), isFalse);
    });

    test('due today -> not overdue', () {
      expect(
        isOverdue(dueAt: DateTime.now(), completed: false),
        isFalse,
      );
    });
  });

  group('task repository CRUD', () {
    test('create, read, update, soft-delete', () async {
      final repo = await openRepo();
      final task = await repo.createTask(title: 'خواندن ۲۰ صفحه');
      expect(task.title, 'خواندن ۲۰ صفحه');
      expect(task.dueAt, isNull); // NULL must stay NULL, not epoch.
      expect(task.completed, isFalse);

      final read = await repo.getTask(task.id);
      expect(read?.title, 'خواندن ۲۰ صفحه');
      expect(read?.dueAt, isNull);

      final updated = task.copyWith(title: 'خواندن ۳۰ صفحه');
      await repo.updateTask(updated);
      expect((await repo.getTask(task.id))?.title, 'خواندن ۳۰ صفحه');

      await repo.deleteTask(task.id);
      expect(await repo.getTask(task.id), isNull);
      expect(await repo.listTasks(), isEmpty);
    });

    test('empty title is rejected', () async {
      final repo = await openRepo();
      await expectLater(
        repo.createTask(title: '   '),
        throwsArgumentError,
      );
    });

    test('toggleComplete sets and clears completedAt', () async {
      final repo = await openRepo();
      final task = await repo.createTask(title: 'ورزش');
      final done = await repo.toggleComplete(task);
      expect(done.completed, isTrue);
      expect(done.completedAt, isNotNull);
      final undone = await repo.toggleComplete(done);
      expect(undone.completed, isFalse);
      expect(undone.completedAt, isNull);
    });

    test('null due date stays null after round-trip', () async {
      final repo = await openRepo();
      final task = await repo.createTask(
        title: 'بدون تاریخ',
        dueAt: null,
      );
      final read = await repo.getTask(task.id);
      expect(read?.dueAt, isNull);
    });

    test('tasksDueOn returns only that day', () async {
      final repo = await openRepo();
      final today = DateTime.now();
      final tomorrow = today.add(const Duration(days: 1));
      await repo.createTask(
        title: 'امروز',
        dueAt: DateTime(today.year, today.month, today.day, 9),
      );
      await repo.createTask(
        title: 'فردا',
        dueAt: DateTime(
          tomorrow.year,
          tomorrow.month,
          tomorrow.day,
          9,
        ),
      );
      await repo.createTask(title: 'بدون تاریخ');
      final dueToday = await repo.tasksDueOn(today);
      expect(dueToday.map((t) => t.title), ['امروز']);
      final busy = await repo.daysWithTasks(
        DateTime(today.year, today.month, today.day),
        DateTime(tomorrow.year, tomorrow.month, tomorrow.day)
            .add(const Duration(days: 1)),
      );
      expect(busy.length, 2);
    });

    test('overdue tasks sort first, then by due time', () async {
      final repo = await openRepo();
      final now = DateTime.now();
      await repo.createTask(
        title: 'آینده',
        dueAt: now.add(const Duration(days: 2)),
      );
      await repo.createTask(
        title: 'عقب‌افتاده',
        dueAt: now.subtract(const Duration(days: 1)),
      );
      await repo.createTask(title: 'بدون تاریخ');
      final tasks = await repo.listTasks();
      expect(tasks.first.title, 'عقب‌افتاده');
      expect(tasks.last.title, 'بدون تاریخ');
    });

    test('projects: create, assign, rename, delete', () async {
      final repo = await openRepo();
      final project = await repo.createProject(
        name: 'خانه',
        colorIndex: 1,
      );
      final task = await repo.createTask(
        title: 'تمیز کردن',
        projectId: project.id,
      );
      expect((await repo.getTask(task.id))?.projectId, project.id);

      await repo.renameProject(project, 'خانه و خانواده');
      final projects = await repo.listProjects();
      expect(projects.single.name, 'خانه و خانواده');

      await repo.deleteProject(project.id);
      expect(await repo.listProjects(), isEmpty);
      // The task survives; it just loses its project listing.
      expect(await repo.getTask(task.id), isNotNull);
    });
  });

  test('validateTaskTitle', () {
    expect(validateTaskTitle('  '), isNotNull);
    expect(validateTaskTitle('کار'), isNull);
  });
}
