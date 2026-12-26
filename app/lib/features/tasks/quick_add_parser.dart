/// Persian natural-language quick-add parser (Todoist / راهمون pattern).
///
/// Pure Dart: no Flutter, no I/O. One free-text sentence goes in, a
/// structured [QuickAddResult] comes out — title plus whatever date,
/// time, recurrence, priority and #tags the sentence carried. The UI
/// shows the parsed pieces as removable chips; tapping a chip re-runs
/// the parser with that field in [QuickAddParser.parse]'s `ignored`
/// set, which leaves the token in the title instead of consuming it.
///
/// ## Supported grammar
///
/// Dates (Jalali, Persian / Arabic / Latin digits):
/// * «امروز», «فردا», «پس‌فردا» (also «پس فردا» / «پسفردا»), «امشب»
///   (today + 20:00 unless a time is given).
/// * Weekday names «شنبه» … «جمعه» (all ZWNJ/space spellings of
///   یک‌شنبه / سه‌شنبه / پنج‌شنبه). A bare weekday is its next
///   occurrence; if today already is that weekday it means today
///   («شنبه آینده» / «شنبه بعد» forces the strictly-future one).
/// * Absolute Jalali «۱۵ آذر» / «15 آذر», optional year «۱۵ آذر ۱۴۰۵»,
///   optional «ماه» suffix. Without a year, a day that already passed
///   this Jalali year rolls to next year; an explicit past year is
///   kept as written (the chip can be tapped away). Word days work
///   too: «پانزدهم آذر», «سوم دی», «بیست و پنج آذر» (voice planning
///   transcripts spell numbers out).
/// * «هفته آینده» (+۷ روز), «ماه آینده» (same Jalali day next month,
///   clamped), «۳ روز دیگه» / «۲ هفته دیگر», and the word-number
///   forms «سه روز دیگه», «دو هفته دیگه», «یک ماه بعد». «هفته بعد
///   دوشنبه» / «دوشنبه هفته بعد» is that weekday of next week.
///
/// Times:
/// * «ساعت ۹», «ساعت ۹:۳۰», «۹:۳۰», «ساعت نه و نیم», «۹ و نیم صبح».
/// * Dayparts: «۹ صبح», «۵ عصر», «۸ شب», «۱۲ ظهر», «۳ بامداد»,
///   «۶ غروب». Bare «ظهر» means 12:00. A bare daypart right next to a
///   date word («فردا صبح», «صبح فردا», «فردا شب») means 09:00 /
///   12:00 / 17:00 / 20:00 («صبح زود» = 07:00).
/// * Word hours یک…دوازده work with «ساعت» or a daypart
///   («ساعت نه», «نه صبح»); «و نیم» = :30, «و ربع» = :15. A bare
///   «پنج و ربع» / «شش و چهل و پنج دقیقه» (no «ساعت», no daypart)
///   is also a time — dictation drops the «ساعت» — unless «ساعت»
///   follows it («دو و نیم ساعت» is a duration, not 14:30).
///   Minute words: «و بیست دقیقه», «و چهل و پنج دقیقه».
///
/// Heuristics (documented, chip-removable):
/// * A bare hour ۱–۶ with no daypart is read as afternoon/evening
///   («ساعت ۵» = 17:00, «۵:۳۰» = 17:30); ۷–۱۲ stay as written
///   («ساعت ۹» = 09:00, «ساعت ۱۲» = 12:00). ۱۳–۲۳ are 24-hour.
///   «۱۲ شب» = 00:00, «۱۲ صبح» = 00:00, «۱ ظهر» = 13:00.
/// * Time with no date means today; if that moment already passed it
///   rolls to tomorrow («ساعت ۹» typed at 10:00 → tomorrow 09:00).
///   An explicit date is never rolled: «امروز ساعت ۹» typed at 10:00
///   stays today 09:00, exactly as written.
/// * Date with no time is due 09:00 — the same default the task
///   editor sheet uses.
///
/// Recurrence: «هر روز»/«روزانه», «هر هفته»/«هفتگی», «هر ماه»/
/// «ماهانه», «هر سال», «هر شنبه» (any weekday), «روزهای زوج» /
/// «روزهای فرد» (even/odd Jalali day-of-month), «یک روز در میان».
/// The first occurrence becomes the due date (today, or the next
/// matching day; if an explicit time today already passed, the next
/// occurrence). NOTE: the task model has no recurrence column yet, so
/// the UI persists only the first occurrence and preserves the
/// recurrence text in the task notes — never silently dropped, never
/// faked. Same for #tags: parsed and previewed, preserved in notes.
///
/// Priority (model: 0 low / 1 medium / 2 high): «اولویت بالا» /
/// «اولویت زیاد» / «اولویت ۱» → high, «اولویت متوسط» / «اولویت ۲» →
/// medium, «اولویت کم» / «اولویت پایین» / «اولویت ۳» → low; bare
/// «مهم» / «مهمه» / «فوری» → high (but not «مهم نیست»); a standalone
/// «!» or «!!»+ → high. A single «!» glued to a word («مبارک!») is
/// punctuation, not a marker.
///
/// Safety rails:
/// * A bare number is never a date or time: «خرید ۲ کیلو سیب»,
///   «خواندن ۲۰ صفحه» and phone numbers stay in the title.
/// * First date / time / priority / recurrence wins; later ones stay
///   in the title where the user can see them.
/// * If consuming the tokens would leave an empty title («فردا» on
///   its own), the whole text is the title and nothing is parsed.
library;

import 'package:shamsi_date/shamsi_date.dart';

/// A parsed piece the user can tap away in the preview chips.
enum QuickAddField { date, time, recurrence, priority, tags }

enum QuickAddRecurrenceKind {
  daily,
  weekly,
  monthly,
  yearly,
  weeklyWeekday,
  evenDays,
  oddDays,
  everyOtherDay,
}

/// A parsed recurrence phrase. [labelFa] is the chip text.
class QuickAddRecurrence {
  const QuickAddRecurrence({
    required this.kind,
    required this.labelFa,
    this.weekday,
  });

  final QuickAddRecurrenceKind kind;
  final String labelFa;

  /// shamsi_date weekday (1 = Saturday … 7 = Friday) for
  /// [QuickAddRecurrenceKind.weeklyWeekday], else null.
  final int? weekday;
}

/// The structured result of parsing one quick-add sentence.
class QuickAddResult {
  const QuickAddResult({
    required this.title,
    this.dueAt,
    this.hasExplicitDate = false,
    this.hasExplicitTime = false,
    this.dateLabelFa,
    this.timeLabelFa,
    this.recurrence,
    this.priority,
    this.tags = const [],
    this.matchedText = const {},
    this.emptyTitleFallback = false,
  });

  /// The unparsed remainder — the task title.
  final String title;

  /// Due moment, or null for "no date". Date-only input lands at
  /// 09:00 (editor-sheet default); time-only input lands today, or
  /// tomorrow when today's moment already passed.
  final DateTime? dueAt;

  /// True when a date token was consumed (vs. derived from a
  /// recurrence or from a bare time).
  final bool hasExplicitDate;

  /// True when a time token was consumed (vs. the 09:00 default).
  final bool hasExplicitTime;

  /// Chip label for the date, e.g. «فردا، ۲۲ آذر». Null when there is
  /// no explicit date token.
  final String? dateLabelFa;

  /// Chip label for the time, e.g. «ساعت ۱۷:۰۰». Null when no time
  /// token was consumed.
  final String? timeLabelFa;

  final QuickAddRecurrence? recurrence;

  /// 0 low / 1 medium / 2 high, or null when no marker was parsed
  /// (the caller applies the model default of 1).
  final int? priority;

  /// #tags without the '#', in order of appearance.
  final List<String> tags;

  /// The exact source text consumed per field (for tests/debugging).
  final Map<QuickAddField, String> matchedText;

  /// True when parsing would have emptied the title, so the full
  /// text was kept as the title and nothing was parsed.
  final bool emptyTitleFallback;

  bool get hasChips =>
      dateLabelFa != null ||
      timeLabelFa != null ||
      recurrence != null ||
      priority != null ||
      tags.isNotEmpty;

  /// Notes text preserving what the task model cannot store yet
  /// (recurrence + tags), or null when there is nothing to preserve.
  /// Honest by construction: it says the recurrence is not automatic.
  String? get preservationNoteFa {
    final parts = <String>[];
    if (recurrence != null) {
      parts.add(
        'تکرار: ${recurrence!.labelFa} '
        '(فعلاً خودکار تکرار نمی‌شود؛ فقط اولین نوبت ساخته شده است.)',
      );
    }
    if (tags.isNotEmpty) {
      parts.add('برچسب: ${tags.map((t) => '#$t').join(' ')}');
    }
    return parts.isEmpty ? null : parts.join('\n');
  }
}

// ---------------------------------------------------------------------------
// Lexicon
// ---------------------------------------------------------------------------

const _monthsFa = [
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

/// Weekday spellings → shamsi_date weekDay (1 = Saturday … 7 = Friday).
const _weekdaySpellings = <String, int>{
  'شنبه': 1,
  'یک‌شنبه': 2,
  'یکشنبه': 2,
  'یک شنبه': 2,
  'دوشنبه': 3,
  'دو‌شنبه': 3,
  'سه‌شنبه': 4,
  'سهشنبه': 4,
  'سه شنبه': 4,
  'چهارشنبه': 5,
  'چهار‌شنبه': 5,
  'پنج‌شنبه': 6,
  'پنجشنبه': 6,
  'پنج شنبه': 6,
  'جمعه': 7,
};

const _weekdayNamesFa = [
  'شنبه',
  'یکشنبه',
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
];

const _hourWords = <String, int>{
  'یک': 1,
  'دو': 2,
  'سه': 3,
  'چهار': 4,
  'پنج': 5,
  'شش': 6,
  'هفت': 7,
  'هشت': 8,
  'نه': 9,
  'ده': 10,
  'یازده': 11,
  'دوازده': 12,
};

/// Jalali day-of-month words (cardinal + ordinal) → day 1..31.
/// Dictation spells dates out: «پانزدهم آذر», «سوم دی».
const _dayWords = <String, int>{
  'یک': 1,
  'یکم': 1,
  'اول': 1,
  'دو': 2,
  'دوم': 2,
  'سه': 3,
  'سوم': 3,
  'چهار': 4,
  'چهارم': 4,
  'پنج': 5,
  'پنجم': 5,
  'شش': 6,
  'ششم': 6,
  'هفت': 7,
  'هفتم': 7,
  'هشت': 8,
  'هشتم': 8,
  'نه': 9,
  'نهم': 9,
  'ده': 10,
  'دهم': 10,
  'یازده': 11,
  'یازدهم': 11,
  'دوازده': 12,
  'دوازدهم': 12,
  'سیزده': 13,
  'سیزدهم': 13,
  'چهارده': 14,
  'چهاردهم': 14,
  'پانزده': 15,
  'پانزدهم': 15,
  'شانزده': 16,
  'شانزدهم': 16,
  'هفده': 17,
  'هفدهم': 17,
  'هجده': 18,
  'هجدهم': 18,
  'نوزده': 19,
  'نوزدهم': 19,
  'بیست': 20,
  'بیستم': 20,
  'بیست و یک': 21,
  'بیست و یکم': 21,
  'بیست و دو': 22,
  'بیست و دوم': 22,
  'بیست و سه': 23,
  'بیست و سوم': 23,
  'بیست و چهار': 24,
  'بیست و چهارم': 24,
  'بیست و پنج': 25,
  'بیست و پنجم': 25,
  'بیست و شش': 26,
  'بیست و ششم': 26,
  'بیست و هفت': 27,
  'بیست و هفتم': 27,
  'بیست و هشت': 28,
  'بیست و هشتم': 28,
  'بیست و نه': 29,
  'بیست و نهم': 29,
  'سی': 30,
  'سی‌ام': 30,
  'سی ام': 30,
  'سی و یک': 31,
  'سی و یکم': 31,
};

/// Minute words after «و» in a time phrase: «شش و چهل و پنج دقیقه».
const _minuteWords = <String, int>{
  'پنج': 5,
  'ده': 10,
  'پانزده': 15,
  'بیست': 20,
  'بیست و پنج': 25,
  'سی': 30,
  'سی و پنج': 35,
  'چهل': 40,
  'چهل و پنج': 45,
  'پنجاه': 50,
  'پنجاه و پنج': 55,
};

/// Small cardinal words for relative dates: «سه روز دیگه».
const _smallNumberWords = <String, int>{
  'یک': 1,
  'دو': 2,
  'سه': 3,
  'چهار': 4,
  'پنج': 5,
  'شش': 6,
  'هفت': 7,
  'هشت': 8,
  'نه': 9,
  'ده': 10,
};

/// Daypart word → hour when it stands bare next to a date word.
const _bareDaypartHour = <String, int>{
  'صبح': 9,
  'ظهر': 12,
  'عصر': 17,
  'غروب': 18,
  'شب': 20,
};

const _digits = r'[0-9۰-۹٠-٩]';
const _zwnj = '‌';

/// Not preceded/followed by a letter, digit or ZWNJ — a Persian-safe
/// word boundary (Dart's \b only knows ASCII word characters).
const _before =
    r'(?<![\p{L}\p{N}_'
    '$_zwnj'
    r'])';
const _after =
    r'(?![\p{L}\p{N}_'
    '$_zwnj'
    r'])';

String _alt(Iterable<String> words) {
  final sorted = words.toList()..sort((a, b) => b.length.compareTo(a.length));
  return sorted.map(RegExp.escape).join('|');
}

// Compiled-once grammar patterns. The unicode lookbehind
// patterns with long alternations are expensive to compile and
// parse() runs per keystroke / per voice partial — rebuilding
// them per call made live voice items lag seconds behind.
final _weekdayAlt = _alt(_weekdaySpellings.keys);
final _monthAlt = _alt(_monthsFa);
final _hourWordsAlt = _alt(_hourWords.keys);
const _daypartsAlt = 'صبح|بامداد|ظهر|عصر|غروب|شب';
final _minutePhrase =
    '(?:نیم|یک\\s+ربع|سه\\s+ربع|ربع'
    '|(?:${_alt(_minuteWords.keys)}|$_digits{1,2})\\s+دقیقه)';

final _recurrenceWeekdayRe = RegExp(
  '$_before(?:هر\\s+($_weekdayAlt))$_after',
  unicode: true,
);
final _absoluteRe = RegExp(
  '$_before($_digits{1,2})(?:م|ام)?\\s+($_monthAlt)'
  '(?:\\s+ماه)?'
  '(?:\\s+($_digits{4}))?'
  '$_after',
  unicode: true,
);
final _absoluteWordRe = RegExp(
  '$_before(${_alt(_dayWords.keys)})\\s+($_monthAlt)'
  '(?:\\s+ماه)?'
  '(?:\\s+($_digits{4}))?'
  '$_after',
  unicode: true,
);
final _relativeRe = RegExp(
  '$_before(پس‌فردا|پس\\s+فردا|پسفردا|امشب|امروز|فردا)$_after',
  unicode: true,
);
final _weekWeekdayRe = RegExp(
  '$_before(?:هفته\\s+(?:بعد|آینده|دیگه)\\s+($_weekdayAlt)'
  '|($_weekdayAlt)\\s+هفته\\s+(?:بعد|آینده|دیگه))$_after',
  unicode: true,
);
final _futureUnitRe = RegExp(
  '$_before(هفته|ماه|سال)\\s+(?:آینده|بعد|دیگه|دیگر)$_after',
  unicode: true,
);
final _inNRe = RegExp(
  '$_before($_digits{1,2})\\s+(روز|هفته|ماه)\\s+(?:دیگه|دیگر|بعد)$_after',
  unicode: true,
);
final _inNWordRe = RegExp(
  '$_before(${_alt(_smallNumberWords.keys)})\\s+(روز|هفته|ماه)'
  '\\s+(?:دیگه|دیگر|بعد)$_after',
  unicode: true,
);
final _weekdayRe = RegExp(
  '$_before(?:(این)\\s+)?($_weekdayAlt)(?:\\s+(آینده|بعد))?$_after',
  unicode: true,
);
final _saatRe = RegExp(
  '$_before(?:($_daypartsAlt)\\s+)?ساعت\\s+'
  '(?:($_digits{1,2})(?:\\s*[:：]\\s*($_digits{1,2}))?'
  '|($_hourWordsAlt))'
  '(?:\\s+و\\s+($_minutePhrase))?'
  '(?:\\s+($_daypartsAlt))?'
  '$_after',
  unicode: true,
);
final _colonRe = RegExp(
  '$_before($_digits{1,2})\\s*[:：]\\s*($_digits{2})'
  '(?:\\s+($_daypartsAlt))?$_after',
  unicode: true,
);
final _hourDaypartRe = RegExp(
  '$_before(?:($_digits{1,2})|($_hourWordsAlt))'
  '(?:\\s+و\\s+($_minutePhrase))?'
  '\\s+($_daypartsAlt)$_after',
  unicode: true,
);
final _bareHourMinuteRe = RegExp(
  '$_before(?:($_digits{1,2})|($_hourWordsAlt))'
  '\\s+و\\s+($_minutePhrase)'
  '(?!\\s+(?:ساعت|کیلو|لیتر|متر|گرم))'
  '$_after',
  unicode: true,
);
final _noonRe = RegExp('$_beforeظهر$_after', unicode: true);

/// 1:1 character normalisation so match offsets stay valid in the
/// original string: Arabic ي/ك/ة/ى become Persian ی/ک/ه/ی.
String _normalize(String input) {
  return input
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ی')
      .replaceAll('ؤ', 'و');
}

int _parseNumber(String raw) {
  final buffer = StringBuffer();
  for (final unit in raw.codeUnits) {
    if (unit >= 0x30 && unit <= 0x39) {
      buffer.writeCharCode(unit);
    } else if (unit >= 0x06F0 && unit <= 0x06F9) {
      buffer.write(unit - 0x06F0);
    } else if (unit >= 0x0660 && unit <= 0x0669) {
      buffer.write(unit - 0x0660);
    }
  }
  return int.parse(buffer.toString());
}

const _persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

String _faDigits(Object value) {
  return value.toString().split('').map((ch) {
    final d = int.tryParse(ch);
    return d == null ? ch : _persianDigits[d];
  }).join();
}

// ---------------------------------------------------------------------------
// Candidate matches
// ---------------------------------------------------------------------------

class _Candidate {
  const _Candidate({
    required this.field,
    required this.start,
    required this.end,
    required this.order,
    this.date,
    this.impliedHour,
    this.hour,
    this.rawHour,
    this.hadDaypart = false,
    this.minute = 0,
    this.recurrence,
    this.priority,
    this.tag,
  });

  final QuickAddField field;
  final int start;
  final int end;

  /// Lower wins when candidates overlap / compete for one field.
  final int order;

  /// Resolved calendar day (midnight) for date candidates.
  final DateTime? date;

  /// «امشب» carries an implied 20:00 unless a real time is parsed.
  final int? impliedHour;

  final int? hour;

  /// Hour as written, before heuristics — «امشب ساعت ۹» re-reads a
  /// bare ۹ as 21:00 because «امشب» already said evening.
  final int? rawHour;
  final bool hadDaypart;
  final int minute;
  final QuickAddRecurrence? recurrence;
  final int? priority;
  final String? tag;
}

DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

int _jalaliMonthLength(int year, int month) {
  if (month <= 6) return 31;
  if (month <= 11) return 30;
  // Esfand: 30 in a leap year. Year length via consecutive Farvardins.
  final start = Jalali(year, 1, 1).toDateTime();
  final next = Jalali(year + 1, 1, 1).toDateTime();
  return next.difference(start).inDays == 366 ? 30 : 29;
}

/// Applies the daypart / bare-hour heuristics documented at the top.
int? _resolveHour(int hour, String? daypart) {
  switch (daypart) {
    case 'صبح':
    case 'بامداد':
      if (hour == 12) return 0;
      return hour <= 11 ? hour : null;
    case 'ظهر':
      if (hour == 12) return 12;
      return hour <= 11 ? hour + 12 : null;
    case 'عصر':
    case 'غروب':
      if (hour == 12) return 12;
      return hour <= 11 ? hour + 12 : null;
    case 'شب':
      if (hour == 12) return 0;
      return hour <= 11 ? hour + 12 : null;
    default:
      if (hour > 23) return null;
      // Bare ۱–۶ reads as afternoon/evening; ۷–۱۲ as written.
      if (hour >= 1 && hour <= 6) return hour + 12;
      return hour;
  }
}

// ---------------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------------

abstract final class QuickAddParser {
  /// Parses [input] relative to [now] (injectable for tests).
  ///
  /// Fields in [ignored] are not consumed — their tokens stay in the
  /// title (this is how tapping a preview chip "corrects" a parse).
  /// [ignoredTags] does the same per #tag name.
  static QuickAddResult parse(
    String input, {
    required DateTime now,
    Set<QuickAddField> ignored = const {},
    Set<String> ignoredTags = const {},
  }) {
    final original = input.trim();
    if (original.isEmpty) return const QuickAddResult(title: '');
    final text = _normalize(original);
    final today = _dayOf(now);

    final candidates = <_Candidate>[];
    if (!ignored.contains(QuickAddField.recurrence)) {
      candidates.addAll(_recurrenceCandidates(text));
    }
    if (!ignored.contains(QuickAddField.date)) {
      candidates.addAll(_dateCandidates(text, now, today));
    }
    if (!ignored.contains(QuickAddField.time)) {
      candidates.addAll(_timeCandidates(text));
    }
    if (!ignored.contains(QuickAddField.priority)) {
      candidates.addAll(_priorityCandidates(text));
    }
    if (!ignored.contains(QuickAddField.tags)) {
      candidates.addAll(_tagCandidates(text, ignoredTags));
    }

    // Accept greedily: specificity order first, then position; a
    // field (except tags) is consumed at most once, spans never
    // overlap. Losers stay in the title, visible to the user.
    candidates.sort((a, b) {
      final byOrder = a.order.compareTo(b.order);
      return byOrder != 0 ? byOrder : a.start.compareTo(b.start);
    });
    final accepted = <_Candidate>[];
    final usedFields = <QuickAddField>{};
    for (final c in candidates) {
      if (c.field != QuickAddField.tags && usedFields.contains(c.field)) {
        continue;
      }
      final overlaps = accepted.any((a) => c.start < a.end && a.start < c.end);
      if (overlaps) continue;
      accepted.add(c);
      usedFields.add(c.field);
    }

    // A bare daypart glued to the accepted date («فردا صبح») is a
    // time. Checked after acceptance so it can anchor on the winner.
    _Candidate? dateC = _firstOf(accepted, QuickAddField.date);
    _Candidate? timeC = _firstOf(accepted, QuickAddField.time);
    if (timeC == null && !ignored.contains(QuickAddField.time)) {
      final bare = _bareDaypartCandidate(text, dateC, accepted);
      if (bare != null) {
        accepted.add(bare);
        timeC = bare;
      }
    }

    final recurrenceC = _firstOf(accepted, QuickAddField.recurrence);
    final priorityC = _firstOf(accepted, QuickAddField.priority);
    final tags = accepted
        .where((c) => c.field == QuickAddField.tags)
        .map((c) => c.tag!)
        .toList();

    // Title = original minus consumed spans, tidied.
    final title = _titleFrom(original, accepted);
    if (title.isEmpty) {
      // «فردا» alone is a title, not a schedule (spec rule).
      return QuickAddResult(title: original, emptyTitleFallback: true);
    }

    // --- Resolve the due moment -------------------------------------
    final recurrence = recurrenceC?.recurrence;
    DateTime? day = dateC?.date;
    final explicitDate = day != null;
    if (day == null && recurrence != null) {
      day = _firstOccurrence(recurrence, today);
    }

    int? hour = timeC?.hour;
    var minute = timeC?.minute ?? 0;
    // «امشب ساعت ۹»: the evening is already stated, so a bare
    // ۱–۱۱ reads as PM even though ۷–۱۲ normally stays as written.
    if (hour != null &&
        dateC?.impliedHour != null &&
        timeC != null &&
        !timeC.hadDaypart &&
        timeC.rawHour != null &&
        timeC.rawHour! >= 1 &&
        timeC.rawHour! <= 11) {
      hour = timeC.rawHour! + 12;
    }
    final explicitTime = hour != null;
    if (hour == null && dateC?.impliedHour != null) {
      hour = dateC!.impliedHour;
      minute = 0;
    }

    DateTime? dueAt;
    if (day != null || explicitTime) {
      var baseDay = day ?? today;
      var moment = DateTime(
        baseDay.year,
        baseDay.month,
        baseDay.day,
        hour ?? 9,
        minute,
      );
      // Implicit/derived dates roll forward when an explicit time
      // already passed; an explicit date is honoured as written.
      if (!explicitDate && explicitTime && !moment.isAfter(now)) {
        baseDay = _advance(baseDay, recurrence);
        moment = DateTime(
          baseDay.year,
          baseDay.month,
          baseDay.day,
          hour!,
          minute,
        );
      }
      dueAt = moment;
      day = baseDay;
    }

    final matched = <QuickAddField, String>{};
    for (final c in accepted) {
      final slice = original.substring(c.start, c.end).trim();
      matched.update(c.field, (prev) => '$prev $slice', ifAbsent: () => slice);
    }

    return QuickAddResult(
      title: title,
      dueAt: dueAt,
      hasExplicitDate: explicitDate,
      hasExplicitTime: explicitTime,
      dateLabelFa: explicitDate && day != null ? _dateLabel(day, today) : null,
      timeLabelFa: explicitTime && dueAt != null
          ? 'ساعت ${_faDigits(dueAt.hour.toString().padLeft(2, '0'))}'
                ':${_faDigits(dueAt.minute.toString().padLeft(2, '0'))}'
          : null,
      recurrence: recurrence,
      priority: priorityC?.priority,
      tags: tags,
      matchedText: matched,
    );
  }

  static _Candidate? _firstOf(List<_Candidate> list, QuickAddField field) {
    for (final c in list) {
      if (c.field == field) return c;
    }
    return null;
  }

  static String _titleFrom(String original, List<_Candidate> accepted) {
    if (accepted.isEmpty) return original;
    final spans = [...accepted]..sort((a, b) => a.start.compareTo(b.start));
    final buffer = StringBuffer();
    var cursor = 0;
    for (final span in spans) {
      if (span.start > cursor) {
        buffer.write(original.substring(cursor, span.start));
      }
      buffer.write(' ');
      cursor = span.end;
    }
    if (cursor < original.length) buffer.write(original.substring(cursor));
    var title = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    // Dangling separators left by a removed token («جلسه، فردا» →
    // «جلسه») are punctuation noise, not title.
    title = title.replaceAll(RegExp(r'^[\s،,:؛\-–—]+'), '');
    title = title.replaceAll(RegExp(r'[\s،,:؛\-–—]+$'), '');
    // Clause separators are dictation glue, not title:
    // «بعد ساعت نه جلسه دارم» → «جلسه دارم» (but «بعد از ظهر»
    // is a daypart and never stripped).
    title = title.replaceFirst(
      RegExp(r'^(?:بعدش|سپس|اون‌وقت|اونوقت|بعد(?!\s+از)|و)\s+', unicode: true),
      '',
    );
    return title.trim();
  }

  static String _dateLabel(DateTime day, DateTime today) {
    final j = Jalali.fromDateTime(day);
    final jalali = '${_faDigits(j.day)} ${_monthsFa[j.month - 1]}';
    final diff = day.difference(today).inDays;
    return switch (diff) {
      0 => 'امروز، $jalali',
      1 => 'فردا، $jalali',
      2 => 'پس‌فردا، $jalali',
      _ => '${_weekdayNamesFa[j.weekDay - 1]}، $jalali',
    };
  }

  /// First occurrence day for a recurrence starting from [today].
  static DateTime _firstOccurrence(QuickAddRecurrence r, DateTime today) {
    return switch (r.kind) {
      QuickAddRecurrenceKind.evenDays => _nextParityDay(today, even: true),
      QuickAddRecurrenceKind.oddDays => _nextParityDay(today, even: false),
      QuickAddRecurrenceKind.weeklyWeekday => _nextWeekday(
        today,
        r.weekday!,
        strict: false,
      ),
      _ => today,
    };
  }

  /// Next occurrence after [day] when today's explicit time passed.
  static DateTime _advance(DateTime day, QuickAddRecurrence? r) {
    if (r == null) return day.add(const Duration(days: 1));
    return switch (r.kind) {
      QuickAddRecurrenceKind.daily || QuickAddRecurrenceKind.everyOtherDay =>
        day.add(Duration(days: r.kind == QuickAddRecurrenceKind.daily ? 1 : 2)),
      QuickAddRecurrenceKind.weekly ||
      QuickAddRecurrenceKind.weeklyWeekday => day.add(const Duration(days: 7)),
      QuickAddRecurrenceKind.monthly => _addJalaliMonths(day, 1),
      QuickAddRecurrenceKind.yearly => _addJalaliMonths(day, 12),
      QuickAddRecurrenceKind.evenDays => _nextParityDay(
        day.add(const Duration(days: 1)),
        even: true,
      ),
      QuickAddRecurrenceKind.oddDays => _nextParityDay(
        day.add(const Duration(days: 1)),
        even: false,
      ),
    };
  }

  static DateTime _nextParityDay(DateTime from, {required bool even}) {
    var day = from;
    while ((Jalali.fromDateTime(day).day.isEven) != even) {
      day = day.add(const Duration(days: 1));
    }
    return day;
  }

  static DateTime _nextWeekday(
    DateTime today,
    int weekday, {
    required bool strict,
  }) {
    final todayWeekday = Jalali.fromDateTime(today).weekDay;
    var delta = (weekday - todayWeekday) % 7;
    if (strict && delta == 0) delta = 7;
    return today.add(Duration(days: delta));
  }

  static DateTime _addJalaliMonths(DateTime day, int months) {
    final j = Jalali.fromDateTime(day);
    var year = j.year;
    var month = j.month + months;
    while (month > 12) {
      month -= 12;
      year++;
    }
    final clampedDay = j.day > _jalaliMonthLength(year, month)
        ? _jalaliMonthLength(year, month)
        : j.day;
    return Jalali(year, month, clampedDay).toDateTime();
  }

  // --- Recurrence -----------------------------------------------------

  static List<_Candidate> _recurrenceCandidates(String text) {
    final out = <_Candidate>[];
    void add(RegExp re, QuickAddRecurrence Function(Match) build) {
      for (final m in re.allMatches(text)) {
        out.add(
          _Candidate(
            field: QuickAddField.recurrence,
            start: m.start,
            end: m.end,
            order: 0,
            recurrence: build(m),
          ),
        );
      }
    }

    add(_recurrenceWeekdayRe, (m) {
      final weekday = _weekdaySpellings[m.group(1)]!;
      return QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.weeklyWeekday,
        labelFa: 'هر ${_weekdayNamesFa[weekday - 1]}',
        weekday: weekday,
      );
    });
    add(
      RegExp('$_before(?:روزهای\\s+زوج|روز\\s+زوج)$_after', unicode: true),
      (_) => const QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.evenDays,
        labelFa: 'روزهای زوج',
      ),
    );
    add(
      RegExp('$_before(?:روزهای\\s+فرد|روز\\s+فرد)$_after', unicode: true),
      (_) => const QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.oddDays,
        labelFa: 'روزهای فرد',
      ),
    );
    add(
      RegExp('$_before(?:یک\\s+روز\\s+در\\s+میان)$_after', unicode: true),
      (_) => const QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.everyOtherDay,
        labelFa: 'یک روز در میان',
      ),
    );
    const simple = <String, QuickAddRecurrence>{
      'هر روز': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.daily,
        labelFa: 'هر روز',
      ),
      'هرروز': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.daily,
        labelFa: 'هر روز',
      ),
      'روزانه': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.daily,
        labelFa: 'هر روز',
      ),
      'هر هفته': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.weekly,
        labelFa: 'هر هفته',
      ),
      'هفتگی': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.weekly,
        labelFa: 'هر هفته',
      ),
      'هر ماه': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.monthly,
        labelFa: 'هر ماه',
      ),
      'ماهانه': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.monthly,
        labelFa: 'هر ماه',
      ),
      'هر سال': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.yearly,
        labelFa: 'هر سال',
      ),
      'سالانه': QuickAddRecurrence(
        kind: QuickAddRecurrenceKind.yearly,
        labelFa: 'هر سال',
      ),
    };
    add(
      RegExp('$_before(?:${_alt(simple.keys)})$_after', unicode: true),
      (m) => simple[m.group(0)]!,
    );
    return out;
  }

  // --- Dates ----------------------------------------------------------

  static List<_Candidate> _dateCandidates(
    String text,
    DateTime now,
    DateTime today,
  ) {
    final out = <_Candidate>[];
    void addMatch(Match m, DateTime day, {int? impliedHour, int order = 1}) {
      out.add(
        _Candidate(
          field: QuickAddField.date,
          start: m.start,
          end: m.end,
          order: order,
          date: _dayOf(day),
          impliedHour: impliedHour,
        ),
      );
    }

    // Absolute Jalali: «۱۵ آذر», «15 آذر ۱۴۰۵», «۱۵م آذر», optional
    // «ماه»; word days «پانزدهم آذر» / «سوم دی» (dictation).
    void addAbsolute(Match m, int day, int month, String? yearRaw) {
      if (day < 1 || day > 31) return;
      if (yearRaw != null) {
        final year = _parseNumber(yearRaw);
        // Only plausible Jalali years; «۱۵ آذر ۲۰۲۶» is not a year
        // here and the whole token stays in the title.
        if (year < 1300 || year > 1499) return;
        if (day > _jalaliMonthLength(year, month)) return;
        addMatch(m, Jalali(year, month, day).toDateTime());
      } else {
        final currentYear = Jalali.fromDateTime(today).year;
        var year = currentYear;
        if (day > _jalaliMonthLength(year, month)) return;
        var date = Jalali(year, month, day).toDateTime();
        if (_dayOf(date).isBefore(today)) {
          year++;
          if (day > _jalaliMonthLength(year, month)) return;
          date = Jalali(year, month, day).toDateTime();
        }
        addMatch(m, date);
      }
    }

    final absolute = _absoluteRe;
    for (final m in absolute.allMatches(text)) {
      addAbsolute(
        m,
        _parseNumber(m.group(1)!),
        _monthsFa.indexOf(m.group(2)!) + 1,
        m.group(3),
      );
    }
    final absoluteWord = _absoluteWordRe;
    for (final m in absoluteWord.allMatches(text)) {
      addAbsolute(
        m,
        _dayWords[m.group(1)]!,
        _monthsFa.indexOf(m.group(2)!) + 1,
        m.group(3),
      );
    }

    // Relative words. One alternation, longest first, so «پس فردا»
    // is consumed whole instead of leaving «پس» + matching «فردا».
    final relative = _relativeRe;
    for (final m in relative.allMatches(text)) {
      final word = m.group(1)!;
      if (word == 'امروز') {
        addMatch(m, today);
      } else if (word == 'امشب') {
        addMatch(m, today, impliedHour: 20);
      } else if (word == 'فردا') {
        addMatch(m, today.add(const Duration(days: 1)));
      } else {
        addMatch(m, today.add(const Duration(days: 2)));
      }
    }

    // «هفته بعد دوشنبه» / «دوشنبه هفته بعد»: that weekday of next
    // week (not the coming one). Order 0 so it beats the bare
    // «هفته بعد» (+۷) and bare weekday candidates it contains.
    final weekWeekday = _weekWeekdayRe;
    for (final m in weekWeekday.allMatches(text)) {
      final weekday = _weekdaySpellings[m.group(1) ?? m.group(2)]!;
      addMatch(
        m,
        _nextWeekday(
          today.add(const Duration(days: 7)),
          weekday,
          strict: false,
        ),
        order: 0,
      );
    }

    // «هفته آینده», «ماه بعد», «سال دیگه».
    final futureUnit = _futureUnitRe;
    for (final m in futureUnit.allMatches(text)) {
      final unit = m.group(1)!;
      addMatch(m, switch (unit) {
        'هفته' => today.add(const Duration(days: 7)),
        'ماه' => _addJalaliMonths(today, 1),
        _ => _addJalaliMonths(today, 12),
      });
    }

    // «۳ روز دیگه», «۲ هفته دیگر», «سه روز دیگه», «یک ماه بعد».
    void addInN(Match m, int n, String unit) {
      if (n < 1 || n > 60) return;
      addMatch(m, switch (unit) {
        'هفته' => today.add(Duration(days: n * 7)),
        'ماه' => _addJalaliMonths(today, n),
        _ => today.add(Duration(days: n)),
      });
    }

    final inN = _inNRe;
    for (final m in inN.allMatches(text)) {
      addInN(m, _parseNumber(m.group(1)!), m.group(2)!);
    }
    final inNWord = _inNWordRe;
    for (final m in inNWord.allMatches(text)) {
      addInN(m, _smallNumberWords[m.group(1)]!, m.group(2)!);
    }

    // Weekday names, optional «آینده/بعد» forcing strictly-future,
    // optional «این» prefix consumed with it.
    final weekdayRe = _weekdayRe;
    for (final m in weekdayRe.allMatches(text)) {
      final weekday = _weekdaySpellings[m.group(2)]!;
      addMatch(
        m,
        _nextWeekday(today, weekday, strict: m.group(3) != null),
        order: 2,
      );
    }
    return out;
  }

  // --- Times ----------------------------------------------------------

  static List<_Candidate> _timeCandidates(String text) {
    final out = <_Candidate>[];

    void addTime(
      Match m,
      int rawHour,
      int minute,
      String? daypart, {
      int order = 1,
    }) {
      if (minute > 59) return;
      final hour = _resolveHour(rawHour, daypart);
      if (hour == null) return;
      out.add(
        _Candidate(
          field: QuickAddField.time,
          start: m.start,
          end: m.end,
          order: order,
          hour: hour,
          rawHour: rawHour,
          hadDaypart: daypart != null,
          minute: minute,
        ),
      );
    }

    // Minute phrase after «و»: نیم / ربع / یک ربع / سه ربع /
    // «چهل و پنج دقیقه» / «۴۵ دقیقه». One alternation, longest
    // first, so «بیست و پنج دقیقه» is consumed whole.
    int minutePhraseValue(String? phrase) {
      if (phrase == null) return 0;
      final p = phrase.replaceAll(RegExp(r'\s+'), ' ');
      return switch (p) {
        'نیم' => 30,
        'ربع' || 'یک ربع' => 15,
        'سه ربع' => 45,
        _ => () {
          final head = p.replaceAll(RegExp(r'\s+دقیقه$'), '');
          return _minuteWords[head] ?? _parseNumber(head);
        }(),
      };
    }

    // «ساعت ۹», «ساعت ۹:۳۰», «عصر ساعت ۵», «ساعت ۹ و نیم صبح»,
    // «ساعت نه», «ساعت شش و چهل و پنج دقیقه».
    final saat = _saatRe;
    for (final m in saat.allMatches(text)) {
      final rawHour = m.group(2) != null
          ? _parseNumber(m.group(2)!)
          : _hourWords[m.group(4)]!;
      final minute = m.group(3) != null
          ? _parseNumber(m.group(3)!)
          : minutePhraseValue(m.group(5));
      addTime(m, rawHour, minute, m.group(6) ?? m.group(1), order: 0);
    }

    // «۹:۳۰» (optionally with daypart). A bare number without the
    // colon is never a time — quantities stay in the title.
    final colon = _colonRe;
    for (final m in colon.allMatches(text)) {
      addTime(
        m,
        _parseNumber(m.group(1)!),
        _parseNumber(m.group(2)!),
        m.group(3),
        order: 1,
      );
    }

    // «۹ صبح», «۵ عصر», «۹ و نیم صبح», «نه صبح»,
    // «شش و چهل و پنج دقیقه شب».
    final hourDaypart = _hourDaypartRe;
    for (final m in hourDaypart.allMatches(text)) {
      final rawHour = m.group(1) != null
          ? _parseNumber(m.group(1)!)
          : _hourWords[m.group(2)]!;
      addTime(m, rawHour, minutePhraseValue(m.group(3)), m.group(4), order: 1);
    }

    // Bare «پنج و ربع», «نه و نیم», «شش و چهل و پنج دقیقه» — how
    // people actually dictate («ساعت» dropped). Order 2 so the
    // «ساعت»/daypart forms win where both match. «دو و نیم ساعت»
    // is a duration: the trailing «ساعت» blocks this pattern, and
    // a quantity («دو و نیم کیلو») stays a quantity the same way.
    final bareHourMinute = _bareHourMinuteRe;
    for (final m in bareHourMinute.allMatches(text)) {
      final rawHour = m.group(1) != null
          ? _parseNumber(m.group(1)!)
          : _hourWords[m.group(2)]!;
      if (rawHour < 1 || rawHour > 12) continue;
      addTime(m, rawHour, minutePhraseValue(m.group(3)), null, order: 2);
    }

    // Bare «ظهر» = 12:00 (spec). Other bare dayparts only count
    // glued to a date word — see _bareDaypartCandidate.
    final noon = _noonRe;
    for (final m in noon.allMatches(text)) {
      addTime(m, 12, 0, 'ظهر', order: 3);
    }
    return out;
  }

  /// «فردا صبح» / «صبح فردا» / «فردا شب»: a bare daypart immediately
  /// beside the accepted date token. «ظهر» is already handled as a
  /// standalone time, so it is not repeated here.
  static _Candidate? _bareDaypartCandidate(
    String text,
    _Candidate? dateC,
    List<_Candidate> accepted,
  ) {
    if (dateC == null) return null;
    const dayparts = 'صبح|عصر|غروب|شب';
    // Immediately after the date («فردا صبح», «فردا صبح زود»).
    final after = RegExp(
      r'^\s+('
      '$dayparts'
      r')(?:\s+(زود))?'
      '$_after',
      unicode: true,
    ).firstMatch(text.substring(dateC.end));
    if (after != null) {
      final word = after.group(1)!;
      final hour = word == 'صبح' && after.group(2) != null
          ? 7
          : _bareDaypartHour[word]!;
      final start =
          dateC.end +
          after.start +
          (after.group(0)!.length - after.group(0)!.trimLeft().length);
      return _Candidate(
        field: QuickAddField.time,
        start: start,
        end: dateC.end + after.end,
        order: 3,
        hour: hour,
      );
    }
    // Immediately before the date («صبح فردا»).
    final beforeText = text.substring(0, dateC.start);
    final before = RegExp(
      '$_before($dayparts)'
      r'\s+$',
      unicode: true,
    ).firstMatch(beforeText);
    if (before != null) {
      final word = before.group(1)!;
      final overlaps = accepted.any(
        (a) => before.start < a.end && a.start < dateC.start,
      );
      if (!overlaps) {
        return _Candidate(
          field: QuickAddField.time,
          start: before.start,
          end: before.start + word.length,
          order: 3,
          hour: _bareDaypartHour[word],
        );
      }
    }
    return null;
  }

  // --- Priority ---------------------------------------------------------

  static List<_Candidate> _priorityCandidates(String text) {
    final out = <_Candidate>[];
    void add(Match m, int priority, {int order = 1}) {
      out.add(
        _Candidate(
          field: QuickAddField.priority,
          start: m.start,
          end: m.end,
          order: order,
          priority: priority,
        ),
      );
    }

    final explicit = RegExp(
      '$_beforeاولویت\\s+(بالا|زیاد|متوسط|کم|پایین|'
      '$_digits{1})$_after',
      unicode: true,
    );
    for (final m in explicit.allMatches(text)) {
      final value = m.group(1)!;
      final priority = switch (value) {
        'بالا' || 'زیاد' => 2,
        'متوسط' => 1,
        'کم' || 'پایین' => 0,
        // Todoist-style numbering: ۱ = highest.
        _ => switch (_parseNumber(value)) {
          1 => 2,
          2 => 1,
          3 => 0,
          _ => null,
        },
      };
      if (priority != null) add(m, priority, order: 0);
    }

    // «مهم» / «مهمه» / «فوری» → high, unless negated («مهم نیست»).
    final important = RegExp(
      '$_before(?:خیلی\\s+)?(مهمه|مهم|فوری)$_after'
      r'(?!\s+(?:نیست|نبود|نیس))',
      unicode: true,
    );
    for (final m in important.allMatches(text)) {
      add(m, 2, order: 1);
    }

    // Standalone «!» or «!!»+ → high. A single «!» glued to a word
    // («مبارک!») is punctuation and stays.
    final bang = RegExp(r'(?:(?<=\s)|^)(!{1,3})(?=\s|$)', unicode: true);
    for (final m in bang.allMatches(text)) {
      add(m, 2, order: 2);
    }
    final multiBang = RegExp(r'!{2,3}');
    for (final m in multiBang.allMatches(text)) {
      add(m, 2, order: 2);
    }
    return out;
  }

  // --- Tags -------------------------------------------------------------

  static List<_Candidate> _tagCandidates(String text, Set<String> ignoredTags) {
    final out = <_Candidate>[];
    final tagRe = RegExp(r'#([\p{L}\p{N}_][\p{L}\p{N}_\-]*)', unicode: true);
    for (final m in tagRe.allMatches(text)) {
      final tag = m.group(1)!;
      if (ignoredTags.contains(tag)) continue;
      out.add(
        _Candidate(
          field: QuickAddField.tags,
          start: m.start,
          end: m.end,
          order: 1,
          tag: tag,
        ),
      );
    }
    return out;
  }
}
