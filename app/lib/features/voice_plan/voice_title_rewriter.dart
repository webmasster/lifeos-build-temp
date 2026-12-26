/// Spoken-title rewriting for voice planning («برنامه‌ریزی با صدا»).
///
/// Pure Dart: no Flutter, no I/O. Dictation produces sentences —
/// «می‌خوام صبح بیدار شم», «فردا جلسه دارم با علی ساعت نه» (day and
/// time already consumed by the parser), «باید صبحانه بخورم» — but a
/// plan list wants tidy professional titles: «بیداری», «جلسه با علی»,
/// «صبحانه». This rewriter turns the parsed title remainder into
/// that title, deterministically and conservatively:
///
/// * Fillers and scaffolding go: «می‌خوام», «باید», «لطفاً»,
///   «مثلاً», «خب», a leading «یه», a schedule daypart stuck to the
///   edge («صبح بیدار شم»), the object marker «رو».
/// * Verb phrases become noun titles where that is natural Persian:
///   «بیدار شم» → «بیداری», «ورزش کنم» → «ورزش», «خرید کنم» →
///   «خرید», «تماس بگیرم با علی» → «تماس با علی», «زنگ بزنم به
///   علی» → «تماس با علی», «برم باشگاه» → «باشگاه», «کلاس دارم» →
///   «کلاس», «شیر بخرم» → «خرید شیر», «قبض رو پرداخت کنم» →
///   «پرداخت قبض».
/// * Person / place / object details the user actually said are
///   kept, in the user's own words and order. Nothing is invented:
///   no person, place or activity appears that was not spoken, and
///   colloquial nouns («مهمونی», «خونه مامانم») are not respelled.
/// * Negation («نمی‌رم», «نباید»), questions, and sentences no rule
///   understands are kept verbatim with [VoiceTitleRewrite.confident]
///   false — the review screen shows the original spoken line under
///   every rewritten title, so a wrong tidy-up is always visible and
///   one tap from correction.
///
/// Typed quick-add titles are deliberately NOT rewritten: typed text
/// is already the user's chosen wording. Only dictated (or
/// voice-page typed-fallback) plan titles pass through here.
library;

/// The outcome of rewriting one spoken title.
class VoiceTitleRewrite {
  const VoiceTitleRewrite({
    required this.title,
    required this.original,
    required this.confident,
  });

  /// The tidy title to show and save.
  final String title;

  /// The spoken title remainder before rewriting (schedule words
  /// already removed by the parser).
  final String original;

  /// False when no rule understood the sentence (or a safety guard
  /// fired) and [title] is the original, or only filler-stripped.
  final bool confident;

  bool get changed => title != original;
}

abstract final class VoiceTitleRewriter {
  static VoiceTitleRewrite rewrite(String raw) {
    final original = raw
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .replaceAll(RegExp(r'[\s،,؛;.:؟?!…]+$'), '');
    if (original.isEmpty) {
      return VoiceTitleRewrite(
        title: original,
        original: original,
        confident: false,
      );
    }

    // Safety guards: negation and questions keep their meaning only
    // verbatim. «نمی‌خوام برم» must never become «برم»/a place.
    final guarded =
        RegExp(
          r'(نمی‌|نمی\s|نباید|ندارم|نمی‌خوام|نمیخوام)',
          unicode: true,
        ).hasMatch(original) ||
        RegExp(
          r'^(چرا|چطور|چگونه|کی|کجا|چقدر|آیا)\s',
          unicode: true,
        ).hasMatch(original);
    if (guarded) {
      return VoiceTitleRewrite(
        title: original,
        original: original,
        confident: false,
      );
    }

    var tokens = _canonicalize(original).split(' ');
    var matched = false;

    // Filler scaffolding, anywhere it stands.
    for (final filler in const [
      'می‌خوام',
      'می‌خواهم',
      'می‌خواستم',
      'خواستم',
      'باید',
      'بایستی',
      'لطفاً',
      'لطفا',
      'مثلاً',
      'مثلا',
    ]) {
      if (tokens.remove(filler)) matched = true;
      while (tokens.remove(filler)) {}
    }

    // Leading fillers, repeatedly («خب ببین یه جلسه دارم»).
    const leadingFillers = {
      'خب',
      'ببین',
      'راستش',
      'یعنی',
      'آخه',
      'قراره',
      'که',
      'اوم',
    };
    while (tokens.length > 1 && leadingFillers.contains(tokens.first)) {
      tokens.removeAt(0);
      matched = true;
    }
    if (tokens.length > 2 &&
        tokens[0] == 'دوست' &&
        (tokens[1] == 'دارم' || tokens[1] == 'داریم')) {
      tokens = tokens.sublist(2);
      matched = true;
    }
    // A leading «یه/یک» before a noun is speech filler («یه جلسه
    // دارم» → «جلسه»); quantities keep it («یک کیلو سیب»).
    const units = {'کیلو', 'لیتر', 'متر', 'گرم', 'روز', 'ساعت', 'دقیقه'};
    if (tokens.length > 1 &&
        (tokens.first == 'یه' || tokens.first == 'یک') &&
        !units.contains(tokens[1])) {
      tokens.removeAt(0);
      matched = true;
    }

    // Verb-phrase passes: specific compounds first, generic
    // light-verb drops after; repeat until stable («می‌خوام برم
    // خرید کنم» → «خرید»).
    for (var pass = 0; pass < 4; pass++) {
      final before = tokens.join(' ');
      tokens = _rewritePass(tokens, () => matched = true);
      if (tokens.join(' ') == before) break;
    }

    // Schedule dayparts stuck to an edge belong to the chips, not
    // the title («صبح بیدار شم» → «بیداری»). Compounds keep theirs
    // («شب شعر»).
    const dayparts = {'صبح', 'ظهر', 'عصر', 'غروب', 'شب', 'بامداد'};
    const daypartCompounds = {'شعر', 'بخیر', 'نشینی', 'نشین', 'زنده‌داری'};
    while (tokens.length > 1 &&
        dayparts.contains(tokens.first) &&
        !daypartCompounds.contains(tokens[1])) {
      tokens.removeAt(0);
      matched = true;
    }
    while (tokens.length > 1 && dayparts.contains(tokens.last)) {
      tokens.removeLast();
      matched = true;
    }
    // «زود» is schedule colour, like a daypart («زود بیدار شم»).
    if (tokens.length > 1 && tokens.remove('زود')) matched = true;
    // Trailing «هم/دیگه» after the verb is gone («جلسه هم دارم»),
    // and a dangling «و» left by segmentation («بیدار شم و»).
    while (tokens.length > 1 &&
        (tokens.last == 'هم' || tokens.last == 'دیگه' || tokens.last == 'و') &&
        tokens[tokens.length - 2] != 'جای') {
      tokens.removeLast();
      matched = true;
    }
    while (tokens.length > 1 && tokens.first == 'و') {
      tokens.removeAt(0);
      matched = true;
    }

    final title = tokens.join(' ').trim();
    if (title.isEmpty) {
      return VoiceTitleRewrite(
        title: original,
        original: original,
        confident: false,
      );
    }
    // A long sentence no rule touched stays verbatim and unsure;
    // short noun titles («شام خونه مامانم») are already tidy.
    final confident = matched || tokens.length <= 4;
    return VoiceTitleRewrite(
      title: title,
      original: original,
      confident: confident,
    );
  }

  /// Joins spaced/ASR-flattened verb prefixes so the token rules
  /// see one spelling: «می خوام» / «میخوام» → «می‌خوام».
  static String _canonicalize(String text) {
    var out = text;
    const stems = [
      'خوام',
      'خواهم',
      'کنم',
      'کنیم',
      'رم',
      'روم',
      'شم',
      'شوم',
      'خورم',
      'گیرم',
      'دم',
      'زنم',
      'نویسم',
      'خونم',
      'بینم',
      'خرم',
      'فرستم',
      'خوابم',
      'دوم',
    ];
    for (final stem in stems) {
      out = out
          .replaceAll('می $stem', 'می‌$stem')
          .replaceAll('می$stem', 'می‌$stem');
    }
    return out;
  }

  /// One pass of verb-phrase rules over [tokens]. [onMatch] fires
  /// when any rule changed something.
  static List<String> _rewritePass(
    List<String> tokens,
    void Function() onMatch,
  ) {
    var t = List<String>.of(tokens);

    bool has(String w) => t.contains(w);
    int idx(String w) => t.indexOf(w);
    void drop(String w) {
      if (t.remove(w)) onMatch();
    }

    void dropAny(List<String> words) {
      for (final w in words) {
        drop(w);
      }
    }

    // Object marker «رو» is removed only by the rules that
    // consume its verb («این کار رو دارم» → «این کار»), never
    // blanket-stripped: a sentence no rule understands must stay
    // verbatim («زنگ خونه رو بزنم»).
    void dropTrailingObjectMarker() {
      if (t.length > 1 && (t.last == 'رو' || t.last == 'را')) {
        t.removeLast();
      }
    }

    // --- Calls and messages: person detail kept, verb noun-ified.
    // «زنگ بزنم به علی» / «به علی زنگ بزنم» / «تلفن بزنم به علی»
    // → «تماس با علی».
    if ((has('زنگ') || has('تلفن')) &&
        !has('خونه') &&
        !has('آیفون') &&
        t.any((w) => const {'بزنم', 'می‌زنم', 'بزن', 'بزنیم'}.contains(w))) {
      final person = _afterPreposition(t, 'به');
      t = person == null ? ['تماس'] : ['تماس', 'با', ...person];
      onMatch();
      return t;
    }
    // «تماس بگیرم با علی» / «با علی تماس بگیرم» → «تماس با علی».
    if (has('تماس') &&
        t.any(
          (w) => const {'بگیرم', 'می‌گیرم', 'بگیر', 'بگیریم'}.contains(w),
        )) {
      dropAny(['بگیرم', 'می‌گیرم', 'بگیر', 'بگیریم']);
      if (t.first != 'تماس') {
        t.remove('تماس');
        t = ['تماس', ...t];
      }
      onMatch();
      return t;
    }
    // «پیام بدم به علی» → «پیام به علی»; «ایمیل بفرستم به علی» →
    // «ایمیل به علی» (spoken preposition kept).
    for (final noun in const ['پیام', 'پیامک', 'ایمیل']) {
      if (has(noun) &&
          t.any(
            (w) => const {
              'بدم',
              'می‌دم',
              'بفرستم',
              'می‌فرستم',
              'بزنم',
              'می‌زنم',
            }.contains(w),
          )) {
        dropAny(['بدم', 'می‌دم', 'بفرستم', 'می‌فرستم', 'بزنم', 'می‌زنم']);
        if (t.first != noun) {
          t.remove(noun);
          t = [noun, ...t];
        }
        onMatch();
        return t;
      }
    }

    // --- Fixed noun-ifications.
    // «بیدار شم/بشم/می‌شم» → «بیداری».
    if (has('بیدار') &&
        t.any(
          (w) =>
              const {'شم', 'بشم', 'می‌شم', 'بشوم', 'شدن', 'بشیم'}.contains(w),
        )) {
      final at = idx('بیدار');
      t[at] = 'بیداری';
      dropAny(['شم', 'بشم', 'می‌شم', 'بشوم', 'شدن', 'بشیم']);
      onMatch();
      return t;
    }
    // «آماده بشم» → «آماده شدن».
    if (has('آماده') &&
        t.any((w) => const {'شم', 'بشم', 'می‌شم', 'بشوم'}.contains(w))) {
      dropAny(['شم', 'بشم', 'می‌شم', 'بشوم']);
      t.add('شدن');
      onMatch();
      return t;
    }
    // «بخوابم» → «خواب»; «بدوم» → «دویدن».
    for (final entry in const {
      'بخوابم': 'خواب',
      'می‌خوابم': 'خواب',
      'بخوابیم': 'خواب',
      'بدوم': 'دویدن',
      'می‌دوم': 'دویدن',
    }.entries) {
      if (has(entry.key)) {
        t[idx(entry.key)] = entry.value;
        onMatch();
        return t;
      }
    }

    // --- Object-first verb phrases → noun + object.
    // «شیر بخرم» → «خرید شیر», «قبض پرداخت کنم» → «پرداخت قبض»,
    // «پروژه تحویل بدم» → «تحویل پروژه», «غذا سفارش بدم» →
    // «سفارش غذا», «ایمیل چک کنم» → «بررسی ایمیل», …
    const objectVerbs = <String, List<String>>{
      'خرید': ['بخرم', 'می‌خرم', 'بخریم'],
      'فروش': ['بفروشم', 'می‌فروشم'],
      'پرداخت': ['پرداخت'],
      'تحویل': ['تحویل'],
      'سفارش': ['سفارش'],
      'رزرو': ['رزرو'],
      'بررسی': ['چک'],
      'تمیزکاری': ['تمیز'],
      'شروع': ['شروع'],
      'اتمام': ['تموم', 'تمام'],
      'ادامه': ['ادامه'],
    };
    // «چک» (a bank cheque) and «تمیز» (clean, adjective) only
    // count as verbs with «کنم» beside them.
    final hasKonam = t.any((w) => const {'کنم', 'می‌کنم', 'کنیم'}.contains(w));
    for (final entry in objectVerbs.entries) {
      for (final marker in entry.value) {
        if (!has(marker)) continue;
        if ((marker == 'چک' || marker == 'تمیز') && !hasKonam) continue;
        final rest = List<String>.of(t)
          ..remove(marker)
          ..removeWhere(
            (w) => const {
              'کنم',
              'می‌کنم',
              'کنیم',
              'بدم',
              'می‌دم',
              'بگیرم',
              'می‌گیرم',
              'رو',
              'را',
            }.contains(w),
          );
        // Only reorder a plain object; a با/به phrase means the
        // spoken order already reads as a title («پرداخت قبض»).
        if (rest.isEmpty || rest.contains('با') || rest.contains('به')) {
          continue;
        }
        t = [entry.key, ...rest];
        onMatch();
        return t;
      }
    }
    // «گزارش بنویسم» → «نوشتن گزارش»; «علی ببینم» → «دیدن علی»;
    // «غذا درست کنم» → «درست کردن غذا»; «اتاق مرتب کنم» →
    // «مرتب کردن اتاق».
    const infinitiveHeads = <String, List<String>>{
      'نوشتن': ['بنویسم', 'می‌نویسم', 'بنویسیم'],
      'دیدن': ['ببینم', 'می‌بینم'],
      'درست کردن': ['درست'],
      'مرتب کردن': ['مرتب'],
    };
    for (final entry in infinitiveHeads.entries) {
      for (final marker in entry.value) {
        if (!has(marker)) continue;
        // «درست/مرتب» are adjectives without «کنم» («کار درست»).
        if ((marker == 'درست' || marker == 'مرتب') && !hasKonam) continue;
        final rest = List<String>.of(t)
          ..remove(marker)
          ..removeWhere(
            (w) => const {'کنم', 'می‌کنم', 'کنیم', 'رو', 'را'}.contains(w),
          );
        if (rest.isEmpty || rest.contains('با') || rest.contains('به')) {
          continue;
        }
        t = [...entry.key.split(' '), ...rest];
        onMatch();
        return t;
      }
    }
    // «درس بخونم» → «درس خواندن» (object stays first, as spoken).
    if (t.any((w) => const {'بخونم', 'می‌خونم', 'بخوانم'}.contains(w))) {
      dropAny(['رو', 'را']);
      for (final verb in const ['بخونم', 'می‌خونم', 'بخوانم']) {
        if (has(verb)) t[idx(verb)] = 'خواندن';
      }
      onMatch();
      return t;
    }

    // --- Going somewhere: the place is the title.
    // «برم باشگاه» / «باشگاه می‌رم» / «برم به باشگاه» → «باشگاه»;
    // «سفر می‌رم» → «سفر»; «پیش علی برم» → «پیش علی».
    if (t.length > 1 &&
        t.any(
          (w) => const {
            'برم',
            'بروم',
            'می‌رم',
            'می‌روم',
            'بریم',
            'رفتن',
          }.contains(w),
        )) {
      dropAny(['برم', 'بروم', 'می‌رم', 'می‌روم', 'بریم', 'رفتن']);
      if (t.length > 1 && t.first == 'به') t.removeAt(0);
      if (t.isNotEmpty) {
        onMatch();
        return t;
      }
      return tokens;
    }

    // --- Eating/drinking a named thing: the thing is the title.
    const consumables = {
      'صبحانه',
      'ناهار',
      'شام',
      'غذا',
      'چای',
      'قهوه',
      'دارو',
      'قرص',
      'میوه',
      'سالاد',
      'سوپ',
      'آب',
    };
    if (t.any(consumables.contains) &&
        t.any(
          (w) => const {
            'بخورم',
            'می‌خورم',
            'بخوریم',
            'بنوشم',
            'می‌نوشم',
          }.contains(w),
        )) {
      dropAny(['بخورم', 'می‌خورم', 'بخوریم', 'بنوشم', 'می‌نوشم']);
      onMatch();
      return t;
    }

    // --- «انجام بدم» is pure scaffolding («خرید خونه رو انجام
    // بدم» → «خرید خونه»).
    if (has('انجام') &&
        t.any((w) => const {'بدم', 'می‌دم', 'بگیرم'}.contains(w))) {
      dropAny(['انجام', 'بدم', 'می‌دم']);
      dropTrailingObjectMarker();
      if (t.isNotEmpty) {
        onMatch();
        return t;
      }
      return tokens;
    }

    // --- Generic light verbs: noun + verb → noun.
    // «کلاس دارم» → «کلاس», «جلسه دارم با علی» → «جلسه با علی»,
    // «ورزش کنم» → «ورزش», «فوتبال بازی کنم» → «فوتبال»,
    // «تصمیم بگیرم» → «تصمیم», «دوش بگیرم» → «دوش».
    if (has('بازی') &&
        t.any((w) => const {'کنم', 'می‌کنم', 'کنیم'}.contains(w)) &&
        t.length > 2) {
      dropAny(['بازی', 'کنم', 'می‌کنم', 'کنیم']);
      onMatch();
      return t;
    }
    // «دوست دارم» / «خبر دارم» keep their verb: dropping it
    // changes the meaning.
    if (t.length > 1 &&
        !has('دوست') &&
        !has('خبر') &&
        t.any((w) => const {'دارم', 'داریم'}.contains(w))) {
      dropAny(['دارم', 'داریم']);
      dropTrailingObjectMarker();
      onMatch();
      return t;
    }
    if (t.length > 1 &&
        t.any(
          (w) => const {'کنم', 'می‌کنم', 'کنیم', 'بکنم', 'کردن'}.contains(w),
        )) {
      dropAny(['کنم', 'می‌کنم', 'کنیم', 'بکنم']);
      // «درست کردن غذا» / «مرتب کردن اتاق» keep their کردن.
      if (!has('درست') && !has('مرتب')) drop('کردن');
      dropTrailingObjectMarker();
      onMatch();
      return t;
    }
    if (t.length > 1 &&
        t.any((w) => const {'بگیرم', 'می‌گیرم', 'بگیریم'}.contains(w))) {
      dropAny(['بگیرم', 'می‌گیرم', 'بگیریم']);
      onMatch();
      return t;
    }
    // «پیامک بزنم» → «پیامک», but an instrument keeps its verb
    // («گیتار بزنم» is not «گیتار»).
    const instruments = {
      'ساز',
      'گیتار',
      'پیانو',
      'ویولن',
      'تار',
      'سه‌تار',
      'قدم',
      'دور',
      'خونه',
      'آیفون',
    };
    if (t.length > 1 &&
        !t.any(instruments.contains) &&
        t.any((w) => const {'بزنم', 'می‌زنم', 'بزنیم'}.contains(w))) {
      dropAny(['بزنم', 'می‌زنم', 'بزنیم']);
      onMatch();
      return t;
    }
    // Trailing «هست»: «تولد علی هست» → «تولد علی».
    if (t.length > 1 && (t.last == 'هست' || t.last == 'هستش')) {
      t.removeLast();
      onMatch();
      return t;
    }

    return t;
  }

  /// Tokens after the first [preposition], or null. The person /
  /// place detail exactly as spoken («به علی رضایی» keeps both).
  static List<String>? _afterPreposition(List<String> t, String preposition) {
    final at = t.indexOf(preposition);
    if (at < 0 || at + 1 >= t.length) return null;
    final rest = t.sublist(at + 1)
      ..removeWhere(
        (w) =>
            const {'زنگ', 'تلفن', 'بزنم', 'می‌زنم', 'بزن', 'بزنیم'}.contains(w),
      );
    return rest.isEmpty ? null : rest;
  }
}
