import 'package:flutter/material.dart';

import '../art.dart';
import '../data/hosts.dart';
import '../data/story.dart';
import '../game_logic.dart';
import '../mascot.dart';
import '../rig.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cutscene.dart';
import 'game.dart';

class LevelsScreen extends StatefulWidget {
  final GameState state;
  final int chapterIndex;
  const LevelsScreen({
    super.key,
    required this.state,
    required this.chapterIndex,
  });

  @override
  State<LevelsScreen> createState() => _LevelsScreenState();
}

class _LevelsScreenState extends State<LevelsScreen> {
  GameState get state => widget.state;
  int get chapterIndex => widget.chapterIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !state.storySeen.contains(chapterIndex)) {
        _showStory();
      }
    });
  }

  Future<void> _showStory() async {
    await Navigator.of(context).push(
      svCinematicRoute(
        CutsceneScreen(state: state, chapterIndex: chapterIndex),
      ),
    );
  }

  Future<void> _showOutro() async {
    await Navigator.of(context).push(
      svRoute(
        CutsceneScreen(state: state, chapterIndex: chapterIndex, outro: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chapter = kChapters[chapterIndex];
    final color = SvColors.chapter[chapterIndex];
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: SvColors.paper,
            elevation: 0,
            title: Text('${chapter.city}: ${chapter.tagline}'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: CoinPill(coins: state.coins),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Container(
                  height: 168,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(SvRadius.lg),
                    border: Border.all(color: SvColors.goldDark, width: 1.4),
                    boxShadow: SvShadow.card,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(SvRadius.lg),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        EnvImage(
                          envAsset: SvArt.envCity(chapterIndex),
                          fallbackAsset: SvArt.city(chapterIndex),
                        ),
                        const SparkleField(count: 12),
                        Positioned(
                          left: 10,
                          bottom: 0,
                          child: RiggedCharacter(
                            config: rigHost(
                              kChapterHosts[chapterIndex].sprite.split('/')[2],
                            ),
                            state: RigState.happy,
                            height: 146,
                          ),
                        ),
                        Positioned(
                          right: 16,
                          bottom: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xCC10201E),
                              borderRadius: BorderRadius.circular(
                                SvRadius.pill,
                              ),
                              border: Border.all(
                                color: SvColors.gold.withValues(alpha: 0.7),
                              ),
                            ),
                            child: Text(
                              '${chapter.city} با ${kChapterHosts[chapterIndex].name}',
                              style: const TextStyle(
                                color: Color(0xFFFFF3DC),
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Mascot(mood: MascotMood.idle, size: 86),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'مرحله‌ها را یکی‌یکی رد کن؛ هر مرحله ستاره و سکه دارد. '
                        'تا حالا ${faNum(state.chapterCompleted(chapter))} از ${faNum(chapter.levelCount)} مرحلهٔ ${chapter.city} را تمام کرده‌ای.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _showStory,
                      icon: const Icon(Icons.auto_stories_rounded, size: 19),
                      label: const Text('داستان این شهر'),
                    ),
                  ],
                ),
                if (state.chaptersComplete.contains(chapterIndex)) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: SvColors.tealSoft,
                      borderRadius: BorderRadius.circular(SvRadius.lg),
                      border: Border.all(color: color),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ادامهٔ داستان...',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          kChapterStories[chapterIndex].cliffhanger,
                          style: const TextStyle(height: 1.65),
                        ),
                        const SizedBox(height: 6),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _showOutro,
                          icon: const Icon(Icons.movie_rounded, size: 19),
                          label: const Text('تماشای پایان فصل'),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          kChapterStories[chapterIndex].nextTeaser,
                          style: const TextStyle(
                            height: 1.65,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: chapter.levelCount,
                  itemBuilder: (context, i) {
                    final level = chapter.startLevel + i;
                    final unlocked = state.isUnlocked(level);
                    final stars = state.stars[level] ?? 0;
                    final isNext = level == state.unlockedUpTo && stars == 0;
                    return InkWell(
                      onTap: unlocked
                          ? () => Navigator.of(context).push(
                              svCinematicRoute(
                                GameScreen(state: state, levelIndex: level),
                              ),
                            )
                          : null,
                      borderRadius: BorderRadius.circular(SvRadius.md),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          gradient: unlocked
                              ? LinearGradient(
                                  begin: Alignment.topRight,
                                  end: Alignment.bottomLeft,
                                  colors: isNext
                                      ? [
                                          Color.lerp(
                                            color,
                                            Colors.white,
                                            0.82,
                                          )!,
                                          Colors.white,
                                        ]
                                      : const [Colors.white, Color(0xFFFFF6E4)],
                                )
                              : null,
                          color: unlocked ? null : const Color(0xFFF1E7D2),
                          borderRadius: BorderRadius.circular(SvRadius.md),
                          border: Border.all(
                            color: isNext ? color : SvColors.line,
                            width: isNext ? 2.4 : 1.2,
                          ),
                          boxShadow: unlocked ? SvShadow.soft : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (unlocked)
                              Text(
                                faNum(level + 1),
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                  color: isNext ? color : SvColors.ink,
                                ),
                              )
                            else
                              const Icon(
                                Icons.lock_rounded,
                                color: Color(0xFFB9A888),
                                size: 24,
                              ),
                            const SizedBox(height: 5),
                            StarRow(stars: stars, size: 15),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),
                _hiddenNode(context, chapter, color),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _hiddenNode(BuildContext context, ChapterData chapter, Color color) {
    final unlocked = state.hiddenUnlocked(chapterIndex);
    final done = state.hiddenDone(chapterIndex);
    final stars = state.stars[state.hiddenLevelIndex(chapterIndex)] ?? 0;
    return InkWell(
      onTap: () {
        if (unlocked) {
          Navigator.of(context).push(
            svRoute(
              GameScreen(
                state: state,
                levelIndex: state.hiddenLevelIndex(chapterIndex),
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'مرحلهٔ مخفی ${chapter.city} با پیدا کردن واژهٔ راز این شهر باز می‌شود؛ راز در یکی از مرحله‌ها پنهان است.',
              ),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(SvRadius.lg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: unlocked ? SvColors.tealDark : const Color(0xFFF1E7D2),
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(
            color: unlocked ? SvColors.gold : SvColors.line,
            width: 1.6,
          ),
          boxShadow: SvShadow.soft,
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: unlocked ? const Color(0xFFFFF0D6) : SvColors.card,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                done
                    ? Icons.emoji_events_rounded
                    : unlocked
                    ? Icons.key_rounded
                    : Icons.help_rounded,
                color: unlocked ? SvColors.goldDark : const Color(0xFFB9A888),
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unlocked
                        ? 'مرحلهٔ مخفی ${chapter.city}'
                        : 'مرحلهٔ مخفی ؟؟؟',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: unlocked ? Colors.white : SvColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    done
                        ? 'تمامش کرده‌ای؛ نشان ${chapter.city} مال توست.'
                        : unlocked
                        ? 'باز شد! جایزه‌اش از مرحله‌های عادی بیشتر است.'
                        : 'واژهٔ راز ${chapter.city} را در مرحله‌ها پیدا کن تا باز شود.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: unlocked
                          ? const Color(0xFFD8ECEA)
                          : SvColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            if (done) StarRow(stars: stars, size: 16),
          ],
        ),
      ),
    );
  }
}
