import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alive.dart';
import '../art.dart';
import '../data/hidden.dart';
import '../data/hosts.dart';
import '../data/lines.dart';
import '../data/story.dart';
import '../data/levels.dart';
import '../game_logic.dart';
import '../comedy.dart';
import '../crossword.dart';
import '../mascot.dart';
import '../rig.dart';
import '../services/audio.dart';
import '../rewards.dart';
import '../share_card.dart';
import '../services/monetization.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class GameScreen extends StatefulWidget {
  final GameState state;
  final int levelIndex;
  const GameScreen({super.key, required this.state, required this.levelIndex});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final LevelData _level;
  late final CrosswordLayout _crossword;
  late List<int> _trayOrder; // indices into level letters
  final List<int> _selected = []; // tray positions selected, in order
  final Set<String> _foundTargets = {};
  final Set<String> _foundExtras = {};
  final Map<String, Set<int>> _revealed = {}; // target -> revealed positions
  int _hintsUsed = 0;
  MascotMood _mood = MascotMood.thinking;
  int _wrongCount = 0;
  late String _message;
  Timer? _moodTimer;
  int _burstKey = 0;
  bool _showBurst = false;

  late final AnimationController _shake;
  late final DateTime _startedAt;

  GameState get state => widget.state;

  int get _chapterIndex => widget.levelIndex >= kLevels.length
      ? widget.levelIndex - kLevels.length
      : kChapters.indexWhere(
          (c) =>
              widget.levelIndex >= c.startLevel &&
              widget.levelIndex < c.endLevel,
        );
  String get _currentWord =>
      _selected.map((pos) => _level.letters[_trayOrder[pos]]).join();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      precacheImage(AssetImage(SvArt.city(_chapterIndex)), context);
      precacheImage(AssetImage(kChapterHosts[_chapterIndex].sprite), context);
    });
    _level = widget.levelIndex < kLevels.length
        ? kLevels[widget.levelIndex]
        : kHiddenLevels[widget.levelIndex - kLevels.length];
    _trayOrder = List.generate(_level.letters.length, (i) => i);
    _crossword = buildCrossword(_level.targets);
    _message = widget.levelIndex < kLevels.length
        ? flavorForLevel(widget.levelIndex)
        : 'اینجا تکه‌ای از قصهٔ کاروان پنهان است...';
    _startedAt = DateTime.now();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    _shake.dispose();
    super.dispose();
  }

  void _setMood(MascotMood mood, String message, {bool revert = true}) {
    _moodTimer?.cancel();
    setState(() {
      _mood = mood;
      _message = message;
    });
    if (revert) {
      _moodTimer = Timer(const Duration(milliseconds: 1600), () {
        if (mounted) setState(() => _mood = MascotMood.thinking);
      });
    }
  }

  void _tapLetter(int trayPos) {
    SvAudio.instance.sfx('tile', gain: 0.7);
    setState(() {
      if (_selected.contains(trayPos)) {
        _selected.remove(trayPos);
      } else {
        _selected.add(trayPos);
      }
    });
    // No submit/delete buttons (owner order): a formed valid word
    // submits itself; swipe release submits or auto-clears.
    final word = normalizeFa(_currentWord);
    if (word.length >= 3 &&
        (_level.targets.contains(word) || _level.extras.contains(word))) {
      _submit();
    }
  }

  void _swipeEnd() {
    if (_selected.isEmpty) return;
    if (_selected.length < 3) {
      setState(_selected.clear);
      return;
    }
    _submit(); // wrong words shake and auto-clear inside _submit
  }

  void _shuffle() {
    setState(() {
      _trayOrder.shuffle(math.Random());
      _selected.clear();
    });
  }

  void _submit() {
    final word = normalizeFa(_currentWord);
    if (word.length < 3) {
      _setMood(MascotMood.encourage, 'واژه دست‌کم سه حرف می‌خواهد.');
      return;
    }
    if (_level.targets.contains(word)) {
      if (_foundTargets.contains(word)) {
        _setMood(
          MascotMood.encourage,
          'این واژه را پیدا کرده‌ای؛ یکی دیگر بساز.',
        );
        setState(_selected.clear);
        return;
      }
      final coins = coinsForWord(word);
      setState(() {
        _foundTargets.add(word);
        _selected.clear();
        _burstKey++;
        _showBurst = true;
      });
      state.recordWord(word);
      state.addCoins(coins);
      SvAudio.instance.sfx('correct');
      SvAudio.instance.sfx('coin', gain: 0.6);
      final line = pickReaction(ReactionEvent.correctWord);
      if (line.rare) state.recordMoment(ReactionEvent.correctWord, line);
      final host = kChapterHosts[_chapterIndex];
      _setMood(
        MascotMood.happy,
        _foundTargets.length == 1
            ? '${host.name}: ${host.reactionLine} «$word» درست است، ${faNum(coins)} سکه گرفتی.'
            : '${line.line} «$word» درست است، ${faNum(coins)} سکه گرفتی.',
      );
      _maybeWin();
      return;
    }
    // Chapter secret word hidden in this level.
    final secret = secretForLevel(widget.levelIndex);
    if (secret != null && word == secret.word) {
      state.recordWord(word);
      final award = state.recordSecretWord(secret.chapterIndex);
      // Also count it in the treasury when it is listed as an extra.
      if (_level.extras.contains(word)) {
        state.recordExtraWord(widget.levelIndex, word);
        _foundExtras.add(word);
      }
      setState(() {
        _selected.clear();
        _burstKey++;
        _showBurst = true;
      });
      SvAudio.instance.sfx('unlock');
      final line = pickReaction(ReactionEvent.secret);
      state.recordMoment(ReactionEvent.secret, line);
      _setMood(
        MascotMood.happy,
        award > 0
            ? '${line.line} «$word»، ${faNum(award)} سکه و کارت‌پستال شهر مال توست؛ مرحلهٔ مخفی باز شد!'
            : 'واژهٔ راز «$word» را قبلاً پیدا کرده‌ای.',
      );
      if (award > 0 && mounted) {
        showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('واژهٔ راز پیدا شد!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PostcardReveal(),
                const SizedBox(height: 8),
                const KeyUnlock(size: 64),
                const SizedBox(height: 8),
                Text(
                  '«$word»، ${faNum(award)} سکه و کارت‌پستال شهر مال توست؛ '
                  'کلید طلایی مرحلهٔ مخفی را باز کرد!',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('ادامهٔ سفر'),
              ),
            ],
          ),
        );
      }
      return;
    }
    if (_level.extras.contains(word)) {
      if (_foundExtras.contains(word)) {
        _setMood(
          MascotMood.encourage,
          'این واژه در گنجینهٔ توست؛ یکی دیگر بساز.',
        );
        setState(_selected.clear);
        return;
      }
      state.recordWord(word);
      final award = state.recordExtraWord(widget.levelIndex, word);
      setState(() {
        _foundExtras.add(word);
        _selected.clear();
        _burstKey++;
        _showBurst = true;
      });
      _setMood(
        MascotMood.happy,
        award > 0
            ? 'گنجینه! «$word» پیدا شد، ${faNum(award)} سکه گرفتی.'
            : '«$word» در گنجینهٔ تو بود؛ سکه‌اش را قبلاً گرفته‌ای.',
      );
      return;
    }
    // Wrong word: gentle shake + cat/camel teasing, never punishment.
    _shake.forward(from: 0);
    SvAudio.instance.sfx('wrong');
    final line = pickReaction(ReactionEvent.wrongWord);
    if (line.rare) state.recordMoment(ReactionEvent.wrongWord, line);
    _setMood(
      MascotMood.encourage,
      _wrongCount++ % 2 == 0 ? SvComedy.pick(SvComedy.wrongTeasing) : line.line,
    );
    setState(_selected.clear);
  }

  void _maybeWin() {
    if (_foundTargets.length < _level.targets.length) return;
    final stars = starsForHints(_hintsUsed);
    final firstCompletion = !state.stars.containsKey(widget.levelIndex);
    final award = state.completeLevel(widget.levelIndex, stars);
    state.recordLevelSkill(
      firstCompletion: firstCompletion,
      hintsUsed: _hintsUsed,
      elapsed: DateTime.now().difference(_startedAt),
    );
    // Interstitial hook: between levels only, capped by policy in the real
    // implementation. Currently not configured, so this is a no-op and no
    // ad is shown or faked.
    const NotConfiguredAdService().maybeShowInterstitial();
    SvAudio.instance.sfx('win');
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        svRoute(
          WinScreen(
            state: state,
            levelIndex: widget.levelIndex,
            stars: stars,
            coinsAwarded: award,
            extrasFound: _foundExtras.length,
          ),
        ),
      );
    });
  }

  void _hintLetter() {
    final remaining = _level.targets
        .where((w) => !_foundTargets.contains(w))
        .toList();
    if (remaining.isEmpty) return;
    if (!state.spendCoins(kHintLetterCost)) {
      _notEnoughCoins();
      return;
    }
    remaining.sort((a, b) => a.length.compareTo(b.length));
    final word = remaining.first;
    final revealed = _revealed.putIfAbsent(word, () => {});
    for (var i = 0; i < word.length; i++) {
      if (!revealed.contains(i)) {
        revealed.add(i);
        break;
      }
    }
    _hintsUsed++;
    _setMood(
      MascotMood.encourage,
      '${pickReaction(ReactionEvent.hint).line} یک حرف از واژهٔ ${faNum(word.length)}حرفی روشن شد.',
    );
    setState(() {});
  }

  void _hintWord() {
    final remaining = _level.targets
        .where((w) => !_foundTargets.contains(w))
        .toList();
    if (remaining.isEmpty) return;
    if (!state.spendCoins(kHintWordCost)) {
      _notEnoughCoins();
      return;
    }
    remaining.sort((a, b) => a.length.compareTo(b.length));
    final word = remaining.first;
    _hintsUsed++;
    setState(() {
      _foundTargets.add(word);
      _selected.clear();
    });
    _setMood(MascotMood.happy, 'واژه «$word» بود؛ ادامه بده!');
    _maybeWin();
  }

  void _notEnoughCoins() {
    _setMood(
      MascotMood.encourage,
      'سکه‌ات کافی نیست؛ واژهٔ اضافه پیدا کن یا از فروشگاه سکه بگیر.',
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('سکه کافی نیست.')));
  }

  @override
  Widget build(BuildContext context) {
    final isHidden = widget.levelIndex >= kLevels.length;
    final chapterIdx = isHidden
        ? widget.levelIndex - kLevels.length
        : kChapters.indexWhere(
            (c) =>
                widget.levelIndex >= c.startLevel &&
                widget.levelIndex < c.endLevel,
          );
    final chapter = kChapters[chapterIdx];
    final color = SvColors.chapter[chapterIdx];
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              isHidden
                  ? 'مرحلهٔ مخفی ${chapter.city}'
                  : '${chapter.city}، مرحلهٔ ${faNum(widget.levelIndex + 1)}',
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: CoinPill(coins: state.coins),
              ),
            ],
          ),
          body: Stack(
            children: [
              // Faded illustrated city scene behind the play area.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 340,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black, Colors.transparent],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: Opacity(
                    opacity: 0.34,
                    child: EnvImage(
                      envAsset: SvArt.envCity(chapterIdx),
                      fallbackAsset: SvArt.city(chapterIdx),
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
              ),
              const Positioned.fill(child: PatternBackdrop(opacity: 0.07)),
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                        children: [
                          _mascotRow(),
                          const SizedBox(height: 12),
                          _treasuryRow(color),
                          const SizedBox(height: 12),
                          _targets(color),
                          if (_foundExtras.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                const Text(
                                  'گنجینهٔ این مرحله:',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                for (final w in _foundExtras)
                                  Chip(
                                    label: Text(w),
                                    backgroundColor: const Color(0xFFFFF0D6),
                                    side: const BorderSide(
                                      color: SvColors.line,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    _bottomPanel(color),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _mascotRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Mascot(mood: _mood, size: 126),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: SvColors.card,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(SvRadius.md),
                topLeft: Radius.circular(SvRadius.md),
                bottomLeft: Radius.circular(SvRadius.md),
                bottomRight: Radius.circular(6),
              ),
              border: Border.all(color: SvColors.line),
              boxShadow: SvShadow.soft,
            ),
            child: Text(
              _message,
              style: const TextStyle(
                fontFamily: SvFonts.story,
                fontFamilyFallback: SvFonts.fallback,
                fontSize: 17.5,
                fontWeight: FontWeight.w700,
                height: 1.55,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _treasuryRow(Color color) {
    final total = _level.extras.length;
    final found = state.extrasFoundIn(widget.levelIndex);
    final secret = secretForLevel(widget.levelIndex);
    final secretFound =
        secret != null && state.secretsFound.contains(secret.chapterIndex);
    return Row(
      children: [
        Icon(Icons.diamond_rounded, size: 20, color: SvColors.goldDark),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            total == 0
                ? 'گنجینهٔ واژه‌ها: در این مرحله واژهٔ اضافه‌ای نیست.'
                : 'گنجینهٔ واژه‌ها: ${faNum(found)} از ${faNum(total)} واژهٔ اضافه پیدا شده',
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ),
        if (secret != null)
          Chip(
            avatar: Icon(
              secretFound
                  ? Icons.markunread_mailbox_rounded
                  : Icons.lock_rounded,
              size: 16,
              color: secretFound ? color : SvColors.inkSoft,
            ),
            label: Text(secretFound ? 'راز پیدا شد' : 'یک راز اینجاست'),
            backgroundColor: secretFound
                ? SvColors.tealSoft
                : const Color(0xFFFFF0D6),
            side: const BorderSide(color: SvColors.line),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }

  /// Amirza-style interlocking crossword board: words cross sharing
  /// letters; empty cells are glass tiles, found letters land gold
  /// with a staggered pop (the word "flies" into its slots).
  Widget _targets(Color color) {
    final layout = _crossword;
    return Stack(
      alignment: Alignment.center,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cell = (constraints.maxWidth / layout.cols)
                .clamp(28.0, 48.0);
            final w = cell * layout.cols;
            final h = cell * layout.rows;
            return Center(
              child: SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    for (final entry in layout.cells.entries)
                      Positioned(
                        // RTL board: col 0 is the rightmost column.
                        right: entry.key.$2 * cell,
                        top: entry.key.$1 * cell,
                        width: cell,
                        height: cell,
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: _crossCell(entry.value, color),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        if (_showBurst)
          Positioned.fill(
            child: Center(child: Burst(key: ValueKey(_burstKey), size: 240)),
          ),
      ],
    );
  }

  Widget _crossCell(CrosswordCell cell, Color color) {
    final foundWord = cell.words.any(_foundTargets.contains);
    var hinted = false;
    if (!foundWord) {
      for (final w in cell.words) {
        final placement = _crossword.placements[w]!;
        final idx = placement.indexOf(cell);
        if ((_revealed[w] ?? const <int>{}).contains(idx)) hinted = true;
      }
    }
    final show = foundWord || hinted;
    // Stagger pop by position inside its word.
    final order = cell.words.isEmpty
        ? 0
        : _crossword.placements[cell.words.first]!.indexOf(cell);
    return TweenAnimationBuilder<double>(
      key: ValueKey('cell-${cell.row}-${cell.col}-$foundWord-$hinted'),
      tween: Tween(begin: show ? 0.3 : 1, end: 1),
      duration: Duration(milliseconds: 380 + order * 90),
      curve: Curves.elasticOut,
      builder: (context, v, child) =>
          Transform.scale(scale: v.clamp(0, 1.15), child: child),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: foundWord
              ? const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF8A5A33), Color(0xFF5E3B1E)],
                )
              : hinted
              ? const LinearGradient(
                  colors: [Color(0xFFFFF6E0), Color(0xFFFFE3AE)],
                )
              : LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.42),
                    Colors.white.withValues(alpha: 0.16),
                  ],
                ),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: foundWord
                ? SvColors.goldDark
                : hinted
                ? SvColors.goldDark
                : Colors.white.withValues(alpha: 0.75),
            width: foundWord ? 1.8 : 1.3,
          ),
          boxShadow: foundWord
              ? [
                  BoxShadow(
                    color: SvColors.gold.withValues(alpha: 0.5),
                    blurRadius: 9,
                    offset: const Offset(0, 3),
                  ),
                ]
              : SvShadow.soft,
        ),
        child: Text(
          show ? cell.letter : '',
          style: TextStyle(
            fontFamily: SvFonts.display,
            fontFamilyFallback: SvFonts.fallback,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: foundWord ? const Color(0xFFFFC85C) : SvColors.goldDark,
            shadows: foundWord
                ? const [Shadow(color: Color(0x88000000), blurRadius: 3)]
                : null,
          ),
        ),
      ),
    );
  }

  Widget _bottomPanel(Color color) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: const BoxDecoration(
        color: SvColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(SvRadius.lg)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A5C4322),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Current word, shakes gently on a wrong guess.
          AnimatedBuilder(
            animation: _shake,
            builder: (context, child) {
              final dx =
                  math.sin(_shake.value * math.pi * 4) * 7 * (1 - _shake.value);
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: Container(
              height: 56,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: SvColors.paper,
                borderRadius: BorderRadius.circular(SvRadius.pill),
                border: Border.all(color: SvColors.line),
              ),
              child: Text(
                _currentWord.isEmpty
                    ? 'واژه‌ات اینجا ساخته می‌شود'
                    : _currentWord,
                style: TextStyle(
                  fontFamily: SvFonts.display,
                  fontFamilyFallback: SvFonts.fallback,
                  fontSize: _currentWord.isEmpty ? 15 : 26,
                  fontWeight: FontWeight.w900,
                  color: _currentWord.isEmpty
                      ? SvColors.inkSoft
                      : SvColors.tealDark,
                  letterSpacing: _currentWord.isEmpty ? 0 : 2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 720),
            curve: Curves.easeOutBack,
            builder: (context, v, child) => Transform.translate(
              offset: Offset(0, 64 * (1 - v)),
              child: Opacity(opacity: v.clamp(0, 1), child: child),
            ),
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                _LetterWheel(
                  letters: [for (final i in _trayOrder) _level.letters[i]],
                  selected: _selected,
                  color: color,
                  onTapPos: _tapLetter,
                  onSwipePos: (pos) {
                    if (!_selected.contains(pos)) {
                      SvAudio.instance.sfx('tile', gain: 0.55);
                      setState(() => _selected.add(pos));
                    }
                  },
                  onBacktrack: () {
                    if (_selected.isNotEmpty) {
                      setState(() => _selected.removeLast());
                    }
                  },
                  onSwipeEnd: _swipeEnd,
                ),
                // Chapter host standing large beside the tray, reacting.
                Positioned(
                  right: -16,
                  bottom: -8,
                  child: IgnorePointer(
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 320),
                      scale: _mood == MascotMood.happy ? 1.07 : 1,
                      curve: Curves.easeOutBack,
                      alignment: Alignment.bottomCenter,
                      child: RiggedCharacter(
                        config: rigHost(
                          kChapterHosts[_chapterIndex].sprite
                              .split('/')[2],
                        ),
                        state: _mood == MascotMood.happy
                            ? RigState.celebrate
                            : RigState.idle,
                        talking: _mood == MascotMood.happy,
                        height: 168,
                      ),
                    ),
                  ),
                ),
                // Minimal corner icons only — no button bars.
                Positioned(
                  left: 0,
                  top: 0,
                  child: _cornerIcon(
                    icon: Icons.shuffle_rounded,
                    label: 'بر بزن',
                    onTap: _shuffle,
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Column(
                    children: [
                      _cornerIcon(
                        icon: Icons.lightbulb_outline_rounded,
                        label: 'راهنمای حرف، ${faNum(kHintLetterCost)} سکه',
                        onTap: _hintLetter,
                      ),
                      const SizedBox(height: 8),
                      _cornerIcon(
                        icon: Icons.auto_awesome_rounded,
                        label: 'راهنمای واژه، ${faNum(kHintWordCost)} سکه',
                        onTap: _hintWord,
                      ),
                    ],
                  ),
                ),
                // Extra-words pot (treasury) at the tray's other side.
                Positioned(
                  left: 0,
                  bottom: 6,
                  child: IgnorePointer(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/items/coin_pouch.webp', height: 54),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: SvColors.tealDark,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: SvColors.gold),
                          ),
                          child: Text(
                            faNum(_foundExtras.length),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cornerIcon({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: label,
      child: Material(
        color: SvColors.card.withValues(alpha: 0.92),
        shape: const CircleBorder(
          side: BorderSide(color: SvColors.line),
        ),
        elevation: 2,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 21, color: SvColors.tealDark),
          ),
        ),
      ),
    );
  }
}

class WinScreen extends StatelessWidget {
  final GameState state;
  final int levelIndex;
  final int stars;
  final int coinsAwarded;
  final int extrasFound;
  const WinScreen({
    super.key,
    required this.state,
    required this.levelIndex,
    required this.stars,
    required this.coinsAwarded,
    required this.extrasFound,
  });

  @override
  Widget build(BuildContext context) {
    final hasNext = levelIndex + 1 < kLevels.length;
    final nextChapter =
        hasNext && kChapters.any((c) => c.startLevel == levelIndex + 1);
    final chapterIdx = levelIndex >= kLevels.length
        ? levelIndex - kLevels.length
        : kChapters.indexWhere(
            (c) => levelIndex >= c.startLevel && levelIndex < c.endLevel,
          );
    final nextHost = nextChapter && chapterIdx + 1 < kChapterHosts.length
        ? kChapterHosts[chapterIdx + 1]
        : null;
    return Scaffold(
      body: Stack(
        children: [
          // Illustrated city celebration backdrop.
          Positioned.fill(
            child: Opacity(
              opacity: 0.30,
              child: EnvImage(
                envAsset: SvArt.envCity(chapterIdx),
                fallbackAsset: SvArt.city(chapterIdx),
              ),
            ),
          ),
          const Positioned.fill(child: PatternBackdrop(opacity: 0.08)),
          const Positioned.fill(child: ConfettiFall()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: Column(
                children: [
                  const Spacer(),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Burst(size: 300, count: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const AliveSprite(
                            assets: [SvArt.catWave, SvArt.catStretch],
                            height: 104,
                            energy: 2,
                          ),
                          if (nextChapter) ...[
                            const Mascot(mood: MascotMood.happy, size: 118),
                            const RewardChest(size: 150),
                          ] else
                            const Mascot(mood: MascotMood.happy, size: 158),
                          const AliveSprite(
                            assets: [SvArt.camelJump, SvArt.camelWalk],
                            height: 104,
                            phase: 0.5,
                            energy: 2,
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (nextHost != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            Color(0xFF3A2E22),
                            BlendMode.srcIn,
                          ),
                          child: Image.asset(nextHost.sprite, height: 64),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'میزبان شهر بعدی در سایه منتظر است...',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  const Text(
                    'سفر واژه‌ها',
                    style: TextStyle(
                      color: SvColors.tealDark,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    nextChapter
                        ? 'شهر تمام شد؛ صندوق سکه باز شد!'
                        : levelIndex >= kLevels.length
                        ? 'مرحلهٔ مخفی تمام شد!'
                        : 'مرحله تمام شد!',
                    style: Theme.of(context).textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    nextChapter
                        ? kChapterStories[kChapters.indexWhere(
                                (c) => c.endLevel == levelIndex + 1,
                              )]
                              .cliffhanger
                        : SvComedy.winLines[levelIndex %
                              SvComedy.winLines.length],
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 22),
                  _AnimatedStars(stars: stars),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CoinPill(coins: state.coins),
                      if (coinsAwarded > 0) ...[
                        const SizedBox(width: 10),
                        Chip(
                          avatar: const CoinIcon(size: 18),
                          label: CountUpCoins(from: 0, to: coinsAwarded),
                          backgroundColor: const Color(0xFFFFF0D6),
                          side: const BorderSide(color: SvColors.line),
                        ),
                      ],
                      if (extrasFound > 0) ...[
                        const SizedBox(width: 10),
                        Chip(
                          label: Text('${faNum(extrasFound)} واژهٔ اضافه'),
                          backgroundColor: SvColors.tealSoft,
                          side: const BorderSide(color: SvColors.line),
                        ),
                      ],
                    ],
                  ),
                  const Spacer(),
                  if (hasNext)
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        svRoute(
                          GameScreen(state: state, levelIndex: levelIndex + 1),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: SvColors.terra,
                        minimumSize: const Size.fromHeight(58),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: Text(
                        nextChapter ? 'ادامهٔ داستان' : 'مرحلهٔ بعدی',
                      ),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      final line = pickReaction(ReactionEvent.levelWin);
                      state.recordMoment(ReactionEvent.levelWin, line);
                      showShareCard(
                        context,
                        ShareCardData(
                          headline: 'مرحله‌ای از سفر واژه‌ها را تمام کردم!',
                          speaker: line.speaker,
                          line: line.line,
                        ),
                        state: state,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('اشتراک این لحظه'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    icon: const Icon(Icons.map_rounded),
                    label: const Text('برگشت به نقشهٔ سفر'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedStars extends StatelessWidget {
  final int stars;
  const _AnimatedStars({required this.stars});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 450 + i * 220),
            curve: Curves.elasticOut,
            builder: (context, v, child) =>
                Transform.scale(scale: v, child: child),
            child: Icon(
              i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
              size: i == 1 ? 62 : 48,
              color: i < stars ? SvColors.goldDark : const Color(0xFFD8C9A8),
            ),
          ),
      ],
    );
  }
}

/// Circular letter wheel: connect letters by dragging a finger across
/// them (drawn glowing trail, letter pop, backtrack by retracing), or
/// tap letters one by one. Core word-game feel, Amirza-style input with
/// our own illustrated tiles.
class _LetterWheel extends StatefulWidget {
  final List<String> letters;
  final List<int> selected;
  final Color color;
  final void Function(int pos) onTapPos;
  final void Function(int pos) onSwipePos;
  final VoidCallback onBacktrack;
  final VoidCallback onSwipeEnd;
  const _LetterWheel({
    required this.letters,
    required this.selected,
    required this.color,
    required this.onTapPos,
    required this.onSwipePos,
    required this.onBacktrack,
    required this.onSwipeEnd,
  });

  @override
  State<_LetterWheel> createState() => _LetterWheelState();
}

class _LetterWheelState extends State<_LetterWheel> {
  static const double _diameter = 326;
  Offset? _finger;
  bool _swiping = false;
  Offset? _panStart;
  bool _panMoved = false;

  List<Offset> get _centers {
    final n = widget.letters.length;
    const center = Offset(_diameter / 2, _diameter / 2);
    final radius = n <= 4 ? 84.0 : 112.0;
    return [
      for (var i = 0; i < n; i++)
        center +
            Offset(
              math.cos(-math.pi / 2 + i * 2 * math.pi / n) * radius,
              math.sin(-math.pi / 2 + i * 2 * math.pi / n) * radius,
            ),
    ];
  }

  int? _hitTest(Offset local) {
    final centers = _centers;
    for (var i = 0; i < centers.length; i++) {
      if ((local - centers[i]).distance < 48) return i;
    }
    return null;
  }

  void _handleDrag(Offset local) {
    setState(() => _finger = local);
    final pos = _hitTest(local);
    if (pos == null) return;
    final selected = widget.selected;
    if (selected.length >= 2 && pos == selected[selected.length - 2]) {
      widget.onBacktrack(); // retraced to previous letter: undo last
    } else if (!selected.contains(pos)) {
      widget.onSwipePos(pos);
    }
  }

  @override
  Widget build(BuildContext context) {
    final centers = _centers;
    return Center(
      child: SizedBox(
        width: _diameter,
        height: _diameter,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            final pos = _hitTest(details.localPosition);
            if (pos != null) widget.onTapPos(pos);
          },
          onPanStart: (details) {
            _swiping = true;
            _panStart = details.localPosition;
            _panMoved = false;
            _handleDrag(details.localPosition);
          },
          onPanUpdate: (details) {
            if (_panStart != null &&
                (details.localPosition - _panStart!).distance > 24) {
              _panMoved = true;
            }
            _handleDrag(details.localPosition);
          },
          onPanEnd: (_) {
            setState(() {
              _finger = null;
              _swiping = false;
            });
            // A tap is not a swipe: only a real drag submits/clears.
            if (_panMoved) widget.onSwipeEnd();
          },
          onPanCancel: () {
            setState(() {
              _finger = null;
              _swiping = false;
            });
            if (_panMoved) widget.onSwipeEnd();
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Big ornate copper tray plate under the letters.
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      center: Alignment(-0.35, -0.4),
                      colors: [
                        Color(0xFF4A5568),
                        Color(0xFF2E3748),
                        Color(0xFF1C2432),
                      ],
                      stops: [0, 0.62, 1],
                    ),
                    border: Border.all(
                      color: const Color(0xFF8A97AB),
                      width: 3,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 18,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: Container(
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      center: Alignment(-0.3, -0.35),
                      colors: [Color(0xFF39445A), Color(0xFF232C3E)],
                    ),
                    border: Border.all(
                      color: const Color(0xFF5A6B84),
                      width: 2,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Container(
                  margin: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0x66E8B878),
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              // Glowing swipe trail.
              Positioned.fill(
                child: CustomPaint(
                  painter: _TrailPainter(
                    centers: centers,
                    selected: widget.selected,
                    finger: _swiping ? _finger : null,
                    color: widget.color,
                  ),
                ),
              ),
              for (var pos = 0; pos < widget.letters.length; pos++)
                Positioned(
                  left: centers[pos].dx - 38,
                  top: centers[pos].dy - 38,
                  child: _tile(pos),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(int pos) {
    final order = widget.selected.indexOf(pos);
    final selected = order >= 0;
    // Free golden 3D letter directly on the dark tray — no tile/box
    // behind it (owner order 2026-12-26).
    return Semantics(
      button: true,
      label: widget.letters[pos],
      child: AnimatedScale(
        key: ValueKey('letter-tile-$pos'),
        scale: selected ? 1.22 : 1.0,
        duration: const Duration(milliseconds: 170),
        curve: Curves.easeOutBack,
        child: SizedBox(
          width: 76,
          height: 76,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (selected)
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        SvColors.gold.withValues(alpha: 0.45),
                        SvColors.gold.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              // 3D extrusion shadow layers.
              for (final dy in [3.5, 2.2])
                Transform.translate(
                  offset: Offset(0, dy),
                  child: Text(
                    widget.letters[pos],
                    style: TextStyle(
                      fontFamily: SvFonts.display,
                      fontFamilyFallback: SvFonts.fallback,
                      fontSize: 50,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF6E3B00),
                    ),
                  ),
                ),
              ShaderMask(
                shaderCallback: (rect) => LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: selected
                      ? const [
                          Color(0xFFFFF3C4),
                          Color(0xFFFFC85C),
                          Color(0xFFF08A24),
                        ]
                      : const [
                          Color(0xFFFFE3AE),
                          Color(0xFFF6B73C),
                          Color(0xFFC97E14),
                        ],
                ).createShader(rect),
                child: Text(
                  widget.letters[pos],
                  style: const TextStyle(
                    fontFamily: SvFonts.display,
                    fontFamilyFallback: SvFonts.fallback,
                    fontSize: 50,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    shadows: [
                      Shadow(color: Color(0x66000000), blurRadius: 5),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  final List<Offset> centers;
  final List<int> selected;
  final Offset? finger;
  final Color color;
  const _TrailPainter({
    required this.centers,
    required this.selected,
    required this.finger,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (selected.isEmpty) return;
    final points = [for (final pos in selected) centers[pos]];
    if (finger != null) points.add(finger!);
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final pt in points.skip(1)) {
      path.lineTo(pt.dx, pt.dy);
    }
    // Glow underlay + bright core.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = SvColors.gold.withValues(alpha: 0.4),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _TrailPainter old) =>
      old.selected != selected || old.finger != finger;
}

/// Animated coin chest for chapter completion: lid springs open, coins
/// and light burst out. Original code-drawn art.
class TreasureChest extends StatefulWidget {
  final double size;
  const TreasureChest({super.key, this.size = 190});

  @override
  State<TreasureChest> createState() => _TreasureChestState();
}

class _TreasureChestState extends State<TreasureChest>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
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
      height: widget.size * 0.92,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _ChestPainter(
            t: reduceMotion
                ? 1
                : Curves.easeOutBack.transform(_c.value.clamp(0, 1)),
          ),
        ),
      ),
    );
  }
}

class _ChestPainter extends CustomPainter {
  final double t; // 0 closed .. 1 open
  const _ChestPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final bodyTop = h * 0.46;
    final bodyRect = Rect.fromLTWH(w * 0.14, bodyTop, w * 0.72, h * 0.46);
    const wood = Color(0xFF8D5A33);
    const woodDark = Color(0xFF6E4425);
    const gold = SvColors.gold;

    // Light rays from inside.
    if (t > 0.15) {
      final ray = Paint()
        ..color = gold.withValues(alpha: 0.30 * t)
        ..style = PaintingStyle.fill;
      for (var i = 0; i < 7; i++) {
        final a = -math.pi / 2 + (i - 3) * 0.34;
        final len = h * (0.34 + (i.isEven ? 0.1 : 0)) * t;
        final tip = Offset(cx + math.cos(a) * len, bodyTop + math.sin(a) * len);
        final path = Path()
          ..moveTo(cx - 7, bodyTop)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo(cx + 7, bodyTop)
          ..close();
        canvas.drawPath(path, ray);
      }
    }

    // Coins piled inside.
    if (t > 0.05) {
      for (var i = 0; i < 9; i++) {
        final x = cx + (i - 4) * w * 0.068;
        final y = bodyTop - h * 0.035 - (i.isEven ? h * 0.035 : 0) * t;
        canvas.drawCircle(Offset(x, y), w * 0.045, Paint()..color = gold);
        canvas.drawCircle(
          Offset(x, y),
          w * 0.045,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = SvColors.goldDark,
        );
        canvas.drawCircle(
          Offset(x - w * 0.014, y - w * 0.014),
          w * 0.012,
          Paint()..color = Colors.white.withValues(alpha: 0.85),
        );
      }
    }

    // Lid, rotating open around its back-left hinge.
    canvas.save();
    canvas.translate(w * 0.14, bodyTop);
    canvas.rotate(-0.95 * t);
    final lidRect = Rect.fromLTWH(0, -h * 0.30, w * 0.72, h * 0.30);
    final lid = Path()
      ..moveTo(0, 0)
      ..lineTo(0, -h * 0.10)
      ..quadraticBezierTo(w * 0.36, -h * 0.42, w * 0.72, -h * 0.10)
      ..lineTo(w * 0.72, 0)
      ..close();
    canvas.drawPath(
      lid,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFA06A3B), wood],
        ).createShader(lidRect),
    );
    // Lid bands + studs.
    for (final fx in [0.10, 0.46, 0.82]) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.72 * fx, -h * 0.24, w * 0.045, h * 0.24),
        Paint()..color = SvColors.goldDark,
      );
    }
    canvas.restore();

    // Body with plank shading.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        bodyRect,
        bottomLeft: Radius.circular(w * 0.05),
        bottomRight: Radius.circular(w * 0.05),
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [wood, woodDark],
        ).createShader(bodyRect),
    );
    final plank = Paint()
      ..color = woodDark.withValues(alpha: 0.55)
      ..strokeWidth = 2;
    for (var i = 1; i < 4; i++) {
      final y = bodyTop + bodyRect.height * i / 4;
      canvas.drawLine(
        Offset(bodyRect.left + 4, y),
        Offset(bodyRect.right - 4, y),
        plank,
      );
    }
    // Gold bands + corner studs.
    for (final fx in [0.06, 0.47, 0.88]) {
      canvas.drawRect(
        Rect.fromLTWH(
          bodyRect.left + bodyRect.width * fx,
          bodyTop,
          w * 0.045,
          bodyRect.height,
        ),
        Paint()..color = SvColors.goldDark,
      );
    }
    // Lock plate.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, bodyTop + h * 0.07),
          width: w * 0.15,
          height: h * 0.16,
        ),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = gold,
    );
    canvas.drawCircle(
      Offset(cx, bodyTop + h * 0.055),
      w * 0.028,
      Paint()..color = woodDark,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(cx, bodyTop + h * 0.10),
        width: w * 0.022,
        height: h * 0.05,
      ),
      Paint()..color = woodDark,
    );
    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.955),
        width: w * 0.78,
        height: h * 0.06,
      ),
      Paint()..color = const Color(0xFF5C4322).withValues(alpha: 0.25),
    );
  }

  @override
  bool shouldRepaint(covariant _ChestPainter old) => old.t != t;
}
