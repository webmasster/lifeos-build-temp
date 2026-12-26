/// Eight specialist coaches (Phase 4): rule-based, same pattern as
/// the Phase 3 central coach — pure functions over a data snapshot,
/// every suggestion carrying an evidence line traceable to real
/// data. A coach with no data for its domain says so honestly
/// (through [SpecialistCoachResult.hasData]) instead of inventing
/// advice. Fitness/calm advice is general only, never medical;
/// the business coach never gives finance advice (no finance module
/// exists yet).
library;

import '../l10n/app_locale.dart';
import '../l10n/strings_learning_coach.dart';
import '../logic/dates.dart';
import 'capacity.dart';
import 'coach_models.dart';
import 'coach_thresholds.dart';
import 'rules.dart' show consecutiveOverdueDays;

/// One learning path, as the specialist engine sees it.
class SpecialistPathInput {
  const SpecialistPathInput({
    required this.id,
    required this.title,
    required this.totalSteps,
    required this.completedSteps,
    required this.lastActivityDay,
    required this.reviewsDue,
    required this.studyDays,
  });

  final String id;
  final String title;
  final int totalSteps;
  final int completedSteps;

  /// Day epoch of the last learning activity on this path
  /// (study log, completed step or completed review), or null.
  final int? lastActivityDay;

  /// Reviews due today or overdue on this path.
  final int reviewsDue;

  /// Day epochs with a study log on this path.
  final Set<int> studyDays;

  int get remainingSteps => totalSteps - completedSteps;
}

/// One project, as the specialist engine sees it.
class SpecialistProjectInput {
  const SpecialistProjectInput({
    required this.id,
    required this.name,
    required this.openTasks,
    required this.overdueTasks,
    required this.oldestOpenDay,
  });

  final String id;
  final String name;

  /// Open tasks in this project.
  final List<CoachTaskInput> openTasks;

  /// Open tasks in this project that are overdue.
  final List<CoachTaskInput> overdueTasks;

  /// Day epoch the oldest open task was created, or null.
  final int? oldestOpenDay;
}

/// Everything the specialist rules read, in one snapshot.
class SpecialistData {
  const SpecialistData({
    required this.now,
    required this.allTasks,
    required this.habits,
    required this.paths,
    required this.projects,
    required this.wakeTime,
    required this.sleepTime,
  });

  final DateTime now;
  final List<CoachTaskInput> allTasks;
  final List<CoachHabitInput> habits;
  final List<SpecialistPathInput> paths;
  final List<SpecialistProjectInput> projects;
  final String wakeTime;
  final String sleepTime;

  int get todayEpoch => dayEpoch(now);
}

/// Metadata for one specialist coach. [title]/[description] keep
/// the Persian reference text; the UI displays the localised
/// strings by stable [id] (lcSpecialistTitle/Description) and maps
/// the icon by [id] too.
class SpecialistCoachInfo {
  const SpecialistCoachInfo({
    required this.id,
    required this.title,
    required this.description,
  });

  final String id;
  final String title;
  final String description;
}

/// The eight specialist coaches, in display order.
const specialistCoaches = <SpecialistCoachInfo>[
  SpecialistCoachInfo(
    id: 'time',
    title: 'مربی زمان',
    description: 'مدیریت بار روزانه و سررسیدها',
  ),
  SpecialistCoachInfo(
    id: 'learning',
    title: 'مربی یادگیری',
    description: 'پیگیری مسیرها و مرورها',
  ),
  SpecialistCoachInfo(
    id: 'fitness',
    title: 'مربی تناسب',
    description: 'عادت‌های ورزشی و تحرک',
  ),
  SpecialistCoachInfo(
    id: 'calm',
    title: 'مربی آرامش',
    description: 'توقف و تجدید قوا زیر فشار',
  ),
  SpecialistCoachInfo(
    id: 'business',
    title: 'مربی کسب‌وکار',
    description: 'پیگیری پروژه‌ها و کارهای مانده',
  ),
  SpecialistCoachInfo(
    id: 'technical',
    title: 'مربی فنی',
    description: 'پیشرفت مسیرهای فنی',
  ),
  SpecialistCoachInfo(
    id: 'language',
    title: 'مربی زبان',
    description: 'پیگیری مطالعه زبان',
  ),
  SpecialistCoachInfo(
    id: 'music',
    title: 'مربی موسیقی',
    description: 'تمرین منظم ساز و موسیقی',
  ),
];

/// Evaluation result for one coach.
class SpecialistCoachResult {
  const SpecialistCoachResult({
    required this.coach,
    required this.suggestions,
    required this.hasData,
  });

  final SpecialistCoachInfo coach;
  final List<CoachSuggestion> suggestions;

  /// False when the user has no data at all in this coach's domain
  /// (e.g. no fitness habit) — the UI then says so honestly.
  final bool hasData;
}

/// Keyword lists used to recognise habits/paths by title. Matching
/// is transparent: the evidence line always names the matched
/// habit or path, so the user can see why a coach spoke up.
const _fitnessKeywords = <String>[
  'ورزش',
  'پیاده‌روی',
  'پیاده روی',
  'دویدن',
  'شنا',
  'یوگا',
  'بدنسازی',
  'تناسب',
  'دوچرخه',
  'پیاده',
  'fitness',
  'workout',
  'running',
  'swim',
  'yoga',
  'gym',
  'رياضة',
  'جري',
  'سباحة',
  'ejercicio',
  'correr',
  'nadar',
  'sport',
  'laufen',
  'schwimmen',
  'course',
  'natation',
];

const _calmKeywords = <String>[
  'مدیتیشن',
  'آرامش',
  'تنفس',
  'ذهن‌آگاهی',
  'مراقبه',
  'یوگا',
  'meditation',
  'calm',
  'breathing',
  'mindfulness',
  'yoga',
  'تأمل',
  'هدوء',
  'تنفس',
  'meditación',
  'calma',
  'respiración',
  'ruhe',
  'atmen',
  'méditation',
  'calme',
  'respiration',
];

const _musicKeywords = <String>[
  'موسیقی',
  'گیتار',
  'پیانو',
  'ساز',
  'آواز',
  'ویلن',
  'ویلون',
  'سنتور',
  'تار',
  'سه‌تار',
  'music',
  'guitar',
  'piano',
  'violin',
  'singing',
  'موسيقى',
  'غيتار',
  'بيانو',
  'música',
  'guitarra',
  'musik',
  'gitarre',
  'klavier',
  'musique',
  'guitare',
];

const _languageKeywords = <String>[
  'ژاپنی',
  'زبان',
  'انگلیسی',
  'فرانسه',
  'آلمانی',
  'عربی',
  'اسپانیایی',
  'ایتالیایی',
  'کره‌ای',
  'چینی',
  'ترکی',
  'japanese',
  'language',
  'english',
  'french',
  'german',
  'arabic',
  'spanish',
  'italian',
  'korean',
  'chinese',
  'turkish',
  'يابانية',
  'لغة',
  'إنجليزية',
  'japonés',
  'idioma',
  'inglés',
  'japanisch',
  'sprache',
  'englisch',
  'japonais',
  'langue',
  'anglais',
];

const _technicalKeywords = <String>[
  'برنامه‌نویسی',
  'برنامه نویسی',
  'فلاتر',
  'پایتون',
  'فنی',
  'کامپیوتر',
  'کدنویسی',
  'programming',
  'flutter',
  'python',
  'coding',
  'computer',
  'برمجة',
  'حاسوب',
  'programación',
  'ordenador',
  'programmieren',
  'programmation',
  'ordinateur',
];

bool _matches(String title, List<String> keywords) {
  final t = title.trim().toLowerCase();
  return keywords.any((k) => t.contains(k.toLowerCase()));
}

/// Evaluates all eight specialist coaches over [data]. Returns one
/// result per coach, in display order.
List<SpecialistCoachResult> evaluateSpecialistCoaches(
  SpecialistData data,
  CoachThresholds thresholds, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  final today = data.todayEpoch;
  String key(String ruleId) => '${ruleId}_$today';
  String fa(int n) => strings.digits(n.toString());

  bool checkedInLastDays(Set<int> days, int n) {
    for (var i = 0; i < n; i++) {
      if (days.contains(today - i)) return true;
    }
    return false;
  }

  int checkInsLastDays(Set<int> days, int n) {
    var count = 0;
    for (var i = 0; i < n; i++) {
      if (days.contains(today - i)) count++;
    }
    return count;
  }

  final fitnessHabits = data.habits
      .where((h) => _matches(h.title, _fitnessKeywords))
      .toList();
  final calmHabits = data.habits
      .where((h) => _matches(h.title, _calmKeywords))
      .toList();
  final musicHabits = data.habits
      .where((h) => _matches(h.title, _musicKeywords))
      .toList();
  final languagePaths = data.paths
      .where((p) => _matches(p.title, _languageKeywords))
      .toList();
  final technicalPaths = data.paths
      .where((p) => _matches(p.title, _technicalKeywords))
      .toList();
  final musicPaths = data.paths
      .where((p) => _matches(p.title, _musicKeywords))
      .toList();

  final overdueDays = consecutiveOverdueDays(data.allTasks, data.now);

  // ---------- Time ----------
  final timeSuggestions = <CoachSuggestion>[];
  final undated = data.allTasks
      .where((t) => !t.completed && t.dueDayEpoch == null)
      .toList();
  if (undated.length > 5) {
    final oldest = undated
        .map((t) => t.createdDayEpoch ?? today)
        .reduce((a, b) => a < b ? a : b);
    timeSuggestions.add(
      CoachSuggestion(
        key: key('spec_time_undated'),
        ruleId: 'spec_time_undated',
        title: strings.lcSpecUndatedTitle(fa(undated.length)),
        body: strings.lcSpecUndatedBody,
        evidence: strings.lcSpecUndatedEvidence(
          fa(undated.length),
          fa(today - oldest),
        ),
        action: CoachAction.openTasks,
      ),
    );
  }
  final capacity = dailyCapacityMinutes(
    wakeTime: data.wakeTime,
    sleepTime: data.sleepTime,
    thresholds: thresholds,
  );
  final todayLoad = estimatedLoadMinutes(
    data.allTasks.where((t) => !t.completed && t.dueDayEpoch == today).toList(),
    thresholds,
  );
  if (capacity > 0 && todayLoad > (capacity * 0.8).round()) {
    timeSuggestions.add(
      CoachSuggestion(
        key: key('spec_time_load'),
        ruleId: 'spec_time_load',
        title: strings.lcSpecLoadTitle,
        body: strings.lcSpecLoadBody,
        evidence: strings.lcRuleOverloadEvidence(
          formatMinutesFa(todayLoad, strings),
          formatMinutesFa(capacity, strings),
        ),
        action: CoachAction.openTasks,
      ),
    );
  }

  // ---------- Learning ----------
  final learningSuggestions = <CoachSuggestion>[];
  final stalledPaths = data.paths
      .where(
        (p) =>
            p.remainingSteps > 0 &&
            (p.lastActivityDay == null ||
                today - p.lastActivityDay! >= thresholds.habitRiskDays),
      )
      .toList();
  for (final p in stalledPaths.take(2)) {
    final quietDays = p.lastActivityDay == null
        ? null
        : today - p.lastActivityDay!;
    learningSuggestions.add(
      CoachSuggestion(
        key: key('spec_learning_stalled_${p.id}'),
        ruleId: 'spec_learning_stalled',
        title: strings.lcSpecPathStalledTitle(p.title),
        body: strings.lcSpecLearningStalledBody,
        evidence: quietDays == null
            ? strings.lcSpecNoActivityPathSteps(fa(p.remainingSteps))
            : strings.lcSpecQuietSteps(fa(quietDays), fa(p.remainingSteps)),
        action: CoachAction.openLearning,
      ),
    );
  }
  final reviewsDue = data.paths.fold<int>(0, (sum, p) => sum + p.reviewsDue);
  if (reviewsDue >= 3) {
    learningSuggestions.add(
      CoachSuggestion(
        key: key('spec_learning_reviews'),
        ruleId: 'spec_learning_reviews',
        title: strings.lcSpecReviewsTitle(fa(reviewsDue)),
        body: strings.lcSpecReviewsBody,
        evidence: strings.lcSpecReviewsEvidence(fa(reviewsDue)),
        action: CoachAction.openLearning,
      ),
    );
  }

  // ---------- Fitness ----------
  final fitnessSuggestions = <CoachSuggestion>[];
  for (final h in fitnessHabits) {
    if (checkInsLastDays(h.checkedDays, 7) == 0) {
      fitnessSuggestions.add(
        CoachSuggestion(
          key: key('spec_fitness_gap_${h.title.hashCode.abs()}'),
          ruleId: 'spec_fitness_gap',
          title: strings.lcSpecHabitWeekTitle(h.title),
          body: strings.lcSpecFitnessBody,
          evidence: strings.lcSpecWeekGapEvidence(fa(h.streak)),
          action: CoachAction.openHabits,
        ),
      );
    }
  }

  // ---------- Calm ----------
  final calmSuggestions = <CoachSuggestion>[];
  final calmCheckedRecently = calmHabits.any(
    (h) => checkedInLastDays(h.checkedDays, thresholds.habitRiskDays),
  );
  if (overdueDays >= thresholds.overdueDays && !calmCheckedRecently) {
    calmSuggestions.add(
      CoachSuggestion(
        key: key('spec_calm_overload'),
        ruleId: 'spec_calm_overload',
        title: strings.lcSpecCalmOverloadTitle,
        body: strings.lcSpecCalmOverloadBody,
        evidence: strings.lcSpecCalmOverloadEvidence(
          fa(overdueDays),
          fa(thresholds.habitRiskDays),
        ),
        action: CoachAction.none,
      ),
    );
  }
  if (calmHabits.isEmpty && overdueDays >= 1) {
    calmSuggestions.add(
      CoachSuggestion(
        key: key('spec_calm_none'),
        ruleId: 'spec_calm_none',
        title: strings.lcSpecCalmNoneTitle,
        body: strings.lcSpecCalmNoneBody,
        evidence: strings.lcSpecCalmNoneEvidence(fa(overdueDays)),
        action: CoachAction.openHabits,
      ),
    );
  }

  // ---------- Business ----------
  final businessSuggestions = <CoachSuggestion>[];
  for (final project in data.projects) {
    final openCount = project.openTasks.length;
    if (openCount >= 2 && project.oldestOpenDay != null) {
      final age = today - project.oldestOpenDay!;
      if (age > 7) {
        businessSuggestions.add(
          CoachSuggestion(
            key: key('spec_business_stalled_${project.id}'),
            ruleId: 'spec_business_stalled',
            title: strings.lcSpecProjectStalledTitle(project.name),
            body: strings.lcSpecProjectStalledBody,
            evidence: strings.lcSpecProjectStalledEvidence(
              project.name,
              fa(openCount),
              fa(age),
            ),
            action: CoachAction.openTasks,
          ),
        );
      }
    }
    if (project.overdueTasks.length >= 2) {
      businessSuggestions.add(
        CoachSuggestion(
          key: key('spec_business_overdue_${project.id}'),
          ruleId: 'spec_business_overdue',
          title: strings.lcSpecProjectOverdueTitle(project.name),
          body: strings.lcSpecProjectOverdueBody,
          evidence: strings.lcSpecProjectOverdueEvidence(
            fa(project.overdueTasks.length),
            project.name,
          ),
          action: CoachAction.openOverdueTasks,
        ),
      );
    }
  }

  // ---------- Technical ----------
  final technicalSuggestions = <CoachSuggestion>[];
  for (final p in technicalPaths) {
    final quietDays = p.lastActivityDay == null
        ? null
        : today - p.lastActivityDay!;
    if (p.remainingSteps > 0 && (quietDays == null || quietDays >= 7)) {
      technicalSuggestions.add(
        CoachSuggestion(
          key: key('spec_technical_stalled_${p.id}'),
          ruleId: 'spec_technical_stalled',
          title: strings.lcSpecTechStalledTitle(p.title),
          body: strings.lcSpecTechStalledBody,
          evidence: quietDays == null
              ? strings.lcSpecNoActivitySteps(fa(p.remainingSteps))
              : strings.lcSpecQuietSteps(fa(quietDays), fa(p.remainingSteps)),
          action: CoachAction.openLearning,
        ),
      );
    }
    if (p.reviewsDue >= 1) {
      technicalSuggestions.add(
        CoachSuggestion(
          key: key('spec_technical_reviews_${p.id}'),
          ruleId: 'spec_technical_reviews',
          title: strings.lcSpecPathReviewsTitle(p.title),
          body: strings.lcSpecTechReviewsBody,
          evidence: strings.lcSpecReviewsReady(fa(p.reviewsDue)),
          action: CoachAction.openLearning,
        ),
      );
    }
  }

  // ---------- Language ----------
  final languageSuggestions = <CoachSuggestion>[];
  for (final p in languagePaths) {
    final quietDays = p.lastActivityDay == null
        ? null
        : today - p.lastActivityDay!;
    if (quietDays == null || quietDays >= thresholds.habitRiskDays) {
      languageSuggestions.add(
        CoachSuggestion(
          key: key('spec_language_gap_${p.id}'),
          ruleId: 'spec_language_gap',
          title: strings.lcSpecLangGapTitle(p.title),
          body: strings.lcSpecLangGapBody,
          evidence: quietDays == null
              ? strings.lcSpecLangEvidenceNone
              : strings.lcSpecLangEvidenceQuiet(fa(quietDays)),
          action: CoachAction.openLearning,
        ),
      );
    }
    if (p.reviewsDue >= 1) {
      languageSuggestions.add(
        CoachSuggestion(
          key: key('spec_language_reviews_${p.id}'),
          ruleId: 'spec_language_reviews',
          title: strings.lcSpecPathReviewsTitle(p.title),
          body: strings.lcSpecLangReviewsBody,
          evidence: strings.lcSpecReviewsReady(fa(p.reviewsDue)),
          action: CoachAction.openLearning,
        ),
      );
    }
  }

  // ---------- Music ----------
  final musicSuggestions = <CoachSuggestion>[];
  for (final h in musicHabits) {
    if (checkInsLastDays(h.checkedDays, 7) == 0) {
      musicSuggestions.add(
        CoachSuggestion(
          key: key('spec_music_gap_${h.title.hashCode.abs()}'),
          ruleId: 'spec_music_gap',
          title: strings.lcSpecHabitWeekTitle(h.title),
          body: strings.lcSpecMusicBody,
          evidence: strings.lcSpecWeekGapEvidence(fa(h.streak)),
          action: CoachAction.openHabits,
        ),
      );
    }
  }
  for (final p in musicPaths) {
    final quietDays = p.lastActivityDay == null
        ? null
        : today - p.lastActivityDay!;
    if (p.remainingSteps > 0 && (quietDays == null || quietDays >= 7)) {
      musicSuggestions.add(
        CoachSuggestion(
          key: key('spec_music_stalled_${p.id}'),
          ruleId: 'spec_music_stalled',
          title: strings.lcSpecMusicStalledTitle(p.title),
          body: strings.lcSpecMusicStalledBody,
          evidence: quietDays == null
              ? strings.lcSpecNoActivitySteps(fa(p.remainingSteps))
              : strings.lcSpecQuietSteps(fa(quietDays), fa(p.remainingSteps)),
          action: CoachAction.openLearning,
        ),
      );
    }
  }

  final byId = <String, List<CoachSuggestion>>{
    'time': timeSuggestions,
    'learning': learningSuggestions,
    'fitness': fitnessSuggestions,
    'calm': calmSuggestions,
    'business': businessSuggestions,
    'technical': technicalSuggestions,
    'language': languageSuggestions,
    'music': musicSuggestions,
  };
  final hasData = <String, bool>{
    'time': data.allTasks.isNotEmpty,
    'learning': data.paths.isNotEmpty,
    'fitness': fitnessHabits.isNotEmpty,
    'calm': data.allTasks.isNotEmpty || calmHabits.isNotEmpty,
    'business': data.projects.isNotEmpty,
    'technical': technicalPaths.isNotEmpty,
    'language': languagePaths.isNotEmpty,
    'music': musicHabits.isNotEmpty || musicPaths.isNotEmpty,
  };
  return specialistCoaches
      .map(
        (c) => SpecialistCoachResult(
          coach: c,
          suggestions: byId[c.id] ?? const [],
          hasData: hasData[c.id] ?? false,
        ),
      )
      .toList();
}
