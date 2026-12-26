import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../art.dart';
import '../cast.dart';
import '../data/hosts.dart';
import '../data/story.dart';
import '../game_logic.dart';
import '../mascot.dart';
import '../rig.dart';
import '../services/narrator_voice.dart';
import '../comedy.dart';
import '../services/audio.dart';
import '../speaking_portrait.dart';
import '../state.dart';
import '../theme.dart';
import '../toon.dart';

/// Cinematic 2D story scene: illustrated city art with Ken Burns drift,
/// letterbox framing, ensemble cast sprites, and a speaking portrait
/// whose mouth is lip-synced to the spoken line (TTS word boundaries
/// where the platform provides them, letter-timed visemes otherwise).
/// The narrator is a visible storyteller character, not only a caption.
/// Always skippable; replayable from the album/levels screen.
class CutsceneScreen extends StatefulWidget {
  final GameState state;
  final int chapterIndex;
  final bool outro; // false = chapter intro, true = cliffhanger outro
  const CutsceneScreen({
    super.key,
    required this.state,
    required this.chapterIndex,
    this.outro = false,
  });

  @override
  State<CutsceneScreen> createState() => _CutsceneScreenState();
}

class _Panel {
  final Speaker speaker;
  final String line;
  const _Panel(this.speaker, this.line);
  bool get isNarrator => speaker == Speaker.narrator;
}

class _CutsceneScreenState extends State<CutsceneScreen> {
  late final List<_Panel> _panels;
  int _index = 0;
  int _typed = 0;
  bool _speaking = false;
  int _playToken = 0;
  final NarratorVoice _voice = NarratorVoice();
  final ValueNotifier<int> _syncChar = ValueNotifier<int>(0);
  bool _voiceUnavailable = false;

  ChapterStory get _story => kChapterStories[widget.chapterIndex];
  ChapterHost get _host => kChapterHosts[widget.chapterIndex];
  _Panel get _panel => _panels[_index];
  bool get _last => _index >= _panels.length - 1;

  @override
  void initState() {
    super.initState();
    if (widget.outro) {
      _panels = [
        const _Panel(
          Speaker.narrator,
          'و اما پایان این فصل... یا شاید تازه آغازش.',
        ),
        _Panel(_host.speaker, _host.farewellLine),
        _Panel(Speaker.rahi, _story.cliffhanger),
        _Panel(Speaker.narrator, _story.nextTeaser),
      ];
    } else {
      _panels = [
        for (final b in _story.intro)
          _Panel(SpeakerArt.fromName(b.speaker), b.line),
        _Panel(_host.speaker, _host.introLine),
        _Panel(Speaker.narrator, _story.nextTeaser),
      ];
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Precache scene art + every speaker's portrait/visemes so panel
      // changes and mouth shapes never pop or lag mid-line.
      precacheImage(AssetImage(SvArt.city(widget.chapterIndex)), context);
      for (final panel in _panels) {
        precacheImage(AssetImage(panel.speaker.portrait), context);
        final visemes = panel.speaker.visemeImages;
        if (visemes != null) {
          for (final img in visemes.values.toSet()) {
            precacheImage(AssetImage(img), context);
          }
        }
        final blink = panel.speaker.blinkPortrait;
        if (blink != null) precacheImage(AssetImage(blink), context);
      }
      _startPanel();
    });
  }

  @override
  void dispose() {
    _voice.stop();
    SvAudio.instance.duck(false);
    _syncChar.dispose();
    super.dispose();
  }

  void _startPanel() {
    SvAudio.instance.sfx('bubble', gain: 0.8);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    setState(() {
      _typed = reduceMotion ? _panel.line.length : 0;
      _speaking = !reduceMotion;
      _playToken++;
    });
    _syncChar.value = 0;
    if (widget.state.narratorVoice) {
      SvAudio.instance.duck(true);
      _voice
          .speak(
            _panel.line,
            onWord: (charIndex) => _syncChar.value = charIndex,
          )
          .then((ok) {
            SvAudio.instance.duck(false);
            if (mounted && !ok) setState(() => _voiceUnavailable = true);
            if (mounted && ok) setState(() => _voiceUnavailable = false);
          });
    }
  }

  void _finishLine() {
    _voice.stop();
    SvAudio.instance.duck(false);
    setState(() {
      _typed = _panel.line.length;
      _speaking = false;
    });
  }

  void _next() {
    if (_typed < _panel.line.length) {
      _finishLine();
      return;
    }
    if (_last) {
      _finishAnimated();
    } else {
      setState(() => _index++);
      _startPanel();
    }
  }

  void _finish() {
    _voice.stop();
    if (!widget.outro) widget.state.markStorySeen(widget.chapterIndex);
    Navigator.of(context).pop();
  }

  CastExpression _expressionFor(Speaker speaker) {
    final line = _panel.line;
    if (line.contains('؟') || line.contains('!')) {
      return _index.isEven ? CastExpression.surprised : CastExpression.laughing;
    }
    return _index.isEven ? CastExpression.happy : CastExpression.laughing;
  }

  bool _leaving = false;

  void _finishAnimated() {
    if (_leaving) return;
    _voice.stop();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    if (reduceMotion) {
      _finish();
      return;
    }
    // Cinematic exit: bubble dissolves, camera pushes in, gold flash,
    // then the route pops into gameplay/levels.
    setState(() => _leaving = true);
    Future<void>.delayed(const Duration(milliseconds: 680), () {
      if (mounted) _finish();
    });
  }

  @override
  Widget build(BuildContext context) {
    final chapter = kChapters[widget.chapterIndex];
    final size = MediaQuery.of(context).size;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final pan = (_index / (_panels.length - 1).clamp(1, 99)) * 2 - 1;
    final stage = <Speaker>[Speaker.rahi, _host.speaker];
    for (final p in _panels) {
      if ((p.speaker == Speaker.nane || p.speaker == Speaker.osta) &&
          !stage.contains(p.speaker)) {
        stage.add(p.speaker);
      }
    }
    final listeners = stage.where((s) => s != _panel.speaker).toList();
    final heroSize = (size.height * 0.33).clamp(240.0, 320.0);
    return Scaffold(
      backgroundColor: const Color(0xFF10201E),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _leaving ? null : _next,
        child: Stack(
          children: [
            // Illustrated city scene; camera pans per panel and pushes
            // in hard during the exit transition.
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _leaving ? 1.0 : 0.0),
                duration: const Duration(milliseconds: 680),
                curve: Curves.easeInCubic,
                builder: (context, zoom, child) =>
                    Transform.scale(scale: 1 + zoom * 0.22, child: child),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: pan),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeInOut,
                  builder: (context, v, _) =>
                      CityBackdrop(chapterIndex: widget.chapterIndex, pan: v),
                ),
              ),
            ),
            // Ground shadow pool so characters stand IN the scene.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: size.height * 0.30,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x59000000)],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Header plaque.
                  Container(
                    margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC10201E),
                      borderRadius: BorderRadius.circular(SvRadius.pill),
                      border: Border.all(
                        color: SvColors.gold.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.outro
                                ? 'پایان فصل ${chapter.city}'
                                : _story.title,
                            style: const TextStyle(
                              fontFamily: SvFonts.display,
                              fontFamilyFallback: SvFonts.fallback,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFF3DC),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          tooltip: widget.state.narratorVoice
                              ? 'صدای راوی: روشن'
                              : 'صدای راوی: خاموش',
                          onPressed: () {
                            widget.state.setNarratorVoice(
                              !widget.state.narratorVoice,
                            );
                            if (widget.state.narratorVoice) {
                              _startPanel();
                            } else {
                              _voice.stop();
                            }
                            setState(() {});
                          },
                          icon: Icon(
                            widget.state.narratorVoice
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: const Color(0xFFFFD98A),
                          ),
                        ),
                        TextButton(
                          onPressed: _finishAnimated,
                          child: const Text(
                            'رد کن',
                            style: TextStyle(color: Color(0xFFFFD98A)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Push the bubble down toward the speaker's head.
                  SizedBox(height: size.height * 0.065),
                  // Speech bubble above the speaker's head.
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 420),
                    opacity: _leaving ? 0 : 1,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 420),
                      scale: _leaving ? 0.82 : 1,
                      curve: Curves.easeInBack,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: size.width * 0.55,
                            ),
                            child: _SpeechBubble(
                              key: ValueKey('bubble-$_index'),
                              speaker: _panel.speaker,
                              text: _panel.line.substring(
                                0,
                                _typed.clamp(0, _panel.line.length),
                              ),
                              speaking: _speaking,
                              voiceNote:
                                  _voiceUnavailable &&
                                  widget.state.narratorVoice,
                              reduceMotion: reduceMotion,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Stage: listeners behind, hero speaker front-center,
                  // villain silhouette at the far edge.
                  SizedBox(
                    height: heroSize + 26,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 2,
                          bottom: 0,
                          child: Opacity(
                            opacity: 0.30 + widget.chapterIndex * 0.13,
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                const Color(0xFF14102E).withValues(
                                  alpha: (0.85 - widget.chapterIndex * 0.17)
                                      .clamp(0.0, 0.85),
                                ),
                                BlendMode.srcATop,
                              ),
                              child: ToonCharacter(
                                design: toonVillain,
                                state: widget.chapterIndex >= 4
                                    ? ToonState.surprised
                                    : ToonState.thinking,
                                height: 158 + widget.chapterIndex * 10,
                              ),
                            ),
                          ),
                        ),
                        // Comedy duo gag corner: cat naps on the camel,
                        // camel shakes, cat lands on its feet.
                        Positioned(
                          left: 4,
                          bottom: 0,
                          child: IgnorePointer(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_index.isOdd)
                                  Container(
                                    constraints: const BoxConstraints(
                                      maxWidth: 150,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF3D6),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: SvColors.gold,
                                        width: 1.4,
                                      ),
                                    ),
                                    child: Text(
                                      SvComedy.idleGags[_index %
                                          SvComedy.idleGags.length],
                                      style: const TextStyle(
                                        fontFamily: SvFonts.story,
                                        fontFamilyFallback: SvFonts.fallback,
                                        fontSize: 12.5,
                                        height: 1.45,
                                        color: SvColors.ink,
                                      ),
                                    ),
                                  ),
                                Stack(
                                  alignment: Alignment.bottomCenter,
                                  clipBehavior: Clip.none,
                                  children: [
                                    const ToonAnimalWidget(
                                      animal: ToonAnimal.camel,
                                      height: 72,
                                    ),
                                    const Positioned(
                                      bottom: 46,
                                      child: ToonAnimalWidget(
                                        animal: ToonAnimal.cat,
                                        height: 42,
                                        celebrate: true,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        for (var i = 0; i < listeners.length; i++)
                          Positioned(
                            left: i.isEven ? 0.0 : null,
                            right: i.isOdd ? 0.0 : null,
                            bottom: 0,
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey('listener-${listeners[i]}-$_index'),
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 560),
                              curve: Curves.easeOutBack,
                              builder: (context, v, child) =>
                                  Transform.translate(
                                    offset: Offset(
                                      (i.isEven ? -34 : 34) * (1 - v),
                                      -math.sin(v * math.pi) * 10,
                                    ),
                                    child: Opacity(
                                      opacity: 0.82 * v.clamp(0, 1),
                                      child: child,
                                    ),
                                  ),
                              child: _listenerSprite(listeners[i]),
                            ),
                          ),
                        // Hero speaker: big, in-scene, lip-synced.
                        TweenAnimationBuilder<double>(
                          key: ValueKey('hero-$_index-${_panel.speaker}'),
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(
                            milliseconds: reduceMotion ? 1 : 640,
                          ),
                          curve: Curves.easeOutBack,
                          builder: (context, v, child) => Transform.translate(
                            offset: Offset(
                              (_index.isEven ? 90 : -90) * (1 - v),
                              -math.sin(v * math.pi) * 18,
                            ),
                            child: Transform.scale(
                              scale: 0.86 + 0.14 * v,
                              alignment: Alignment.bottomCenter,
                              child: Opacity(
                                opacity: v.clamp(0, 1),
                                child: child,
                              ),
                            ),
                          ),
                          // Grounded hero: ground-shadow ellipse + bottom
                          // fade so the bust melts into the scene instead
                          // of floating cut at the waist.
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                bottom: 14,
                                child: Container(
                                  width: heroSize * 0.72,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(99),
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.black.withValues(alpha: 0.42),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              ShaderMask(
                                shaderCallback: (rect) => const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white,
                                    Colors.white,
                                    Colors.transparent,
                                  ],
                                  stops: [0, 0.60, 0.80],
                                ).createShader(rect),
                                blendMode: BlendMode.dstIn,
                                child: SpeakingPortrait(
                                  key: ValueKey('speaker-${_panel.speaker}'),
                                  speaker: _panel.speaker,
                                  size: heroSize,
                                  framed: false,
                                  line: _panel.line,
                                  playToken: _playToken,
                                  speaking: _speaking,
                                  syncChar: _syncChar,
                                  onChar: (charIndex) {
                                    if (!mounted) return;
                                    final reveal = (charIndex + 1).clamp(
                                      0,
                                      _panel.line.length,
                                    );
                                    if (reveal > _typed) {
                                      setState(() => _typed = reveal);
                                    }
                                  },
                                  onDone: () {
                                    if (mounted) {
                                      setState(() {
                                        _typed = _panel.line.length;
                                        _speaking = false;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Progress + next.
                  Container(
                    margin: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC10201E),
                      borderRadius: BorderRadius.circular(SvRadius.pill),
                      border: Border.all(
                        color: SvColors.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Row(
                          children: [
                            for (var i = 0; i < _panels.length; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                width: i == _index ? 24 : 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: i <= _index
                                      ? SvColors.terra
                                      : const Color(0xFF8A7A5C),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: _leaving
                              ? null
                              : () {
                                  if (_typed < _panel.line.length) {
                                    _finishLine();
                                  } else if (_last) {
                                    _finishAnimated();
                                  } else {
                                    _next();
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: SvColors.terra,
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: Text(_last ? 'بزن بریم!' : 'ادامه'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Gold flash on exit.
            if (_leaving)
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 680),
                  curve: Curves.easeIn,
                  builder: (context, v, _) => DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFFE9B8).withValues(alpha: v * 0.95),
                          const Color(0xFFFFF7EA).withValues(alpha: v),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _listenerSprite(Speaker speaker) {
    return switch (speaker) {
      Speaker.nane => CastMember(
        character: CastCharacter.naneQesse,
        expression: _expressionFor(speaker),
        size: 132,
      ),
      Speaker.osta => CastMember(
        character: CastCharacter.osta,
        expression: _expressionFor(speaker),
        size: 132,
      ),
      Speaker.rahi => const Mascot(mood: MascotMood.idle, size: 130),
      _ => _HostSprite(host: _host, size: 130, talking: false),
    };
  }
}

/// Parchment speech bubble with a tail pointing down to the speaker,
/// name ribbon, Leila story type, pop-in scale. No dialogue box.
class _SpeechBubble extends StatelessWidget {
  final Speaker speaker;
  final String text;
  final bool speaking;
  final bool voiceNote;
  final bool reduceMotion;
  const _SpeechBubble({
    super.key,
    required this.speaker,
    required this.text,
    required this.speaking,
    required this.voiceNote,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final narrator = speaker == Speaker.narrator;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: reduceMotion ? 1 : 520),
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(
        scale: 0.7 + 0.3 * v.clamp(0, 1.08),
        alignment: Alignment.bottomCenter,
        child: Opacity(opacity: v.clamp(0, 1), child: child),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: narrator
                    ? const [Color(0xFF24423E), Color(0xFF122824)]
                    : const [Color(0xFFFFFDF4), Color(0xFFFFF0D2)],
              ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: narrator ? SvColors.gold : SvColors.goldDark,
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [SvColors.terra, SvColors.terraDark],
                        ),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: SvColors.gold),
                      ),
                      child: Text(
                        speaker.name,
                        style: const TextStyle(
                          fontFamily: SvFonts.ribbon,
                          fontFamilyFallback: SvFonts.fallback,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),
                    ),
                    if (speaking) ...[
                      const SizedBox(width: 8),
                      const _SpeakingDots(),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                // Pinar body in the bubble: Leila's script is hard to
                // read at phone size in a narrow bubble.
                Text(
                  text,
                  style: TextStyle(
                    fontFamily: SvFonts.body,
                    fontFamilyFallback: SvFonts.fallback,
                    fontSize: 16,
                    height: 1.55,
                    fontWeight: FontWeight.w600,
                    color: narrator ? const Color(0xFFFFF3DC) : SvColors.ink,
                  ),
                ),
                if (voiceNote)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'صدای فارسی روی این گوشی پیدا نشد؛ دهان و متن با هم حرکت می‌کنند.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFFFD98A),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Bubble tail, offset toward the speaker's head (bubble sits
          // right of the centered speaker, so tail leans left).
          Align(
            alignment: const Alignment(-0.35, 0),
            child: CustomPaint(
              size: const Size(30, 18),
              painter: _BubbleTailPainter(
                fill: narrator
                    ? const Color(0xFF122824)
                    : const Color(0xFFFFF0D2),
                stroke: narrator ? SvColors.gold : SvColors.goldDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  final Color fill;
  final Color stroke;
  const _BubbleTailPainter({required this.fill, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(2, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width - 2, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    // Hide the top seam where tail meets bubble.
    canvas.drawLine(
      const Offset(3, 1),
      Offset(size.width - 3, 1),
      Paint()
        ..color = fill
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter old) =>
      old.fill != fill || old.stroke != stroke;
}

/// Chapter host full-body sprite with living bob/tilt.
class _HostSprite extends StatefulWidget {
  final ChapterHost host;
  final double size;
  final bool talking;
  const _HostSprite({
    required this.host,
    required this.size,
    required this.talking,
  });

  @override
  State<_HostSprite> createState() => _HostSpriteState();
}

class _HostSpriteState extends State<_HostSprite>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return SizedBox(
      width: widget.size,
      height: widget.size * 1.25,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = reduceMotion ? 0.25 : _c.value;
          final phase = t * math.pi * 2;
          final bob =
              math.sin(phase) * widget.size * 0.014 -
              (widget.talking && !reduceMotion
                  ? math.sin(phase * 5).abs() * widget.size * 0.01
                  : 0);
          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 2,
                child: Container(
                  width: widget.size * 0.58,
                  height: widget.size * 0.06,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF3A2A16).withValues(alpha: 0.35),
                        const Color(0xFF3A2A16).withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, bob),
                child: Transform.rotate(
                  angle: math.sin(phase + 0.5) * 0.013,
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              ),
            ],
          );
        },
        child: RiggedCharacter(
          config: rigHost(widget.host.sprite.split('/')[2]),
          state: widget.talking ? RigState.happy : RigState.idle,
          height: widget.size * 1.18,
          talking: widget.talking,
        ),
      ),
    );
  }
}

/// Three bouncing dots shown while a character is speaking.
class _SpeakingDots extends StatefulWidget {
  const _SpeakingDots();

  @override
  State<_SpeakingDots> createState() => _SpeakingDotsState();
}

class _SpeakingDotsState extends State<_SpeakingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Transform.translate(
              offset: Offset(
                0,
                -math.sin((_c.value + i * 0.18) * math.pi * 2).abs() * 4,
              ),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: SvColors.terra,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
