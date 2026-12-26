import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';
import 'lipsync.dart';
import 'theme.dart';
import 'toon.dart';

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
  int _lastChar = -1;

  @override
  void initState() {
    super.initState();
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

  @override
  void dispose() {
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
          // v7: full-body rig-native speaker; the viseme timeline
          // drives the toon mouth directly (no pasted mouth patch).
          final design = switch (speaker) {
            Speaker.narrator => toonNarrator,
            Speaker.rahi => toonRahi,
            Speaker.nane => toonNaneh,
            Speaker.osta => toonOsta,
            Speaker.hostTehran => toonHostTehran,
            Speaker.hostIsfahan => toonHostIsfahan,
            Speaker.hostShiraz => toonHostShiraz,
            Speaker.hostTabriz => toonHostTabriz,
            Speaker.hostMashhad => toonHostMashhad,
            Speaker.hostYazd => toonHostYazd,
          };
          final inner = Align(
            alignment: Alignment.bottomCenter,
            child: ToonCharacter(
              design: design,
              state: widget.speaking ? ToonState.happy : ToonState.idle,
              height: widget.size * (widget.framed ? 0.92 : 1.0),
              talking: widget.speaking,
              mouthOpen: widget.speaking ? shape.open : null,
              mouthRound: widget.speaking ? shape.round : null,
            ),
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
