import 'dart:async';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';

/// v5 nav lens engine — pure logic + the spring-driven lens
/// controller (RESEARCH-NAV-ANIMATION.md §3, §5-1; V5-PROPOSAL.md
/// §4-2).
///
/// The lens is driven by TWO edge springs, not one position tween:
/// the leading edge springs to its target immediately and the
/// trailing edge follows 60ms later on multi-tab jumps — that
/// stagger is what makes the lens stretch like water instead of
/// sliding like a block (Vitrine's 90ms scaled from its 520ms band
/// to our 280ms band). Both edges are [SpringSimulation]s, so a
/// mid-slide tap is interruptible: the springs start from the
/// current position and carry the current velocity, never restart
/// from zero.
///
/// The squash (scale 1.22 / 0.9 @35%) rides the same slide on a
/// separate duration controller — springs have no keyframes, so the
/// squash is a [TweenSequence] timed to the slide duration.
///
/// The lens itself is a plain [DecoratedBox] (no blur) — the
/// desktop sidebar in app_shell.dart springs its four edges with
/// [springTo]; blur belongs to the dock/mini-player only, once.
///
/// Pure geometry ([NavLensGeometry]) is static and unit-testable
/// without widgets; [NavLensController] needs a [TickerProvider]
/// for its three controllers.
/// v3 dock-lens spring (LIQUID-GLASS-RESEARCH.md D-07): mass 1,
/// stiffness 260, damping 26 (≈0.81 damping ratio — a slight
/// overshoot, interruptible from current position/velocity).
/// Overshoot lives only here and in celebration; everyday
/// functional motion never bounces.
const navSpring = SpringDescription(mass: 1.0, stiffness: 260, damping: 26);

/// Drives [controller] to [target] with the one nav spring,
/// carrying the controller's current velocity so an interrupted
/// slide keeps its momentum instead of jumping.
void springTo(AnimationController controller, double target) {
  controller.animateWith(
    SpringSimulation(navSpring, controller.value, target, controller.velocity),
  );
}

/// Pure geometry for the sliding lens inside a capsule of
/// [capsuleWidth] logical pixels with [padding] on each side and
/// [count] tabs. All positions are PHYSICAL x inside the capsule
/// (0 = the capsule's left edge in the current direction); [rtl]
/// mirrors the tab order (index 0 is rightmost in RTL).
abstract final class NavLensGeometry {
  /// Width of one tab column (the lens spans exactly one column —
  /// Loam's lens slides `translateX(i·100%)`, i.e. one lens-width
  /// per tab).
  static double columnWidth(double capsuleWidth, double padding, int count) =>
      (capsuleWidth - padding * 2) / count;

  /// Physical center x of tab [index] inside the capsule.
  static double centerForIndex(
    int index,
    double capsuleWidth,
    double padding,
    int count,
    bool rtl,
  ) {
    final col = columnWidth(capsuleWidth, padding, count);
    if (rtl) {
      return capsuleWidth - padding - (index + 0.5) * col;
    }
    return padding + (index + 0.5) * col;
  }

  /// Physical left edge of the lens when tab [index] is active.
  static double leftForIndex(
    int index,
    double capsuleWidth,
    double padding,
    int count,
    bool rtl,
  ) =>
      centerForIndex(index, capsuleWidth, padding, count, rtl) -
      columnWidth(capsuleWidth, padding, count) / 2;

  /// Slide duration scales with distance — a 1-tab hop must never
  /// take as long as a 4-tab jump (the "mechanical" failure in
  /// §5-3). Band 250–300ms, nominal 280ms.
  static Duration slideDurationForDistance(int distance) {
    if (distance <= 1) return const Duration(milliseconds: 250);
    if (distance == 2) return const Duration(milliseconds: 275);
    return const Duration(milliseconds: 300);
  }

  /// Directional stretch only on multi-tab jumps — a 1-tab hop
  /// has no room to stretch.
  static bool needsStretch(int distance) => distance >= 2;
}

/// The spring-driven lens: two edge values ([left], [right]) plus
/// the squash scale. The caller positions a [DecoratedBox] at
/// `[left, right]` and scales it by [squashX]/[squashY] around its
/// center.
///
/// Call [setInitial] once after the first layout (no animation),
/// then [jumpTo] on every group change and [replaySquash] on a
/// re-press of the active tab. [reducedMotion] jumps instantly
/// with no squash (Reduce Motion = 1ms jump, §3-2).
class NavLensController {
  NavLensController({required TickerProvider vsync})
    : _left = AnimationController.unbounded(vsync: vsync),
      _right = AnimationController.unbounded(vsync: vsync),
      _squash = AnimationController(vsync: vsync) {
    _squashX = _squash.drive(
      TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween<double>(begin: 1.0, end: 1.22),
          weight: 35,
        ),
        TweenSequenceItem(
          tween: Tween<double>(begin: 1.22, end: 1.0),
          weight: 65,
        ),
      ]),
    );
  }

  final AnimationController _left;
  final AnimationController _right;
  final AnimationController _squash;
  late final Animation<double> _squashX;

  Timer? _trailingTimer;
  int _jumpId = 0;
  bool _disposed = false;

  /// Rebuild trigger: fires on every edge or squash tick.
  Listenable get listenable => Listenable.merge([_left, _right, _squash]);

  double get left => _left.value;
  double get right => _right.value;

  /// Horizontal squash (1.0 → 1.22 @35% → 1.0 over the slide).
  Animation<double> get squashX => _squashX;

  /// Vertical squash, derived so 1.22 x-pairs with 0.9 y
  /// (the (1.22−1) : (1−0.9) ratio is 0.22 : 0.10).
  double get squashY => 1.0 - (_squashX.value - 1.0) * (0.1 / 0.22);

  bool get isSquashing => _squash.isAnimating;

  /// True while any edge spring or the squash is still running —
  /// used by the dock to avoid snapping the lens mid-slide (e.g.
  /// on a resize, only snap while at rest).
  bool get isAnimating =>
      _left.isAnimating || _right.isAnimating || _squash.isAnimating;

  /// First layout: place the lens with no animation.
  void setInitial(double left, double right) {
    _trailingTimer?.cancel();
    _jumpId++;
    _left.value = left;
    _right.value = right;
  }

  /// Slides the lens to `[targetLeft, targetRight]`.
  ///
  /// [stretch] (multi-tab jumps only): the leading edge springs
  /// now, the trailing edge 60ms later, so the lens stretches
  /// toward its destination. [reducedMotion]: jump instantly, no
  /// squash. The squash always replays on a real slide.
  void jumpTo(
    double targetLeft,
    double targetRight, {
    required bool stretch,
    required bool reducedMotion,
    required Duration duration,
  }) {
    _trailingTimer?.cancel();
    _jumpId++;
    final id = _jumpId;
    if (reducedMotion || _disposed) {
      _left.value = targetLeft;
      _right.value = targetRight;
      return;
    }
    _squash.duration = duration;
    _squash.forward(from: 0);
    // Leading edge = the edge toward the target. Physical x grows
    // to the right, so a rightward jump leads with the right edge.
    final movingRight = targetLeft >= _left.value;
    final AnimationController leading = movingRight ? _right : _left;
    final AnimationController trailing = movingRight ? _left : _right;
    final double leadingTarget = movingRight ? targetRight : targetLeft;
    final double trailingTarget = movingRight ? targetLeft : targetRight;
    springTo(leading, leadingTarget);
    if (stretch) {
      _trailingTimer = Timer(const Duration(milliseconds: 60), () {
        // A newer jump supersedes this one — never apply a stale
        // trailing target after the lens was retargeted.
        if (_disposed || id != _jumpId) return;
        springTo(trailing, trailingTarget);
      });
    } else {
      springTo(trailing, trailingTarget);
    }
  }

  /// Re-press of the active tab: no move, no haptic — just the
  /// squash again, so the tap still answers ("I'm here").
  void replaySquash({required Duration duration}) {
    if (_disposed) return;
    _squash.duration = duration;
    _squash.forward(from: 0);
  }

  void dispose() {
    _disposed = true;
    _trailingTimer?.cancel();
    _left.dispose();
    _right.dispose();
    _squash.dispose();
  }
}
