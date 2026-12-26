/// Garden level + badges — gentle gamification «سطح باغ و نشان‌ها»
///
/// (COMPETITORS.md: Habitica's XP/level loop without its
/// punishment — no HP loss, no level loss, ever; Finch's gentle
/// milestones and celebration moments. DESIGN-RESEARCH.md
/// pattern 15: reward micro-interactions, pattern 7: forgiving
/// streaks.)
///
/// Premium choice: level and badges are FREE for everyone.
/// They are the retention core, not a paywall surface — gating
/// the celebration of real progress would punish exactly the
/// users the garden wants to keep. Nothing in this file is
/// gated; if a future cosmetic (badge frames, share cards) is
/// ever sold, the earning rules here stay free.
///
/// XP table (real actions only, derived from existing rows):
///
/// | Action                              | XP  | Source rows                    |
/// |-------------------------------------|-----|--------------------------------|
/// | Task completed                      | 10  | tasks (status done)            |
/// | Habit watered (one day, one habit)  | 10  | habit_logs                     |
/// | Focus minute (real, focus/flow)     | 1   | focus_sessions.real_minutes    |
/// | Learning review done                | 5   | review_logs                    |
///
/// XP is never deducted for a missed day, a slip, or a broken
/// streak — there is no negative term in the formula. Because XP
/// is derived from the user's own records, undoing a record
/// (unchecking a task, deleting a session) recomputes it; that
/// is the user correcting their own history, not a punishment,
/// and the copy never frames it as loss.
library;

/// XP for one completed task.
const int xpPerCompletedTask = 10;

/// XP for one habit watering day.
const int xpPerWateringDay = 10;

/// XP for one real focus minute.
const int xpPerFocusMinute = 1;

/// XP for one completed learning review.
const int xpPerLearningReview = 5;

/// Real lifetime aggregates XP and badges are derived from.
/// Every field comes from existing database rows — no fake data,
/// no event log, no migration.
class GardenGrowthStats {
  const GardenGrowthStats({
    this.completedTasks = 0,
    this.habitCount = 0,
    this.wateringDays = 0,
    this.focusSessions = 0,
    this.focusMinutes = 0,
    this.learningReviews = 0,
    this.longestLearningStreakDays = 0,
    this.bestQuitCleanDays = 0,
    this.bestHabitStreakDays = 0,
    this.learningStepsDone = 0,
    this.studyMinutes = 0,
    this.activeDays = 0,
    this.completedChallenges = 0,
  });

  /// Tasks currently completed (status done, not deleted).
  final int completedTasks;

  /// Habits currently planted (not deleted).
  final int habitCount;

  /// Lifetime watering days across all habits (habit_logs rows).
  final int wateringDays;

  /// Finished focus/flow sessions (complete or partial).
  final int focusSessions;

  /// Real focus minutes across finished focus/flow sessions.
  final int focusMinutes;

  /// Learning reviews completed (review_logs rows).
  final int learningReviews;

  /// Longest run of consecutive learning-activity days ever
  /// (study logs + reviews). Longest-ever, so a badge earned by
  /// a real streak is never taken back when life interrupts.
  final int longestLearningStreakDays;

  /// Longest clean stretch of any quit habit, in whole days,
  /// ever (best segment, not just the current one — a slip
  /// restarts the current streak but never erases the best).
  final int bestQuitCleanDays;

  /// Longest run of consecutive watering days of any single
  /// habit, ever (habit_logs). Longest-ever, so a streak stage
  /// earned by a real run is never taken back by a quiet week.
  final int bestHabitStreakDays;

  /// Learning path steps marked complete (path_steps).
  final int learningStepsDone;

  /// Real study minutes logged on live learning paths
  /// (study_logs).
  final int studyMinutes;

  /// Distinct days with any real activity (watering, task
  /// completion, focus, study or review) — the «روزهای باغ»
  /// track counts showing up, never punishes absence.
  final int activeDays;

  /// Garden challenge programs completed at least once
  /// (challenge_store's badge hook; merged in by the provider,
  /// the database does not own enrollments).
  final int completedChallenges;

  GardenGrowthStats copyWith({
    int? completedTasks,
    int? habitCount,
    int? wateringDays,
    int? focusSessions,
    int? focusMinutes,
    int? learningReviews,
    int? longestLearningStreakDays,
    int? bestQuitCleanDays,
    int? bestHabitStreakDays,
    int? learningStepsDone,
    int? studyMinutes,
    int? activeDays,
    int? completedChallenges,
  }) => GardenGrowthStats(
    completedTasks: completedTasks ?? this.completedTasks,
    habitCount: habitCount ?? this.habitCount,
    wateringDays: wateringDays ?? this.wateringDays,
    focusSessions: focusSessions ?? this.focusSessions,
    focusMinutes: focusMinutes ?? this.focusMinutes,
    learningReviews: learningReviews ?? this.learningReviews,
    longestLearningStreakDays:
        longestLearningStreakDays ?? this.longestLearningStreakDays,
    bestQuitCleanDays: bestQuitCleanDays ?? this.bestQuitCleanDays,
    bestHabitStreakDays: bestHabitStreakDays ?? this.bestHabitStreakDays,
    learningStepsDone: learningStepsDone ?? this.learningStepsDone,
    studyMinutes: studyMinutes ?? this.studyMinutes,
    activeDays: activeDays ?? this.activeDays,
    completedChallenges: completedChallenges ?? this.completedChallenges,
  );

  /// Total XP from the documented table. Always >= 0.
  int get totalXp =>
      completedTasks * xpPerCompletedTask +
      wateringDays * xpPerWateringDay +
      focusMinutes * xpPerFocusMinute +
      learningReviews * xpPerLearningReview;
}

/// One garden level: a plant-stage name and the cumulative XP at
/// which it begins.
class GardenLevel {
  const GardenLevel({
    required this.level,
    required this.name,
    required this.xpThreshold,
  });

  /// 1-based level number.
  final int level;

  /// Warm Persian reference stage name («دانه» … «جنگل کهن»);
  /// display uses `strings.gardenLevelName(level)`.
  final String name;

  /// Cumulative XP needed to reach this level.
  final int xpThreshold;
}

/// Level ladder. Early levels come quickly (first wins in the
/// first days, Finch-style); later levels ask for weeks of real
/// care. A steady day (3 waterings + 3 tasks + 25 focus minutes
/// + a few reviews ≈ 90 XP) reaches «نهال» in about 4 days,
/// «باغچه» in about 17, «باغ» in about a month and «جنگل» in
/// about 100 days. XP keeps counting past the top level.
const List<GardenLevel> gardenLevels = [
  GardenLevel(level: 1, name: 'دانه', xpThreshold: 0),
  GardenLevel(level: 2, name: 'جوانه', xpThreshold: 100),
  GardenLevel(level: 3, name: 'نهال', xpThreshold: 300),
  GardenLevel(level: 4, name: 'درختچه', xpThreshold: 700),
  GardenLevel(level: 5, name: 'باغچه', xpThreshold: 1500),
  GardenLevel(level: 6, name: 'باغ', xpThreshold: 3000),
  GardenLevel(level: 7, name: 'باغ پرگل', xpThreshold: 5500),
  GardenLevel(level: 8, name: 'جنگل', xpThreshold: 9000),
  GardenLevel(level: 9, name: 'جنگل کهن', xpThreshold: 14000),
];

/// Resolved level state for a total XP.
class GardenLevelState {
  const GardenLevelState({
    required this.totalXp,
    required this.current,
    required this.next,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
  });

  final int totalXp;

  /// The level the garden is at now.
  final GardenLevel current;

  /// The next level, or null at the top of the ladder.
  final GardenLevel? next;

  /// XP earned since [current] began.
  final int xpIntoLevel;

  /// XP still needed to reach [next], or 0 at the top.
  final int xpForNextLevel;

  /// Progress through the current level, 0.0–1.0 (1.0 at top).
  double get progress {
    final nextLevel = next;
    if (nextLevel == null) return 1.0;
    final span = nextLevel.xpThreshold - current.xpThreshold;
    if (span <= 0) return 1.0;
    return (xpIntoLevel / span).clamp(0.0, 1.0);
  }
}

/// Level state for [totalXp] (negative input clamps to 0 — XP
/// loss is not a concept this garden has).
GardenLevelState resolveGardenLevel(int totalXp) {
  final xp = totalXp < 0 ? 0 : totalXp;
  var current = gardenLevels.first;
  GardenLevel? next;
  for (var i = 0; i < gardenLevels.length; i++) {
    if (xp >= gardenLevels[i].xpThreshold) {
      current = gardenLevels[i];
      next = i + 1 < gardenLevels.length ? gardenLevels[i + 1] : null;
    }
  }
  return GardenLevelState(
    totalXp: xp,
    current: current,
    next: next,
    xpIntoLevel: xp - current.xpThreshold,
    xpForNextLevel: next == null ? 0 : next.xpThreshold - xp,
  );
}

/// Badge identifiers, stable for the seen-badges settings key.
abstract final class GardenBadgeId {
  static const firstSeed = 'first_seed';
  static const watering7 = 'watering_7';
  static const watering30 = 'watering_30';
  static const watering100 = 'watering_100';
  static const focusFirst = 'focus_first';
  static const focus10h = 'focus_10h';
  static const quit7 = 'quit_7';
  static const quit30 = 'quit_30';
  static const learning7 = 'learning_7';
}

/// One badge definition with its live progress.
class GardenBadge {
  const GardenBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.current,
    required this.target,
    required this.unit,
  });

  final String id;

  /// Warm Persian badge name.
  final String title;

  /// How it is earned, in garden voice («تو»).
  final String description;

  /// Icon key the UI maps to a Material icon (keeps this file
  /// free of Flutter imports so the rules stay unit-testable).
  final String iconKey;

  /// Real progress so far (capped at [target] for display).
  final int current;

  /// Progress needed to earn the badge.
  final int target;

  /// Persian unit for the progress label («روز آبیاری» …).
  final String unit;

  bool get earned => current >= target;

  /// Progress fraction 0.0–1.0 for locked badges.
  double get progress => target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}

/// The badge set, with earned state and locked progress derived
/// from [stats]. Order is the display order: seed, watering,
/// focus, quit, learning.
List<GardenBadge> resolveGardenBadges(GardenGrowthStats stats) {
  int cap(int value, int target) => value > target ? target : value;
  return [
    GardenBadge(
      id: GardenBadgeId.firstSeed,
      title: 'اولین دانه',
      description: 'اولین عادتت را در باغ کاشتی؛ همه‌چیز از همین دانه شروع شد.',
      iconKey: 'seed',
      current: (stats.habitCount > 0 || stats.wateringDays > 0) ? 1 : 0,
      target: 1,
      unit: 'دانه',
    ),
    GardenBadge(
      id: GardenBadgeId.watering7,
      title: 'هفتهٔ سبز',
      description: 'هفت روز آبیاری در باغت جمع شد.',
      iconKey: 'water',
      current: cap(stats.wateringDays, 7),
      target: 7,
      unit: 'روز آبیاری',
    ),
    GardenBadge(
      id: GardenBadgeId.watering30,
      title: 'ماه باغبانی',
      description: 'سی روز آبیاری؛ باغت دیگر تو را می‌شناسد.',
      iconKey: 'water',
      current: cap(stats.wateringDays, 30),
      target: 30,
      unit: 'روز آبیاری',
    ),
    GardenBadge(
      id: GardenBadgeId.watering100,
      title: 'باغبان صبور',
      description: 'صد روز آبیاری؛ این باغ با صبر تو ساخته شده.',
      iconKey: 'water',
      current: cap(stats.wateringDays, 100),
      target: 100,
      unit: 'روز آبیاری',
    ),
    GardenBadge(
      id: GardenBadgeId.focusFirst,
      title: 'اولین رود تمرکز',
      description: 'اولین جلسهٔ تمرکزت را به پایان رساندی.',
      iconKey: 'focus',
      current: cap(stats.focusSessions, 1),
      target: 1,
      unit: 'جلسهٔ تمرکز',
    ),
    GardenBadge(
      id: GardenBadgeId.focus10h,
      title: 'رود آرام',
      description: 'ده ساعت تمرکز واقعی؛ رودی آرام در باغت جاری است.',
      iconKey: 'focus',
      current: cap(stats.focusMinutes, 600),
      target: 600,
      unit: 'دقیقهٔ تمرکز',
    ),
    GardenBadge(
      id: GardenBadgeId.quit7,
      title: 'هفت روز روشن',
      description: 'هفت روز پاک در مسیر ترک؛ علف‌های هرز عقب نشستند.',
      iconKey: 'quit',
      current: cap(stats.bestQuitCleanDays, 7),
      target: 7,
      unit: 'روز پاک',
    ),
    GardenBadge(
      id: GardenBadgeId.quit30,
      title: 'ماه روشن',
      description: 'سی روز پاک؛ یک ماه کامل، روشن و آرام.',
      iconKey: 'quit',
      current: cap(stats.bestQuitCleanDays, 30),
      target: 30,
      unit: 'روز پاک',
    ),
    GardenBadge(
      id: GardenBadgeId.learning7,
      title: 'برگ دانایی',
      description: 'هفت روز پیاپی یادگیری؛ برگ تازه‌ای روی درختت باز شد.',
      iconKey: 'learning',
      current: cap(stats.longestLearningStreakDays, 7),
      target: 7,
      unit: 'روز یادگیری پیاپی',
    ),
  ];
}

/// Longest run of consecutive day epochs in [days] (0 when empty).
/// Used for the learning-streak badge so it reflects the best
/// real streak ever, not only the current one.
int longestConsecutiveDays(Set<int> days) {
  if (days.isEmpty) return 0;
  final sorted = days.toList()..sort();
  var best = 1;
  var run = 1;
  for (var i = 1; i < sorted.length; i++) {
    if (sorted[i] == sorted[i - 1] + 1) {
      run++;
      if (run > best) best = run;
    } else if (sorted[i] != sorted[i - 1]) {
      run = 1;
    }
  }
  return best;
}
