/// Offline knowledge of the character assistant («مغز آفلاین»).
///
/// This is the complete-alone brain: every app feature, the
/// tutorial Q&A and the everyday coaching guidance live here
/// as hand-written Persian, so the character is useful with
/// zero setup, zero keys and zero network. The online models
/// in assistant_brain.dart only *enhance* open-ended chat;
/// nothing in this file needs them.
///
/// Voice rules (owner law): informal «تو» form, warm and
/// concrete, garden metaphors sparingly, never fake data —
/// counts come from [AssistantAppSnapshot] (real app state,
/// read-only) and an unknown count is said to be unknown.
library;

/// Real, read-only app state the character may talk about.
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

  /// One-line Persian summary for the online system prompt.
  /// Empty when nothing is known.
  String get promptSummary {
    final parts = <String>[
      if (openTasks != null) '$openTasks کار باز',
      if (tasksDoneToday != null) '$tasksDoneToday کار انجام‌شدهٔ امروز',
      if (habitsTotal != null)
        'از $habitsTotal عادت، ${habitsDoneToday ?? 0} تا امروز انجام شده',
      if (bestStreak != null && bestStreak! > 0)
        'بهترین زنجیرهٔ عادت $bestStreak روز',
      if (goalsTotal != null) '$goalsTotal هدف',
    ];
    return parts.join('؛ ');
  }
}

/// Persian digits for counts shown to the user.
String faNum(int n) => '$n'.replaceAllMapped(
  RegExp(r'[0-9]'),
  (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)],
);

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
  character,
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
    required this.characterName,
    required this.snapshot,
    this.userName,
    this.now,
  });

  final String characterName;
  final AssistantAppSnapshot snapshot;
  final String? userName;
  final DateTime? now;

  String get _call => userName == null ? '' : ' $userName';
  String get callName => _call;
}

String _statusAnswer(AssistantContext ctx) {
  final s = ctx.snapshot;
  if (s.openTasks == null && s.habitsTotal == null) {
    return 'دادهٔ امروزت هنوز پیشم لود نشده؛ یه سر به صفحهٔ «امروز» بزن و برگرد، دقیق بهت می‌گم کجای کاری.';
  }
  final lines = <String>[];
  if (s.openTasks != null) {
    lines.add(
      s.openTasks == 0
          ? 'هیچ کار بازی نداری؛ باغت امروز خلوت و آرومه.'
          : '${faNum(s.openTasks!)} کار باز داری'
                '${s.tasksDoneToday != null && s.tasksDoneToday! > 0 ? ' و ${faNum(s.tasksDoneToday!)} کار رو امروز تموم کردی' : ''}.',
    );
  }
  if (s.habitsTotal != null && s.habitsTotal! > 0) {
    final done = s.habitsDoneToday ?? 0;
    lines.add(
      done >= s.habitsTotal!
          ? 'همهٔ ${faNum(s.habitsTotal!)} عادت امروزت آبیاری شده؛ آفرین!'
          : 'از ${faNum(s.habitsTotal!)} عادتت، ${faNum(done)} تا امروز انجام شده؛ ${faNum(s.habitsTotal! - done)} گیاه هنوز تشنه‌ست.',
    );
  }
  if (s.bestStreak != null && s.bestStreak! >= 3) {
    lines.add('بهترین زنجیره‌ت ${faNum(s.bestStreak!)} روزه؛ نگهش دار.');
  }
  if (s.goalsTotal != null && s.goalsTotal! > 0) {
    lines.add(
      '${faNum(s.goalsTotal!)} هدف داری'
      '${s.goalsComplete != null && s.goalsComplete! > 0 ? ' که ${faNum(s.goalsComplete!)} تاش کامل شده' : ''}.',
    );
  }
  lines.add('می‌خوای از کدوم شروع کنیم؟');
  return lines.join(' ');
}

/// The full offline knowledge base. Order matters only as a
/// tie-breaker; scoring prefers longer, more specific phrases.
final List<KnowledgeEntry> assistantKnowledge = [
  KnowledgeEntry(
    intent: AssistantIntent.greeting,
    triggers: ['سلام', 'درود', 'صبح بخیر', 'عصر بخیر', 'شب بخیر', 'هی'],
    answer: (ctx) =>
        'سلام${ctx.callName}! من ${ctx.characterName}‌ام، رفیقت توی این باغ. امروز چی بکاریم؟ می‌تونی ازم دربارهٔ برنامه‌ت بپرسی، یا بگی «امروز چیکار کنم؟»',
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
        'من ${ctx.characterName}‌ام؛ دستیار و رفیق برنامه‌ریزیت توی «باغ زندگی». می‌تونم همهٔ بخش‌های برنامه رو یادت بدم، برای روزت برنامه بچینم، عادت و هدف و تمرکز رو باهات جلو ببرم و وقتی خسته‌ای یه قدم کوچیک جلو پات بذارم. فقط بپرس؛ مثلاً «برنامه‌ریزی با صدا چطور کار می‌کنه؟» یا «امروز چیکار کنم؟»',
    more: (ctx) =>
        'یه راز کوچیک: بدون اینترنت هم بیشتر جواب‌هام رو دارم؛ اگه آنلاین باشم و مغز آنلاینم وصل باشه، برای سؤال‌های باز هم جواب تازه می‌سازم. ولی دادهٔ واقعی باغت — کارها و عادت‌هات — رو فقط از خود برنامه می‌خونم، هیچ‌وقت از خودم درنمیارم.',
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
    more: (ctx) =>
        'قانون باغ اینه: اول یه کار کوچیک و شدنی، بعد آبیاری عادت‌ها، بعد کار بزرگ. اگه بگی «برنامه‌ریزی با صدا» رو باز کنم، حرف بزن و من مرتبش می‌کنم؛ یا از «بریم پیش مربی» پیشنهاد دقیق امروزت رو ببین.',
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
    answer: (ctx) =>
        'برنامه‌ریزی با صدا این‌طوریه: دکمه‌ش رو بزن، حرف بزن و من همون لحظه حرفات رو می‌نویسم. روز و ساعت رو بگی — مثلاً «فردا ساعت هشت جلسه با علی، بعدش ساعت نه ورزش» — همهٔ کارهای بعدی روی همون روز می‌مونن تا روز تازه‌ای بگی. آخرش «بررسی و چیدن» رو می‌زنی، برنامه رو می‌بینی، هر چی خواستی ویرایش می‌کنی و فقط با «ثبت همه» ذخیره می‌شه.',
    more: (ctx) =>
        'چند تا نکته: وسط حرف‌زدن مکث کنی، شنیدنم قطع نمی‌شه؛ ادامه بده. عنوان‌ها رو هم تمیز می‌کنم؛ «می‌خوام صبح بیدار شم» می‌شه «بیداری». اگه میکروفون یا تشخیص صدا روی گوشی‌ت نبود، می‌تونی متن رو تایپ یا پیست کنی و همون‌طور بچینمش.',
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
    answer: (ctx) =>
        'بخش «کارها» قلب برنامه‌ست: کار اضافه کن، ساعت و یادآوری و اولویت بذار، کار تکراری بساز و به هدف وصلش کن. تیک بزنی باغت جون می‌گیره. برای سریع‌ترین راه، یا از نوار افزودن سریع تایپ کن یا با صدا بگو و من می‌چینمش.',
    more: (ctx) =>
        'ترفند باغبون: کار بزرگ رو به قدم‌های زیر نیم‌ساعت بشکن و برای هر قدم ساعت بذار؛ کار بدون ساعت معمولاً گم می‌شه. اولویت بالا رو فقط برای حداکثر سه کار نگه دار تا واقعاً معنی داشته باشه.',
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
    answer: (ctx) =>
        'هر عادت یه گیاهه توی باغت: انجامش بدی آبیاری می‌شه و رشد می‌کنه. یه روز نشد؟ گیاه فقط تشنه می‌مونه، نمی‌میره؛ زنجیره‌ت هم با «قطره‌های ذخیره» بخشنده حساب می‌شه، نه با یه لغزش نابود. عادت تازه رو کوچیک شروع کن؛ مثلاً «ده دقیقه کتاب» به‌جای «روزی یک ساعت مطالعه».',
    more: (ctx) =>
        'عادت خوب سه تا ویژگی داره: نشونهٔ واضح (بعد از صبحانه)، قدم خیلی کوچیک (دو دقیقه)، و پاداش فوری (تیک و آبیاری گیاه). هفته‌ای سه روز رو هدف بگیر، نه هفت روز کامل؛ باغ با ریتم واقعی تو رشد می‌کنه، نه با کمال‌گرایی.',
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
    answer: (ctx) =>
        'بخش «تمرکز» تایمر کار و استراحت داره؛ یه کار انتخاب کن، تایمر رو بزن و باغ ساکت می‌شه تا کارت تموم بشه. سر وقت با زنگ ملایم خبرت می‌کنم. شروع پیشنهادی من: ۲۵ دقیقه کار، ۵ دقیقه استراحت؛ گوشی رو هم بذار اون‌طرف اتاق.',
    more: (ctx) =>
        'اگه ۲۵ دقیقه زیاده، با ۱۰ دقیقه شروع کن؛ مغز با «فقط ده دقیقه» راحت‌تر راه می‌فته. وسط تمرکز فکر مزاحم اومد؟ روی کاغذ بنویسش و برگرد؛ نصف حواس‌پرتی از ترس فراموش‌کردنه.',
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
    answer: (ctx) =>
        'بخش «سلامت» ورزش، غذا، آب، خواب و ترک عادت‌های بد رو قدم‌به‌قدم ثبت می‌کنه و روندت رو نشونت می‌ده. من پزشک نیستم و تشخیص نمی‌دم؛ ولی برای ریتم روزانه کنارتم: خواب منظم، آب کافی، حرکت روزانه و ثبت صادقانه. اگه علامت یا درد جدی داری، حتماً با پزشک حرف بزن.',
    more: (ctx) =>
        'سه اهرم سادهٔ سلامت: ساعت خواب ثابت (حتی آخر هفته)، ده دقیقه پیاده‌روی بعد از غذا، و یه بطری آب که همیشه جلو چشمت باشه. ترک عادت بد هم توی باغ مثل علف هرزه؛ هر روز نکشیدن، یه قدم به ریشه‌کن‌شدنش نزدیکت می‌کنه و جاش عادت خوب می‌کاریم.',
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
    answer: (ctx) =>
        'هدف بزرگ رو توی بخش «هدف‌ها» به قدم‌های کوچیک (نقاط عطف) تقسیم می‌کنیم و کارهای روزانه رو بهش وصل می‌کنیم؛ هر قدم که برداری، کوه هدف نزدیک‌تر می‌شه و پیشرفتت رو واقعی می‌بینی. هدف خوب یعنی مشخص، قابل‌اندازه‌گیری و با تاریخ؛ «ورزش کنم» نه، «تا آخر ماه، هفته‌ای سه جلسه» آره.',
    more: (ctx) =>
        'اگه به هدفت نمی‌رسی، معمولاً مشکل اراده نیست؛ قدم بعدی‌ت مبهمه. از خودت بپرس: «همین امروز، کوچیک‌ترین قدم فیزیکی چیه؟» همون رو کار امروزت کن. هفته‌ای یه بار هم توی مربی، پیشرفت هدف‌ها رو مرور کن.',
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
    answer: (ctx) =>
        'بخش «یادگیری» کارت و آزمون کوتاه داره و با مرور فاصله‌دار، درست سر وقتی که داری فراموش می‌کنی کارت رو جلوت می‌ذاره. مسیر یادگیری بساز، روزی چند کارت تازه اضافه کن و مرورها رو عقب ننداز؛ ده دقیقهٔ هر روز از دو ساعتِ هفته‌ای یه بار قوی‌تره.',
    more: (ctx) =>
        'کارت خوب سؤال کوتاه و جواب کوتاهه؛ یه کارت، یه نکته. موقع مرور اول خودت جواب رو بگو، بعد برگردونش؛ همین تلاش برای یادآوری، حافظه رو می‌سازه.',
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
    answer: (ctx) =>
        '«مربی» بر اساس دادهٔ واقعی خودت پیشنهاد می‌ده، نه حدس و گمان: کارهای باز، عادت‌ها، تمرکز و ریتم روزت رو می‌بینه و قدم بعدی رو می‌گه. مربی‌های تخصصی هم برای بخش‌های مختلف داری. هر وقت حس کردی گم شدی، اول یه سر به مربی بزن.',
    more: (ctx) =>
        'پیشنهاد مربی رو مثل نظر یه رفیق باتجربه ببین، نه دستور. اگه ظرفیت امروزت کمه، پیشنهاد رو کوچیک‌تر کن و انجامش بده؛ انجامِ نصفه از برنامهٔ کاملِ انجام‌نشده بهتره.',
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
    answer: (ctx) =>
        'با حساب گوگل وارد بشی، اطلاعاتت خودکار و بی‌سروصدا توی فضای مخفی خودِ حساب گوگلت پشتیبان می‌گیره؛ دکمه و رمز اضافه‌ای در کار نیست. گوشی عوض کردی؟ با همون حساب وارد شو، همه‌چیز سر جاش برمی‌گرده. بدون گوگل هم برنامه کامل کار می‌کنه و داده‌ت روی گوشی خودته.',
    more: (ctx) =>
        'ورود با گوگل توی «پروفایل من»ه؛ فقط ورود و خروج رو می‌بینی، بقیه‌ش خودکاره. اگه اینترنتت به گوگل نرسه، پشتیبان محلی همچنان هست و چیزی از دست نمی‌ره.',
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
    answer: (ctx) =>
        'هستهٔ باغ همیشه رایگانه و اطلاعاتت همیشه مال خودته. نسخهٔ ویژه امکانات پیشرفته رو باز می‌کنه؛ ماهانه ۱۴۹٬۰۰۰ تومان، سالانه ۹۹۰٬۰۰۰ تومان و مادام‌العمر ۲٬۴۹۰٬۰۰۰ تومان، با ۷ روز آزمایشی رایگان و بدون نیاز به اطلاعات پرداخت. هر وقت خواستی از «پروفایل من» ببینش؛ عجله‌ای نیست.',
    more: (ctx) =>
        'نسخهٔ رایگان سقف‌های مشخصی داره (مثلاً تعداد عادت و هدف) ولی هیچ‌وقت داده‌ت رو قفل نمی‌کنه. اگه اشتراکت تموم بشه، باغت سر جاشه؛ فقط امکانات پیشرفته بسته می‌شن.',
  ),
  KnowledgeEntry(
    intent: AssistantIntent.character,
    triggers: [
      'شخصیت رو عوض',
      'ظاهرت رو عوض',
      'اسمت رو عوض',
      'لباست',
      'موهات',
      'شخصیت من',
    ],
    answer: (ctx) =>
        'ظاهر و اسمم رو می‌تونی از «پروفایل من» ← «شخصیت من» عوض کنی: پوست، مو، لباس، اکسسوری و اسم. هر طور بسازی‌م، همون‌طور کنارت می‌مونم؛ بالای صفحه، توی مربی و هر جا گیر کردی.',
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
    answer: (ctx) =>
        'بیا ساده بچینیمش: اول سه کار مهم فردا رو بنویس، برای هر کدوم ساعت بذار، بینشون استراحت و آبیاری عادت‌ها رو جا بده و یه کار کوچیک برای شروع روز انتخاب کن. دقیق‌ترش رو با «برنامه‌ریزی با صدا» بگو؛ حرف بزن، من مرتبش می‌کنم و خودت تأیید می‌کنی. موضوع و مهلتت رو هم بگی، قدم‌هاش رو با هم ریز می‌کنیم.',
    more: (ctx) =>
        'قانون ۱-۳-۵: یه کار بزرگ، سه کار متوسط، پنج کار کوچیک در روز. بیشتر از این یعنی برنامهٔ خیالی. شب قبل بچین، صبح فقط اجرا کن؛ تصمیم‌گیری صبحگاهی انرژی می‌خوره.',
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
        'می‌فهممت${ctx.callName}؛ باغ هم فصل خواب داره. امروز قرار نیست جبران همه‌چیز رو بکنی؛ فقط یه قدم دو دقیقه‌ای: یه عادت رو آبیاری کن یا کوچیک‌ترین کارت رو تیک بزن. حرکت کوچیک، انگیزه رو می‌سازه؛ برعکسش معمولاً کار نمی‌کنه. بگو الان سنگین‌ترین چیزی که رو دوشته چیه تا با هم ریزش کنیم.',
    more: (ctx) =>
        'اهمال‌کاری اغلب یعنی کار مبهمه یا از قضاوت می‌ترسیم، نه تنبلی. کار رو اون‌قدر کوچیک کن که مسخره به نظر بیاد: «فقط فایل رو باز کن». شروع که شد، ادامه‌دادن خیلی راحت‌تره. و یادت باشه گیاه تشنه نمی‌میره؛ برگشتن همیشه ممکنه.',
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
    answer: (ctx) =>
        'باغبون خوب هر روز یه کم آب می‌ده، نه یه روز سیل راه می‌ندازه. تو هم همون کار رو بکن: امروز فقط یه قدم. من اینجام و قدمت رو می‌بینم.',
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
    answer: (ctx) =>
        'شنیدمت${ctx.callName}. لازم نیست الان قوی باشی. یه لیوان آب بخور، چند نفس عمیق بکش و اگه می‌تونی ده دقیقه از صفحه دور شو. باغ امروز با یه آبیاری کوچیک هم راضیه؛ بقیه‌ش می‌مونه برای وقتی جون گرفتی. اگه این حال طول کشید یا سنگین شد، با یه آدم مطمئن یا مشاور حرف بزن؛ تنها موندن باهاش لازم نیست.',
    more: (ctx) =>
        'برای همین حالا: کارهای امروز رو به «حتماً» و «اگه شد» تقسیم کن و دومی‌ها رو بدون عذاب وجدان بذار کنار. استراحت هم بخشی از برنامه‌ست، نه جایزهٔ بعد از برنامه.',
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
        'من خوبم؛ توی باغ همیشه یه جوانهٔ تازه هست. تو چطوری${ctx.callName}؟ اگه حوصله‌ت سر رفته، یه عادت کوچیک آبیاری کنیم یا برای فردات یه برنامهٔ سبک بچینیم؟',
  ),
  KnowledgeEntry(
    intent: AssistantIntent.thanks,
    triggers: ['مرسی', 'ممنون', 'دستت درد نکنه', 'عالی بود', 'دمت گرم'],
    answer: (ctx) =>
        'خواهش می‌کنم${ctx.callName}؛ باغبونی با تو خوش می‌گذره. قدم بعدی رو هم با هم برمی‌داریم.',
  ),
  KnowledgeEntry(
    intent: AssistantIntent.bye,
    triggers: ['خداحافظ', 'بای', 'میبینمت', 'رفتم', 'شب خوش'],
    answer: (ctx) =>
        'خداحافظ${ctx.callName}! باغت رو آب دادم و نگهش می‌دارم؛ برگشتی از همون‌جا ادامه می‌دیم.',
  ),
];

/// Honest fallback: never pretend to know what it doesn't.
String assistantFallback(AssistantContext ctx) =>
    'این یکی رو دقیق بلد نیستم${ctx.callName} و نمی‌خوام از خودم دربیارم. ولی توی اینا قوی‌ام: آموزش همهٔ بخش‌های برنامه، چیدن روز و هفته، عادت و هدف و تمرکز، و قدم کوچیک وقتی خسته‌ای. یه جور دیگه بپرس یا بگو «چیکار می‌تونی بکنی؟» تا راهنمایی‌ت کنم.';

/// «بیشتر بگو» when the last topic has no expansion.
String assistantNoMore(AssistantContext ctx) =>
    'دربارهٔ این موضوع هر چی داشتم گفتم. یه سؤال تازه بپرس؛ مثلاً «امروز چیکار کنم؟» یا «عادت‌ها چطور کار می‌کنن؟»';
