import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';
import 'lipsync.dart';
import 'theme.dart';

/// A living speaking portrait, Muse-avatar style in our own 2D art:
/// illustrated bust + a separately animated mouth layer driven by the
/// Persian viseme timeline, breathing, subtle head sway and jaw motion.
/// Idle / speaking states are clear; the mouth closes cleanly at pauses
/// and at the end of every line.
class SpeakingPortrait extends StatefulWidget {
  final Speaker speaker;
  final double size;

  /// Line being spoken; changing it (with a new [playToken]) restarts the
  /// lip-sync clock.
  final String? line;
  final int playToken;

  /// When false the portrait idles with a gentle closed smile.
  final bool speaking;

  /// External sync: TTS word-boundary character index. When this changes,
  /// the mouth clock seeks to that character so mouth and voice align.
  final ValueNotifier<int>? syncChar;

  /// Reports the character currently being spoken (typewriter sync).
  final void Function(int charIndex)? onChar;

  /// Called when the line's timeline finishes.
  final VoidCallback? onDone;

  /// Hero mode: no medallion frame/background — the character stands
  /// directly in the scene (story scenes v3).
  final bool framed;

  const SpeakingPortrait({
    super.key,
    required this.speaker,
    this.size = 120,
    this.line,
    this.playToken = 0,
    this.speaking = false,
    this.syncChar,
    this.onChar,
    this.onDone,
    this.framed = true,
  });

  @override
  State<SpeakingPortrait> createState() => _SpeakingPortraitState();
}

class _SpeakingPortraitState extends State<SpeakingPortrait>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  AnimationController? _talk;
  VisemeTimeline? _timeline;
  Timer? _blinkTimer;
  bool _blinking = false;
  int _lastChar = -1;

  @override
  void initState() {
    super.initState();
    _scheduleBlink();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();
    widget.syncChar?.addListener(_onSync);
    _startLine();
  }

  @override
  void didUpdateWidget(SpeakingPortrait old) {
    super.didUpdateWidget(old);
    if (old.syncChar != widget.syncChar) {
      old.syncChar?.removeListener(_onSync);
      widget.syncChar?.addListener(_onSync);
    }
    if (old.line != widget.line ||
        old.playToken != widget.playToken ||
        (widget.speaking && !old.speaking)) {
      _startLine();
    }
    if (!widget.speaking && old.speaking) {
      _talk?.stop();
    }
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    // Natural blink cadence: every 2.6-4.4s, eyes closed ~130ms.
    final wait = 2600 + math.Random().nextInt(1800);
    _blinkTimer = Timer(Duration(milliseconds: wait), () {
      if (!mounted) return;
      setState(() => _blinking = true);
      _blinkTimer = Timer(const Duration(milliseconds: 130), () {
        if (!mounted) return;
        setState(() => _blinking = false);
        _scheduleBlink();
      });
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    widget.syncChar?.removeListener(_onSync);
    _idle.dispose();
    _talk?.dispose();
    super.dispose();
  }

  void _startLine() {
    _talk?.dispose();
    _talk = null;
    _timeline = null;
    _lastChar = -1;
    final line = widget.line;
    if (!widget.speaking || line == null || line.isEmpty) return;
    final timeline = buildVisemeTimeline(line);
    _timeline = timeline;
    final talk = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: timeline.totalMs.round()),
    );
    _talk = talk;
    talk.addListener(() {
      final ms = talk.value * timeline.totalMs;
      final ch = timeline.charAt(ms);
      if (ch != _lastChar) {
        _lastChar = ch;
        widget.onChar?.call(ch);
      }
    });
    talk.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onChar?.call(line.length);
        widget.onDone?.call();
      }
    });
    talk.forward();
  }

  void _onSync() {
    final talk = _talk;
    final timeline = _timeline;
    final charIndex = widget.syncChar?.value;
    if (talk == null || timeline == null || charIndex == null) return;
    if (!talk.isAnimating) return;
    // Seek the mouth clock to the word the voice is actually speaking.
    final target = (timeline.timeAtChar(charIndex) / timeline.totalMs).clamp(
      0.0,
      1.0,
    );
    // Only correct meaningful drift, and never jump backwards jarringly.
    if ((target - talk.value).abs() > 0.04) {
      talk.value = target;
      talk.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final speaker = widget.speaker;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_idle, ?_talk]),
        builder: (context, _) {
          final phase = reduceMotion ? 0.25 : _idle.value;
          final breath = math.sin(phase * math.pi * 2);
          final timeline = _timeline;
          final MouthShape shape;
          if (reduceMotion || !widget.speaking || timeline == null) {
            shape = MouthShape.smile;
          } else {
            shape = timeline.shapeAt((_talk?.value ?? 0) * timeline.totalMs);
          }
          final speakingNow = widget.speaking && shape.open > 0.05;
          // Genuinely alive: breathing + head turns/tilts + gesture
          // bounce while speaking, synced to mouth opening.
          final scale = 1 + breath * 0.02;
          final tilt = reduceMotion
              ? 0.0
              : math.sin(phase * math.pi * 2 + 1.2) * 0.035 +
                    (speakingNow ? math.sin(phase * math.pi * 6) * 0.012 : 0.0);
          final bob = reduceMotion
              ? 0.0
              : -math.sin(phase * math.pi * 2).abs() * widget.size * 0.018 +
                    shape.open * widget.size * 0.02;
          final sway = reduceMotion
              ? 0.0
              : math.sin(phase * math.pi * 2 + 0.5) * widget.size * 0.014;
          final inner = Stack(
            fit: StackFit.expand,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 70),
                child: Image.asset(
                  // Hero mode: alpha bust standing in the scene, never
                  // a medallion/box. Framed mode keeps the portrait.
                  !widget.framed
                      ? speaker.bustAsset
                      : _blinking && speaker.blinkPortrait != null
                      ? speaker.blinkPortrait!
                      : speaker.portrait,
                  key: ValueKey(
                    '${widget.framed}-$_blinking-${speaker.bustAsset}',
                  ),
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                ),
              ),
              if (speaker.visemeImages != null)
                _VisemePatch(
                  speaker: speaker,
                  shape: shape,
                  size: widget.size,
                  // Bust crops frame the mouth lower than portraits.
                  anchorDyShift: widget.framed ? 0 : -0.01,
                  patchScale: widget.framed ? 1 : 0.34,
                )
              else
                CustomPaint(
                  painter: _MouthPainter(speaker: speaker, shape: shape),
                ),
            ],
          );
          final transformed = Transform.translate(
            offset: Offset(sway, bob),
            child: Transform.rotate(
              angle: tilt,
              child: Transform.scale(
                scale: scale * (widget.framed ? 1.06 : 1.0),
                child: inner,
              ),
            ),
          );
          if (!widget.framed) {
            return DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: SvColors.gold.withValues(
                      alpha: speakingNow ? 0.35 : 0.0,
                    ),
                    blurRadius: 42,
                    spreadRadius: -30,
                  ),
                ],
              ),
              child: transformed,
            );
          }
          return Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFFF6C453), SvColors.goldDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: SvColors.gold.withValues(
                    alpha: speakingNow ? 0.55 : 0.3,
                  ),
                  blurRadius: speakingNow ? 22 : 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(widget.size * 0.035),
            child: ClipOval(
              child: Container(
                color: const Color(0xFFFFF3DC),
                child: transformed,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The animated mouth layer: soft skin patch over the painted closed
/// mouth, then lips/interior/teeth/tongue drawn from the viseme shape.
class _MouthPainter extends CustomPainter {
  final Speaker speaker;
  final MouthShape shape;
  const _MouthPainter({required this.speaker, required this.shape});

  @override
  void paint(Canvas canvas, Size size) {
    // The portrait image is square and shown cover/topCenter in a square
    // medallion, scaled 1.06 by the idle transform; anchor fractions map
    // directly onto this canvas.
    final anchor = Offset(
      speaker.mouthAnchor.dx * size.width,
      speaker.mouthAnchor.dy * size.height,
    );
    final baseW = speaker.mouthWidth * size.width;
    final jawDrop = shape.open * baseW * 0.22;
    final center = anchor + Offset(0, jawDrop);

    // Soft skin patch hiding the painted closed mouth.
    final patchRect = Rect.fromCenter(
      center: center,
      width: baseW * 2.1,
      height: baseW * 1.5,
    );
    canvas.drawOval(
      patchRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            speaker.mouthSkin,
            speaker.mouthSkin.withValues(alpha: 0.85),
            speaker.mouthSkin.withValues(alpha: 0),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(patchRect),
    );

    final w = baseW * (0.72 + shape.width * 0.55 - shape.round * 0.38);
    final h = baseW * (0.10 + shape.open * 0.95);
    final lip = Paint()..isAntiAlias = true;

    if (shape.open < 0.06) {
      // Closed / gentle smile: one clean curved lip line.
      lip
        ..color = speaker.lipColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.6, baseW * 0.07)
        ..strokeCap = StrokeCap.round;
      final smileLift = shape.width * baseW * 0.10;
      final path = Path()
        ..moveTo(center.dx - w / 2, center.dy - smileLift * 0.4)
        ..quadraticBezierTo(
          center.dx,
          center.dy + smileLift,
          center.dx + w / 2,
          center.dy - smileLift * 0.4,
        );
      canvas.drawPath(path, lip);
      return;
    }

    // Mouth interior.
    final mouthRect = Rect.fromCenter(center: center, width: w, height: h);
    final interior = Path()
      ..moveTo(mouthRect.left, center.dy)
      ..quadraticBezierTo(
        center.dx,
        center.dy - h * 0.62,
        mouthRect.right,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx,
        center.dy + h * 0.78,
        mouthRect.left,
        center.dy,
      )
      ..close();
    canvas.save();
    canvas.clipPath(interior);
    canvas.drawRect(
      mouthRect.inflate(2),
      Paint()..color = const Color(0xFF6E2B26),
    );
    // Tongue.
    if (shape.open > 0.35) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + h * 0.52),
          width: w * 0.62,
          height: h * 0.62,
        ),
        Paint()..color = const Color(0xFFD96A5E),
      );
    }
    // Teeth along the top.
    if (shape.teeth > 0.25) {
      final teethH = h * 0.34 * shape.teeth;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            center.dx - w * 0.36,
            center.dy - h * 0.55,
            w * 0.72,
            teethH + h * 0.2,
          ),
          Radius.circular(baseW * 0.08),
        ),
        Paint()..color = const Color(0xFFFFFBF2),
      );
    }
    canvas.restore();

    // Lip outline.
    lip
      ..color = speaker.lipColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, baseW * 0.075)
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(interior, lip);
    // Upper-lip highlight.
    lip
      ..color = speaker.lipColor.withValues(alpha: 0.55)
      ..strokeWidth = math.max(1.2, baseW * 0.05);
    final hi = Path()
      ..moveTo(center.dx - w * 0.32, center.dy - h * 0.30)
      ..quadraticBezierTo(
        center.dx,
        center.dy - h * 0.52,
        center.dx + w * 0.32,
        center.dy - h * 0.30,
      );
    canvas.drawPath(hi, lip);
  }

  @override
  bool shouldRepaint(covariant _MouthPainter old) =>
      old.shape.open != shape.open ||
      old.shape.width != shape.width ||
      old.shape.round != shape.round ||
      old.shape.teeth != shape.teeth ||
      old.speaker != speaker;
}

/// Mouth layer from a character sheet's viseme crops: picks the
/// dominant viseme for the current interpolated shape and crossfades
/// between the sheet's own mouth drawings.
class _VisemePatch extends StatelessWidget {
  final Speaker speaker;
  final MouthShape shape;
  final double size;
  final double anchorDyShift;
  final double patchScale;
  const _VisemePatch({
    required this.speaker,
    required this.shape,
    required this.size,
    this.anchorDyShift = 0,
    this.patchScale = 1,
  });

  Viseme get _dominant {
    if (shape.round > 0.5) return Viseme.round;
    if (shape.open > 0.58) return Viseme.open;
    if (shape.teeth > 0.5 && shape.open < 0.5) return Viseme.teeth;
    if (shape.open < 0.14) return Viseme.closed;
    return Viseme.slight;
  }

  @override
  Widget build(BuildContext context) {
    final images = speaker.visemeImages!;
    final anchor = speaker.mouthAnchor;
    final patchW = size * speaker.visemePatchFraction * patchScale;
    return Positioned(
      left: anchor.dx * size - patchW / 2,
      // Jaw drop: the whole mouth region rides down as it opens.
      top:
          (anchor.dy + anchorDyShift) * size -
          patchW * 0.42 +
          shape.open * size * 0.014 * speaker.jawFactor,
      width: patchW,
      child: Transform.scale(
        scaleY: 1 + shape.open * 0.05 * speaker.jawFactor,
        alignment: Alignment.topCenter,
        // Instant viseme swap (frame-animation style): a crossfade
        // would wash the mouth out at low frame rates. Smoothness
        // comes from the jaw travel + shape timing, not opacity.
        child: AnimatedSwitcher(
          duration: Duration.zero,
          transitionBuilder: (child, animation) => child,
          child: Image.asset(
            images[_dominant]!,
            key: ValueKey(_dominant),
            width: patchW,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
