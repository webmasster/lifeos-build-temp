import 'package:flutter_test/flutter_test.dart';

import 'package:safar_vazheha/lipsync.dart';

void main() {
  group('Persian viseme mapping', () {
    test('bilabials close the mouth: م ب پ', () {
      for (final ch in ['م', 'ب', 'پ']) {
        expect(visemeForChar(ch), Viseme.closed, reason: ch);
      }
    });

    test('open vowels open the jaw: ا آ', () {
      expect(visemeForChar('ا'), Viseme.open);
      expect(visemeForChar('آ'), Viseme.open);
    });

    test('و rounds the lips', () {
      expect(visemeForChar('و'), Viseme.round);
    });

    test('teeth sounds spread the lips: س ز ی', () {
      for (final ch in ['س', 'ز', 'ی']) {
        expect(visemeForChar(ch), Viseme.teeth, reason: ch);
      }
    });

    test('other consonants are slight-open', () {
      expect(visemeForChar('ر'), Viseme.slight);
      expect(visemeForChar('ن'), Viseme.slight);
      expect(visemeForChar('گ'), Viseme.slight);
    });

    test('at least five distinct mouth shapes exist', () {
      final shapes = Viseme.values.map(shapeFor).toSet();
      expect(shapes.length, greaterThanOrEqualTo(5));
      expect(shapeFor(Viseme.closed).open, 0);
      expect(shapeFor(Viseme.open).open, 1);
      expect(shapeFor(Viseme.round).round, 1);
      expect(shapeFor(Viseme.teeth).teeth, 1);
    });
  });

  group('viseme timeline', () {
    test('mouth closes at punctuation', () {
      final tl = buildVisemeTimeline('سلام، مسافر!');
      // Find the comma segment: mouth must be fully closed there.
      final comma = tl.segments.firstWhere((s) => tl.line[s.charIndex] == '،');
      expect(comma.viseme, Viseme.closed);
      expect(tl.shapeAt(comma.startMs + 1).open, lessThan(0.35));
      // Punctuation pause is longer than a normal letter.
      expect(comma.durationMs, greaterThan(150));
    });

    test('mouth closes into a smile at line end', () {
      final tl = buildVisemeTimeline('کاروان گمشدهٔ واژه‌ها');
      expect(tl.segments.last.viseme, Viseme.smile);
      expect(tl.shapeAt(tl.totalMs).open, lessThan(0.15));
      expect(tl.shapeAt(tl.totalMs + 5000).open, lessThan(0.15));
    });

    test('mouth opens for ا and rounds for و inside a word', () {
      final tl = buildVisemeTimeline('واژه');
      // و at start: rounded; ا next: open.
      expect(tl.shapeAt(30).round, greaterThan(0.6));
      final aSeg = tl.segments.firstWhere((s) => tl.line[s.charIndex] == 'ا');
      expect(
        tl.shapeAt(aSeg.startMs + aSeg.durationMs * 0.25).open,
        greaterThan(0.7),
      );
    });

    test('timing is monotonic and covers the whole line', () {
      const line = 'قصه از یک صبح معمولی در تهران شروع شد.';
      final tl = buildVisemeTimeline(line);
      var prev = -1.0;
      for (final s in tl.segments) {
        expect(s.startMs, greaterThanOrEqualTo(prev));
        expect(s.durationMs, greaterThan(0));
        prev = s.startMs;
      }
      expect(tl.totalMs, greaterThan(line.length * 40));
      // Typewriter sync: char index advances with time.
      expect(tl.charAt(0), 0);
      expect(tl.charAt(tl.totalMs), line.length);
      expect(tl.timeAtChar(5), greaterThan(0));
      expect(tl.timeAtChar(line.length), lessThanOrEqualTo(tl.totalMs));
    });

    test('shapes interpolate smoothly, never snap', () {
      final tl = buildVisemeTimeline('سلام مسافر، به سفر واژه‌ها خوش آمدی!');
      var prev = tl.shapeAt(0);
      for (var ms = 16.0; ms < tl.totalMs; ms += 16) {
        final shape = tl.shapeAt(ms);
        expect(
          (shape.open - prev.open).abs(),
          lessThan(0.45),
          reason: 'open jump at ${ms}ms',
        );
        prev = shape;
      }
    });
  });
}
