import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/design_system/garden_components.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Living Garden v2 presentation kit (redesign workstream R2:
/// امروز، باغ، برنامه).
///
/// One shared visual grammar for the three rebuilt surfaces, built
/// only on the existing garden tokens/components so the concurrent
/// design-system v2 work can re-skin underneath it:
///
/// * [GardenV2Entrance] — the signature staggered rise: sections
///   settle in top-to-bottom (fade + 16dp rise + 98.5%→100% scale),
///   never a bounce. Collapses to a plain child under reduce-motion,
///   performance mode, or the platform disable-animations flag.
/// * [GardenV2SectionHeader] — eyebrow + Leila title + caption with
///   a leaf accent bar; the one section voice of v2.
/// * [GardenV2Skeleton] / [GardenV2Error] — designed loading and
///   error states (no bare spinners, no raw error text).
/// * [GardenV2ProgressBar] — animated capsule progress with a
///   Persian-percent semantic value.
/// * [GardenCelebrationBurst] — the watering celebration: droplets
///   and leaves burst from the plant while a small pill floats up.
///
/// No live blur anywhere here: the floating dock owns the page blur
/// budget (max 2), everything below is fake glass / flat token fills.

/// Whether v2 decorative motion may run: app effects switch AND
/// performance mode AND the platform flag must all allow it (same
/// law as the design-system components).
bool gardenV2AnimationsOn(BuildContext context) {
  final effects = GardenEffects.of(context);
  return effects.animationsEnabled &&
      !effects.performanceModeActive &&
      !MediaQuery.disableAnimationsOf(context);
}

/// Staggered section entrance. [index] is the section's position on
/// the page (0 = first); delay is capped so deep sections never
/// wait. Under reduce-motion/performance mode the child renders
/// immediately with no transform.
class GardenV2Entrance extends StatefulWidget {
  const GardenV2Entrance({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<GardenV2Entrance> createState() => _GardenV2EntranceState();
}

class _GardenV2EntranceState extends State<GardenV2Entrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Timer? _delay;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    if (!gardenV2AnimationsOn(context)) return;
    final controller = AnimationController(
      vsync: this,
      duration: GardenMotion.page,
    );
    _controller = controller;
    final delay = GardenMotion.staggerDelay(widget.index);
    if (delay == Duration.zero) {
      controller.forward();
    } else {
      _delay = Timer(delay, () {
        if (mounted) controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final t = GardenMotion.enter.transform(controller.value);
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 16 * (1 - t)),
              child: Transform.scale(
                scale: 0.985 + 0.015 * t,
                alignment: Alignment.topCenter,
                child: child,
              ),
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// The v2 section voice: a short leaf accent bar, an optional
/// eyebrow line, the title in Leila, an optional warm caption, and
/// an optional trailing action. [dark] renders cream/sage for the
/// forest surfaces (باغ); the default follows the theme tokens.
/// [compact] is the in-card variant (smaller title, no eyebrow gap).
class GardenV2SectionHeader extends StatelessWidget {
  const GardenV2SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.caption,
    this.trailing,
    this.dark = false,
    this.compact = false,
    this.accent,
  });

  final String title;
  final String? eyebrow;
  final String? caption;
  final Widget? trailing;
  final bool dark;
  final bool compact;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final titleColor = dark ? tokens.cream : v6.onCard;
    final captionColor = dark ? tokens.sage200 : v6.quietText;
    // v6: hierarchy is type alone — quiet eyebrow, one semibold
    // title, quiet caption. No accent bar, no competing chrome.
    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null)
          Text(
            eyebrow!,
            style: tokens
                .captionStyle(color: captionColor)
                .copyWith(fontWeight: FontWeight.w600, height: 1.6),
          ),
        Text(
          title,
          style: tokens
              .titleStyle(color: titleColor)
              .copyWith(
                fontSize: compact ? 16 : 19,
                fontWeight: FontWeight.w600,
                height: 1.55,
              ),
        ),
        if (caption != null) ...[
          const SizedBox(height: GardenSpace.s4),
          Text(
            caption!,
            style: tokens
                .bodySmallStyle(color: captionColor)
                .copyWith(height: 1.7),
          ),
        ],
      ],
    );
    // Large text (≥1.3x): a trailing action at its natural width
    // starves the Expanded title and overflows the row (the
    // «مشاهده همه» ghost button alone exceeds a phone card at
    // 2.0x). Reflow instead: title full width, trailing under it
    // at natural size — nothing ellipsised, nothing clipped.
    if (trailing != null && MediaQuery.textScalerOf(context).scale(1) >= 1.3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          titleColumn,
          const SizedBox(height: GardenSpace.s8),
          trailing!,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: titleColumn),
          if (trailing != null) ...[
            const SizedBox(width: GardenSpace.s12),
            Center(child: trailing!),
          ],
        ],
      ),
    );
  }
}

/// Designed loading state: ghost rows shaped like the content they
/// replace, breathing gently. Static under reduce-motion /
/// performance mode. Announced once as loading; ghost shapes are
/// excluded from semantics.
class GardenV2Skeleton extends ConsumerStatefulWidget {
  const GardenV2Skeleton({super.key, this.rows = 3, this.dark = false});

  final int rows;
  final bool dark;

  @override
  ConsumerState<GardenV2Skeleton> createState() => _GardenV2SkeletonState();
}

class _GardenV2SkeletonState extends ConsumerState<GardenV2Skeleton>
    with SingleTickerProviderStateMixin {
  AppStrings get s => ref.read(appStringsProvider);

  AnimationController? _pulse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pulse != null || !gardenV2AnimationsOn(context)) return;
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final base = widget.dark
        ? tokens.sage200.withValues(alpha: 0.16)
        : tokens.outlineVariant.withValues(alpha: 0.55);
    Widget block(double widthFactor, double height) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(GardenRadius.capsule),
        ),
      ),
    );
    // Ghost geometry mirrors the real rows it replaces: 48dp
    // disc, 12dp gap, title/caption bars on GardenSpace steps.
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        block(0.42, GardenSpace.s16),
        const SizedBox(height: GardenSpace.s16),
        for (var i = 0; i < widget.rows; i++) ...[
          Row(
            children: [
              Container(
                width: GardenSpace.s48,
                height: GardenSpace.s48,
                decoration: BoxDecoration(color: base, shape: BoxShape.circle),
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    block(0.72, GardenSpace.s12),
                    const SizedBox(height: GardenSpace.s8),
                    block(0.45, GardenSpace.s12),
                  ],
                ),
              ),
            ],
          ),
          if (i + 1 < widget.rows) const SizedBox(height: GardenSpace.s16),
        ],
      ],
    );
    return Semantics(
      label: s.hubLoading,
      child: ExcludeSemantics(
        child: _pulse == null
            ? Opacity(opacity: 0.65, child: content)
            : FadeTransition(
                opacity: Tween<double>(begin: 0.45, end: 0.85).animate(
                  CurvedAnimation(parent: _pulse!, curve: Curves.easeInOut),
                ),
                child: content,
              ),
      ),
    );
  }
}

/// Designed error state: soft icon disc, one warm honest line, and
/// a ≥48dp retry pill. Never shows raw exception text.
class GardenV2Error extends ConsumerWidget {
  const GardenV2Error({super.key, required this.onRetry, this.dark = false});

  final VoidCallback onRetry;
  final bool dark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final fg = dark ? tokens.cream : tokens.onSurface;
    final muted = dark ? tokens.sage200 : tokens.mutedText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: GardenSpace.s48,
          height: GardenSpace.s48,
          decoration: BoxDecoration(
            color: tokens.berry.withValues(alpha: dark ? 0.28 : 0.14),
            shape: BoxShape.circle,
          ),
          child: GardenIcon(
            GardenIcons.ecoOutlined,
            size: GardenIcon.medium,
            color: dark ? tokens.cream : tokens.berryText,
          ),
        ),
        const SizedBox(height: GardenSpace.s12),
        Text(
          s.loadError,
          textAlign: TextAlign.center,
          style: tokens.bodyStyle(color: fg).copyWith(height: 1.7),
        ),
        const SizedBox(height: GardenSpace.s4),
        Text(
          s.smCheckYourConnectionAndTryAgainYour,
          textAlign: TextAlign.center,
          style: tokens.bodySmallStyle(color: muted).copyWith(height: 1.7),
        ),
        const SizedBox(height: GardenSpace.s16),
        BlackPillButton(
          label: s.todayRetry,
          icon: GardenIcons.refreshRounded,
          expand: false,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

/// v6 gradient progress (teal → deep) via [GradientProgressBar];
/// semantics carry the Persian percent so the bar is never the
/// only carrier of the number. [color]/[trackColor] are kept in
/// the signature for call-site compatibility — v6 has one
/// progress language, so they no longer paint.
class GardenV2ProgressBar extends ConsumerWidget {
  const GardenV2ProgressBar({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
    this.height = 8,
    this.semanticLabel,
  });

  final double value;
  final Color? color;
  final Color? trackColor;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final clamped = value.clamp(0.0, 1.0);
    final percent = s.number((clamped * 100).round());
    // Preserve the pre-v6 semantics contract (label + percent as
    // the node's value); the DS bar's own label is excluded.
    return Semantics(
      container: true,
      label: semanticLabel ?? s.progressWord,
      value: '$percent${s.percentUnit}',
      child: ExcludeSemantics(
        child: GradientProgressBar(value: clamped, height: height),
      ),
    );
  }
}

/// The watering celebration overlay. Place inside a [Stack] over
/// the plant/chip; flip [active] true for ~900ms after a successful
/// watering. Droplets and leaves burst outward and a pill with
/// [label] floats up and fades. Under reduce-motion/performance
/// mode only the pill shows, statically, for the same window —
/// the success is still announced by the caller's snackbar/labels.
class GardenCelebrationBurst extends StatefulWidget {
  const GardenCelebrationBurst({super.key, required this.active, this.label});

  final bool active;
  final String? label;

  @override
  State<GardenCelebrationBurst> createState() => _GardenCelebrationBurstState();
}

class _GardenCelebrationBurstState extends State<GardenCelebrationBurst>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didUpdateWidget(GardenCelebrationBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      if (!gardenV2AnimationsOn(context)) return;
      _controller ??= AnimationController(
        vsync: this,
        duration: GardenMotion.celebration,
      );
      _controller!.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    final tokens = context.garden;
    final controller = _controller;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (controller != null)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: controller,
                  builder: (context, _) => CustomPaint(
                    painter: _BurstPainter(
                      progress: controller.value,
                      droplet: tokens.river,
                      leaf: tokens.moss400,
                      spark: tokens.amber,
                    ),
                  ),
                ),
              ),
            if (widget.label != null)
              Positioned(
                top: -GardenSpace.s8,
                child: controller == null
                    ? _pill(context)
                    : AnimatedBuilder(
                        animation: controller,
                        builder: (context, child) {
                          final t = controller.value;
                          final fade = t < 0.7 ? 1.0 : 1 - (t - 0.7) / 0.3;
                          return Opacity(
                            opacity: fade.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, -26 * t),
                              child: child,
                            ),
                          );
                        },
                        child: _pill(context),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _pill(BuildContext context) {
    final tokens = context.garden;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.forest800.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(GardenRadius.capsule),
        boxShadow: tokens.shadowsFor(2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: GardenSpace.s12,
          vertical: GardenSpace.s4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GardenIcon(
              GardenIcons.waterDropRounded,
              size: GardenIcon.small,
              color: tokens.river,
            ),
            const SizedBox(width: GardenSpace.s4),
            Text(
              widget.label!,
              style: tokens
                  .labelStyle(color: tokens.cream)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Deterministic droplet/leaf burst: fixed angles, gravity arc,
/// fade-out. No randomness, so goldens are stable mid-animation.
class _BurstPainter extends CustomPainter {
  const _BurstPainter({
    required this.progress,
    required this.droplet,
    required this.leaf,
    required this.spark,
  });

  final double progress;
  final Color droplet;
  final Color leaf;
  final Color spark;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = Offset(size.width / 2, size.height * 0.42);
    final radius = math.min(size.width, size.height) * 0.46;
    final fade = (1 - progress).clamp(0.0, 1.0);
    const count = 14;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 + 0.35;
      final dist = radius * Curves.easeOutCubic.transform(progress);
      final gravity = 26 * progress * progress;
      final pos =
          center +
          Offset(math.cos(angle) * dist, math.sin(angle) * dist + gravity);
      final paint = Paint()
        ..color =
            (i % 3 == 0
                    ? leaf
                    : i % 3 == 1
                    ? droplet
                    : spark)
                .withValues(alpha: fade);
      if (i % 3 == 0) {
        // Leaf: small rotated ellipse.
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(angle + progress * 1.6);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 11, height: 6),
          paint,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(pos, i % 3 == 1 ? 3.4 : 2.4, paint);
      }
    }
    // Expanding soft ring.
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = leaf.withValues(alpha: fade * 0.55);
    canvas.drawCircle(center, radius * progress, ringPaint);
  }

  @override
  bool shouldRepaint(_BurstPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      droplet != oldDelegate.droplet ||
      leaf != oldDelegate.leaf ||
      spark != oldDelegate.spark;
}
