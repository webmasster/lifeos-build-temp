import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/garden_tokens.dart';
import 'garden_internal.dart';
import 'garden_mood.dart';
import 'garden_icons.dart';

/// Shared press feedback for every tappable garden component
/// (competitor round, workstream 5 — micro-interaction pass).
///
/// One law everywhere — glass cards, chips, dock tabs, segmented
/// pills, mood discs, tiles: while pressed, the surface scales to
/// 98% with a spring-like curve (v3: gel compress + settle,
/// interruptible — reversing mid-press retargets from the
/// current scale); the scale is decorative only, so under
/// reduce-motion **or performance mode** it collapses to no
/// scale at all and the InkWell ripple/focus wash (owned by the
/// caller's Material) remains the feedback. Wrap the visual
/// child; the caller keeps its own InkWell/GestureDetector and
/// semantics.
class GardenPressable extends StatefulWidget {
  const GardenPressable({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.98,
  });

  final Widget child;

  /// Disabled surfaces never scale.
  final bool enabled;

  /// The one press scale of the design system (DESIGN_SYSTEM 7).
  final double pressedScale;

  @override
  State<GardenPressable> createState() => _GardenPressableState();
}

class _GardenPressableState extends State<GardenPressable> {
  bool _pressed = false;

  void _set(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final animate = gardenAnimationsOn(context);
    // Listener (not GestureDetector) so the caller's InkWell keeps
    // sole ownership of tap/ripple/semantics; we only observe.
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed && animate ? widget.pressedScale : 1,
        duration: gardenMotion(context, GardenMotion.press),
        curve: GardenMotion.springPress,
        child: widget.child,
      ),
    );
  }
}

/// The one success mark: an outlined ring that fills with primary,
/// springs a check in, and sprouts a small leaf on completion.
/// Task tiles and habit check-ins share this exact animation so
/// "done" feels identical everywhere; under reduce-motion or
/// performance mode [gardenMotion] collapses it to an instant
/// state change (the filled ring + check still read clearly).
class GardenSuccessMark extends StatelessWidget {
  const GardenSuccessMark({super.key, required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final duration = gardenMotion(context, tokens.motionBase);
    final circleSize = tokens.spacingXxl + tokens.spacingXs;

    return SizedBox(
      width: kGardenMinTouchTarget,
      height: kGardenMinTouchTarget,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: duration,
            curve: tokens.motionCurve,
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: completed ? tokens.primary : Colors.transparent,
              border: Border.all(
                color: completed ? tokens.primary : tokens.outline,
                width: kGardenIconStroke,
              ),
            ),
            child: AnimatedScale(
              scale: completed ? 1 : 0,
              duration: duration,
              curve: tokens.springCurve,
              child: GardenIcon(
                GardenIcons.checkRounded,
                size: tokens.spacingLg,
                color: tokens.onPrimary,
              ),
            ),
          ),
          // Leaf growth: a tiny leaf springs from the top of the
          // ring on completion (instant under reduce motion).
          Positioned(
            top: -tokens.spacingSm,
            child: AnimatedScale(
              scale: completed ? 1 : 0,
              duration: duration,
              curve: tokens.springCurve,
              alignment: Alignment.bottomCenter,
              child: GardenMoodIcon(
                mood: GardenMood.leaf,
                size: tokens.spacingLg,
                color: tokens.successText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Success haptic, paired with [GardenSuccessMark] so completion
/// feels the same on tiles and check-ins.
void gardenSuccessHaptic() => HapticFeedback.lightImpact();
