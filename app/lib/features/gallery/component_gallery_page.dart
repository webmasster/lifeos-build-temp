import 'package:flutter/material.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Internal component gallery for the «مدیریت زندگی» v3 Liquid
/// Glass design system: material levels (chrome / content /
/// sunken / glassProminent), the 3D plant/pot asset set,
/// concentric radii and the Leila/Pinar/Kaghaz type roles,
/// plus every component in light/dark, RTL/LTR, 200% text,
/// reduce-motion, performance and particles states. The dock
/// below is the gallery's one live-blur surface; every sample
/// card is fake glass, honouring the two-blur budget.
///
/// All data on this page is gallery-only sample data. Reachable from
/// Settings (wired by the theme/settings workstream); not part of
/// the five-tab navigation.
class ComponentGalleryPage extends ConsumerStatefulWidget {
  const ComponentGalleryPage({super.key});

  @override
  ConsumerState<ComponentGalleryPage> createState() =>
      _ComponentGalleryPageState();
}

class _SampleTask {
  _SampleTask(this.id, this.title, this.subtitle, this.completed);

  final int id;
  final String title;
  final String subtitle;
  bool completed;
}

class _ComponentGalleryPageState extends ConsumerState<ComponentGalleryPage> {
  AppStrings get s => ref.read(appStringsProvider);

  bool? _dark;
  bool _largeText = false;
  bool _rtl = true;
  bool _reduceMotion = false;
  bool _performance = false;
  bool _particles = true;

  GardenMood? _mood = GardenMood.leaf;
  String _segment = 'today';
  int _dockIndex = 0;
  int _progress = 3;

  late final List<_SampleTask> _tasks = [
    _SampleTask(1, s.smWaterTheGardenPlants, s.smInTheMorning, true),
    _SampleTask(2, s.smWalkByTheRiver, s.smMinutes, false),
    _SampleTask(3, s.smReadTenPagesOfABook, s.smBeforeSleep, false),
  ];

  List<String> get _weekLabels => [
    s.weekdaySat,
    s.weekdaySun,
    s.weekdayMon,
    s.weekdayTue,
    s.weekdayWed,
    s.weekdayThu,
    s.weekdayFri,
  ];
  static const _weekValues = [0.4, 0.65, 0.55, 0.8, 0.7, 0.95, 0.6];

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    _dark ??= Theme.of(context).brightness == Brightness.dark;
    final tokens = _dark! ? GardenTokens.dark() : GardenTokens.light();
    final mediaQuery = MediaQuery.of(context);

    return Theme(
      data: _previewTheme(tokens),
      child: GardenEffectsScope(
        reduceMotion: _reduceMotion,
        performanceMode: _performance
            ? PerformanceMode.on
            : PerformanceMode.off,
        particlesEnabled: _particles,
        child: MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(_largeText ? 2 : 1),
          ),
          child: Directionality(
            textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
            child: Builder(
              builder: (context) => Scaffold(
                backgroundColor: tokens.background,
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  foregroundColor: tokens.onBackground,
                  leading: IconButton(
                    tooltip: s.smBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: GardenDirectionalIcon(
                      icon: GardenIcons.arrowBackRounded,
                      color: tokens.onBackground,
                      semanticLabel: s.smBack,
                    ),
                  ),
                  title: Text(
                    s.smComponentGallery,
                    style: tokens.headlineStyle(color: tokens.onBackground),
                  ),
                ),
                bottomNavigationBar: GardenFloatingDock(
                  selectedIndex: _dockIndex,
                  onSelected: (index) => setState(() => _dockIndex = index),
                  items: [
                    GardenFloatingDockItem(
                      icon: GardenIcons.wbSunnyOutlined,
                      selectedIcon: GardenIcons.wbSunnyRounded,
                      label: s.today,
                    ),
                    GardenFloatingDockItem(
                      icon: GardenIcons.calendarMonthOutlined,
                      selectedIcon: GardenIcons.calendarMonthRounded,
                      label: s.planShort,
                    ),
                    GardenFloatingDockItem(
                      icon: GardenIcons.localFloristOutlined,
                      selectedIcon: GardenIcons.localFloristRounded,
                      label: s.gardenLevel6,
                    ),
                    GardenFloatingDockItem(
                      icon: GardenIcons.favoriteOutlineRounded,
                      selectedIcon: GardenIcons.favoriteRounded,
                      label: s.catHealth,
                    ),
                    GardenFloatingDockItem(
                      icon: GardenIcons.personOutlineRounded,
                      selectedIcon: GardenIcons.personRounded,
                      label: s.me,
                    ),
                  ],
                ),
                body: Stack(
                  children: [
                    const Positioned.fill(child: GardenParticles()),
                    ListView(
                      padding: const EdgeInsets.fromLTRB(
                        GardenSpace.page,
                        GardenSpace.s16,
                        GardenSpace.page,
                        GardenSpace.s48,
                      ),
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: GardenPillTag(
                            label: s.smGallerySampleData,
                            icon: GardenIcons.scienceOutlined,
                          ),
                        ),
                        const SizedBox(height: GardenSpace.cardGap),
                        _controlsCard(context, tokens),
                        _section(context, tokens, s.smMaterialLevelsVersion),
                        _materialLevels(context, tokens),
                        _section(context, tokens, s.smDGardenPlants),
                        _assetSet(context, tokens),
                        _section(
                          context,
                          tokens,
                          s.smConcentricRadiusAndTypography,
                        ),
                        _concentricAndType(context, tokens),
                        _section(context, tokens, s.smGlassCard),
                        _glassSection(context, tokens),
                        _section(context, tokens, s.smExogenousHero),
                        BreakoutHero(
                          image: Image.asset(
                            'assets/images/garden/plant_stage_5.webp',
                            fit: BoxFit.contain,
                            semanticLabel: s.smDBloomingPlant,
                            errorBuilder: (context, error, stack) =>
                                CustomPaint(
                                  painter: _HeroLandscapePainter(tokens),
                                ),
                          ),
                          title: s.smGoalRunInTheForest,
                          subtitle: s.smStonePathToTheGardenSNext,
                          tag: s.smGoal,
                          onTap: () => _snack(context, tokens, s.smHeroTapped),
                        ),
                        _section(context, tokens, s.smMoodCheckIn),
                        GardenGlassCard(
                          child: GardenMoodCheckIn(
                            selected: _mood,
                            onSelected: (mood) => setState(() => _mood = mood),
                          ),
                        ),
                        _section(context, tokens, s.smCapsuleSegmentation),
                        GardenSegmentedPills<String>(
                          values: const ['today', 'upcoming', 'done'],
                          labels: [s.today, s.segmentUpcoming, s.segmentDone],
                          selected: _segment,
                          onChanged: (value) =>
                              setState(() => _segment = value),
                        ),
                        _section(context, tokens, s.smProgressAndStats),
                        _statsSection(context, tokens),
                        _section(context, tokens, s.smWeeklyBarChart),
                        GardenGlassCard(
                          child: GardenCapsuleBarChart(
                            values: _weekValues,
                            labels: _weekLabels,
                            highlightedIndex: 5,
                          ),
                        ),
                        _section(context, tokens, s.smSoftAreaChart),
                        GardenGlassCard(
                          child: GardenSoftAreaChart(
                            values: _weekValues,
                            labels: _weekLabels,
                            highlightedIndex: 5,
                          ),
                        ),
                        _section(context, tokens, s.smTasks),
                        _tasksSection(context, tokens),
                        _section(context, tokens, s.smQuote),
                        GardenQuoteCard(
                          quote: s.smWithEverySmallDayOfCareThe,
                          attribution: s.smGardenerSNote,
                        ),
                        _section(context, tokens, s.smLabels),
                        Wrap(
                          spacing: tokens.spacingSm,
                          runSpacing: tokens.spacingSm,
                          children: [
                            GardenPillTag(label: s.smNature),
                            GardenPillTag(
                              label: s.smStreakChain,
                              icon: GardenIcons.localFireDepartmentOutlined,
                              color: tokens.terracottaText,
                            ),
                            GardenPillTag(
                              label: s.focusWord,
                              icon: GardenIcons.wavesRounded,
                              color: tokens.isDark
                                  ? tokens.river
                                  : tokens.riverText,
                            ),
                            GardenPillTag(
                              label: s.delete,
                              icon: GardenIcons.deleteOutlineRounded,
                              color: tokens.errorText,
                            ),
                          ],
                        ),
                        _section(context, tokens, s.smEmptyState),
                        GardenGlassCard(
                          child: GardenEmptyState(
                            title: s.smNothingPlantedYet,
                            message: s.smPlantYourGardenSFirstSeedTo,
                            actionLabel: s.plantFirstHabit,
                            onAction: () =>
                                _snack(context, tokens, s.smSamplePlanting),
                          ),
                        ),
                        _section(
                          context,
                          tokens,
                          s.smButtonsChipsAndCelebration,
                        ),
                        const GardenV2Showcase(),
                        _section(context, tokens, s.smDirectionalIcon),
                        GardenGlassCard(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              GardenDirectionalIcon(
                                icon: GardenIcons.arrowBackRounded,
                                color: tokens.primary,
                                semanticLabel: s.smBack,
                              ),
                              GardenDirectionalIcon(
                                icon: GardenIcons.chevronRightRounded,
                                color: tokens.primary,
                                semanticLabel: s.smNext,
                              ),
                              GardenDirectionalIcon(
                                icon: GardenIcons.replyRounded,
                                color: tokens.primary,
                                semanticLabel: s.smReply,
                              ),
                              GardenDirectionalIcon(
                                icon: GardenIcons.checkRounded,
                                color: tokens.primary,
                                semanticLabel: s.smDone,
                                mirror: false,
                              ),
                            ],
                          ),
                        ),
                        _section(context, tokens, s.smGardenIconSystemVersion),
                        GardenGlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Dock identity pairs: outline / filled.
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  for (final icon in const [
                                    GardenIcons.sunrise,
                                    GardenIcons.plan,
                                    GardenIcons.sprout,
                                    GardenIcons.heartPulse,
                                    GardenIcons.personOutlined,
                                  ])
                                    GardenIcon(
                                      icon,
                                      size: GardenIcon.large,
                                      color: tokens.primary,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  for (final icon in const [
                                    GardenIcons.sunriseFilled,
                                    GardenIcons.planFilled,
                                    GardenIcons.sproutFilled,
                                    GardenIcons.heartPulseFilled,
                                    GardenIcons.person,
                                  ])
                                    GardenIcon(
                                      icon,
                                      size: GardenIcon.large,
                                      color: tokens.primary,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                children: [
                                  for (final icon in <GardenIconData>{
                                    ...GardenIcons.all,
                                  })
                                    GardenIcon(
                                      icon,
                                      size: GardenIcon.medium,
                                      color: tokens.onSurface,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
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

  ThemeData _previewTheme(GardenTokens tokens) {
    TextStyle style(double size, FontWeight weight, double height) => TextStyle(
      fontFamily: tokens.bodyFontFamily,
      fontFamilyFallback: tokens.bodyFontFamilyFallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: tokens.onSurface,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      fontFamily: tokens.bodyFontFamily,
      scaffoldBackgroundColor: tokens.background,
      extensions: [tokens],
      colorScheme: ColorScheme(
        brightness: tokens.brightness,
        primary: tokens.primary,
        onPrimary: tokens.onPrimary,
        secondary: tokens.secondary,
        onSecondary: tokens.onSecondary,
        tertiary: tokens.tertiary,
        onTertiary: tokens.onTertiary,
        error: tokens.error,
        onError: tokens.cream,
        surface: tokens.surface,
        onSurface: tokens.onSurface,
      ),
      // v2 type scale (GardenType, DESIGN_SYSTEM.md 13.2), local
      // to the preview so the gallery matches the app theme.
      textTheme: TextTheme(
        displayLarge: style(GardenType.display, FontWeight.w400, 1.5),
        headlineLarge: style(GardenType.headline, FontWeight.w400, 1.6),
        headlineMedium: style(GardenType.title, FontWeight.w700, 1.6),
        headlineSmall: style(GardenType.subtitle, FontWeight.w600, 1.6),
        titleLarge: style(GardenType.subtitle, FontWeight.w700, 1.6),
        titleMedium: style(16, FontWeight.w600, 1.6),
        bodyLarge: style(16, FontWeight.w400, 1.65),
        bodyMedium: style(GardenType.body, FontWeight.w400, 1.65),
        bodySmall: style(GardenType.bodySmall, FontWeight.w400, 1.65),
        labelLarge: style(GardenType.body, FontWeight.w600, 1.6),
        labelMedium: style(GardenType.bodySmall, FontWeight.w600, 1.6),
      ),
    );
  }

  Widget _section(BuildContext context, GardenTokens tokens, String title) {
    // Section rhythm: 28 before, 12 under the header (v3 grid).
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        0,
        GardenSpace.sectionGap,
        0,
        GardenSpace.sectionHeaderGap,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: tokens.headlineStyle(color: tokens.onBackground),
        ),
      ),
    );
  }

  /// The three v3 material levels + the one tinted variant,
  /// each labelled with where it may be used. Chrome here is
  /// fake (liveBlur off): the dock already spends the budget.
  Widget _materialLevels(BuildContext context, GardenTokens tokens) {
    Widget sample(
      String title,
      String caption,
      GardenMaterialLevel level, {
      Color? textColor,
    }) {
      return GardenLiquidSurface(
        level: level,
        liveBlur: false,
        radius: BorderRadius.circular(GardenRadius.card),
        padding: const EdgeInsets.all(GardenSpace.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: tokens
                  .subtitleStyle(color: textColor ?? tokens.onSurface)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: GardenSpace.s4),
            Text(
              caption,
              style: tokens.bodySmallStyle(
                color: textColor ?? tokens.mutedText,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        sample(
          s.smChromeDockHeaderSheet,
          s.smTheOnlySurfaceAllowedLiveBlurCap,
          GardenMaterialLevel.chrome,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        sample(
          s.smContentCards,
          s.smFakeGlassWithAShinyEdgeNever,
          GardenMaterialLevel.content,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        sample(
          s.smSunkenInputAndSelectionPath,
          s.smMatteRecessedSurfaceForTextAndForms,
          GardenMaterialLevel.sunken,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        sample(
          s.smRaisedMainAction,
          s.smTheOnlyColoredElementOnEachPage,
          GardenMaterialLevel.prominent,
          textColor: tokens.onPrimary,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        // Scroll-edge fade sample: content dissolves under
        // chrome with a painted gradient, no blur.
        GardenGlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  GardenSpace.s16,
                  GardenSpace.s16,
                  GardenSpace.s16,
                  0,
                ),
                child: Text(
                  s.smScrollEdgeFade,
                  style: tokens
                      .subtitleStyle(color: tokens.onSurface)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const GardenScrollEdgeFade(height: 28),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  GardenSpace.s16,
                  0,
                  GardenSpace.s16,
                  GardenSpace.s16,
                ),
                child: Text(
                  s.smContentDissolvesUnderTheChromeWithNo,
                  style: tokens.bodySmallStyle(color: tokens.mutedText),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The v3 3D clay plant/pot set on one shared baseline with
  /// ground shadows — growth reads as the plant growing, never
  /// the pot resizing (V3-ASSETS.md).
  Widget _assetSet(BuildContext context, GardenTokens tokens) {
    final assets = <(String, String)>[
      ('plant_stage_1.webp', s.plantStageSeed),
      ('plant_stage_2.webp', s.plantStageSprout),
      ('plant_stage_3.webp', s.plantStageSapling),
      ('plant_stage_4.webp', s.smGrowing),
      ('plant_stage_5.webp', s.plantStageBlooming),
      ('plant_thirsty.webp', s.thirstyWord),
      ('empty_pot.webp', s.smEmptyPot),
      ('celebration_bloom.webp', s.smBloomingCelebration),
    ];
    return GardenGlassCard(
      child: Wrap(
        spacing: GardenSpace.cardGap,
        runSpacing: GardenSpace.s16,
        children: [
          for (final (file, label) in assets)
            Semantics(
              image: true,
              label: s.smDPlant.smArgs([label]),
              child: ExcludeSemantics(
                child: SizedBox(
                  width: 104,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 104,
                        height: 104,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              bottom: GardenSpace.s8,
                              child: Container(
                                width: 56,
                                height: GardenSpace.s12,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    GardenRadius.capsule,
                                  ),
                                  gradient: RadialGradient(
                                    colors: [
                                      tokens.forest950.withValues(
                                        alpha: tokens.isDark ? 0.5 : 0.26,
                                      ),
                                      tokens.forest950.withValues(alpha: 0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: Image.asset(
                                'assets/images/garden/$file',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stack) =>
                                    GardenIcon(
                                      GardenIcons.ecoOutlined,
                                      size: 48,
                                      color: tokens.moss400,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: GardenSpace.s8),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: tokens.labelStyle(color: tokens.onSurface),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Concentric nesting (child radius = parent − padding) and
  /// the type roles: Leila hero, Pinar body, Kaghaz for one
  /// short decorative word only.
  Widget _concentricAndType(BuildContext context, GardenTokens tokens) {
    final inner = GardenRadius.concentric(GardenRadius.card, GardenSpace.s16);
    return GardenGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenLiquidSurface(
            level: GardenMaterialLevel.sunken,
            radius: BorderRadius.circular(inner),
            shadowLevel: 0,
            padding: const EdgeInsets.all(GardenSpace.s16),
            child: Text(
              s.smInnerSurfaceWithConcentricRadiusCardMinus.smArgs([
                s.digits(inner.toStringAsFixed(0)),
                s.digits('24'),
                s.digits('16'),
              ]),
              style: tokens.bodySmallStyle(color: tokens.onSurface),
            ),
          ),
          const SizedBox(height: GardenSpace.s16),
          Text(s.smHeroTitleWithLeila, style: tokens.heroStyle()),
          const SizedBox(height: GardenSpace.s8),
          Text(
            s.smBodyTextWithPinarReadableAndCalm.smArgs([
              s.digits('1234567890'),
              s.smDate(DateTime.now()),
            ]),
            style: tokens.bodyStyle(color: tokens.mutedText),
          ),
          const SizedBox(height: GardenSpace.s8),
          Row(
            children: [
              Text(s.smBloomed, style: tokens.decorativeWordStyle()),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  s.smPaperOnlyForOneShortDecorativeWord,
                  style: tokens.bodySmallStyle(color: tokens.mutedText),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controlsCard(BuildContext context, GardenTokens tokens) {
    final effects = GardenEffects.of(context);
    return GardenGlassCard(
      elevation: GardenGlassElevation.raised,
      child: Column(
        children: [
          _toggleRow(
            tokens,
            s.smDarkMode,
            _dark!,
            (value) => setState(() => _dark = value),
          ),
          _toggleRow(
            tokens,
            s.smLargeText,
            _largeText,
            (value) => setState(() => _largeText = value),
          ),
          _toggleRow(
            tokens,
            s.smRightToLeftDirection,
            _rtl,
            (value) => setState(() => _rtl = value),
          ),
          _toggleRow(
            tokens,
            s.reduceMotionTitle,
            _reduceMotion,
            (value) => setState(() => _reduceMotion = value),
          ),
          _toggleRow(
            tokens,
            s.smPerformanceModeNoLiveBlurAndParticles,
            _performance,
            (value) => setState(() => _performance = value),
          ),
          _toggleRow(
            tokens,
            s.smAmbientParticles,
            _particles,
            (value) => setState(() => _particles = value),
          ),
          SizedBox(height: tokens.spacingSm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              s.smEffectsStatusAnimationLiveBlurParticles.smArgs([
                effects.animationsEnabled ? s.smOn : s.smOff,
                effects.liveBlurEnabled ? s.smOn : s.smOff,
                effects.particlesEnabled ? s.smOn : s.smOff,
              ]),
              style: TextStyle(
                fontFamily: tokens.bodyFontFamily,
                fontSize: 12,
                height: 1.7,
                color: tokens.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleRow(
    GardenTokens tokens,
    String label,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: tokens.bodyFontFamily,
                fontSize: 15,
                height: 1.6,
                color: tokens.onSurface,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: tokens.primary,
            activeThumbColor: tokens.onPrimary,
            inactiveThumbColor: tokens.mutedText,
            inactiveTrackColor: tokens.outlineVariant,
          ),
        ],
      ),
    );
  }

  Widget _glassSection(BuildContext context, GardenTokens tokens) {
    Widget sample(String title, GardenGlassElevation elevation) {
      return GardenGlassCard(
        elevation: elevation,
        child: Text(
          title,
          style: TextStyle(
            fontFamily: tokens.bodyFontFamily,
            fontSize: 15,
            height: 1.7,
            color: tokens.onSurface,
          ),
        ),
      );
    }

    return Column(
      children: [
        sample(s.smBasicContentFakeNoLiveBlur, GardenGlassElevation.base),
        const SizedBox(height: GardenSpace.cardGap),
        sample(s.smRaisedContent, GardenGlassElevation.raised),
        const SizedBox(height: GardenSpace.cardGap),
        GardenGlassCard(
          elevation: GardenGlassElevation.floating,
          semanticLabel: s.smSampleTappableFloatingCard,
          onTap: () => _snack(context, tokens, s.smCardTapped),
          child: Text(
            s.smTappableFloatingChromePressToCollapse,
            style: TextStyle(
              fontFamily: tokens.bodyFontFamily,
              fontSize: 15,
              height: 1.7,
              color: tokens.onSurface,
            ),
          ),
        ),
      ],
    );
  }

  Widget _statsSection(BuildContext context, GardenTokens tokens) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GardenBentoStat(
                icon: GardenIcons.localFireDepartmentOutlined,
                value: s.digits('12'),
                label: s.smStreakDays,
                status: s.smBestRecordIsNear,
                color: tokens.terracottaText,
                onTap: () => _snack(context, tokens, s.smStreakStats),
              ),
            ),
            SizedBox(width: tokens.cardGap),
            Expanded(
              child: GardenBentoStat(
                icon: GardenIcons.waterDropOutlined,
                value: s.digits('6'),
                label: s.smTodaySGlassesOfWater,
                status: s.smTwoGlassesLeft,
                color: tokens.isDark ? tokens.river : tokens.riverText,
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.cardGap),
        GardenGlassCard(
          child: Row(
            children: [
              GardenProgressRing(
                completed: _progress,
                total: 5,
                label: s.todayTasksTitle,
              ),
              SizedBox(width: tokens.spacingLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.smProgressRingWithPersianDigits,
                      style: TextStyle(
                        fontFamily: tokens.bodyFontFamily,
                        fontSize: 15,
                        height: 1.7,
                        color: tokens.onSurface,
                      ),
                    ),
                    SizedBox(height: tokens.spacingSm),
                    Row(
                      children: [
                        IconButton(
                          tooltip: s.smDecreaseSampleProgress,
                          onPressed: _progress > 0
                              ? () => setState(() => _progress--)
                              : null,
                          icon: GardenIcon(
                            GardenIcons.removeCircleOutlineRounded,
                            color: tokens.primary,
                          ),
                        ),
                        IconButton(
                          tooltip: s.smIncreaseSampleProgress,
                          onPressed: _progress < 5
                              ? () => setState(() => _progress++)
                              : null,
                          icon: GardenIcon(
                            GardenIcons.addCircleOutlineRounded,
                            color: tokens.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tasksSection(BuildContext context, GardenTokens tokens) {
    if (_tasks.isEmpty) {
      return GardenGlassCard(
        child: GardenEmptyState(
          title: s.smAllTasksAreGone,
          message: s.smToSeeTheSamplesAgainRestoreThe,
          actionLabel: s.smRestoreSamples,
          onAction: () => setState(() {
            _tasks.addAll([
              _SampleTask(1, s.smWaterTheGardenPlants, s.smInTheMorning, true),
              _SampleTask(2, s.smWalkByTheRiver, s.smMinutes, false),
              _SampleTask(3, s.smReadTenPagesOfABook, s.smBeforeSleep, false),
            ]);
          }),
        ),
      );
    }
    return Column(
      children: [
        for (final task in _tasks) ...[
          GardenTaskTile(
            dismissibleKey: ValueKey('gallery-task-${task.id}'),
            title: task.title,
            subtitle: task.subtitle,
            completed: task.completed,
            onToggle: () => setState(() => task.completed = !task.completed),
            onDefer: () {
              setState(() {
                _tasks.remove(task);
                _tasks.add(task);
              });
              _snack(context, tokens, s.smWasPostponed.smArgs([task.title]));
            },
            onDelete: () {
              final index = _tasks.indexOf(task);
              setState(() => _tasks.remove(task));
              _snack(
                context,
                tokens,
                s.smWasDeleted.smArgs([task.title]),
                actionLabel: s.smUndo,
                onAction: () => setState(
                  () => _tasks.insert(index.clamp(0, _tasks.length), task),
                ),
              );
            },
          ),
          SizedBox(height: tokens.cardGap),
        ],
      ],
    );
  }

  void _snack(
    BuildContext context,
    GardenTokens tokens,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(
              fontFamily: tokens.bodyFontFamily,
              color: tokens.cream,
              height: 1.6,
            ),
          ),
          backgroundColor: tokens.forest800,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radiusCard),
          ),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  textColor: tokens.amber,
                  onPressed: onAction ?? () {},
                ),
        ),
      );
  }
}

/// Gallery-only code-drawn landscape for the breakout hero, so the
/// gallery never depends on raster assets that may not have landed.
class _HeroLandscapePainter extends CustomPainter {
  const _HeroLandscapePainter(this.tokens);

  final GardenTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sun.
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.3),
      h * 0.14,
      Paint()..color = tokens.amber,
    );
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.3),
      h * 0.22,
      Paint()..color = tokens.amber.withValues(alpha: 0.25),
    );

    // Layered ridges, far to near.
    void ridge(double baseY, double peakY, Color color) {
      final path = Path()
        ..moveTo(0, h)
        ..lineTo(0, baseY)
        ..quadraticBezierTo(w * 0.25, peakY, w * 0.5, baseY)
        ..quadraticBezierTo(w * 0.75, peakY + h * 0.08, w, baseY)
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    ridge(h * 0.62, h * 0.34, tokens.sage200);
    ridge(h * 0.78, h * 0.5, tokens.moss400);
    ridge(h * 0.95, h * 0.68, tokens.pine600);

    // Pine silhouettes on the near ridge.
    void pine(double x, double baseY, double height) {
      final paint = Paint()..color = tokens.forest800;
      final trunk = Rect.fromLTWH(
        x - 2,
        baseY - height * 0.18,
        4,
        height * 0.18,
      );
      canvas.drawRect(trunk, paint);
      for (var i = 0; i < 3; i++) {
        final tierBase = baseY - height * (0.14 + i * 0.24);
        final halfWidth = height * (0.3 - i * 0.07);
        final tier = Path()
          ..moveTo(x - halfWidth, tierBase)
          ..lineTo(x, tierBase - height * 0.34)
          ..lineTo(x + halfWidth, tierBase)
          ..close();
        canvas.drawPath(tier, paint);
      }
    }

    pine(w * 0.18, h * 0.92, h * 0.52);
    pine(w * 0.3, h * 0.97, h * 0.4);
    pine(w * 0.84, h * 0.9, h * 0.46);
  }

  @override
  bool shouldRepaint(_HeroLandscapePainter oldDelegate) =>
      oldDelegate.tokens != tokens;
}
