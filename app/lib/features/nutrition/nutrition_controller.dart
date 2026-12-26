import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logic/dates.dart';
import '../../core/nutrition/nutrition_logic.dart';
import '../../data/database/app_database.dart';
import 'nutrition_repository.dart';

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return NutritionRepository(ref.watch(appDatabaseProvider));
});

/// Which section of the nutrition tab is shown: 0 = today,
/// 1 = weight & water.
final selectedNutritionSectionProvider = StateProvider<int>((ref) => 0);

/// Everything the nutrition tab renders, from real data only.
class NutritionState {
  const NutritionState({
    required this.today,
    required this.totals,
    required this.targets,
    required this.waterMlToday,
    required this.latestWeight,
    required this.weightTrend,
    required this.foodCount,
  });

  /// Today's food logs, in time order.
  final List<FoodLog> today;

  /// Today's totals (calories + macros from real logs).
  final DailyTotals totals;

  /// Manual targets (all nullable — no invented numbers).
  final NutritionTargets targets;

  /// Millilitres of water logged today.
  final int waterMlToday;

  /// Most recent weight entry, or null when none exists.
  final WeightLog? latestWeight;

  /// 7-day moving average trend.
  final List<({int dayEpoch, double average})> weightTrend;

  /// Number of foods in the local database.
  final int foodCount;

  int get waterTargetMl =>
      targets.waterMl ?? NutritionRepository.defaultWaterTargetMl;

  double? get waterProgressValue => waterProgress(waterMlToday, waterTargetMl);

  double? get kcalProgressValue => totals.progress(targets.kcal);

  double? get latestTrendAverage =>
      weightTrend.isEmpty ? null : weightTrend.last.average;

  double? get weightChangeThisWeek =>
      weeklyWeightChange(weightTrend, dayEpoch(DateTime.now()));
}

/// Loads nutrition data; seeds the food database once.
class NutritionController extends StateNotifier<AsyncValue<NutritionState>> {
  NutritionController(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Ref _ref;

  Future<void> refresh() async {
    try {
      final repo = _ref.read(nutritionRepositoryProvider);
      await repo.ensureSeedFoods();
      final now = DateTime.now();
      final todayEpoch = dayEpoch(now);
      final today = await repo.listLogsForDay(todayEpoch);
      final totals = await repo.dailyTotals(todayEpoch);
      final targets = await repo.targets();
      final waterMlToday = await repo.waterToday(todayEpoch);
      final latestWeight = await repo.latestWeight();
      final trend = await repo.weightTrend(now);
      final foodCount = await repo.foodCount();
      state = AsyncValue.data(
        NutritionState(
          today: today,
          totals: totals,
          targets: targets,
          waterMlToday: waterMlToday,
          latestWeight: latestWeight,
          weightTrend: trend,
          foodCount: foodCount,
        ),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<FoodLog> logFood({
    required String foodId,
    required double amountGrams,
    required String meal,
    required DateTime eatenAt,
    String? note,
  }) async {
    final log = await _ref
        .read(nutritionRepositoryProvider)
        .logFood(
          foodId: foodId,
          amountGrams: amountGrams,
          meal: meal,
          eatenAt: eatenAt,
          note: note,
        );
    await refresh();
    return log;
  }

  Future<void> deleteLog(String id) async {
    await _ref.read(nutritionRepositoryProvider).deleteLog(id);
    await refresh();
  }

  /// Undo for [deleteLog].
  Future<void> restoreLog(String id) async {
    await _ref.read(nutritionRepositoryProvider).restoreLog(id);
    await refresh();
  }

  Future<Food> addCustomFood({
    required String name,
    required String category,
    required double kcalPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatPer100g,
    double? fiberPer100g,
    double? sodiumMgPer100g,
    double? pieceGrams,
  }) async {
    final food = await _ref
        .read(nutritionRepositoryProvider)
        .addCustomFood(
          name: name,
          category: category,
          kcalPer100g: kcalPer100g,
          proteinPer100g: proteinPer100g,
          carbsPer100g: carbsPer100g,
          fatPer100g: fatPer100g,
          fiberPer100g: fiberPer100g,
          sodiumMgPer100g: sodiumMgPer100g,
          pieceGrams: pieceGrams,
        );
    await refresh();
    return food;
  }

  Future<bool> deleteFood(String id) async {
    final ok = await _ref.read(nutritionRepositoryProvider).deleteFood(id);
    await refresh();
    return ok;
  }

  /// Undo for [deleteFood].
  Future<void> restoreFood(String id) async {
    await _ref.read(nutritionRepositoryProvider).restoreFood(id);
    await refresh();
  }

  Future<void> logWeight({required double weightKg, String? note}) async {
    await _ref
        .read(nutritionRepositoryProvider)
        .logWeight(day: DateTime.now(), weightKg: weightKg, note: note);
    await refresh();
  }

  Future<void> addWater(int ml) async {
    await _ref
        .read(nutritionRepositoryProvider)
        .addWater(day: DateTime.now(), ml: ml);
    await refresh();
  }

  /// Deletes a water log and returns its snapshot for Undo
  /// (null when the log did not exist).
  Future<WaterLog?> deleteWaterLog(String id) async {
    final repo = _ref.read(nutritionRepositoryProvider);
    final snapshot = await repo.getWaterLog(id);
    await repo.deleteWaterLog(id);
    await refresh();
    return snapshot;
  }

  /// Undo for [deleteWaterLog].
  Future<void> restoreWaterLog(WaterLog log) async {
    await _ref.read(nutritionRepositoryProvider).restoreWaterLog(log);
    await refresh();
  }

  Future<void> setTargets({
    double? kcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    int? waterMl,
  }) async {
    await _ref
        .read(nutritionRepositoryProvider)
        .setTargets(
          kcal: kcal,
          proteinG: proteinG,
          carbsG: carbsG,
          fatG: fatG,
          waterMl: waterMl,
        );
    await refresh();
  }

  Future<List<Food>> searchFoods(String query) {
    return _ref.read(nutritionRepositoryProvider).searchFoods(query);
  }
}

final nutritionControllerProvider =
    StateNotifierProvider<NutritionController, AsyncValue<NutritionState>>(
      (ref) => NutritionController(ref),
    );
