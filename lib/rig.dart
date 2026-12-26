import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Duolingo-method rig for the painted cast (owner standard
/// 2026-12-26): characters are built from rigged parts — body layer,
/// expression head layer, mouth viseme layer — animated procedurally
/// with squash-and-stretch, blinks, eye darts (head gaze shifts),
/// expression states and personality acting, instead of sliding a
/// single flat sprite. Walk cycles remain frame animation
/// (WalkSprite in alive.dart).
///
/// Registration: the head-expression crop overlays the body's head at
/// a per-character scale with a feathered lower edge (ShaderMask), so
/// expression changes never pop the body and the head can tilt, bob
/// and dart independently — the cartoon "alive" read.
enum RigState { idle, happy, sad, surprised, celebrate, thinking, laughing }

class RigConfig {
  final String dir; // assets/characters/<dir>
  final Map<RigState, String> heads;
  final Map<RigState, String> bodies;
  final String? blinkHead;
  final double headWidth; // fraction of total height
  final double headTop; // fraction of total height
  final double bodyHeight; // fraction of total height
  const RigConfig({
    required this.dir,
    required this.heads,
    required this.bodies,
    this.blinkHead,
    this.headWidth = 0.42,
    this.headTop = 0.0,
    this.bodyHeight = 0.90,
  });

  String head(RigState s) =>
      'assets/characters/$dir/${heads[s] ?? heads[RigState.idle]}';
  String body(RigState s) =>
      'assets/characters/$dir/${bodies[s] ?? bodies[RigState.idle]}';
  String mouth(String v) => 'assets/characters/$dir/mouth_$v.webp';
}

const rigRahi = RigConfig(
  dir: 'rahi',
  headWidth: 0.42,
  heads: {
    RigState.idle: 'head_smile.webp',
    RigState.happy: 'head_happy.webp',
    RigState.sad: 'head_think.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_joy.webp',
    RigState.thinking: 'head_think.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: {
    RigState.idle: 'wave.webp',
    RigState.happy: 'wave.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'jump.webp',
    RigState.thinking: 'three_quarter.webp',
    RigState.laughing: 'jump.webp',
  },
  blinkHead: 'head_laugh.webp',
);

const rigNaneh = RigConfig(
  dir: 'naneh',
  headWidth: 0.46,
  heads: {
    RigState.idle: 'head_smile.webp',
    RigState.happy: 'head_wink.webp',
    RigState.sad: 'head_scold.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_laugh.webp',
    RigState.thinking: 'head_story.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: {
    RigState.idle: 'wave.webp',
    RigState.happy: 'thumbs_up.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'wave.webp',
    RigState.thinking: 'three_quarter.webp',
    RigState.laughing: 'wave.webp',
  },
  blinkHead: 'head_laugh.webp',
);

const rigOsta = RigConfig(
  dir: 'osta',
  headWidth: 0.44,
  heads: {
    RigState.idle: 'head_smile.webp',
    RigState.happy: 'head_joy.webp',
    RigState.sad: 'head_angry.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_laugh.webp',
    RigState.thinking: 'head_think.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: {
    RigState.idle: 'front.webp',
    RigState.happy: 'three_quarter.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'three_quarter.webp',
    RigState.thinking: 'three_quarter.webp',
    RigState.laughing: 'three_quarter.webp',
  },
  blinkHead: 'head_laugh.webp',
);

const rigNarrator = RigConfig(
  dir: 'narrator',
  headWidth: 0.39,
  heads: {
    RigState.idle: 'head_gentle.webp',
    RigState.happy: 'head_smile.webp',
    RigState.sad: 'head_think.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_laugh.webp',
    RigState.thinking: 'head_think.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: {
    RigState.idle: 'front.webp',
    RigState.happy: 'front.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'front.webp',
    RigState.thinking: 'front.webp',
    RigState.laughing: 'front.webp',
  },
  blinkHead: 'head_laugh.webp',
);

/// Generic host rig from a character directory (host_tehran, ...).
RigConfig rigHost(String dir) => RigConfig(
  dir: dir,
  headWidth: 0.43,
  heads: const {
    RigState.idle: 'head_smile.webp',
    RigState.happy: 'head_joy.webp',
    RigState.sad: 'head_smile.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_laugh.webp',
    RigState.thinking: 'head_smile.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: const {
    RigState.idle: 'front.webp',
    RigState.happy: 'three_quarter.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'three_quarter.webp',
    RigState.thinking: 'three_quarter.webp',
    RigState.laughing: 'three_quarter.webp',
  },
  blinkHead: 'head_laugh.webp',
);

class RiggedCharacter extends StatefulWidget {
  final RigConfig config;
  final RigState state;
  final double height;
  final bool talking;
  final double phase;
  const RiggedCharacter({
    super.key,
    required this.config,
    this.state = RigState.idle,
    required this.height,
    this.talking = false,
    this.phase = 0,
  });

  @override
  State<RiggedCharacter> createState() => _RiggedCharacterState();
}

class _RiggedCharacterState extends State<RiggedCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _blinkTimer;
  Timer? _dartTimer;
  bool _blinking = false;
  double _gaze = 0; // -1..1 eye-dart target
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _scheduleBlink();
    _scheduleDart();
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(
      Duration(milliseconds: 2400 + _rng.nextInt(2200)),
      () {
        if (!mounted) return;
        setState(() => _blinking = true);
        _blinkTimer = Timer(const Duration(milliseconds: 130), () {
          if (!mounted) return;
          setState(() => _blinking = false);
          _scheduleBlink();
        });
      },
    );
  }

  void _scheduleDart() {
    _dartTimer?.cancel();
    _dartTimer = Timer(Duration(milliseconds: 1400 + _rng.nextInt(1800)), () {
      if (!mounted) return;
      setState(() => _gaze = (_rng.nextInt(3) - 1).toDouble());
      _scheduleDart();
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _dartTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final h = widget.height;
    final w = h * 0.66;
    final cfg = widget.config;
    final state = widget.state;
    final celebrate =
        state == RigState.celebrate || state == RigState.laughing;
    final sad = state == RigState.sad;
    return RepaintBoundary(
      child: SizedBox(
        width: w,
        height: h,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = reduceMotion ? 0.2 : (_c.value + widget.phase) % 1.0;
            final ph = t * math.pi * 2;
            // Body: breathing squash + celebration hop with
            // anticipation (squash before the jump, stretch at apex).
            final hopAmp = celebrate ? 0.085 : (sad ? 0.008 : 0.028);
            final hop = -math.sin(ph * (celebrate ? 2 : 1)).abs() * h * hopAmp;
            final squash =
                1 + math.sin(ph * 2 + 0.9) * (celebrate ? 0.045 : 0.028);
            final bodyTilt = math.sin(ph + 0.6) * (sad ? 0.015 : 0.032);
            // Head: independent tilt/bob, gaze dart, talk bounce.
            final headTilt =
                math.sin(ph * 0.5 + 1.1) * 0.055 +
                (widget.talking ? math.sin(ph * 5) * 0.02 : 0);
            final headBob =
                math.sin(ph * 2 + 0.4) * h * 0.008 +
                (widget.talking ? -math.sin(ph * 5).abs() * h * 0.012 : 0) +
                (sad ? h * 0.018 : 0);
            final gazeX = _gaze * h * 0.016;
            final headAsset =
                (_blinking &&
                    cfg.blinkHead != null &&
                    (state == RigState.idle || state == RigState.happy))
                ? 'assets/characters/${cfg.dir}/${cfg.blinkHead}'
                : cfg.head(state);
            // Mouth viseme cycle while talking (frame swaps).
            final mouth = widget.talking && !reduceMotion
                ? const ['open', 'slight', 'teeth', 'round', 'slight'][(t *
                              24)
                          .floor() %
                      5]
                : null;
            final headW = h * cfg.headWidth;
            return Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                // Contact shadow, reacts to hop height.
                Positioned(
                  bottom: 1,
                  child: Container(
                    width: w * (0.78 + hop / h * 1.4),
                    height: h * 0.05,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF402A12).withValues(alpha: 0.30),
                          const Color(0xFF402A12).withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                // Body layer.
                Positioned(
                  bottom: 0,
                  child: Transform.translate(
                    offset: Offset(0, hop),
                    child: Transform.rotate(
                      angle: bodyTilt,
                      alignment: Alignment.bottomCenter,
                      child: Transform.scale(
                        scaleX: 2 - squash,
                        scaleY: squash,
                        alignment: Alignment.bottomCenter,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 160),
                          child: Image.asset(
                            cfg.body(state),
                            key: ValueKey(cfg.body(state)),
                            height: h * cfg.bodyHeight,
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Head/expression layer, feathered into the body.
                Positioned(
                  top: h * cfg.headTop + headBob + hop * 0.92,
                  child: Transform.translate(
                    offset: Offset(gazeX, 0),
                    child: Transform.rotate(
                      angle: headTilt,
                      alignment: Alignment.bottomCenter,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        clipBehavior: Clip.none,
                        children: [
                          ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (rect) =>
                                const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white,
                                    Colors.white,
                                    Colors.transparent,
                                  ],
                                  stops: [0, 0.72, 0.98],
                                ).createShader(rect),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 140),
                              child: Image.asset(
                                headAsset,
                                key: ValueKey(headAsset),
                                width: headW,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          if (mouth != null)
                            Positioned(
                              top: headW * 0.98,
                              child: Image.asset(
                                cfg.mouth(mouth),
                                key: ValueKey(mouth),
                                width: headW * 0.34,
                                fit: BoxFit.contain,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
