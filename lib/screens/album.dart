import 'package:flutter/material.dart';

import '../data/hidden.dart';
import '../data/story.dart';
import '../data/levels.dart';
import '../game_logic.dart';
import '../mascot.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cutscene.dart';

/// «آلبوم سفر»: postcards from secret words, hidden-level badges and the
/// treasury («گنجینهٔ واژه‌ها») count per chapter. Undiscovered secrets
/// stay mysterious (؟؟؟) so nothing is spoiled.
class AlbumScreen extends StatelessWidget {
  final GameState state;
  const AlbumScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: SvColors.paper,
            elevation: 0,
            title: const Text('آلبوم سفر'),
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
                Row(
                  children: [
                    const Mascot(mood: MascotMood.wave, size: 86),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'در هر شهر یک واژهٔ راز پنهان است. پیدایش کن تا '
                        'کارت‌پستال شهر و مرحلهٔ مخفی‌اش باز شود. '
                        'تا حالا ${faNum(state.secretsFound.length)} از '
                        '${faNum(kSecrets.length)} راز و '
                        '${faNum(state.totalExtrasFound)} واژهٔ گنجینه پیدا کرده‌ای.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                for (var i = 0; i < kChapters.length; i++) ...[
                  _postcard(context, i),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 10),
                Text(
                  'داستان کاروان گمشدهٔ واژه‌ها',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  'تکه‌های داستان با پیشرفت سفر، واژهٔ راز و مرحلهٔ مخفی باز می‌شوند.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < kChapters.length; i++) ...[
                  _storyChapter(context, i),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _storyChapter(BuildContext context, int i) {
    final story = kChapterStories[i];
    final progress = StoryProgress(
      introsSeen: state.storySeen,
      chaptersComplete: state.chaptersComplete,
      secretsFound: state.secretsFound,
      hiddenDone: state.hiddenDoneChapters,
    );
    final introOpen = progress.introUnlocked(i);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SvColors.card,
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: Border.all(color: SvColors.line),
        boxShadow: SvShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            introOpen ? story.title : 'فصل ؟؟؟',
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          if (!introOpen)
            const Text('با رسیدن به این شهر باز می‌شود.')
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      svRoute(CutsceneScreen(state: state, chapterIndex: i)),
                    ),
                    icon: const Icon(Icons.play_circle_rounded, size: 19),
                    label: const Text('تماشای آغاز فصل'),
                  ),
                  if (progress.cliffhangerUnlocked(i))
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        svRoute(
                          CutsceneScreen(
                            state: state,
                            chapterIndex: i,
                            outro: true,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.movie_rounded, size: 19),
                      label: const Text('تماشای پایان فصل'),
                    ),
                ],
              ),
            ),
          if (introOpen) ...[
            for (final beat in story.intro) ...[
              Text(
                '${beat.speaker}: ${beat.line}',
                style: const TextStyle(height: 1.65, fontSize: 13.5),
              ),
              const SizedBox(height: 6),
            ],
            if (progress.cliffhangerUnlocked(i))
              Text(
                'ادامهٔ داستان: ${story.cliffhanger}',
                style: const TextStyle(
                  height: 1.65,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              const Text(
                'پایان این فصل با تمام کردن شهر باز می‌شود...',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            const SizedBox(height: 6),
            Text(
              progress.loreUnlocked(i)
                  ? story.secretLore
                  : 'راز این شهر هنوز پیدا نشده است.',
              style: const TextStyle(height: 1.65, fontSize: 13.5),
            ),
            const SizedBox(height: 6),
            Text(
              progress.fragmentUnlocked(i)
                  ? story.hiddenFragment
                  : 'تکهٔ پنهان این شهر در مرحلهٔ مخفی است.',
              style: const TextStyle(height: 1.65, fontSize: 13.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _postcard(BuildContext context, int chapterIndex) {
    final chapter = kChapters[chapterIndex];
    final secret = kSecrets[chapterIndex];
    final found = state.secretsFound.contains(chapterIndex);
    final hiddenDone = state.hiddenDone(chapterIndex);
    final color = SvColors.chapter[chapterIndex];
    var extrasFound = 0;
    var extrasTotal = 0;
    for (var l = chapter.startLevel; l < chapter.endLevel; l++) {
      extrasFound += state.extrasFoundIn(l);
      extrasTotal += kLevels[l].extras.length;
    }
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: found ? SvColors.card : const Color(0xFFF1E7D2),
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: Border.all(color: found ? color : SvColors.line, width: 1.4),
        boxShadow: SvShadow.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: found ? color : SvColors.card,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  found ? Icons.markunread_mailbox_rounded : Icons.lock_rounded,
                  color: found ? Colors.white : const Color(0xFFB9A888),
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      found ? secret.postcardTitle : 'کارت‌پستال ؟؟؟',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      found
                          ? 'واژهٔ راز: «${secret.word}»'
                          : 'واژهٔ راز ${chapter.city} هنوز پیدا نشده',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: SvColors.inkSoft,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (hiddenDone)
                const Icon(
                  Icons.emoji_events_rounded,
                  color: SvColors.goldDark,
                  size: 28,
                ),
            ],
          ),
          if (found) ...[
            const SizedBox(height: 12),
            Text(
              secret.postcardText,
              style: const TextStyle(fontSize: 14, height: 1.6),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.diamond_rounded, size: 16),
                label: Text(
                  'گنجینهٔ ${chapter.city}: ${faNum(extrasFound)} از ${faNum(extrasTotal)}',
                ),
                backgroundColor: const Color(0xFFFFF0D6),
                side: const BorderSide(color: SvColors.line),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                avatar: Icon(
                  hiddenDone
                      ? Icons.emoji_events_rounded
                      : found
                      ? Icons.key_rounded
                      : Icons.help_rounded,
                  size: 16,
                ),
                label: Text(
                  hiddenDone
                      ? 'نشان مرحلهٔ مخفی گرفته شد'
                      : found
                      ? 'مرحلهٔ مخفی باز است'
                      : 'مرحلهٔ مخفی قفل است',
                ),
                backgroundColor: SvColors.tealSoft,
                side: const BorderSide(color: SvColors.line),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
