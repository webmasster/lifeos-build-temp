/// Real commands for the Head Coach input (v3, Tripio pattern).
///
/// The coach header has a glass command input, NOT a fake chatbot:
/// the user types a command and it runs a real action. This parser
/// is a pure function (no widgets, no providers) so it is unit
/// tested. Unknown input returns [CoachCommand.unknown] and the UI
/// honestly lists what the coach can do.
///
/// Normalisation: trim, collapse whitespace, map Arabic ي/ك to
/// Persian ی/ک, drop zero-width characters. Matching is
/// substring-based on purpose: «شروع تمرکز» and «تمرکز» both start
/// a focus session.
enum CoachCommand {
  startFocus,
  newTask,
  openTasks,
  openHabits,
  openFitness,
  openNutrition,
  openHome,
  openCalendar,
  openSettings,
  openQuit,
  openLearning,
  unknown,
}

String _normalise(String input) {
  var s = input.trim();
  s = s.replaceAll('ي', 'ی').replaceAll('ك', 'ک');
  s = s.replaceAll(RegExp(r'[\u200c\u200d\u200f\u202a-\u202e]'), '');
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  return s;
}

bool _has(String s, List<String> words) =>
    words.any((w) => s.contains(w));

CoachCommand parseCoachCommand(String input) {
  final s = _normalise(input);
  if (s.isEmpty) return CoachCommand.unknown;

  // «وظیفهٔ جدید» must win over plain «وظیفه» (openTasks).
  if (_has(s, ['وظیفه']) &&
      _has(s, ['جدید', 'بساز', 'اضافه', 'ثبت', 'ایجاد'])) {
    return CoachCommand.newTask;
  }
  if (_has(s, ['تمرکز', 'فوکوس', 'پومودورو', 'پومودرو'])) {
    return CoachCommand.startFocus;
  }
  if (_has(s, ['وظیفه', 'کارها', 'تسک'])) {
    return CoachCommand.openTasks;
  }
  if (_has(s, ['عادت'])) return CoachCommand.openHabits;
  if (_has(s, ['ورزش', 'حرکت', 'تمرین', 'باشگاه'])) {
    return CoachCommand.openFitness;
  }
  if (_has(s, ['تغذیه', 'غذا', 'کالری', 'آب'])) {
    return CoachCommand.openNutrition;
  }
  if (_has(s, ['تقویم'])) return CoachCommand.openCalendar;
  if (_has(s, ['تنظیمات'])) return CoachCommand.openSettings;
  if (_has(s, ['ترک', 'سیگار'])) return CoachCommand.openQuit;
  if (_has(s, ['یادگیری', 'درس', 'آزمون', 'کوییز'])) {
    return CoachCommand.openLearning;
  }
  if (_has(s, ['خانه', 'امروز', 'برنامه', 'داشبورد'])) {
    return CoachCommand.openHome;
  }
  return CoachCommand.unknown;
}
