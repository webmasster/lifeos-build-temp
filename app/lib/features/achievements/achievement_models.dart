import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_remnants.dart';
import '../garden_growth/garden_xp.dart';

/// Game-like achievements «دستاوردهای باغ» — challenge tracks
/// with stages, built ON TOP of the existing garden level /
/// badges / challenges, never beside them:
///
/// * Progress is the same real aggregates XP and badges already
///   derive from ([GardenGrowthStats] — tasks, watering, focus,
///   learning, streaks) plus completed garden challenges
///   (challenge_store's badge hook). No parallel counter, no
///   fake data.
/// * Each track is a path of stages (levels). Crossing a stage
///   grants bonus XP (added to the garden level), sometimes one
///   of the EXISTING badges (same id — the badge grid and the
///   track agree), a text celebration dialog with Persian
///   dialogue, and sometimes an unlockable (celebration theme /
///   badge frame — new cosmetics, so nothing the user already
///   has is ever locked away retroactively).
/// * Never punitive: there is no loss term anywhere. Unlocked
///   stages, bonus XP and unlockables are persisted as a
///   high-water mark ([AchievementProgress]); correcting or
///   deleting a record later can slow future progress but can
///   never take a reward back.
/// * Free for everyone, like level and badges (garden_xp.dart):
///   the celebration of real progress is not a paywall surface.
///
/// This file is pure Dart so every rule is unit-testable.

/// Real aggregates a track can count.
enum AchievementMetric {
  completedTasks,
  wateringDays,
  bestHabitStreakDays,
  focusMinutes,
  learningReviews,
  completedChallenges,
  activeDays,
}

extension AchievementMetricValue on AchievementMetric {
  int valueOf(GardenGrowthStats stats) => switch (this) {
    AchievementMetric.completedTasks => stats.completedTasks,
    AchievementMetric.wateringDays => stats.wateringDays,
    AchievementMetric.bestHabitStreakDays => stats.bestHabitStreakDays,
    AchievementMetric.focusMinutes => stats.focusMinutes,
    AchievementMetric.learningReviews => stats.learningReviews,
    AchievementMetric.completedChallenges => stats.completedChallenges,
    AchievementMetric.activeDays => stats.activeDays,
  };
}

/// One stage (level) on a track: reach [target] on the track's
/// metric and the reward is yours, forever.
class AchievementStage {
  const AchievementStage({
    required this.target,
    required this.title,
    required this.xpReward,
    this.badgeId,
    this.unlockId,
  });

  /// Metric value needed to complete this stage.
  final int target;

  /// Warm Persian stage name («تو» voice).
  final String title;

  /// Bonus XP granted once, on completion. Added to the garden
  /// level on top of the action XP table.
  final int xpReward;

  /// Existing garden badge this stage also earns (same id as
  /// [GardenBadgeId]), when the stage and badge coincide.
  final String? badgeId;

  /// Unlockable granted by this stage, when it has one.
  final String? unlockId;
}

/// One challenge track: a themed path of stages over one real
/// metric.
class AchievementTrack {
  const AchievementTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.iconKey,
    required this.metric,
    required this.unit,
    required this.stages,
  });

  /// Stable id; stage ids are `'$id:${stage.target}'`.
  final String id;
  final String title;
  final String subtitle;

  /// Icon/clay key the UI maps to art (keeps this file pure).
  final String iconKey;
  final AchievementMetric metric;

  /// Persian unit for progress labels («کار انجام‌شده» …).
  final String unit;

  /// Stages in ascending [AchievementStage.target] order.
  final List<AchievementStage> stages;

  String stageId(AchievementStage stage) => '$id:${stage.target}';
}

/// Unlockable cosmetics. Themes recolour the celebration
/// dialog backdrop (Phase 2: no visual character); frames ring
/// the earned badges/tracks on the achievements page. App
/// theme mode stays exactly as free as it was; nothing already
/// owned is gated.
enum UnlockKind { celebrationTheme, badgeFrame }

class AchievementUnlock {
  const AchievementUnlock({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    this.defaultUnlocked = false,
  });

  final String id;
  final UnlockKind kind;
  final String title;
  final String description;

  /// The starting look everyone has from day one.
  final bool defaultUnlocked;
}

abstract final class AchievementUnlockId {
  static const themeGarden = 'theme_garden';
  static const themeSunrise = 'theme_sunrise';
  static const themeNight = 'theme_night';
  static const themeBloom = 'theme_bloom';
  static const frameLeaf = 'frame_leaf';
  static const frameGold = 'frame_gold';
  static const frameStar = 'frame_star';
}

const List<AchievementUnlock> achievementUnlocks = [
  AchievementUnlock(
    id: AchievementUnlockId.themeGarden,
    kind: UnlockKind.celebrationTheme,
    title: 'جشن باغ',
    description: 'تم همیشگی جشن نشانت؛ از اول مال توئه.',
    defaultUnlocked: true,
  ),
  AchievementUnlock(
    id: AchievementUnlockId.themeSunrise,
    kind: UnlockKind.celebrationTheme,
    title: 'جشن طلوع',
    description: 'با تموم کردن ۱۰ کار باز می‌شه؛ جشنت رنگ طلوع می‌گیره.',
  ),
  AchievementUnlock(
    id: AchievementUnlockId.themeNight,
    kind: UnlockKind.celebrationTheme,
    title: 'جشن شب باغ',
    description: 'با ۵ ساعت تمرکز باز می‌شه؛ جشن زیر نور ماه.',
  ),
  AchievementUnlock(
    id: AchievementUnlockId.themeBloom,
    kind: UnlockKind.celebrationTheme,
    title: 'جشن شکوفه',
    description: 'با تموم کردن اولین چالش باغ باز می‌شه.',
  ),
  AchievementUnlock(
    id: AchievementUnlockId.frameLeaf,
    kind: UnlockKind.badgeFrame,
    title: 'قاب برگی',
    description: 'قاب همیشگی نشان‌هات؛ از اول مال توئه.',
    defaultUnlocked: true,
  ),
  AchievementUnlock(
    id: AchievementUnlockId.frameGold,
    kind: UnlockKind.badgeFrame,
    title: 'قاب طلایی',
    description: 'با رگهٔ ۷ روزهٔ آبیاری باز می‌شه؛ نشان‌هات طلایی می‌شن.',
  ),
  AchievementUnlock(
    id: AchievementUnlockId.frameStar,
    kind: UnlockKind.badgeFrame,
    title: 'قاب ستاره‌ای',
    description: 'با ۵۰ مرور یادگیری باز می‌شه.',
  ),
];

AchievementUnlock? achievementUnlockById(String id) {
  for (final unlock in achievementUnlocks) {
    if (unlock.id == id) return unlock;
  }
  return null;
}

/// The track library. Targets are real, reachable steps: the
/// first stage of every track lands in the first days, later
/// stages ask for weeks of real care. Stage XP is a bonus on
/// top of action XP, sized so a stage feels like a level-up
/// nudge, never a shortcut past the garden ladder.
const List<AchievementTrack> achievementTracks = [
  AchievementTrack(
    id: 'tasks',
    title: 'مسیر کارها',
    subtitle: 'هر کاری که تموم می‌کنی، یه قدم روی این مسیره.',
    iconKey: 'tasks',
    metric: AchievementMetric.completedTasks,
    unit: 'کار انجام‌شده',
    stages: [
      AchievementStage(target: 1, title: 'اولین قدم', xpReward: 20),
      AchievementStage(
        target: 10,
        title: 'ده کار تمیز',
        xpReward: 50,
        unlockId: AchievementUnlockId.themeSunrise,
      ),
      AchievementStage(target: 30, title: 'دستِ کاربلد', xpReward: 100),
      AchievementStage(target: 75, title: 'کوه کارها', xpReward: 200),
      AchievementStage(target: 150, title: 'افسانهٔ برنامه', xpReward: 350),
    ],
  ),
  AchievementTrack(
    id: 'watering',
    title: 'مسیر آبیاری',
    subtitle: 'روزهای آبیاری عادت‌هات؛ باغت با همین‌ها بزرگ می‌شه.',
    iconKey: 'water',
    metric: AchievementMetric.wateringDays,
    unit: 'روز آبیاری',
    stages: [
      AchievementStage(
        target: 7,
        title: 'هفتهٔ سبز',
        xpReward: 40,
        badgeId: GardenBadgeId.watering7,
      ),
      AchievementStage(
        target: 30,
        title: 'ماه باغبانی',
        xpReward: 100,
        badgeId: GardenBadgeId.watering30,
      ),
      AchievementStage(
        target: 100,
        title: 'باغبان صبور',
        xpReward: 250,
        badgeId: GardenBadgeId.watering100,
      ),
      AchievementStage(target: 250, title: 'نگهبان باغ', xpReward: 450),
    ],
  ),
  AchievementTrack(
    id: 'streak',
    title: 'مسیر رگه',
    subtitle: 'بهترین رگهٔ پیاپی آبیاریت؛ یه روز جاافتاده چیزی رو نمی‌گیره.',
    iconKey: 'streak',
    metric: AchievementMetric.bestHabitStreakDays,
    unit: 'روز پیاپی',
    stages: [
      AchievementStage(target: 3, title: 'سه روز پیاپی', xpReward: 30),
      AchievementStage(
        target: 7,
        title: 'یه هفتهٔ کامل',
        xpReward: 70,
        unlockId: AchievementUnlockId.frameGold,
      ),
      AchievementStage(target: 14, title: 'دو هفتهٔ سبز', xpReward: 130),
      AchievementStage(target: 21, title: 'عادت جاافتاده', xpReward: 220),
      AchievementStage(target: 45, title: 'رگهٔ طلایی', xpReward: 400),
    ],
  ),
  AchievementTrack(
    id: 'focus',
    title: 'مسیر تمرکز',
    subtitle: 'دقیقه‌های تمرکز واقعی؛ رود آروم باغت.',
    iconKey: 'focus',
    metric: AchievementMetric.focusMinutes,
    unit: 'دقیقهٔ تمرکز',
    stages: [
      AchievementStage(target: 25, title: 'اولین رود', xpReward: 30),
      AchievementStage(target: 150, title: 'جریان آروم', xpReward: 80),
      AchievementStage(
        target: 300,
        title: 'پنج ساعت حضور',
        xpReward: 150,
        unlockId: AchievementUnlockId.themeNight,
      ),
      AchievementStage(
        target: 600,
        title: 'رود آرام',
        xpReward: 280,
        badgeId: GardenBadgeId.focus10h,
      ),
      AchievementStage(target: 1500, title: 'دریای تمرکز', xpReward: 500),
    ],
  ),
  AchievementTrack(
    id: 'learning',
    title: 'مسیر یادگیری',
    subtitle: 'مرورهایی که انجام دادی؛ برگ‌های تازهٔ درخت دانایی‌ت.',
    iconKey: 'learning',
    metric: AchievementMetric.learningReviews,
    unit: 'مرور یادگیری',
    stages: [
      AchievementStage(target: 5, title: 'اولین برگ', xpReward: 30),
      AchievementStage(target: 20, title: 'شاخهٔ تازه', xpReward: 80),
      AchievementStage(
        target: 50,
        title: 'درخت دانایی',
        xpReward: 160,
        unlockId: AchievementUnlockId.frameStar,
      ),
      AchievementStage(target: 120, title: 'کتابخونهٔ باغ', xpReward: 300),
    ],
  ),
  AchievementTrack(
    id: 'challenges',
    title: 'مسیر چالش‌ها',
    subtitle: 'چالش‌های باغی که به گل رسوندی.',
    iconKey: 'challenges',
    metric: AchievementMetric.completedChallenges,
    unit: 'چالش تموم‌شده',
    stages: [
      AchievementStage(
        target: 1,
        title: 'اولین گل چالش',
        xpReward: 60,
        unlockId: AchievementUnlockId.themeBloom,
      ),
      AchievementStage(target: 3, title: 'سه مسیر سبز', xpReward: 150),
      AchievementStage(target: 6, title: 'همهٔ مسیرها', xpReward: 320),
    ],
  ),
  AchievementTrack(
    id: 'garden-days',
    title: 'مسیر روزهای باغ',
    subtitle: 'روزهایی که اومدی و یه قدم برداشتی؛ همین اومدن مهمه.',
    iconKey: 'days',
    metric: AchievementMetric.activeDays,
    unit: 'روز باغ',
    stages: [
      AchievementStage(target: 3, title: 'سه روز اومدی', xpReward: 25),
      AchievementStage(target: 14, title: 'دو هفته همراهی', xpReward: 90),
      AchievementStage(target: 30, title: 'یه ماه با باغت', xpReward: 180),
      AchievementStage(target: 90, title: 'فصل باغبانی', xpReward: 380),
    ],
  ),
];

/// Live progress on one track, from real [GardenGrowthStats]
/// merged with the persisted high-water mark: a stage once
/// unlocked stays complete even if the metric later dips
/// (record correction), so [completedStages] is the union of
/// "reached now" and "unlocked before".
class TrackProgress {
  const TrackProgress({
    required this.track,
    required this.current,
    required this.completedStageIds,
  });

  final AchievementTrack track;

  /// Real metric value right now (never negative).
  final int current;

  /// Stage ids complete by data or by persisted unlock.
  final Set<String> completedStageIds;

  List<AchievementStage> get completedStages => [
    for (final stage in track.stages)
      if (completedStageIds.contains(track.stageId(stage))) stage,
  ];

  /// Next stage to reach, or null when the track is finished.
  AchievementStage? get nextStage {
    for (final stage in track.stages) {
      if (!completedStageIds.contains(track.stageId(stage))) return stage;
    }
    return null;
  }

  bool get isFinished => nextStage == null;

  /// Progress toward [nextStage] from the previous stage's
  /// target (0.0–1.0; 1.0 when finished).
  double get nextFraction {
    final next = nextStage;
    if (next == null) return 1;
    var floor = 0;
    for (final stage in track.stages) {
      if (stage.target < next.target && stage.target > floor) {
        floor = stage.target;
      }
    }
    final span = next.target - floor;
    if (span <= 0) return 1;
    return ((current - floor) / span).clamp(0.0, 1.0);
  }

  /// Still needed for [nextStage] (0 when finished).
  int get remainingForNext {
    final next = nextStage;
    if (next == null) return 0;
    final left = next.target - current;
    return left < 0 ? 0 : left;
  }

  /// Bonus XP this track has granted so far.
  int get bonusXp =>
      completedStages.fold(0, (sum, stage) => sum + stage.xpReward);
}

/// Persisted achievement state: the high-water mark that makes
/// rewards permanent. Stored as JSON in SharedPreferences by
/// the store; shape owned here so it stays unit-testable.
class AchievementProgress {
  const AchievementProgress({
    this.initialized = false,
    this.unlockedStageIds = const {},
    this.unlockedRewardIds = const {},
    this.seenCelebrationIds = const {},
    this.bonusXpHighWater = 0,
    this.selectedThemeId = AchievementUnlockId.themeGarden,
    this.selectedFrameId = AchievementUnlockId.frameLeaf,
  });

  /// False until the first sync: an existing garden may already
  /// have crossed many stages, and its first visit celebrates
  /// the best one instead of an avalanche (same rule as badges).
  final bool initialized;

  /// Every stage ever unlocked. Only ever grows.
  final Set<String> unlockedStageIds;

  /// Every unlockable ever granted (defaults included once
  /// initialized). Only ever grows.
  final Set<String> unlockedRewardIds;

  /// Stages whose celebration dialog was already shown.
  final Set<String> seenCelebrationIds;

  /// Highest bonus XP ever granted. Only ever grows, so the
  /// garden level never drops because a record was corrected.
  final int bonusXpHighWater;

  final String selectedThemeId;
  final String selectedFrameId;

  bool isUnlocked(String unlockId) =>
      unlockedRewardIds.contains(unlockId) ||
      (achievementUnlockById(unlockId)?.defaultUnlocked ?? false);

  AchievementProgress copyWith({
    bool? initialized,
    Set<String>? unlockedStageIds,
    Set<String>? unlockedRewardIds,
    Set<String>? seenCelebrationIds,
    int? bonusXpHighWater,
    String? selectedThemeId,
    String? selectedFrameId,
  }) => AchievementProgress(
    initialized: initialized ?? this.initialized,
    unlockedStageIds: unlockedStageIds ?? this.unlockedStageIds,
    unlockedRewardIds: unlockedRewardIds ?? this.unlockedRewardIds,
    seenCelebrationIds: seenCelebrationIds ?? this.seenCelebrationIds,
    bonusXpHighWater: bonusXpHighWater ?? this.bonusXpHighWater,
    selectedThemeId: selectedThemeId ?? this.selectedThemeId,
    selectedFrameId: selectedFrameId ?? this.selectedFrameId,
  );

  Map<String, Object?> toJson() => {
    'initialized': initialized,
    'unlockedStageIds': unlockedStageIds.toList()..sort(),
    'unlockedRewardIds': unlockedRewardIds.toList()..sort(),
    'seenCelebrationIds': seenCelebrationIds.toList()..sort(),
    'bonusXpHighWater': bonusXpHighWater,
    'selectedThemeId': selectedThemeId,
    'selectedFrameId': selectedFrameId,
  };

  static AchievementProgress fromJson(Object? json) {
    if (json is! Map) return const AchievementProgress();
    Set<String> ids(Object? value) =>
        value is List ? value.whereType<String>().toSet() : <String>{};
    final bonus = json['bonusXpHighWater'];
    final theme = json['selectedThemeId'];
    final frame = json['selectedFrameId'];
    return AchievementProgress(
      initialized: json['initialized'] == true,
      unlockedStageIds: ids(json['unlockedStageIds']),
      unlockedRewardIds: ids(json['unlockedRewardIds']),
      seenCelebrationIds: ids(json['seenCelebrationIds']),
      bonusXpHighWater: bonus is int && bonus > 0 ? bonus : 0,
      selectedThemeId: theme is String
          ? theme
          : AchievementUnlockId.themeGarden,
      selectedFrameId: frame is String ? frame : AchievementUnlockId.frameLeaf,
    );
  }
}

/// One stage completion to celebrate: the stage, its track and
/// the Persian celebration text shown in the dialog («تو» voice).
class StageCelebration {
  const StageCelebration({required this.track, required this.stage});

  final AchievementTrack track;
  final AchievementStage stage;

  String get stageId => track.stageId(stage);

  /// Spoken + shown dialogue, localized. Stage/track names come
  /// from the app_locale lookup by id (the model fields are the
  /// Persian reference text); honest numbers come from the stage
  /// definition, never invented at display time.
  String dialogue(AppStrings strings) => strings.rmStageCelebration
      .replaceAll('{stage}', strings.stageTitle(track.id, stage.target))
      .replaceAll('{track}', strings.trackTitle(track.id))
      .replaceAll('{xp}', strings.number(stage.xpReward));

  /// Persian reference dialogue; display sites use [dialogue].
  String get dialogueFa => dialogue(const AppStrings(AppLanguage.fa));
}

/// Everything the achievements UI renders, resolved in one pass.
class AchievementState {
  const AchievementState({
    required this.tracks,
    required this.progress,
    required this.bonusXp,
    required this.pendingCelebrations,
  });

  final List<TrackProgress> tracks;

  /// Persisted high-water state after merging current data.
  final AchievementProgress progress;

  /// Effective bonus XP: derived from completed stages, floored
  /// by the persisted high-water mark. Never decreases.
  final int bonusXp;

  /// Newly unlocked stages whose celebration has not been
  /// shown, best (latest) last. On the very first sync this is
  /// at most one — the rest are marked seen silently, rewards
  /// still granted.
  final List<StageCelebration> pendingCelebrations;

  int get completedStageCount =>
      tracks.fold(0, (sum, t) => sum + t.completedStages.length);

  int get totalStageCount =>
      tracks.fold(0, (sum, t) => sum + t.track.stages.length);

  /// The closest next stage across tracks (smallest fraction
  /// remaining), for the «قدم بعدی تو» hero line. Null when
  /// every track is finished.
  TrackProgress? get closestTrack {
    TrackProgress? best;
    for (final track in tracks) {
      if (track.isFinished) continue;
      if (best == null || track.nextFraction > best.nextFraction) {
        best = track;
      }
    }
    return best;
  }
}

/// Resolves tracks + rewards from real [stats] merged with the
/// persisted [saved] high-water mark. Pure: the caller persists
/// [AchievementState.progress] when it changed.
AchievementState resolveAchievements(
  GardenGrowthStats stats, {
  AchievementProgress saved = const AchievementProgress(),
}) {
  final unlockedStages = {...saved.unlockedStageIds};
  final unlockedRewards = {
    ...saved.unlockedRewardIds,
    for (final unlock in achievementUnlocks)
      if (unlock.defaultUnlocked) unlock.id,
  };
  final newlyUnlocked = <StageCelebration>[];

  final tracks = <TrackProgress>[];
  for (final track in achievementTracks) {
    final current = track.metric.valueOf(stats);
    final value = current < 0 ? 0 : current;
    final completed = <String>{};
    for (final stage in track.stages) {
      final id = track.stageId(stage);
      final reached = value >= stage.target;
      if (reached || saved.unlockedStageIds.contains(id)) {
        completed.add(id);
        if (reached && !saved.unlockedStageIds.contains(id)) {
          newlyUnlocked.add(StageCelebration(track: track, stage: stage));
        }
        if (stage.unlockId != null) unlockedRewards.add(stage.unlockId!);
      }
    }
    unlockedStages.addAll(completed);
    tracks.add(
      TrackProgress(track: track, current: value, completedStageIds: completed),
    );
  }

  final derivedBonus = tracks.fold(0, (sum, t) => sum + t.bonusXp);
  final bonusXp = derivedBonus > saved.bonusXpHighWater
      ? derivedBonus
      : saved.bonusXpHighWater;

  // Celebration queue: unseen newly unlocked stages. First sync
  // ever celebrates only the best one (last in track order);
  // the rest count as seen so the user is not buried in dialogs
  // for history they already lived.
  final unseen = [
    for (final celebration in newlyUnlocked)
      if (!saved.seenCelebrationIds.contains(celebration.stageId)) celebration,
  ];
  final pending = !saved.initialized && unseen.length > 1
      ? [unseen.last]
      : unseen;
  final seen = {
    ...saved.seenCelebrationIds,
    if (!saved.initialized)
      for (final celebration in unseen)
        if (!pending.contains(celebration)) celebration.stageId,
  };

  // Selection honesty: a selected theme/frame that is not
  // unlocked (corrupt or hand-edited prefs) falls back to the
  // default instead of rendering a locked cosmetic as owned.
  String honestSelection(String id, String fallback) {
    final unlock = achievementUnlockById(id);
    if (unlock == null) return fallback;
    return unlockedRewards.contains(id) || unlock.defaultUnlocked
        ? id
        : fallback;
  }

  final progress = AchievementProgress(
    initialized: true,
    unlockedStageIds: unlockedStages,
    unlockedRewardIds: unlockedRewards,
    seenCelebrationIds: seen,
    bonusXpHighWater: bonusXp,
    selectedThemeId: honestSelection(
      saved.selectedThemeId,
      AchievementUnlockId.themeGarden,
    ),
    selectedFrameId: honestSelection(
      saved.selectedFrameId,
      AchievementUnlockId.frameLeaf,
    ),
  );

  return AchievementState(
    tracks: tracks,
    progress: progress,
    bonusXp: bonusXp,
    pendingCelebrations: pending,
  );
}

/// Bonus XP for [stats] given the persisted high-water mark —
/// the garden level provider uses this so level, tracks and
/// rewards always agree.
int achievementBonusXp(
  GardenGrowthStats stats, {
  AchievementProgress saved = const AchievementProgress(),
}) => resolveAchievements(stats, saved: saved).bonusXp;
