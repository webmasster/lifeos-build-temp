import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/features/tasks/quick_add_parser.dart';

/// Fixed reference moment: Saturday 21 Azar 1405, 10:00 local
/// (2026-12-12). Every expectation below is derived from it.
final now = DateTime(2026, 12, 12, 10, 0);

QuickAddResult parse(
  String input, {
  DateTime? at,
  Set<QuickAddField> ignored = const {},
  Set<String> ignoredTags = const {},
}) {
  return QuickAddParser.parse(
    input,
    now: at ?? now,
    ignored: ignored,
    ignoredTags: ignoredTags,
  );
}

void main() {
  group('relative dates', () {
    test('فردا + ساعت ۵ عصر (the راهمون example)', () {
      final r = parse('فردا ساعت ۵ عصر جلسه با علی');
      expect(r.title, 'جلسه با علی');
      expect(r.dueAt, DateTime(2026, 12, 13, 17, 0));
      expect(r.hasExplicitDate, isTrue);
      expect(r.hasExplicitTime, isTrue);
      expect(r.dateLabelFa, 'فردا، ۲۲ آذر');
      expect(r.timeLabelFa, 'ساعت ۱۷:۰۰');
    });

    test('امروز keeps today even with a past time (explicit date)', () {
      final r = parse('امروز ساعت ۹ تماس با بانک');
      expect(r.title, 'تماس با بانک');
      expect(r.dueAt, DateTime(2026, 12, 12, 9, 0));
    });

    test('پس‌فردا with ZWNJ', () {
      final r = parse('پس‌فردا تحویل پروژه');
      expect(r.title, 'تحویل پروژه');
      expect(r.dueAt, DateTime(2026, 12, 14, 9, 0));
      expect(r.dateLabelFa, 'پس‌فردا، ۲۳ آذر');
    });

    test('پس فردا with a space is consumed whole', () {
      final r = parse('پس فردا تحویل پروژه');
      expect(r.title, 'تحویل پروژه');
      expect(r.dueAt, DateTime(2026, 12, 14, 9, 0));
    });

    test('امشب is today 20:00', () {
      final r = parse('امشب فیلم ببین');
      expect(r.title, 'فیلم ببین');
      expect(r.dueAt, DateTime(2026, 12, 12, 20, 0));
    });

    test('امشب with an explicit time uses the explicit time', () {
      final r = parse('امشب ساعت ۹ مهمونی');
      expect(r.title, 'مهمونی');
      expect(r.dueAt, DateTime(2026, 12, 12, 21, 0));
    });

    test('date-only defaults to 09:00 like the editor sheet', () {
      final r = parse('فردا خرید نان');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
      expect(r.hasExplicitTime, isFalse);
      expect(r.timeLabelFa, isNull);
    });

    test('هفته آینده is +7 days', () {
      final r = parse('هفته آینده سفر');
      expect(r.title, 'سفر');
      expect(r.dueAt, DateTime(2026, 12, 19, 9, 0));
    });

    test('۳ روز دیگه', () {
      final r = parse('۳ روز دیگه سررسید قسط');
      expect(r.title, 'سررسید قسط');
      expect(r.dueAt, DateTime(2026, 12, 15, 9, 0));
    });
  });

  group('weekday names', () {
    test('شنبه on a Saturday means today', () {
      final r = parse('شنبه بازار برو');
      expect(r.title, 'بازار برو');
      expect(r.dueAt, DateTime(2026, 12, 12, 9, 0));
    });

    test('شنبه آینده on a Saturday means next week', () {
      final r = parse('شنبه آینده بازار برو');
      expect(r.dueAt, DateTime(2026, 12, 19, 9, 0));
    });

    test('جمعه is the coming Friday', () {
      final r = parse('جمعه ناهار خونه مامان');
      expect(r.title, 'ناهار خونه مامان');
      expect(r.dueAt, DateTime(2026, 12, 18, 9, 0));
      expect(r.dateLabelFa, 'جمعه، ۲۷ آذر');
    });

    test('سه‌شنبه with ZWNJ', () {
      final r = parse('سه‌شنبه کلاس زبان');
      expect(r.title, 'کلاس زبان');
      expect(r.dueAt, DateTime(2026, 12, 15, 9, 0));
    });

    test('سه شنبه with a space', () {
      final r = parse('سه شنبه کلاس زبان');
      expect(r.title, 'کلاس زبان');
      expect(r.dueAt, DateTime(2026, 12, 15, 9, 0));
    });

    test('دوشنبه ساعت ۱۰ صبح', () {
      final r = parse('دوشنبه ساعت ۱۰ صبح جلسه تیم');
      expect(r.title, 'جلسه تیم');
      expect(r.dueAt, DateTime(2026, 12, 14, 10, 0));
    });
  });

  group('absolute Jalali dates', () {
    test('۱۵ آذر already passed this year rolls to next year', () {
      // Today is 21 Azar 1405, so 15 Azar means Azar 1406.
      final r = parse('۱۵ آذر تولد سارا');
      expect(r.title, 'تولد سارا');
      expect(r.dueAt!.year, 2027);
      expect(r.dateLabelFa, contains('۱۵ آذر'));
    });

    test('۲۵ آذر is later this month', () {
      final r = parse('۲۵ آذر پرداخت اجاره');
      expect(r.title, 'پرداخت اجاره');
      expect(r.dueAt, DateTime(2026, 12, 16, 9, 0));
    });

    test('Latin digits: 15 آذر parses the same', () {
      final r = parse('25 آذر پرداخت اجاره');
      expect(r.dueAt, DateTime(2026, 12, 16, 9, 0));
    });

    test('explicit year is honoured', () {
      final r = parse('۱ فروردین ۱۴۰۶ عید دیدنی');
      expect(r.title, 'عید دیدنی');
      expect(r.dueAt, DateTime(2027, 3, 21, 9, 0));
    });

    test('explicit past year stays as written', () {
      final r = parse('۱۵ آذر ۱۴۰۴ خاطره');
      expect(r.dueAt!.year, 2025);
    });

    test('invalid day ۳۱ آذر (30-day month) does not parse', () {
      final r = parse('۳۱ آذر جلسه');
      expect(r.dueAt, isNull);
      expect(r.title, '۳۱ آذر جلسه');
    });

    test('month name alone is not a date', () {
      final r = parse('آذر ماه تولدمه');
      expect(r.dueAt, isNull);
      expect(r.title, 'آذر ماه تولدمه');
    });
  });

  group('times', () {
    test('ساعت ۹ bare hour 7-12 stays morning; past today rolls', () {
      // Typed at 10:00, 09:00 today already passed → tomorrow.
      final r = parse('ساعت ۹ جلسه');
      expect(r.title, 'جلسه');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
      expect(r.hasExplicitDate, isFalse);
    });

    test('ساعت ۱۱ later today stays today', () {
      final r = parse('ساعت ۱۱ جلسه');
      expect(r.dueAt, DateTime(2026, 12, 12, 11, 0));
    });

    test('ساعت ۵ bare hour 1-6 reads as evening', () {
      final r = parse('ساعت ۵ جلسه');
      expect(r.dueAt, DateTime(2026, 12, 12, 17, 0));
    });

    test('۹:۳۰ colon time, past today rolls to tomorrow', () {
      final r = parse('۹:۳۰ قرار دندانپزشکی');
      expect(r.title, 'قرار دندانپزشکی');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 30));
    });

    test('Latin colon time 17:45 is 24-hour', () {
      final r = parse('17:45 پرواز');
      expect(r.title, 'پرواز');
      expect(r.dueAt, DateTime(2026, 12, 12, 17, 45));
    });

    test('۹ صبح', () {
      final r = parse('فردا ۹ صبح ورزش');
      expect(r.title, 'ورزش');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
    });

    test('۵ عصر', () {
      final r = parse('فردا ۵ عصر خرید');
      expect(r.dueAt, DateTime(2026, 12, 13, 17, 0));
    });

    test('۸ شب', () {
      final r = parse('فردا ۸ شب مهمونی');
      expect(r.dueAt, DateTime(2026, 12, 13, 20, 0));
    });

    test('۱۲ ظهر is noon', () {
      final r = parse('فردا ۱۲ ظهر ناهار');
      expect(r.dueAt, DateTime(2026, 12, 13, 12, 0));
    });

    test('bare ظهر is 12:00', () {
      final r = parse('فردا ظهر ناهار با رضا');
      expect(r.title, 'ناهار با رضا');
      expect(r.dueAt, DateTime(2026, 12, 13, 12, 0));
    });

    test('ساعت نه و نیم word hour + half (bare ۹ stays 09:30)', () {
      final r = parse('فردا ساعت نه و نیم جلسه');
      expect(r.title, 'جلسه');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 30));
    });

    test('ساعت نه و نیم شب word hour + half + daypart', () {
      final r = parse('فردا ساعت نه و نیم شب جلسه');
      expect(r.title, 'جلسه');
      expect(r.dueAt, DateTime(2026, 12, 13, 21, 30));
    });

    test('نه صبح word hour with daypart', () {
      final r = parse('فردا نه صبح کلاس');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
    });

    test('فردا صبح bare daypart next to date = 09:00', () {
      final r = parse('فردا صبح دویدن');
      expect(r.title, 'دویدن');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
      expect(r.hasExplicitTime, isTrue);
    });

    test('فردا شب bare daypart next to date = 20:00', () {
      final r = parse('فردا شب سینما');
      expect(r.title, 'سینما');
      expect(r.dueAt, DateTime(2026, 12, 13, 20, 0));
    });

    test('صبح فردا daypart before the date word', () {
      final r = parse('صبح فردا دویدن');
      expect(r.title, 'دویدن');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
    });

    test('invalid hour ۲۵ does not parse as time', () {
      final r = parse('ساعت ۲۵ جلسه');
      expect(r.dueAt, isNull);
      expect(r.title, 'ساعت ۲۵ جلسه');
    });

    test('invalid minute ۹:۷۵ does not parse', () {
      final r = parse('۹:۷۵ جلسه');
      expect(r.dueAt, isNull);
    });
  });

  group('recurrence', () {
    test('هر روز first occurrence today', () {
      final r = parse('هر روز مدیتیشن');
      expect(r.title, 'مدیتیشن');
      expect(r.recurrence?.kind, QuickAddRecurrenceKind.daily);
      expect(r.dueAt, DateTime(2026, 12, 12, 9, 0));
      expect(r.preservationNoteFa, contains('هر روز'));
    });

    test('هر روز ساعت ۷ صبح, time still ahead today', () {
      final r = parse('هر روز ساعت ۷ صبح دویدن', at: DateTime(2026, 12, 12, 6));
      expect(r.dueAt, DateTime(2026, 12, 12, 7, 0));
    });

    test('هر روز ساعت ۷ صبح typed at 10:00 starts tomorrow', () {
      final r = parse('هر روز ساعت ۷ صبح دویدن');
      expect(r.dueAt, DateTime(2026, 12, 13, 7, 0));
    });

    test('هر هفته', () {
      final r = parse('هر هفته گزارش هفتگی');
      expect(r.recurrence?.kind, QuickAddRecurrenceKind.weekly);
      expect(r.title, 'گزارش هفتگی');
    });

    test('هر ماه', () {
      final r = parse('هر ماه پرداخت قبض');
      expect(r.recurrence?.kind, QuickAddRecurrenceKind.monthly);
    });

    test('هر شنبه is weekly on Saturday, not a plain date', () {
      final r = parse('هر شنبه بازار');
      expect(r.title, 'بازار');
      expect(r.recurrence?.kind, QuickAddRecurrenceKind.weeklyWeekday);
      expect(r.recurrence?.labelFa, 'هر شنبه');
      expect(r.hasExplicitDate, isFalse);
      expect(r.dueAt, DateTime(2026, 12, 12, 9, 0));
    });

    test('روزهای زوج: today is 21 Azar (odd) so first is tomorrow', () {
      final r = parse('روزهای زوج باشگاه');
      expect(r.title, 'باشگاه');
      expect(r.recurrence?.kind, QuickAddRecurrenceKind.evenDays);
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
    });

    test('روزهای فرد: today is odd, first occurrence today', () {
      final r = parse('روزهای فرد مطالعه');
      expect(r.recurrence?.kind, QuickAddRecurrenceKind.oddDays);
      expect(r.dueAt, DateTime(2026, 12, 12, 9, 0));
    });

    test('explicit date + recurrence keeps the explicit start', () {
      final r = parse('از فردا هر روز تمرین');
      // «از» stays in the title; the date and recurrence both parse.
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
      expect(r.recurrence?.kind, QuickAddRecurrenceKind.daily);
    });
  });

  group('priority', () {
    test('مهم is high and leaves the title', () {
      final r = parse('فردا جلسه مهم');
      expect(r.title, 'جلسه');
      expect(r.priority, 2);
    });

    test('مهم نیست is not a priority marker', () {
      final r = parse('این کار مهم نیست');
      expect(r.priority, isNull);
      expect(r.title, 'این کار مهم نیست');
    });

    test('اولویت بالا', () {
      final r = parse('اولویت بالا ارسال گزارش');
      expect(r.title, 'ارسال گزارش');
      expect(r.priority, 2);
    });

    test('اولویت کم is low', () {
      final r = parse('مرتب کردن فایل‌ها اولویت کم');
      expect(r.title, 'مرتب کردن فایل‌ها');
      expect(r.priority, 0);
    });

    test('اولویت ۱ is high (Todoist numbering)', () {
      final r = parse('اولویت ۱ تماس');
      expect(r.priority, 2);
    });

    test('standalone ! is high', () {
      final r = parse('ارسال فاکتور !');
      expect(r.title, 'ارسال فاکتور');
      expect(r.priority, 2);
    });

    test('!! glued to a word is high', () {
      final r = parse('ارسال فاکتور!!');
      expect(r.title, 'ارسال فاکتور');
      expect(r.priority, 2);
    });

    test('single ! glued to a word is punctuation', () {
      final r = parse('تولدت مبارک!');
      expect(r.priority, isNull);
      expect(r.title, 'تولدت مبارک!');
    });
  });

  group('tags', () {
    test('#tag parsed, previewed, preserved in notes', () {
      final r = parse('فردا جلسه #کار');
      expect(r.title, 'جلسه');
      expect(r.tags, ['کار']);
      expect(r.preservationNoteFa, contains('#کار'));
    });

    test('multiple tags', () {
      final r = parse('خرید هدیه #خانواده #خرید');
      expect(r.title, 'خرید هدیه');
      expect(r.tags, ['خانواده', 'خرید']);
    });
  });

  group('ambiguity safety', () {
    test('خرید ۲ کیلو سیب: quantity is not a time or date', () {
      final r = parse('خرید ۲ کیلو سیب');
      expect(r.title, 'خرید ۲ کیلو سیب');
      expect(r.dueAt, isNull);
      expect(r.hasChips, isFalse);
    });

    test('خواندن ۲۰ صفحه: bare number stays', () {
      final r = parse('خواندن ۲۰ صفحه');
      expect(r.title, 'خواندن ۲۰ صفحه');
      expect(r.dueAt, isNull);
    });

    test('phone number stays in the title', () {
      final r = parse('تماس با ۰۹۱۲۳۴۵۶۷۸۹');
      expect(r.title, 'تماس با ۰۹۱۲۳۴۵۶۷۸۹');
      expect(r.dueAt, isNull);
    });

    test('no date at all: plain title, no due date', () {
      final r = parse('مرتب کردن اتاق');
      expect(r.title, 'مرتب کردن اتاق');
      expect(r.dueAt, isNull);
      expect(r.priority, isNull);
    });

    test('empty input', () {
      final r = parse('   ');
      expect(r.title, '');
      expect(r.dueAt, isNull);
    });

    test('only a date: full text becomes the title, no date', () {
      final r = parse('فردا');
      expect(r.title, 'فردا');
      expect(r.dueAt, isNull);
      expect(r.emptyTitleFallback, isTrue);
    });

    test('only date+time: full text becomes the title', () {
      final r = parse('فردا ساعت ۵');
      expect(r.title, 'فردا ساعت ۵');
      expect(r.dueAt, isNull);
      expect(r.emptyTitleFallback, isTrue);
    });

    test('first date wins, the second stays visible in the title', () {
      final r = parse('فردا یا پس‌فردا جلسه');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
      expect(r.title, contains('پس‌فردا'));
    });

    test('Arabic ي/ك spellings normalise for matching', () {
      final r = parse('فردا جلسه كاري مهم');
      expect(r.priority, 2);
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
    });
  });

  group('chip correction (ignored fields)', () {
    test('ignoring date returns the token to the title', () {
      final r = parse(
        'فردا ساعت ۵ جلسه',
        ignored: {QuickAddField.date},
      );
      expect(r.title, 'فردا جلسه');
      // Time alone: today 17:00, still ahead of 10:00.
      expect(r.dueAt, DateTime(2026, 12, 12, 17, 0));
      expect(r.dateLabelFa, isNull);
    });

    test('ignoring time keeps the date at the 09:00 default', () {
      final r = parse(
        'فردا ساعت ۵ جلسه',
        ignored: {QuickAddField.time},
      );
      expect(r.title, 'ساعت ۵ جلسه');
      expect(r.dueAt, DateTime(2026, 12, 13, 9, 0));
      expect(r.timeLabelFa, isNull);
    });

    test('ignoring priority keeps مهم in the title', () {
      final r = parse('جلسه مهم', ignored: {QuickAddField.priority});
      expect(r.title, 'جلسه مهم');
      expect(r.priority, isNull);
    });

    test('ignoring recurrence drops the derived date', () {
      final r = parse('هر روز مدیتیشن', ignored: {QuickAddField.recurrence});
      expect(r.title, 'هر روز مدیتیشن');
      expect(r.recurrence, isNull);
      expect(r.dueAt, isNull);
    });

    test('ignoring one tag keeps the other', () {
      final r = parse('خرید هدیه #خانواده #خرید', ignoredTags: {'خانواده'});
      expect(r.tags, ['خرید']);
      expect(r.title, contains('#خانواده'));
    });
  });

  group('combined sentences', () {
    test('everything at once', () {
      final r = parse('فردا ساعت ۵ عصر جلسه مهم #کار');
      expect(r.title, 'جلسه');
      expect(r.dueAt, DateTime(2026, 12, 13, 17, 0));
      expect(r.priority, 2);
      expect(r.tags, ['کار']);
    });

    test('date at the end of the sentence', () {
      final r = parse('جلسه با علی فردا ساعت ۵ عصر');
      expect(r.title, 'جلسه با علی');
      expect(r.dueAt, DateTime(2026, 12, 13, 17, 0));
    });

    test('matched text is reported per field', () {
      final r = parse('فردا ساعت ۵ عصر جلسه مهم');
      expect(r.matchedText[QuickAddField.date], 'فردا');
      expect(r.matchedText[QuickAddField.time], 'ساعت ۵ عصر');
      expect(r.matchedText[QuickAddField.priority], 'مهم');
    });
  });
}
