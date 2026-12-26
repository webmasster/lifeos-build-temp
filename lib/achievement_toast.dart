import 'dart:async';

import 'package:flutter/material.dart';

import 'data/achievements.dart';
import 'game_logic.dart';
import 'mascot.dart';
import 'rewards.dart';
import 'state.dart';
import 'theme.dart';

/// Animated celebration banner shown over any screen when an achievement
/// unlocks: badge pop, coin reward, رهی celebrating. Queued, auto-dismiss.
class AchievementToastOverlay extends StatefulWidget {
  final GameState state;
  final Widget child;
  const AchievementToastOverlay({
    super.key,
    required this.state,
    required this.child,
  });

  @override
  State<AchievementToastOverlay> createState() =>
      _AchievementToastOverlayState();
}

class _AchievementToastOverlayState extends State<AchievementToastOverlay> {
  Achievement? _current;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_maybeShow);
  }

  @override
  void dispose() {
    widget.state.removeListener(_maybeShow);
    _timer?.cancel();
    super.dispose();
  }

  void _maybeShow() {
    if (_current != null || widget.state.pendingAchievements.isEmpty) return;
    final id = widget.state.pendingAchievements.removeAt(0);
    final achievement = achievementById(id);
    if (achievement == null) return;
    setState(() => _current = achievement);
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 3600), _dismiss);
  }

  void _dismiss() {
    _timer?.cancel();
    if (!mounted) return;
    setState(() => _current = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());
  }

  @override
  Widget build(BuildContext context) {
    final a = _current;
    return Stack(
      children: [
        widget.child,
        if (a != null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            right: 16,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutBack,
              builder: (context, v, child) => Transform.translate(
                offset: Offset(0, -30 * (1 - v)),
                child: Opacity(opacity: v.clamp(0, 1), child: child),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _dismiss,
                  borderRadius: BorderRadius.circular(SvRadius.lg),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: SvColors.tealDark,
                      borderRadius: BorderRadius.circular(SvRadius.lg),
                      border: Border.all(color: SvColors.gold, width: 1.6),
                      boxShadow: SvShadow.soft,
                    ),
                    child: Stack(
                      children: [
                        // Shine sweep across the banner.
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(SvRadius.lg),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: -1.2, end: 1.6),
                              duration: const Duration(milliseconds: 1400),
                              curve: Curves.easeInOut,
                              builder: (context, v, _) => Transform.translate(
                                offset: Offset(
                                  v * MediaQuery.of(context).size.width * 0.7,
                                  0,
                                ),
                                child: Transform.rotate(
                                  angle: 0.5,
                                  child: Container(
                                    width: 70,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withValues(alpha: 0),
                                          Colors.white.withValues(alpha: 0.28),
                                          Colors.white.withValues(alpha: 0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 650),
                              curve: Curves.elasticOut,
                              builder: (context, v, child) =>
                                  Transform.scale(scale: v, child: child),
                              child: MedalUnlock(
                                asset: switch (a.tier) {
                                  AchievementTier.bronze => SvItems.medalBronze,
                                  AchievementTier.silver => SvItems.medalSilver,
                                  AchievementTier.gold => SvItems.medalGold,
                                },
                                size: 62,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'افتخار تازه!',
                                    style: TextStyle(
                                      color: Color(0xFFFFD98A),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    a.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    '${faNum(a.tier.rewardCoins)} سکه، ${a.tier.label}',
                                    style: const TextStyle(
                                      color: Color(0xFFD8ECEA),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Mascot(mood: MascotMood.happy, size: 64),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
