import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/nutrition/nutrition_logic.dart';
import 'package:personal_life_os/core/nutrition/seed_foods.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/nutrition/nutrition_repository.dart';

Future<(AppDatabase, NutritionRepository)> openNutritionRepo() async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  return (db, NutritionRepository(db));
}

Food _testFood({
  required String id,
  required String name,
  required double kcal,
  double protein = 0,
  double carbs = 0,
  double fat = 0,
}) {
  return Food(
    id: id,
    name: name,
    category: 'غلات',
    kcalPer100g: kcal,
    proteinPer100g: protein,
    carbsPer100g: carbs,
    fatPer100g: fat,
    isCustom: false,
    isEstimated: false,
    createdAt: DateTime(2026, 11, 12),
    updatedAt: DateTime(2026, 11, 12),
  );
}

FoodLog _log({
  required String id,
  required String meal,
  required double grams,
  required double kcal,
  double protein = 0,
  double carbs = 0,
  double fat = 0,
}) {
  // The macros live on the joined Food row; for pure aggregation
  // tests we attach a Food with the same values.
  return FoodLog(
    id: id,
    foodId: 'food-$id',
    foodNameSnapshot: 'غذای $id',
    amountGrams: grams,
    meal: meal,
    eatenAt: DateTime(2026, 11, 12, 12),
    dayEpochValue: dayEpoch(DateTime(2026, 11, 12)),
    createdAt: DateTime(2026, 11, 12),
    food: _testFood(
      id: 'food-$id',
      name: 'غذای $id',
      kcal: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
    ),
  );
}

void main() {
  group('portion math (per-100g → portion)', () {
    test('100g is the identity', () {
      final p = portionMacros(
        amountGrams: 100,
        kcalPer100g: 266,
        proteinPer100g: 9,
        carbsPer100g: 49,
        fatPer100g: 3.2,
      );
      expect(p.kcal, 266);
      expect(p.protein, 9);
      expect(p.carbs, 49);
      expect(p.fat, 3.2);
    });

    test('150g scales by 1.5', () {
      final p = portionMacros(
        amountGrams: 150,
        kcalPer100g: 266,
        proteinPer100g: 9,
        carbsPer100g: 49,
        fatPer100g: 3.2,
      );
      expect(p.kcal, closeTo(399, 0.001));
      expect(p.protein, closeTo(13.5, 0.001));
    });

    test('50g halves the values', () {
      final p = portionMacros(
        amountGrams: 50,
        kcalPer100g: 266,
        proteinPer100g: 9,
        carbsPer100g: 49,
        fatPer100g: 3.2,
      );
      expect(p.kcal, 133);
    });

    test('0g and negative amounts are zero, not an error', () {
      const zero = PortionMacros.zero;
      final p0 = portionMacros(
        amountGrams: 0,
        kcalPer100g: 266,
        proteinPer100g: 9,
        carbsPer100g: 49,
        fatPer100g: 3.2,
      );
      expect(p0.kcal, zero.kcal);
      final pNeg = portionMacros(
        amountGrams: -10,
        kcalPer100g: 266,
        proteinPer100g: 9,
        carbsPer100g: 49,
        fatPer100g: 3.2,
      );
      expect(pNeg.kcal, 0);
    });

    test('fractional grams work (75.5g)', () {
      final p = portionMacros(
        amountGrams: 75.5,
        kcalPer100g: 266,
        proteinPer100g: 9,
        carbsPer100g: 49,
        fatPer100g: 3.2,
      );
      expect(p.kcal, closeTo(200.83, 0.01));
    });

    test('Food.portion delegates to portionMacros', () {
      final food = _testFood(
        id: 'bread',
        name: 'نان',
        kcal: 266,
        protein: 9,
        carbs: 49,
        fat: 3.2,
      );
      expect(food.portion(200).kcal, 532);
    });

    test('PortionMacros + sums, zero is neutral', () {
      const a = PortionMacros(kcal: 100, protein: 5, carbs: 10, fat: 2);
      const b = PortionMacros(kcal: 50, protein: 1, carbs: 2, fat: 1);
      final sum = a + b;
      expect(sum.kcal, 150);
      expect(sum.protein, 6);
      expect((a + PortionMacros.zero).kcal, 100);
    });
  });

  group('default meal by time of day (polish, 2026-11-12)', () {
    test('morning is breakfast, not lunch', () {
      expect(defaultMealForTime(DateTime(2026, 11, 12, 8, 45)), 'صبحانه');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 5, 0)), 'صبحانه');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 10, 59)), 'صبحانه');
    });

    test('midday is lunch', () {
      expect(defaultMealForTime(DateTime(2026, 11, 12, 11, 0)), 'ناهار');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 13, 30)), 'ناهار');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 15, 59)), 'ناهار');
    });

    test('late afternoon is a snack, evening is dinner', () {
      expect(defaultMealForTime(DateTime(2026, 11, 12, 16, 0)), 'میان‌وعده');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 18, 59)), 'میان‌وعده');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 19, 0)), 'شام');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 22, 59)), 'شام');
    });

    test('late night is a snack', () {
      expect(defaultMealForTime(DateTime(2026, 11, 12, 23, 0)), 'میان‌وعده');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 0, 30)), 'میان‌وعده');
      expect(defaultMealForTime(DateTime(2026, 11, 12, 4, 59)), 'میان‌وعده');
    });

    test('every result is a real meal name', () {
      for (var hour = 0; hour < 24; hour++) {
        expect(
          mealNames.contains(defaultMealForTime(DateTime(2026, 11, 12, hour))),
          isTrue,
        );
      }
    });
  });

  group('daily totals aggregation', () {
    test('empty list is all zeros', () {
      final t = aggregatePortions(const []);
      expect(t.kcal, 0);
      expect(t.protein, 0);
      expect(t.carbs, 0);
      expect(t.fat, 0);
      expect(t.logCount, 0);
      expect(t, isA<DailyTotals>());
      expect(DailyTotals.empty.kcal, 0);
    });

    test('two logs sum correctly', () {
      final t = aggregatePortions([
        _log(id: '1', meal: 'صبحانه', grams: 100, kcal: 266).macros,
        _log(
          id: '2',
          meal: 'ناهار',
          grams: 200,
          kcal: 130,
          protein: 2.7,
          carbs: 28,
          fat: 0.3,
        ).macros,
      ]);
      expect(t.kcal, closeTo(526, 0.001));
      expect(t.protein, closeTo(5.4, 0.001));
      expect(t.logCount, 2);
    });

    test('a log with a deleted food contributes zero', () {
      final orphan = FoodLog(
        id: 'orphan',
        foodId: 'gone',
        foodNameSnapshot: 'غذای حذف‌شده',
        amountGrams: 200,
        meal: 'ناهار',
        eatenAt: DateTime(2026, 11, 12, 13),
        dayEpochValue: dayEpoch(DateTime(2026, 11, 12)),
        createdAt: DateTime(2026, 11, 12),
        food: null,
      );
      final t = aggregatePortions([orphan.macros]);
      expect(t.kcal, 0);
      expect(t.logCount, 1);
    });

    test('progress is null without a target', () {
      const t = DailyTotals(
        kcal: 100,
        protein: 1,
        carbs: 2,
        fat: 3,
        logCount: 1,
      );
      expect(t.progress(null), isNull);
    });

    test('progress is a fraction with a target', () {
      const t = DailyTotals(
        kcal: 1000,
        protein: 1,
        carbs: 2,
        fat: 3,
        logCount: 1,
      );
      expect(t.progress(2000), 0.5);
      expect(t.progress(0), isNull);
    });
  });

  group('weight moving average', () {
    List<({int dayEpoch, double weightKg})> weights(
      List<double> values,
      DateTime from,
    ) {
      return [
        for (var i = 0; i < values.length; i++)
          (
            dayEpoch: dayEpoch(from.add(Duration(days: i))),
            weightKg: values[i],
          ),
      ];
    }

    test('empty list is empty', () {
      expect(weightMovingAverage(const []), isEmpty);
    });

    test('single entry averages to itself', () {
      final trend = weightMovingAverage(
        weights([78.5], DateTime(2026, 11, 12)),
      );
      expect(trend, hasLength(1));
      expect(trend.first.average, 78.5);
    });

    test('7 entries average over the window', () {
      final trend = weightMovingAverage(
        weights(
          [80, 79.5, 79, 79.2, 78.8, 78.5, 78.4],
          DateTime(2026, 11, 6),
        ),
      );
      expect(trend.last.average, closeTo(79.06, 0.01));
    });

    test('entries older than 7 days fall out of the window', () {
      final trend = weightMovingAverage(
        weights([90, 80, 80, 80, 80, 80, 80, 80], DateTime(2026, 11, 5)),
      );
      expect(trend.last.average, closeTo(80, 0.001));
    });

    test('weekly change compares this week vs last week', () {
      final trend = weightMovingAverage(
        weights(
          [82, 81.8, 81.5, 81.2, 81, 80.8, 80.5,
           80.2, 80, 79.8, 79.5, 79.2, 79, 78.8],
          DateTime(2026, 10, 30),
        ),
      );
      final change = weeklyWeightChange(
        trend,
        dayEpoch(DateTime(2026, 11, 12)),
      );
      expect(change, isNotNull);
      expect(change!, lessThan(0));
    });

    test('weekly change is null with too few points', () {
      final trend = weightMovingAverage(
        weights([80, 79.5], DateTime(2026, 11, 11)),
      );
      expect(
        weeklyWeightChange(trend, dayEpoch(DateTime(2026, 11, 12))),
        isNull,
      );
    });
  });

  group('water', () {
    test('progress is null without a target', () {
      expect(waterProgress(500, null), isNull);
      expect(waterProgress(500, 0), isNull);
    });

    test('progress is a fraction with a target', () {
      expect(waterProgress(1000, 2000), 0.5);
      expect(waterProgress(2000, 2000), 1.0);
    });

    test('default water target is 2000 ml', () {
      expect(NutritionRepository.defaultWaterTargetMl, 2000);
    });
  });

  group('Persian search', () {
    test('exact Persian name matches', () {
      expect(foodMatchesQuery('نان سنگک', 'نان'), isTrue);
      expect(foodMatchesQuery('نان سنگک', 'سنگک'), isTrue);
    });

    test('Arabic ي matches Persian ی', () {
      expect(foodMatchesQuery('برنج', 'برنج'), isTrue);
      expect(normalizePersian('برنج'), 'برنج');
    });

    test('Arabic ك matches Persian ک', () {
      expect(normalizePersian('كتاب'), 'کتاب');
    });

    test('half-space (ZWNJ) and spaces are removed', () {
      expect(normalizePersian('نیم‌فاصله'), 'نیمفاصله');
      expect(foodMatchesQuery('نان سنگک', 'نان سنگک'), isTrue);
      expect(foodMatchesQuery('نان سنگک', 'نانسنگک'), isTrue);
    });

    test('empty query matches everything', () {
      expect(foodMatchesQuery('نان سنگک', ''), isTrue);
      expect(foodMatchesQuery('برنج', '   '), isTrue);
    });

    test('non-matching query fails', () {
      expect(foodMatchesQuery('نان سنگک', 'سیب'), isFalse);
    });
  });

  group('validators', () {
    test('amount: valid, zero, negative, too large, null', () {
      expect(validateAmountGrams(150), isNull);
      expect(validateAmountGrams(0), isNotNull);
      expect(validateAmountGrams(-5), isNotNull);
      expect(validateAmountGrams(5001), isNotNull);
      expect(validateAmountGrams(null), isNotNull);
    });

    test('weight: valid, too low, too high', () {
      expect(validateWeightKg(78.5), isNull);
      expect(validateWeightKg(19), isNotNull);
      expect(validateWeightKg(401), isNotNull);
      expect(validateWeightKg(null), isNotNull);
    });

    test('water: valid, zero, too large', () {
      expect(validateWaterMl(250), isNull);
      expect(validateWaterMl(0), isNotNull);
      expect(validateWaterMl(5001), isNotNull);
      expect(validateWaterMl(null), isNotNull);
    });

    test('food name: empty fails, non-empty passes', () {
      expect(validateFoodName('  '), isNotNull);
      expect(validateFoodName('خورش'), isNull);
    });

    test('per-100g: valid passes', () {
      expect(
        validatePer100g(kcal: 120, protein: 8, carbs: 10, fat: 5),
        isNull,
      );
    });

    test('per-100g: kcal over 900 fails', () {
      expect(
        validatePer100g(kcal: 901, protein: 8, carbs: 10, fat: 5),
        isNotNull,
      );
    });

    test('per-100g: macros summing over 100g fail', () {
      expect(
        validatePer100g(kcal: 500, protein: 60, carbs: 30, fat: 20),
        isNotNull,
      );
    });

    test('Persian digits parse', () {
      expect(parseFaDouble('۱۵۰'), 150);
      expect(parseFaDouble('۷۸٫۵'), isNull);
      expect(parseFaDouble('78.5'), 78.5);
      expect(parseFaDouble('۱٬۵۰۰'), 1500);
      expect(parseFaInt('۲۵۰'), 250);
      expect(parseFaDouble(''), isNull);
    });
  });

  group('Iranian units', () {
    test('tablespoon is ~15g, ladle ~120g, glass ~240g', () {
      double grams(String label) => iranianUnits
          .firstWhere((u) => u.label == label)
          .grams;
      expect(grams('قاشق غذاخوری'), 15);
      expect(grams('قاشق چای‌خوری'), 5);
      expect(grams('کفگیر'), 120);
      expect(grams('بشقاب'), 250);
      expect(grams('لیوان'), 240);
      expect(grams('عدد'), 100);
    });

    test('unit list is non-empty and all grams positive', () {
      expect(iranianUnits, isNotEmpty);
      for (final u in iranianUnits) {
        expect(u.grams, greaterThan(0));
      }
    });
  });

  group('seed food database', () {
    test('at least 300 foods', () {
      expect(seedFoods.length, greaterThanOrEqualTo(300));
    });

    test('all values non-negative, names non-empty', () {
      for (final f in seedFoods) {
        expect(f.name.trim(), isNotEmpty);
        expect(f.kcal, greaterThanOrEqualTo(0));
        expect(f.protein, greaterThanOrEqualTo(0));
        expect(f.carbs, greaterThanOrEqualTo(0));
        expect(f.fat, greaterThanOrEqualTo(0));
      }
    });

    test('no duplicate names (normalised)', () {
      final names = seedFoods.map((f) => normalizePersian(f.name)).toList();
      expect(names.toSet().length, names.length);
    });

    test('estimated Iranian dishes are labelled estimated', () {
      final estimated = seedFoods.where((f) => f.estimated).toList();
      expect(estimated, isNotEmpty);
      for (final f in estimated) {
        expect(f.source, isNull);
      }
    });

    test('seeded values pass the per-100g validator', () {
      for (final f in seedFoods) {
        expect(
          validatePer100g(
            kcal: f.kcal,
            protein: f.protein,
            carbs: f.carbs,
            fat: f.fat,
          ),
          isNull,
          reason: 'invalid seed values for ${f.name}',
        );
      }
    });
  });

  group('repository + migration v6', () {
    test('ensureReady is idempotent and creates v6 schema', () async {
      final (db, _) = await openNutritionRepo();
      await db.ensureReady();
      expect(await db.hasV6Schema(), isTrue);
      // v6 migration still applied; final version is now v10.
      expect(db.schemaVersion, 15);
    });

    test('seeding is idempotent (second call adds nothing)', () async {
      final (_, repo) = await openNutritionRepo();
      await repo.ensureSeedFoods();
      final first = await repo.foodCount();
      await repo.ensureSeedFoods();
      expect(await repo.foodCount(), first);
      expect(first, greaterThanOrEqualTo(300));
    });

    test('seeded foods are searchable in Persian', () async {
      final (_, repo) = await openNutritionRepo();
      await repo.ensureSeedFoods();
      final results = await repo.searchFoods('برنج');
      expect(results, isNotEmpty);
      for (final f in results) {
        expect(foodMatchesQuery(f.name, 'برنج'), isTrue);
      }
    });

    test('log a food and read daily totals from the DB', () async {
      final (_, repo) = await openNutritionRepo();
      final food = await repo.addCustomFood(
        name: 'تست خورش',
        category: 'خورش و آش',
        kcalPer100g: 100,
        proteinPer100g: 10,
        carbsPer100g: 5,
        fatPer100g: 2,
      );
      await repo.logFood(
        foodId: food.id,
        amountGrams: 200,
        meal: 'ناهار',
        eatenAt: DateTime(2026, 11, 12, 13, 30),
      );
      final totals = await repo.dailyTotals(
        dayEpoch(DateTime(2026, 11, 12)),
      );
      expect(totals.kcal, 200);
      expect(totals.protein, 20);
      expect(totals.logCount, 1);
    });

    test('custom food is searchable by Persian name', () async {
      final (_, repo) = await openNutritionRepo();
      await repo.addCustomFood(
        name: 'آش مخصوص',
        category: 'خورش و آش',
        kcalPer100g: 80,
        proteinPer100g: 3,
        carbsPer100g: 12,
        fatPer100g: 2,
      );
      final results = await repo.searchFoods('آش مخصوص');
      expect(results, hasLength(1));
      expect(results.first.isCustom, isTrue);
    });

    test('deleting a custom food keeps its logs (snapshot)', () async {
      final (_, repo) = await openNutritionRepo();
      final food = await repo.addCustomFood(
        name: 'غذای موقت',
        category: 'خورش و آش',
        kcalPer100g: 100,
        proteinPer100g: 1,
        carbsPer100g: 1,
        fatPer100g: 1,
      );
      await repo.logFood(
        foodId: food.id,
        amountGrams: 100,
        meal: 'صبحانه',
        eatenAt: DateTime.now(),
      );
      expect(await repo.deleteFood(food.id), isTrue);
      final logs = await repo.listLogsForDay(dayEpoch(DateTime.now()));
      expect(logs, hasLength(1));
      expect(logs.first.foodNameSnapshot, 'غذای موقت');
      expect(logs.first.food, isNull);
      expect(logs.first.macros.kcal, 0);
    });

    test('seeded food cannot be deleted', () async {
      final (_, repo) = await openNutritionRepo();
      await repo.ensureSeedFoods();
      final seeded = (await repo.searchFoods('برنج')).first;
      expect(seeded.isCustom, isFalse);
      expect(await repo.deleteFood(seeded.id), isFalse);
    });

    test('weight log + 7-day trend from the DB', () async {
      final (_, repo) = await openNutritionRepo();
      final now = DateTime(2026, 11, 12);
      for (var i = 0; i < 7; i++) {
        await repo.logWeight(
          day: now.subtract(Duration(days: 6 - i)),
          weightKg: 80 - i * 0.2,
        );
      }
      final trend = await repo.weightTrend(now);
      expect(trend, hasLength(7));
      expect(trend.last.average, closeTo(79.4, 0.01));
      expect((await repo.latestWeight())?.weightKg, closeTo(78.8, 0.01));
    });

    test('re-logging the same day replaces the weight', () async {
      final (_, repo) = await openNutritionRepo();
      final day = DateTime(2026, 11, 12);
      await repo.logWeight(day: day, weightKg: 80);
      await repo.logWeight(day: day, weightKg: 79.5);
      final logs = await repo.listWeightLogs();
      expect(logs, hasLength(1));
      expect(logs.first.weightKg, 79.5);
    });

    test('water add + daily total from the DB', () async {
      final (_, repo) = await openNutritionRepo();
      await repo.addWater(day: DateTime(2026, 11, 12), ml: 250);
      await repo.addWater(day: DateTime(2026, 11, 12), ml: 500);
      expect(
        await repo.waterToday(dayEpoch(DateTime(2026, 11, 12))),
        750,
      );
    });

    test('targets round-trip, and clearing removes them', () async {
      final (_, repo) = await openNutritionRepo();
      await repo.setTargets(kcal: 2000, proteinG: 120, waterMl: 2500);
      var targets = await repo.targets();
      expect(targets.kcal, 2000);
      expect(targets.proteinG, 120);
      expect(targets.waterMl, 2500);
      await repo.setTargets(kcal: null, proteinG: null, waterMl: null);
      targets = await repo.targets();
      expect(targets.kcal, isNull);
      expect(targets.waterMl, isNull);
    });

    test('deleteAllLocalData clears nutrition tables', () async {
      final (db, repo) = await openNutritionRepo();
      await repo.ensureSeedFoods();
      await db.deleteAllLocalData();
      expect(await repo.foodCount(), 0);
      expect(await repo.waterToday(dayEpoch(DateTime.now())), 0);
    });
  });
}
