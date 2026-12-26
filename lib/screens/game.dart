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

  Widget _targets(Color color) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          children: [
            for (var ti = 0; ti < _level.targets.length; ti++) ...[
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 480 + ti * 130),
                curve: Curves.easeOutBack,
                builder: (context, v, child) => Transform.translate(
                  offset: Offset(0, 26 * (1 - v)),
                  child: Opacity(opacity: v.clamp(0, 1), child: child),
                ),
                child: _targetRow(_level.targets[ti], color),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
        if (_showBurst)
          Positioned.fill(
            child: Center(child: Burst(key: ValueKey(_burstKey), size: 240)),
          ),
      ],
    );
  }

  Widget _targetRow(String word, Color color) {
    final found = _foundTargets.contains(word);
    final revealed = _revealed[word] ?? const <int>{};
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: found ? SvColors.tealSoft : SvColors.card,
        borderRadius: BorderRadius.circular(SvRadius.md),
        border: Border.all(color: found ? color : SvColors.line),
        boxShadow: SvShadow.soft,
      ),
      child: Row(
        children: [
          Icon(
            found ? Icons.check_circle_rounded : Icons.flag_outlined,
            color: found ? color : const Color(0xFFC9BBA0),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < word.length; i++)
                  _slot(
                    i,
                    found || revealed.contains(i) ? word[i] : null,
                    found: found,
                    hinted: !found && revealed.contains(i),
                    color: color,
                  ),
              ],
            ),
          ),
          Text(
            '${faNum(word.length)} حرف',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _slot(
    int index,
    String? letter, {
    required bool found,
    required bool hinted,
    required Color color,
  }) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('slot-$index-$letter-$found-$hinted'),
      tween: Tween(begin: letter == null ? 1 : 0.55, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.elasticOut,
      builder: (context, v, child) => Transform.scale(scale: v, child: child),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 40,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: found
              ? LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [color, Color.lerp(color, Colors.black, 0.22)!],
                )
              : hinted
              ? const LinearGradient(
                  colors: [Color(0xFFFFF6E0), Color(0xFFFFE3AE)],
                )
              : const LinearGradient(colors: [Colors.white, SvColors.paper]),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: found
                ? SvColors.goldDark
                : (hinted ? SvColors.goldDark : SvColors.line),
            width: found ? 1.8 : 1.4,
          ),
          boxShadow: found
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.45),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : SvShadow.soft,
        ),
        child: Text(
          letter ?? '',
          style: TextStyle(
            fontFamily: SvFonts.display,
            fontFamilyFallback: SvFonts.fallback,
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: found ? Colors.white : SvColors.goldDark,
            shadows: found
                ? const [Shadow(color: Color(0x55000000), blurRadius: 3)]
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
                        height: 168,
                      ),
                    ),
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
          const SizedBox(height: 8),
          Row(
            children: [
              _toolButton(
                icon: Icons.shuffle_rounded,
                label: 'بر بزن',
                onTap: _shuffle,
              ),
              const SizedBox(width: 10),
              _toolButton(
                icon: Icons.backspace_outlined,
                label: 'پاک کن',
                onTap: _selected.isEmpty
                    ? null
                    : () => setState(() => _selected.removeLast()),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _selected.isEmpty ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: SvColors.terra,
                  ),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('ثبت واژه'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _hintLetter,
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 20),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('راهنمای حرف، ${faNum(kHintLetterCost)} سکه'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _hintWord,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('راهنمای واژه، ${faNum(kHintWordCost)} سکه'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toolButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    return Tooltip(
      message: label,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(54, 54),
        ),
        child: Icon(icon, size: 23),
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
  const _LetterWheel({
    required this.letters,
    required this.selected,
    required this.color,
    required this.onTapPos,
    required this.onSwipePos,
    required this.onBacktrack,
  });

  @override
  State<_LetterWheel> createState() => _LetterWheelState();
}

class _LetterWheelState extends State<_LetterWheel> {
  static const double _diameter = 264;
  Offset? _finger;
  bool _swiping = false;

  List<Offset> get _centers {
    final n = widget.letters.length;
    const center = Offset(_diameter / 2, _diameter / 2);
    final radius = n <= 4 ? 66.0 : 88.0;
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
      if ((local - centers[i]).distance < 40) return i;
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
          onTapUp: (details) {
            final pos = _hitTest(details.localPosition);
            if (pos != null) widget.onTapPos(pos);
          },
          onPanStart: (details) {
            _swiping = true;
            _handleDrag(details.localPosition);
          },
          onPanUpdate: (details) => _handleDrag(details.localPosition),
          onPanEnd: (_) => setState(() {
            _finger = null;
            _swiping = false;
          }),
          onPanCancel: () => setState(() {
            _finger = null;
            _swiping = false;
          }),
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
                        Color(0xFFF0C08A),
                        Color(0xFFC47B4A),
                        Color(0xFF8A4E2A),
                      ],
                      stops: [0, 0.62, 1],
                    ),
                    border: Border.all(
                      color: const Color(0xFF6E3B1E),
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
                      colors: [Color(0xFF5A4632), Color(0xFF3E2F22)],
                    ),
                    border: Border.all(
                      color: const Color(0xFFE8B878),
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
                  left: centers[pos].dx - 31,
                  top: centers[pos].dy - 31,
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
    return Semantics(
      button: true,
      label: widget.letters[pos],
      child: AnimatedScale(
        key: ValueKey('letter-tile-$pos'),
        scale: selected ? 1.14 : 1.0,
        duration: const Duration(milliseconds: 170),
        curve: Curves.easeOutBack,
        child: Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                selected
                    ? 'assets/tiles/tile_gold.webp'
                    : 'assets/tiles/tile_wood.webp',
              ),
              fit: BoxFit.contain,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? const Color(0x66F6B73C)
                    : const Color(0x1A5C4322),
                blurRadius: selected ? 14 : 8,
                offset: const Offset(0, 4),
                spreadRadius: -6,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                widget.letters[pos],
                style: TextStyle(
                  fontFamily: SvFonts.display,
                  fontFamilyFallback: SvFonts.fallback,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: selected
                      ? const Color(0xFF4A2A00)
                      : const Color(0xFFFFF6DC),
                  shadows: selected
                      ? const [Shadow(color: Color(0x66FFFFFF), blurRadius: 2)]
                      : const [
                          Shadow(color: Color(0xCC000000), blurRadius: 4),
                          Shadow(
                            color: Color(0x99000000),
                            offset: Offset(0, 1.5),
                          ),
                        ],
                ),
              ),
              if (selected)
                Positioned(
                  top: -7,
                  left: -7,
                  child: Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: SvColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      faNum(order + 1),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF6B4A00),
                        height: 1,
                      ),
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
