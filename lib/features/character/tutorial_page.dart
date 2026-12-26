import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart'
    show BlackPillButton, GardenV6Context, GardenV6Tokens;
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart' show toPersianDigits;
import '../coach/v6_lane_widgets.dart' show ClayAssets, ClayImage;
import 'character_model.dart';
import 'character_stage.dart';
import 'character_tts.dart';

/// Interactive character tutorial («آموزش با شخصیتت»).
///
/// The character the user just built stands big at the top
/// of the screen holding their phone and teaches every
/// feature step by step. Below the character there is ONE
/// box per step — clay icon, title and a single explanation:
/// the dialogue the character speaks (fa-IR TTS when the
/// device really has a Persian voice, checked — never
/// assumed — with the talk animation and typewriter text
/// either way). No second card repeating the same
/// explanation in other words. Then the character points
/// at the next button it has just pulled/slid in. On the
/// final step the button is pulled up from the bottom of
/// the screen instead.
///
/// Idle escalation is friendly, never scolding: a short
/// spoken nudge after ~12s, a stronger impatient act
/// (waiting/sigh animation + spoken line) at ~60s and again
/// at ~120s, then quiet waiting. Every act pairs speech
/// with movement. Skippable at any moment; tapping the
/// character replays the current step's dialogue.
class TutorialPage extends ConsumerStatefulWidget {
  const TutorialPage({
    super.key,
    required this.onFinished,
    this.idleNudgeAfter = const Duration(seconds: 12),
    this.impatientAfter = const Duration(seconds: 60),
    this.finalNudgeAfter = const Duration(seconds: 120),
  });

  final VoidCallback onFinished;

  /// Idle time before the short spoken nudge (injectable
  /// for tests). Counted from when the step starts being
  /// taught; the nudge itself only fires once the character
  /// is pointing at the button, so it never talks over the
  /// lesson.
  final Duration idleNudgeAfter;

  /// Idle time before the stronger impatient act.
  final Duration impatientAfter;

  /// Idle time before the last, warmest impatient act.
  final Duration finalNudgeAfter;

  @override
  ConsumerState<TutorialPage> createState() => _TutorialPageState();
}

class _Step {
  const _Step({
    required this.title,
    required this.dialogue,
    required this.clay,
    required this.state,
  });

  final String title;

  /// The step's ONE explanation: spoken by the character
  /// and shown as the only explanation text in the box
  /// below it. Natural colloquial Persian, polite and
  /// friendly, «تو» throughout, written the way it should
  /// sound out loud so TTS pronounces it correctly (no
  /// abbreviations, numbers spelled out, punctuation where
  /// a speaker would pause).
  final String dialogue;
  final String clay;

  /// Feature act played after the dialogue, before the
  /// character points at the next button.
  final CharacterAnimState state;
}

List<_Step> _steps(String name) => [
  _Step(
    title: 'خوش اومدی به باغت',
    dialogue:
        'سلام! من $name‌ام، رفیق و همراهت توی این باغ. قراره قدم‌به‌قدم '
        'همه‌ی بخش‌های برنامه رو نشونت بدم تا از همین اول، راحت و بدون '
        'سردرگمی شروع کنی. هر وقت آماده بودی، دکمه‌ی بعدی رو بزن تا با '
        'هم بریم جلو.',
    clay: ClayAssets.sproutPot,
    state: CharacterAnimState.wave,
  ),
  _Step(
    title: 'برنامه‌ریزی با صدا',
    dialogue:
        'لازم نیست همه‌چیز رو تایپ کنی؛ دکمه‌ی صدا رو بزن و برنامه‌ت رو '
        'بلند بگو. مثلاً بگو: فردا ساعت هشت جلسه دارم، ساعت نه هم ورزش '
        'می‌کنم. من حرف‌هات رو همون لحظه می‌نویسم و مرتب می‌چینم؛ آخرش '
        'هم خودت بررسی و تأیید می‌کنی چی ثبت بشه.',
    clay: ClayAssets.chatBubble,
    state: CharacterAnimState.listening,
  ),
  _Step(
    title: 'کارها و یادآوری‌ها',
    dialogue:
        'بخش کارها، جای همه‌ی کارهای روزمره‌ته؛ از یک خرید کوچیک تا یک '
        'قرار مهم. برای هر کار می‌تونی ساعت، یادآوری و تکرار بذاری تا '
        'چیزی از دستت در نره. وقتی انجامش دادی، تیکش بزن و با خیال '
        'راحت برو سراغ کار بعدی.',
    clay: ClayAssets.calendar,
    state: CharacterAnimState.point,
  ),
  _Step(
    title: 'عادت‌ها و باغ تو',
    dialogue:
        'هر عادت خوبت اینجا یک گیاهه؛ انجامش بدی، آبیاری می‌شه و باغت '
        'سرسبزتر می‌شه. اگر یک روز نشد، نگران نباش؛ گیاهت فقط تشنه '
        'می‌مونه و نمی‌میره. مهم اینه که برگردی و ادامه بدی، من هم '
        'کنارت هستم.',
    clay: ClayAssets.tree,
    state: CharacterAnimState.point,
  ),
  _Step(
    title: 'تمرکز عمیق',
    dialogue:
        'وقتی می‌خوای روی یک کار تمرکز کنی، تایمر تمرکز رو روشن کن و '
        'بقیه‌ی شلوغی‌ها رو بسپار به من. برنامه، زمان تمرکز و استراحت '
        'رو برات نگه می‌داره و سر وقت، با یک زنگ ملایم خبرت می‌کنه. '
        'قدم‌های کوچیک و پیوسته، بهترین راه تموم کردن کارهای بزرگه.',
    clay: ClayAssets.lotus,
    state: CharacterAnimState.thinking,
  ),
  _Step(
    title: 'سلامت روزانه',
    dialogue:
        'سلامتت هم اینجا کنار برنامه‌ته؛ ورزش، غذا، آب و خوابت رو ساده '
        'و سریع ثبت می‌کنی. لازم نیست کامل و بی‌نقص باشی؛ همین ثبت‌های '
        'کوچیک، کم‌کم تصویر روشنی از روندت می‌سازن. من هم نشونت می‌دم '
        'کجا داری بهتر می‌شی.',
    clay: ClayAssets.heart,
    state: CharacterAnimState.point,
  ),
  _Step(
    title: 'هدف‌ها و قدم‌ها',
    dialogue:
        'هدف‌های بزرگ گاهی ترسناک به نظر می‌رسن، ولی وقتی به قدم‌های '
        'کوچیک تقسیم بشن، کاملاً شدنی‌ان. هدفت رو اینجا بنویس، قدم‌هاش '
        'رو مشخص کن و هر قدم رو که برداشتی، پیشرفتش رو ببین. من هم '
        'مسیر رو کنارت میام تا وسط راه تنها نمونی.',
    clay: ClayAssets.goalMountain,
    state: CharacterAnimState.point,
  ),
  _Step(
    title: 'یادگیری و مرور',
    dialogue:
        'برای یادگیری هم تنها نیستی؛ درس‌ها و نکته‌هات رو اینجا نگه '
        'می‌داری و برنامه، مرور رو درست سر وقتش یادت می‌اندازه. با '
        'کارت‌ها و آزمون‌های کوتاه، مطالب کم‌کم توی ذهنت می‌مونن. هر '
        'روز فقط چند دقیقه مرور، از ساعت‌ها درس خوندنِ یک‌باره بهتره.',
    clay: ClayAssets.book,
    state: CharacterAnimState.thinking,
  ),
  _Step(
    title: 'مربی کنارت',
    dialogue:
        'من و مربی‌ها حواسمون به ریتم روزته؛ بر اساس کارها، عادت‌ها و '
        'روند واقعی خودت، پیشنهادهای ساده و کاربردی می‌دیم. قرار نیست '
        'سرزنشت کنیم یا برنامه‌ی سنگین بچینیم؛ قدم بعدی رو طوری '
        'پیشنهاد می‌دیم که با زندگی واقعی تو جور دربیاد.',
    clay: ClayAssets.flame,
    state: CharacterAnimState.present,
  ),
  _Step(
    title: 'همگام‌سازی با گوگل',
    dialogue:
        'اگر با حساب گوگلت وارد بشی، اطلاعاتت خودکار و بی‌سروصدا '
        'پشتیبان می‌گیره و همگام می‌مونه. گوشی‌ت رو عوض کردی یا برنامه '
        'رو دوباره نصب کردی؟ فقط وارد شو تا همه‌چیز سر جاش برگرده. لازم '
        'نیست دکمه‌ی پشتیبان رو بزنی یا رمز اضافه‌ای حفظ کنی.',
    clay: ClayAssets.waterDrop,
    state: CharacterAnimState.hologram,
  ),
  _Step(
    title: 'نسخه‌ی ویژه',
    dialogue:
        'هسته‌ی باغ همیشه رایگانه و اطلاعاتت همیشه مال خودته. نسخه‌ی '
        'ویژه برای وقتیه که امکانات پیشرفته‌تر می‌خوای؛ هر وقت دوست '
        'داشتی، با خیال راحت ببینش و اگر مناسب تو بود، فعالش کن. هیچ '
        'اجباری در کار نیست و بدون اون هم می‌تونی راحت ادامه بدی.',
    clay: ClayAssets.trophy,
    state: CharacterAnimState.thumbsUp,
  ),
  _Step(
    title: 'همه‌چیز آماده‌ست',
    dialogue:
        'آفرین، آموزش تموم شد و حالا همه‌چیز آماده‌ست! پیشنهادم اینه '
        'که با یک قدم کوچیک شروع کنی؛ یا اولین کارت رو بنویس، یا دکمه‌ی '
        'صدا رو بزن و برنامه‌ی فردات رو بگو. من کنارت هستم و هر جا لازم '
        'شد، راهنماییت می‌کنم. بزن بریم شروع کنیم!',
    clay: ClayAssets.flower,
    state: CharacterAnimState.celebrate,
  ),
];

/// Spoken idle line for escalation [level] (1 = short nudge,
/// 2 = impatient act, 3 = last impatient act). Colloquial,
/// friendly and respectful at every level — the character
/// waits, it never scolds.
@visibleForTesting
String tutorialIdleLine(int level, {required bool isLastStep}) {
  if (isLastStep) {
    return switch (level) {
      1 => 'من منتظرم، دکمه رو بزن تا کارمون رو شروع کنیم.',
      2 =>
        'من منتظرم، دکمه رو بزن تا کارمون رو شروع کنیم؛ '
            'حیفه همین‌جا وایسیم.',
      _ =>
        'اشکالی نداره، عجله‌ای نیست؛ من منتظرم، دکمه رو بزن تا '
            'کارمون رو شروع کنیم. باغمون داره صدامون می‌کنه!',
    };
  }
  return switch (level) {
    1 => 'من منتظرم، دکمه رو بزن بریم مرحله بعدی.',
    2 => 'من منتظرم، دکمه رو بزن بریم مرحله بعدی؛ حیفه آموزش نصفه بمونه.',
    _ =>
      'اشکالی نداره، عجله‌ای نیست؛ من منتظرم، دکمه رو بزن بریم '
          'مرحله بعدی. باغمون داره صدامون می‌کنه!',
  };
}

/// How long the talk animation runs for [line]: paced to
/// the spoken Persian so mouth and gestures stay in sync
/// with the voice instead of stopping when the typewriter
/// finishes.
@visibleForTesting
Duration tutorialSpeechDuration(String line) {
  final ms = (line.length * 60).clamp(2600, 14000);
  return Duration(milliseconds: ms);
}

/// Choreography of one step: the character pulls the next
/// button in, teaches while talking, plays the step's
/// feature act, then points at the button and waits —
/// nudging (speech + movement) if the user idles.
enum _Phase { entering, talking, feature, pointing, nudging, waiting }

class _TutorialPageState extends ConsumerState<TutorialPage> {
  late final CharacterTts _tts;
  Timer? _phaseTimer;
  Timer? _typeTimer;
  Timer? _idleTicker;

  int _index = 0;
  _Phase _phase = _Phase.entering;
  bool _firstEntry = true;
  bool _muted = false;
  bool? _voiceAvailable;
  bool _finished = false;
  bool _reduceMotion = false;
  int _typedChars = 0;

  /// Idle escalation: elapsed counts from when the step
  /// starts being taught; a nudge fires only while the
  /// character is pointing/waiting (never over the lesson),
  /// after a short grace so the user can tap first.
  Duration _idleElapsed = Duration.zero;
  Duration _pointingFor = Duration.zero;
  int _idleLevel = 0;
  String? _idleLine;

  List<_Step> get _allSteps => _steps(ref.read(characterProvider).displayName);
  _Step get _step => _allSteps[_index];
  bool get _isLast => _index == _allSteps.length - 1;
  String get _currentLine => _idleLine ?? _step.dialogue;

  List<Duration> get _idleThresholds => [
    widget.idleNudgeAfter,
    widget.impatientAfter,
    widget.finalNudgeAfter,
  ];

  Duration get _enteringDuration {
    if (_reduceMotion) return const Duration(milliseconds: 80);
    if (_firstEntry) return const Duration(milliseconds: 1150);
    // The final button is pulled up from the bottom — a
    // longer, more deliberate pull.
    if (_isLast) return const Duration(milliseconds: 780);
    return const Duration(milliseconds: 540);
  }

  CharacterAnimState get _characterState => switch (_phase) {
    // Walks in holding the phone on the first step; after
    // that, pulls each step's button in.
    _Phase.entering =>
      _firstEntry ? CharacterAnimState.walk : CharacterAnimState.pull,
    _Phase.talking || _Phase.nudging => CharacterAnimState.talk,
    _Phase.feature => _step.state,
    _Phase.pointing =>
      _isLast ? CharacterAnimState.celebrate : CharacterAnimState.point,
    // Waiting/sigh frames: crossed arms, foot tap, sigh.
    _Phase.waiting => CharacterAnimState.waiting,
  };

  @override
  void initState() {
    super.initState();
    _tts = ref.read(characterTtsProvider);
    _idleTicker = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _onIdleTick(const Duration(milliseconds: 200)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _enterStep();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = GardenEffects.of(context).reduceMotion;
  }

  @override
  void dispose() {
    _phaseTimer?.cancel();
    _typeTimer?.cancel();
    _idleTicker?.cancel();
    _tts.stop();
    super.dispose();
  }

  // --- Choreography -------------------------------------------------

  void _enterStep() {
    _phaseTimer?.cancel();
    _typeTimer?.cancel();
    setState(() {
      _phase = _Phase.entering;
      _typedChars = 0;
      _idleElapsed = Duration.zero;
      _pointingFor = Duration.zero;
      _idleLevel = 0;
      _idleLine = null;
    });
    _phaseTimer = Timer(_enteringDuration, () {
      if (!mounted) return;
      _firstEntry = false;
      _startTalking(_step.dialogue, isNudge: false);
    });
  }

  /// Speech + movement, always together: talk animation
  /// (phone in hand), typewriter text in the box and TTS
  /// all run for the same beat.
  void _startTalking(String line, {required bool isNudge}) {
    _phaseTimer?.cancel();
    setState(() {
      _phase = isNudge ? _Phase.nudging : _Phase.talking;
      _typedChars = 0;
    });
    _startTyping(line);
    if (!_muted) unawaited(_speak(line));
    final silent = _muted || _voiceAvailable == false;
    final duration = silent
        ? _typingDuration(line) + const Duration(milliseconds: 700)
        : tutorialSpeechDuration(line);
    _phaseTimer = Timer(duration, () {
      if (!mounted) return;
      if (isNudge) {
        // Impatient act settles into waiting/sigh until
        // the user taps or the next escalation is due.
        setState(() => _phase = _Phase.waiting);
      } else {
        _afterDialogue();
      }
    });
  }

  void _afterDialogue() {
    if (_isLast || _step.state == CharacterAnimState.point) {
      _startPointing();
      return;
    }
    // Feature act (listening, hologram, thinking, present,
    // wave, thumbs-up), then point at the button.
    setState(() => _phase = _Phase.feature);
    _phaseTimer = Timer(Duration(milliseconds: _reduceMotion ? 500 : 1500), () {
      if (mounted) _startPointing();
    });
  }

  void _startPointing() {
    setState(() {
      _phase = _Phase.pointing;
      _pointingFor = Duration.zero;
    });
  }

  void _onIdleTick(Duration elapsed) {
    if (_finished) return;
    switch (_phase) {
      case _Phase.talking:
      case _Phase.feature:
        _idleElapsed += elapsed;
      case _Phase.pointing:
      case _Phase.waiting:
        _idleElapsed += elapsed;
        _pointingFor += elapsed;
        if (_idleLevel >= _idleThresholds.length) return;
        // Grace after pointing starts, so a nudge whose
        // threshold passed during the lesson still gives
        // the user a moment to tap on their own.
        if (_pointingFor < const Duration(milliseconds: 2500)) return;
        if (_idleElapsed >= _idleThresholds[_idleLevel]) {
          _fireNudge(_idleLevel + 1);
        }
      case _Phase.entering:
      case _Phase.nudging:
        break;
    }
  }

  void _fireNudge(int level) {
    final line = tutorialIdleLine(level, isLastStep: _isLast);
    setState(() {
      _idleLevel = level;
      _idleLine = line;
    });
    _startTalking(line, isNudge: true);
  }

  void _startTyping(String line) {
    _typeTimer?.cancel();
    final total = line.length;
    _typeTimer = Timer.periodic(const Duration(milliseconds: 18), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _typedChars = (_typedChars + 2).clamp(0, total));
      if (_typedChars >= total) timer.cancel();
    });
  }

  Duration _typingDuration(String line) =>
      Duration(milliseconds: (line.length / 2).ceil() * 18);

  Future<void> _speak(String line) async {
    _voiceAvailable ??= await _tts.persianAvailable;
    if (!mounted) return;
    setState(() {});
    if (_voiceAvailable == true && !_muted) await _tts.speak(line);
  }

  // --- Interactions -------------------------------------------------

  void _next() {
    if (_phase == _Phase.entering || _finished) return;
    unawaited(_tts.stop());
    if (_isLast) {
      unawaited(_finish());
      return;
    }
    setState(() => _index++);
    _enterStep();
  }

  /// Tapping the character replays the step's dialogue —
  /// speech and talk animation together, idle clock reset.
  void _replayDialogue() {
    if (_phase == _Phase.entering ||
        _phase == _Phase.talking ||
        _phase == _Phase.nudging) {
      return;
    }
    setState(() {
      _idleElapsed = Duration.zero;
      _idleLevel = 0;
      _idleLine = null;
    });
    _startTalking(_step.dialogue, isNudge: false);
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    if (_muted) {
      unawaited(_tts.stop());
    } else if (_phase != _Phase.entering) {
      _replayDialogue();
    }
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    _phaseTimer?.cancel();
    _typeTimer?.cancel();
    _idleTicker?.cancel();
    await _tts.stop().timeout(
      const Duration(milliseconds: 600),
      onTimeout: () {},
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(tutorialDoneKey, true);
    } catch (_) {}
    if (mounted) widget.onFinished();
  }

  // --- Layout -------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final config = ref.watch(characterProvider);
    final line = _currentLine;
    final dialogue = line.substring(0, _typedChars.clamp(0, line.length));
    final showReplayHint =
        _phase == _Phase.pointing ||
        _phase == _Phase.waiting ||
        _phase == _Phase.feature;
    // The character teaches BIG at the top of the page:
    // roughly two-fifths of the screen height, never a
    // small corner figure.
    final screenHeight = MediaQuery.sizeOf(context).height;
    final characterSize = (screenHeight * 0.38).clamp(260.0, 340.0);
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s12,
            GardenSpace.page,
            GardenSpace.s20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _ProgressBar(value: (_index + 1) / _allSteps.length),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Text(
                    '${toPersianDigits('${_index + 1}')} از '
                    '${toPersianDigits('${_allSteps.length}')}',
                    style: tokens
                        .bodyStyle(color: v6.quietText)
                        .copyWith(fontSize: 12),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: _toggleMute,
                    child: Text(
                      _muted ? 'صدا خاموش' : 'صدا روشن',
                      style: TextStyle(
                        color: v6.onCard,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => unawaited(_finish()),
                    child: Text(
                      'رد کردن',
                      style: TextStyle(
                        color: v6.quietText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              // The adult character, BIG at the top of the
              // page, explaining the step: walks in holding
              // the phone, talks, acts, points at the button.
              Center(
                child: TweenAnimationBuilder<double>(
                  key: const ValueKey('tutorial-walk-in'),
                  tween: Tween(begin: 0, end: 1),
                  duration: _reduceMotion
                      ? const Duration(milliseconds: 1)
                      : const Duration(milliseconds: 1150),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, child) => Transform.translate(
                    offset: Offset((1 - v) * 170, 0),
                    child: child,
                  ),
                  child: CharacterStage(
                    key: const ValueKey('tutorial-character-stage'),
                    config: config,
                    state: _characterState,
                    size: characterSize,
                    hologramChips: const ['گوگل', 'همگام', 'پشتیبان'],
                    semanticLabel:
                        '${config.displayName}، برای شنیدن دوباره‌ی '
                        'توضیح روی من بزن',
                    onTap: _replayDialogue,
                  ),
                ),
              ),
              const SizedBox(height: GardenSpace.s16),
              // ONE box below the character: clay icon,
              // title and the single explanation (the spoken
              // dialogue, typed out). No separate feature
              // card repeating the same explanation. The box
              // fills the space above the button and scrolls
              // inside itself on short screens, so nothing
              // is ever clipped and the button stays pinned.
              Expanded(
                child: _StepSwitcher(
                  stepIndex: _index,
                  child: _TutorialBox(
                    step: _step,
                    dialogue: dialogue,
                    hint: _voiceAvailable == false && !_muted
                        ? 'صدای فارسی روی این گوشی پیدا نشد؛ '
                              'متن گفت‌وگو رو اینجا برات می‌نویسم.'
                        : showReplayHint
                        ? 'برای شنیدن دوباره، روی من بزن.'
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: GardenSpace.s16),
              // Character in the corner, phone in hand, with
              // the next button right beside it: the button
              // it pulls/slides in and then points at. On
              // the final step the button is pulled up from
              // the bottom instead. It pulses while the
              // character waits, stronger as the impatience
              // escalates.
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: GardenSpace.s12),
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey('next-$_index'),
                        tween: Tween(begin: 0, end: 1),
                        duration: _enteringDuration,
                        curve: Curves.easeOutBack,
                        builder: (context, v, child) => Transform.translate(
                          offset: _isLast
                              ? Offset(0, (1 - v) * 130)
                              : Offset((1 - v) * -64, 0),
                          child: Opacity(
                            opacity: v.clamp(0.0, 1.0),
                            child: child,
                          ),
                        ),
                        child: _Pulsing(
                          level: _idleLevel,
                          child: BlackPillButton(
                            label: _isLast ? 'بریم شروع کنیم' : 'بعدی',
                            onPressed: _phase == _Phase.entering ? null : _next,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The ONE box below the character: clay icon + title on
/// one row, then the step's single explanation — the
/// dialogue the character is speaking, typed out — and a
/// quiet hint line. Nothing else: no second card, no
/// paraphrased repeat of the same explanation, no pills.
class _TutorialBox extends StatelessWidget {
  const _TutorialBox({
    required this.step,
    required this.dialogue,
    required this.hint,
  });

  final _Step step;

  /// The explanation as typed so far (or the idle line
  /// while the character waits for the button tap).
  final String dialogue;

  /// Quiet footer line (no-Persian-voice note or the
  /// tap-to-replay hint), or null while teaching.
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Container(
      key: const ValueKey('tutorial-box'),
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: v6.card,
        borderRadius: BorderRadius.circular(GardenRadius.card),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF22261C).withValues(alpha: 0.07),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      // Content centred in the box when it fits, scrolling
      // inside the box when a short screen leaves it taller
      // than the space above the button.
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(GardenSpace.s20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - GardenSpace.s20 * 2,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClayImage(step.clay, size: 40, semanticLabel: step.title),
                    const SizedBox(width: GardenSpace.s12),
                    Expanded(
                      child: Text(
                        step.title,
                        style: tokens
                            .titleStyle(color: v6.onCard)
                            .copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.5,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: GardenSpace.s16),
                Text(
                  dialogue,
                  style: tokens
                      .bodyStyle(color: v6.onCard)
                      .copyWith(fontSize: 15.5, height: 1.9),
                ),
                if (hint != null) ...[
                  const SizedBox(height: GardenSpace.s12),
                  Text(
                    hint!,
                    style: tokens
                        .bodyStyle(color: v6.faintText)
                        .copyWith(fontSize: 12, height: 1.7),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Per-step content transition. Only the step's box
/// switches — the character stage lives outside this,
/// under a stable key.
class _StepSwitcher extends StatelessWidget {
  const _StepSwitcher({required this.stepIndex, required this.child});

  final int stepIndex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-0.22, 0),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: KeyedSubtree(key: ValueKey(stepIndex), child: child),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return ClipRRect(
      borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
      child: SizedBox(
        height: 10,
        child: Stack(
          children: [
            Container(color: v6.progressTrack),
            AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              widthFactor: value.clamp(0.0, 1.0),
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [v6.progressStart, v6.progressEnd],
                  ),
                  borderRadius: BorderRadius.circular(
                    GardenV6Tokens.radiusCapsule,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Button pulse while the character waits: gentle at the
/// first nudge, stronger as impatience escalates.
class _Pulsing extends StatefulWidget {
  const _Pulsing({required this.level, required this.child});

  final int level;
  final Widget child;

  @override
  State<_Pulsing> createState() => _PulsingState();
}

class _PulsingState extends State<_Pulsing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didUpdateWidget(_Pulsing old) {
    super.didUpdateWidget(old);
    if (widget.level > 0 && !_c.isAnimating) {
      _c.repeat(reverse: true);
    } else if (widget.level == 0) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amplitude = switch (widget.level) {
      0 => 0.0,
      1 => 0.03,
      2 => 0.045,
      _ => 0.06,
    };
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) =>
          Transform.scale(scale: 1 + _c.value * amplitude, child: child),
      child: widget.child,
    );
  }
}
