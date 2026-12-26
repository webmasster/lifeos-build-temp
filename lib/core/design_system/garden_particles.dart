import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/garden_effects.dart';
import '../theme/garden_tokens.dart';
import 'garden_internal.dart';

/// Ambient pollen (light) / fireflies (dark) drifting over the
/// living background (DESIGN_SYSTEM.md 6).
///
/// Hard caps and switches, all enforced here so callers cannot
/// accidentally ship an expensive layer:
/// * at most [maxParticles] dots, however large [count] is;
/// * renders nothing when `GardenEffects.particlesEnabled` is false
///   (user switch, performance mode or reduce motion) or when the
///   platform asks to disable animations;
/// * one [CustomPaint] inside a [RepaintBoundary], pointer-transparent.
///
/// Place it in a [Stack] above the background and below content; it
/// expands to fill its parent.
class GardenParticles extends StatefulWidget {
  const GardenParticles({super.key, this.count = 16, this.color});

  /// Requested particle count; clamped to [maxParticles].
  final int count;

  /// Dot colour; defaults to amber (pollen/firefly glow in both
  /// modes). Alpha is modulated per particle.
  final Color? color;

  /// Absolute cap from the design budget for ambient particles.
  static const int maxParticles = 24;

  @override
  State<GardenParticles> createState() => _GardenParticlesState();
}

class _GardenParticlesState extends State<GardenParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    // One slow ambient loop. Duration is intrinsic to the effect
    // (a full drift cycle), not a UI transition token.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    );
    final random = math.Random(7);
    _particles = List.generate(
      GardenParticles.maxParticles,
      (_) => _Particle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        radius: 1.2 + random.nextDouble() * 2.0,
        phase: random.nextDouble() * math.pi * 2,
        drift: 0.5 + random.nextDouble(),
        alpha: 0.25 + random.nextDouble() * 0.5,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(GardenParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  bool get _enabled =>
      GardenEffects.of(context).particlesEnabled && gardenAnimationsOn(context);

  void _syncTicker() {
    if (_enabled) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_enabled) return const SizedBox.shrink();
    final tokens = context.garden;
    final count = widget.count.clamp(0, GardenParticles.maxParticles);
    if (count == 0) return const SizedBox.shrink();

    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _ParticlesPainter(
              particles: _particles.take(count).toList(),
              time: _controller.value,
              color: widget.color ?? tokens.amber,
              glow: tokens.isDark,
            ),
          ),
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.drift,
    required this.alpha,
  });

  /// Fractional position in the paint box.
  final double x;
  final double y;

  /// Intrinsic dot radius in logical pixels (1.2–3.2).
  final double radius;
  final double phase;
  final double drift;
  final double alpha;
}

class _ParticlesPainter extends CustomPainter {
  const _ParticlesPainter({
    required this.particles,
    required this.time,
    required this.color,
    required this.glow,
  });

  final List<_Particle> particles;

  /// Loop position 0..1.
  final double time;
  final Color color;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time * math.pi * 2;
    for (final particle in particles) {
      final dx = math.sin(t * particle.drift + particle.phase) * 14;
      final dy = math.cos(t * particle.drift * 0.8 + particle.phase) * 10;
      // Gentle vertical rise that wraps around the box.
      final rise = (particle.y - time * 0.05 * particle.drift) % 1.0;
      final center = Offset(
        particle.x * size.width + dx,
        rise * size.height + dy,
      );
      final twinkle =
          0.65 + 0.35 * math.sin(t * 2 * particle.drift + particle.phase);
      final alpha = (particle.alpha * twinkle).clamp(0.0, 1.0);
      if (glow) {
        canvas.drawCircle(
          center,
          particle.radius * 3,
          Paint()
            ..color = color.withValues(alpha: alpha * 0.18)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }
      canvas.drawCircle(
        center,
        particle.radius,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.color != color ||
      oldDelegate.particles.length != particles.length;
}
