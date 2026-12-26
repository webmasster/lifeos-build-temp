import 'package:flutter/material.dart';

import '../cast.dart';
import '../data/lines.dart';
import '../mascot.dart';
import '../share_card.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// «لحظه‌های من»: gallery of unlocked funny lines/reactions to re-view
/// and share later. Rare moments are marked with a gold star.
class MomentsScreen extends StatelessWidget {
  final GameState state;
  const MomentsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: SvColors.paper,
            elevation: 0,
            title: const Text('لحظه‌های من'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: CoinPill(coins: state.coins),
              ),
            ],
          ),
          body: SafeArea(
            child: state.moments.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Mascot(mood: MascotMood.wave, size: 130),
                        const SizedBox(height: 16),
                        Text(
                          'هنوز لحظه‌ای ثبت نشده؛ بازی کن، راز پیدا کن، '
                          'اشتباه کن و بخند تا لحظه‌های بامزه اینجا جمع شوند!',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [
                      Text(
                        'جمله‌های بامزه‌ای که در سفر شنیده‌ای؛ '
                        'روی هرکدام بزن تا کارت اشتراکش را بسازی.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      for (final m in state.moments) ...[
                        _tile(context, m),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _tile(BuildContext context, Map<String, Object?> m) {
    final speaker = m['speaker']?.toString() ?? 'رهی';
    final line = m['line']?.toString() ?? '';
    final rare = m['rare'] == true;
    final eventName = m['event']?.toString() ?? '';
    final event = ReactionEvent.values.where((e) => e.name == eventName);
    return InkWell(
      onTap: () => showShareCard(
        context,
        ShareCardData(
          headline: rare
              ? 'یک لحظهٔ کمیاب در سفر واژه‌ها!'
              : 'لحظه‌ای از سفر واژه‌ها',
          speaker: speaker,
          line: line,
        ),
        state: state,
      ),
      borderRadius: BorderRadius.circular(SvRadius.lg),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: SvColors.card,
          borderRadius: BorderRadius.circular(SvRadius.lg),
          border: Border.all(
            color: rare ? SvColors.gold : SvColors.line,
            width: rare ? 1.8 : 1.1,
          ),
          boxShadow: SvShadow.soft,
        ),
        child: Row(
          children: [
            if (speaker == 'ننه‌قصه')
              const CastMember(
                character: CastCharacter.naneQesse,
                expression: CastExpression.laughing,
                size: 54,
              )
            else if (speaker == 'اوستا')
              const CastMember(
                character: CastCharacter.osta,
                expression: CastExpression.laughing,
                size: 54,
              )
            else
              const Mascot(mood: MascotMood.happy, size: 54),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        speaker,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: SvColors.tealDark,
                        ),
                      ),
                      if (rare) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.star_rounded,
                          size: 17,
                          color: SvColors.goldDark,
                        ),
                        const Text(
                          'کمیاب',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: SvColors.goldDark,
                          ),
                        ),
                      ],
                      const Spacer(),
                      if (event.isNotEmpty)
                        Text(
                          event.first.label,
                          style: TextStyle(
                            fontSize: 12,
                            color: SvColors.inkSoft,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(line, style: const TextStyle(height: 1.6)),
                ],
              ),
            ),
            const Icon(Icons.share_rounded, color: SvColors.teal, size: 21),
          ],
        ),
      ),
    );
  }
}
