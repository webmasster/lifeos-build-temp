import 'package:flutter/material.dart';

import '../alive.dart';
import '../art.dart';
import '../comedy.dart';
import '../services/audio.dart';
import '../cast.dart';
import '../data/hosts.dart';
import '../game_logic.dart';
import '../mascot.dart';
import '../rig.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import '../data/achievements.dart';
import 'achievements.dart';
import 'album.dart';
import 'daily.dart';
import 'duel.dart';
import 'game.dart';
import 'levels.dart';
import 'moments.dart';
import 'shop.dart';

class HomeScreen extends StatelessWidget {
  final GameState state;
  const HomeScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final nextLevel = state.unlockedUpTo;
        final allDone = state.completedLevels >= state.totalLevels;
        return Scaffold(
          body: Stack(
            children: [
              const Positioned.fill(child: PatternBackdrop(opacity: 0.13)),
              ListView(
                padding: EdgeInsets.zero,
                children: [
                  // v4: full-scene home — the painted world fills the
                  // first screen, ensemble large in scene, chunky
                  // in-scene section buttons, round dock below.
                  _sceneHome(context, nextLevel, allDone),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _sectionsTitle(context),
                        const SizedBox(height: 12),
                        _sectionsGrid(context, nextLevel, allDone),
                        const SizedBox(height: 14),
                        const CatCamelBanter(),
                        const SizedBox(height: 14),
                        _dailyCard(context),
                        const SizedBox(height: 14),
                        _duelCard(context),
                        const SizedBox(height: 16),
                        _albumCard(context),
                        const SizedBox(height: 16),
                        _achievementsCard(context),
                        const SizedBox(height: 16),
                        _momentsCard(context),
                        const SizedBox(height: 26),
                        Row(
                          children: [
                            Text(
                              'نقشهٔ سفر',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                '${faNum(state.completedLevels)} از ${faNum(state.totalLevels)} مرحله',
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _progressBar(context),
                        const SizedBox(height: 14),
                        _JourneyMap(state: state),
                        const SizedBox(height: 18),
                        for (var i = 0; i < kChapters.length; i++) ...[
                          _ChapterNode(state: state, index: i),
                          if (i < kChapters.length - 1)
                            Padding(
                              padding: const EdgeInsets.only(right: 40),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: AnimatedCaravanPath(
                                  color: state.chapterUnlocked(i + 1)
                                      ? SvColors.chapter[i + 1]
                                      : const Color(0xFFCBB894),
                                  active:
                                      state.chapterUnlocked(i + 1) &&
                                      state.chapterCompleted(kChapters[i + 1]) <
                                          kChapters[i + 1].levelCount,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// v5 Amirza-scale home: characters are LARGE foreground figures
  /// INSIDE the scene — grounded feet with contact shadows, depth
  /// scale (near bigger, far smaller), warm dawn grading matched to
  /// the background, foreground grass occluding feet, some figures
  /// cropped by the screen edges. Big chunky buttons upper area,
  /// round shop / free-coins buttons in the bottom corners.
  Widget _sceneHome(BuildContext context, int nextLevel, bool allDone) {
    final size = MediaQuery.sizeOf(context);
    final h = size.height;
    final w = size.width;
    final chapter = kChapters.firstWhere(
      (c) => nextLevel >= c.startLevel && nextLevel < c.endLevel,
      orElse: () => kChapters.last,
    );
    final chapterIdx = kChapters.indexOf(chapter);
    final host = kChapterHosts[chapterIdx];

    // Warm dawn grading so figures belong to the painted light.
    Widget graded(Widget child) => ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        1.06, 0.02, 0, 0, 6,
        0.01, 1.02, 0, 0, 2,
        0, 0, 0.94, 0, -4,
        0, 0, 0, 1, 0,
      ]),
      child: child,
    );

    // Contact shadow ellipse under feet, light from upper right.
    Widget grounded(Widget child, double charH) => Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          bottom: -charH * 0.015,
          left: -charH * 0.10,
          child: Container(
            width: charH * 0.72,
            height: charH * 0.10,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.elliptical(999, 999)),
              gradient: RadialGradient(
                colors: [Color(0x66402A12), Color(0x00402A12)],
              ),
            ),
          ),
        ),
        graded(child),
      ],
    );

    return SizedBox(
      height: h,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          const EnvImage(
            envAsset: SvArt.envHeroBg,
            fallbackAsset: SvArt.hero,
            alignment: Alignment(0, -0.15),
          ),
          const SparkleField(count: 16),
          // ---- Back layer (smaller, higher ground line = farther) ----
          Positioned(
            left: -w * 0.06,
            bottom: h * 0.235,
            child: IgnorePointer(
              child: grounded(
                const CastMember(
                  character: CastCharacter.osta,
                  expression: CastExpression.happy,
                  size: 150,
                ),
                188,
              ),
            ),
          ),
          Positioned(
            right: -w * 0.05,
            bottom: h * 0.215,
            child: IgnorePointer(
              child: grounded(
                RiggedCharacter(
                  config: rigNarrator,
                  state: RigState.happy,
                  height: h * 0.30,
                  phase: 0.1,
                ),
                h * 0.27,
              ),
            ),
          ),
          // ---- Front layer (hero scale, ~1/3 screen height) ----
          Positioned(
            left: w * 0.02,
            bottom: h * 0.045,
            child: IgnorePointer(
              child: graded(
                WalkSprite(
                  frames: SvArt.rahiWalkFrames,
                  gagAsset: SvArt.rahiWave,
                  height: h * 0.34,
                  travel: w * 0.42,
                ),
              ),
            ),
          ),
          Positioned(
            right: -w * 0.10,
            bottom: h * 0.035,
            child: IgnorePointer(
              child: grounded(
                CastMember(
                  character: CastCharacter.naneQesse,
                  expression: CastExpression.laughing,
                  size: h * 0.25,
                ),
                h * 0.31,
              ),
            ),
          ),
          // Cat + camel in the very front, occluding feet behind them.
          Positioned(
            left: -w * 0.02,
            bottom: h * 0.012,
            child: IgnorePointer(
              child: graded(
                WalkSprite(
                  frames: SvArt.camelWalkFrames,
                  gagAsset: SvArt.camelSit,
                  height: h * 0.16,
                  travel: w * 0.30,
                  phase: 0.55,
                ),
              ),
            ),
          ),
          Positioned(
            left: w * 0.42,
            bottom: h * 0.008,
            child: IgnorePointer(
              child: graded(
                WalkSprite(
                  frames: SvArt.catWalkFrames,
                  gagAsset: SvArt.catStretch,
                  height: h * 0.11,
                  travel: w * 0.34,
                  phase: 0.25,
                ),
              ),
            ),
          ),
          // Foreground grass mounds occluding the ground line.
          Positioned(
            left: -w * 0.25,
            right: -w * 0.25,
            bottom: -h * 0.055,
            height: h * 0.075,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(
                    Radius.elliptical(999, 999),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF4E7A3A).withValues(alpha: 0),
                      const Color(0xFF3E6630).withValues(alpha: 0.55),
                      const Color(0xFF2E5226).withValues(alpha: 0.9),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // ---- UI layer ----
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                children: [
                  _topBar(context),
                  const SizedBox(height: 8),
                  _titleRibbon(context),
                  const SizedBox(height: 12),
                  _bigActions(context, nextLevel, allDone),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x8C123B3A),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      allDone
                          ? 'همهٔ شهرها را گشتی؛ آفرین مسافر!'
                          : 'مقصد بعدی: ${chapter.city} با ${host.name}، مرحلهٔ ${faNum(nextLevel + 1)}',
                      style: const TextStyle(
                        color: Color(0xFFFFF3DC),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Round shop / free-coins in the bottom corners (Amirza-style).
          Positioned(
            left: 14,
            bottom: 16,
            child: _cornerButton(
              context,
              'دکان',
              'assets/icons/shop.webp',
              () =>
                  Navigator.of(context).push(svRoute(ShopScreen(state: state))),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 16,
            child: _cornerButton(
              context,
              'سکهٔ رایگان',
              'assets/icons/gift.webp',
              () =>
                  Navigator.of(context).push(svRoute(ShopScreen(state: state))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cornerButton(
    BuildContext context,
    String label,
    String icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: () {
        SvAudio.instance.kick();
        SvAudio.instance.sfx('button');
        onTap();
      },
      borderRadius: BorderRadius.circular(999),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF6C453), Color(0xFFD98E2B)],
              ),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Image.asset(icon, width: 44, height: 44),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              shadows: [Shadow(color: Color(0xAA000000), blurRadius: 5)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    Widget roundBtn({
      required String tooltip,
      required Widget child,
      required VoidCallback onTap,
    }) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: child,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xE6FFF6E4),
          side: const BorderSide(color: SvColors.goldDark, width: 1.4),
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    return Row(
      children: [
        InkWell(
          onTap: () =>
              Navigator.of(context).push(svRoute(ProfileScreen(state: state))),
          borderRadius: BorderRadius.circular(999),
          child: PlayerAvatar(state: state, size: 46),
        ),
        const SizedBox(width: 8),
        CoinPill(
          coins: state.coins,
          onTap: () =>
              Navigator.of(context).push(svRoute(ShopScreen(state: state))),
        ),
        const Spacer(),
        roundBtn(
          tooltip: state.musicTrack >= SvAudio.offIndex
              ? 'موسیقی خاموش است؛ بزن تا روشن شود'
              : 'موسیقی: ${SvAudio.tracks[state.musicTrack].title}؛ بزن تا عوض شود',
          onTap: () {
            final next = (state.musicTrack + 1) % (SvAudio.offIndex + 1);
            state.setMusicTrack(next);
            SvAudio.instance.applySettings(
              track: next,
              volume: state.musicVolume,
              sfxOn: state.sfxOn,
            );
            SvAudio.instance.sfx('button');
          },
          child: Icon(
            state.musicTrack >= SvAudio.offIndex
                ? Icons.music_off_rounded
                : Icons.music_note_rounded,
            color: SvColors.teal,
          ),
        ),
        const SizedBox(width: 8),
        roundBtn(
          tooltip: 'تنظیمات',
          onTap: () => _showSettings(context),
          child: Image.asset(
            'assets/icons/settings.webp',
            width: 26,
            height: 26,
          ),
        ),
      ],
    );
  }

  Widget _titleRibbon(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [SvColors.teal, SvColors.tealDark],
        ),
        borderRadius: BorderRadius.circular(SvRadius.pill),
        border: Border.all(color: SvColors.gold, width: 2),
        boxShadow: SvShadow.card,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'سفر واژه‌ها',
            style: TextStyle(
              fontFamily: SvFonts.display,
              fontFamilyFallback: SvFonts.fallback,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.15,
              shadows: const [Shadow(color: Color(0x66000000), blurRadius: 4)],
            ),
            maxLines: 1,
            softWrap: false,
          ),
          const Text(
            'با واژه‌ها ایران را بگرد',
            style: TextStyle(
              color: Color(0xFFFFF3DC),
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            softWrap: false,
          ),
        ],
      ),
    );
  }

  Widget _sectionsTitle(BuildContext context) {
    return Row(
      children: [
        Text('بخش‌های بازی', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            '${faNum(state.completedLevels)} از ${faNum(state.totalLevels)} مرحله',
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  /// All sections at a glance, chunky tiles (no flat list).
  Widget _sectionsGrid(BuildContext context, int nextLevel, bool allDone) {
    final tiles = <(String, String, String, List<Color>, VoidCallback)>[
      (
        'شروع بازی',
        'سفر داستانی شهرها',
        'assets/icons/play.webp',
        const [Color(0xFFF08A4B), Color(0xFFC25E2B)],
        () => Navigator.of(context).push(
          svCinematicRoute(GameScreen(state: state, levelIndex: nextLevel)),
        ),
      ),
      (
        'بازی روزانه',
        'تقویم و چالش امروز',
        'assets/icons/calendar.webp',
        const [Color(0xFF2E9E8F), Color(0xFF0E5E5A)],
        () => Navigator.of(context).push(svRoute(DailyScreen(state: state))),
      ),
      (
        'استاد واژه‌ها',
        'سخت و زمان‌دار',
        'assets/icons/hint.webp',
        const [Color(0xFFB8547A), Color(0xFF7E2E52)],
        () => Navigator.of(
          context,
        ).push(svRoute(DuelScreen(state: state, initialTier: 2))),
      ),
      (
        'رقابت زمانی',
        'بردها: ${faNum(state.duelWins)}',
        'assets/icons/flame.webp',
        const [Color(0xFF7A4E9E), Color(0xFF4E2E6E)],
        () => Navigator.of(context).push(svRoute(DuelScreen(state: state))),
      ),
      (
        'دکان',
        'سکه و حذف تبلیغات',
        'assets/icons/shop.webp',
        const [Color(0xFFF6C453), Color(0xFFD98E2B)],
        () => Navigator.of(context).push(svRoute(ShopScreen(state: state))),
      ),
      (
        'سکهٔ رایگان',
        'با تبلیغ جایزه‌ای',
        'assets/icons/gift.webp',
        const [Color(0xFF5B9E4D), Color(0xFF356B2A)],
        () => Navigator.of(context).push(svRoute(ShopScreen(state: state))),
      ),
      (
        'افتخارها',
        '${faNum(state.unlockedAchievements.length)} از ${faNum(kAchievements.length)}',
        'assets/icons/trophy.webp',
        const [Color(0xFF3E7CB1), Color(0xFF24507A)],
        () => Navigator.of(
          context,
        ).push(svRoute(AchievementsScreen(state: state))),
      ),
      (
        'آلبوم سفر',
        'رازها و گنجینه',
        'assets/icons/map.webp',
        const [Color(0xFF8A6D3B), Color(0xFF5E4720)],
        () => Navigator.of(context).push(svRoute(AlbumScreen(state: state))),
      ),
      (
        'پروفایل و آواتار',
        state.playerName.isEmpty ? 'آواتارت را بساز' : state.playerName,
        'assets/icons/heart.webp',
        const [Color(0xFFC25E7A), Color(0xFF8E3555)],
        () => Navigator.of(context).push(svRoute(ProfileScreen(state: state))),
      ),
      (
        'تنظیمات',
        'موسیقی، صدا، قلم',
        'assets/icons/settings.webp',
        const [Color(0xFF5E7A7A), Color(0xFF385252)],
        () => _showSettings(context),
      ),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.55,
      ),
      itemBuilder: (context, i) {
        final t = tiles[i];
        return InkWell(
          onTap: () {
            SvAudio.instance.kick();
            SvAudio.instance.sfx('button');
            t.$5();
          },
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: t.$4,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: SvColors.gold, width: 1.8),
              boxShadow: SvShadow.soft,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(t.$3, height: 30),
                const SizedBox(height: 4),
                Text(
                  t.$1,
                  style: TextStyle(
                    fontFamily: SvFonts.display,
                    fontFamilyFallback: SvFonts.fallback,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.2,
                    shadows: const [
                      Shadow(color: Color(0x66000000), blurRadius: 3),
                    ],
                  ),
                  maxLines: 1,
                  softWrap: false,
                ),
                Text(
                  t.$2,
                  style: const TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Big chunky in-scene primary actions (شروع بازی / روزانه / رقابت),
  /// original ribbon-style buttons in the game's own palette.
  Widget _bigActions(BuildContext context, int nextLevel, bool allDone) {
    Widget chunky({
      required String label,
      required String icon,
      required List<Color> colors,
      required VoidCallback onTap,
      bool primary = false,
    }) {
      return Expanded(
        flex: primary ? 3 : 2,
        child: InkWell(
          onTap: () {
            SvAudio.instance.kick();
            SvAudio.instance.sfx('button');
            onTap();
          },
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: primary ? 86 : 78,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: SvColors.gold, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(icon, height: primary ? 28 : 24),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: SvFonts.display,
                      fontFamilyFallback: SvFonts.fallback,
                      fontSize: primary ? 19 : 15.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.2,
                      shadows: const [
                        Shadow(color: Color(0x66000000), blurRadius: 3),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            chunky(
              label: allDone ? 'بازی دوباره' : 'شروع بازی',
              icon: 'assets/icons/play.webp',
              colors: const [Color(0xFFF08A4B), Color(0xFFC25E2B)],
              primary: true,
              onTap: () => Navigator.of(context).push(
                svCinematicRoute(
                  GameScreen(state: state, levelIndex: nextLevel),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            chunky(
              label: 'بازی روزانه',
              icon: 'assets/icons/calendar.webp',
              colors: const [Color(0xFF2E9E8F), Color(0xFF0E5E5A)],
              onTap: () => Navigator.of(
                context,
              ).push(svRoute(DailyScreen(state: state))),
            ),
            const SizedBox(width: 10),
            chunky(
              label: 'استاد واژه‌ها',
              icon: 'assets/icons/hint.webp',
              colors: const [Color(0xFFB8547A), Color(0xFF7E2E52)],
              onTap: () => Navigator.of(
                context,
              ).push(svRoute(DuelScreen(state: state, initialTier: 2))),
            ),
            const SizedBox(width: 10),
            chunky(
              label: 'رقابت زمانی',
              icon: 'assets/icons/flame.webp',
              colors: const [Color(0xFF7A4E9E), Color(0xFF4E2E6E)],
              onTap: () =>
                  Navigator.of(context).push(svRoute(DuelScreen(state: state))),
            ),
          ],
        ),
      ],
    );
  }

  Widget _albumCard(BuildContext context) {
    return InkWell(
      onTap: () =>
          Navigator.of(context).push(svRoute(AlbumScreen(state: state))),
      borderRadius: BorderRadius.circular(SvRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: SvColors.card,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: SvColors.line),
          boxShadow: SvShadow.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D6),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Image.asset(
                'assets/icons/map.webp',
                width: 42,
                height: 42,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'آلبوم سفر و گنجینه',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${faNum(state.secretsFound.length)} از ${faNum(kChapters.length)} واژهٔ راز، '
                    '${faNum(state.totalExtrasFound)} واژهٔ گنجینه',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              color: SvColors.teal,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Widget _achievementsCard(BuildContext context) {
    return InkWell(
      onTap: () =>
          Navigator.of(context).push(svRoute(AchievementsScreen(state: state))),
      borderRadius: BorderRadius.circular(SvRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: SvColors.card,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: SvColors.line),
          boxShadow: SvShadow.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: SvColors.tealSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Image.asset(
                'assets/icons/trophy.webp',
                width: 42,
                height: 42,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'افتخارهای سفر',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${faNum(state.unlockedAchievements.length)} از ${faNum(kAchievements.length)} افتخار گرفته‌ای',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              color: SvColors.teal,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Widget _momentsCard(BuildContext context) {
    return InkWell(
      onTap: () =>
          Navigator.of(context).push(svRoute(MomentsScreen(state: state))),
      borderRadius: BorderRadius.circular(SvRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: SvColors.card,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: SvColors.line),
          boxShadow: SvShadow.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D6),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.sentiment_very_satisfied_rounded,
                color: SvColors.terra,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'لحظه‌های من',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${faNum(state.moments.length)} لحظهٔ بامزه برای دیدن و اشتراک',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_left_rounded,
              color: SvColors.teal,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Widget _duelCard(BuildContext context) {
    return InkWell(
      onTap: () =>
          Navigator.of(context).push(svRoute(DuelScreen(state: state))),
      borderRadius: BorderRadius.circular(SvRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF123B3A), Color(0xFF1D5C57)],
          ),
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: SvColors.goldDark, width: 1.4),
          boxShadow: SvShadow.soft,
        ),
        child: Row(
          children: [
            PlayerAvatar(state: state, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'رقابت زمانی',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'سریع‌تر واژه بساز، جایزه و افتخار بگیر. '
                    'بردها: ${faNum(state.duelWins)}',
                    style: const TextStyle(color: Color(0xFFD8ECEA)),
                  ),
                ],
              ),
            ),
            Image.asset('assets/icons/flame.webp', height: 44),
          ],
        ),
      ),
    );
  }

  Widget _dailyCard(BuildContext context) {
    final done = state.dailyDoneToday;
    return InkWell(
      onTap: () =>
          Navigator.of(context).push(svRoute(DailyScreen(state: state))),
      borderRadius: BorderRadius.circular(SvRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: SvColors.card,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: SvColors.line),
          boxShadow: SvShadow.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D6),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.today_rounded,
                color: SvColors.goldDark,
                size: 29,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'چالش روزانه',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    done
                        ? 'امروز انجام شد؛ فردا با حروف تازه برمی‌گردیم.'
                        : 'سه دقیقه، حروف امروز، هرچه واژه بیشتر بهتر!',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: SvColors.terra,
                  size: 24,
                ),
                Text(
                  '${faNum(state.dailyStreak)} روز',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _progressBar(BuildContext context) {
    final frac = state.totalLevels == 0
        ? 0.0
        : state.completedLevels / state.totalLevels;
    return ClipRRect(
      borderRadius: BorderRadius.circular(SvRadius.pill),
      child: LinearProgressIndicator(
        value: frac,
        minHeight: 10,
        backgroundColor: SvColors.paperDeep,
        valueColor: const AlwaysStoppedAnimation(SvColors.terra),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SvColors.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SvRadius.lg)),
      ),
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: state,
          builder: (context, _) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تنظیمات',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('قلم درشت‌تر'),
                    subtitle: const Text('برای خوانایی راحت‌تر همهٔ خانواده'),
                    value: state.largeFont,
                    activeThumbColor: SvColors.teal,
                    onChanged: state.setLargeFont,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('خواندن راوی'),
                    subtitle: const Text(
                      'داستان را با صدای گوشی بخواند، اگر صدای فارسی داشته باشد',
                    ),
                    value: state.narratorVoice,
                    activeThumbColor: SvColors.teal,
                    onChanged: state.setNarratorVoice,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'موسیقی سنتی',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < SvAudio.tracks.length; i++)
                        ChoiceChip(
                          label: Text(SvAudio.tracks[i].title),
                          selected: state.musicTrack == i,
                          onSelected: (_) {
                            state.setMusicTrack(i);
                            SvAudio.instance.applySettings(
                              track: i,
                              volume: state.musicVolume,
                              sfxOn: state.sfxOn,
                            );
                          },
                        ),
                      ChoiceChip(
                        label: const Text('خاموش'),
                        selected: state.musicTrack >= SvAudio.offIndex,
                        onSelected: (_) {
                          state.setMusicTrack(SvAudio.offIndex);
                          SvAudio.instance.applySettings(
                            track: SvAudio.offIndex,
                            volume: state.musicVolume,
                            sfxOn: state.sfxOn,
                          );
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.volume_down_rounded,
                        color: SvColors.teal,
                      ),
                      Expanded(
                        child: Slider(
                          value: state.musicVolume,
                          activeColor: SvColors.teal,
                          onChanged: (v) {
                            state.setMusicVolume(v);
                            SvAudio.instance.applySettings(
                              track: state.musicTrack,
                              volume: v,
                              sfxOn: state.sfxOn,
                            );
                          },
                        ),
                      ),
                      const Icon(Icons.volume_up_rounded, color: SvColors.teal),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('جلوه‌های صوتی'),
                    subtitle: const Text(
                      'صدای کاشی، سکه، صندوق و میوی پنجه‌طلا',
                    ),
                    value: state.sfxOn,
                    activeThumbColor: SvColors.teal,
                    onChanged: (v) {
                      state.setSfxOn(v);
                      SvAudio.instance.sfxOn = v;
                      if (v) SvAudio.instance.sfx('meow');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.storefront_rounded,
                      color: SvColors.teal,
                    ),
                    title: const Text('فروشگاه سکه و حذف تبلیغات'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(
                        context,
                      ).push(svRoute(ShopScreen(state: state)));
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.help_outline_rounded,
                      color: SvColors.teal,
                    ),
                    title: const Text('چطور بازی کنم؟'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      showTutorial(context, state);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'سفر واژه‌ها نسخهٔ ${faNum(1)}: بازی آفلاین است و اطلاعات پیشرفت فقط روی گوشی شما ذخیره می‌شود.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChapterNode extends StatelessWidget {
  final GameState state;
  final int index;
  const _ChapterNode({required this.state, required this.index});

  @override
  Widget build(BuildContext context) {
    final chapter = kChapters[index];
    final host = kChapterHosts[index];
    final color = SvColors.chapter[index];
    final unlocked = state.chapterUnlocked(index);
    final done = state.chapterCompleted(chapter);
    final total = chapter.levelCount;
    final complete = done >= total;
    final current = unlocked && !complete;
    return InkWell(
      onTap: unlocked
          ? () => Navigator.of(
              context,
            ).push(svRoute(LevelsScreen(state: state, chapterIndex: index)))
          : () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('اول شهر قبلی را تمام کن تا این شهر باز شود.'),
              ),
            ),
      borderRadius: BorderRadius.circular(SvRadius.lg),
      child: Container(
        decoration: BoxDecoration(
          color: SvColors.card,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(
            color: current ? SvColors.goldDark : SvColors.line,
            width: current ? 2.2 : 1.2,
          ),
          boxShadow: SvShadow.soft,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(SvRadius.lg),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Illustrated city panel with the chapter host in front.
                SizedBox(
                  width: 112,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColorFiltered(
                        colorFilter: unlocked
                            ? const ColorFilter.mode(
                                Colors.transparent,
                                BlendMode.multiply,
                              )
                            : const ColorFilter.matrix(<double>[
                                0.33,
                                0.33,
                                0.33,
                                0,
                                40,
                                0.33,
                                0.33,
                                0.33,
                                0,
                                40,
                                0.33,
                                0.33,
                                0.33,
                                0,
                                40,
                                0,
                                0,
                                0,
                                1,
                                0,
                              ]),
                        child: EnvImage(
                          envAsset: SvArt.envCity(index),
                          fallbackAsset: SvArt.city(index),
                        ),
                      ),
                      Positioned(
                        left: 2,
                        bottom: 0,
                        child: unlocked
                            ? Image.asset(host.sprite, height: 86)
                            : ColorFiltered(
                                colorFilter: const ColorFilter.mode(
                                  Color(0xFF3A2E22),
                                  BlendMode.srcIn,
                                ),
                                child: Image.asset(host.sprite, height: 86),
                              ),
                      ),
                      if (!unlocked)
                        const Center(
                          child: Icon(
                            Icons.lock_rounded,
                            color: Colors.white,
                            size: 34,
                            shadows: [
                              Shadow(color: Color(0x88000000), blurRadius: 8),
                            ],
                          ),
                        ),
                      if (complete)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: SvColors.gold,
                              shape: BoxShape.circle,
                              boxShadow: SvShadow.soft,
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${chapter.city} با ${host.name}',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: unlocked
                                          ? SvColors.ink
                                          : SvColors.inkSoft,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(
                              Icons.chevron_left_rounded,
                              color: unlocked ? color : const Color(0xFFC9BBA0),
                              size: 28,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          unlocked
                              ? '${host.title}، ${chapter.tagline}'
                              : 'میزبان این شهر هنوز در سایه است...',
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(SvRadius.pill),
                          child: LinearProgressIndicator(
                            value: total == 0 ? 0 : done / total,
                            minHeight: 8,
                            backgroundColor: SvColors.paperDeep,
                            valueColor: AlwaysStoppedAnimation(color),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            StarRow(
                              stars: complete ? 3 : (done > 0 ? 1 : 0),
                              size: 17,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                '${faNum(done)} از ${faNum(total)} مرحله، ${faNum(state.chapterStars(chapter))} ستاره',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// First-launch / replayable tutorial with the mascot guiding.
Future<void> showTutorial(BuildContext context, GameState state) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(24, 10, 24, 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Mascot(mood: MascotMood.wave, size: 120),
          const SizedBox(height: 8),
          Text(
            'به سفر واژه‌ها خوش آمدی!',
            style: Theme.of(dialogContext).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            '۱. روی حروف بزن و واژه بساز.\n'
            '۲. همهٔ واژه‌های هر مرحله را پیدا کن تا به شهر بعدی برسی.\n'
            '۳. واژهٔ اضافه سکه می‌دهد؛ گیر کردی از راهنما کمک بگیر.',
            style: TextStyle(fontSize: 15.5, height: 1.7),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('شروع سفر'),
        ),
      ],
    ),
  );
  state.markTutorialSeen();
}

/// Illustrated journey map: owner-painted parchment map with the six
/// city landmarks bottom→top; chapter nodes (host portrait + label)
/// sit on their landmarks. Locked hosts are silhouettes.
class _JourneyMap extends StatelessWidget {
  final GameState state;
  const _JourneyMap({required this.state});

  // Landmark centres as fractions of the map image (x, y):
  // Tehran bazaar, Isfahan bridge, Shiraz garden, Tabriz complex,
  // Mashhad golden dome, Yazd windcatchers.
  static const _spots = [
    Offset(0.36, 0.905),
    Offset(0.36, 0.705),
    Offset(0.68, 0.545),
    Offset(0.30, 0.405),
    Offset(0.68, 0.275),
    Offset(0.30, 0.115),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: Border.all(color: SvColors.goldDark, width: 1.6),
        boxShadow: SvShadow.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SvRadius.lg),
        child: AspectRatio(
          aspectRatio: 756 / 1344,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              return Stack(
                children: [
                  Positioned.fill(
                    child: EnvImage(
                      envAsset: SvArt.envMapBg,
                      fallbackAsset: SvArt.pattern,
                    ),
                  ),
                  for (var i = 0; i < kChapters.length; i++)
                    _node(context, i, w, h),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _node(BuildContext context, int i, double w, double h) {
    final chapter = kChapters[i];
    final host = kChapterHosts[i];
    final unlocked = state.chapterUnlocked(i);
    final done = state.chapterCompleted(chapter);
    final complete = done >= chapter.levelCount;
    final current = unlocked && !complete;
    final spot = _spots[i];
    const nodeW = 118.0;
    return Positioned(
      left: (spot.dx * w - nodeW / 2).clamp(4, w - nodeW - 4),
      top: (spot.dy * h - 34).clamp(4, h - 86),
      width: nodeW,
      child: InkWell(
        onTap: unlocked
            ? () => Navigator.of(
                context,
              ).push(svRoute(LevelsScreen(state: state, chapterIndex: i)))
            : () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('اول شهر قبلی را تمام کن تا این شهر باز شود.'),
                ),
              ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: current ? 54 : 44,
              height: current ? 54 : 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: current ? SvColors.terra : SvColors.goldDark,
                  width: current ? 3 : 2,
                ),
                boxShadow: SvShadow.soft,
              ),
              child: unlocked
                  ? Image.asset(SvArt.cityBadges[i], fit: BoxFit.cover)
                  : ColorFiltered(
                      colorFilter: const ColorFilter.matrix([
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ]),
                      child: Opacity(
                        opacity: 0.75,
                        child: Image.asset(
                          SvArt.cityBadges[i],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 3),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xE6FFF6E4),
                borderRadius: BorderRadius.circular(SvRadius.pill),
                border: Border.all(
                  color: current ? SvColors.terra : SvColors.goldDark,
                  width: current ? 1.6 : 1,
                ),
                boxShadow: SvShadow.soft,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (complete)
                    const Icon(
                      Icons.emoji_events_rounded,
                      size: 14,
                      color: SvColors.goldDark,
                    )
                  else if (!unlocked)
                    const Icon(
                      Icons.lock_rounded,
                      size: 13,
                      color: Color(0xFF8A7A5C),
                    ),
                  if (complete || !unlocked) const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      unlocked
                          ? '${chapter.city} با ${host.name}'
                          : chapter.city,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: SvColors.ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if (unlocked)
              Text(
                '${faNum(done)} از ${faNum(chapter.levelCount)}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF5C4322),
                  shadows: [Shadow(color: Color(0xFFFFF6E4), blurRadius: 4)],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
