import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/features/tasks/quick_add_parser.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_parser.dart';

/// Saturday 21 Azar 1405, 10:00 — same reference as the quick-add
/// parser tests. Tomorrow = Sunday 22 Azar, Monday = 23 Azar,
/// پس‌فردا = Monday 23 Azar.
final _now = DateTime(2026, 12, 12, 10, 0);
final _today = DateTime(2026, 12, 12);
final _tomorrow = DateTime(2026, 12, 13);
final _monday = DateTime(2026, 12, 14);

VoicePlanResult _parse(String text) => VoicePlanParser.parse(text, now: _now);

void main() {
  group('owner example', () {
    test('verbatim, with commas', () {
      final result = _parse(
        'فردا ساعت هشت صبح بیدار بشم، ساعت نه و نیم کلاس دارم، '
        'ساعت ده یه جای دیگه برم، دوشنبه این کار رو دارم، '
        'پس‌فردا مهمونی دارم',
      );
      expect(result.items, hasLength(5));

      final wake = result.items[0];
      expect(wake.title, 'بیداری', reason: 'spoken title rewritten tidy');
      expect(wake.originalTitle, 'بیدار بشم');
      expect(wake.showOriginalTitle, isTrue);
      expect(wake.day, _tomorrow);
      expect(wake.hour, 8);
      expect(wake.minute, 0);
      expect(wake.needsReview, isFalse);

      final klass = result.items[1];
      expect(klass.title, 'کلاس');
      expect(klass.day, _tomorrow, reason: 'day inherits from فردا');
      expect(klass.inheritedDay, isTrue);
      expect(klass.hour, 9);
      expect(klass.minute, 30);

      final go = result.items[2];
      expect(go.title, 'جای دیگه');
      expect(go.day, _tomorrow);
      expect(go.hour, 10);

      final monday = result.items[3];
      expect(monday.title, 'این کار');
      expect(monday.day, _monday);
      expect(monday.isAllDay, isTrue);

      final party = result.items[4];
      expect(party.title, 'مهمونی');
      expect(party.day, _monday, reason: 'پس‌فردا from Saturday');
      expect(party.isAllDay, isTrue);
    });

    test('same dictation without any punctuation', () {
      final result = _parse(
        'فردا ساعت هشت صبح بیدار بشم ساعت نه و نیم کلاس دارم '
        'ساعت ده یه جای دیگه برم دوشنبه این کار رو دارم '
        'پس‌فردا مهمونی دارم',
      );
      expect(result.items, hasLength(5));
      expect(result.items[0].title, 'بیداری');
      expect(result.items[1].hour, 9);
      expect(result.items[1].minute, 30);
      expect(result.items[2].title, 'جای دیگه');
      expect(result.items[3].day, _monday);
      expect(result.items[4].title, 'مهمونی');
    });

    test('unfinished trailing day is kept and flagged, not dropped', () {
      final result = _parse('فردا ساعت هشت بیدار بشم پس‌فردا');
      expect(result.items, hasLength(2));
      expect(result.items[1].title, isEmpty);
      expect(result.items[1].day, _monday);
      expect(result.items[1].needsReview, isTrue);
    });
  });

  group('days', () {
    test('امروز / امشب / فردا شب', () {
      final result = _parse(
        'امروز ساعت یازده جلسه دارم امشب مهمونی دارم فردا شب شام خونه مامانم',
      );
      expect(result.items, hasLength(3));
      expect(result.items[0].day, _today);
      expect(result.items[0].hour, 11);
      expect(result.items[1].day, _today);
      expect(result.items[1].hour, 20, reason: 'امشب implied evening');
      expect(result.items[2].day, _tomorrow);
      expect(result.items[2].hour, 20);
    });

    test('weekdays and دوشنبه آینده', () {
      final result = _parse(
        'شنبه باشگاه می‌رم دوشنبه آینده جلسه دارم جمعه مهمونی دارم',
      );
      expect(result.items, hasLength(3));
      expect(result.items[0].day, _today, reason: 'today is Saturday');
      // دوشنبه آینده from Saturday = strictly-future Monday (+2).
      expect(result.items[1].day, _monday);
      expect(result.items[2].day, DateTime(2026, 12, 18));
    });

    test('هفته بعد دوشنبه is next week Monday, not the coming one', () {
      final result = _parse('هفته بعد دوشنبه ساعت نه جلسه دارم');
      expect(result.items, hasLength(1));
      // Coming Monday is +2; next week's Monday is +9.
      expect(result.items.single.day, DateTime(2026, 12, 21));
      expect(result.items.single.hour, 9);
    });

    test('دوشنبه هفته بعد, same meaning', () {
      final result = _parse('دوشنبه هفته بعد جلسه دارم');
      expect(result.items.single.day, DateTime(2026, 12, 21));
    });

    test('Jalali dates: digits, ordinal words, cardinal words', () {
      final result = _parse(
        '۲۵ آذر تولد علی هست سوم دی امتحان دارم پانزدهم دی سفر می‌رم',
      );
      expect(result.items, hasLength(3));
      expect(result.items[0].title, contains('تولد علی'));
      // 25 Azar 1405 = 16 Dec 2026.
      expect(result.items[0].day, DateTime(2026, 12, 16));
      // 3 Dey 1405 = 24 Dec 2026.
      expect(result.items[1].day, DateTime(2026, 12, 24));
      // 15 Dey 1405 = 5 Jan 2027.
      expect(result.items[2].day, DateTime(2027, 1, 5));
    });

    test('relative: هفته بعد / دو هفته دیگه / یک ماه بعد / سه روز دیگه', () {
      final result = _parse(
        'هفته بعد جلسه دارم دو هفته دیگه سفر دارم '
        'یک ماه بعد امتحان دارم سه روز دیگه خرید دارم',
      );
      expect(result.items, hasLength(4));
      expect(result.items[0].day, DateTime(2026, 12, 19));
      expect(result.items[1].day, DateTime(2026, 12, 26));
      // 21 Dey 1405 = 11 Jan 2027 (a month ahead).
      expect(result.items[2].day, DateTime(2027, 1, 11));
      expect(result.items[3].day, DateTime(2026, 12, 15));
    });

    test('ماه بعد and digit relatives', () {
      final result = _parse('ماه بعد اجاره رو می‌دم ۲ هفته دیگر چک دارم');
      expect(result.items, hasLength(2));
      expect(result.items[0].day, DateTime(2027, 1, 11));
      expect(result.items[1].day, DateTime(2026, 12, 26));
    });

    test('a month of plans in one dictation', () {
      final result = _parse(
        'فردا ساعت هشت بیدار بشم دوشنبه ساعت ده جلسه دارم '
        '۲۵ آذر تولد دارم هفته بعد سفر دارم یک ماه بعد امتحان دارم',
      );
      expect(result.items, hasLength(5));
      final days = result.byDay.keys.toList();
      expect(days, [
        _tomorrow,
        _monday,
        DateTime(2026, 12, 16),
        DateTime(2026, 12, 19),
        DateTime(2027, 1, 11),
      ]);
    });
  });

  group('times', () {
    test('word times: پنج و ربع, شش و چهل و پنج دقیقه, ده شب', () {
      final result = _parse(
        'فردا پنج و ربع عصر باشگاه می‌رم '
        'ساعت شش و چهل و پنج دقیقه شب شام می‌خورم '
        'ساعت ده شب می‌خوابم',
      );
      expect(result.items, hasLength(3));
      expect(result.items[0].hour, 17);
      expect(result.items[0].minute, 15);
      expect(result.items[1].hour, 18);
      expect(result.items[1].minute, 45);
      expect(result.items[2].hour, 22);
      expect(result.items.every((i) => i.day == _tomorrow), isTrue);
    });

    test('bare پنج و ربع without ساعت or daypart is a time, flagged', () {
      final result = _parse('فردا پنج و ربع باشگاه می‌رم');
      final item = result.items.single;
      expect(item.hour, 17);
      expect(item.minute, 15);
      expect(item.needsReview, isTrue, reason: 'bare ۵ guessed as عصر');
    });

    test('mixed digits: Persian, Arabic, Latin, colon 24h', () {
      final result = _parse(
        'فردا ساعت ۸ صبح بیدار بشم ساعت ٩ و نیم کلاس دارم '
        'ساعت 17:30 باشگاه می‌رم',
      );
      expect(result.items, hasLength(3));
      expect(result.items[0].hour, 8);
      expect(result.items[1].hour, 9);
      expect(result.items[1].minute, 30);
      expect(result.items[2].hour, 17);
      expect(result.items[2].minute, 30);
    });

    test('no time means all-day; dueAt persists at 09:00', () {
      final result = _parse('فردا خرید خونه دارم');
      final item = result.items.single;
      expect(item.isAllDay, isTrue);
      expect(item.dueAt, DateTime(2026, 12, 13, 9));
      expect(item.needsReview, isFalse);
    });

    test('trailing date attaches to its item', () {
      final result = _parse('ساعت نه کلاس دارم فردا');
      expect(result.items, hasLength(1));
      expect(result.items.single.day, _tomorrow);
      expect(result.items.single.hour, 9);
      expect(result.items.single.title, 'کلاس');
    });

    test('past time today is flagged', () {
      final result = _parse('امروز ساعت هشت صبح جلسه داشتم');
      expect(result.items.single.needsReview, isTrue);
    });
  });

  group('inheritance and defaults', () {
    test('no day at all defaults to today and is flagged', () {
      final result = _parse('خرید شیر و نون');
      final item = result.items.single;
      expect(item.day, _today);
      expect(item.isAllDay, isTrue);
      expect(item.needsReview, isTrue);
    });

    test('time-only first item stays today, no silent roll', () {
      // 08:00 already passed at 10:00; quick-add alone would roll
      // to tomorrow, voice planning keeps today and flags it.
      final result = _parse('ساعت هشت صبح جلسه دارم');
      final item = result.items.single;
      expect(item.day, _today);
      expect(item.hour, 8);
      expect(item.needsReview, isTrue);
    });

    test('day carries across several items until a new day', () {
      final result = _parse(
        'دوشنبه ساعت نه کلاس دارم ساعت یازده جلسه دارم '
        'ساعت یک ظهر ناهار دارم سه‌شنبه ساعت ده امتحان دارم',
      );
      expect(result.items, hasLength(4));
      expect(result.items.take(3).every((i) => i.day == _monday), isTrue);
      expect(result.items[2].hour, 13);
      expect(result.items[3].day, DateTime(2026, 12, 15));
    });

    test('بعدش starts a new item inheriting the day', () {
      final result = _parse('فردا ساعت نه کلاس دارم بعدش خرید می‌کنم');
      expect(result.items, hasLength(2));
      expect(result.items[1].title, 'خرید');
      expect(result.items[1].day, _tomorrow);
      expect(result.items[1].isAllDay, isTrue);
    });
  });

  group('duration and recurrence', () {
    test('به مدت یک ساعت / نیم ساعت / ۴۵ دقیقه', () {
      final result = _parse(
        'فردا ساعت نه کلاس دارم به مدت یک ساعت '
        'ساعت یازده جلسه دارم نیم ساعت '
        'ساعت یک ظهر مطالعه دارم ۴۵ دقیقه',
      );
      expect(result.items, hasLength(3));
      expect(result.items[0].durationMinutes, 60);
      expect(result.items[0].title, 'کلاس');
      expect(result.items[1].durationMinutes, 30);
      expect(result.items[2].durationMinutes, 45);
      expect(result.items[2].hour, 13);
    });

    test('clock minute phrase is not eaten as duration', () {
      final result = _parse('فردا ساعت شش و چهل و پنج دقیقه شب شام دارم');
      final item = result.items.single;
      expect(item.hour, 18);
      expect(item.minute, 45);
      expect(item.durationMinutes, isNull);
    });

    test('یک ساعت دیگه is a relative time, not a duration', () {
      final result = _parse('فردا یک ساعت دیگه راه می‌افتم');
      // No duration extraction; the phrase stays visible.
      expect(result.items.single.durationMinutes, isNull);
    });

    test('هر روز / هر دوشنبه recurrence with honest note', () {
      final result = _parse(
        'هر روز ساعت هفت صبح ورزش می‌کنم هر دوشنبه ساعت نه جلسه دارم',
      );
      expect(result.items, hasLength(2));
      expect(result.items[0].recurrence?.kind, QuickAddRecurrenceKind.daily);
      expect(result.items[0].hour, 7);
      expect(result.items[0].notes, contains('تکرار'));
      expect(
        result.items[1].recurrence?.kind,
        QuickAddRecurrenceKind.weeklyWeekday,
      );
      expect(result.items[1].day, _monday);
      expect(result.items[1].hour, 9);
    });
  });

  group('ambiguity safety', () {
    test('quantities are not times or dates', () {
      final result = _parse('فردا خرید ۲ کیلو سیب و دو و نیم کیلو برنج دارم');
      expect(result.items, hasLength(1));
      expect(result.items.single.isAllDay, isTrue);
      expect(result.items.single.title, contains('۲ کیلو سیب'));
    });

    test('دو و نیم ساعت is a duration, not 14:30', () {
      final result = _parse('فردا مطالعه دارم دو و نیم ساعت');
      final item = result.items.single;
      expect(item.isAllDay, isTrue);
      expect(item.durationMinutes, 150);
      expect(item.title, 'مطالعه');
    });

    test('empty and filler-only transcripts yield no items', () {
      expect(_parse('').items, isEmpty);
      expect(_parse('   ').items, isEmpty);
      expect(_parse('خب و بعدش').items, isEmpty);
    });

    test('Arabic ي/ك spellings parse the same', () {
      final result = _parse('فردا ساعت هشت صبح بيدار بشم');
      expect(result.items.single.hour, 8);
      expect(result.items.single.day, _tomorrow);
    });
  });

  group('overlap flags', () {
    test('overlapping planned items both flag; back-to-back do not', () {
      final result = _parse(
        'فردا ساعت نه کلاس دارم به مدت یک ساعت '
        'ساعت نه و نیم جلسه دارم ساعت یازده خرید دارم',
      );
      final flagged = VoicePlanParser.overlappingIds(result.items);
      expect(flagged, {0, 1});
    });

    test('overlap against an existing task flags the new item', () {
      final result = _parse('فردا ساعت نه کلاس دارم');
      final flagged = VoicePlanParser.overlappingIds(
        result.items,
        existing: [
          VoiceBusyInterval(
            day: _tomorrow,
            startMinute: 9 * 60 + 15,
            endMinute: 10 * 60,
            title: 'جلسه قبلی',
          ),
        ],
      );
      expect(flagged, {0});
    });

    test('all-day items never overlap', () {
      final result = _parse('فردا خرید دارم ساعت نه کلاس دارم');
      expect(VoicePlanParser.overlappingIds(result.items), isEmpty);
    });
  });

  group('grouping and labels', () {
    test('byDay keeps spoken day order, sorts times within a day', () {
      // Owner day-lock law: groups read back in the order the
      // days were dictated, never re-sorted under the user.
      final result = _parse(
        'دوشنبه ساعت یازده جلسه دارم فردا ساعت ده کلاس دارم '
        'فردا ساعت هشت بیدار بشم',
      );
      final byDay = result.byDay;
      expect(byDay.keys.toList(), [_monday, _tomorrow]);
      expect(byDay[_tomorrow]!.map((i) => i.hour), [8, 10]);
    });

    test('day labels are Jalali with relative names', () {
      expect(
        VoicePlanParser.dayLabelFa(_today, now: _now),
        'امروز، شنبه ۲۱ آذر',
      );
      expect(
        VoicePlanParser.dayLabelFa(_tomorrow, now: _now),
        'فردا، یکشنبه ۲۲ آذر',
      );
      expect(
        VoicePlanParser.dayLabelFa(_monday, now: _now),
        'پس‌فردا، دوشنبه ۲۳ آذر',
      );
      expect(
        VoicePlanParser.dayLabelFa(DateTime(2026, 12, 19), now: _now),
        'شنبه ۲۸ آذر',
      );
    });
  });
}
