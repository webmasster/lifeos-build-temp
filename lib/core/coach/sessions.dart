import '../time/jalali.dart';
import 'capacity.dart';
import 'coach_models.dart';
import 'coach_thresholds.dart';

/// Builds the three coach sessions from a [CoachData] snapshot.
/// Sessions are generated on demand from real data — never scheduled
/// fake content. Each session shows the data it is based on, and its
/// single reflection [CoachSessionDraft.note] is derived from that
/// data, never a generic motivational sentence.

CoachSessionDraft buildMorningSession(
  CoachData data,
  CoachThresholds thresholds,
  List<CoachSuggestion> suggestions,
) {
  final today = data.todayEpoch;
  final openToday =
      data.todayTasks.where((t) => !t.completed).toList();
  final doneToday =
      data.todayTasks.where((t) => t.completed).length;
  final capacity = dailyCapacityMinutes(
    wakeTime: data.wakeTime,
    sleepTime: data.sleepTime,
    thresholds: thresholds,
  );
  final load = estimatedLoadMinutes(data.todayTasks, thresholds);
  final habitsDue = data.habits
      .where((h) => !h.checkedDays.contains(today))
      .length;
  final topTasks = List<CoachTaskInput>.from(openToday)
    ..sort((a, b) {
      final aDue = a.dueDayEpoch ?? 1 << 30;
      final bDue = b.dueDayEpoch ?? 1 << 30;
      return aDue.compareTo(bDue);
    });

  final lines = <SessionLine>[
    SessionLine(
      label: 'وظایف امروز',
      value:
          '${toPersianDigits(data.todayTasks.length.toString())} وظیفه '
          '(${toPersianDigits(doneToday.toString())} انجام‌شده)',
    ),
    SessionLine(
      label: 'ظرفیت امروز',
      value:
          '${formatMinutesFa(load)} بار در برابر '
          '${formatMinutesFa(capacity)} ظرفیت',
    ),
    SessionLine(
      label: 'عادت‌های امروز',
      value: habitsDue == 0
          ? 'همه ثبت شده‌اند'
          : '${toPersianDigits(habitsDue.toString())} عادت هنوز ثبت نشده',
    ),
  ];

  String note;
  if (data.todayTasks.isEmpty && data.habits.isEmpty) {
    note = 'برای امروز چیزی ثبت نشده است؛ اگر کاری داری، اول آن را '
        'در وظایف ثبت کن تا مربی بتواند برنامه‌ریزی کند.';
  } else if (load > capacity && capacity > 0) {
    note = 'امروز بار زیادی داری؛ سه وظیفه اول را مشخص کن و بقیه را '
        'به روزهای بعد منتقل کن.';
  } else if (topTasks.isNotEmpty) {
    note = 'با مهم‌ترین وظیفه امروز شروع کن؛ بقیه بعد از آن راحت‌تر '
        'انجام می‌شوند.';
  } else {
    note = 'وظیفه بازی برای امروز نیست؛ روز را با عادت‌ها شروع کن.';
  }

  return CoachSessionDraft(
    type: 'morning',
    title: 'جلسه صبح — برنامه امروز',
    lines: lines,
    suggestions: suggestions,
    note: note,
  );
}

CoachSessionDraft buildMiddaySession(
  CoachData data,
  CoachThresholds thresholds,
  List<CoachSuggestion> suggestions,
) {
  final total = data.todayTasks.length;
  final done = data.todayTasks.where((t) => t.completed).length;
  final remaining = total - done;
  final habitsDone = data.habits
      .where((h) => h.checkedDays.contains(data.todayEpoch))
      .length;

  final lines = <SessionLine>[
    SessionLine(
      label: 'پیشرفت تا ظهر',
      value: total == 0
          ? 'وظیفه‌ای برای امروز ثبت نشده است'
          : '${toPersianDigits(done.toString())} از '
              '${toPersianDigits(total.toString())} وظیفه انجام شده',
    ),
    SessionLine(
      label: 'باقی‌مانده امروز',
      value: remaining == 0
          ? 'چیزی باقی نمانده است'
          : '${toPersianDigits(remaining.toString())} وظیفه',
    ),
    SessionLine(
      label: 'عادت‌های ثبت‌شده امروز',
      value: data.habits.isEmpty
          ? 'عادتی ثبت نشده است'
          : '${toPersianDigits(habitsDone.toString())} از '
              '${toPersianDigits(data.habits.length.toString())}',
    ),
  ];

  String note;
  if (total == 0) {
    note = 'برای امروز وظیفه‌ای ثبت نشده است؛ اگر کاری در ذهنت هست، '
        'حالا ثبتش کن.';
  } else if (done == total) {
    note = 'همه وظایف امروز تا ظهر انجام شده‌اند؛ بقیه روز را با '
        'عادت‌ها یا استراحت بگذران.';
  } else if (done * 2 < total) {
    note = 'کمتر از نصف وظایف امروز انجام شده است؛ یک وظیفه کوچک را '
        'همین حالا انجام بده تا جریان برگردد.';
  } else {
    note = 'بیشتر از نصف راه را رفته‌ای؛ باقی‌مانده را یکی‌یکی جلو ببر.';
  }

  return CoachSessionDraft(
    type: 'midday',
    title: 'جلسه ظهر — بررسی میانه روز',
    lines: lines,
    suggestions: suggestions,
    note: note,
  );
}

CoachSessionDraft buildEveningSession(
  CoachData data,
  CoachThresholds thresholds,
  List<CoachSuggestion> suggestions,
) {
  final total = data.todayTasks.length;
  final done = data.todayTasks.where((t) => t.completed).length;
  final overdueNow = data.allTasks
      .where(
        (t) =>
            !t.completed &&
            t.dueDayEpoch != null &&
            t.dueDayEpoch! < data.todayEpoch,
      )
      .length;
  final habitsDone = data.habits
      .where((h) => h.checkedDays.contains(data.todayEpoch))
      .length;
  final activeStreaks =
      data.habits.where((h) => h.streak > 0).length;

  final lines = <SessionLine>[
    SessionLine(
      label: 'انجام‌شده در برابر برنامه',
      value: total == 0
          ? 'وظیفه‌ای برای امروز ثبت نشده بود'
          : '${toPersianDigits(done.toString())} از '
              '${toPersianDigits(total.toString())} وظیفه',
    ),
    SessionLine(
      label: 'عقب‌افتاده',
      value: overdueNow == 0
          ? 'وظیفه عقب‌افتاده‌ای نیست'
          : '${toPersianDigits(overdueNow.toString())} وظیفه عقب‌افتاده',
    ),
    SessionLine(
      label: 'عادت‌های امروز',
      value: data.habits.isEmpty
          ? 'عادتی ثبت نشده است'
          : '${toPersianDigits(habitsDone.toString())} از '
              '${toPersianDigits(data.habits.length.toString())} ثبت شد؛ '
              '${toPersianDigits(activeStreaks.toString())} رگه فعال',
    ),
  ];

  String note;
  if (total > 0 && done == total && overdueNow == 0) {
    note = 'امروز همه وظایف انجام شد و چیزی عقب نیفتاد؛ یک روز کامل.';
  } else if (overdueNow > 0) {
    note = '${toPersianDigits(overdueNow.toString())} وظیفه عقب‌افتاده '
        'است؛ فردا صبح اول سراغ آن‌ها برو، نه سراغ کار جدید.';
  } else if (total == 0) {
    note = 'امروز وظیفه‌ای ثبت نشده بود؛ فردا را از شب قبل برنامه‌ریزی کن.';
  } else {
    note = '${toPersianDigits((total - done).toString())} وظیفه از '
        'امروز ماند؛ تصمیم بگیر کدام به فردا منتقل شود و کدام حذف شود.';
  }

  return CoachSessionDraft(
    type: 'evening',
    title: 'جلسه عصر — مرور روز',
    lines: lines,
    suggestions: suggestions,
    note: note,
  );
}
