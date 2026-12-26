/// Crossword layout generator (Amirza-style interlocking grid, owner
/// order 2026-12-26): level words cross each other sharing letters,
/// magazine-crossword style. Horizontal words read right-to-left
/// (first letter rightmost), vertical words top-to-bottom.
class CrosswordCell {
  final int row;
  final int col;
  final String letter;
  final Set<String> words;
  CrosswordCell(this.row, this.col, this.letter) : words = {};
}

class CrosswordLayout {
  final int rows;
  final int cols;
  final Map<(int, int), CrosswordCell> cells;

  /// word -> ordered cells (reading order).
  final Map<String, List<CrosswordCell>> placements;
  const CrosswordLayout(this.rows, this.cols, this.cells, this.placements);
}

class _Placed {
  final String word;
  final int row;
  final int col; // col of first letter (rightmost for horizontal)
  final bool horizontal;
  const _Placed(this.word, this.row, this.col, this.horizontal);

  List<(int, int, String)> get cells => [
    for (var i = 0; i < word.length; i++)
      horizontal
          ? (row, col - i, word[i])
          : (row + i, col, word[i]),
  ];
}

CrosswordLayout buildCrossword(List<String> words) {
  if (words.isEmpty) return const CrosswordLayout(0, 0, {}, {});
  // Longest first anchors the grid; deterministic order.
  final sorted = [...words]
    ..sort((a, b) {
      final byLen = b.length.compareTo(a.length);
      return byLen != 0 ? byLen : a.compareTo(b);
    });
  final placed = <_Placed>[];
  final grid = <(int, int), String>{};

  bool fits(_Placed p, {required bool needCross}) {
    var crosses = 0;
    final cells = p.cells;
    for (var i = 0; i < cells.length; i++) {
      final (r, c, ch) = cells[i];
      final existing = grid[(r, c)];
      if (existing != null) {
        if (existing != ch) return false;
        crosses++;
      } else {
        // No unintended adjacency perpendicular to the word
        // (keeps the grid readable like a real crossword).
        final perp = p.horizontal
            ? [(r - 1, c), (r + 1, c)]
            : [(r, c - 1), (r, c + 1)];
        for (final n in perp) {
          if (grid.containsKey(n)) return false;
        }
      }
    }
    // Cells just before/after the word must be empty.
    final before = p.horizontal
        ? (p.row, p.col + 1)
        : (p.row - 1, p.col);
    final after = p.horizontal
        ? (p.row, p.col - p.word.length)
        : (p.row + p.word.length, p.col);
    if (grid.containsKey(before) || grid.containsKey(after)) return false;
    return !needCross || crosses > 0;
  }

  void place(_Placed p) {
    placed.add(p);
    for (final (r, c, ch) in p.cells) {
      grid[(r, c)] = ch;
    }
  }

  // Anchor: longest word horizontal at origin.
  place(_Placed(sorted.first, 0, sorted.first.length - 1, true));

  for (final word in sorted.skip(1)) {
    _Placed? best;
    var bestScore = -1 << 30;
    // Try every crossing with every placed word, both directions.
    for (final other in placed) {
      for (var i = 0; i < word.length; i++) {
        for (var j = 0; j < other.word.length; j++) {
          if (word[i] != other.word[j]) continue;
          final (or, oc, _) = other.cells[j];
          final candidates = other.horizontal
              ? [_Placed(word, or - i, oc, false)]
              : [_Placed(word, or, oc + i, true)];
          for (final cand in candidates) {
            if (!fits(cand, needCross: true)) continue;
            // Score: more crosses, compact bounding box, centered.
            var crosses = 0;
            for (final (r, c, _) in cand.cells) {
              if (grid.containsKey((r, c))) crosses++;
            }
            var minR = 1 << 30, maxR = -1 << 30;
            var minC = 1 << 30, maxC = -1 << 30;
            for (final (r, c) in [...grid.keys, ...cand.cells.map((e) => (e.$1, e.$2))]) {
              if (r < minR) minR = r;
              if (r > maxR) maxR = r;
              if (c < minC) minC = c;
              if (c > maxC) maxC = c;
            }
            final area = (maxR - minR + 1) * (maxC - minC + 1);
            final score = crosses * 1000 - area * 4 -
                ((maxR - minR) - (maxC - minC)).abs() * 10;
            if (score > bestScore) {
              bestScore = score;
              best = cand;
            }
          }
        }
      }
    }
    if (best != null) {
      place(best);
    } else {
      // No crossing available: stack below the grid, right-aligned,
      // with a one-row gap (still part of the same board).
      var maxR = 0;
      for (final (r, _) in grid.keys) {
        if (r > maxR) maxR = r;
      }
      place(_Placed(word, maxR + 2, word.length - 1, true));
    }
  }

  // Normalize to 0-based bounds.
  var minR = 1 << 30, maxR = -1 << 30, minC = 1 << 30, maxC = -1 << 30;
  for (final (r, c) in grid.keys) {
    if (r < minR) minR = r;
    if (r > maxR) maxR = r;
    if (c < minC) minC = c;
    if (c > maxC) maxC = c;
  }
  final cells = <(int, int), CrosswordCell>{};
  final placements = <String, List<CrosswordCell>>{};
  for (final p in placed) {
    final list = <CrosswordCell>[];
    for (final (r, c, ch) in p.cells) {
      final key = (r - minR, c - minC);
      final cell = cells.putIfAbsent(
        key,
        () => CrosswordCell(key.$1, key.$2, ch),
      );
      cell.words.add(p.word);
      list.add(cell);
    }
    placements[p.word] = list;
  }
  return CrosswordLayout(
    maxR - minR + 1,
    maxC - minC + 1,
    cells,
    placements,
  );
}
