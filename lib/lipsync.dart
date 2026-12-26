// Persian lip-sync engine: maps spoken Persian letters to mouth visemes
// and builds a timed viseme sequence for a line, so the animated mouth
// layer stays aligned with TTS speech (word-boundary callbacks when the
// platform provides them, letter-timed sequence otherwise).

/// Mouth shapes. At least five distinct shapes, like a real talking avatar.
enum Viseme {
  /// Lips together: م ب پ and pauses.
  closed,

  /// Wide open jaw: ا آ
  open,

  /// Rounded lips: و (او)
  round,

  /// Teeth showing, lips spread: س ز ص ش ژ ی (ای)
  teeth,

  /// Slightly open default for most consonants.
  slight,

  /// Gentle smile, mouth nearly closed: line ends, soft sounds.
  smile,
}

/// Visual parameters of a viseme, interpolated smoothly between shapes.
class MouthShape {
  final double open; // 0 closed .. 1 wide open jaw
  final double width; // 0 narrow .. 1 wide
  final double round; // 0 flat .. 1 pursed circle
  final double teeth; // 0 hidden .. 1 teeth visible
  const MouthShape({
    required this.open,
    required this.width,
    required this.round,
    required this.teeth,
  });

  static const closed = MouthShape(open: 0, width: 0.55, round: 0, teeth: 0);
  static const smile = MouthShape(
    open: 0.08,
    width: 0.8,
    round: 0,
    teeth: 0.15,
  );

  MouthShape lerp(MouthShape other, double t) => MouthShape(
    open: open + (other.open - open) * t,
    width: width + (other.width - width) * t,
    round: round + (other.round - round) * t,
    teeth: teeth + (other.teeth - teeth) * t,
  );
}

MouthShape shapeFor(Viseme v) => switch (v) {
  Viseme.closed => MouthShape.closed,
  Viseme.open => const MouthShape(
    open: 1,
    width: 0.62,
    round: 0.25,
    teeth: 0.1,
  ),
  Viseme.round => const MouthShape(open: 0.55, width: 0.3, round: 1, teeth: 0),
  Viseme.teeth => const MouthShape(open: 0.32, width: 0.95, round: 0, teeth: 1),
  Viseme.slight => const MouthShape(
    open: 0.45,
    width: 0.6,
    round: 0.1,
    teeth: 0.25,
  ),
  Viseme.smile => MouthShape.smile,
};

const _closedLetters = 'مبپ';
const _openLetters = 'اآأإ';
const _roundLetters = 'وؤ';
const _teethLetters = 'سزصشژیيئ';
const _pausePunctuation = '.,،؟?!:؛…';

/// Viseme for a single Persian character.
Viseme visemeForChar(String ch) {
  if (ch.isEmpty) return Viseme.closed;
  if (_closedLetters.contains(ch)) return Viseme.closed;
  if (_openLetters.contains(ch)) return Viseme.open;
  if (_roundLetters.contains(ch)) return Viseme.round;
  if (_teethLetters.contains(ch)) return Viseme.teeth;
  if (_pausePunctuation.contains(ch) || ch == ' ') return Viseme.closed;
  return Viseme.slight;
}

bool isPauseChar(String ch) =>
    _pausePunctuation.contains(ch) || ch == ' ' || ch == '\n';

/// One timed viseme in a spoken line.
class VisemeSegment {
  final Viseme viseme;
  final int charIndex; // index into the line this segment speaks
  final double startMs;
  final double durationMs;
  const VisemeSegment({
    required this.viseme,
    required this.charIndex,
    required this.startMs,
    required this.durationMs,
  });
  double get endMs => startMs + durationMs;
}

/// A full timed viseme sequence for one line.
class VisemeTimeline {
  final String line;
  final List<VisemeSegment> segments;
  final double totalMs;
  const VisemeTimeline({
    required this.line,
    required this.segments,
    required this.totalMs,
  });

  /// Mouth shape at [ms], smoothly interpolated between neighbouring
  /// visemes so the mouth never snaps or flaps.
  MouthShape shapeAt(double ms) {
    if (segments.isEmpty || ms <= 0) return MouthShape.closed;
    if (ms >= totalMs) return MouthShape.smile;
    var i = 0;
    while (i < segments.length - 1 && segments[i].endMs <= ms) {
      i++;
    }
    final seg = segments[i];
    final current = shapeFor(seg.viseme);
    if (i + 1 >= segments.length) return current;
    // Coarticulation: glide from this shape to the next across the
    // whole segment with a smoothstep, so the mouth moves like a real
    // talking avatar and never snaps (bounded rate by construction).
    final into = ((ms - seg.startMs) / seg.durationMs).clamp(0.0, 1.0);
    final smooth = into * into * (3 - 2 * into);
    return current.lerp(shapeFor(segments[i + 1].viseme), smooth);
  }

  /// Character index being spoken at [ms] (for typewriter sync).
  int charAt(double ms) {
    if (segments.isEmpty) return 0;
    var idx = 0;
    for (final s in segments) {
      if (s.startMs <= ms) idx = s.charIndex;
    }
    return idx;
  }

  /// Timeline time (ms) at which character [charIndex] starts speaking.
  double timeAtChar(int charIndex) {
    for (final s in segments) {
      if (s.charIndex >= charIndex) return s.startMs;
    }
    return totalMs;
  }
}

/// Build the viseme timeline for [line].
///
/// Timing model matched to the TTS speech rate used by NarratorVoice
/// (flutter_tts rate 0.48 ≈ 11–13 Persian characters per second):
/// vowels and open sounds hold longer, bilabials are quick closures,
/// spaces are micro-pauses and punctuation closes the mouth for a beat.
/// The line always ends with the mouth closing into a gentle smile.
VisemeTimeline buildVisemeTimeline(
  String line, {
  double charsPerSecond = 12.5,
}) {
  final baseMs = 1000.0 / charsPerSecond;
  final segments = <VisemeSegment>[];
  var t = 0.0;
  final chars = line.split('');
  for (var i = 0; i < chars.length; i++) {
    final ch = chars[i];
    final viseme = visemeForChar(ch);
    double dur;
    if (ch == ' ') {
      dur = baseMs * 0.55;
    } else if (_pausePunctuation.contains(ch)) {
      dur = baseMs * 3.2; // mouth closes cleanly at punctuation
    } else if (viseme == Viseme.open) {
      dur = baseMs * 1.45;
    } else if (viseme == Viseme.round || viseme == Viseme.teeth) {
      dur = baseMs * 1.15;
    } else if (viseme == Viseme.closed) {
      dur = baseMs * 0.8;
    } else {
      dur = baseMs;
    }
    // Minimum hold so the mouth never flaps faster than it can move
    // cleanly (deformation discipline: no snapping between shapes).
    if (viseme != Viseme.closed && dur < 105) dur = 105;
    if (viseme == Viseme.closed && dur < 70) dur = 70;
    // Merge with previous segment when the shape repeats, keeping the
    // mouth calm instead of fluttering on every letter.
    if (segments.isNotEmpty &&
        segments.last.viseme == viseme &&
        viseme != Viseme.closed) {
      final last = segments.removeLast();
      segments.add(
        VisemeSegment(
          viseme: viseme,
          charIndex: last.charIndex,
          startMs: last.startMs,
          durationMs: last.durationMs + dur,
        ),
      );
    } else {
      segments.add(
        VisemeSegment(
          viseme: viseme,
          charIndex: i,
          startMs: t,
          durationMs: dur,
        ),
      );
    }
    t += dur;
  }
  // Closing beat: mouth settles shut at the end of the line.
  segments.add(
    VisemeSegment(
      viseme: Viseme.smile,
      charIndex: chars.length,
      startMs: t,
      durationMs: 320,
    ),
  );
  t += 320;
  return VisemeTimeline(line: line, segments: segments, totalMs: t);
}
