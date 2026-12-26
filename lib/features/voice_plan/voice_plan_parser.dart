/// Multi-item Persian plan parser for voice planning
/// («برنامه‌ریزی با صدا»).
///
/// Pure Dart: no Flutter, no I/O. One continuous dictated transcript
/// goes in — «فردا ساعت هشت صبح بیدار بشم، ساعت نه و نیم کلاس
/// دارم، ساعت ده یه جای دیگه برم، دوشنبه این کار رو دارم،
/// پس‌فردا مهمونی دارم» — and a list of [VoicePlanItem]s comes
/// out, each with a Jalali day, an optional time, and whatever
/// duration / recurrence / priority the sentence carried.
///
/// ## How it works
///
/// 1. **Anchors.** The transcript is scanned for schedule anchors:
///    date phrases («فردا», «دوشنبه آینده», «هفته بعد دوشنبه»,
///    «پانزدهم آذر», «سه روز دیگه», «یک ماه بعد»…), time phrases
///    («ساعت هشت صبح», «نه و نیم», «شش و چهل و پنج دقیقه»,
///    «۱۷:۳۰»…) and recurrence phrases («هر روز», «هر دوشنبه»…).
///    The anchor grammar mirrors [QuickAddParser]'s; the segment
///    parse below is the authority for values, anchors only decide
///    where one plan item ends and the next begins.
/// 2. **Segmentation (day-lock state machine).** A day named
///    once locks: every following item stays on that day until
///    a new explicit day is spoken, which starts a new block
///    and locks again — the previous item never jumps days. A
///    new item starts at an anchor when the current item is
///    complete and content follows the anchor («…خرید می‌کنم
///    فردا جلسه دارم», «امروز خرید می‌کنم ساعت نه کلاس دارم»),
///    or punctuation / «بعدش» separates the clauses. Verb-only
///    tails belong to the current item («جلسه فردا دارم»,
///    «جلسه ساعت یازده دارم»). A trailing date with nothing
///    after it and no day locked before («ساعت نه کلاس دارم
///    فردا») stays attached to its item; while a day is locked
///    it is the next block's flagged placeholder. Dictation
///    often has no punctuation at all, so none of this depends
///    on it. Live (partial) parses hold a trailing bare day
///    back so earlier items never move mid-sentence.
/// 3. **Segment parse.** Each segment is parsed by the existing
///    [QuickAddParser] (same grammar, same heuristics), plus a
///    duration extraction («به مدت یک ساعت», «نیم ساعت»,
///    «۴۵ دقیقه») that the quick-add grammar does not cover.
///
/// ## Inheritance and defaults (owner spec)
///
/// * A day said once governs every following item until a new
///   day is spoken — time-only continuations, «بعدش/سپس/بعد»
///   continuations and «و» continuations all inherit it; the
///   user never has to repeat the day. A day named at the end
///   of a clause («بیدار شم ساعت هشت فردا و ساعت نه صبحانه
///   بخورم») still anchors its item and the ones after it.
/// * No explicit day → the last mentioned day carries over;
///   before any day is mentioned the default is today (flagged
///   for review, never silent).
/// * No time → an all-day item that day ([VoicePlanItem.hour] is
///   null; persistence uses the editor-sheet 09:00 default, the
///   review screen shows «تمام روز»).
/// * Recurrence is parsed and shown; the task model has no
///   recurrence column yet, so only the first occurrence is
///   created and the recurrence text is preserved in the task
///   notes — the same honest pattern as quick-add, stated in the
///   review screen, never faked.
///
/// ## Titles are rewritten tidy, originals kept visible
///
/// Each item's spoken title remainder passes through
/// [VoiceTitleRewriter]: «می‌خوام صبح بیدار شم» → «بیداری»,
/// «جلسه دارم با علی» → «جلسه با علی», «باید صبحانه بخورم» →
/// «صبحانه». The spoken remainder stays on the item as
/// [VoicePlanItem.originalTitle] and the review screen shows it
/// small under every rewritten title.
///
/// ## Uncertainty is flagged, never dropped or invented
///
/// [VoicePlanItem.needsReview] with a plain-Persian reason when:
/// the title is empty (a day was named but nothing said about
/// it), a bare ۱–۶ hour had to be guessed as afternoon/evening,
/// the moment is already past, no day was mentioned at all, or
/// the date lands implausibly far out. Every spoken clause
/// becomes an item; nothing is silently merged away or invented.
library;

import 'package:shamsi_date/shamsi_date.dart';

import '../../core/time/jalali.dart';
import '../tasks/quick_add_parser.dart';
import 'voice_title_rewriter.dart';

/// One planned item parsed from the transcript. Mutable title /
/// day / time / duration so the review screen can edit in place.
class VoicePlanItem {
  VoicePlanItem({
    required this.id,
    required this.title,
    required this.day,
    this.hour,
    this.minute = 0,
    this.durationMinutes,
    this.recurrence,
    this.priority = 1,
    this.notes,
    this.reviewReasonsFa = const [],
    this.sourceText = '',
    this.inheritedDay = false,
    this.originalTitle = '',
    this.titleWasRewritten = false,
  });

  /// Stable identity within one parse (review edits, overlap set).
  final int id;

  String title;

  /// Calendar day (local midnight).
  DateTime day;

  /// Null = all-day item.
  int? hour;
  int minute;

  /// Spoken duration («به مدت یک ساعت»), if any.
  int? durationMinutes;

  final QuickAddRecurrence? recurrence;
  final int priority;

  /// Preservation notes (recurrence / tags), as in quick-add.
  final String? notes;

  /// Plain-Persian reasons this item wants a second look.
  final List<String> reviewReasonsFa;

  /// The transcript slice this item came from (debugging/tests).
  final String sourceText;

  /// True when [day] was carried over from a previous item.
  final bool inheritedDay;

  /// The spoken title remainder before tidy rewriting
  /// («می‌خوام صبح بیدار شم»); empty when there was no title.
  final String originalTitle;

  /// True when [VoiceTitleRewriter] changed the spoken title.
  final bool titleWasRewritten;

  /// Show the small «گفتی: …» line: only when rewriting changed
  /// the title and the user has not edited it back to the
  /// original. An unchanged title needs no duplicate line.
  bool get showOriginalTitle =>
      titleWasRewritten &&
      originalTitle.isNotEmpty &&
      originalTitle != title.trim();

  bool get needsReview => reviewReasonsFa.isNotEmpty;
  bool get isAllDay => hour == null;

  /// Moment persisted as the task due date. All-day items use
  /// 09:00 — the same default the task editor sheet and quick-add
  /// date-only input use; the review screen labels them «تمام روز».
  DateTime get dueAt => DateTime(
    day.year,
    day.month,
    day.day,
    hour ?? 9,
    hour == null ? 0 : minute,
  );

  /// Minutes from midnight, for ordering and overlap checks.
  int? get startMinute => hour == null ? null : hour! * 60 + minute;

  /// End minute assuming the spoken duration, else 30 minutes
  /// (only used for gentle overlap flags, never persisted).
  int? get endMinute =>
      startMinute == null ? null : startMinute! + (durationMinutes ?? 30);
}

/// The parsed plan: items in spoken order.
class VoicePlanResult {
  const VoicePlanResult({required this.items, required this.transcript});

  final List<VoicePlanItem> items;
  final String transcript;

  bool get isEmpty => items.isEmpty;

  /// Items grouped by day in **spoken order** — the day the
  /// user named first leads, even when it is not the nearest
  /// day (owner day-lock law: the plan reads back the way it
  /// was dictated, groups never jump around). Timed items
  /// first within a day (all-day items lead their day).
  Map<DateTime, List<VoicePlanItem>> get byDay {
    final map = <DateTime, List<VoicePlanItem>>{};
    for (final item in items) {
      map.putIfAbsent(item.day, () => []).add(item);
    }
    return {
      for (final entry in map.entries)
        entry.key: entry.value
          ..sort((a, b) {
            final sa = a.startMinute ?? -1;
            final sb = b.startMinute ?? -1;
            return sa != sb ? sa.compareTo(sb) : a.id.compareTo(b.id);
          }),
    };
  }
}

/// An existing busy interval on a day, for overlap flags against
/// tasks already in the database.
class VoiceBusyInterval {
  const VoiceBusyInterval({
    required this.day,
    required this.startMinute,
    required this.endMinute,
    required this.title,
  });

  final DateTime day;
  final int startMinute;
  final int endMinute;
  final String title;
}

// ---------------------------------------------------------------------------
// Lexicon (mirrors quick_add_parser.dart; anchors only)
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

const _weekdaySpellings = [
  'شنبه',
  'یک‌شنبه',
  'یکشنبه',
  'یک شنبه',
  'دوشنبه',
  'دو‌شنبه',
  'سه‌شنبه',
  'سهشنبه',
  'سه شنبه',
  'چهارشنبه',
  'چهار‌شنبه',
  'پنج‌شنبه',
  'پنجشنبه',
  'پنج شنبه',
  'جمعه',
];

const _hourWords = [
  'یک',
  'دو',
  'سه',
  'چهار',
  'پنج',
  'شش',
  'هفت',
  'هشت',
  'نه',
  'ده',
  'یازده',
  'دوازده',
];

const _dayWords = [
  'یک',
  'یکم',
  'اول',
  'دو',
  'دوم',
  'سه',
  'سوم',
  'چهار',
  'چهارم',
  'پنج',
  'پنجم',
  'شش',
  'ششم',
  'هفت',
  'هفتم',
  'هشت',
  'هشتم',
  'نه',
  'نهم',
  'ده',
  'دهم',
  'یازده',
  'یازدهم',
  'دوازده',
  'دوازدهم',
  'سیزده',
  'سیزدهم',
  'چهارده',
  'چهاردهم',
  'پانزده',
  'پانزدهم',
  'شانزده',
  'شانزدهم',
  'هفده',
  'هفدهم',
  'هجده',
  'هجدهم',
  'نوزده',
  'نوزدهم',
  'بیست',
  'بیستم',
  'بیست و یک',
  'بیست و یکم',
  'بیست و دو',
  'بیست و دوم',
  'بیست و سه',
  'بیست و سوم',
  'بیست و چهار',
  'بیست و چهارم',
  'بیست و پنج',
  'بیست و پنجم',
  'بیست و شش',
  'بیست و ششم',
  'بیست و هفت',
  'بیست و هفتم',
  'بیست و هشت',
  'بیست و هشتم',
  'بیست و نه',
  'بیست و نهم',
  'سی',
  'سی‌ام',
  'سی ام',
  'سی و یک',
  'سی و یکم',
];

const _minuteWords = [
  'پنج',
  'ده',
  'پانزده',
  'بیست',
  'بیست و پنج',
  'سی',
  'سی و پنج',
  'چهل',
  'چهل و پنج',
  'پنجاه',
  'پنجاه و پنج',
];

const _smallNumberWords = [
  'یک',
  'دو',
  'سه',
  'چهار',
  'پنج',
  'شش',
  'هفت',
  'هشت',
  'نه',
  'ده',
];

const _digits = r'[0-9۰-۹٠-٩]';
const _zwnj = '‌';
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

/// 1:1 normalisation (offsets stay valid), same as quick-add.
String _normalize(String input) {
  return input
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ی')
      .replaceAll('ؤ', 'و');
}

/// Words that never count as title content when deciding whether
/// a clause has a title yet: conjunctions, clause fillers and
/// bare dayparts («فردا شب مهمونی» — شب belongs to the schedule).
const _fillerWords = {
  'و',
  'بعدش',
  'بعد',
  'بعداً',
  'بعدا',
  'سپس',
  'خب',
  'اونوقت',
  'اون‌وقت',
  'از',
  'صبح',
  'ظهر',
  'عصر',
  'غروب',
  'شب',
  'زود',
};

int _titleWordCount(String slice) {
  var count = 0;
  for (final raw in slice.split(RegExp(r'[\s،,؛;.:؟?!…]+'))) {
    final word = raw.trim();
    if (word.isEmpty || _fillerWords.contains(word)) continue;
    count++;
  }
  return count;
}

enum _AnchorKind { date, time, recurrence, separator }

class _Anchor {
  const _Anchor(this.kind, this.start, this.end);
  final _AnchorKind kind;
  final int start;
  final int end;
}

/// Compiled once: the anchor grammar's unicode lookbehind
/// patterns are expensive to compile, and the live parse runs
/// on every partial transcript — recompiling per parse made
/// items lag seconds behind the voice on device.
final _anchorPatterns = _buildAnchorPatterns();

List<(_AnchorKind, RegExp)> _buildAnchorPatterns() {
  final patterns = <(_AnchorKind, RegExp)>[];
  void add(_AnchorKind kind, RegExp re) => patterns.add((kind, re));

  final weekdayAlt = _alt(_weekdaySpellings);
  final monthAlt = _alt(_monthsFa);
  final hourAlt = _alt(_hourWords);
  final minutePhrase =
      '(?:نیم|یک\\s+ربع|سه\\s+ربع|ربع'
      '|(?:${_alt(_minuteWords)}|$_digits{1,2})\\s+دقیقه)';
  const dayparts = 'صبح|بامداد|ظهر|عصر|غروب|شب';

  // Recurrence first in the list; overlap resolution below keeps
  // the earliest/longest, so «هر دوشنبه» beats the «دوشنبه» date
  // anchor inside it.
  add(
    _AnchorKind.recurrence,
    RegExp(
      '$_before(?:هر\\s+(?:$weekdayAlt)|هر\\s+روز|هرروز|روزانه'
      '|هر\\s+هفته|هفتگی|هر\\s+ماه|ماهانه|هر\\s+سال|سالانه'
      '|روزهای\\s+زوج|روزهای\\s+فرد|یک\\s+روز\\s+در\\s+میان)$_after',
      unicode: true,
    ),
  );

  // Dates.
  add(
    _AnchorKind.date,
    RegExp(
      '$_before(?:پس‌فردا|پس\\s+فردا|پسفردا|امشب|امروز|فردا)$_after',
      unicode: true,
    ),
  );
  add(
    _AnchorKind.date,
    RegExp(
      '$_before(?:هفته\\s+(?:بعد|آینده|دیگه)\\s+(?:$weekdayAlt)'
      '|(?:$weekdayAlt)\\s+هفته\\s+(?:بعد|آینده|دیگه))$_after',
      unicode: true,
    ),
  );
  add(
    _AnchorKind.date,
    RegExp(
      '$_before(?:این\\s+)?(?:$weekdayAlt)(?:\\s+(?:آینده|بعد))?$_after',
      unicode: true,
    ),
  );
  add(
    _AnchorKind.date,
    RegExp(
      '$_before(?:$_digits{1,2}(?:م|ام)?|${_alt(_dayWords)})'
      '\\s+(?:$monthAlt)(?:\\s+ماه)?(?:\\s+$_digits{4})?$_after',
      unicode: true,
    ),
  );
  add(
    _AnchorKind.date,
    RegExp(
      '$_before(?:هفته|ماه|سال)\\s+(?:آینده|بعد|دیگه|دیگر)$_after',
      unicode: true,
    ),
  );
  add(
    _AnchorKind.date,
    RegExp(
      '$_before(?:$_digits{1,2}|${_alt(_smallNumberWords)})'
      '\\s+(?:روز|هفته|ماه)\\s+(?:دیگه|دیگر|بعد)$_after',
      unicode: true,
    ),
  );

  // Times.
  add(
    _AnchorKind.time,
    RegExp(
      '$_before(?:(?:$dayparts)\\s+)?ساعت\\s+'
      '(?:$_digits{1,2}(?:\\s*[:：]\\s*$_digits{1,2})?|$hourAlt)'
      '(?:\\s+و\\s+$minutePhrase)?'
      '(?:\\s+(?:$dayparts))?$_after',
      unicode: true,
    ),
  );
  add(
    _AnchorKind.time,
    RegExp(
      '$_before$_digits{1,2}\\s*[:：]\\s*$_digits{2}'
      '(?:\\s+(?:$dayparts))?$_after',
      unicode: true,
    ),
  );
  add(
    _AnchorKind.time,
    RegExp(
      '$_before(?:$_digits{1,2}|$hourAlt)'
      '(?:\\s+و\\s+$minutePhrase)?\\s+(?:$dayparts)$_after',
      unicode: true,
    ),
  );
  add(
    _AnchorKind.time,
    RegExp(
      '$_before(?:$_digits{1,2}|$hourAlt)\\s+و\\s+$minutePhrase'
      '(?!\\s+(?:ساعت|کیلو|لیتر|متر|گرم))$_after',
      unicode: true,
    ),
  );
  add(_AnchorKind.time, RegExp('$_beforeظهر$_after', unicode: true));

  // Clause separators that start a new item even without an
  // anchor («…کلاس دارم بعدش خرید می‌کنم»). «بعد از ظهر» is a
  // daypart, never a separator.
  add(
    _AnchorKind.separator,
    RegExp(
      '$_before(?:بعدش|بعد\\s+از\\s+(?:اون|آن)|سپس|اون‌وقت|اونوقت'
      '|بعداً|بعدا|بعد(?!\\s+(?:از|ظهر)))$_after',
      unicode: true,
    ),
  );

  return patterns;
}

List<_Anchor> _findAnchors(String text) {
  final anchors = <_Anchor>[
    for (final (kind, re) in _anchorPatterns)
      for (final m in re.allMatches(text)) _Anchor(kind, m.start, m.end),
  ];

  // Resolve overlaps: earliest start wins, longest at same start.
  anchors.sort((a, b) {
    final byStart = a.start.compareTo(b.start);
    return byStart != 0 ? byStart : b.end.compareTo(a.end);
  });
  final kept = <_Anchor>[];
  for (final anchor in anchors) {
    final overlaps = kept.any(
      (k) => anchor.start < k.end && k.start < anchor.end,
    );
    if (!overlaps) kept.add(anchor);
  }
  return kept;
}

/// Verb words that can close a clause on their own. Title words
/// after an anchor that are *only* verbs belong to the current
/// item («جلسه ساعت یازده دارم», «جلسه فردا دارم» — Persian puts
/// the schedule before the verb); a content noun after the
/// anchor starts the next item («…خرید می‌کنم فردا جلسه دارم»).
/// Both colloquial and formal forms: Google fa-IR dictation
/// writes formal verbs («بیدار می‌شوم», «به باشگاه می‌روم»)
/// even when the owner speaks colloquially, so a verb list
/// with only «می‌شم/می‌رم» merges real-device clauses.
const _verbWords = {
  'دارم',
  'داریم',
  'داری',
  'داره',
  'هست',
  'هستم',
  'است',
  'بود',
  'می‌شم',
  'بشم',
  'شم',
  'می‌شوم',
  'بشوم',
  'می‌شود',
  'بشود',
  'می‌کنم',
  'کنم',
  'می‌رم',
  'برم',
  'می‌روم',
  'بروم',
  'می‌خورم',
  'بخورم',
  'می‌خوابم',
  'بخوابم',
  'می‌گیرم',
  'بگیرم',
  'می‌زنم',
  'بزنم',
  'می‌دهم',
  'بدهم',
  'بدم',
  'می‌خرم',
  'بخرم',
  'بخونم',
  'می‌خونم',
  'می‌خوانم',
  'بخوانم',
  'می‌بینم',
  'ببینم',
  'میام',
  'بیام',
  'می‌آیم',
  'بیایم',
  'می‌نویسم',
  'بنویسم',
  'می‌فرستم',
  'بفرستم',
};

/// True when [slice] carries a content word — something that is
/// neither filler nor a bare closing verb.
bool _hasContentWord(String slice) {
  for (final raw in slice.split(RegExp(r'[\s،,؛;.:؟?!…]+'))) {
    final word = raw.trim();
    if (word.isEmpty ||
        _fillerWords.contains(word) ||
        _verbWords.contains(word)) {
      continue;
    }
    return true;
  }
  return false;
}

/// Splits the transcript into item segments (see library doc).
///
/// Day-lock state machine (owner law): once a day is named it
/// locks — every following item stays on that day until a *new*
/// explicit day is spoken, which starts a new block and locks
/// again. A day anchor after a complete item therefore starts
/// the next block («امروز … خرید می‌کنم فردا ساعت هشت بیدار
/// بشم»); it only attaches to the current item when nothing
/// follows it yet and no day was locked before («ساعت نه کلاس
/// دارم فردا», «بیدار شم ساعت هشت فردا و ساعت نه…»).
List<String> _segment(String text, {bool live = false}) {
  final anchors = _findAnchors(text);
  if (anchors.isEmpty) {
    final whole = text.trim();
    return whole.isEmpty ? const [] : [whole];
  }

  final segments = <String>[];
  var segmentStart = 0;
  var kindsInSegment = <_AnchorKind>{};
  var lastAnchorEnd = 0;
  // A day named after the title, with no title after it yet
  // («بیدار شم ساعت هشت فردا و ساعت نه…»): the next time anchor
  // starts a new item even though no title words intervened.
  var dateAfterTitle = false;
  // The current segment was started by «بعدش/سپس/بعد», so it is
  // already its own item: a later time/day anchor with a title
  // after it starts the next one («…بعدش خرید خونه دارم ساعت
  // پنج ورزش کنم» is two items, not one merged title).
  var segmentBySeparator = false;
  // A day was explicitly named in an earlier, already-closed
  // segment: it is locked, so a new day anchor after a complete
  // item switches the lock instead of attaching to that item.
  var dayLockedBefore = false;

  int titleWordsBetween(int from, int to) =>
      from >= to ? 0 : _titleWordCount(text.substring(from, to));

  bool contentBetween(int from, int to) =>
      from < to && _hasContentWord(text.substring(from, to));

  for (var i = 0; i < anchors.length; i++) {
    final anchor = anchors[i];
    final next = i + 1 < anchors.length ? anchors[i + 1] : null;
    final titleBefore = titleWordsBetween(segmentStart, anchor.start);
    // Title words since the previous anchor in this segment —
    // «فردا ساعت نه کلاس» has none between فردا and ساعت, so the
    // time anchor must not split; «…کلاس دارم ساعت ده» does.
    final titleSinceAnchor = kindsInSegment.isEmpty
        ? titleBefore
        : titleWordsBetween(lastAnchorEnd, anchor.start);
    final titleAfter = titleWordsBetween(
      anchor.end,
      next?.start ?? text.length,
    );
    final between = text.substring(
      kindsInSegment.isEmpty ? segmentStart : lastAnchorEnd,
      anchor.start,
    );
    final hasPunctuation = RegExp(r'[،,؛;.:؟?!\n]').hasMatch(between);

    // Content that would belong to a new item starting at this
    // anchor: a content word right after it («فردا جلسه دارم»),
    // or after a following time anchor («فردا ساعت هشت بیدار
    // بشم»). Verb-only tails («جلسه فردا دارم») are the current
    // item's own closing verb, never a new item.
    final afterNextEnd = i + 2 < anchors.length
        ? anchors[i + 2].start
        : text.length;
    final followingContent =
        contentBetween(anchor.end, next?.start ?? text.length) ||
        // «فردا ساعت هشت بیدار بشم»: nothing between the day
        // and its time. Words between them («جلسه فردا دارم
        // ساعت ده…») are the current item's closing verb.
        (titleAfter == 0 &&
            next != null &&
            next.kind != _AnchorKind.separator &&
            contentBetween(next.end, afterNextEnd));
    // «…فردا و ساعت نه…»: the «و» right after the day ties it
    // to the clause before it (day at the end of the clause).
    final conjunctionAfter =
        anchor.kind == _AnchorKind.date &&
        RegExp(r'^\s+و\s', unicode: true).hasMatch(text.substring(anchor.end));
    final segmentHasDay =
        kindsInSegment.contains(_AnchorKind.date) ||
        kindsInSegment.contains(_AnchorKind.recurrence);

    var boundary = false;
    if (titleSinceAnchor == 0 &&
        anchor.kind == _AnchorKind.time &&
        kindsInSegment.contains(_AnchorKind.time) &&
        dateAfterTitle &&
        titleBefore > 0) {
      // Day at the end of the clause, then a time-only
      // continuation: «بیدار شم ساعت هشت فردا و ساعت نه صبحانه
      // بخورم» is two items, both tomorrow.
      boundary = true;
    } else if (titleSinceAnchor > 0) {
      if (anchor.kind == _AnchorKind.separator) {
        boundary = titleAfter > 0 || next != null;
      } else if (anchor.kind == _AnchorKind.date ||
          anchor.kind == _AnchorKind.recurrence) {
        if (live && next == null) {
          // Still-growing transcript ending in a bare day: hold
          // it as its own segment (dropped from the live list)
          // so the previous item never jumps days mid-sentence.
          boundary = true;
        } else if (segmentHasDay) {
          // A second explicit day after a complete item always
          // switches the lock («امروز … فردا …», a bare trailing
          // «پس‌فردا» becomes its own flagged placeholder).
          boundary = true;
        } else if (conjunctionAfter && !dayLockedBefore) {
          // «بیدار شم ساعت هشت فردا و ساعت نه…» — the day
          // belongs to this clause and locks the next items.
          boundary = false;
        } else if (followingContent) {
          // Day named after a complete item, with the new
          // block's content after it: switch the lock here.
          // The previous item keeps its locked (or default) day
          // and never jumps («خرید می‌کنم فردا جلسه دارم»,
          // «ساعت نه کلاس دارم فردا ساعت ده ورزش می‌کنم»).
          boundary = true;
        } else if (dayLockedBefore && next == null) {
          // Bare day switch at the tail while a day is locked
          // («امروز … خرید می‌کنم فردا»): its own placeholder,
          // so the previous item does not jump days live.
          boundary = true;
        }
        // Otherwise the day attaches to this item: trailing day
        // with nothing after it («ساعت نه کلاس دارم فردا») or a
        // verb-only tail («جلسه فردا دارم»).
      } else if (anchor.kind == _AnchorKind.time) {
        if (kindsInSegment.contains(_AnchorKind.time)) {
          boundary = true;
        } else if (contentBetween(anchor.end, next?.start ?? text.length)) {
          // Untimed item, then a timed one («امروز خرید می‌کنم
          // ساعت نه کلاس دارم», «۲۵ آذر تولد هست ساعت هشت مهمونی
          // دارم»). Verb-only tails stay attached («جلسه ساعت
          // یازده دارم»).
          boundary = true;
        } else if (segmentBySeparator && titleAfter > 0) {
          boundary = true;
        } else if (hasPunctuation && titleAfter > 0) {
          boundary = true;
        }
      }
    }

    // Bare «بعد» after a time unit is a relative offset, not a
    // clause separator («یک ساعت بعد خرید کنم»).
    if (boundary &&
        anchor.kind == _AnchorKind.separator &&
        text.substring(anchor.start, anchor.end) == 'بعد' &&
        RegExp(
          r'(?:ساعت|روز|هفته|ماه|سال|دقیقه)$',
          unicode: true,
        ).hasMatch(text.substring(segmentStart, anchor.start).trimRight())) {
      boundary = false;
    }

    if (boundary) {
      segments.add(text.substring(segmentStart, anchor.start));
      if (segmentHasDay) dayLockedBefore = true;
      segmentStart = anchor.start;
      kindsInSegment = {};
      dateAfterTitle = false;
      segmentBySeparator = anchor.kind == _AnchorKind.separator;
    } else if ((anchor.kind == _AnchorKind.date ||
            anchor.kind == _AnchorKind.recurrence) &&
        titleBefore > 0) {
      // Day attached after the title («بیدار شم ساعت هشت فردا
      // و ساعت نه…»): it locks this item and the following
      // ones; the next time anchor starts a new item.
      dateAfterTitle = true;
    }
    if (anchor.kind != _AnchorKind.separator) {
      kindsInSegment.add(anchor.kind);
    }
    lastAnchorEnd = anchor.end;
  }
  segments.add(text.substring(segmentStart));

  return segments
      .map(_cleanSegment)
      .where((s) => s.isNotEmpty && _titleWordCount(s) + _anchorCount(s) > 0)
      .expand(_splitConjunction)
      .map(_cleanSegment)
      .where((s) => s.isNotEmpty)
      .toList();
}

/// Splits continuations with no schedule anchor of their own:
/// «فردا ساعت هشت بیدار شم و صبحانه بخورم» and the bare
/// back-to-back «امروز خرید می‌کنم ورزش می‌کنم» are two items
/// each, the second inheriting the locked day. Only when the
/// left side ends in a spoken action verb and the right side
/// carries a verb of its own — «خرید شیر و نون», «جلسه با علی
/// و رضا دارم» and possession («دوست دارم ورزش کنم») never
/// split.
List<String> _splitConjunction(String segment) {
  const verbEndings = {
    'شم',
    'بشم',
    'می‌شم',
    'بشوم',
    'می‌شوم',
    'دارم',
    'داریم',
    'کنم',
    'می‌کنم',
    'بخورم',
    'می‌خورم',
    'برم',
    'می‌رم',
    'بروم',
    'می‌روم',
    'می‌گیرم',
    'بگیرم',
    'می‌زنم',
    'بزنم',
    'می‌دهم',
    'بدهم',
    'بدم',
    'می‌خرم',
    'بخرم',
    'بخونم',
    'می‌خوانم',
    'بخوانم',
    'بخوابم',
    'می‌خوابم',
    'می‌نویسم',
    'بنویسم',
    'هست',
  };
  // Action verbs that can close one untimed item before the
  // next begins with no conjunction at all. «دارم/هست» are
  // excluded: they usually belong to the following clause.
  const actionEndings = {
    'شم',
    'بشم',
    'می‌شم',
    'بشوم',
    'می‌شوم',
    'کنم',
    'می‌کنم',
    'بخورم',
    'می‌خورم',
    'برم',
    'می‌رم',
    'بروم',
    'می‌روم',
    'می‌گیرم',
    'بگیرم',
    'می‌زنم',
    'بزنم',
    'می‌دهم',
    'بدهم',
    'بدم',
    'می‌خرم',
    'بخرم',
    'بخونم',
    'می‌خوانم',
    'بخوانم',
    'بخوابم',
    'می‌خوابم',
    'می‌نویسم',
    'بنویسم',
  };
  final tokens = segment.split(' ');
  // Dictation punctuation glues to verbs («می‌کنم.»); compare
  // bare words, keep the original tokens for output.
  String bare(String token) => token.replaceAll(RegExp(r'[،,؛;.:؟?!…]+$'), '');
  bool isVerb(String token) => verbEndings.contains(bare(token));
  for (var i = 1; i + 1 < tokens.length; i++) {
    if (tokens[i] == 'و' && isVerb(tokens[i - 1])) {
      final right = tokens.sublist(i + 1);
      if (right.length < 2 || !right.any(isVerb)) continue;
      return [
        ..._splitConjunction(tokens.sublist(0, i).join(' ')),
        ..._splitConjunction(right.join(' ')),
      ];
    }
    if ((actionEndings.contains(bare(tokens[i])) ||
            // «فردا جلسه دارم خرید می‌کنم»: دارم closes the
            // item when a schedule/title precedes it; bare
            // «دوست دارم ورزش کنم» (i == 1) never splits.
            (bare(tokens[i]) == 'دارم' && i >= 2)) &&
        tokens[i + 1] != 'و' &&
        _hasContentWord(tokens.sublist(0, i).join(' '))) {
      final right = tokens.sublist(i + 1);
      if (right.length < 2 ||
          !right.any(isVerb) ||
          !_hasContentWord(right.join(' '))) {
        continue;
      }
      // Motion verb into an event noun phrase is one item:
      // «بعد ساعت نه می‌رم جلسه کاری دارم» (owner sentence) —
      // splitting after می‌رم orphaned «جلسه کاری دارم» as its
      // own untimed item. Only a right side whose sole verb is
      // دارم/هست is the destination event, not a new action.
      const motionEndings = {
        'برم',
        'می‌رم',
        'بروم',
        'می‌روم',
        'میام',
        'می‌آیم',
      };
      if (motionEndings.contains(bare(tokens[i]))) {
        final rightVerbs = right.map(bare).where(verbEndings.contains).toSet();
        if (rightVerbs.isNotEmpty &&
            rightVerbs.every(
              (v) => v == 'دارم' || v == 'داریم' || v == 'هست',
            )) {
          continue;
        }
      }
      return [
        ..._splitConjunction(tokens.sublist(0, i + 1).join(' ')),
        ..._splitConjunction(right.join(' ')),
      ];
    }
  }
  return [segment];
}

int _anchorCount(String segment) =>
    _findAnchors(segment).where((a) => a.kind != _AnchorKind.separator).length;

/// Trims clause punctuation and leading fillers («و», «بعدش»…)
/// from a segment; the words themselves stay the user's.
String _cleanSegment(String segment) {
  var s = segment.trim();
  s = s.replaceAll(RegExp(r'^[\s،,؛;.:؟?!…\-–—]+'), '');
  s = s.replaceAll(RegExp(r'[\s،,؛;.:؟?!…\-–—]+$'), '');
  final leadingFiller = RegExp(
    r'^(?:و|بعدش|بعد\s+از\s+(?:اون|آن)|سپس|اون‌وقت|اونوقت|خب'
    r'|بعداً|بعدا|بعد(?!\s+از))\s+',
    unicode: true,
  );
  while (leadingFiller.hasMatch(s)) {
    s = s.replaceFirst(leadingFiller, '').trim();
  }
  // «بعد از ظهر» is noon-ish afternoon; the quick-add grammar
  // reads bare «ظهر» as 12:00 and would leave «بعد از» in the
  // title, so fold it before parsing.
  s = s.replaceAll(RegExp(r'بعد\s+از\s+ظهر', unicode: true), 'ظهر');
  return s.trim();
}

// ---------------------------------------------------------------------------
// Duration extraction
// ---------------------------------------------------------------------------

const _durationHourWords = <String, int>{
  'نیم': 30,
  'یک': 60,
  'دو': 120,
  'سه': 180,
  'چهار': 240,
  'پنج': 300,
  'شش': 360,
};

/// Extracts a spoken duration from [segment], returning the
/// cleaned segment and minutes (null when none was spoken).
/// «به مدت یک ساعت», «نیم ساعت», «یک ساعت و نیم», «۴۵ دقیقه».
/// Guards: «یک ساعت دیگه» is a relative time, not a duration;
/// «شش و چهل و پنج دقیقه» is a clock time, not 45 minutes.
(String, int?) _extractDuration(String segment) {
  final hourAlt = _alt(_durationHourWords.keys);
  final minuteAlt = _alt(_minuteWords);
  final patterns = <(RegExp, int Function(Match))>[
    // به مدت …
    (
      RegExp(
        '$_beforeبه\\s+مدت\\s+(?:($hourAlt)\\s+ساعت'
        '(?:\\s+و\\s+(نیم|ربع))?'
        '|($minuteAlt|$_digits{1,3})\\s+دقیقه)$_after',
        unicode: true,
      ),
      (m) => m.group(1) != null
          ? _durationHourWords[m.group(1)]! +
                (m.group(2) == 'نیم'
                    ? 30
                    : m.group(2) == 'ربع'
                    ? 15
                    : 0)
          : _minuteValue(m.group(3)!),
    ),
    // دو و نیم ساعت = 2.5 hours (the «و نیم» before «ساعت» is a
    // duration fraction, not a clock time).
    (
      RegExp(
        '$_before(یک|دو|سه|چهار|پنج|شش)\\s+و\\s+نیم\\s+ساعت$_after',
        unicode: true,
      ),
      (m) => _durationHourWords[m.group(1)]! + 30,
    ),
    // نیم ساعت / دو ساعت / یک ساعت و نیم (not «یک ساعت دیگه»).
    (
      RegExp(
        '$_before($hourAlt)\\s+ساعت(?:\\s+و\\s+(نیم|ربع))?'
        '(?!\\s+(?:دیگه|دیگر|بعد))$_after',
        unicode: true,
      ),
      (m) =>
          _durationHourWords[m.group(1)]! +
          (m.group(2) == 'نیم'
              ? 30
              : m.group(2) == 'ربع'
              ? 15
              : 0),
    ),
    // ۴۵ دقیقه / چهل و پنج دقیقه standalone.
    (
      RegExp(
        '$_before($minuteAlt|$_digits{1,3})\\s+دقیقه$_after',
        unicode: true,
      ),
      (m) => _minuteValue(m.group(1)!),
    ),
  ];

  for (final (pattern, value) in patterns) {
    for (final m in pattern.allMatches(segment)) {
      // A clock-time minute phrase («شش و چهل و پنج دقیقه») is
      // preceded by «<hour> و» — never eat it as a duration.
      final beforeText = segment.substring(0, m.start).trimRight();
      if (RegExp(
        '(?:${_alt(_hourWords)}|$_digits{1,2})\\s+و\$',
        unicode: true,
      ).hasMatch(beforeText)) {
        continue;
      }
      final minutes = value(m);
      if (minutes < 5 || minutes > 12 * 60) continue;
      final cleaned = _cleanSegment(
        '${segment.substring(0, m.start)} ${segment.substring(m.end)}',
      );
      return (cleaned, minutes);
    }
  }
  return (segment, null);
}

int _minuteValue(String raw) {
  const words = {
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
  final word = words[raw.replaceAll(RegExp(r'\s+'), ' ')];
  if (word != null) return word;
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
  return int.tryParse(buffer.toString()) ?? 0;
}

// ---------------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------------

abstract final class VoicePlanParser {
  /// Compiles the anchor + quick-add grammar patterns once, so
  /// the first live partial does not pay for it mid-sentence.
  /// Call when the voice page opens; result is discarded.
  static void warmUp(DateTime now) {
    parse('فردا ساعت هشت صبح بیدار بشم', now: now);
  }

  /// Parses a whole dictated [transcript] relative to [now].
  /// [live] parses a still-growing partial transcript for the
  /// listening screen: a trailing bare day («…خرید می‌کنم
  /// فردا») is held back instead of attaching to the previous
  /// item or showing as a placeholder, so earlier items never
  /// jump days while the user is mid-sentence. The final
  /// (review) parse keeps it, flagged.
  static VoicePlanResult parse(
    String transcript, {
    required DateTime now,
    bool live = false,
  }) {
    final text = _normalize(transcript).trim();
    if (text.isEmpty) {
      return VoicePlanResult(items: const [], transcript: transcript);
    }
    final today = DateTime(now.year, now.month, now.day);
    final segments = _segment(text, live: live);

    final items = <VoicePlanItem>[];
    var inheritedDay = today;
    var dayMentioned = false;

    for (var i = 0; i < segments.length; i++) {
      final rawSegment = segments[i];
      final (segment, duration) = _extractDuration(rawSegment);

      // First pass against the real now tells us whether the
      // segment names its own day / recurrence.
      var result = QuickAddParser.parse(segment, now: now);
      final scheduleOnly = result.emptyTitleFallback;
      if (scheduleOnly) {
        // Only schedule words («پس‌فردا» alone): quick-add keeps
        // the whole text as title and parses nothing. Re-parse
        // with a dummy title so the day/time still resolve; the
        // item title stays empty and flagged below.
        result = QuickAddParser.parse('$segment کار', now: now);
      }
      final hasOwnDay = result.hasExplicitDate || result.recurrence != null;
      if (!hasOwnDay && result.hasExplicitTime) {
        // Time-only segment: the inherited day is its day, with
        // no roll-to-tomorrow (the day was already established
        // by the previous item, or defaults to today).
        result = QuickAddParser.parse(
          segment,
          now: DateTime(
            inheritedDay.year,
            inheritedDay.month,
            inheritedDay.day,
          ),
        );
      }

      final reasons = <String>[];
      DateTime day;
      var inherited = false;
      if (hasOwnDay && result.dueAt != null) {
        day = DateTime(
          result.dueAt!.year,
          result.dueAt!.month,
          result.dueAt!.day,
        );
        inheritedDay = day;
        dayMentioned = true;
      } else {
        day = inheritedDay;
        inherited = dayMentioned;
        if (!dayMentioned) {
          reasons.add('روز و ساعتش رو نگفتی؛ گذاشتمش برای امروز.');
        }
      }

      // «امشب» carries an implied 20:00 that quick-add does not
      // flag as an explicit time; it is still a timed item.
      final impliedEvening =
          !result.hasExplicitTime &&
          result.dueAt != null &&
          RegExp('$_beforeامشب$_after', unicode: true).hasMatch(segment);
      final hasTime = result.hasExplicitTime || impliedEvening;
      final hour = hasTime ? result.dueAt!.hour : null;
      final minute = hasTime ? result.dueAt!.minute : 0;

      var title = result.title.trim();
      var originalTitle = '';
      var titleWasRewritten = false;
      if (!scheduleOnly && title.isNotEmpty) {
        // Tidy professional title («می‌خوام صبح بیدار شم» →
        // «بیداری»); the spoken remainder stays visible in
        // review under the rewritten title.
        final rewrite = VoiceTitleRewriter.rewrite(title);
        originalTitle = rewrite.original;
        title = rewrite.title;
        titleWasRewritten = rewrite.changed;
      }
      if (scheduleOnly) {
        // Only schedule words were spoken («پس‌فردا» alone at the
        // end of the dictation). Keep the item, title empty,
        // flagged — never dropped, never invented.
        title = '';
        reasons.add('فقط روزش رو گفتی؛ عنوانش رو کامل کن.');
      } else if (title.isEmpty) {
        reasons.add('عنوانش رو کامل کن.');
      }

      // Bare ۱–۶ hour guessed as afternoon/evening by the
      // quick-add heuristic («ساعت پنج» → ۱۷:۰۰): say so.
      final matchedTime = result.matchedText[QuickAddField.time] ?? '';
      if (hasTime && _bareSmallHour(matchedTime)) {
        reasons.add('ساعتش رو چک کن؛ صبحه یا عصر؟');
      }

      final due = DateTime(
        day.year,
        day.month,
        day.day,
        hour ?? 9,
        hour == null ? 0 : minute,
      );
      if (hasTime && !due.isAfter(now)) {
        reasons.add('این زمان گذشته؛ روز و ساعتش رو چک کن.');
      } else if (day.isBefore(today)) {
        reasons.add('این روز گذشته؛ چک کن.');
      }
      if (day.difference(today).inDays > 92) {
        reasons.add('تاریخش خیلی دوره؛ چک کن درست شنیدم.');
      }

      items.add(
        VoicePlanItem(
          id: i,
          title: title,
          day: day,
          hour: hour,
          minute: minute,
          durationMinutes: duration,
          recurrence: result.recurrence,
          priority: result.priority ?? 1,
          notes: result.preservationNoteFa,
          reviewReasonsFa: reasons,
          sourceText: rawSegment,
          inheritedDay: inherited,
          originalTitle: originalTitle,
          titleWasRewritten: titleWasRewritten,
        ),
      );
    }

    if (live &&
        items.length > 1 &&
        items.last.title.isEmpty &&
        items.last.isAllDay) {
      items.removeLast();
    }
    return VoicePlanResult(items: items, transcript: transcript);
  }

  /// True when the matched time text is a bare ۱–۶ hour with no
  /// daypart and no 24-hour colon form — the one quick-add
  /// heuristic that guesses (afternoon/evening).
  static bool _bareSmallHour(String matchedTime) {
    if (matchedTime.isEmpty) return false;
    if (RegExp(r'صبح|بامداد|ظهر|عصر|غروب|شب').hasMatch(matchedTime)) {
      return false;
    }
    if (matchedTime.contains(':') || matchedTime.contains('：')) {
      // Colon form: ۱–۶:xx is also read as afternoon («۵:۳۰»).
      final head = matchedTime.split(RegExp(r'[:：]')).first;
      final n = _minuteValue(head.replaceAll(RegExp(r'[^\d۰-۹٠-٩]'), ''));
      return n >= 1 && n <= 6;
    }
    return RegExp(
      '(?:^|\\s)(?:ساعت\\s+)?(?:یک|دو|سه|چهار|پنج|شش|[1-6۱۲۳۴۵۶])'
      '(?:\\s+و\\s+|\\s*\$)',
      unicode: true,
    ).hasMatch(matchedTime.trim());
  }

  /// Ids of items that overlap another planned item or an
  /// existing busy interval on the same day. Gentle flag only —
  /// overlaps never block saving.
  static Set<int> overlappingIds(
    List<VoicePlanItem> items, {
    List<VoiceBusyInterval> existing = const [],
  }) {
    final flagged = <int>{};
    bool overlaps(int aStart, int aEnd, int bStart, int bEnd) =>
        aStart < bEnd && bStart < aEnd;
    for (var i = 0; i < items.length; i++) {
      final a = items[i];
      if (a.startMinute == null) continue;
      for (var j = i + 1; j < items.length; j++) {
        final b = items[j];
        if (b.startMinute == null || b.day != a.day) continue;
        if (overlaps(
          a.startMinute!,
          a.endMinute!,
          b.startMinute!,
          b.endMinute!,
        )) {
          flagged
            ..add(a.id)
            ..add(b.id);
        }
      }
      for (final busy in existing) {
        if (busy.day != a.day) continue;
        if (overlaps(
          a.startMinute!,
          a.endMinute!,
          busy.startMinute,
          busy.endMinute,
        )) {
          flagged.add(a.id);
        }
      }
    }
    return flagged;
  }

  /// Day group header: «امروز، شنبه ۲۱ آذر» / «فردا، یکشنبه
  /// ۲۲ آذر» / «دوشنبه ۲۳ آذر».
  static String dayLabelFa(DateTime day, {required DateTime now}) {
    final today = DateTime(now.year, now.month, now.day);
    final diff = day.difference(today).inDays;
    final j = Jalali.fromDateTime(day);
    final sameYear = j.year == Jalali.fromDateTime(today).year;
    final jalali = sameYear
        ? '${toPersianDigits(j.day.toString())} ${_monthsFa[j.month - 1]}'
        : formatJalali(day);
    final weekday = jalaliWeekdayName(day);
    return switch (diff) {
      0 => 'امروز، $weekday $jalali',
      1 => 'فردا، $weekday $jalali',
      2 => 'پس‌فردا، $weekday $jalali',
      _ => '$weekday $jalali',
    };
  }
}
