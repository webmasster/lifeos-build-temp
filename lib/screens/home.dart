import 'package:flutter/material.dart';

import '../art.dart';
import '../comedy.dart';
import '../services/audio.dart';
import '../cast.dart';
import '../data/hosts.dart';
import '../game_logic.dart';
import '../mascot.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import '../data/achievements.dart';
import '../data/story.dart';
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
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                  children: [
                    _header(context),
                    const SizedBox(height: 18),
                    _hero(context, nextLevel, allDone),
                    const SizedBox(height: 14),
                    _bigActions(context, nextLevel, allDone),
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
            ],
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    // Two rows so the game title always shows in full: title row first
    // (mascot + full «سفر واژه‌ها» + settings), controls row below
    // (coin chip + music). No ellipsis on the title, ever.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Mascot(mood: MascotMood.wave, size: 48),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سفر واژه‌ها',
                    style: Theme.of(context).textTheme.headlineSmall,
                    maxLines: 1,
                    softWrap: false,
                  ),
                  Text(
                    'با واژه‌ها ایران را بگرد',
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'تنظیمات',
              onPressed: () => _showSettings(context),
              icon: Image.asset(
                'assets/icons/settings.webp',
                width: 28,
                height: 28,
              ),
              style: IconButton.styleFrom(
                backgroundColor: SvColors.card,
                side: const BorderSide(color: SvColors.line),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            CoinPill(
              coins: state.coins,
              onTap: () =>
                  Navigator.of(context).push(svRoute(ShopScreen(state: state))),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: state.musicTrack >= SvAudio.offIndex
                  ? 'موسیقی خاموش است؛ بزن تا روشن شود'
                  : 'موسیقی: ${SvAudio.tracks[state.musicTrack].title}؛ بزن تا عوض شود',
              onPressed: () {
                final next = (state.musicTrack + 1) % (SvAudio.offIndex + 1);
                state.setMusicTrack(next);
                SvAudio.instance.applySettings(
                  track: next,
                  volume: state.musicVolume,
                  sfxOn: state.sfxOn,
                );
                SvAudio.instance.sfx('button');
              },
              icon: Icon(
                state.musicTrack >= SvAudio.offIndex
                    ? Icons.music_off_rounded
                    : Icons.music_note_rounded,
                color: SvColors.teal,
              ),
              style: IconButton.styleFrom(
                backgroundColor: SvColors.card,
                side: const BorderSide(color: SvColors.line),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _hero(BuildContext context, int nextLevel, bool allDone) {
    final chapter = kChapters.firstWhere(
      (c) => nextLevel >= c.startLevel && nextLevel < c.endLevel,
      orElse: () => kChapters.last,
    );
    final chapterIdx = kChapters.indexOf(chapter);
    final host = kChapterHosts[chapterIdx];
    // Illustrated ensemble poster hero: key art, gradient legibility
    // overlay, drifting sparkles, ornate plaque title, cast strip.
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: Border.all(color: SvColors.goldDark, width: 1.6),
        boxShadow: SvShadow.card,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SvRadius.lg),
        child: Stack(
          children: [
            Positioned.fill(
              child: EnvImage(
                envAsset: SvArt.envHeroBg,
                fallbackAsset: SvArt.hero,
                alignment: const Alignment(0, -0.25),
              ),
            ),
            const Positioned.fill(child: SparkleField(count: 14)),
            // Ensemble cast standing on the road.
            Positioned(
              left: 0,
              right: 0,
              bottom: 196,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Image.asset(SvArt.narratorReading, height: 138),
                    const CastMember(
                      character: CastCharacter.naneQesse,
                      expression: CastExpression.happy,
                      size: 118,
                    ),
                    const Mascot(mood: MascotMood.wave, size: 132),
                    const CastMember(
                      character: CastCharacter.osta,
                      expression: CastExpression.happy,
                      size: 118,
                    ),
                    Image.asset(SvArt.camelSit, height: 88),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      SvColors.tealDark.withValues(alpha: 0.55),
                      SvColors.tealDark.withValues(alpha: 0.92),
                    ],
                    stops: const [0, 0.38, 0.68, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 300, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ornate title plaque.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [SvColors.teal, SvColors.tealDark],
                      ),
                      borderRadius: BorderRadius.circular(SvRadius.pill),
                      border: Border.all(color: SvColors.gold, width: 1.4),
                      boxShadow: SvShadow.soft,
                    ),
                    child: const Text(
                      'سلام مسافر!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    allDone
                        ? 'همهٔ شهرها را گشتی؛ آفرین! می‌توانی مرحله‌ها را دوباره بازی کنی و ستاره‌ها را کامل کنی.'
                        : 'کاروان گمشدهٔ واژه‌ها منتظر توست. مقصد بعدی: ${chapter.city} با ${host.name}، مرحلهٔ ${faNum(nextLevel + 1)}. ${kChapterStories[chapterIdx].nextTeaser}',
                    style: const TextStyle(
                      color: Color(0xFFFFF3DC),
                      fontSize: 14.5,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      shadows: [
                        Shadow(color: Color(0x66000000), blurRadius: 6),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          svRoute(
                            GameScreen(state: state, levelIndex: nextLevel),
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: SvColors.terra,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 26,
                            vertical: 14,
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(allDone ? 'بازی دوباره' : 'ادامهٔ سفر'),
                      ),
                      const SizedBox(width: 10),
                      // Ensemble cast strip: hosts of the journey.
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < kChapterHosts.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(left: 2),
                                  child: Tooltip(
                                    message:
                                        '${kChapterHosts[i].name}، ${kChapterHosts[i].title}',
                                    child: Container(
                                      width: 29,
                                      height: 29,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: i == chapterIdx
                                              ? SvColors.gold
                                              : Colors.white.withValues(
                                                  alpha: 0.7,
                                                ),
                                          width: i == chapterIdx ? 2.2 : 1.2,
                                        ),
                                        boxShadow: SvShadow.soft,
                                      ),
                                      child: ClipOval(
                                        child: Image.asset(
                                          kChapterHosts[i].speaker.portrait,
                                          fit: BoxFit.cover,
                                          alignment: Alignment.topCenter,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        chunky(
          label: 'بازی روزانه',
          icon: 'assets/icons/calendar.webp',
          colors: const [Color(0xFF2E9E8F), Color(0xFF0E5E5A)],
          onTap: () =>
              Navigator.of(context).push(svRoute(DailyScreen(state: state))),
        ),
        const SizedBox(width: 10),
        chunky(
          label: allDone ? 'بازی دوباره' : 'شروع بازی',
          icon: 'assets/icons/play.webp',
          colors: const [Color(0xFFF08A4B), Color(0xFFC25E2B)],
          primary: true,
          onTap: () => Navigator.of(context).push(
            svCinematicRoute(GameScreen(state: state, levelIndex: nextLevel)),
          ),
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
