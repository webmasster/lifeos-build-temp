// Pure Dart logic for the Fitness module (sub-phase 6-الف).
//
// No Flutter imports, no Drift, no Riverpod — this file is importable by
// the repository layer and unit-testable with plain `dart test`.
//
// Spec: `research-fitness/REVIEW.md` §4 (especially §4.2 rest table,
// §4.3 Epley + Double Progression) and §5-الف (logic list).

// Muscle / equipment / level / type stored values (Persian keys,
// matched against seeded/stored rows — never display raw; UI
// resolves via localizedMuscle/localizedEquipment/localizedLevel/
// localizedExerciseType in strings_exercises_a.dart).
const List<String> fitnessMuscles = [
  'سینه',
  'پشت',
  'پا',
  'شانه',
  'جلو بازو',
  'پشت بازو',
  'شکم',
  'سرینی',
  'ساق',
  'ساعد',
  'کل بدن',
  'کاردیو',
];
const List<String> fitnessEquipments = [
  'هالتر',
  'دمبل',
  'سیم‌کش',
  'دستگاه',
  'وزن بدن',
  'کش',
  'کتل‌بل',
];
const List<String> fitnessLevels = ['مبتدی', 'متوسط', 'پیشرفته'];
const List<String> fitnessTypes = [
  'مرکب',
  'ایزوله',
  'کاردیو',
  'گرم‌کردن',
  'سردکردن',
];

/// Epley: 1RM = w * (1 + r/30).
///
/// reps <= 0 -> 0.0; reps == 1 -> w. Negative weight -> 0.0.
double estimateOneRepMax({required double weightKg, required int reps}) {
  if (weightKg < 0 || reps <= 0) return 0.0;
  if (reps == 1) return weightKg;
  return weightKg * (1 + reps / 30);
}

/// Volume of one set: weight * reps (0 when reps <= 0 or weight < 0).
double setVolume({required double weightKg, required int reps}) {
  if (weightKg < 0 || reps <= 0) return 0.0;
  return weightKg * reps;
}

/// Total volume of a session: sum of set volumes.
double sessionVolume(Iterable<({double weightKg, int reps})> sets) {
  var total = 0.0;
  for (final set in sets) {
    total += setVolume(weightKg: set.weightKg, reps: set.reps);
  }
  return total;
}

/// Best set = the set with the highest estimated 1RM; null when the list
/// is empty. Ties: the first set with the max value wins.
({double weightKg, int reps})? bestSet(
  List<({double weightKg, int reps})> sets,
) {
  if (sets.isEmpty) return null;
  var best = sets.first;
  var bestOneRm = estimateOneRepMax(weightKg: best.weightKg, reps: best.reps);
  for (var i = 1; i < sets.length; i++) {
    final oneRm = estimateOneRepMax(
      weightKg: sets[i].weightKg,
      reps: sets[i].reps,
    );
    if (oneRm > bestOneRm) {
      best = sets[i];
      bestOneRm = oneRm;
    }
  }
  return best;
}

/// New PR when there is no previous best, or the new 1RM is strictly greater.
bool isNewPr({required double newOneRm, required double? previousBestOneRm}) {
  if (previousBestOneRm == null) return true;
  return newOneRm > previousBestOneRm;
}

/// Default rest: 90s for compound, 60s for isolation (REVIEW.md §4.2).
/// Cardio / warm-up / cool-down -> 60.
int defaultRestSeconds({required bool isCompound}) => isCompound ? 90 : 60;

/// Rep range label for UI, e.g. '8–12'. Persian digits are handled by the
/// caller (plain ASCII here). A single-rep range renders as just the number.
String repRangeLabel(int minReps, int maxReps) {
  if (minReps == maxReps) return '$minReps';
  return '$minReps–$maxReps';
}

/// Duration formatting: seconds -> 'mm:ss'
/// (e.g. 90 -> '01:30', 3600 -> '60:00').
String formatRestSeconds(int seconds) {
  final clamped = seconds < 0 ? 0 : seconds;
  final minutes = clamped ~/ 60;
  final remaining = clamped % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = remaining.toString().padLeft(2, '0');
  return '$mm:$ss';
}
