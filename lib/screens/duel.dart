import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/dictionary.dart';
import '../data/levels.dart';
import '../game_logic.dart';
import '../rewards.dart';
import '../services/duel.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Composed player avatar from the owner's avatar-parts sheet:
/// outfit + face + hat composed inside the chosen ornate frame,
/// with a warm scene disc behind. Live preview everywhere it shows.
class PlayerAvatar extends StatelessWidget {
  final GameState state;
  final double size;
  const PlayerAvatar({super.key, required this.state, this.size = 64});

  static String part(String kind, int i) =>
      'assets/avatar/${kind}_${i.clamp(0, 3)}.webp';

  @override
  Widget build(BuildContext context) {
    final s = size;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Scene disc.
          Container(
            width: s * 0.82,
            height: s * 0.82,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFBFE3DE), Color(0xFFFFE3AE)],
              ),
            ),
          ),
          ClipOval(
            child: SizedBox(
              width: s * 0.82,
              height: s * 0.82,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  // Outfit (torso) at the bottom.
                  Positioned(
                    bottom: -s * 0.16,
                    child: Image.asset(
                      part('outfit', state.avatarOutfit),
                      width: s * 0.72,
                      fit: BoxFit.contain,
                    ),
                  ),
                  // Face above the outfit collar.
                  Positioned(
                    top: s * 0.10,
                    child: Image.asset(
                      part('face', state.avatarFace),
                      width: s * 0.52,
                      fit: BoxFit.contain,
                    ),
                  ),
                  // Hat over the top of the head.
                  Positioned(
                    top: s * 0.015,
                    child: Image.asset(
                      part('hat', state.avatarHat),
                      width: s * (state.avatarHat == 3 ? 0.62 : 0.56),
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Ornate frame on top.
          Image.asset(
            part('frame', state.avatarFrame),
            width: s,
            height: s,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

/// Profile: name + real avatar creator (face/hat/outfit/frame parts
/// with live preview, persisted in GameState).
class ProfileScreen extends StatefulWidget {
  final GameState state;
  const ProfileScreen({super.key, required this.state});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.state.playerName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Widget _partRow({
    required String title,
    required String kind,
    required int selected,
    required ValueChanged<int> onPick,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              InkWell(
                onTap: () => onPick(i),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: selected == i
                        ? const Color(0xFFFFF0D6)
                        : SvColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected == i ? SvColors.terra : SvColors.line,
                      width: selected == i ? 3 : 1.4,
                    ),
                    boxShadow: SvShadow.soft,
                  ),
                  child: Image.asset(
                    PlayerAvatar.part(kind, i),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              if (i < 3) const SizedBox(width: 10),
            ],
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('پروفایل من')),
        body: Stack(
          children: [
            const Positioned.fill(child: PatternBackdrop(opacity: 0.10)),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(
                      'avatar-${state.avatarFace}-${state.avatarHat}-'
                      '${state.avatarOutfit}-${state.avatarFrame}',
                    ),
                    tween: Tween(begin: 0.9, end: 1),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    builder: (context, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: PlayerAvatar(state: state, size: 176),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    state.playerName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'بردهای رقابت: ${faNum(state.duelWins)}، '
                    'بهترین امتیاز: ${faNum(state.duelBestScore)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: _name,
                  maxLength: 24,
                  decoration: const InputDecoration(
                    labelText: 'نام مسافر',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (v) => state.saveProfile(name: v),
                ),
                FilledButton(
                  onPressed: () => state.saveProfile(name: _name.text),
                  child: const Text('ذخیرهٔ نام'),
                ),
                const SizedBox(height: 24),
                _partRow(
                  title: 'صورت',
                  kind: 'face',
                  selected: state.avatarFace,
                  onPick: (i) => state.saveProfile(face: i),
                ),
                _partRow(
                  title: 'کلاه',
                  kind: 'hat',
                  selected: state.avatarHat,
                  onPick: (i) => state.saveProfile(hat: i),
                ),
                _partRow(
                  title: 'لباس',
                  kind: 'outfit',
                  selected: state.avatarOutfit,
                  onPick: (i) => state.saveProfile(outfit: i),
                ),
                _partRow(
                  title: 'قاب',
                  kind: 'frame',
                  selected: state.avatarFrame,
                  onPick: (i) => state.saveProfile(frame: i),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Timed duel: escalating tiers, score by words/speed, prize tiers,
/// async challenge codes. Live online activates with the game server;
/// the UI says so honestly instead of faking opponents.
class DuelScreen extends StatefulWidget {
  final GameState state;

  /// Tier to open on (0 = رقابت زمانی, last = «استاد واژه‌ها»).
  final int initialTier;
  const DuelScreen({super.key, required this.state, this.initialTier = 0});

  @override
  State<DuelScreen> createState() => _DuelScreenState();
}

class _DuelScreenState extends State<DuelScreen> {
  final _service = const LocalDuelService();
  late int _tierIndex = widget.initialTier.clamp(0, kDuelTiers.length - 1);
  bool _playing = false;
  int _secondsLeft = 0;
  int _score = 0;
  List<String> _letters = [];
  final List<int> _selected = [];
  final Set<String> _found = {};
  Timer? _timer;
  DuelChallenge? _opponent;
  String? _message;
  int? _prize;
  bool? _won;
  final _codeController = TextEditingController();

  DuelTier get _tier => kDuelTiers[_tierIndex];
  int get _target => _opponent?.score ?? _tier.targetScore;

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _start() {
    final rnd = math.Random();
    final level =
        kLevels[_tier.minLevel +
            rnd.nextInt(_tier.maxLevel - _tier.minLevel + 1)];
    setState(() {
      _playing = true;
      _secondsLeft = _tier.seconds;
      _score = 0;
      _found.clear();
      _selected.clear();
      _letters = level.letters.split('')..shuffle(rnd);
      _message = null;
      _prize = null;
      _won = null;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) _finish();
    });
  }

  void _finish() {
    _timer?.cancel();
    final won = _score >= _target;
    final prize = widget.state.recordDuel(score: _score, won: won);
    setState(() {
      _playing = false;
      _won = won;
      _prize = prize;
    });
    if (won) HapticFeedback.mediumImpact();
  }

  String get _current => _selected.map((i) => _letters[i]).join();

  void _submit() {
    final word = _current;
    if (word.length < 2) return;
    if (_found.contains(word)) {
      setState(() => _message = '«$word» را قبلاً ساخته‌ای.');
      return;
    }
    if (!kDictionarySet.contains(word)) {
      setState(() {
        _message = '«$word» در واژه‌نامه نیست.';
        _selected.clear();
      });
      return;
    }
    final gained = word.length * word.length * 10;
    setState(() {
      _found.add(word);
      _score += gained;
      _selected.clear();
      _message = '«$word» +${faNum(gained)} امتیاز';
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return Scaffold(
      appBar: AppBar(title: const Text('رقابت زمانی')),
      body: Stack(
        children: [
          const Positioned.fill(child: PatternBackdrop(opacity: 0.10)),
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  PlayerAvatar(state: state, size: 58),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.playerName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          'بردها: ${faNum(state.duelWins)}، '
                          'بهترین امتیاز: ${faNum(state.duelBestScore)}، '
                          'زنجیره: ${faNum(state.duelStreak)}',
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'پروفایل من',
                    icon: const Icon(Icons.person_rounded),
                    onPressed: () => Navigator.of(
                      context,
                    ).push(svRoute(ProfileScreen(state: state))),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Image.asset('assets/icons/flame.webp', height: 40),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'رقابت زندهٔ آنلاین با راه‌اندازی سرور بازی فعال '
                          'می‌شود. فعلاً با هدف امتیاز و کد چالش دوستانت '
                          'رقابت کن؛ جایزه و افتخار واقعی است.',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  for (var i = 0; i < kDuelTiers.length; i++)
                    ChoiceChip(
                      label: Text(
                        '${kDuelTiers[i].name}، ${faNum(kDuelTiers[i].seconds)} ثانیه',
                      ),
                      selected: _tierIndex == i,
                      onSelected: _playing
                          ? null
                          : (_) => setState(() => _tierIndex = i),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _opponent != null
                    ? 'حریف: ${_opponent!.playerName} با امتیاز ${faNum(_opponent!.score)}'
                    : 'هدف این مرحله: ${faNum(_tier.targetScore)} امتیاز',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              if (_playing) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'زمان: ${faNum(_secondsLeft)}',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: _secondsLeft <= 10
                                ? SvColors.terra
                                : SvColors.tealDark,
                          ),
                    ),
                    Text(
                      'امتیاز: ${faNum(_score)} از ${faNum(_target)}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (_score / _target).clamp(0.0, 1.0),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(99),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0D6),
                    borderRadius: BorderRadius.circular(SvRadius.md),
                    border: Border.all(color: SvColors.line),
                  ),
                  child: Text(
                    _current.isEmpty ? 'واژه بساز' : _current,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < _letters.length; i++)
                      InkWell(
                        onTap: () => setState(() {
                          if (_selected.contains(i)) {
                            _selected.remove(i);
                          } else {
                            _selected.add(i);
                          }
                        }),
                        child: Container(
                          width: 58,
                          height: 58,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                _selected.contains(i)
                                    ? 'assets/tiles/tile_gold.webp'
                                    : 'assets/tiles/tile_wood.webp',
                              ),
                              fit: BoxFit.contain,
                            ),
                          ),
                          child: Text(
                            _letters[i],
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFFFFF3D6),
                              shadows: [
                                Shadow(color: Color(0x99000000), blurRadius: 3),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _submit,
                        child: const Text('ثبت واژه'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () => setState(_selected.clear),
                      child: const Text('پاک کن'),
                    ),
                  ],
                ),
              ] else ...[
                if (_won != null) ...[
                  Center(
                    child: _won!
                        ? const RewardChest(size: 150)
                        : const PouchReward(size: 90),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _won!
                        ? 'بردی! امتیاز ${faNum(_score)}، '
                              'جایزه ${faNum(_prize ?? 0)} سکه'
                        : 'این بار نشد؛ امتیاز ${faNum(_score)} از '
                              '${faNum(_target)}. دوباره تلاش کن!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton.icon(
                  onPressed: _start,
                  icon: Image.asset('assets/icons/play.webp', height: 26),
                  label: const Text('شروع رقابت'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                ),
              ],
              if (_message != null) ...[
                const SizedBox(height: 12),
                Text(_message!, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 24),
              Text(
                'چالش دوستانه با کد',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'کد نتیجه‌ات را برای دوستت بفرست؛ او همان کد را وارد '
                'می‌کند و باید از امتیاز تو بالاتر بزند.',
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final code = _service.encodeChallenge(
                    playerName: state.playerName,
                    score: state.duelBestScore,
                    tier: _tierIndex,
                  );
                  await Clipboard.setData(ClipboardData(text: code));
                  if (mounted) {
                    setState(() => _message = 'کد چالش کپی شد: $code');
                  }
                },
                icon: Image.asset('assets/icons/share.webp', height: 24),
                label: const Text('کپی کد چالش من'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'کد چالش دوستت',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  final challenge = _service.decodeChallenge(
                    _codeController.text,
                  );
                  setState(() {
                    _opponent = challenge;
                    _message = challenge == null
                        ? 'این کد معتبر نیست.'
                        : 'چالش ${challenge.playerName} پذیرفته شد؛ '
                              'هدف: ${faNum(challenge.score)} امتیاز';
                  });
                },
                child: const Text('پذیرفتن چالش'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
