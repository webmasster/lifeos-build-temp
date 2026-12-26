import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'garden_icons.dart';
import 'garden_internal.dart';

/// Animated icons, v6 «Iconly style» (owner video reference
/// 2026-12-13: outline glyphs morph with a soft, smooth, fluid
/// squash — home compresses and settles, the moon shrinks and
/// regrows, the face's spark orbits, the calendar flips).
///
/// Our approximation with own geometry: outline <-> filled
/// crossfade, a gentle spring scale with differential squash
/// (scaleX up while scaleY dips, then settle), subtle rotation
/// per moment, and true stroke-draw where the glyph is a trace
/// (check). Every animation is interruptible — flipping state
/// mid-flight retargets from the current frame — and collapses
/// to an instant state change under reduce-motion / performance
/// mode via [gardenAnimationsOn].
///
/// Moments are the page-facing API: dock tab switch, watering a
/// plant, completing a check, picking a mood, starting focus,
/// toggling theme, a badge arriving. Page workers pass a
/// [GardenIconMoment] and flip [AnimatedGardenIcon.active] or
/// bump [AnimatedGardenIcon.trigger]; they never build their own
/// icon animation.
enum GardenIconMoment {
  /// Dock tab becomes active: filled morph + fluid squash.
  dock,

  /// Watering: droplet tilts as if pouring, then settles.
  watering,

  /// Completion: the check traces itself (stroke-draw).
  check,

  /// Mood pick: happy bounce with a lift.
  mood,

  /// Focus start: slow breathing pulse, one cycle.
  focus,

  /// Theme toggle: sun/moon swings through a quarter turn feel.
  theme,

  /// Bell / badge arrival: short decaying swing.
  badge,

  /// Plain filled morph, no extra gesture.
  morph,
}

/// Timing law for animated icons: 280-420ms, spring curves,
/// never linear. One place so every moment feels related.
abstract final class GardenIconMotion {
  static const Duration dock = Duration(milliseconds: 340);
  static const Duration watering = Duration(milliseconds: 420);
  static const Duration check = Duration(milliseconds: 380);
  static const Duration mood = Duration(milliseconds: 360);
  static const Duration focus = Duration(milliseconds: 420);
  static const Duration theme = Duration(milliseconds: 360);
  static const Duration badge = Duration(milliseconds: 280);
  static const Duration morph = Duration(milliseconds: 320);

  /// Gentle overshoot spring (settle, never wobble twice).
  static const Curve spring = Cubic(0.34, 1.35, 0.64, 1);

  /// Fluid ease for the crossfade half of the morph.
  static const Curve fluid = Cubic(0.32, 0.72, 0, 1);

  static Duration durationFor(GardenIconMoment moment) => switch (moment) {
    GardenIconMoment.dock => dock,
    GardenIconMoment.watering => watering,
    GardenIconMoment.check => check,
    GardenIconMoment.mood => mood,
    GardenIconMoment.focus => focus,
    GardenIconMoment.theme => theme,
    GardenIconMoment.badge => badge,
    GardenIconMoment.morph => morph,
  };
}

/// An icon that morphs between its outline and filled pair with
/// a soft spring gesture.
///
/// * [active] selects filled ([filledIcon] ?? [icon]) vs outline
///   and replays the gesture on every flip.
/// * [trigger] replays the gesture without a state change
///   (watering tap, badge arrival): pass any value that changes.
/// * [moment] picks the gesture; [color] is the resting colour,
///   [activeColor] (defaults to [color]) the active colour —
///   colours crossfade with the morph.
/// * Reduce-motion: the end state renders immediately.
class AnimatedGardenIcon extends StatefulWidget {
  const AnimatedGardenIcon({
    super.key,
    required this.icon,
    this.filledIcon,
    this.active = false,
    this.moment = GardenIconMoment.morph,
    this.size = GardenIcon.large,
    this.color,
    this.activeColor,
    this.semanticLabel,
    this.trigger,
  });

  final GardenIconData icon;
  final GardenIconData? filledIcon;
  final bool active;
  final GardenIconMoment moment;
  final double size;
  final Color? color;
  final Color? activeColor;
  final String? semanticLabel;

  /// Change this value to replay the gesture in place.
  final Object? trigger;

  @override
  State<AnimatedGardenIcon> createState() => _AnimatedGardenIconState();
}

class _AnimatedGardenIconState extends State<AnimatedGardenIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GardenIconMotion.durationFor(widget.moment),
    value: 1,
  );

  @override
  void didUpdateWidget(AnimatedGardenIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = GardenIconMotion.durationFor(widget.moment);
    final replay =
        oldWidget.active != widget.active ||
        oldWidget.trigger != widget.trigger ||
        oldWidget.icon != widget.icon;
    if (!replay) return;
    if (gardenAnimationsOn(context)) {
      // Interruptible: restart from the visible frame's energy —
      // a mid-flight flip keeps its speed instead of snapping.
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = gardenAnimationsOn(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = animate ? _controller.value : 1.0;
        final eased = GardenIconMotion.fluid.transform(t);
        // Filled share of the morph. At rest (t=1) this is exactly
        // active ? 1 : 0; mid-flight it crossfades.
        final filledShare = widget.active ? eased : 1 - eased;
        final wave = math.sin(math.pi * t); // 0 -> 1 -> 0 gesture envelope
        final (scaleX, scaleY, rotation, lift) = _gesture(t, wave);
        final resting = widget.color;
        final activeColor = widget.activeColor ?? resting;
        final color = (resting != null && activeColor != null)
            ? Color.lerp(resting, activeColor, filledShare)
            : (widget.active ? activeColor : resting);

        final outline = GardenIcon(
          widget.icon,
          size: widget.size,
          color: color,
          // Check moment traces the outline instead of fading it.
          drawProgress: widget.moment == GardenIconMoment.check
              ? GardenIconMotion.spring.transform(t).clamp(0.0, 1.0)
              : 1,
        );
        final filled = GardenIcon(
          widget.filledIcon ?? widget.icon,
          size: widget.size,
          color: color,
        );

        Widget glyph;
        if (widget.moment == GardenIconMoment.check ||
            widget.filledIcon == null) {
          glyph = widget.active || widget.moment == GardenIconMoment.check
              ? (widget.moment == GardenIconMoment.check ? outline : filled)
              : outline;
          // A trigger-only replay with no filled pair still gets
          // the gesture transform below.
          if (widget.filledIcon != null &&
              widget.moment != GardenIconMoment.check) {
            glyph = _crossfade(outline, filled, filledShare);
          }
        } else {
          glyph = _crossfade(outline, filled, filledShare);
        }

        return Transform.translate(
          offset: Offset(0, lift),
          child: Transform.rotate(
            angle: rotation,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(scaleX, scaleY, 1),
              child: Semantics(
                label: widget.semanticLabel,
                child: widget.semanticLabel == null
                    ? ExcludeSemantics(child: glyph)
                    : glyph,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _crossfade(Widget outline, Widget filled, double filledShare) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(opacity: (1 - filledShare).clamp(0.0, 1.0), child: outline),
        Opacity(opacity: filledShare.clamp(0.0, 1.0), child: filled),
      ],
    );
  }

  /// Per-moment gesture: (scaleX, scaleY, rotationRad, liftPx).
  /// All envelopes return to identity at t=1 — the resting glyph
  /// is never distorted.
  (double, double, double, double) _gesture(double t, double wave) {
    return switch (widget.moment) {
      // Fluid squash like the reference video: widen + compress,
      // then spring back. Slight overscale so it feels alive.
      GardenIconMoment.dock => (
        1 + 0.10 * wave,
        1 - 0.06 * wave + 0.04 * math.sin(math.pi * t * 0.5) * (1 - t),
        0.0,
        -1.5 * wave,
      ),
      GardenIconMoment.watering => (
        1 + 0.05 * wave,
        1 + 0.05 * wave,
        -0.16 * wave,
        0.0,
      ),
      GardenIconMoment.check => (1 + 0.08 * wave, 1 + 0.08 * wave, 0.0, 0.0),
      GardenIconMoment.mood => (
        1 + 0.06 * wave,
        1 + 0.10 * wave,
        0.05 * math.sin(2 * math.pi * t) * (1 - t),
        -3 * wave,
      ),
      GardenIconMoment.focus => (1 + 0.12 * wave, 1 + 0.12 * wave, 0.0, 0.0),
      GardenIconMoment.theme => (
        1 + 0.06 * wave,
        1 + 0.06 * wave,
        0.28 * wave,
        0.0,
      ),
      // Decaying swing, bell-like.
      GardenIconMoment.badge => (
        1 + 0.08 * wave,
        1 + 0.08 * wave,
        0.18 * math.sin(2 * math.pi * t) * (1 - t),
        0.0,
      ),
      GardenIconMoment.morph => (1 + 0.08 * wave, 1 + 0.08 * wave, 0.0, 0.0),
    };
  }
}

/// Count badge that pops when its count changes (dock badges,
/// thirsty-plant count). First mount does not pop; a change
/// springs 0.6 -> 1.08 -> 1 over [GardenIconMotion.badge].
/// Reduce-motion renders the badge statically. The badge visual
/// itself is the caller's [child] (dock owns its pill); this
/// wrapper owns only the pop.
class GardenBadgePop extends StatefulWidget {
  const GardenBadgePop({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  State<GardenBadgePop> createState() => _GardenBadgePopState();
}

class _GardenBadgePopState extends State<GardenBadgePop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GardenIconMotion.badge,
    value: 1,
  );

  @override
  void didUpdateWidget(GardenBadgePop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count == widget.count) return;
    if (gardenAnimationsOn(context)) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animate = gardenAnimationsOn(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = animate ? _controller.value : 1.0;
        final scale = 0.6 + 0.4 * GardenIconMotion.spring.transform(t);
        return Transform.scale(scale: scale, child: child);
      },
      child: widget.child,
    );
  }
}
