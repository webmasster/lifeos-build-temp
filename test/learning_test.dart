import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/learning/learning_repository.dart';

Future<(AppDatabase, LearningRepository)> openRepos() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  return (db, LearningRepository(db));
}

void main() {
  group('v4 schema', () {
    test('learning tables exist after ensureReady', () async {
      final (db, _) = await openRepos();
      expect(await db.hasV4Schema(), isTrue);
      expect(await db.hasV3Schema(), isTrue);
    });

    test('ensureReady stays idempotent with v4', () async {
      final (db, repo) = await openRepos();
      await repo.createPath(title: 'فلاتر');
      await db.ensureReady();
      await db.ensureReady();
      expect((await repo.listPaths()).length, 1);
    });
  });

  group('path CRUD', () {
    test('create, read, update, delete', () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(
        title: 'ژاپنی',
        description: 'زبان ژاپنی',
      );
      expect(path.title, 'ژاپنی');
      expect(path.description, 'زبان ژاپنی');

      await repo.updatePath(
        path.copyWith(
          title: 'ژاپنی (دولینگو)',
          description: 'هر روز دولینگو',
        ),
      );
      final updated = await repo.getPath(path.id);
      expect(updated?.title, 'ژاپنی (دولینگو)');

      await repo.deletePath(path.id);
      expect(await repo.getPath(path.id), isNull);
    });

    test('invalid titles are rejected', () {
      expect(validatePathTitle(''), isNotNull);
      expect(validatePathTitle('  '), isNotNull);
      expect(validatePathTitle('ژاپنی'), isNull);
    });

    test('deleting a path removes its steps and questions', () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(title: 'ژاپنی');
      await repo.addStep(pathId: path.id, title: 'هیراگانا');
      await repo.addQuestion(
        pathId: path.id,
        question: '«ありがとう»؟',
        answer: 'ممنونم',
      );
      await repo.deletePath(path.id);
      expect(await repo.listSteps(path.id), isEmpty);
      expect(await repo.listQuestions(path.id), isEmpty);
    });
  });

  group('steps and progress', () {
    test('progress is computed from real completed steps', () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(title: 'ژاپنی');
      final s1 = await repo.addStep(pathId: path.id, title: 'هیراگانا');
      await repo.addStep(pathId: path.id, title: 'کاتاکانا');
      await repo.addStep(pathId: path.id, title: 'اعداد');
      await repo.setStepCompleted(s1.id, true);

      final card = await repo.reportCard(path.id);
      expect(card.totalSteps, 3);
      expect(card.completedSteps, 1);
      expect(card.fraction, closeTo(1 / 3, 0.001));

      await repo.setStepCompleted(s1.id, false);
      final card2 = await repo.reportCard(path.id);
      expect(card2.completedSteps, 0);
      expect(card2.fraction, 0);
    });

    test('completing a step schedules its first review 1 day later',
        () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(title: 'ژاپنی');
      final step = await repo.addStep(pathId: path.id, title: 'هیراگانا');
      final today = dayEpoch(DateTime.now());
      await repo.setStepCompleted(step.id, true);

      final steps = await repo.listSteps(path.id);
      expect(steps.first.nextReviewDay, today + 1);
      expect(steps.first.reviewLevel, 0);

      final due = await repo.dueReviews(DateTime.now());
      expect(due, isEmpty);
    });

    test('un-completing a step clears its review schedule', () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(title: 'ژاپنی');
      final step = await repo.addStep(pathId: path.id, title: 'هیراگانا');
      await repo.setStepCompleted(step.id, true);
      await repo.setStepCompleted(step.id, false);
      final steps = await repo.listSteps(path.id);
      expect(steps.first.nextReviewDay, isNull);
      expect(steps.first.completed, isFalse);
    });
  });

  group('spaced-repetition queue', () {
    test('markReviewDone advances the interval and records the review',
        () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(title: 'ژاپنی');
      final step = await repo.addStep(pathId: path.id, title: 'هیراگانا');
      final today = dayEpoch(DateTime.now());
      await repo.setStepCompleted(step.id, true);

      await repo.markReviewDone(step.id);
      final steps = await repo.listSteps(path.id);
      expect(steps.first.reviewLevel, 1);
      expect(steps.first.nextReviewDay, today + 3);

      final card = await repo.reportCard(path.id);
      expect(card.reviewsDone, 1);
    });

    test('dueReviews returns only steps due today or earlier', () async {
      final (db, repo) = await openRepos();
      final path = await repo.createPath(title: 'ژاپنی');
      final due = await repo.addStep(pathId: path.id, title: 'هیراگانا');
      final later = await repo.addStep(pathId: path.id, title: 'کاتاکانا');
      await repo.setStepCompleted(due.id, true);
      await repo.setStepCompleted(later.id, true);
      final today = dayEpoch(DateTime.now());

      // Both steps are scheduled for tomorrow; nothing is due yet.
      expect(await repo.dueReviews(DateTime.now()), isEmpty);

      // Move one step's review day to yesterday.
      await db.customStatement(
        'UPDATE path_steps SET next_review_day = ? WHERE id = ?',
        [today - 1, due.id],
      );
      final dueList = await repo.dueReviews(DateTime.now());
      expect(dueList.length, 1);
      expect(dueList.first.step.id, due.id);

      // After the review, it is no longer due.
      await repo.markReviewDone(due.id);
      expect(await repo.dueReviews(DateTime.now()), isEmpty);
    });
  });

  group('quiz attempts and report card', () {
    test('attempts are stored; best and last scores are reported',
        () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(title: 'ژاپنی');
      await repo.recordAttempt(pathId: path.id, score: 2, total: 4);
      await repo.recordAttempt(pathId: path.id, score: 3, total: 4);

      final card = await repo.reportCard(path.id);
      expect(card.quizAttempts, 2);
      expect(card.bestScore, 3);
      expect(card.bestTotal, 4);
      expect(card.lastScore, 3);
      expect(card.lastTotal, 4);
    });

    test('report card is honest on an empty path', () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(title: 'خالی');
      final card = await repo.reportCard(path.id);
      expect(card.totalSteps, 0);
      expect(card.completedSteps, 0);
      expect(card.fraction, 0);
      expect(card.quizAttempts, 0);
      expect(card.bestScore, isNull);
      expect(card.lastScore, isNull);
      expect(card.streakDays, 0);
    });
  });

  group('study log', () {
    test('logging twice in one day adds the minutes', () async {
      final (_, repo) = await openRepos();
      final path = await repo.createPath(title: 'ژاپنی (دولینگو)');
      await repo.logStudy(pathId: path.id, minutes: 10);
      await repo.logStudy(pathId: path.id, minutes: 5);

      final card = await repo.reportCard(path.id);
      expect(card.totalStudyMinutes, 15);
      expect(card.streakDays, 1);
    });
  });

  group('Japanese pilot path', () {
    test('seeds once with 8 starter steps and 3 starter questions',
        () async {
      final (_, repo) = await openRepos();
      await repo.ensureJapanesePilotPath();
      await repo.ensureJapanesePilotPath();

      final paths = await repo.listPaths();
      expect(paths.length, 1);
      expect(paths.first.title, 'ژاپنی (دولینگو)');

      final steps = await repo.listSteps(paths.first.id);
      expect(steps.length, 8);
      expect(steps.first.title, startsWith('هیراگانا'));

      final questions = await repo.listQuestions(paths.first.id);
      expect(questions.length, 3);
    });

    test('the pilot path is editable and deletable like any path',
        () async {
      final (_, repo) = await openRepos();
      await repo.ensureJapanesePilotPath();
      final paths = await repo.listPaths();
      await repo.updatePath(paths.first.copyWith(title: 'ژاپنی من'));
      expect((await repo.getPath(paths.first.id))?.title, 'ژاپنی من');
      await repo.deletePath(paths.first.id);
      expect(await repo.listPaths(), isEmpty);
    });
  });
}
