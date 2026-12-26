/// Pure nutrition logic (Nutrition module, sub-phase 5-الف).
///
/// Everything here is a pure function over explicit inputs — no
/// database, no clock hidden inside — so it is unit-testable.
/// All numbers come from the local food database; nothing is
/// invented. Values labelled "estimated" stay labelled in the UI.
library;

import '../l10n/app_locale.dart';
import '../l10n/strings_foods.dart';

/// Food categories (REVIEW.md §6.3, `foods.category`).
const List<String> foodCategories = [
  'نان و برنج',
  'خورش و آش',
  'کباب و گوشت',
  'لبنیات',
  'میوه',
  'سبزی',
  'مغز و حبوبات',
  'نوشیدنی',
  'تنقلات و شیرینی',
  'فست‌فود',
  'صبحانه و تخم‌مرغ',
  'روغن و سس',
  'دیگر',
];

/// Meal names (REVIEW.md §6.3, `food_logs.meal`).
const List<String> mealNames = [
  'صبحانه',
  'ناهار',
  'شام',
  'میان‌وعده',
  'نوشیدنی',
];

/// Default meal for a time of day (polish, 2026-11-12): the log sheet
/// used to default to ناهار at every hour, even at 08:45 in the
/// morning. Boundaries are the ordinary Iranian meal windows:
/// 05:00–10:59 صبحانه, 11:00–15:59 ناهار, 16:00–18:59 میان‌وعده,
/// 19:00–22:59 شام, 23:00–04:59 میان‌وعده (late night). Pure function
/// over its input, so it is unit-testable; the sheet recomputes it
/// only until the user picks a meal by hand.
String defaultMealForTime(DateTime time) {
  final hour = time.hour;
  if (hour >= 5 && hour < 11) return mealNames[0]; // صبحانه
  if (hour >= 11 && hour < 16) return mealNames[1]; // ناهار
  if (hour >= 16 && hour < 19) return mealNames[3]; // میان‌وعده
  if (hour >= 19 && hour < 23) return mealNames[2]; // شام
  return mealNames[3]; // میان‌وعده (23:00–04:59)
}

/// One Iranian unit and its approximate gram weight. Every unit is
/// approximate — the UI labels the conversion «تقریبی» and the user
/// can always type exact grams instead (REVIEW.md §6.3).
class IranianUnit {
  const IranianUnit({required this.label, required this.grams});

  final String label;

  /// Approximate grams for one unit.
  final double grams;
}

const List<IranianUnit> iranianUnits = [
  IranianUnit(label: 'قاشق غذاخوری', grams: 15),
  IranianUnit(label: 'قاشق چای‌خوری', grams: 5),
  IranianUnit(label: 'کفگیر', grams: 120),
  IranianUnit(label: 'بشقاب', grams: 250),
  IranianUnit(label: 'لیوان', grams: 240),
  // «عدد» has no fixed weight: the food's piece weight is used
  // when known, otherwise 100 g (labelled approximate in the UI).
  IranianUnit(label: 'عدد', grams: 100),
];

/// Macros for one portion, scaled from per-100 g values.
class PortionMacros {
  const PortionMacros({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber,
    this.sodiumMg,
  });

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;

  /// Null when the food has no fiber/sodium data.
  final double? fiber;
  final double? sodiumMg;

  PortionMacros operator +(PortionMacros other) => PortionMacros(
    kcal: kcal + other.kcal,
    protein: protein + other.protein,
    carbs: carbs + other.carbs,
    fat: fat + other.fat,
    fiber: (fiber == null && other.fiber == null)
        ? null
        : (fiber ?? 0) + (other.fiber ?? 0),
    sodiumMg: (sodiumMg == null && other.sodiumMg == null)
        ? null
        : (sodiumMg ?? 0) + (other.sodiumMg ?? 0),
  );

  static const zero = PortionMacros(kcal: 0, protein: 0, carbs: 0, fat: 0);
}

/// Scales per-100 g values to [amountGrams]. Amount must be > 0
/// (the repository enforces it); a zero/negative amount yields zero.
PortionMacros portionMacros({
  required double amountGrams,
  required double kcalPer100g,
  required double proteinPer100g,
  required double carbsPer100g,
  required double fatPer100g,
  double? fiberPer100g,
  double? sodiumMgPer100g,
}) {
  if (amountGrams <= 0) return PortionMacros.zero;
  final factor = amountGrams / 100.0;
  return PortionMacros(
    kcal: kcalPer100g * factor,
    protein: proteinPer100g * factor,
    carbs: carbsPer100g * factor,
    fat: fatPer100g * factor,
    fiber: fiberPer100g == null ? null : fiberPer100g * factor,
    sodiumMg: sodiumMgPer100g == null ? null : sodiumMgPer100g * factor,
  );
}

/// Daily totals: the sum of one day's food logs, plus progress
/// against the user's manual targets (all nullable — no personal
/// numbers are invented; without a target there is no progress bar).
class DailyTotals {
  const DailyTotals({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber,
    this.sodiumMg,
    required this.logCount,
  });

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;
  final double? fiber;
  final double? sodiumMg;

  /// Number of food logs summed.
  final int logCount;

  static const empty = DailyTotals(
    kcal: 0,
    protein: 0,
    carbs: 0,
    fat: 0,
    logCount: 0,
  );

  /// Progress 0.0–1.0+ against a target, or null when the target
  /// is not set (or not positive).
  double? progress(double? target) {
    if (target == null || target <= 0) return null;
    return kcal / target;
  }
}

/// Sums a list of portion macros into daily totals.
DailyTotals aggregatePortions(List<PortionMacros> portions) {
  var total = PortionMacros.zero;
  for (final p in portions) {
    total = total + p;
  }
  return DailyTotals(
    kcal: total.kcal,
    protein: total.protein,
    carbs: total.carbs,
    fat: total.fat,
    fiber: total.fiber,
    sodiumMg: total.sodiumMg,
    logCount: portions.length,
  );
}

/// 7-day moving average of weight (MacroFactor-style trend, §6.3):
/// for each day with a weight entry, the average of the entries in
/// the 7 days ending that day. Days without entries are skipped —
/// the trend is never fabricated from missing days.
List<({int dayEpoch, double average})> weightMovingAverage(
  List<({int dayEpoch, double weightKg})> entries,
) {
  if (entries.isEmpty) return const [];
  final sorted = [...entries]..sort((a, b) => a.dayEpoch - b.dayEpoch);
  final result = <({int dayEpoch, double average})>[];
  for (var i = 0; i < sorted.length; i++) {
    final day = sorted[i].dayEpoch;
    final window = sorted.where(
      (e) => e.dayEpoch <= day && e.dayEpoch > day - 7,
    );
    var sum = 0.0;
    var count = 0;
    for (final e in window) {
      sum += e.weightKg;
      count++;
    }
    if (count > 0) {
      result.add((dayEpoch: day, average: sum / count));
    }
  }
  return result;
}

/// Weekly weight change from the moving average: this week's latest
/// average minus last week's latest average, or null when either
/// side has no data. Never a fabricated trend.
double? weeklyWeightChange(
  List<({int dayEpoch, double average})> trend,
  int todayEpoch,
) {
  if (trend.isEmpty) return null;
  final thisWeek = trend.where((t) => t.dayEpoch > todayEpoch - 7);
  final lastWeek = trend.where(
    (t) => t.dayEpoch <= todayEpoch - 7 && t.dayEpoch > todayEpoch - 14,
  );
  if (thisWeek.isEmpty || lastWeek.isEmpty) return null;
  return thisWeek.last.average - lastWeek.last.average;
}

/// Water progress: millilitres drunk today vs the daily target.
/// The target is user-set (default 2000 ml, clearly labelled
/// adjustable — §6.3). Returns null when the target is not set.
double? waterProgress(int mlToday, int? targetMl) {
  if (targetMl == null || targetMl <= 0) return null;
  return mlToday / targetMl;
}

/// Normalizes Persian text for food search: Arabic ي/ك → Persian
/// ی/ک, ZWNJ and spaces removed, Arabic digits → Persian digits.
/// So «چلو کباب», «چلوکباب» and «چلو كباب» all match.
String normalizePersian(String input) {
  var out = input
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('‌', '')
      .replaceAll(' ', '')
      .replaceAll('٠', '۰')
      .replaceAll('١', '۱')
      .replaceAll('٢', '۲')
      .replaceAll('٣', '۳')
      .replaceAll('٤', '۴')
      .replaceAll('٥', '۵')
      .replaceAll('٦', '۶')
      .replaceAll('٧', '۷')
      .replaceAll('٨', '۸')
      .replaceAll('٩', '۹')
      .replaceAll('0', '۰')
      .replaceAll('1', '۱')
      .replaceAll('2', '۲')
      .replaceAll('3', '۳')
      .replaceAll('4', '۴')
      .replaceAll('5', '۵')
      .replaceAll('6', '۶')
      .replaceAll('7', '۷')
      .replaceAll('8', '۸')
      .replaceAll('9', '۹');
  return out;
}

/// True when [foodName] matches the search [query] after
/// normalization. Empty query matches everything.
bool foodMatchesQuery(String foodName, String query) {
  final q = normalizePersian(query.trim());
  if (q.isEmpty) return true;
  return normalizePersian(foodName).contains(q);
}

// ---------- Validation (same style as quit validators) ----------

String? validateFoodName(String name, [AppLanguage language = AppLanguage.fa]) {
  if (name.trim().isEmpty) {
    return AppStrings(language).foodNameEmptyError;
  }
  return null;
}

/// Per-100 g values: kcal 0–900, each macro 0–100 g, and the three
/// macros together cannot exceed 100 g (a food is 100 g total).
String? validatePer100g({
  required double kcal,
  required double protein,
  required double carbs,
  required double fat,
  AppLanguage language = AppLanguage.fa,
}) {
  final strings = AppStrings(language);
  if (kcal < 0 || kcal > 900) return strings.foodKcalRangeError;
  if (protein < 0 || protein > 100) return strings.foodProteinRangeError;
  if (carbs < 0 || carbs > 100) return strings.foodCarbsRangeError;
  if (fat < 0 || fat > 100) return strings.foodFatRangeError;
  if (protein + carbs + fat > 100) return strings.foodMacroSumError;
  return null;
}

/// Amount in grams: required for every log (no amount-less entries).
String? validateAmountGrams(
  double? grams, [
  AppLanguage language = AppLanguage.fa,
]) {
  final strings = AppStrings(language);
  if (grams == null) return strings.foodAmountEnterError;
  if (grams <= 0) return strings.foodAmountPositiveError;
  if (grams > 5000) return strings.foodAmountMaxError;
  return null;
}

String? validateWeightKg(double? kg, [AppLanguage language = AppLanguage.fa]) {
  final strings = AppStrings(language);
  if (kg == null) return strings.foodWeightEnterError;
  if (kg < 20 || kg > 400) return strings.foodWeightRangeError;
  return null;
}

String? validateWaterMl(int? ml, [AppLanguage language = AppLanguage.fa]) {
  final strings = AppStrings(language);
  if (ml == null) return strings.foodWaterEnterError;
  if (ml <= 0) return strings.foodWaterPositiveError;
  if (ml > 5000) return strings.foodWaterMaxError;
  return null;
}

/// Parses a number the user typed (Persian digits and ٬ accepted).
double? parseFaDouble(String text) {
  final cleaned = text
      .trim()
      .replaceAll('٬', '')
      .replaceAll(',', '')
      .replaceAll('۰', '0')
      .replaceAll('۱', '1')
      .replaceAll('۲', '2')
      .replaceAll('۳', '3')
      .replaceAll('۴', '4')
      .replaceAll('۵', '5')
      .replaceAll('۶', '6')
      .replaceAll('۷', '7')
      .replaceAll('۸', '8')
      .replaceAll('۹', '9');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

int? parseFaInt(String text) {
  final value = parseFaDouble(text);
  if (value == null) return null;
  return value.toInt();
}
