import 'dart:async';
import '../services/audio.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/dictionary.dart';
import '../data/levels.dart';
import '../game_logic.dart';
import '../mascot.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Daily challenge: same letters for everyone today, 3 minutes,
/// find as many dictionary words as possible. Fully offline.
class DailyScreen extends StatefulWidget {
  final GameState state;
  const DailyScreen({super.key, required this.state});

  @override
  State<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends State<DailyScreen> {
  static const _durationSec = 180;

  late final String _letters;
  late final String? _secretWord; // hidden bonus word of the day
  bool _secretFound = false;
  late List<int> _trayOrder;
  final List<int> _selected = [];
  final Set<String> _found = {};
  final Set<String> _dictionary = kDictionary.map(normalizeFa).toSet();

  bool _running = false;
  bool _finished = false;
  int _secondsLeft = _durationSec;
  Timer? _timer;
  MascotMood _mood = MascotMood.idle;
  String _message =
      'حروف امروز آماده است؛ سه دقیقه وقت داری و یک واژهٔ راز هم پنهان است.';
  int _coinsAwarded = 0;

  int get _score => _found.fold(0, (a, w) => a + coinsForWord(w));
  String get _currentWord =>
      _selected.map((p) => _letters[_trayOrder[p]]).join();

  @override
  void initState() {
    super.initState();
    final pool = kLevels
        .where((l) => l.letters.length >= 6)
        .map((l) => l.letters)
        .toList();
    _letters = dailyLetters(DateTime.now(), pool);
    final candidates =
        _dictionary
            .where((w) => w.length >= 6 && isConstructible(w, _letters))
            .toList()
          ..sort();
    _secretWord = candidates.isEmpty
        ? null
        : candidates[dailySeed(DateTime.now()) % candidates.length];
    _trayOrder = List.generate(_letters.length, (i) => i);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      _running = true;
      _finished = false;
      _secondsLeft = _durationSec;
      _found.clear();
      _selected.clear();
      _mood = MascotMood.thinking;
      _message = 'شروع شد! واژه بساز.';
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) _finish();
    });
  }

  void _finish() {
    _timer?.cancel();
    widget.state.recordWords(
      _found.length,
      _found.fold(0, (a, w) => w.length > a ? w.length : a),
    );
    _coinsAwarded = widget.state.completeDaily(_score);
    setState(() {
      _running = false;
      _finished = true;
      _mood = MascotMood.happy;
      SvAudio.instance.sfx('win');
      _message = 'وقت تمام شد! ${faNum(_found.length)} واژه پیدا کردی.';
    });
  }

  void _submit() {
    final word = normalizeFa(_currentWord);
    setState(_selected.clear);
    if (word.length < 3) {
      setState(() {
        _mood = MascotMood.encourage;
        _message = 'واژه دست‌کم سه حرف می‌خواهد.';
      });
      return;
    }
    if (_found.contains(word)) {
      setState(() {
        _mood = MascotMood.encourage;
        _message = '«$word» را قبلاً گفته‌ای.';
      });
      return;
    }
    if (_dictionary.contains(word) && isConstructible(word, _letters)) {
      final isSecret = word == _secretWord && !_secretFound;
      var bonus = 0;
      if (isSecret) {
        _secretFound = true;
        bonus = widget.state.claimDailySecret(DateTime.now());
      }
      setState(() {
        _found.add(word);
        _mood = MascotMood.happy;
        _message = isSecret
            ? 'واژهٔ راز امروز پیدا شد! «$word»'
                  '${bonus > 0 ? '، ${faNum(bonus)} سکهٔ جایزه گرفتی.' : ' (جایزه‌اش را امروز گرفته‌ای.)'}'
            : '«$word» درست است! ${faNum(coinsForWord(word))} امتیاز';
      });
    } else {
      setState(() {
        _mood = MascotMood.encourage;
        _message = '«$word» در واژه‌نامهٔ بازی نیست؛ ادامه بده.';
      });
    }
  }

  Future<void> _share() async {
    final text =
        '🧭 چالش روزانهٔ سفر واژه‌ها\n'
        'حروف امروز: ${_letters.split('').join(' ')}\n'
        'من ${faNum(_found.length)} واژه پیدا کردم و ${faNum(_score)} امتیاز گرفتم.\n'
        'زنجیرهٔ روزهایم: ${faNum(widget.state.dailyStreak)} روز\n'
        'تو چند واژه پیدا می‌کنی؟';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('نتیجه کپی شد؛ هرجا خواستی بچسبان و بفرست.'),
      ),
    );
  }

  String get _timeText {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${faNum(m)}:${s.toString().padLeft(2, '0').split('').map((d) => faNum(int.parse(d))).join()}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: SvColors.paper,
            elevation: 0,
            title: const Text('چالش روزانه'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: CoinPill(coins: widget.state.coins),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Row(
                  children: [
                    Mascot(mood: _mood, size: 132),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _message,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'زنجیرهٔ روزها: ${faNum(widget.state.dailyStreak)}، بهترین امتیاز: ${faNum(widget.state.dailyBest)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _JalaliCalendar(
                  streak: widget.state.dailyStreak,
                  best: widget.state.dailyBest,
                  doneToday: widget.state.dailyDoneToday,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _statCard(
                      icon: Icons.timer_rounded,
                      label: 'زمان',
                      value: _timeText,
                      urgent: _running && _secondsLeft <= 30,
                    ),
                    const SizedBox(width: 12),
                    _statCard(
                      icon: Icons.spellcheck_rounded,
                      label: 'واژه',
                      value: faNum(_found.length),
                    ),
                    const SizedBox(width: 12),
                    _statCard(
                      icon: Icons.emoji_events_rounded,
                      label: 'امتیاز',
                      value: faNum(_score),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (!_running && !_finished)
                  FilledButton.icon(
                    onPressed: _start,
                    style: FilledButton.styleFrom(
                      backgroundColor: SvColors.terra,
                      minimumSize: const Size.fromHeight(58),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('شروع چالش سه‌دقیقه‌ای'),
                  ),
                if (_finished) ...[
                  if (_coinsAwarded > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Chip(
                        avatar: const CoinIcon(size: 18),
                        label: Text('${faNum(_coinsAwarded)} سکهٔ چالش امروز'),
                        backgroundColor: const Color(0xFFFFF0D6),
                        side: const BorderSide(color: SvColors.line),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _share,
                          icon: const Icon(Icons.share_rounded),
                          label: const Text('اشتراک نتیجه'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _start,
                          icon: const Icon(Icons.replay_rounded),
                          label: const Text('تمرین دوباره'),
                        ),
                      ),
                    ],
                  ),
                ],
                if (_running) ...[
                  Container(
                    height: 56,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: SvColors.card,
                      borderRadius: BorderRadius.circular(SvRadius.pill),
                      border: Border.all(color: SvColors.line),
                      boxShadow: SvShadow.soft,
                    ),
                    child: Text(
                      _currentWord.isEmpty
                          ? 'واژه‌ات اینجا ساخته می‌شود'
                          : _currentWord,
                      style: TextStyle(
                        fontSize: _currentWord.isEmpty ? 15 : 24,
                        fontWeight: FontWeight.w900,
                        color: _currentWord.isEmpty
                            ? SvColors.inkSoft
                            : SvColors.tealDark,
                        letterSpacing: _currentWord.isEmpty ? 0 : 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (var pos = 0; pos < _trayOrder.length; pos++)
                        _tile(pos),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Tooltip(
                        message: 'بر بزن',
                        child: OutlinedButton(
                          onPressed: () => setState(() {
                            _trayOrder.shuffle();
                            _selected.clear();
                          }),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(54, 54),
                          ),
                          child: const Icon(Icons.shuffle_rounded, size: 23),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Tooltip(
                        message: 'پاک کن',
                        child: OutlinedButton(
                          onPressed: _selected.isEmpty
                              ? null
                              : () => setState(() => _selected.removeLast()),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(54, 54),
                          ),
                          child: const Icon(Icons.backspace_outlined, size: 23),
                        ),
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
                ],
                if (_found.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Text(
                    'واژه‌های پیدا شده',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final w in _found)
                        Chip(
                          label: Text('$w، ${faNum(coinsForWord(w))}'),
                          backgroundColor: SvColors.tealSoft,
                          side: const BorderSide(color: SvColors.line),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    bool urgent = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: urgent ? const Color(0xFFFBE9E4) : SvColors.card,
          borderRadius: BorderRadius.circular(SvRadius.md),
          border: Border.all(color: urgent ? SvColors.danger : SvColors.line),
          boxShadow: SvShadow.soft,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: urgent ? SvColors.danger : SvColors.teal,
              size: 24,
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _tile(int trayPos) {
    final selected = _selected.contains(trayPos);
    return InkWell(
      onTap: () => setState(() {
        if (selected) {
          _selected.remove(trayPos);
        } else {
          _selected.add(trayPos);
        }
      }),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedScale(
        scale: selected ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? SvColors.teal : SvColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? SvColors.teal : SvColors.line,
              width: 1.8,
            ),
            boxShadow: selected ? null : SvShadow.soft,
          ),
          child: Text(
            _letters[_trayOrder[trayPos]],
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: selected ? Colors.white : SvColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Jalali (Persian) calendar for the daily challenge: current month,
/// today circled, star progress from the real streak/best score.
/// No invented history: only today + streak totals are shown.
class _JalaliCalendar extends StatelessWidget {
  final int streak;
  final int best;
  final bool doneToday;
  const _JalaliCalendar({
    required this.streak,
    required this.best,
    required this.doneToday,
  });

  static const _months = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];
  static const _weekdays = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];

  /// Gregorian -> Jalali (standard arithmetic conversion).
  static (int, int, int) toJalali(DateTime d) {
    final gy = d.year, gm = d.month, gd = d.day;
    final gDayNo = _gregorianDayNo(gy, gm, gd);
    var jy = gy - 621;
    var jDayNo = gDayNo - _gregorianDayNo(gy, 3, 21);
    if (jDayNo >= 0) {
      if (jDayNo <= 185) {
        return (jy, 1 + jDayNo ~/ 31, 1 + jDayNo % 31);
      }
      jDayNo -= 186;
    } else {
      jy -= 1;
      jDayNo += 179;
      if (_isGregorianLeap(gy - 1)) jDayNo += 1;
    }
    return (jy, 7 + jDayNo ~/ 30, 1 + jDayNo % 30);
  }

  static int _gregorianDayNo(int y, int m, int d) {
    const monthDays = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    var n = (y - 1) * 365 + (y - 1) ~/ 4 - (y - 1) ~/ 100 + (y - 1) ~/ 400;
    n += monthDays[m - 1] + d;
    if (m > 2 && _isGregorianLeap(y)) n += 1;
    return n;
  }

  static bool _isGregorianLeap(int y) =>
      y % 4 == 0 && (y % 100 != 0 || y % 400 == 0);

  static int _monthLength(int jy, int jm) {
    if (jm <= 6) return 31;
    if (jm <= 11) return 30;
    // Esfand: leap years in the 33-year cycle approximation.
    const leaps = {1, 5, 9, 13, 17, 22, 26, 30};
    return leaps.contains(jy % 33) ? 30 : 29;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final (jy, jm, jd) = toJalali(now);
    final days = _monthLength(jy, jm);
    // Weekday of the 1st of this Jalali month (Saturday-first grid):
    // today is jd, so offset = (now.weekday + 1 - (jd - 1)) mod 7 with
    // Dart weekday Mon=1..Sun=7 mapped to Sat=0..Fri=6.
    final todayCol = (now.weekday + 1) % 7;
    final firstCol = ((todayCol - (jd - 1)) % 7 + 7) % 7;
    final stars = best >= 60 ? 3 : (best >= 30 ? 2 : (best > 0 ? 1 : 0));
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFFFFDF4), Color(0xFFFFF0D2)],
        ),
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: Border.all(color: SvColors.goldDark, width: 1.6),
        boxShadow: SvShadow.soft,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset('assets/icons/calendar.webp', height: 30),
              const SizedBox(width: 8),
              Text(
                '${_months[jm - 1]} ${faNum(jy)}',
                style: const TextStyle(
                  fontFamily: SvFonts.display,
                  fontFamilyFallback: SvFonts.fallback,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: SvColors.tealDark,
                ),
              ),
              const Spacer(),
              for (var i = 0; i < 3; i++)
                Icon(
                  Icons.star_rounded,
                  size: 24,
                  color: i < stars
                      ? SvColors.goldDark
                      : const Color(0xFFD8C9A8),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final w in _weekdays)
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: SvColors.teal,
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 3,
              crossAxisSpacing: 3,
              childAspectRatio: 1.25,
            ),
            itemCount: firstCol + days,
            itemBuilder: (context, i) {
              if (i < firstCol) return const SizedBox.shrink();
              final day = i - firstCol + 1;
              final isToday = day == jd;
              return Container(
                alignment: Alignment.center,
                decoration: isToday
                    ? BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [SvColors.terra, SvColors.terraDark],
                        ),
                        border: Border.all(color: SvColors.gold, width: 1.6),
                      )
                    : null,
                child: Text(
                  faNum(day),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                    color: isToday ? Colors.white : SvColors.ink,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            doneToday
                ? 'چالش امروز انجام شد؛ زنجیرهٔ تو ${faNum(streak)} روز است.'
                : 'امروز ${faNum(jd)} ${_months[jm - 1]} است؛ چالش امروز منتظر توست. زنجیره: ${faNum(streak)} روز',
            style: const TextStyle(
              fontFamily: SvFonts.story,
              fontFamilyFallback: SvFonts.fallback,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: SvColors.inkSoft,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
