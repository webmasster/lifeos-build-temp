import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_locale.dart';
import '../../data/database/app_database.dart';
import 'learning_repository.dart';

/// Which section of the learning tab is shown: 0 = paths,
/// 1 = today's reviews, 2 = report cards.
final selectedLearningSectionProvider = StateProvider<int>((ref) => 0);

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  return LearningRepository(ref.watch(appDatabaseProvider));
});

/// Everything the learning tab renders, from real data only.
class LearningState {
  const LearningState({
    required this.paths,
    required this.dueReviews,
    required this.reportCards,
  });

  final List<LearningPath> paths;
  final List<DueReview> dueReviews;
  final List<PathReportCard> reportCards;
}

/// Loads learning data; seeds the Japanese pilot path once.
class LearningController extends StateNotifier<AsyncValue<LearningState>> {
  LearningController(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Ref _ref;

  Future<void> refresh() async {
    try {
      state = const AsyncValue.loading();
      final repo = _ref.read(learningRepositoryProvider);
      await repo.ensureJapanesePilotPath(_ref.read(appStringsProvider));
      final paths = await repo.listPaths();
      final due = await repo.dueReviews(DateTime.now());
      final cards = await repo.listReportCards();
      state = AsyncValue.data(
        LearningState(paths: paths, dueReviews: due, reportCards: cards),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<LearningPath> createPath(String title, String description) async {
    final path = await _ref
        .read(learningRepositoryProvider)
        .createPath(title: title, description: description);
    await refresh();
    return path;
  }

  Future<void> updatePath(LearningPath path) async {
    await _ref.read(learningRepositoryProvider).updatePath(path);
    await refresh();
  }

  Future<void> deletePath(String id) async {
    await _ref.read(learningRepositoryProvider).deletePath(id);
    await refresh();
  }

  /// Undo for [deletePath]: path + cascaded steps/questions back.
  Future<void> restorePath(String id) async {
    await _ref.read(learningRepositoryProvider).restorePath(id);
    await refresh();
  }
}

final learningControllerProvider =
    StateNotifierProvider<LearningController, AsyncValue<LearningState>>(
      (ref) => LearningController(ref),
    );
