import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../character/character_model.dart';
import '../character/character_stage.dart';
import '../character/character_tts.dart';
import '../garden_growth/clay_art.dart';
import '../garden_growth/garden_growth_widgets.dart';
import '../garden_growth/garden_xp.dart';
import '../hubs/garden_v2_kit.dart';
import 'achievement_models.dart';
import 'achievement_store.dart';
import 'achievement_theme.dart';

String _fa(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('٬');
    buffer.write(digits[i]);
  }
  return toPersianDigits(buffer.toString());
}

(String, GardenIconData) _clayFor(String iconKey) => switch (iconKey) {
  'tasks' => (GardenClay.calendar, GardenIcons.taskAltOutlined),
  'water' => (GardenClay.waterDrop, GardenIcons.waterDropOutlined),
  'streak' => (GardenClay.flameStreak, GardenIcons.localFireDepartmentOutlined),
  'focus' => (GardenClay.lotus, GardenIcons.wavesOutlined),
  'learning' => (GardenClay.book, GardenIcons.menuBookOutlined),
  'challenges' => (GardenClay.goalMountain, GardenIcons.routeOutlined),
  'days' => (GardenClay.sun, GardenIcons.wbSunnyOutlined),
  'seed' => (GardenClay.sproutPot, GardenIcons.ecoOutlined),
  'quit' => (GardenClay.quitShield, GardenIcons.wbSunnyOutlined),
  _ => (GardenClay.flower, GardenIcons.localFloristOutlined),
};

/// Achievements «دستاوردهای باغ»: game-like challenge tracks
/// with stages over the user's real tasks / habits / focus /
/// learning / streaks / completed challenges. Rewards are bonus
/// XP (into the existing garden level), the existing badges,
/// a character celebration with spoken Persian dialogue, and
/// unlockable celebration themes / badge frames. Nothing is
/// ever taken back (achievement_models.dart).
class AchievementsPage extends ConsumerStatefulWidget {
  const AchievementsPage({super.key});

  @override
  ConsumerState<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends ConsumerState<AchievementsPage> {
  String? _syncedSignature;
  bool _celebrating = false;

  String _signature(GardenGrowthStats s) =>
      '${s.completedTasks}|${s.wateringDays}|${s.bestHabitStreakDays}|'
      '${s.focusMinutes}|${s.learningReviews}|${s.completedChallenges}|'
      '${s.activeDays}';

  /// Persists the high-water mark once per real-data change and
  /// celebrates newly unlocked stages, one dialog at a time.
  void _maybeSync(GardenGrowthState growth) {
    final signature = _signature(growth.stats);
    if (_syncedSignature == signature || _celebrating) return;
    _syncedSignature = signature;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final resolved = await ref
          .read(achievementControllerProvider.notifier)
          .syncWith(growth.stats);
      if (!mounted) return;
      for (final celebration in resolved.pendingCelebrations) {
        if (!mounted) return;
        _celebrating = true;
        await _showCelebration(
          celebration,
          themeId: resolved.progress.selectedThemeId,
        );
        _celebrating = false;
        await ref
            .read(achievementControllerProvider.notifier)
            .markCelebrationsSeen([celebration.stageId]);
      }
    });
  }

  Future<void> _showCelebration(
    StageCelebration celebration, {
    required String themeId,
  }) async {
    final tokens = context.garden;
    final character = ref.read(characterProvider);
    final tts = ref.read(characterTtsProvider);
    final theme = celebrationThemeColors(themeId);
    final stage = celebration.stage;
    final badgeTitle = stage.badgeId == null
        ? null
        : resolveGardenBadges(
            const GardenGrowthStats(
              habitCount: 1,
              wateringDays: 1000,
              focusSessions: 99,
              focusMinutes: 100000,
              longestLearningStreakDays: 99,
              bestQuitCleanDays: 99,
            ),
          ).where((b) => b.id == stage.badgeId).firstOrNull?.title;
    final unlockTitle = stage.unlockId == null
        ? null
        : achievementUnlockById(stage.unlockId!)?.title;
    tts.speak(celebration.dialogueFa).ignore();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final v6 = dialogContext.gardenV6;
        return AlertDialog(
          backgroundColor: v6.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
          ),
          semanticLabel:
              'مرحلهٔ تازه تموم شد: ${stage.title} از '
              '${celebration.track.title}',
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
                'مرحلهٔ «${stage.title}» تموم شد!',
                textAlign: TextAlign.center,
                style: tokens.headlineStyle(color: v6.onCard),
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(
                celebration.dialogueFa,
                textAlign: TextAlign.center,
                style: v6.quietLabelStyle(tokens),
              ),
              const SizedBox(height: GardenSpace.s16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: GardenSpace.s8,
                runSpacing: GardenSpace.s8,
                children: [
                  GardenV6Pill(
                    label: '+${_fa(stage.xpReward)} امتیاز رشد',
                    icon: GardenIcons.autoAwesomeOutlined,
                  ),
                  if (badgeTitle != null)
                    GardenV6Pill(
                      label: 'نشان «$badgeTitle»',
                      icon: GardenIcons.emojiEventsOutlined,
                    ),
                  if (unlockTitle != null)
                    GardenV6Pill(
                      label: '«$unlockTitle» باز شد',
                      icon: GardenIcons.lockOpenOutlined,
                    ),
                ],
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: GardenButton(
                    label: 'دوباره بگو',
                    kind: GardenButtonKind.secondary,
                    expand: true,
                    height: GardenV6Tokens.ctaHeight,
                    onPressed: () => tts.speak(celebration.dialogueFa),
                  ),
                ),
                const SizedBox(width: GardenSpace.cardGap),
                Expanded(
                  child: BlackPillButton(
                    label: 'عالیه',
                    radius: GardenV6Tokens.radiusButton,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
    await tts.stop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final growth = ref.watch(gardenGrowthProvider);
    final saved = ref.watch(achievementControllerProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: growth.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(GardenSpace.page),
              child: GardenV2Skeleton(rows: 4),
            ),
            error: (_, __) => ListView(
              padding: const EdgeInsets.all(GardenSpace.page),
              children: [
                _header(context),
                const SizedBox(height: GardenSpace.s20),
                BigCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'دستاوردهات خوانده نشد؛ باغت سر جاشه، دوباره تلاش کن.',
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
              ],
            ),
            data: (state) {
              _maybeSync(state);
              final resolved = resolveAchievements(state.stats, saved: saved);
              return ListView(
                padding: const EdgeInsets.fromLTRB(
                  GardenSpace.page,
                  GardenSpace.s16,
                  GardenSpace.page,
                  GardenSpace.s48,
                ),
                children: [
                  _header(context),
                  const SizedBox(height: GardenSpace.s20),
                  MeshHero(
                    eyebrow: 'دستاوردهای تو',
                    value:
                        '${_fa(resolved.completedStageCount)} از '
                        '${_fa(resolved.totalStageCount)}',
                    label:
                        'مرحله تموم کردی • باغت «${state.level.current.name}»ه '
                        '(سطح ${_fa(state.level.current.level)}) • '
                        '${_fa(resolved.bonusXp)} امتیاز جایزه گرفتی',
                    semanticLabel:
                        '${_fa(resolved.completedStageCount)} از '
                        '${_fa(resolved.totalStageCount)} مرحله تموم شده؛ '
                        'سطح باغ ${_fa(state.level.current.level)}، '
                        '${state.level.current.name}',
                    child: GradientProgressBar(
                      value: state.level.progress,
                      semanticLabel: 'پیشرفت تا سطح بعدی باغ',
                    ),
                  ),
                  if (resolved.closestTrack != null) ...[
                    const SizedBox(height: GardenSpace.cardGap),
                    _nextStepCard(context, resolved.closestTrack!),
                  ],
                  const SizedBox(height: GardenSpace.sectionGap),
                  _sectionTitle(context, 'مسیرهای چالش'),
                  const SizedBox(height: GardenSpace.sectionHeaderGap),
                  for (var i = 0; i < resolved.tracks.length; i++) ...[
                    GardenV2Entrance(
                      index: i + 1,
                      child: _trackCard(
                        context,
                        resolved.tracks[i],
                        frameId: resolved.progress.selectedFrameId,
                      ),
                    ),
                    if (i + 1 < resolved.tracks.length)
                      const SizedBox(height: GardenSpace.cardGap),
                  ],
                  const SizedBox(height: GardenSpace.sectionGap),
                  _sectionTitle(context, 'نشان‌های باغ'),
                  const SizedBox(height: GardenSpace.sectionHeaderGap),
                  _badgesCard(context, state, resolved),
                  const SizedBox(height: GardenSpace.sectionGap),
                  _sectionTitle(context, 'جشن و قاب تو'),
                  const SizedBox(height: GardenSpace.sectionHeaderGap),
                  _unlocksCard(context, resolved),
                  const SizedBox(height: GardenSpace.cardGap),
                  _howItWorksCard(context),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          button: true,
          label: 'برگشت',
          onTap: () => Navigator.of(context).pop(),
          child: ExcludeSemantics(
            child: GardenPressable(
              child: Material(
                color: v6.card,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: SizedBox.square(
                    dimension: GardenV6Tokens.secondaryHeight,
                    child: Center(
                      child: GardenIcon(
                        GardenIcons.arrowForwardOutlined,
                        color: v6.onCard,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: GardenSpace.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'دستاوردهای باغ',
                style: tokens
                    .titleStyle(color: v6.onCard)
                    .copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
              ),
              Text(
                'مسیرها رو با قدم‌های واقعی خودت جلو ببر؛ جایزه‌ها مال تو می‌مونن.',
                style: v6.quietLabelStyle(tokens),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Text(
      title,
      style: tokens
          .headlineStyle(color: v6.onCard)
          .copyWith(fontWeight: FontWeight.w700),
    );
  }

  Widget _nextStepCard(BuildContext context, TrackProgress track) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final next = track.nextStage!;
    final (asset, icon) = _clayFor(track.track.iconKey);
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      semanticLabel:
          'قدم بعدی تو: ${_fa(track.remainingForNext)} ${track.track.unit} '
          'تا مرحلهٔ ${next.title} از ${track.track.title}',
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: ClayWell(
              height: 72,
              child: ClayArt(asset: asset, fallbackIcon: icon, size: 56),
            ),
          ),
          const SizedBox(width: GardenSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('قدم بعدی تو', style: v6.quietLabelStyle(tokens)),
                Text(
                  '${_fa(track.remainingForNext)} ${track.track.unit} تا '
                  '«${next.title}»',
                  style: tokens
                      .subtitleStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
                ),
                Text(
                  '${track.track.title} • جایزه: '
                  '${_fa(next.xpReward)} امتیاز رشد',
                  style: v6.quietLabelStyle(tokens),
                ),
              ],
            ),
          ),
          const ClayArt(
            asset: GardenClay.flower,
            fallbackIcon: GardenIcons.localFloristOutlined,
            size: 44,
          ),
        ],
      ),
    );
  }

  Widget _trackCard(
    BuildContext context,
    TrackProgress progress, {
    required String frameId,
  }) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final track = progress.track;
    final next = progress.nextStage;
    final (asset, icon) = _clayFor(track.iconKey);
    final nextUnlock = next?.unlockId == null
        ? null
        : achievementUnlockById(next!.unlockId!);
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusTile,
                    ),
                    border: progress.completedStages.isEmpty
                        ? null
                        : Border.all(color: badgeFrameColor(frameId), width: 3),
                  ),
                  child: ClayWell(
                    height: 80,
                    child: ClayArt(asset: asset, fallbackIcon: icon, size: 64),
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      style: tokens
                          .subtitleStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                    Text(track.subtitle, style: v6.quietLabelStyle(tokens)),
                    const SizedBox(height: GardenSpace.s8),
                    GardenV6Pill(
                      label:
                          '${_fa(progress.completedStages.length)} از '
                          '${_fa(track.stages.length)} مرحله',
                      icon: progress.isFinished
                          ? GardenIcons.checkCircleOutlined
                          : GardenIcons.flagOutlined,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s16),
          _stagePath(context, progress),
          const SizedBox(height: GardenSpace.s16),
          if (next == null)
            Text(
              'این مسیر رو کامل رفتی؛ آفرین به تو! '
              '${_fa(progress.bonusXp)} امتیاز جایزه از این مسیر گرفتی.',
              style: v6
                  .quietLabelStyle(tokens, color: v6.onCard)
                  .copyWith(fontWeight: FontWeight.w700, fontSize: 14.5),
            )
          else ...[
            GradientProgressBar(
              value: progress.nextFraction,
              semanticLabel:
                  'پیشرفت ${track.title} تا مرحلهٔ ${next.title}: '
                  '${_fa(progress.current)} از ${_fa(next.target)} ${track.unit}',
            ),
            const SizedBox(height: GardenSpace.s8),
            Text(
              'تا اینجا ${_fa(progress.current)} ${track.unit}؛ '
              '${_fa(progress.remainingForNext)} تا دیگه تا «${next.title}» '
              'و ${_fa(next.xpReward)} امتیاز جایزه'
              '${nextUnlock == null ? '' : ' و باز شدن «${nextUnlock.title}»'}.',
              style: v6.quietLabelStyle(tokens),
            ),
          ],
        ],
      ),
    );
  }

  /// Game-like stage path: equal nodes, done = filled disc +
  /// check, next = ringed disc, future = quiet disc. No
  /// hairlines; the thick track bar behind the nodes carries
  /// the path.
  Widget _stagePath(BuildContext context, TrackProgress progress) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final stages = progress.track.stages;
    return Semantics(
      label:
          'مرحله‌های ${progress.track.title}: '
          '${_fa(progress.completedStages.length)} از ${_fa(stages.length)} '
          'تموم شده',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < stages.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color:
                            progress.completedStageIds.contains(
                              progress.track.stageId(stages[i]),
                            )
                            ? v6.cta
                            : v6.segmentTrack,
                        borderRadius: BorderRadius.circular(
                          GardenV6Tokens.radiusCapsule,
                        ),
                      ),
                    ),
                  ),
                ),
              SizedBox(
                width: 56,
                child: Column(
                  children: [
                    _stageNode(context, progress, stages[i]),
                    const SizedBox(height: GardenSpace.s8),
                    SizedBox(
                      height: 54,
                      child: Text(
                        '${_fa(stages[i].target)}\n${stages[i].title}',
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: v6
                            .quietLabelStyle(tokens)
                            .copyWith(fontSize: 11, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stageNode(
    BuildContext context,
    TrackProgress progress,
    AchievementStage stage,
  ) {
    final v6 = context.gardenV6;
    final done = progress.completedStageIds.contains(
      progress.track.stageId(stage),
    );
    final isNext = progress.nextStage == stage;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? v6.cta : v6.segmentTrack,
        border: isNext ? Border.all(color: v6.meshGlowTeal, width: 3) : null,
      ),
      child: Center(
        child: done
            ? GardenIcon(GardenIcons.checkRounded, size: 22, color: v6.onCta)
            : GardenIcon(
                isNext ? GardenIcons.flagOutlined : GardenIcons.lockOutline,
                size: 20,
                color: v6.quietText,
              ),
      ),
    );
  }

  Widget _badgesCard(
    BuildContext context,
    GardenGrowthState growth,
    AchievementState resolved,
  ) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final frameColor = badgeFrameColor(resolved.progress.selectedFrameId);
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${_fa(growth.earnedBadges.length)} از '
            '${_fa(growth.badges.length)} نشان رو گرفتی؛ '
            'قاب انتخابی‌ت دور نشان‌های گرفته‌شده‌ست.',
            style: v6.quietLabelStyle(tokens),
          ),
          const SizedBox(height: GardenSpace.s16),
          Wrap(
            spacing: GardenSpace.cardGap,
            runSpacing: GardenSpace.cardGap,
            children: [
              for (final badge in growth.badges)
                SizedBox(
                  width: 88,
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: v6.tileGround,
                          borderRadius: BorderRadius.circular(
                            GardenV6Tokens.radiusTile,
                          ),
                          border: badge.earned
                              ? Border.all(color: frameColor, width: 3)
                              : null,
                        ),
                        child: Center(
                          child: Opacity(
                            opacity: badge.earned ? 1 : 0.45,
                            child: ClayArt(
                              asset: _clayFor(badge.iconKey).$1,
                              fallbackIcon: _clayFor(badge.iconKey).$2,
                              size: 52,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: GardenSpace.s8),
                      SizedBox(
                        height: 36,
                        child: Text(
                          badge.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tokens
                              .labelStyle(color: v6.onCard)
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                        ),
                      ),
                      Text(
                        badge.earned
                            ? 'گرفته شد'
                            : '${_fa(badge.current)} از ${_fa(badge.target)}',
                        textAlign: TextAlign.center,
                        style: v6
                            .quietLabelStyle(tokens)
                            .copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _unlocksCard(BuildContext context, AchievementState resolved) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'تم جشن شخصیتت و قاب نشان‌هات رو از اینجا انتخاب کن. '
            'قفل‌ها با مرحله‌های مسیرها باز می‌شن و برای همیشه مال تو می‌مونن.',
            style: v6.quietLabelStyle(tokens),
          ),
          const SizedBox(height: GardenSpace.s16),
          Text(
            'تم جشن',
            style: tokens
                .subtitleStyle(color: v6.onCard)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: GardenSpace.s12),
          for (final unlock in achievementUnlocks.where(
            (u) => u.kind == UnlockKind.celebrationTheme,
          )) ...[
            _unlockRow(context, unlock, resolved),
            const SizedBox(height: GardenSpace.s12),
          ],
          const SizedBox(height: GardenSpace.s8),
          Text(
            'قاب نشان',
            style: tokens
                .subtitleStyle(color: v6.onCard)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: GardenSpace.s12),
          for (final unlock in achievementUnlocks.where(
            (u) => u.kind == UnlockKind.badgeFrame,
          )) ...[
            _unlockRow(context, unlock, resolved),
            const SizedBox(height: GardenSpace.s12),
          ],
        ],
      ),
    );
  }

  Widget _unlockRow(
    BuildContext context,
    AchievementUnlock unlock,
    AchievementState resolved,
  ) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final unlocked = resolved.progress.isUnlocked(unlock.id);
    final selected = unlock.kind == UnlockKind.celebrationTheme
        ? resolved.progress.selectedThemeId == unlock.id
        : resolved.progress.selectedFrameId == unlock.id;
    final preview = unlock.kind == UnlockKind.celebrationTheme
        ? Container(
            width: 72,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: celebrationThemeColors(unlock.id).gradient,
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
            ),
            child: Center(
              child: GardenIcon(
                unlocked
                    ? GardenIcons.autoAwesomeOutlined
                    : GardenIcons.lockOutline,
                color: celebrationThemeColors(unlock.id).accent,
              ),
            ),
          )
        : Container(
            width: 72,
            height: 56,
            decoration: BoxDecoration(
              color: v6.tileGround,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
              border: Border.all(color: badgeFrameColor(unlock.id), width: 3),
            ),
            child: Center(
              child: GardenIcon(
                unlocked
                    ? GardenIcons.emojiEventsOutlined
                    : GardenIcons.lockOutline,
                color: v6.quietText,
              ),
            ),
          );
    return Semantics(
      container: true,
      button: true,
      label:
          '${unlock.title}، ${unlocked ? (selected ? 'انتخاب شده' : 'باز شده') : 'قفل'}؛ '
          '${unlock.description}',
      onTap: () => _selectUnlock(unlock, unlocked: unlocked),
      child: ExcludeSemantics(
        child: GardenPressable(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () => _selectUnlock(unlock, unlocked: unlocked),
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
              child: Container(
                constraints: const BoxConstraints(minHeight: 72),
                padding: const EdgeInsets.all(GardenSpace.s8),
                decoration: BoxDecoration(
                  color: selected ? v6.tileGround : Colors.transparent,
                  borderRadius: BorderRadius.circular(
                    GardenV6Tokens.radiusTile,
                  ),
                ),
                child: Row(
                  children: [
                    Opacity(opacity: unlocked ? 1 : 0.5, child: preview),
                    const SizedBox(width: GardenSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unlock.title,
                            style: tokens
                                .subtitleStyle(color: v6.onCard)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            unlock.description,
                            style: v6.quietLabelStyle(tokens),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: GardenSpace.s8),
                    GardenV6Pill(
                      label: selected
                          ? 'انتخاب شده'
                          : unlocked
                          ? 'انتخاب کن'
                          : 'قفل',
                      icon: selected
                          ? GardenIcons.checkCircleOutlined
                          : unlocked
                          ? GardenIcons.lockOpenOutlined
                          : GardenIcons.lockOutline,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectUnlock(
    AchievementUnlock unlock, {
    required bool unlocked,
  }) async {
    if (!unlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('«${unlock.title}» هنوز قفله؛ ${unlock.description}'),
        ),
      );
      return;
    }
    final controller = ref.read(achievementControllerProvider.notifier);
    final ok = unlock.kind == UnlockKind.celebrationTheme
        ? await controller.selectTheme(unlock.id)
        : await controller.selectFrame(unlock.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '«${unlock.title}» انتخاب شد.'
              : '«${unlock.title}» هنوز باز نشده.',
        ),
      ),
    );
  }

  Widget _howItWorksCard(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ClayArt(
            asset: GardenClay.leaf,
            fallbackIcon: GardenIcons.ecoOutlined,
            size: 48,
          ),
          const SizedBox(width: GardenSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اینجا چیزی ازت گرفته نمی‌شه',
                  style: tokens
                      .subtitleStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: GardenSpace.s4),
                Text(
                  'پیشرفتت از کارهای واقعی خودت میاد: کارها، آبیاری، '
                  'تمرکز، یادگیری، رگه‌ها و چالش‌های باغ. یه روز '
                  'جاافتاده هیچ مرحله، نشان یا جایزه‌ای رو پس نمی‌گیره؛ '
                  'مسیر منتظر تو می‌مونه.',
                  style: v6.quietLabelStyle(tokens),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Entry card for profile («من») and the challenges page.
class AchievementsEntryCard extends ConsumerWidget {
  const AchievementsEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final growth = ref.watch(gardenGrowthProvider);
    final subtitle = growth.maybeWhen(
      data: (state) {
        final achievements = state.achievements;
        if (achievements == null) {
          return 'مسیرها، مرحله‌ها و جایزه‌های باغت اینجان.';
        }
        final closest = achievements.closestTrack;
        return closest == null
            ? 'همهٔ مرحله‌ها رو تموم کردی؛ آفرین به تو!'
            : '${_fa(achievements.completedStageCount)} از '
                  '${_fa(achievements.totalStageCount)} مرحله تموم شده؛ '
                  'قدم بعدی: ${_fa(closest.remainingForNext)} '
                  '${closest.track.unit} تا «${closest.nextStage!.title}»';
      },
      orElse: () => 'مسیرها، مرحله‌ها و جایزه‌های باغت اینجان.',
    );
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const AchievementsPage())),
      semanticLabel: 'دستاوردهای باغ. $subtitle',
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: ClayWell(
              height: 80,
              child: const ClayArt(
                asset: GardenClay.trophy,
                fallbackIcon: GardenIcons.emojiEventsOutlined,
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
                  'دستاوردهای باغ',
                  style: tokens
                      .subtitleStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
                ),
                Text(subtitle, style: v6.quietLabelStyle(tokens)),
              ],
            ),
          ),
          GardenIcon(GardenIcons.chevronLeftOutlined, color: v6.quietText),
        ],
      ),
    );
  }
}
