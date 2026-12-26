import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/garden_tokens.dart';
import 'garden_internal.dart';
import 'garden_pressable.dart';

/// v2 motion components (DESIGN_SYSTEM.md 13.3): staggered
/// entrances, the success celebration, count-up numbers and
/// fade-through switching. Every one collapses under reduce-motion
/// / performance mode via [gardenAnimationsOn] — content is never
/// hidden behind an animation that did not run.

/// Staggered entrance for a column of children: each item fades in
/// while rising 12dp, delayed by [GardenMotion.staggerDelay].
/// Under reduce-motion children render immediately, fully opaque.
class GardenStagger extends StatelessWidget {
  const GardenStagger({super.key, required this.children, this.spacing = 0});

  final List<Widget> children;

  /// Vertical gap between children (use tokens.cardGap /
  /// sectionGap at the call site).
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (!gardenAnimationsOn(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0 && spacing > 0) SizedBox(height: spacing),
            children[i],
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0 && spacing > 0) SizedBox(height: spacing),
          _StaggerItem(index: i, child: children[i]),
        ],
      ],
    );
  }
}

class _StaggerItem extends StatefulWidget {
  const _StaggerItem({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_StaggerItem> createState() => _StaggerItemState();
}

class _StaggerItemState extends State<_StaggerItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GardenMotion.page,
  );

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(GardenMotion.staggerDelay(widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: GardenMotion.enter,
    );
    // Materialize entrance (v3): fade + rise + condense from 98%.
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Success celebration: a one-shot burst of petals/leaves around
/// the success mark (day complete, goal reached, stage up).
/// [active] triggers the burst once per false->true flip; under
/// reduce-motion only the static mark shows. Decorative layer is
/// excluded from semantics; [semanticLabel] announces the win.
class GardenCelebration extends StatefulWidget {
  const GardenCelebration({
    super.key,
    required this.active,
    required this.semanticLabel,
    this.size = 120,
  });

  final bool active;
  final String semanticLabel;
  final double size;

  @override
  State<GardenCelebration> createState() => _GardenCelebrationState();
}

class _GardenCelebrationState extends State<GardenCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GardenMotion.celebration,
  );

  @override
  void didUpdateWidget(GardenCelebration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final animate = gardenAnimationsOn(context);
    return Semantics(
      container: true,
      liveRegion: widget.active,
      label: widget.active ? widget.semanticLabel : null,
      child: ExcludeSemantics(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (animate)
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    size: Size.square(widget.size),
                    painter: _PetalBurstPainter(
                      progress: _controller.value,
                      colors: [
                        tokens.moss400,
                        tokens.amber,
                        tokens.berry,
                        tokens.river,
                        tokens.sage200,
                      ],
                    ),
                  ),
                ),
              GardenSuccessMark(completed: widget.active),
            ],
          ),
        ),
      ),
    );
  }
}

class _PetalBurstPainter extends CustomPainter {
  const _PetalBurstPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = Offset(size.width / 2, size.height / 2);
    final eased = GardenMotion.enter.transform(progress);
    final maxRadius = size.shortestSide / 2 - 8;
    const count = 14;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 + (i.isEven ? 0.18 : -0.12);
      final distance = 20 + (maxRadius - 20) * eased;
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * distance;
      final petal = 5.0 * (1 - progress * 0.55);
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(
          alpha: (1 - progress).clamp(0.0, 1.0),
        );
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + progress * 1.6);
      // Petal: two arcs meeting at the tips.
      final path = Path()
        ..moveTo(0, -petal)
        ..quadraticBezierTo(petal * 0.8, 0, 0, petal)
        ..quadraticBezierTo(-petal * 0.8, 0, 0, -petal);
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.colors != colors;
}

/// Count-up hero number with localized tabular digits. Animates from
/// the previous value; instant under reduce-motion. The semantic
/// label always carries the final value.
class GardenAnimatedNumber extends StatelessWidget {
  const GardenAnimatedNumber({
    super.key,
    required this.value,
    this.suffix,
    this.style,
    this.semanticLabel,
  });

  final int value;
  final String? suffix;
  final TextStyle? style;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textStyle = style ?? tokens.statStyle();
    final strings = gardenStringsOf(context);
    String format(int v) =>
        '${strings.number(v)}${suffix == null ? '' : ' $suffix'}';
    return Semantics(
      container: true,
      label: semanticLabel ?? format(value),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<int>(
          tween: IntTween(end: value),
          duration: gardenMotion(context, GardenMotion.page),
          curve: GardenMotion.enter,
          builder: (context, animated, _) =>
              Text(format(animated), style: textStyle),
        ),
      ),
    );
  }
}

/// Fade-through switcher for tab/segment content: outgoing fades
/// out first half, incoming materializes (fade + rise + condense
/// from 98%, v3) second half. Reduce-motion = instant swap.
class GardenFadeThrough extends StatelessWidget {
  const GardenFadeThrough({super.key, required this.child});

  /// Give the child a ValueKey that changes with the content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: gardenMotion(context, GardenMotion.base),
      switchInCurve: GardenMotion.enter,
      switchOutCurve: GardenMotion.exit,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(animation),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.98, end: 1).animate(animation),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
