import 'package:drift/drift.dart';

import '../../core/context/coach_domain.dart';
import '../../core/learning/spaced_repetition.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_learning_coach.dart';
import '../../data/database/app_database.dart';
import '../tasks/task_repository.dart' show newLocalId;

/// A learning path (Phase 4): a user-defined sequence of steps.
/// Content is written by the user — this phase has no AI content.
class LearningPath {
  const LearningPath({
    required this.id,
    required this.title,
    required this.description,
    this.domain,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String description;

  /// Explicit domain (Super Core, Phase A — schema v8), or null
  /// when not classified yet. Never guessed from the title.
  final CoachDomain? domain;

  final DateTime createdAt;
  final DateTime updatedAt;

  LearningPath copyWith({
    String? title,
    String? description,
    CoachDomain? domain,
    bool clearDomain = false,
  }) {
    return LearningPath(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      domain: clearDomain ? null : (domain ?? this.domain),
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// One step (lesson) inside a path.
class PathStep {
  const PathStep({
    required this.id,
    required this.pathId,
    required this.title,
    required this.notes,
    required this.position,
    this.completedAt,
    required this.reviewLevel,
    this.nextReviewDay,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String pathId;
  final String title;
  final String notes;
  final int position;

  /// When the step was completed, or null when still open.
  final DateTime? completedAt;

  /// Spaced-repetition level (0..[maxReviewLevel]).
  final int reviewLevel;

  /// Day epoch the step is next due for review, or null.
  final int? nextReviewDay;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get completed => completedAt != null;
}

/// One user-written quiz question (question/answer pair).
class QuizQuestionItem {
  const QuizQuestionItem({
    required this.id,
    required this.pathId,
    required this.question,
    required this.answer,
    required this.position,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String pathId;
  final String question;
  final String answer;
  final int position;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// One stored quiz attempt (score out of [total]).
class QuizAttemptItem {
  const QuizAttemptItem({
    required this.id,
    required this.pathId,
    required this.score,
    required this.total,
    required this.createdAt,
  });

  final String id;
  final String pathId;
  final int score;
  final int total;
  final DateTime createdAt;
}

/// One manual study session log (e.g. a Duolingo session).
class StudyLogItem {
  const StudyLogItem({
    required this.id,
    required this.pathId,
    required this.dayEpoch,
    required this.minutes,
    required this.createdAt,
  });

  final String id;
  final String pathId;
  final int dayEpoch;
  final int minutes;
  final DateTime createdAt;
}

/// A step that is due for review, with its path title for display.
class DueReview {
  const DueReview({required this.step, required this.pathTitle});

  final PathStep step;
  final String pathTitle;
}

/// Report card (کارنامه) for one path — all numbers computed from
/// real data, never stored or invented.
class PathReportCard {
  const PathReportCard({
    required this.path,
    required this.totalSteps,
    required this.completedSteps,
    required this.reviewsDone,
    required this.quizAttempts,
    required this.bestScore,
    required this.bestTotal,
    required this.lastScore,
    required this.lastTotal,
    required this.streakDays,
    required this.totalStudyMinutes,
  });

  final LearningPath path;
  final int totalSteps;
  final int completedSteps;
  final int reviewsDone;
  final int quizAttempts;
  final int? bestScore;
  final int? bestTotal;
  final int? lastScore;
  final int? lastTotal;
  final int streakDays;
  final int totalStudyMinutes;

  double get fraction => totalSteps == 0 ? 0.0 : completedSteps / totalSteps;
}

String? validatePathTitle(
  String title, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  if (title.trim().isEmpty) return strings.lcValidatePathTitle;
  return null;
}

String? validateStepTitle(
  String title, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  if (title.trim().isEmpty) return strings.lcValidateStepTitle;
  return null;
}

String? validateQuizQuestion(
  String question,
  String answer, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  if (question.trim().isEmpty) return strings.lcValidateQuestion;
  if (answer.trim().isEmpty) return strings.lcValidateAnswer;
  return null;
}

LearningPath _pathFromRow(QueryRow row) {
  return LearningPath(
    id: row.read<String>('id'),
    title: row.read<String>('title'),
    description: row.read<String>('description'),
    domain: CoachDomainData.fromStorage(row.readNullable<String>('domain')),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

PathStep _stepFromRow(QueryRow row) {
  final completedMs = row.readNullable<int>('completed_at');
  final nextDay = row.readNullable<int>('next_review_day');
  return PathStep(
    id: row.read<String>('id'),
    pathId: row.read<String>('path_id'),
    title: row.read<String>('title'),
    notes: row.read<String>('notes'),
    position: row.read<int>('position'),
    completedAt: completedMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(completedMs),
    reviewLevel: row.read<int>('review_level'),
    nextReviewDay: nextDay,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

QuizQuestionItem _questionFromRow(QueryRow row) {
  return QuizQuestionItem(
    id: row.read<String>('id'),
    pathId: row.read<String>('path_id'),
    question: row.read<String>('question'),
    answer: row.read<String>('answer'),
    position: row.read<int>('position'),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

/// Learning persistence on the Drift v4 tables. All queries exclude
/// soft-deleted rows.
class LearningRepository {
  LearningRepository(this._db);

  final AppDatabase _db;

  static const String _pilotSeedKey = 'japanese_pilot_seeded';

  // ---------- Paths ----------

  Future<List<LearningPath>> listPaths() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM learning_paths WHERE deleted_at IS NULL '
          'ORDER BY created_at ASC',
        )
        .get();
    return rows.map(_pathFromRow).toList();
  }

  Future<LearningPath?> getPath(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM learning_paths WHERE id = ? '
          'AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _pathFromRow(rows.first);
  }

  Future<LearningPath> createPath({
    required String title,
    String description = '',
  }) async {
    final error = validatePathTitle(title);
    if (error != null) throw ArgumentError(error);
    final now = DateTime.now();
    final path = LearningPath(
      id: newLocalId(),
      title: title.trim(),
      description: description.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO learning_paths (id, title, description, created_at, '
      'updated_at, deleted_at) VALUES (?, ?, ?, ?, ?, NULL)',
      variables: [
        Variable.withString(path.id),
        Variable.withString(path.title),
        Variable.withString(path.description),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return path;
  }

  Future<void> updatePath(LearningPath path) async {
    final error = validatePathTitle(path.title);
    if (error != null) throw ArgumentError(error);
    await _db.customUpdate(
      'UPDATE learning_paths SET title = ?, description = ?, '
      'updated_at = ? WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(path.title.trim()),
        Variable.withString(path.description.trim()),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(path.id),
      ],
    );
  }

  Future<void> deletePath(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customUpdate(
      'UPDATE learning_paths SET deleted_at = ? WHERE id = ?',
      variables: [Variable.withInt(now), Variable.withString(id)],
    );
    // Cascade the soft-delete to the path's own children, so a
    // deleted path leaves no orphaned steps or questions behind.
    // Attempts and study/review logs are history tied to the path
    // and are only reachable through it, so they are left as-is.
    await _db.customUpdate(
      'UPDATE path_steps SET deleted_at = ? WHERE path_id = ? '
      'AND deleted_at IS NULL',
      variables: [Variable.withInt(now), Variable.withString(id)],
    );
    await _db.customUpdate(
      'UPDATE quiz_questions SET deleted_at = ? WHERE path_id = ? '
      'AND deleted_at IS NULL',
      variables: [Variable.withInt(now), Variable.withString(id)],
    );
  }

  /// Undo for [deletePath]: un-soft-deletes the path and exactly
  /// the steps/questions its cascade took with it. The cascade
  /// stamps every row it touches with one shared deleted_at, so
  /// children carrying that same stamp are the cascade's — steps
  /// or questions deleted individually earlier keep their own
  /// (different) stamp and stay deleted.
  Future<void> restorePath(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT deleted_at FROM learning_paths WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return;
    final deletedAt = rows.first.readNullable<int>('deleted_at');
    await _db.transaction(() async {
      await _db.customUpdate(
        'UPDATE learning_paths SET deleted_at = NULL WHERE id = ?',
        variables: [Variable.withString(id)],
      );
      if (deletedAt == null) return;
      await _db.customUpdate(
        'UPDATE path_steps SET deleted_at = NULL WHERE path_id = ? '
        'AND deleted_at = ?',
        variables: [Variable.withString(id), Variable.withInt(deletedAt)],
      );
      await _db.customUpdate(
        'UPDATE quiz_questions SET deleted_at = NULL WHERE path_id = ? '
        'AND deleted_at = ?',
        variables: [Variable.withString(id), Variable.withInt(deletedAt)],
      );
    });
  }

  // ---------- Steps ----------

  Future<List<PathStep>> listSteps(String pathId) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM path_steps WHERE path_id = ? '
          'AND deleted_at IS NULL ORDER BY position ASC, created_at ASC',
          variables: [Variable.withString(pathId)],
        )
        .get();
    return rows.map(_stepFromRow).toList();
  }

  Future<PathStep> addStep({
    required String pathId,
    required String title,
    String notes = '',
  }) async {
    final error = validateStepTitle(title);
    if (error != null) throw ArgumentError(error);
    final steps = await listSteps(pathId);
    final now = DateTime.now();
    final step = PathStep(
      id: newLocalId(),
      pathId: pathId,
      title: title.trim(),
      notes: notes.trim(),
      position: steps.length,
      reviewLevel: 0,
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO path_steps (id, path_id, title, notes, position, '
      'completed_at, review_level, next_review_day, created_at, '
      'updated_at, deleted_at) VALUES (?, ?, ?, ?, ?, NULL, 0, NULL, '
      '?, ?, NULL)',
      variables: [
        Variable.withString(step.id),
        Variable.withString(step.pathId),
        Variable.withString(step.title),
        Variable.withString(step.notes),
        Variable.withInt(step.position),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return step;
  }

  Future<void> updateStep(PathStep step) async {
    final error = validateStepTitle(step.title);
    if (error != null) throw ArgumentError(error);
    await _db.customUpdate(
      'UPDATE path_steps SET title = ?, notes = ?, updated_at = ? '
      'WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(step.title.trim()),
        Variable.withString(step.notes.trim()),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(step.id),
      ],
    );
  }

  Future<void> deleteStep(String id) async {
    await _db.customUpdate(
      'UPDATE path_steps SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Undo for [deleteStep]: the exact same step row comes back,
  /// review schedule included.
  Future<void> restoreStep(String id) async {
    await _db.customUpdate(
      'UPDATE path_steps SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  /// Marks a step complete: first review is due after 1 day
  /// (review level 0). Un-completing clears the review schedule.
  Future<void> setStepCompleted(String stepId, bool completed) async {
    final now = DateTime.now();
    final today = _dayEpoch(now);
    if (completed) {
      await _db.customUpdate(
        'UPDATE path_steps SET completed_at = ?, review_level = 0, '
        'next_review_day = ?, updated_at = ? WHERE id = ? '
        'AND deleted_at IS NULL',
        variables: [
          Variable.withInt(now.millisecondsSinceEpoch),
          Variable.withInt(nextReviewDay(today, 0)),
          Variable.withInt(now.millisecondsSinceEpoch),
          Variable.withString(stepId),
        ],
      );
    } else {
      await _db.customUpdate(
        'UPDATE path_steps SET completed_at = NULL, review_level = 0, '
        'next_review_day = NULL, updated_at = ? WHERE id = ? '
        'AND deleted_at IS NULL',
        variables: [
          Variable.withInt(now.millisecondsSinceEpoch),
          Variable.withString(stepId),
        ],
      );
    }
  }

  /// Steps due for review today (or overdue), across all paths.
  Future<List<DueReview>> dueReviews(DateTime now) async {
    final today = _dayEpoch(now);
    final rows = await _db
        .customSelect(
          'SELECT s.*, p.title AS path_title FROM path_steps s '
          'JOIN learning_paths p ON p.id = s.path_id '
          'WHERE s.deleted_at IS NULL AND p.deleted_at IS NULL '
          'AND s.completed_at IS NOT NULL '
          'AND s.next_review_day IS NOT NULL '
          'AND s.next_review_day <= ? '
          'ORDER BY s.next_review_day ASC',
          variables: [Variable.withInt(today)],
        )
        .get();
    return rows
        .map(
          (r) => DueReview(
            step: _stepFromRow(r),
            pathTitle: r.read<String>('path_title'),
          ),
        )
        .toList();
  }

  /// Records a completed review: logs it and advances the step to
  /// the next interval.
  Future<void> markReviewDone(String stepId) async {
    final rows = await _db
        .customSelect(
          'SELECT review_level FROM path_steps WHERE id = ? '
          'AND deleted_at IS NULL',
          variables: [Variable.withString(stepId)],
        )
        .get();
    if (rows.isEmpty) return;
    final level = rows.first.read<int>('review_level');
    final now = DateTime.now();
    final today = _dayEpoch(now);
    final nextLevel = advanceReviewLevel(level);
    await _db.customInsert(
      'INSERT INTO review_logs (id, step_id, day_epoch, created_at) '
      'VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(newLocalId()),
        Variable.withString(stepId),
        Variable.withInt(today),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    await _db.customUpdate(
      'UPDATE path_steps SET review_level = ?, next_review_day = ?, '
      'updated_at = ? WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withInt(nextLevel),
        Variable.withInt(nextReviewDayAfterReview(today, level)),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withString(stepId),
      ],
    );
  }

  // ---------- Quiz ----------

  Future<List<QuizQuestionItem>> listQuestions(String pathId) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM quiz_questions WHERE path_id = ? '
          'AND deleted_at IS NULL ORDER BY position ASC, created_at ASC',
          variables: [Variable.withString(pathId)],
        )
        .get();
    return rows.map(_questionFromRow).toList();
  }

  Future<QuizQuestionItem> addQuestion({
    required String pathId,
    required String question,
    required String answer,
  }) async {
    final error = validateQuizQuestion(question, answer);
    if (error != null) throw ArgumentError(error);
    final questions = await listQuestions(pathId);
    final now = DateTime.now();
    final item = QuizQuestionItem(
      id: newLocalId(),
      pathId: pathId,
      question: question.trim(),
      answer: answer.trim(),
      position: questions.length,
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO quiz_questions (id, path_id, question, answer, '
      'position, created_at, updated_at, deleted_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, NULL)',
      variables: [
        Variable.withString(item.id),
        Variable.withString(item.pathId),
        Variable.withString(item.question),
        Variable.withString(item.answer),
        Variable.withInt(item.position),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return item;
  }

  Future<void> deleteQuestion(String id) async {
    await _db.customUpdate(
      'UPDATE quiz_questions SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Undo for [deleteQuestion]: the exact same question row
  /// comes back.
  Future<void> restoreQuestion(String id) async {
    await _db.customUpdate(
      'UPDATE quiz_questions SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  Future<QuizAttemptItem> recordAttempt({
    required String pathId,
    required int score,
    required int total,
  }) async {
    final now = DateTime.now();
    final attempt = QuizAttemptItem(
      id: newLocalId(),
      pathId: pathId,
      score: score,
      total: total,
      createdAt: now,
    );
    await _db.customInsert(
      'INSERT INTO quiz_attempts (id, path_id, score, total, '
      'created_at) VALUES (?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(attempt.id),
        Variable.withString(attempt.pathId),
        Variable.withInt(score),
        Variable.withInt(total),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return attempt;
  }

  Future<List<QuizAttemptItem>> listAttempts(String pathId) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM quiz_attempts WHERE path_id = ? '
          'ORDER BY created_at DESC, rowid DESC',
          variables: [Variable.withString(pathId)],
        )
        .get();
    return rows
        .map(
          (r) => QuizAttemptItem(
            id: r.read<String>('id'),
            pathId: r.read<String>('path_id'),
            score: r.read<int>('score'),
            total: r.read<int>('total'),
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('created_at'),
            ),
          ),
        )
        .toList();
  }

  // ---------- Study logs ----------

  /// Logs a manual study session (e.g. Duolingo). Minutes add up
  /// when the same path already has a log for the day.
  Future<void> logStudy({
    required String pathId,
    required int minutes,
    DateTime? day,
    AppStrings strings = const AppStrings(AppLanguage.fa),
  }) async {
    if (minutes <= 0) throw ArgumentError(strings.lcStudyMinutesPositive);
    final now = DateTime.now();
    final epoch = _dayEpoch(day ?? now);
    final existing = await _db
        .customSelect(
          'SELECT id, minutes FROM study_logs WHERE path_id = ? '
          'AND day_epoch = ?',
          variables: [Variable.withString(pathId), Variable.withInt(epoch)],
        )
        .get();
    if (existing.isEmpty) {
      await _db.customInsert(
        'INSERT INTO study_logs (id, path_id, day_epoch, minutes, '
        'created_at) VALUES (?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(newLocalId()),
          Variable.withString(pathId),
          Variable.withInt(epoch),
          Variable.withInt(minutes),
          Variable.withInt(now.millisecondsSinceEpoch),
        ],
      );
    } else {
      final row = existing.first;
      await _db.customUpdate(
        'UPDATE study_logs SET minutes = ? WHERE id = ?',
        variables: [
          Variable.withInt(row.read<int>('minutes') + minutes),
          Variable.withString(row.read<String>('id')),
        ],
      );
    }
  }

  Future<Set<int>> studyDays(String pathId) async {
    final rows = await _db
        .customSelect(
          'SELECT day_epoch FROM study_logs WHERE path_id = ?',
          variables: [Variable.withString(pathId)],
        )
        .get();
    return rows.map((r) => r.read<int>('day_epoch')).toSet();
  }

  // ---------- Report card ----------

  Future<PathReportCard> reportCard(
    String pathId, [
    AppStrings strings = const AppStrings(AppLanguage.fa),
  ]) async {
    final path = await getPath(pathId);
    if (path == null) throw ArgumentError(strings.lcPathNotFound);
    final steps = await listSteps(pathId);
    final completed = steps.where((s) => s.completed).length;
    final reviewRows = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM review_logs r '
          'JOIN path_steps s ON s.id = r.step_id '
          'WHERE s.path_id = ? AND s.deleted_at IS NULL',
          variables: [Variable.withString(pathId)],
        )
        .getSingle();
    final attempts = await listAttempts(pathId);
    int? bestScore;
    int? bestTotal;
    for (final a in attempts) {
      if (bestScore == null ||
          a.score * (bestTotal ?? 1) > bestScore * a.total) {
        bestScore = a.score;
        bestTotal = a.total;
      }
    }
    final activity = <int>{};
    activity.addAll(await studyDays(pathId));
    for (final s in steps) {
      if (s.completedAt != null) {
        activity.add(_dayEpoch(s.completedAt!));
      }
    }
    final reviewDays = await _db
        .customSelect(
          'SELECT DISTINCT day_epoch FROM review_logs r '
          'JOIN path_steps s ON s.id = r.step_id '
          'WHERE s.path_id = ? AND s.deleted_at IS NULL',
          variables: [Variable.withString(pathId)],
        )
        .get();
    activity.addAll(reviewDays.map((r) => r.read<int>('day_epoch')));
    final minutesRows = await _db
        .customSelect(
          'SELECT COALESCE(SUM(minutes), 0) AS m FROM study_logs '
          'WHERE path_id = ?',
          variables: [Variable.withString(pathId)],
        )
        .getSingle();
    return PathReportCard(
      path: path,
      totalSteps: steps.length,
      completedSteps: completed,
      reviewsDone: reviewRows.read<int>('c'),
      quizAttempts: attempts.length,
      bestScore: bestScore,
      bestTotal: bestTotal,
      lastScore: attempts.isEmpty ? null : attempts.first.score,
      lastTotal: attempts.isEmpty ? null : attempts.first.total,
      streakDays: learningStreakDays(activity, DateTime.now()),
      totalStudyMinutes: minutesRows.read<int>('m'),
    );
  }

  Future<List<PathReportCard>> listReportCards() async {
    final paths = await listPaths();
    final result = <PathReportCard>[];
    for (final p in paths) {
      result.add(await reportCard(p.id));
    }
    return result;
  }

  /// Last activity day (study log, completed step or review) for a
  /// path, or null when there is none. Used by the specialist
  /// coaches (learning / language / technical / music).
  Future<int?> lastActivityDay(String pathId) async {
    final days = <int>{};
    days.addAll(await studyDays(pathId));
    final steps = await listSteps(pathId);
    for (final s in steps) {
      if (s.completedAt != null) {
        days.add(_dayEpoch(s.completedAt!));
      }
    }
    final reviewDays = await _db
        .customSelect(
          'SELECT DISTINCT day_epoch FROM review_logs r '
          'JOIN path_steps s ON s.id = r.step_id '
          'WHERE s.path_id = ? AND s.deleted_at IS NULL',
          variables: [Variable.withString(pathId)],
        )
        .get();
    days.addAll(reviewDays.map((r) => r.read<int>('day_epoch')));
    if (days.isEmpty) return null;
    return days.reduce((a, b) => a > b ? a : b);
  }

  // ---------- Japanese pilot path ----------

  /// Seeds the starter Japanese (Duolingo) path once. The path is a
  /// plain editable path afterwards: the user can edit or delete it
  /// like any path they create. Returns the path, or null when it
  /// was already seeded.
  Future<LearningPath?> ensureJapanesePilotPath([
    AppStrings strings = const AppStrings(AppLanguage.fa),
  ]) async {
    final seeded = await _db
        .customSelect(
          "SELECT value FROM settings WHERE key = ?",
          variables: [Variable.withString(_pilotSeedKey)],
        )
        .get();
    if (seeded.isNotEmpty) return null;
    // Seeded once, in the language selected at seed time; the
    // stored rows are then ordinary user content (editable).
    final path = await createPath(
      title: strings.lcSeedPathTitle,
      description: strings.lcSeedPathDesc,
    );
    final steps = <String>[
      strings.lcSeedStep1,
      strings.lcSeedStep2,
      strings.lcSeedStep3,
      strings.lcSeedStep4,
      strings.lcSeedStep5,
      strings.lcSeedStep6,
      strings.lcSeedStep7,
      strings.lcSeedStep8,
    ];
    for (final title in steps) {
      await addStep(pathId: path.id, title: title);
    }
    final questions = <(String, String)>[
      (strings.lcSeedQ1, strings.lcSeedA1),
      (strings.lcSeedQ2, strings.lcSeedA2),
      (strings.lcSeedQ3, strings.lcSeedA3),
    ];
    for (final (q, a) in questions) {
      await addQuestion(pathId: path.id, question: q, answer: a);
    }
    await _db.customInsert(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      variables: [Variable.withString(_pilotSeedKey), Variable.withString('1')],
    );
    return path;
  }

  int _dayEpoch(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return day.difference(DateTime(1970, 1, 1)).inDays;
  }
}
