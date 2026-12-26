/// Offline knowledge of the text assistant («مغز آفلاین»).
///
/// Phase 2: no visual character exists any more; answers
/// must never promise a character image, builder or voice.
/// The assistant's display name is fixed ([assistantDisplayName]);
/// the customisable character name was removed with the visual
/// layer.
///
/// This is the complete-alone brain: every app feature, the
/// tutorial Q&A and the everyday coaching guidance live here
/// as hand-written Persian, so the assistant is useful with
/// zero setup, zero keys and zero network. The online models
/// in assistant_brain.dart only *enhance* open-ended chat;
/// nothing in this file needs them.
///
/// Voice rules (owner law): informal «تو» form, warm and
/// concrete, garden metaphors sparingly, never fake data —
/// counts come from [AssistantAppSnapshot] (real app state,
/// read-only) and an unknown count is said to be unknown.
library;

import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_voice_assistant.dart';

/// Fills `{key}` placeholders in a localized template.
String fillVa(String template, Map<String, Object?> values) {
  var out = template;
  for (final e in values.entries) {
    out = out.replaceAll('{${e.key}}', '${e.value ?? ''}');
  }
  return out;
}

/// Fixed display name of the text assistant.
const String assistantDisplayName = 'دستیار';

/// Real, read-only app state the assistant may talk about.
/// Counts only — task/habit titles never leave the device
/// (the online prompt receives this summary, not titles).
class AssistantAppSnapshot {
  const AssistantAppSnapshot({
    this.openTasks,
    this.tasksDoneToday,
    this.habitsTotal,
    this.habitsDoneToday,
    this.bestStreak,
    this.goalsTotal,
    this.goalsComplete,
  });

  /// Null = not loaded yet (said honestly, never guessed).
  final int? openTasks;
  final int? tasksDoneToday;
  final int? habitsTotal;
  final int? habitsDoneToday;
  final int? bestStreak;
  final int? goalsTotal;
  final int? goalsComplete;

  static const empty = AssistantAppSnapshot();

  /// One-line summary for the online system prompt, in the
  /// display language. Empty when nothing is known.
  String promptSummaryFor(AppStrings strings) {
    String n(int v) => strings.digits('$v');
    final parts = <String>[
      if (openTasks != null)
        fillVa(strings.vaSummaryOpenTasks, {'n': n(openTasks!)}),
      if (tasksDoneToday != null)
        fillVa(strings.vaSummaryDoneToday, {'n': n(tasksDoneToday!)}),
      if (habitsTotal != null)
        fillVa(strings.vaSummaryHabits, {
          'total': n(habitsTotal!),
          'done': n(habitsDoneToday ?? 0),
        }),
      if (bestStreak != null && bestStreak! > 0)
        fillVa(strings.vaSummaryBestStreak, {'n': n(bestStreak!)}),
      if (goalsTotal != null)
        fillVa(strings.vaSummaryGoals, {'n': n(goalsTotal!)}),
    ];
    return parts.join(strings.vaSummarySeparator);
  }

  /// Persian summary (default-language callers/tests).
  String get promptSummary =>
      promptSummaryFor(const AppStrings(AppLanguage.fa));
}

/// Persian digits for counts shown to the user.
String faNum(int n) => '$n'.replaceAllMapped(
  RegExp(r'[0-9]'),
  (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)],
);

/// Locale digits for counts shown to the user.
String vaNum(AppStrings strings, int n) => strings.digits('$n');

enum AssistantIntent {
  greeting,
  identity,
  nameCapture,
  status,
  voicePlanning,
  tasks,
  habitsGarden,
  focus,
  health,
  goals,
  learning,
  coach,
  googleSync,
  premium,
  assistant,
  planning,
  coaching,
  motivation,
  mood,
  smallTalk,
  thanks,
  bye,
  followUp,
  fallback,
}

/// One knowledge entry: trigger phrases (matched against the
/// normalised input) + the reply builder. [more] is the
/// «بیشتر بگو» expansion. [preferOnline] marks open-ended
/// topics where a configured online model may answer first
/// (quota conservation: known app answers stay offline).
class KnowledgeEntry {
  const KnowledgeEntry({
    required this.intent,
    required this.triggers,
    required this.answer,
    this.more,
    this.preferOnline = false,
  });

  final AssistantIntent intent;
  final List<String> triggers;
  final String Function(AssistantContext ctx) answer;
  final String Function(AssistantContext ctx)? more;
  final bool preferOnline;
}

/// Everything a reply may personalise with.
class AssistantContext {
  const AssistantContext({
    required this.assistantName,
    required this.snapshot,
    this.userName,
    this.now,
    this.language = AppLanguage.fa,
  });

  final String assistantName;
  final AssistantAppSnapshot snapshot;
  final String? userName;
  final DateTime? now;

  /// Display language for answers. Intent triggers stay Persian
  /// NLP logic regardless of this.
  final AppLanguage language;

  AppStrings get strings => AppStrings(language);

  String get _call => userName == null ? '' : ' $userName';
  String get callName => _call;
}

String _statusAnswer(AssistantContext ctx) {
  final s = ctx.snapshot;
  final t = ctx.strings;
  String n(int v) => vaNum(t, v);
  if (s.openTasks == null && s.habitsTotal == null) {
    return t.vaStatusNotLoaded;
  }
  final lines = <String>[];
  if (s.openTasks != null) {
    lines.add(
      s.openTasks == 0
          ? t.vaStatusNoOpenTasks
          : '${fillVa(t.vaStatusOpenTasks, {'n': n(s.openTasks!)})}'
                '${s.tasksDoneToday != null && s.tasksDoneToday! > 0 ? fillVa(t.vaStatusDoneSuffix, {'n': n(s.tasksDoneToday!)}) : ''}.',
    );
  }
  if (s.habitsTotal != null && s.habitsTotal! > 0) {
    final done = s.habitsDoneToday ?? 0;
    lines.add(
      done >= s.habitsTotal!
          ? fillVa(t.vaStatusHabitsAllDone, {'n': n(s.habitsTotal!)})
          : fillVa(t.vaStatusHabitsProgress, {
              'total': n(s.habitsTotal!),
              'done': n(done),
              'left': n(s.habitsTotal! - done),
            }),
    );
  }
  if (s.bestStreak != null && s.bestStreak! >= 3) {
    lines.add(fillVa(t.vaStatusBestStreak, {'n': n(s.bestStreak!)}));
  }
  if (s.goalsTotal != null && s.goalsTotal! > 0) {
    lines.add(
      '${fillVa(t.vaStatusGoals, {'n': n(s.goalsTotal!)})}'
      '${s.goalsComplete != null && s.goalsComplete! > 0 ? fillVa(t.vaStatusGoalsCompleteSuffix, {'n': n(s.goalsComplete!)}) : ''}.',
    );
  }
  lines.add(t.vaStatusStartQuestion);
  return lines.join(' ');
}

/// The full offline knowledge base. Order matters only as a
/// tie-breaker; scoring prefers longer, more specific phrases.
final List<KnowledgeEntry> assistantKnowledge = [
  KnowledgeEntry(
    intent: AssistantIntent.greeting,
    triggers: ['سلام', 'درود', 'صبح بخیر', 'عصر بخیر', 'شب بخیر', 'هی'],
    answer: (ctx) => fillVa(ctx.strings.vaAnswerGreeting, {
      'call': ctx.callName,
      'name': ctx.assistantName,
    }),
  ),
  KnowledgeEntry(
    intent: AssistantIntent.identity,
    triggers: [
      'تو کی هستی',
      'اسمت چیه',
      'اسم تو چیه',
      'تو چی هستی',
      'خودتو معرفی کن',
      'چیکار میتونی بکنی',
      'چیکار می کنی',
      'چه کاری از دستت برمیاد',
      'کمکم کن',
      'راهنماییم کن',
    ],
    answer: (ctx) =>
        fillVa(ctx.strings.vaAnswerIdentity, {'name': ctx.assistantName}),
    more: (ctx) => ctx.strings.vaAnswerIdentityMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.status,
    triggers: [
      'امروز چیکار کنم',
      'امروز چه کار کنم',
      'وضعیتم چطوره',
      'وضعیت امروز',
      'چند تا کار دارم',
      'کارام چطورن',
      'عادت هام چطورن',
      'زنجیره م چنده',
      'گزارش امروز',
      'خلاصه امروز',
      'از کجا شروع کنم',
    ],
    answer: _statusAnswer,
    more: (ctx) => ctx.strings.vaStatusMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.voicePlanning,
    triggers: [
      'برنامه ریزی با صدا',
      'برنامه ریزی صوتی',
      'با صدا برنامه',
      'صدا چطور',
      'حرف بزنم برنامه',
      'چطور حرف بزنم',
    ],
    answer: (ctx) => ctx.strings.vaAnswerVoicePlanning,
    more: (ctx) => ctx.strings.vaAnswerVoicePlanningMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.tasks,
    triggers: [
      'کارها چطور',
      'کار اضافه',
      'تسک',
      'یادآوری کار',
      'اولویت کار',
      'کار تکراری',
      'تقویم',
    ],
    answer: (ctx) => ctx.strings.vaAnswerTasks,
    more: (ctx) => ctx.strings.vaAnswerTasksMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.habitsGarden,
    triggers: [
      'عادت چطور',
      'عادت ها',
      'باغ چطور',
      'گیاه',
      'آبیاری',
      'زنجیره عادت',
      'قطره ذخیره',
      'عادت جدید',
    ],
    answer: (ctx) => ctx.strings.vaAnswerHabits,
    more: (ctx) => ctx.strings.vaAnswerHabitsMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.focus,
    triggers: [
      'تمرکز چطور',
      'پومودورو',
      'تایمر تمرکز',
      'حواسم پرت',
      'تمرکزم کمه',
      'نمیتونم تمرکز کنم',
    ],
    answer: (ctx) => ctx.strings.vaAnswerFocus,
    more: (ctx) => ctx.strings.vaAnswerFocusMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.health,
    triggers: [
      'سلامت',
      'ورزش چطور',
      'خوابم',
      'آب خوردن',
      'تغذیه',
      'کالری',
      'ترک عادت بد',
      'سیگار',
    ],
    answer: (ctx) => ctx.strings.vaAnswerHealth,
    more: (ctx) => ctx.strings.vaAnswerHealthMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.goals,
    triggers: [
      'هدف چطور',
      'هدف گذاری',
      'هدفم',
      'نقاط عطف',
      'مایلستون',
      'به هدفم نمیرسم',
    ],
    answer: (ctx) => ctx.strings.vaAnswerGoals,
    more: (ctx) => ctx.strings.vaAnswerGoalsMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.learning,
    triggers: [
      'یادگیری چطور',
      'فلش کارت',
      'کارت مرور',
      'مرور هوشمند',
      'زبان یاد بگیرم',
      'درس خوندن',
      'فراموش میکنم',
    ],
    answer: (ctx) => ctx.strings.vaAnswerLearning,
    more: (ctx) => ctx.strings.vaAnswerLearningMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.coach,
    triggers: [
      'مربی چطور',
      'مربی چی',
      'پیشنهاد امروز',
      'مربی ها',
      'تحلیل روزم',
    ],
    answer: (ctx) => ctx.strings.vaAnswerCoach,
    more: (ctx) => ctx.strings.vaAnswerCoachMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.googleSync,
    triggers: [
      'گوگل',
      'همگام سازی',
      'پشتیبان',
      'بکاپ',
      'گوشی عوض',
      'اطلاعاتم گم',
      'درایو',
    ],
    answer: (ctx) => ctx.strings.vaAnswerGoogle,
    more: (ctx) => ctx.strings.vaAnswerGoogleMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.premium,
    triggers: [
      'نسخه ویژه',
      'پریمیوم',
      'اشتراک',
      'قیمت برنامه',
      'رایگانه',
      'پولیه',
      'خرید اشتراک',
    ],
    answer: (ctx) => ctx.strings.vaAnswerPremium,
    more: (ctx) => ctx.strings.vaAnswerPremiumMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.assistant,
    triggers: [
      'شخصیت رو عوض',
      'ظاهرت رو عوض',
      'اسمت رو عوض',
      'لباست',
      'موهات',
      'شخصیت من',
    ],
    answer: (ctx) => ctx.strings.vaAnswerCharacter,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.planning,
    triggers: [
      'برنامه بچین',
      'برنامه ریزی کنم',
      'روزم رو بچین',
      'هفته م رو بچین',
      'برنامه فردا',
      'چطور برنامه ریزی',
      'برنامه درسی',
      'برای کنکور',
      'برای امتحان',
    ],
    preferOnline: true,
    answer: (ctx) => ctx.strings.vaAnswerPlanning,
    more: (ctx) => ctx.strings.vaAnswerPlanningMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.coaching,
    triggers: [
      'انگیزه ندارم',
      'اهمال کاری',
      'تنبلی',
      'عقب افتادم',
      'نمیتونم شروع کنم',
      'شروع کنم سخته',
      'ناامید',
      'خسته م از برنامه',
      'ولش کنم',
    ],
    preferOnline: true,
    answer: (ctx) =>
        fillVa(ctx.strings.vaAnswerCoaching, {'call': ctx.callName}),
    more: (ctx) => ctx.strings.vaAnswerCoachingMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.motivation,
    triggers: [
      'یه جمله انگیزشی',
      'انگیزشی بگو',
      'تشویقم کن',
      'بهم انرژی بده',
      'یه حرف خوب بزن',
    ],
    preferOnline: true,
    answer: (ctx) => ctx.strings.vaAnswerMotivation,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.mood,
    triggers: [
      'خسته م',
      'خسته شدم',
      'ناراحتم',
      'استرس دارم',
      'حالم خوب نیست',
      'بی حوصله',
      'عصبانی',
      'گریه',
    ],
    answer: (ctx) => fillVa(ctx.strings.vaAnswerMood, {'call': ctx.callName}),
    more: (ctx) => ctx.strings.vaAnswerMoodMore,
  ),
  KnowledgeEntry(
    intent: AssistantIntent.smallTalk,
    triggers: [
      'چطوری',
      'خوبی',
      'چه خبر',
      'جوک بگو',
      'یه جوک',
      'دوستم داری',
      'تنهایی',
      'بازی کنیم',
    ],
    preferOnline: true,
    answer: (ctx) =>
        fillVa(ctx.strings.vaAnswerSmallTalk, {'call': ctx.callName}),
  ),
  KnowledgeEntry(
    intent: AssistantIntent.thanks,
    triggers: ['مرسی', 'ممنون', 'دستت درد نکنه', 'عالی بود', 'دمت گرم'],
    answer: (ctx) => fillVa(ctx.strings.vaAnswerThanks, {'call': ctx.callName}),
  ),
  KnowledgeEntry(
    intent: AssistantIntent.bye,
    triggers: ['خداحافظ', 'بای', 'میبینمت', 'رفتم', 'شب خوش'],
    answer: (ctx) => fillVa(ctx.strings.vaAnswerBye, {'call': ctx.callName}),
  ),
];

/// Honest fallback: never pretend to know what it doesn't.
String assistantFallback(AssistantContext ctx) =>
    fillVa(ctx.strings.vaAnswerFallback, {'call': ctx.callName});

/// «بیشتر بگو» when the last topic has no expansion.
String assistantNoMore(AssistantContext ctx) => ctx.strings.vaAnswerNoMore;
