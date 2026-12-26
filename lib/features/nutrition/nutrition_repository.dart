import 'package:drift/drift.dart';

import '../../core/logic/dates.dart';
import '../../core/nutrition/nutrition_logic.dart';
import '../../core/nutrition/seed_foods.dart';
import '../../data/database/app_database.dart';
import '../tasks/task_repository.dart' show newLocalId;

/// One food in the local database (seeded or custom).
class Food {
  const Food({
    required this.id,
    required this.name,
    this.nameEn,
    required this.category,
    required this.kcalPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.fiberPer100g,
    this.sodiumMgPer100g,
    required this.isCustom,
    required this.isEstimated,
    this.source,
    this.pieceGrams,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String? nameEn;
  final String category;
  final double kcalPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double? fiberPer100g;
  final double? sodiumMgPer100g;

  /// True when the user created this food.
  final bool isCustom;

  /// True when the value is an estimate (UI shows «تخمینی»).
  final bool isEstimated;
  final String? source;

  /// Average grams of one piece, when known.
  final double? pieceGrams;
  final DateTime createdAt;
  final DateTime updatedAt;

  PortionMacros portion(double amountGrams) => portionMacros(
    amountGrams: amountGrams,
    kcalPer100g: kcalPer100g,
    proteinPer100g: proteinPer100g,
    carbsPer100g: carbsPer100g,
    fatPer100g: fatPer100g,
    fiberPer100g: fiberPer100g,
    sodiumMgPer100g: sodiumMgPer100g,
  );
}

/// One food log: what + when + date + amount (grams) + meal.
/// Amount and time are REQUIRED for every log (REVIEW.md §6.1).
class FoodLog {
  const FoodLog({
    required this.id,
    required this.foodId,
    required this.foodNameSnapshot,
    required this.amountGrams,
    required this.meal,
    required this.eatenAt,
    required this.dayEpochValue,
    this.note,
    required this.createdAt,
    required this.food,
  });

  final String id;
  final String foodId;

  /// Name at log time (survives food edits/deletes).
  final String foodNameSnapshot;

  /// Amount in grams — mandatory, always > 0.
  final double amountGrams;
  final String meal;
  final DateTime eatenAt;
  final int dayEpochValue;
  final String? note;
  final DateTime createdAt;

  /// The food row when it still exists (null for deleted foods).
  final Food? food;

  PortionMacros get macros {
    if (food == null) return PortionMacros.zero;
    return food?.portion(amountGrams) ?? PortionMacros.zero;
  }
}

/// One weight entry (one row per log; the latest per day wins).
class WeightLog {
  const WeightLog({
    required this.id,
    required this.dayEpochValue,
    required this.weightKg,
    this.note,
    required this.createdAt,
  });

  final String id;
  final int dayEpochValue;
  final double weightKg;
  final String? note;
  final DateTime createdAt;
}

/// One water add (rows sum up per day).
class WaterLog {
  const WaterLog({
    required this.id,
    required this.dayEpochValue,
    required this.ml,
    required this.createdAt,
  });

  final String id;
  final int dayEpochValue;
  final int ml;
  final DateTime createdAt;
}

/// Manual nutrition targets, all nullable — no personal numbers
/// are invented; without a target there is no progress bar.
class NutritionTargets {
  const NutritionTargets({
    this.kcal,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.waterMl,
  });

  final double? kcal;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;

  /// Daily water target in ml. The labelled default is 2000
  /// (adjustable suggestion — REVIEW.md §6.3).
  final int? waterMl;

  bool get hasCalorieTarget => kcal != null && kcal! > 0;
  bool get hasMacroTargets =>
      proteinG != null || carbsG != null || fatG != null;
}

Food _foodFromRow(QueryRow row) {
  return Food(
    id: row.read<String>('id'),
    name: row.read<String>('name_fa'),
    nameEn: row.readNullable<String>('name_en'),
    category: row.read<String>('category'),
    kcalPer100g: row.read<double>('kcal_per_100g'),
    proteinPer100g: row.read<double>('protein_per_100g'),
    carbsPer100g: row.read<double>('carbs_per_100g'),
    fatPer100g: row.read<double>('fat_per_100g'),
    fiberPer100g: row.readNullable<double>('fiber_per_100g'),
    sodiumMgPer100g: row.readNullable<double>('sodium_mg_per_100g'),
    isCustom: row.read<int>('is_custom') == 1,
    isEstimated: row.read<int>('is_estimated') == 1,
    source: row.readNullable<String>('source'),
    pieceGrams: row.readNullable<double>('piece_grams'),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

/// Nutrition persistence on the Drift v6 tables. All queries
/// exclude soft-deleted rows. No network calls, ever.
class NutritionRepository {
  NutritionRepository(this._db);

  final AppDatabase _db;

  static const String keyFoodsSeeded = 'nutrition_foods_seeded';
  static const String keyTargetKcal = 'nutrition_target_kcal';
  static const String keyTargetProtein = 'nutrition_target_protein';
  static const String keyTargetCarbs = 'nutrition_target_carbs';
  static const String keyTargetFat = 'nutrition_target_fat';
  static const String keyTargetWater = 'nutrition_target_water_ml';

  /// Suggested water target (ml/day) when the user has not set
  /// one — labelled adjustable in the UI, never a prescription.
  static const int defaultWaterTargetMl = 2000;

  Future<String?> _setting(String key) async {
    final rows = await _db
        .customSelect(
          'SELECT value FROM settings WHERE key = ?',
          variables: [Variable.withString(key)],
        )
        .get();
    if (rows.isEmpty) return null;
    return rows.first.read<String>('value');
  }

  Future<void> _setSetting(String key, String value) async {
    await _db.customInsert(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      variables: [Variable.withString(key), Variable.withString(value)],
    );
  }

  // ---------- Seeded food database ----------

  /// Inserts the ~330 seeded foods once (idempotent via flag).
  /// Returns how many were inserted (0 when already seeded).
  ///
  /// v4.1 fix: the old code awaited 329 separate `customInsert`
  /// round-trips — on web (Drift worker / IndexedDB) that stalls
  /// the nutrition tab on its spinner for minutes. One
  /// [GeneratedDatabase.batch] sends all 329 statements in a single
  /// round-trip (inside one transaction), so the first load finishes
  /// in seconds. Same SQL, same values, same idempotence.
  Future<int> ensureSeedFoods() async {
    final seeded = await _setting(keyFoodsSeeded);
    if (seeded != null) return 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    const sql =
        'INSERT OR IGNORE INTO foods (id, name_fa, name_en, category, '
        'kcal_per_100g, protein_per_100g, carbs_per_100g, '
        'fat_per_100g, fiber_per_100g, sodium_mg_per_100g, '
        'is_custom, is_estimated, source, piece_grams, created_at, '
        'updated_at, deleted_at) VALUES (?, ?, NULL, ?, ?, ?, ?, ?, '
        '?, ?, 0, ?, ?, ?, ?, ?, NULL)';
    await _db.batch((b) {
      for (final seed in seedFoods) {
        b.customStatement(sql, [
          'seed:${seed.name}',
          seed.name,
          seed.category,
          seed.kcal,
          seed.protein,
          seed.carbs,
          seed.fat,
          seed.fiber,
          seed.sodiumMg,
          seed.estimated ? 1 : 0,
          seed.source,
          seed.pieceGrams,
          now,
          now,
        ]);
      }
    });
    await _setSetting(keyFoodsSeeded, '1');
    return seedFoods.length;
  }

  Future<int> foodCount() async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM foods WHERE deleted_at IS NULL',
        )
        .getSingle();
    return row.read<int>('c');
  }

  Future<List<Food>> listFoods({String? category}) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM foods WHERE deleted_at IS NULL '
          '${category == null ? '' : 'AND category = ? '}'
          'ORDER BY name_fa ASC',
          variables: [if (category != null) Variable.withString(category)],
        )
        .get();
    return rows.map(_foodFromRow).toList();
  }

  Future<Food?> getFood(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM foods WHERE id = ? AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _foodFromRow(rows.first);
  }

  /// Persian search (normalized ي/ك, ZWNJ, spaces) over name and
  /// English name. Empty query returns all foods. SQL LIKE narrows
  /// the rows first (P2: the old code loaded all ~330 foods, then
  /// filtered in memory); the normalized Dart matcher still decides
  /// the final result, because SQLite cannot normalize ي/ك or ZWNJ.
  Future<List<Food>> searchFoods(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return listFoods();
    final like = '%$trimmed%';
    final rows = await _db
        .customSelect(
          'SELECT * FROM foods WHERE deleted_at IS NULL AND '
          '(name_fa LIKE ? OR name_en LIKE ?) ORDER BY name_fa ASC',
          variables: [Variable.withString(like), Variable.withString(like)],
        )
        .get();
    // LIKE is a superset pre-filter only when the normalized query
    // still matches the raw text; Persian normalization can make a
    // true match invisible to LIKE (e.g. ي vs ی), so fall back to
    // the full list when the pre-filter finds nothing.
    final candidates = rows.isEmpty
        ? await listFoods()
        : rows.map(_foodFromRow).toList();
    return candidates.where((f) {
      if (foodMatchesQuery(f.name, query)) return true;
      if (f.nameEn != null && foodMatchesQuery(f.nameEn!, query)) {
        return true;
      }
      return false;
    }).toList();
  }

  /// Adds a user-defined custom food. Values are validated
  /// (REVIEW.md §6.3: no invented numbers, macros must add up).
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
    final nameError = validateFoodName(name);
    if (nameError != null) throw ArgumentError(nameError);
    final valueError = validatePer100g(
      kcal: kcalPer100g,
      protein: proteinPer100g,
      carbs: carbsPer100g,
      fat: fatPer100g,
    );
    if (valueError != null) throw ArgumentError(valueError);
    if (fiberPer100g != null && (fiberPer100g < 0 || fiberPer100g > 100)) {
      throw ArgumentError('فیبر به‌ازای ۱۰۰ گرم باید بین ۰ تا ۱۰۰ باشد.');
    }
    if (!foodCategories.contains(category)) {
      throw ArgumentError('دسته غذا نامعتبر است.');
    }
    final now = DateTime.now();
    final food = Food(
      id: newLocalId(),
      name: name.trim(),
      category: category,
      kcalPer100g: kcalPer100g,
      proteinPer100g: proteinPer100g,
      carbsPer100g: carbsPer100g,
      fatPer100g: fatPer100g,
      fiberPer100g: fiberPer100g,
      sodiumMgPer100g: sodiumMgPer100g,
      isCustom: true,
      isEstimated: false,
      source: 'سفارشی',
      pieceGrams: pieceGrams,
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO foods (id, name_fa, name_en, category, '
      'kcal_per_100g, protein_per_100g, carbs_per_100g, '
      'fat_per_100g, fiber_per_100g, sodium_mg_per_100g, '
      'is_custom, is_estimated, source, piece_grams, created_at, '
      'updated_at, deleted_at) VALUES (?, ?, NULL, ?, ?, ?, ?, ?, '
      '?, ?, 1, 0, ?, ?, ?, ?, NULL)',
      variables: [
        Variable.withString(food.id),
        Variable.withString(food.name),
        Variable.withString(food.category),
        Variable.withReal(food.kcalPer100g),
        Variable.withReal(food.proteinPer100g),
        Variable.withReal(food.carbsPer100g),
        Variable.withReal(food.fatPer100g),
        Variable<double>(food.fiberPer100g),
        Variable<double>(food.sodiumMgPer100g),
        Variable<String>(food.source),
        Variable<double>(food.pieceGrams),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return food;
  }

  /// Deletes a custom food only. Seeded foods cannot be deleted
  /// (they are the shared database); deleting a food never deletes
  /// its logs — the log keeps the name snapshot.
  Future<bool> deleteFood(String id) async {
    final food = await getFood(id);
    if (food == null || !food.isCustom) return false;
    await _db.customUpdate(
      'UPDATE foods SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
    return true;
  }

  /// Undo for [deleteFood]: the exact same custom-food row
  /// comes back.
  Future<void> restoreFood(String id) async {
    await _db.customUpdate(
      'UPDATE foods SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  // ---------- Food logs ----------

  /// Logs a food. Amount (grams) and time are REQUIRED — no
  /// amount-less entries (REVIEW.md §6.1).
  Future<FoodLog> logFood({
    required String foodId,
    required double amountGrams,
    required String meal,
    required DateTime eatenAt,
    String? note,
  }) async {
    final amountError = validateAmountGrams(amountGrams);
    if (amountError != null) throw ArgumentError(amountError);
    if (!mealNames.contains(meal)) {
      throw ArgumentError('وعده نامعتبر است.');
    }
    final food = await getFood(foodId);
    if (food == null) throw ArgumentError('غذا پیدا نشد.');
    final now = DateTime.now();
    final log = FoodLog(
      id: newLocalId(),
      foodId: foodId,
      foodNameSnapshot: food.name,
      amountGrams: amountGrams,
      meal: meal,
      eatenAt: eatenAt,
      dayEpochValue: dayEpoch(eatenAt),
      note: note?.trim(),
      createdAt: now,
      food: food,
    );
    await _db.customInsert(
      'INSERT INTO food_logs (id, food_id, food_name_snapshot, '
      'amount_grams, meal, eaten_at, day_epoch, note, created_at, '
      'deleted_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NULL)',
      variables: [
        Variable.withString(log.id),
        Variable.withString(log.foodId),
        Variable.withString(log.foodNameSnapshot),
        Variable.withReal(log.amountGrams),
        Variable.withString(log.meal),
        Variable.withInt(log.eatenAt.millisecondsSinceEpoch),
        Variable.withInt(log.dayEpochValue),
        Variable<String>(log.note),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return log;
  }

  Future<List<FoodLog>> listLogsForDay(int dayEpochValue) async {
    final rows = await _db
        .customSelect(
          'SELECT l.*, f.name_fa, f.category, f.kcal_per_100g, '
          'f.protein_per_100g, f.carbs_per_100g, f.fat_per_100g, '
          'f.fiber_per_100g, f.sodium_mg_per_100g, f.is_custom, '
          'f.is_estimated, f.source, f.piece_grams, f.name_en, '
          'f.created_at AS f_created, f.updated_at AS f_updated '
          'FROM food_logs l LEFT JOIN foods f ON f.id = l.food_id '
          'AND f.deleted_at IS NULL '
          'WHERE l.day_epoch = ? AND l.deleted_at IS NULL '
          'ORDER BY l.eaten_at ASC',
          variables: [Variable.withInt(dayEpochValue)],
        )
        .get();
    return rows.map(_logFromRow).toList();
  }

  /// Daily totals from real logs only (deleted logs excluded).
  Future<DailyTotals> dailyTotals(int dayEpochValue) async {
    final logs = await listLogsForDay(dayEpochValue);
    return aggregatePortions(logs.map((l) => l.macros).toList());
  }

  Future<void> deleteLog(String id) async {
    await _db.customUpdate(
      'UPDATE food_logs SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Undo for [deleteLog]: the exact same log row comes back.
  Future<void> restoreLog(String id) async {
    await _db.customUpdate(
      'UPDATE food_logs SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  // ---------- Weight ----------

  /// Logs a weight for a day. Re-logging the same day replaces the
  /// value (the user corrects their own measurement). One atomic
  /// upsert on the UNIQUE(day_epoch) key (B-04): the old
  /// read-then-insert-or-update could race two writers into a
  /// duplicate row.
  Future<void> logWeight({
    required DateTime day,
    required double weightKg,
    String? note,
  }) async {
    final error = validateWeightKg(weightKg);
    if (error != null) throw ArgumentError(error);
    final epoch = dayEpoch(day);
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customInsert(
      'INSERT INTO weight_logs (id, day_epoch, weight_kg, note, '
      'created_at) VALUES (?, ?, ?, ?, ?) '
      'ON CONFLICT(day_epoch) DO UPDATE SET weight_kg = '
      'excluded.weight_kg, note = excluded.note',
      variables: [
        Variable.withString(newLocalId()),
        Variable.withInt(epoch),
        Variable.withReal(weightKg),
        Variable<String>(note?.trim()),
        Variable.withInt(now),
      ],
    );
  }

  Future<List<WeightLog>> listWeightLogs({int? sinceDayEpoch}) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM weight_logs '
          '${sinceDayEpoch == null ? '' : 'WHERE day_epoch >= ? '}'
          'ORDER BY day_epoch ASC',
          variables: [
            if (sinceDayEpoch != null) Variable.withInt(sinceDayEpoch),
          ],
        )
        .get();
    return rows
        .map(
          (r) => WeightLog(
            id: r.read<String>('id'),
            dayEpochValue: r.read<int>('day_epoch'),
            weightKg: r.read<double>('weight_kg'),
            note: r.readNullable<String>('note'),
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('created_at'),
            ),
          ),
        )
        .toList();
  }

  /// 7-day moving average trend (never fabricated from missing days).
  Future<List<({int dayEpoch, double average})>> weightTrend(
    DateTime now,
  ) async {
    final logs = await listWeightLogs(sinceDayEpoch: dayEpoch(now) - 60);
    return weightMovingAverage(
      logs
          .map((l) => (dayEpoch: l.dayEpochValue, weightKg: l.weightKg))
          .toList(),
    );
  }

  Future<WeightLog?> latestWeight() async {
    // SQL-side limit (P2): was listWeightLogs() + .last over every row.
    final rows = await _db
        .customSelect(
          'SELECT * FROM weight_logs ORDER BY day_epoch DESC LIMIT 1',
        )
        .get();
    if (rows.isEmpty) return null;
    final r = rows.first;
    return WeightLog(
      id: r.read<String>('id'),
      dayEpochValue: r.read<int>('day_epoch'),
      weightKg: r.read<double>('weight_kg'),
      note: r.readNullable<String>('note'),
      createdAt: DateTime.fromMillisecondsSinceEpoch(r.read<int>('created_at')),
    );
  }

  // ---------- Water ----------

  /// Adds water for a day (rows sum up — each +250 ml is a row).
  Future<void> addWater({required DateTime day, required int ml}) async {
    final error = validateWaterMl(ml);
    if (error != null) throw ArgumentError(error);
    await _db.customInsert(
      'INSERT INTO water_logs (id, day_epoch, ml, created_at) '
      'VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(newLocalId()),
        Variable.withInt(dayEpoch(day)),
        Variable.withInt(ml),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
      ],
    );
  }

  Future<int> waterToday(int dayEpochValue) async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(ml), 0) AS total FROM water_logs '
          'WHERE day_epoch = ?',
          variables: [Variable.withInt(dayEpochValue)],
        )
        .getSingle();
    return row.read<int>('total');
  }

  Future<List<WaterLog>> listWaterLogs(int dayEpochValue) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM water_logs WHERE day_epoch = ? '
          'ORDER BY created_at DESC',
          variables: [Variable.withInt(dayEpochValue)],
        )
        .get();
    return rows
        .map(
          (r) => WaterLog(
            id: r.read<String>('id'),
            dayEpochValue: r.read<int>('day_epoch'),
            ml: r.read<int>('ml'),
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              r.read<int>('created_at'),
            ),
          ),
        )
        .toList();
  }

  /// One water log by id, or null. Used to snapshot a log
  /// before [deleteWaterLog] hard-deletes it (water_logs has no
  /// deleted_at column), so Undo can restore it exactly.
  Future<WaterLog?> getWaterLog(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM water_logs WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    final r = rows.first;
    return WaterLog(
      id: r.read<String>('id'),
      dayEpochValue: r.read<int>('day_epoch'),
      ml: r.read<int>('ml'),
      createdAt: DateTime.fromMillisecondsSinceEpoch(r.read<int>('created_at')),
    );
  }

  Future<void> deleteWaterLog(String id) async {
    await _db.customUpdate(
      'DELETE FROM water_logs WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  /// Undo for [deleteWaterLog]: re-inserts the snapshotted log
  /// with its exact id, day, amount and timestamp.
  Future<void> restoreWaterLog(WaterLog log) async {
    await _db.customInsert(
      'INSERT OR IGNORE INTO water_logs (id, day_epoch, ml, '
      'created_at) VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(log.id),
        Variable.withInt(log.dayEpochValue),
        Variable.withInt(log.ml),
        Variable.withInt(log.createdAt.millisecondsSinceEpoch),
      ],
    );
  }

  // ---------- Manual targets ----------

  Future<NutritionTargets> targets() async {
    double? parseDouble(String? v) => v == null ? null : double.tryParse(v);
    int? parseInt(String? v) => v == null ? null : int.tryParse(v);
    return NutritionTargets(
      kcal: parseDouble(await _setting(keyTargetKcal)),
      proteinG: parseDouble(await _setting(keyTargetProtein)),
      carbsG: parseDouble(await _setting(keyTargetCarbs)),
      fatG: parseDouble(await _setting(keyTargetFat)),
      waterMl: parseInt(await _setting(keyTargetWater)),
    );
  }

  /// Saves manual targets. Each field is written as given: a value
  /// sets the target, null DELETES it (clearing a target means
  /// "no target", and the progress bar disappears honestly).
  /// The targets form always passes all five fields.
  Future<void> setTargets({
    double? kcal,
    double? proteinG,
    double? carbsG,
    double? fatG,
    int? waterMl,
  }) async {
    if (kcal != null && kcal <= 0) {
      throw ArgumentError('هدف کالری باید مثبت باشد.');
    }
    if (waterMl != null && waterMl <= 0) {
      throw ArgumentError('هدف آب باید مثبت باشد.');
    }
    await _writeTarget(keyTargetKcal, kcal?.toString());
    await _writeTarget(keyTargetProtein, proteinG?.toString());
    await _writeTarget(keyTargetCarbs, carbsG?.toString());
    await _writeTarget(keyTargetFat, fatG?.toString());
    await _writeTarget(keyTargetWater, waterMl?.toString());
  }

  Future<void> _writeTarget(String key, String? value) async {
    if (value == null) {
      await _db.customUpdate(
        'DELETE FROM settings WHERE key = ?',
        variables: [Variable.withString(key)],
      );
    } else {
      await _setSetting(key, value);
    }
  }

  Future<void> clearTargets() async {
    for (final key in [
      keyTargetKcal,
      keyTargetProtein,
      keyTargetCarbs,
      keyTargetFat,
      keyTargetWater,
    ]) {
      await _db.customUpdate(
        'DELETE FROM settings WHERE key = ?',
        variables: [Variable.withString(key)],
      );
    }
  }

  /// Hard-deletes ALL nutrition data (module wipe, two-step
  /// confirmed in the UI). Other modules are untouched.
  Future<void> deleteAllNutritionData() async {
    await _db.customUpdate('DELETE FROM foods');
    await _db.customUpdate('DELETE FROM food_logs');
    await _db.customUpdate('DELETE FROM weight_logs');
    await _db.customUpdate('DELETE FROM water_logs');
    await _db.customUpdate(
      'DELETE FROM settings WHERE key = ?',
      variables: [Variable.withString(keyFoodsSeeded)],
    );
    await clearTargets();
  }
}

FoodLog _logFromRow(QueryRow row) {
  final foodId = row.read<String>('food_id');
  Food? food;
  final kcal = row.readNullable<double>('kcal_per_100g');
  if (kcal != null) {
    food = Food(
      id: foodId,
      name: row.read<String>('name_fa'),
      nameEn: row.readNullable<String>('name_en'),
      category: row.read<String>('category'),
      kcalPer100g: kcal,
      proteinPer100g: row.read<double>('protein_per_100g'),
      carbsPer100g: row.read<double>('carbs_per_100g'),
      fatPer100g: row.read<double>('fat_per_100g'),
      fiberPer100g: row.readNullable<double>('fiber_per_100g'),
      sodiumMgPer100g: row.readNullable<double>('sodium_mg_per_100g'),
      isCustom: row.read<int>('is_custom') == 1,
      isEstimated: row.read<int>('is_estimated') == 1,
      source: row.readNullable<String>('source'),
      pieceGrams: row.readNullable<double>('piece_grams'),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('f_created'),
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('f_updated'),
      ),
    );
  }
  return FoodLog(
    id: row.read<String>('id'),
    foodId: foodId,
    foodNameSnapshot: row.read<String>('food_name_snapshot'),
    amountGrams: row.read<double>('amount_grams'),
    meal: row.read<String>('meal'),
    eatenAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('eaten_at')),
    dayEpochValue: row.read<int>('day_epoch'),
    note: row.readNullable<String>('note'),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    food: food,
  );
}
