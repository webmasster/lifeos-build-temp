import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../../data/database/app_database.dart';
import '../achievements/achievement_models.dart';
import '../achievements/achievement_store.dart';
import '../achievements/achievement_theme.dart';
import '../challenges/challenge_store.dart';
import '../character/character_model.dart';
import '../character/character_stage.dart';
import '../character/character_tts.dart';
import '../habits/habits_controller.dart';
import '../tasks/tasks_controller.dart';
import 'clay_art.dart';
import 'garden_growth_repository.dart';
import 'garden_plant_art.dart';
import 'garden_xp.dart';

export 'garden_plant_art.dart' show gardenCelebrationBloomAsset;

/// Everything the level/badge surfaces render, derived in one
/// pass from real rows. Free for everyone — see garden_xp.dart.
class GardenGrowthState {
  const GardenGrowthState({
    required this.stats,
    required this.level,
    required this.badges,
    required this.seenBadgeIds,
    this.bonusXp = 0,
    this.achievements,
  });

  final GardenGrowthStats stats;

  /// Level from action XP + achievement bonus XP, so the
  /// strip, profile card and achievements page always agree.
  final GardenLevelState level;
  final List<GardenBadge> badges;
  final Set<String>? seenBadgeIds;

  /// Bonus XP granted by completed achievement stages
  /// (high-water mark; never decreases).
  final int bonusXp;

  /// Resolved achievement tracks for the same stats, when the
  /// provider computed them.
  final AchievementState? achievements;

  List<GardenBadge> get earnedBadges => badges.where((b) => b.earned).toList();
}

final gardenGrowthRepositoryProvider = Provider<GardenGrowthRepository>((ref) {
  return GardenGrowthRepository(ref.watch(appDatabaseProvider));
});

final gardenGrowthProvider = FutureProvider.autoDispose<GardenGrowthState>((
  ref,
) async {
  ref.watch(habitsControllerProvider);
  ref.watch(tasksControllerProvider);
  // Completed garden challenges feed the achievements track via
  // the challenge badge hook; watching keeps level/tracks live
  // when a challenge finishes.
  final completedChallenges = ref
      .watch(challengeControllerProvider)
      .completedProgramIds
      .length;
  final repo = ref.watch(gardenGrowthRepositoryProvider);
  final stats = (await repo.loadStats()).copyWith(
    completedChallenges: completedChallenges,
  );
  final seen = await repo.loadSeenBadgeIds();
  final saved = await loadAchievementProgress();
  final achievements = resolveAchievements(stats, saved: saved);
  return GardenGrowthState(
    stats: stats,
    level: resolveGardenLevel(stats.totalXp + achievements.bonusXp),
    badges: resolveGardenBadges(stats),
    seenBadgeIds: seen,
    bonusXp: achievements.bonusXp,
    achievements: achievements,
  );
});

String _fa(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('٬');
    buffer.write(digits[i]);
  }
  return toPersianDigits(buffer.toString());
}

(String, GardenIconData) _badgeClay(String iconKey) => switch (iconKey) {
  'seed' => (GardenClay.sproutPot, GardenIcons.ecoOutlined),
  'water' => (GardenClay.waterDrop, GardenIcons.waterDropOutlined),
  'focus' => (GardenClay.lotus, GardenIcons.wavesOutlined),
  'quit' => (GardenClay.quitShield, GardenIcons.wbSunnyOutlined),
  'learning' => (GardenClay.book, GardenIcons.menuBookOutlined),
  _ => (GardenClay.flower, GardenIcons.localFloristOutlined),
};

Widget _levelProgressBar(GardenLevelState level) {
  final label = level.next == null
      ? 'سطح ${level.current.name}، بالاترین مرحلهٔ باغ؛ '
            '${_fa(level.totalXp)} امتیاز رشد'
      : 'پیشرفت تا ${level.next!.name}: '
            '${_fa(level.xpForNextLevel)} امتیاز دیگر';
  return GradientProgressBar(value: level.progress, semanticLabel: label);
}

String _nextLevelText(GardenLevelState level) => level.next == null
    ? 'به بالاترین مرحلهٔ باغ رسیدی؛ امتیاز رشدت همچنان جمع می‌شه.'
    : '${_fa(level.xpForNextLevel)} امتیاز تا «${level.next!.name}»';

/// Subtle level strip for «امروز», v6 BigCard: plant on a soft
/// well, level name, bold XP number, gradient progress. Tapping
/// opens «من» where the full level card and badge grid live.
class GardenLevelTodayStrip extends ConsumerWidget {
  const GardenLevelTodayStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final growth = ref.watch(gardenGrowthProvider);
    return growth.when(
      skipLoadingOnReload: true,
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (state) {
        final level = state.level;
        return BigCard(
          padding: const EdgeInsets.all(GardenSpace.s16),
          onTap: () => goToPage(ref, NavPage.meHub),
          semanticLabel:
              'سطح باغ تو: ${level.current.name}، '
              'سطح ${_fa(level.current.level)}، '
              '${_nextLevelText(level)}. برای دیدن نشان‌ها لمس کن.',
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: ClayWell(
                  height: 72,
                  child: GardenPlantArt(
                    stage:
                        PlantStage.values[(level.current.level - 1).clamp(
                          0,
                          PlantStage.values.length - 1,
                        )],
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'باغ تو: ${level.current.name} • سطح ${_fa(level.current.level)}',
                      style: tokens
                          .subtitleStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: GardenSpace.s8),
                    _levelProgressBar(level),
                    const SizedBox(height: GardenSpace.s4),
                    Text(
                      _nextLevelText(level),
                      style: v6.quietLabelStyle(tokens),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: GardenSpace.s8),
              GardenIcon(GardenIcons.chevronLeft, color: v6.quietText),
            ],
          ),
        );
      },
    );
  }
}

/// Profile («من») section, v6: garden level BigCard with a
/// transparent XP breakdown, then the badge BigCard with clay
/// tiles. A newly earned badge gets one celebration moment the
/// first time this section sees it.
class GardenLevelProfileSection extends ConsumerStatefulWidget {
  const GardenLevelProfileSection({super.key});

  @override
  ConsumerState<GardenLevelProfileSection> createState() =>
      _GardenLevelProfileSectionState();
}

class _GardenLevelProfileSectionState
    extends ConsumerState<GardenLevelProfileSection> {
  String? _celebrationHandledFor;

  void _maybeCelebrate(GardenGrowthState state) {
    final earned = state.earnedBadges;
    final signature = earned.map((b) => b.id).join(',');
    if (_celebrationHandledFor == signature) return;
    _celebrationHandledFor = signature;
    final seen = state.seenBadgeIds;
    final unseen = seen == null
        ? earned
        : earned.where((b) => !seen.contains(b.id)).toList();
    if (unseen.isEmpty) {
      if (seen == null) {
        ref.read(gardenGrowthRepositoryProvider).saveSeenBadgeIds({}).ignore();
      }
      return;
    }
    final badge = unseen.last;
    final allSeen = {...?seen, ...earned.map((b) => b.id)};
    ref.read(gardenGrowthRepositoryProvider).saveSeenBadgeIds(allSeen).ignore();
    final themeId =
        state.achievements?.progress.selectedThemeId ??
        AchievementUnlockId.themeGarden;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showCelebration(badge, themeId: themeId);
    });
  }

  /// Character celebration: the user's own character jumps in
  /// the selected celebration theme and speaks the dialogue in
  /// Persian (existing TTS; silent + text-only when the device
  /// has no Persian voice — character_tts.dart honesty rule).
  Future<void> _showCelebration(
    GardenBadge badge, {
    required String themeId,
  }) async {
    final tokens = context.garden;
    final character = ref.read(characterProvider);
    final tts = ref.read(characterTtsProvider);
    final dialogue =
        'آفرین به تو! نشان «${badge.title}» رو گرفتی. ${badge.description}';
    final theme = celebrationThemeColors(themeId);
    tts.speak(dialogue).ignore();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final v6 = dialogContext.gardenV6;
        return AlertDialog(
          backgroundColor: v6.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
          ),
          semanticLabel: 'نشان تازه گرفتی: ${badge.title}',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: theme.gradient,
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(
                    GardenV6Tokens.radiusTile,
                  ),
                ),
                padding: const EdgeInsets.all(GardenSpace.s12),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CharacterStage(
                      config: character,
                      state: CharacterAnimState.celebrate,
                      size: 176,
                      // Finite celebration loop, then rests still.
                      ambientCycles: 8,
                      semanticLabel:
                          '${character.displayName} داره برات جشن می‌گیره',
                    ),
                    const PositionedDirectional(
                      bottom: 0,
                      end: 0,
                      child: ClayArt(
                        asset: GardenClay.trophy,
                        fallbackIcon: GardenIcons.emojiEventsOutlined,
                        size: 56,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: GardenSpace.s16),
              Text(
                'نشان تازه گرفتی!',
                textAlign: TextAlign.center,
                style: tokens.headlineStyle(color: v6.onCard),
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(
                dialogue,
                textAlign: TextAlign.center,
                style: v6.quietLabelStyle(tokens),
              ),
            ],
          ),
          actions: [
            BlackPillButton(
              label: 'چه خوب!',
              expand: false,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        );
      },
    );
    await tts.stop();
  }

  void _showBadgeDetail(GardenBadge badge) {
    final tokens = context.garden;
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final v6 = dialogContext.gardenV6;
        final (asset, icon) = _badgeClay(badge.iconKey);
        return AlertDialog(
          backgroundColor: v6.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
          ),
          title: Row(
            children: [
              ClayArt(asset: asset, fallbackIcon: icon, size: 48),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  badge.title,
                  style: tokens.headlineStyle(color: v6.onCard),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(badge.description, style: v6.quietLabelStyle(tokens)),
              const SizedBox(height: GardenSpace.s12),
              if (!badge.earned) ...[
                GradientProgressBar(
                  value: badge.target <= 0
                      ? 0
                      : (badge.current / badge.target).clamp(0.0, 1.0),
                  semanticLabel:
                      'پیشرفت نشان ${badge.title}: ${_fa(badge.current)} از ${_fa(badge.target)} ${badge.unit}',
                ),
                const SizedBox(height: GardenSpace.s8),
              ],
              Text(
                badge.earned
                    ? 'این نشان را گرفته‌ای؛ آفرین به تو و باغت.'
                    : 'تا اینجا ${_fa(badge.current)} از '
                          '${_fa(badge.target)} ${badge.unit}؛ '
                          'با قدم‌های کوچک خودت می‌رسی.',
                style: v6
                    .quietLabelStyle(tokens, color: v6.onCard)
                    .copyWith(fontSize: 14.5),
              ),
            ],
          ),
          actions: [
            GardenButton(
              label: 'بستن',
              kind: GardenButtonKind.ghost,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final growth = ref.watch(gardenGrowthProvider);
    return growth.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: GardenSpace.s24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => BigCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'سطح باغت خوانده نشد؛ باغت سر جایش است، دوباره تلاش کن.',
              style: v6
                  .quietLabelStyle(tokens, color: v6.onCard)
                  .copyWith(fontSize: 15),
            ),
            const SizedBox(height: GardenSpace.s12),
            BlackPillButton(
              label: 'دوباره تلاش کن',
              onPressed: () => ref.invalidate(gardenGrowthProvider),
            ),
          ],
        ),
      ),
      data: (state) {
        _maybeCelebrate(state);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _levelCard(context, state),
            const SizedBox(height: GardenSpace.cardGap),
            _badgeCard(context, state),
          ],
        );
      },
    );
  }

  Widget _levelCard(BuildContext context, GardenGrowthState state) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final level = state.level;
    final stats = state.stats;
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 96,
                child: ClayWell(
                  height: 96,
                  child: GardenPlantArt(
                    stage:
                        PlantStage.values[(level.current.level - 1).clamp(
                          0,
                          PlantStage.values.length - 1,
                        )],
                    size: 88,
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('سطح باغ تو', style: v6.quietLabelStyle(tokens)),
                    Text(
                      level.current.name,
                      style: tokens
                          .headlineStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          _fa(level.totalXp),
                          style: v6.bigValueStyle(tokens),
                        ),
                        const SizedBox(width: GardenSpace.s8),
                        Flexible(
                          child: Text(
                            'امتیاز رشد • سطح ${_fa(level.current.level)}',
                            style: v6.quietLabelStyle(tokens),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const ClayArt(
                asset: GardenClay.tree,
                fallbackIcon: GardenIcons.parkOutlined,
                size: 48,
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s16),
          _levelProgressBar(level),
          const SizedBox(height: GardenSpace.s8),
          Text(
            _nextLevelText(level),
            style: v6
                .quietLabelStyle(tokens, color: v6.onCard)
                .copyWith(fontSize: 14.5),
          ),
          const SizedBox(height: GardenSpace.s12),
          Text(
            'امتیاز رشد از کارهای واقعی خودت ساخته می‌شه و '
            'هیچ‌وقت به‌خاطر یک روز جاافتاده کم نمی‌شه:',
            style: v6.quietLabelStyle(tokens),
          ),
          const SizedBox(height: GardenSpace.s8),
          _xpRow(
            context,
            'آبیاری عادت‌ها',
            stats.wateringDays,
            xpPerWateringDay,
          ),
          _xpRow(
            context,
            'کارهای انجام‌شده',
            stats.completedTasks,
            xpPerCompletedTask,
          ),
          _xpRow(
            context,
            'دقیقه‌های تمرکز',
            stats.focusMinutes,
            xpPerFocusMinute,
          ),
          _xpRow(
            context,
            'مرورهای یادگیری',
            stats.learningReviews,
            xpPerLearningReview,
          ),
          if (state.bonusXp > 0)
            _xpRow(context, 'جایزهٔ مرحله‌های دستاورد', state.bonusXp, 1),
        ],
      ),
    );
  }

  Widget _xpRow(BuildContext context, String label, int count, int xpEach) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GardenSpace.s4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$label: ${_fa(count)}',
              style: v6
                  .quietLabelStyle(tokens, color: v6.onCard)
                  .copyWith(fontSize: 14.5),
            ),
          ),
          Text(
            '${_fa(count * xpEach)} امتیاز',
            style: v6.quietLabelStyle(tokens),
          ),
        ],
      ),
    );
  }

  Widget _badgeCard(BuildContext context, GardenGrowthState state) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final earnedCount = state.earnedBadges.length;
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ClayArt(
                asset: GardenClay.trophy,
                fallbackIcon: GardenIcons.emojiEventsOutlined,
                size: 44,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نشان‌های باغ',
                      style: tokens
                          .headlineStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${_fa(earnedCount)} از ${_fa(state.badges.length)} نشان را '
                      'گرفته‌ای؛ برای همه رایگان‌اند و هیچ‌وقت گرفته نمی‌شن.',
                      style: v6.quietLabelStyle(tokens),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: GardenSpace.cardGap,
              mainAxisSpacing: GardenSpace.cardGap,
              mainAxisExtent:
                  188 *
                  (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
                    1.0,
                    1.7,
                  ),
            ),
            itemCount: state.badges.length,
            itemBuilder: (context, index) =>
                _badgeTile(context, state.badges[index]),
          ),
        ],
      ),
    );
  }

  Widget _badgeTile(BuildContext context, GardenBadge badge) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final earned = badge.earned;
    final (asset, icon) = _badgeClay(badge.iconKey);
    final progressText = earned
        ? 'گرفته شد'
        : '${_fa(badge.current)} از ${_fa(badge.target)}';
    return Semantics(
      container: true,
      button: true,
      label:
          'نشان ${badge.title}، '
          '${earned ? 'گرفته شده' : 'هنوز گرفته نشده؛ پیشرفت $progressText ${badge.unit}'}',
      onTap: () => _showBadgeDetail(badge),
      child: ExcludeSemantics(
        child: GardenPressable(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => _showBadgeDetail(badge),
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
              child: Container(
                decoration: BoxDecoration(
                  color: earned ? v6.tileGround : Colors.transparent,
                  borderRadius: BorderRadius.circular(
                    GardenV6Tokens.radiusTile,
                  ),
                ),
                padding: const EdgeInsets.all(GardenSpace.s8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Earned clay in full colour; locked clay is
                    // quieted by opacity only — title/progress
                    // keep full-contrast text either way.
                    Opacity(
                      opacity: earned ? 1 : 0.45,
                      child: ClayArt(
                        asset: asset,
                        fallbackIcon: icon,
                        size: 56,
                      ),
                    ),
                    const SizedBox(height: GardenSpace.s8),
                    Text(
                      badge.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tokens
                          .labelStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      progressText,
                      textAlign: TextAlign.center,
                      style: v6.quietLabelStyle(tokens),
                    ),
                    if (!earned) ...[
                      const SizedBox(height: GardenSpace.s4),
                      GradientProgressBar(
                        value: badge.target <= 0
                            ? 0
                            : (badge.current / badge.target).clamp(0.0, 1.0),
                        height: 5,
                        semanticLabel: 'پیشرفت نشان ${badge.title}',
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
