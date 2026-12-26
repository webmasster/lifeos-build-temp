import 'package:flutter_test/flutter_test.dart';
import 'package:safar_vazheha/crossword.dart';
import 'package:safar_vazheha/data/hidden.dart';
import 'package:safar_vazheha/data/levels.dart';

void main() {
  test('every level lays out as a valid crossword', () {
    var crossingLevels = 0;
    for (final level in [...kLevels, ...kHiddenLevels]) {
      final layout = buildCrossword(level.targets);
      expect(layout.placements.length, level.targets.length);
      var crosses = 0;
      for (final word in level.targets) {
        final cells = layout.placements[word]!;
        expect(cells.length, word.length);
        // Reading order spells the word.
        expect(cells.map((c) => c.letter).join(), word);
        // Cells are contiguous in one line.
        final rows = cells.map((c) => c.row).toSet();
        final cols = cells.map((c) => c.col).toSet();
        expect(rows.length == 1 || cols.length == 1, isTrue,
            reason: '$word not in one line');
        for (final c in cells) {
          if (c.words.length > 1) crosses++;
        }
      }
      if (crosses > 0) crossingLevels++;
      // Board stays phone-sized.
      expect(layout.cols, lessThanOrEqualTo(11), reason: '${level.targets}');
      expect(layout.rows, lessThanOrEqualTo(14), reason: '${level.targets}');
    }
    // Most levels must truly interlock, not just stack rows.
    expect(crossingLevels, greaterThan(kLevels.length ~/ 2),
        reason: 'only $crossingLevels levels interlock');
  });
}
