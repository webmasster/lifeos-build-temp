import 'dart:math';

import 'package:flutter/material.dart';

import 'art.dart';
import 'services/audio.dart';
import 'theme.dart';

/// «پنجه‌طلا» the cat and the baby camel: the game's comedy duo.
/// Original catchphrases and banter; the owner can rename the cat.
abstract final class SvComedy {
  static const catName = 'پنجه‌طلا';
  static const camelName = 'شتر کوچولو';
  static const catCatchphrase = 'میو یعنی بله، ولی با ناز!';
  static const camelCatchphrase = 'من کوهان دارم، پس حرفم درسته!';

  /// Alternating banter: (isCat, line). Tap the duo for the next gag.
  static const banter = <(bool, String)>[
    (true, 'میو یعنی بله، ولی با ناز!'),
    (false, 'من کوهان دارم، پس حرفم درسته!'),
    (true, 'تو کوهان داری، من پنجهٔ طلا دارم. حساب سربه‌سره!'),
    (false, 'دیشب روی زینم خوابیدی، صبح بیدار شدم دیدم خرخر می‌کنی!'),
    (true, 'اون خرخر نبود، لالایی کاروان بود.'),
    (false, 'پس چرا موش‌ها هم خوابشون برد؟'),
    (true, 'واژه‌ها رو من پیدا می‌کنم، تو فقط راه برو.'),
    (false, 'راه رفتن با من، واژه با تو، سکه‌ها نصف‌نصف؟'),
    (true, 'سکه‌ها رو بشمر، من چرت می‌زنم.'),
    (false, 'تو همیشه چرت می‌زنی!'),
    (true, 'گربهٔ حرفه‌ای بین دو چرت، یه چرت دیگه هم می‌زنه.'),
    (false, 'اگه واژهٔ راز رو پیدا کنیم، یه عالمه یونجه مهمون منی.'),
    (true, 'یونجه؟ من ماهی می‌خوام، با پنجهٔ طلا امضا می‌کنم!'),
    (false, 'باشه، ماهی برای تو، یونجه برای من، واژه برای مسافر.'),
  ];

  static const wrongTeasing = <String>[
    'پنجه‌طلا: میو! این واژه رو موش‌ها هم قبول ندارن!',
    'شتر کوچولو: کوهانم می‌گه یه حرفش جابه‌جاست!',
    'پنجه‌طلا: نزدیک بودی… مثل من و ماهیِ توی حوض!',
    'شتر کوچولو: اشکالی نداره، کاروان هم گاهی دور می‌زنه.',
    'پنجه‌طلا: این واژه رو با پنجه‌م پاک کردم، یکی دیگه بساز!',
  ];

  static const winLines = <String>[
    'پنجه‌طلا: دیدی؟ پنجهٔ طلا همیشه برنده‌ست!',
    'شتر کوچولو: کوهانم از خوشحالی تکون می‌خوره!',
    'پنجه‌طلا: حالا ماهیِ جایزه‌م کو؟',
    'شتر کوچولو: کاروان جلو می‌ره، واژه‌ها هم با ما میان!',
  ];

  static const idleGags = <String>[
    'پنجه‌طلا روی زین خوابیده… شتر کوچولو تکونش می‌ده!',
    'پنجه‌طلا: پنج دقیقه دیگه… فقط پنج دقیقهٔ گربه‌ای!',
    'شتر کوچولو: بیدار شو، واژه‌ها منتظرن!',
    'پنجه‌طلا با دمش واژه‌ها رو شمرده، یکی کمه!',
  ];

  static String pick(List<String> lines, [Random? random]) =>
      lines[(random ?? Random()).nextInt(lines.length)];
}

/// Home banter card: cat and camel face off, speech bubbles alternate,
/// idle antics (cat naps/bobs, camel shakes), tap for the next gag.
/// Reduce-motion: static poses, tap still advances the line.
class CatCamelBanter extends StatefulWidget {
  const CatCamelBanter({super.key});

  @override
  State<CatCamelBanter> createState() => _CatCamelBanterState();
}

class _CatCamelBanterState extends State<CatCamelBanter>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  int _cycles = 0;
  late final AnimationController _idle;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    // Advance the gag every two idle cycles (~4.8s); no Timer, so
    // widget tests and reduce-motion stay clean.
    _idle.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        if (++_cycles % 2 == 0) {
          setState(() => _index = (_index + 1) % SvComedy.banter.length);
        }
      }
    });
  }

  @override
  void dispose() {
    _idle.dispose();
    super.dispose();
  }

  void _next() {
    setState(() => _index = (_index + 1) % SvComedy.banter.length);
    SvAudio.instance.kick();
    final isCat = SvComedy.banter[_index].$1;
    SvAudio.instance.sfx(isCat ? 'meow' : 'camel', gain: 0.8);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final (isCat, line) = SvComedy.banter[_index];
    return GestureDetector(
      onTap: _next,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        decoration: BoxDecoration(
          color: SvColors.card,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(color: SvColors.line),
          boxShadow: SvShadow.soft,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    '${SvComedy.catName} و ${SvComedy.camelName}',
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.theater_comedy_rounded,
                    color: SvColors.terra, size: 22),
              ],
            ),
            const SizedBox(height: 8),
            // Speech bubble above the speaker.
            Align(
              alignment:
                  isCat ? Alignment.centerRight : Alignment.centerLeft,
              child: AnimatedSwitcher(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 320),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: CurvedAnimation(
                      parent: anim, curve: Curves.easeOutBack),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: Container(
                  key: ValueKey(_index),
                  constraints: const BoxConstraints(maxWidth: 270),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: isCat ? const Color(0xFFFFF3D6) : SvColors.tealSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: isCat ? SvColors.gold : SvColors.teal,
                        width: 1.6),
                  ),
                  child: Text(
                    line,
                    style: const TextStyle(
                      fontFamily: SvFonts.story,
                      fontFamilyFallback: SvFonts.fallback,
                      fontSize: 16.5,
                      height: 1.5,
                      color: SvColors.ink,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedBuilder(
              animation: _idle,
              builder: (context, _) {
                final t = reduceMotion ? 0.5 : _idle.value;
                final catBob = (t - 0.5) * 7;
                final camelShake = isCat ? 0.0 : (t - 0.5) * 0.05;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Cat (right in RTL): naps, stretches, waves.
                    Transform.translate(
                      offset: Offset(0, catBob),
                      child: Image.asset(
                        _index % 5 == 3
                            ? SvArt.catSleep
                            : _index % 5 == 4
                                ? SvArt.catStretch
                                : SvArt.catWave,
                        height: isCat ? 118 : 100,
                      ),
                    ),
                    Transform.rotate(
                      angle: camelShake,
                      child: Image.asset(
                        isCat ? SvArt.camelSit : SvArt.camelJump,
                        height: isCat ? 100 : 118,
                      ),
                    ),
                  ],
                );
              },
            ),
            Text(
              'بزن روشون تا کل‌کل بعدی رو بشنوی!',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
