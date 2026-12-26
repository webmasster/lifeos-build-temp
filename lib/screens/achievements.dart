import 'package:flutter/material.dart';

import '../data/achievements.dart';
import '../game_logic.dart';
import '../mascot.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// «افتخارهای سفر»: achievements album by category, with progress bars
/// for locked badges. None requires a purchase or watching an ad.
class AchievementsScreen extends StatelessWidget {
  final GameState state;
  const AchievementsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final unlocked = state.unlockedAchievements.length;
        final total = kAchievements.length;
        final percent = total == 0 ? 0 : (unlocked * 100 / total).round();
        final categories = <String>[];
        for (final a in kAchievements) {
          if (!categories.contains(a.category)) categories.add(a.category);
        }
        return Scaffold(
          appBar: AppBar(
            backgroundColor: SvColors.paper,
            elevation: 0,
            title: const Text('افتخارهای سفر'),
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
                    const Mascot(mood: MascotMood.happy, size: 86),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${faNum(unlocked)} از ${faNum(total)} افتخار، '
                            '${faNum(percent)}٪ کامل',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: total == 0 ? 0 : unlocked / total,
                              minHeight: 10,
                              backgroundColor: const Color(0xFFF1E7D2),
                              color: SvColors.goldDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'همهٔ افتخارها با بازی کردن به دست می‌آیند؛ '
                            'نه خریدی لازم است، نه تبلیغی.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                for (final category in categories) ...[
                  const SizedBox(height: 24),
                  Text(
                    category,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  for (final a in kAchievements.where(
                    (x) => x.category == category,
                  )) ...[_tile(context, a), const SizedBox(height: 10)],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tile(BuildContext context, Achievement a) {
    final unlocked = state.unlockedAchievements.containsKey(a.id);
    final progress = a.progress(state).clamp(0, a.target);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked ? SvColors.card : const Color(0xFFFBF3E2),
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: Border.all(
          color: unlocked ? a.tier.color : SvColors.line,
          width: unlocked ? 1.6 : 1.1,
        ),
        boxShadow: SvShadow.soft,
      ),
      child: Row(
        children: [
          AchievementBadge(
            icon: a.icon,
            color: a.tier.color,
            unlocked: unlocked,
            size: 54,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        a.name,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(a.tier.label),
                      backgroundColor: a.tier.color.withValues(alpha: 0.16),
                      side: BorderSide(
                        color: a.tier.color.withValues(alpha: 0.5),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  a.description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: SvColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 8),
                if (unlocked)
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: SvColors.teal,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'گرفته شد، ${faNum(a.tier.rewardCoins)} سکه',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: SvColors.tealDark,
                        ),
                      ),
                    ],
                  )
                else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: a.target == 0 ? 0 : progress / a.target,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFF1E7D2),
                      color: a.tier.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${faNum(progress)} از ${faNum(a.target)}',
                    style: TextStyle(fontSize: 12, color: SvColors.inkSoft),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
