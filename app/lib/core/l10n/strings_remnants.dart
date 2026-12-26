import 'app_locale.dart';

/// Remnants sweep (Task H): user-facing copy that lived hard-coded
/// in models, logic, repositories, design-system defaults and
/// backup/encryption errors. Display copy only — stored values
/// (money categories, quit triggers, fitness labels, challenge /
/// achievement reference text, seeded titles already in the DB)
/// never change; where a model field is only a Persian reference
/// key, the UI resolves it through the lookup that already exists
/// in app_locale (trackTitle, badgeTitle, programTitle,
/// triggerLabel, milestoneLabel, gardenLevelName, categoryLabel)
/// or through the grouped helpers below.
///
/// Error/validation sites throw or return the stable `rm…` key
/// itself (same pattern as the Google account controller messages
/// resolved by [AppStrings.text]); display sites resolve it with
/// [RemnantsStrings.rmText], which also passes app_locale keys and
/// already-displayable text through unchanged. Templates carry
/// `{name}`-style placeholders filled by the caller.
extension RemnantsStrings on AppStrings {
  /// Resolves an `rm…` message key, an app_locale key, or passes
  /// already-displayable text through unchanged.
  String rmText(String key) =>
      _t.containsKey(key) ? _rm(language, key) : text(key);

  String get rmInProgress => _rm(language, 'rmInProgress');
  String get rmQuickAddLabel => _rm(language, 'rmQuickAddLabel');
  String get rmMyAccount => _rm(language, 'rmMyAccount');
  String get rmChart => _rm(language, 'rmChart');
  String get rmDone => _rm(language, 'rmDone');
  String get rmNotDone => _rm(language, 'rmNotDone');
  String get rmMoodSun => _rm(language, 'rmMoodSun');
  String get rmMoodLeaf => _rm(language, 'rmMoodLeaf');
  String get rmMoodCloud => _rm(language, 'rmMoodCloud');
  String get rmMoodRain => _rm(language, 'rmMoodRain');
  String get rmMoodStorm => _rm(language, 'rmMoodStorm');
  String get rmMoodSemantic => _rm(language, 'rmMoodSemantic');
  String get rmPlantThirsty => _rm(language, 'rmPlantThirsty');
  String get rmCountOf => _rm(language, 'rmCountOf');
  String get rmListJoiner => _rm(language, 'rmListJoiner');
  String get rmDomainTime => _rm(language, 'rmDomainTime');
  String get rmDomainHabit => _rm(language, 'rmDomainHabit');
  String get rmDomainNutrition => _rm(language, 'rmDomainNutrition');
  String get rmDomainWater => _rm(language, 'rmDomainWater');
  String get rmDomainFitness => _rm(language, 'rmDomainFitness');
  String get rmDomainSleep => _rm(language, 'rmDomainSleep');
  String get rmDomainStress => _rm(language, 'rmDomainStress');
  String get rmDomainCalm => _rm(language, 'rmDomainCalm');
  String get rmDomainLearning => _rm(language, 'rmDomainLearning');
  String get rmDomainGrowth => _rm(language, 'rmDomainGrowth');
  String get rmDomainQuit => _rm(language, 'rmDomainQuit');
  String get rmDomainBusiness => _rm(language, 'rmDomainBusiness');
  String get rmDomainTechnical => _rm(language, 'rmDomainTechnical');
  String get rmDomainLanguage => _rm(language, 'rmDomainLanguage');
  String get rmDomainMusic => _rm(language, 'rmDomainMusic');
  String get rmHorizonDaily => _rm(language, 'rmHorizonDaily');
  String get rmHorizonWeekly => _rm(language, 'rmHorizonWeekly');
  String get rmHorizonMonthly => _rm(language, 'rmHorizonMonthly');
  String get rmHorizonQuarterly => _rm(language, 'rmHorizonQuarterly');
  String get rmHorizonYearly => _rm(language, 'rmHorizonYearly');
  String get rmMilestoneTitleEmpty => _rm(language, 'rmMilestoneTitleEmpty');
  String get rmMilestoneTargetPositive =>
      _rm(language, 'rmMilestoneTargetPositive');
  String get rmMilestoneChunksMin => _rm(language, 'rmMilestoneChunksMin');
  String get rmMilestonePart => _rm(language, 'rmMilestonePart');
  String get rmRescheduleBoot => _rm(language, 'rmRescheduleBoot');
  String get rmRescheduleTimeChanged =>
      _rm(language, 'rmRescheduleTimeChanged');
  String get rmRescheduleTimezoneChanged =>
      _rm(language, 'rmRescheduleTimezoneChanged');
  String get rmRescheduleAppUpdated => _rm(language, 'rmRescheduleAppUpdated');
  String get rmRescheduleAppLaunch => _rm(language, 'rmRescheduleAppLaunch');
  String get rmRescheduleUnknown => _rm(language, 'rmRescheduleUnknown');
  String get rmChannelRemindersName => _rm(language, 'rmChannelRemindersName');
  String get rmChannelRemindersDesc => _rm(language, 'rmChannelRemindersDesc');
  String get rmChannelFocusRingingName =>
      _rm(language, 'rmChannelFocusRingingName');
  String get rmChannelFocusRingingDesc =>
      _rm(language, 'rmChannelFocusRingingDesc');
  String get rmChannelFocusChimeName =>
      _rm(language, 'rmChannelFocusChimeName');
  String get rmChannelFocusChimeDesc =>
      _rm(language, 'rmChannelFocusChimeDesc');
  String get rmReplReadingTitle => _rm(language, 'rmReplReadingTitle');
  String get rmReplReadingBlurb => _rm(language, 'rmReplReadingBlurb');
  String get rmReplMeditationTitle => _rm(language, 'rmReplMeditationTitle');
  String get rmReplMeditationBlurb => _rm(language, 'rmReplMeditationBlurb');
  String get rmReplExerciseTitle => _rm(language, 'rmReplExerciseTitle');
  String get rmReplExerciseBlurb => _rm(language, 'rmReplExerciseBlurb');
  String get rmReplWalkingTitle => _rm(language, 'rmReplWalkingTitle');
  String get rmReplWalkingBlurb => _rm(language, 'rmReplWalkingBlurb');
  String get rmReplJournalingTitle => _rm(language, 'rmReplJournalingTitle');
  String get rmReplJournalingBlurb => _rm(language, 'rmReplJournalingBlurb');
  String get rmReplJapaneseTitle => _rm(language, 'rmReplJapaneseTitle');
  String get rmReplJapaneseBlurb => _rm(language, 'rmReplJapaneseBlurb');
  String get rmReplColdShowerTitle => _rm(language, 'rmReplColdShowerTitle');
  String get rmReplColdShowerBlurb => _rm(language, 'rmReplColdShowerBlurb');
  String get rmReplSleepTitle => _rm(language, 'rmReplSleepTitle');
  String get rmReplSleepBlurb => _rm(language, 'rmReplSleepBlurb');
  String get rmReplWaterTitle => _rm(language, 'rmReplWaterTitle');
  String get rmReplWaterBlurb => _rm(language, 'rmReplWaterBlurb');
  String get rmReplStretchingTitle => _rm(language, 'rmReplStretchingTitle');
  String get rmReplStretchingBlurb => _rm(language, 'rmReplStretchingBlurb');
  String get rmReplCookingTitle => _rm(language, 'rmReplCookingTitle');
  String get rmReplCookingBlurb => _rm(language, 'rmReplCookingBlurb');
  String get rmReplCallFriendTitle => _rm(language, 'rmReplCallFriendTitle');
  String get rmReplCallFriendBlurb => _rm(language, 'rmReplCallFriendBlurb');
  String get rmReplacementTitleEmpty =>
      _rm(language, 'rmReplacementTitleEmpty');
  String get rmBackupChoosePassword => _rm(language, 'rmBackupChoosePassword');
  String get rmBackupEnterPassword => _rm(language, 'rmBackupEnterPassword');
  String get rmBackupWrongPasswordOrCorrupt =>
      _rm(language, 'rmBackupWrongPasswordOrCorrupt');
  String get rmBackupCorrupt => _rm(language, 'rmBackupCorrupt');
  String get rmBackupNotOurs => _rm(language, 'rmBackupNotOurs');
  String get rmBackupNewerVersion => _rm(language, 'rmBackupNewerVersion');
  String get rmBackupTooOld => _rm(language, 'rmBackupTooOld');
  String get rmBackupSnapshotFailed => _rm(language, 'rmBackupSnapshotFailed');
  String get rmBackupNewerPartial => _rm(language, 'rmBackupNewerPartial');
  String get rmBackupCorruptUntouched =>
      _rm(language, 'rmBackupCorruptUntouched');
  String get rmBackupTableTasks => _rm(language, 'rmBackupTableTasks');
  String get rmBackupTableHabits => _rm(language, 'rmBackupTableHabits');
  String get rmBackupTableGoals => _rm(language, 'rmBackupTableGoals');
  String get rmBackupTableProjects => _rm(language, 'rmBackupTableProjects');
  String get rmBackupTableLearningPaths =>
      _rm(language, 'rmBackupTableLearningPaths');
  String get rmBackupTableQuitHabits =>
      _rm(language, 'rmBackupTableQuitHabits');
  String get rmBackupTableFoodLogs => _rm(language, 'rmBackupTableFoodLogs');
  String get rmBackupTableWeightLogs =>
      _rm(language, 'rmBackupTableWeightLogs');
  String get rmBackupTableWaterLogs => _rm(language, 'rmBackupTableWaterLogs');
  String get rmBackupTableWorkoutSessions =>
      _rm(language, 'rmBackupTableWorkoutSessions');
  String get rmBackupTableFocusSessions =>
      _rm(language, 'rmBackupTableFocusSessions');
  String get rmBackupTableCoachSessions =>
      _rm(language, 'rmBackupTableCoachSessions');
  String get rmBackupTableDailyPlans =>
      _rm(language, 'rmBackupTableDailyPlans');
  String get rmBackupTableWeeklyPlans =>
      _rm(language, 'rmBackupTableWeeklyPlans');
  String get rmBackupTableMoneyTransactions =>
      _rm(language, 'rmBackupTableMoneyTransactions');
  String get rmBackupTableLifeNotes => _rm(language, 'rmBackupTableLifeNotes');
  String get rmBackupTableOther => _rm(language, 'rmBackupTableOther');
  String get rmDbUnlockFailed => _rm(language, 'rmDbUnlockFailed');
  String get rmDbSecureUnavailable => _rm(language, 'rmDbSecureUnavailable');
  String get rmDbMigrationFailed => _rm(language, 'rmDbMigrationFailed');
  String get rmStageCelebration => _rm(language, 'rmStageCelebration');
  String get rmQuitTitleEmpty => _rm(language, 'rmQuitTitleEmpty');
  String get rmQuitDailyCostPositive =>
      _rm(language, 'rmQuitDailyCostPositive');
  String get rmQuitMinutesRange => _rm(language, 'rmQuitMinutesRange');
  String get rmPinFourDigits => _rm(language, 'rmPinFourDigits');
  String get rmQuitEventKindInvalid => _rm(language, 'rmQuitEventKindInvalid');
  String get rmQuitTriggerInvalid => _rm(language, 'rmQuitTriggerInvalid');
  String get rmMoodRange => _rm(language, 'rmMoodRange');
  String get rmRewardTitleEmpty => _rm(language, 'rmRewardTitleEmpty');
  String get rmRewardCostPositive => _rm(language, 'rmRewardCostPositive');
  String get rmUsageNegative => _rm(language, 'rmUsageNegative');
  String get rmHabitNameEmpty => _rm(language, 'rmHabitNameEmpty');
  String get rmProjectNameEmpty => _rm(language, 'rmProjectNameEmpty');
  String get rmFiberRange => _rm(language, 'rmFiberRange');
  String get rmFoodCategoryInvalid => _rm(language, 'rmFoodCategoryInvalid');
  String get rmMealInvalid => _rm(language, 'rmMealInvalid');
  String get rmFoodNotFound => _rm(language, 'rmFoodNotFound');
  String get rmCalorieGoalPositive => _rm(language, 'rmCalorieGoalPositive');
  String get rmWaterGoalPositive => _rm(language, 'rmWaterGoalPositive');
  String get rmQuitNotFound => _rm(language, 'rmQuitNotFound');
  String get rmReplacementNotSpecified =>
      _rm(language, 'rmReplacementNotSpecified');
  String get rmReplacementNotFound => _rm(language, 'rmReplacementNotFound');
  String get rmReplacementUnknown => _rm(language, 'rmReplacementUnknown');
  String get rmDiscreetHabitName => _rm(language, 'rmDiscreetHabitName');
  String get rmQuitTemplatePorn => _rm(language, 'rmQuitTemplatePorn');
  String get rmQuitTemplateMasturbation =>
      _rm(language, 'rmQuitTemplateMasturbation');
  String get rmQuitTemplatePhoneSocial =>
      _rm(language, 'rmQuitTemplatePhoneSocial');
  String get rmColorBlue => _rm(language, 'rmColorBlue');
  String get rmColorGreen => _rm(language, 'rmColorGreen');
  String get rmColorTeal => _rm(language, 'rmColorTeal');
  String get rmColorAmber => _rm(language, 'rmColorAmber');
  String get rmColorRose => _rm(language, 'rmColorRose');
  String get rmColorRed => _rm(language, 'rmColorRed');

  /// GardenMood enum name -> localized mood label.
  String rmMoodLabel(String name) => switch (name) {
    'sun' => rmMoodSun,
    'leaf' => rmMoodLeaf,
    'cloud' => rmMoodCloud,
    'rain' => rmMoodRain,
    'storm' => rmMoodStorm,
    _ => name,
  };

  /// CoachDomain enum name -> localized domain label.
  String rmCoachDomainLabel(String name) => switch (name) {
    'time' => rmDomainTime,
    'habit' => rmDomainHabit,
    'nutrition' => rmDomainNutrition,
    'water' => rmDomainWater,
    'fitness' => rmDomainFitness,
    'sleep' => rmDomainSleep,
    'stress' => rmDomainStress,
    'calm' => rmDomainCalm,
    'learning' => rmDomainLearning,
    'growth' => rmDomainGrowth,
    'quit' => rmDomainQuit,
    'business' => rmDomainBusiness,
    'technical' => rmDomainTechnical,
    'language' => rmDomainLanguage,
    'music' => rmDomainMusic,
    _ => name,
  };

  /// GoalHorizon enum name -> localized horizon label.
  String rmGoalHorizonLabel(String name) => switch (name) {
    'daily' => rmHorizonDaily,
    'weekly' => rmHorizonWeekly,
    'monthly' => rmHorizonMonthly,
    'quarterly' => rmHorizonQuarterly,
    'yearly' => rmHorizonYearly,
    _ => name,
  };

  /// AlarmRescheduleReason enum name -> localized reason label.
  String rmRescheduleReasonLabel(String name) => switch (name) {
    'boot' => rmRescheduleBoot,
    'timeChanged' => rmRescheduleTimeChanged,
    'timezoneChanged' => rmRescheduleTimezoneChanged,
    'appUpdated' => rmRescheduleAppUpdated,
    'appLaunch' => rmRescheduleAppLaunch,
    _ => rmRescheduleUnknown,
  };

  /// Replacement preset key -> localized picker title.
  String rmReplacementTitle(String key) => switch (key) {
    'reading' => rmReplReadingTitle,
    'meditation' => rmReplMeditationTitle,
    'exercise' => rmReplExerciseTitle,
    'walking' => rmReplWalkingTitle,
    'journaling' => rmReplJournalingTitle,
    'japanese' => rmReplJapaneseTitle,
    'cold-shower' => rmReplColdShowerTitle,
    'sleep' => rmReplSleepTitle,
    'water' => rmReplWaterTitle,
    'stretching' => rmReplStretchingTitle,
    'cooking' => rmReplCookingTitle,
    'call-friend' => rmReplCallFriendTitle,
    _ => key,
  };

  /// Replacement preset key -> localized picker blurb.
  String rmReplacementBlurb(String key) => switch (key) {
    'reading' => rmReplReadingBlurb,
    'meditation' => rmReplMeditationBlurb,
    'exercise' => rmReplExerciseBlurb,
    'walking' => rmReplWalkingBlurb,
    'journaling' => rmReplJournalingBlurb,
    'japanese' => rmReplJapaneseBlurb,
    'cold-shower' => rmReplColdShowerBlurb,
    'sleep' => rmReplSleepBlurb,
    'water' => rmReplWaterBlurb,
    'stretching' => rmReplStretchingBlurb,
    'cooking' => rmReplCookingBlurb,
    'call-friend' => rmReplCallFriendBlurb,
    _ => key,
  };

  /// Backup table name -> localized preview label.
  String rmBackupTableLabel(String table) => switch (table) {
    'tasks' => rmBackupTableTasks,
    'habits' => rmBackupTableHabits,
    'goals' => rmBackupTableGoals,
    'projects' => rmBackupTableProjects,
    'learning_paths' => rmBackupTableLearningPaths,
    'quit_habits' => rmBackupTableQuitHabits,
    'food_logs' => rmBackupTableFoodLogs,
    'weight_logs' => rmBackupTableWeightLogs,
    'water_logs' => rmBackupTableWaterLogs,
    'workout_sessions' => rmBackupTableWorkoutSessions,
    'focus_sessions' => rmBackupTableFocusSessions,
    'coach_sessions' => rmBackupTableCoachSessions,
    'daily_plans' => rmBackupTableDailyPlans,
    'weekly_plans' => rmBackupTableWeeklyPlans,
    'money_transactions' => rmBackupTableMoneyTransactions,
    'life_notes' => rmBackupTableLifeNotes,
    _ => rmBackupTableOther,
  };

  /// Project palette index -> localized colour name.
  String rmProjectColor(int index) => switch (index) {
    0 => rmColorBlue,
    1 => rmColorGreen,
    2 => rmColorTeal,
    3 => rmColorAmber,
    4 => rmColorRose,
    _ => rmColorRed,
  };
}

String _rm(AppLanguage l, String k) =>
    _t[k]?[l] ?? _t[k]?[AppLanguage.en] ?? k;

const _t = <String, Map<AppLanguage, String>>{
  'rmInProgress': {AppLanguage.fa: 'در حال انجام…', AppLanguage.en: 'Working…', AppLanguage.ar: 'جارٍ العمل…', AppLanguage.es: 'Trabajando…', AppLanguage.de: 'Wird ausgeführt…', AppLanguage.fr: 'En cours…'},
  'rmQuickAddLabel': {AppLanguage.fa: 'افزودن سریع', AppLanguage.en: 'Quick add', AppLanguage.ar: 'إضافة سريعة', AppLanguage.es: 'Añadir rápido', AppLanguage.de: 'Schnell hinzufügen', AppLanguage.fr: 'Ajout rapide'},
  'rmMyAccount': {AppLanguage.fa: 'حساب من', AppLanguage.en: 'My account', AppLanguage.ar: 'حسابي', AppLanguage.es: 'Mi cuenta', AppLanguage.de: 'Mein Konto', AppLanguage.fr: 'Mon compte'},
  'rmChart': {AppLanguage.fa: 'نمودار', AppLanguage.en: 'Chart', AppLanguage.ar: 'الرسم البياني', AppLanguage.es: 'Gráfico', AppLanguage.de: 'Diagramm', AppLanguage.fr: 'Graphique'},
  'rmDone': {AppLanguage.fa: 'انجام شده', AppLanguage.en: 'done', AppLanguage.ar: 'منجز', AppLanguage.es: 'hecho', AppLanguage.de: 'erledigt', AppLanguage.fr: 'fait'},
  'rmNotDone': {AppLanguage.fa: 'انجام نشده', AppLanguage.en: 'not done', AppLanguage.ar: 'غير منجز', AppLanguage.es: 'sin hacer', AppLanguage.de: 'nicht erledigt', AppLanguage.fr: 'non fait'},
  'rmMoodSun': {AppLanguage.fa: 'آفتابی', AppLanguage.en: 'Sunny', AppLanguage.ar: 'مشمس', AppLanguage.es: 'Soleado', AppLanguage.de: 'Sonnig', AppLanguage.fr: 'Ensoleillé'},
  'rmMoodLeaf': {AppLanguage.fa: 'آرام', AppLanguage.en: 'Calm', AppLanguage.ar: 'هادئ', AppLanguage.es: 'Tranquilo', AppLanguage.de: 'Ruhig', AppLanguage.fr: 'Calme'},
  'rmMoodCloud': {AppLanguage.fa: 'ابری', AppLanguage.en: 'Cloudy', AppLanguage.ar: 'غائم', AppLanguage.es: 'Nublado', AppLanguage.de: 'Bewölkt', AppLanguage.fr: 'Nuageux'},
  'rmMoodRain': {AppLanguage.fa: 'بارانی', AppLanguage.en: 'Rainy', AppLanguage.ar: 'ممطر', AppLanguage.es: 'Lluvioso', AppLanguage.de: 'Regnerisch', AppLanguage.fr: 'Pluvieux'},
  'rmMoodStorm': {AppLanguage.fa: 'طوفانی', AppLanguage.en: 'Stormy', AppLanguage.ar: 'عاصف', AppLanguage.es: 'Tormentoso', AppLanguage.de: 'Stürmisch', AppLanguage.fr: 'Orageux'},
  'rmMoodSemantic': {AppLanguage.fa: 'حال {mood}', AppLanguage.en: 'Mood: {mood}', AppLanguage.ar: 'الحال: {mood}', AppLanguage.es: 'Estado: {mood}', AppLanguage.de: 'Stimmung: {mood}', AppLanguage.fr: 'Humeur : {mood}'},
  'rmPlantThirsty': {AppLanguage.fa: '{stage}، تشنه است و منتظر یک جرعه آب', AppLanguage.en: '{stage}, thirsty and waiting for a sip of water', AppLanguage.ar: '{stage}، عطشان وينتظر رشفة ماء', AppLanguage.es: '{stage}, con sed y esperando un sorbo de agua', AppLanguage.de: '{stage}, durstig und wartet auf einen Schluck Wasser', AppLanguage.fr: '{stage}, assoiffée et en attente d\'une gorgée d\'eau'},
  'rmCountOf': {AppLanguage.fa: '{done} از {total}', AppLanguage.en: '{done} of {total}', AppLanguage.ar: '{done} من {total}', AppLanguage.es: '{done} de {total}', AppLanguage.de: '{done} von {total}', AppLanguage.fr: '{done} sur {total}'},
  'rmListJoiner': {AppLanguage.fa: '، ', AppLanguage.en: ', ', AppLanguage.ar: '، ', AppLanguage.es: ', ', AppLanguage.de: ', ', AppLanguage.fr: ', '},
  'rmDomainTime': {AppLanguage.fa: 'زمان', AppLanguage.en: 'Time', AppLanguage.ar: 'الوقت', AppLanguage.es: 'Tiempo', AppLanguage.de: 'Zeit', AppLanguage.fr: 'Temps'},
  'rmDomainHabit': {AppLanguage.fa: 'عادت', AppLanguage.en: 'Habit', AppLanguage.ar: 'عادة', AppLanguage.es: 'Hábito', AppLanguage.de: 'Gewohnheit', AppLanguage.fr: 'Habitude'},
  'rmDomainNutrition': {AppLanguage.fa: 'تغذیه', AppLanguage.en: 'Nutrition', AppLanguage.ar: 'التغذية', AppLanguage.es: 'Nutrición', AppLanguage.de: 'Ernährung', AppLanguage.fr: 'Nutrition'},
  'rmDomainWater': {AppLanguage.fa: 'آب', AppLanguage.en: 'Water', AppLanguage.ar: 'الماء', AppLanguage.es: 'Agua', AppLanguage.de: 'Wasser', AppLanguage.fr: 'Eau'},
  'rmDomainFitness': {AppLanguage.fa: 'ورزش', AppLanguage.en: 'Fitness', AppLanguage.ar: 'الرياضة', AppLanguage.es: 'Ejercicio', AppLanguage.de: 'Sport', AppLanguage.fr: 'Sport'},
  'rmDomainSleep': {AppLanguage.fa: 'خواب', AppLanguage.en: 'Sleep', AppLanguage.ar: 'النوم', AppLanguage.es: 'Sueño', AppLanguage.de: 'Schlaf', AppLanguage.fr: 'Sommeil'},
  'rmDomainStress': {AppLanguage.fa: 'استرس', AppLanguage.en: 'Stress', AppLanguage.ar: 'التوتر', AppLanguage.es: 'Estrés', AppLanguage.de: 'Stress', AppLanguage.fr: 'Stress'},
  'rmDomainCalm': {AppLanguage.fa: 'آرامش', AppLanguage.en: 'Calm', AppLanguage.ar: 'الهدوء', AppLanguage.es: 'Calma', AppLanguage.de: 'Ruhe', AppLanguage.fr: 'Calme'},
  'rmDomainLearning': {AppLanguage.fa: 'یادگیری', AppLanguage.en: 'Learning', AppLanguage.ar: 'التعلم', AppLanguage.es: 'Aprendizaje', AppLanguage.de: 'Lernen', AppLanguage.fr: 'Apprentissage'},
  'rmDomainGrowth': {AppLanguage.fa: 'رشد فردی', AppLanguage.en: 'Personal growth', AppLanguage.ar: 'النمو الشخصي', AppLanguage.es: 'Crecimiento personal', AppLanguage.de: 'Persönliches Wachstum', AppLanguage.fr: 'Développement personnel'},
  'rmDomainQuit': {AppLanguage.fa: 'ترک عادت', AppLanguage.en: 'Quitting', AppLanguage.ar: 'الإقلاع', AppLanguage.es: 'Dejar un hábito', AppLanguage.de: 'Aufhören', AppLanguage.fr: 'Arrêt d\'habitude'},
  'rmDomainBusiness': {AppLanguage.fa: 'کسب‌وکار', AppLanguage.en: 'Business', AppLanguage.ar: 'الأعمال', AppLanguage.es: 'Negocios', AppLanguage.de: 'Beruf', AppLanguage.fr: 'Travail'},
  'rmDomainTechnical': {AppLanguage.fa: 'فنی', AppLanguage.en: 'Technical', AppLanguage.ar: 'تقني', AppLanguage.es: 'Técnico', AppLanguage.de: 'Technisch', AppLanguage.fr: 'Technique'},
  'rmDomainLanguage': {AppLanguage.fa: 'زبان', AppLanguage.en: 'Language', AppLanguage.ar: 'اللغة', AppLanguage.es: 'Idioma', AppLanguage.de: 'Sprache', AppLanguage.fr: 'Langue'},
  'rmDomainMusic': {AppLanguage.fa: 'موسیقی', AppLanguage.en: 'Music', AppLanguage.ar: 'الموسيقى', AppLanguage.es: 'Música', AppLanguage.de: 'Musik', AppLanguage.fr: 'Musique'},
  'rmHorizonDaily': {AppLanguage.fa: 'روزانه', AppLanguage.en: 'Daily', AppLanguage.ar: 'يومي', AppLanguage.es: 'Diario', AppLanguage.de: 'Täglich', AppLanguage.fr: 'Quotidien'},
  'rmHorizonWeekly': {AppLanguage.fa: 'هفتگی', AppLanguage.en: 'Weekly', AppLanguage.ar: 'أسبوعي', AppLanguage.es: 'Semanal', AppLanguage.de: 'Wöchentlich', AppLanguage.fr: 'Hebdomadaire'},
  'rmHorizonMonthly': {AppLanguage.fa: 'ماهانه', AppLanguage.en: 'Monthly', AppLanguage.ar: 'شهري', AppLanguage.es: 'Mensual', AppLanguage.de: 'Monatlich', AppLanguage.fr: 'Mensuel'},
  'rmHorizonQuarterly': {AppLanguage.fa: 'فصلی', AppLanguage.en: 'Quarterly', AppLanguage.ar: 'ربع سنوي', AppLanguage.es: 'Trimestral', AppLanguage.de: 'Vierteljährlich', AppLanguage.fr: 'Trimestriel'},
  'rmHorizonYearly': {AppLanguage.fa: 'سالانه', AppLanguage.en: 'Yearly', AppLanguage.ar: 'سنوي', AppLanguage.es: 'Anual', AppLanguage.de: 'Jährlich', AppLanguage.fr: 'Annuel'},
  'rmMilestoneTitleEmpty': {AppLanguage.fa: 'عنوان مایل‌استون نمی‌تواند خالی باشد.', AppLanguage.en: 'The milestone title cannot be empty.', AppLanguage.ar: 'لا يمكن أن يكون عنوان المعلم فارغًا.', AppLanguage.es: 'El título del hito no puede estar vacío.', AppLanguage.de: 'Der Meilenstein-Titel darf nicht leer sein.', AppLanguage.fr: 'Le titre du jalon ne peut pas être vide.'},
  'rmMilestoneTargetPositive': {AppLanguage.fa: 'مقدار هدف مایل‌استون باید بیشتر از صفر باشد.', AppLanguage.en: 'The milestone target must be greater than zero.', AppLanguage.ar: 'يجب أن تكون قيمة هدف المعلم أكبر من صفر.', AppLanguage.es: 'El objetivo del hito debe ser mayor que cero.', AppLanguage.de: 'Der Meilenstein-Zielwert muss größer als null sein.', AppLanguage.fr: 'La cible du jalon doit être supérieure à zéro.'},
  'rmMilestoneChunksMin': {AppLanguage.fa: 'تعداد بخش‌ها باید حداقل ۱ باشد.', AppLanguage.en: 'The number of parts must be at least 1.', AppLanguage.ar: 'يجب أن يكون عدد الأجزاء ١ على الأقل.', AppLanguage.es: 'El número de partes debe ser al menos 1.', AppLanguage.de: 'Die Anzahl der Teile muss mindestens 1 sein.', AppLanguage.fr: 'Le nombre de parties doit être au moins 1.'},
  'rmMilestonePart': {AppLanguage.fa: '{title} — بخش {i} از {n}', AppLanguage.en: '{title} — part {i} of {n}', AppLanguage.ar: '{title} — الجزء {i} من {n}', AppLanguage.es: '{title} — parte {i} de {n}', AppLanguage.de: '{title} — Teil {i} von {n}', AppLanguage.fr: '{title} — partie {i} sur {n}'},
  'rmRescheduleBoot': {AppLanguage.fa: 'بعد از روشن شدن گوشی', AppLanguage.en: 'After the phone restarted', AppLanguage.ar: 'بعد إعادة تشغيل الهاتف', AppLanguage.es: 'Tras reiniciar el teléfono', AppLanguage.de: 'Nach dem Neustart des Handys', AppLanguage.fr: 'Après le redémarrage du téléphone'},
  'rmRescheduleTimeChanged': {AppLanguage.fa: 'بعد از تغییر ساعت گوشی', AppLanguage.en: 'After the phone clock changed', AppLanguage.ar: 'بعد تغيير ساعة الهاتف', AppLanguage.es: 'Tras cambiar la hora del teléfono', AppLanguage.de: 'Nach Änderung der Handy-Uhrzeit', AppLanguage.fr: 'Après le changement d\'heure du téléphone'},
  'rmRescheduleTimezoneChanged': {AppLanguage.fa: 'بعد از تغییر منطقهٔ زمانی', AppLanguage.en: 'After the time zone changed', AppLanguage.ar: 'بعد تغيير المنطقة الزمنية', AppLanguage.es: 'Tras cambiar la zona horaria', AppLanguage.de: 'Nach Änderung der Zeitzone', AppLanguage.fr: 'Après le changement de fuseau horaire'},
  'rmRescheduleAppUpdated': {AppLanguage.fa: 'بعد از به‌روزرسانی برنامه', AppLanguage.en: 'After the app updated', AppLanguage.ar: 'بعد تحديث التطبيق', AppLanguage.es: 'Tras actualizar la app', AppLanguage.de: 'Nach dem App-Update', AppLanguage.fr: 'Après la mise à jour de l\'app'},
  'rmRescheduleAppLaunch': {AppLanguage.fa: 'هنگام باز شدن برنامه', AppLanguage.en: 'When the app opened', AppLanguage.ar: 'عند فتح التطبيق', AppLanguage.es: 'Al abrir la app', AppLanguage.de: 'Beim Öffnen der App', AppLanguage.fr: 'À l\'ouverture de l\'app'},
  'rmRescheduleUnknown': {AppLanguage.fa: 'نامشخص', AppLanguage.en: 'Unknown', AppLanguage.ar: 'غير معروف', AppLanguage.es: 'Desconocido', AppLanguage.de: 'Unbekannt', AppLanguage.fr: 'Inconnu'},
  'rmChannelRemindersName': {AppLanguage.fa: 'یادآوری‌های باغ', AppLanguage.en: 'Garden reminders', AppLanguage.ar: 'تذكيرات الحديقة', AppLanguage.es: 'Recordatorios del jardín', AppLanguage.de: 'Garten-Erinnerungen', AppLanguage.fr: 'Rappels du jardin'},
  'rmChannelRemindersDesc': {AppLanguage.fa: 'صدای آروم باغت برای کارهای امروز؛ روزی حداکثر ۲ تا و هیچ‌وقت توی ساعت خوابت', AppLanguage.en: 'Your garden\'s gentle voice for today\'s tasks; at most 2 a day and never during your sleep hours', AppLanguage.ar: 'صوت حديقتك الهادئ لمهام اليوم؛ مرتين كحد أقصى في اليوم ولا أبدًا في ساعات نومك', AppLanguage.es: 'La voz suave de tu jardín para las tareas de hoy; máximo 2 al día y nunca en tus horas de sueño', AppLanguage.de: 'Die sanfte Stimme deines Gartens für die heutigen Aufgaben; höchstens 2 am Tag und nie in deiner Schlafenszeit', AppLanguage.fr: 'La voix douce de ton jardin pour les tâches du jour ; 2 au maximum par jour et jamais pendant tes heures de sommeil'},
  'rmChannelFocusRingingName': {AppLanguage.fa: 'آلارم تمرکز (زنگ‌دار)', AppLanguage.en: 'Focus alarm (ringing)', AppLanguage.ar: 'منبه التركيز (رنين)', AppLanguage.es: 'Alarma de concentración (con timbre)', AppLanguage.de: 'Fokus-Alarm (klingelnd)', AppLanguage.fr: 'Alarme de concentration (sonnerie)'},
  'rmChannelFocusRingingDesc': {AppLanguage.fa: 'زنگ پایان جلسه پومودورو و استراحت با صدای آلارم گوشی', AppLanguage.en: 'End-of-focus and break alarm with the phone alarm sound', AppLanguage.ar: 'منبه نهاية جلسة البومودورو والاستراحة بصوت منبه الهاتف', AppLanguage.es: 'Alarma de fin de concentración y descanso con el sonido de alarma del teléfono', AppLanguage.de: 'Alarm am Ende von Fokus und Pause mit dem Handy-Alarmton', AppLanguage.fr: 'Alarme de fin de concentration et de pause avec le son d\'alarme du téléphone'},
  'rmChannelFocusChimeName': {AppLanguage.fa: 'آلارم تمرکز (زنگ آرام)', AppLanguage.en: 'Focus alarm (gentle chime)', AppLanguage.ar: 'منبه التركيز (رنين هادئ)', AppLanguage.es: 'Alarma de concentración (timbre suave)', AppLanguage.de: 'Fokus-Alarm (sanfter Ton)', AppLanguage.fr: 'Alarme de concentration (carillon doux)'},
  'rmChannelFocusChimeDesc': {AppLanguage.fa: 'زنگ پایان جلسه پومودورو و استراحت با زنگ آرام', AppLanguage.en: 'End-of-focus and break alarm with a gentle chime', AppLanguage.ar: 'منبه نهاية جلسة البومودورو والاستراحة برنين هادئ', AppLanguage.es: 'Alarma de fin de concentración y descanso con un timbre suave', AppLanguage.de: 'Alarm am Ende von Fokus und Pause mit sanftem Ton', AppLanguage.fr: 'Alarme de fin de concentration et de pause avec un carillon doux'},
  'rmReplReadingTitle': {AppLanguage.fa: 'کتاب خواندن', AppLanguage.en: 'Reading a book', AppLanguage.ar: 'قراءة كتاب', AppLanguage.es: 'Leer un libro', AppLanguage.de: 'Ein Buch lesen', AppLanguage.fr: 'Lire un livre'},
  'rmReplReadingBlurb': {AppLanguage.fa: 'هر روز چند صفحه بخوان', AppLanguage.en: 'Read a few pages every day', AppLanguage.ar: 'اقرأ بضع صفحات كل يوم', AppLanguage.es: 'Lee unas páginas cada día', AppLanguage.de: 'Lies jeden Tag ein paar Seiten', AppLanguage.fr: 'Lis quelques pages chaque jour'},
  'rmReplMeditationTitle': {AppLanguage.fa: 'مدیتیشن', AppLanguage.en: 'Meditation', AppLanguage.ar: 'التأمل', AppLanguage.es: 'Meditación', AppLanguage.de: 'Meditation', AppLanguage.fr: 'Méditation'},
  'rmReplMeditationBlurb': {AppLanguage.fa: 'چند دقیقه آرامش و تنفس', AppLanguage.en: 'A few minutes of calm and breathing', AppLanguage.ar: 'بضع دقائق من الهدوء والتنفس', AppLanguage.es: 'Unos minutos de calma y respiración', AppLanguage.de: 'Ein paar Minuten Ruhe und Atmen', AppLanguage.fr: 'Quelques minutes de calme et de respiration'},
  'rmReplExerciseTitle': {AppLanguage.fa: 'ورزش', AppLanguage.en: 'Exercise', AppLanguage.ar: 'الرياضة', AppLanguage.es: 'Ejercicio', AppLanguage.de: 'Sport', AppLanguage.fr: 'Sport'},
  'rmReplExerciseBlurb': {AppLanguage.fa: 'بدن را به حرکت درآور', AppLanguage.en: 'Get your body moving', AppLanguage.ar: 'حرّك جسمك', AppLanguage.es: 'Pon tu cuerpo en movimiento', AppLanguage.de: 'Bring deinen Körper in Bewegung', AppLanguage.fr: 'Mets ton corps en mouvement'},
  'rmReplWalkingTitle': {AppLanguage.fa: 'پیاده‌روی', AppLanguage.en: 'Walking', AppLanguage.ar: 'المشي', AppLanguage.es: 'Caminar', AppLanguage.de: 'Spazierengehen', AppLanguage.fr: 'Marche'},
  'rmReplWalkingBlurb': {AppLanguage.fa: 'بیرون برو و قدم بزن', AppLanguage.en: 'Go outside and take a walk', AppLanguage.ar: 'اخرج وتمشَّ', AppLanguage.es: 'Sal y da un paseo', AppLanguage.de: 'Geh raus und mach einen Spaziergang', AppLanguage.fr: 'Sors prendre une marche'},
  'rmReplJournalingTitle': {AppLanguage.fa: 'نوشتن ژورنال', AppLanguage.en: 'Journaling', AppLanguage.ar: 'كتابة اليوميات', AppLanguage.es: 'Escribir un diario', AppLanguage.de: 'Tagebuch schreiben', AppLanguage.fr: 'Tenir un journal'},
  'rmReplJournalingBlurb': {AppLanguage.fa: 'افکارت را روی کاغذ بیاور', AppLanguage.en: 'Put your thoughts on paper', AppLanguage.ar: 'ضع أفكارك على الورق', AppLanguage.es: 'Pon tus pensamientos en papel', AppLanguage.de: 'Bring deine Gedanken zu Papier', AppLanguage.fr: 'Mets tes pensées sur papier'},
  'rmReplJapaneseTitle': {AppLanguage.fa: 'یادگیری ژاپنی با دولینگو', AppLanguage.en: 'Learning Japanese with Duolingo', AppLanguage.ar: 'تعلم اليابانية مع Duolingo', AppLanguage.es: 'Aprender japonés con Duolingo', AppLanguage.de: 'Japanisch lernen mit Duolingo', AppLanguage.fr: 'Apprendre le japonais avec Duolingo'},
  'rmReplJapaneseBlurb': {AppLanguage.fa: 'یک درس دولینگو در روز', AppLanguage.en: 'One Duolingo lesson a day', AppLanguage.ar: 'درس Duolingo واحد في اليوم', AppLanguage.es: 'Una lección de Duolingo al día', AppLanguage.de: 'Eine Duolingo-Lektion am Tag', AppLanguage.fr: 'Une leçon Duolingo par jour'},
  'rmReplColdShowerTitle': {AppLanguage.fa: 'دوش آب سرد', AppLanguage.en: 'Cold shower', AppLanguage.ar: 'دش بارد', AppLanguage.es: 'Ducha fría', AppLanguage.de: 'Kalte Dusche', AppLanguage.fr: 'Douche froide'},
  'rmReplColdShowerBlurb': {AppLanguage.fa: 'یک شوک کوتاه به بدن', AppLanguage.en: 'A short shock to the body', AppLanguage.ar: 'صدمة قصيرة للجسم', AppLanguage.es: 'Un breve choque para el cuerpo', AppLanguage.de: 'Ein kurzer Schock für den Körper', AppLanguage.fr: 'Un petit choc pour le corps'},
  'rmReplSleepTitle': {AppLanguage.fa: 'خواب منظم', AppLanguage.en: 'Regular sleep', AppLanguage.ar: 'نوم منتظم', AppLanguage.es: 'Sueño regular', AppLanguage.de: 'Regelmäßiger Schlaf', AppLanguage.fr: 'Sommeil régulier'},
  'rmReplSleepBlurb': {AppLanguage.fa: 'هر شب سر ساعت بخواب', AppLanguage.en: 'Go to bed on time every night', AppLanguage.ar: 'نم في موعدك كل ليلة', AppLanguage.es: 'Acuéstate a tu hora cada noche', AppLanguage.de: 'Geh jeden Abend pünktlich ins Bett', AppLanguage.fr: 'Couche-toi à l\'heure chaque soir'},
  'rmReplWaterTitle': {AppLanguage.fa: 'نوشیدن آب', AppLanguage.en: 'Drinking water', AppLanguage.ar: 'شرب الماء', AppLanguage.es: 'Beber agua', AppLanguage.de: 'Wasser trinken', AppLanguage.fr: 'Boire de l\'eau'},
  'rmReplWaterBlurb': {AppLanguage.fa: 'در طول روز آب بنوش', AppLanguage.en: 'Drink water through the day', AppLanguage.ar: 'اشرب الماء طوال اليوم', AppLanguage.es: 'Bebe agua durante el día', AppLanguage.de: 'Trink über den Tag Wasser', AppLanguage.fr: 'Bois de l\'eau tout au long de la journée'},
  'rmReplStretchingTitle': {AppLanguage.fa: 'حرکات کششی', AppLanguage.en: 'Stretching', AppLanguage.ar: 'تمارين الإطالة', AppLanguage.es: 'Estiramientos', AppLanguage.de: 'Dehnübungen', AppLanguage.fr: 'Étirements'},
  'rmReplStretchingBlurb': {AppLanguage.fa: 'چند دقیقه کشش بدن', AppLanguage.en: 'A few minutes of stretching', AppLanguage.ar: 'بضع دقائق من الإطالة', AppLanguage.es: 'Unos minutos de estiramiento', AppLanguage.de: 'Ein paar Minuten Dehnen', AppLanguage.fr: 'Quelques minutes d\'étirements'},
  'rmReplCookingTitle': {AppLanguage.fa: 'آشپزی سالم', AppLanguage.en: 'Healthy cooking', AppLanguage.ar: 'طبخ صحي', AppLanguage.es: 'Cocina saludable', AppLanguage.de: 'Gesund kochen', AppLanguage.fr: 'Cuisine saine'},
  'rmReplCookingBlurb': {AppLanguage.fa: 'یک وعده سالم بپز', AppLanguage.en: 'Cook one healthy meal', AppLanguage.ar: 'اطبخ وجبة صحية واحدة', AppLanguage.es: 'Cocina una comida saludable', AppLanguage.de: 'Koch eine gesunde Mahlzeit', AppLanguage.fr: 'Prépare un repas sain'},
  'rmReplCallFriendTitle': {AppLanguage.fa: 'تماس با دوست', AppLanguage.en: 'Calling a friend', AppLanguage.ar: 'الاتصال بصديق', AppLanguage.es: 'Llamar a un amigo', AppLanguage.de: 'Einen Freund anrufen', AppLanguage.fr: 'Appeler un ami'},
  'rmReplCallFriendBlurb': {AppLanguage.fa: 'با یک دوست حرف بزن', AppLanguage.en: 'Talk with a friend', AppLanguage.ar: 'تحدث مع صديق', AppLanguage.es: 'Habla con un amigo', AppLanguage.de: 'Sprich mit einem Freund', AppLanguage.fr: 'Parle avec un ami'},
  'rmReplacementTitleEmpty': {AppLanguage.fa: 'نام عادت خوب نمی‌تواند خالی باشد.', AppLanguage.en: 'The good-habit name cannot be empty.', AppLanguage.ar: 'لا يمكن أن يكون اسم العادة الجيدة فارغًا.', AppLanguage.es: 'El nombre del buen hábito no puede estar vacío.', AppLanguage.de: 'Der Name der guten Gewohnheit darf nicht leer sein.', AppLanguage.fr: 'Le nom de la bonne habitude ne peut pas être vide.'},
  'rmBackupChoosePassword': {AppLanguage.fa: 'برای پشتیبان رمزدار اول یه رمز انتخاب کن.', AppLanguage.en: 'First choose a password for the encrypted backup.', AppLanguage.ar: 'اختر أولًا كلمة مرور للنسخة الاحتياطية المشفرة.', AppLanguage.es: 'Primero elige una contraseña para la copia cifrada.', AppLanguage.de: 'Wähle zuerst ein Passwort für die verschlüsselte Sicherung.', AppLanguage.fr: 'Choisis d\'abord un mot de passe pour la sauvegarde chiffrée.'},
  'rmBackupEnterPassword': {AppLanguage.fa: 'رمز این پشتیبان رو وارد کن تا بازش کنم.', AppLanguage.en: 'Enter this backup\'s password so I can open it.', AppLanguage.ar: 'أدخل كلمة مرور هذه النسخة الاحتياطية حتى أفتحها.', AppLanguage.es: 'Introduce la contraseña de esta copia para que pueda abrirla.', AppLanguage.de: 'Gib das Passwort dieser Sicherung ein, damit ich sie öffnen kann.', AppLanguage.fr: 'Saisis le mot de passe de cette sauvegarde pour que je puisse l\'ouvrir.'},
  'rmBackupWrongPasswordOrCorrupt': {AppLanguage.fa: 'این پشتیبان باز نشد. یا رمز رو اشتباه وارد کردی، یا فایل خراب و ناقص شده. رمز رو یه بار دیگه با دقت وارد کن.', AppLanguage.en: 'This backup did not open. Either the password was entered wrong, or the file is damaged and incomplete. Enter the password once more, carefully.', AppLanguage.ar: 'لم تُفتح هذه النسخة الاحتياطية. إما أن كلمة المرور أُدخلت خطأ، أو أن الملف تالف وناقص. أدخل كلمة المرور مرة أخرى بعناية.', AppLanguage.es: 'Esta copia no se abrió. O la contraseña se introdujo mal, o el archivo está dañado e incompleto. Introduce la contraseña otra vez con cuidado.', AppLanguage.de: 'Diese Sicherung ließ sich nicht öffnen. Entweder war das Passwort falsch eingegeben, oder die Datei ist beschädigt und unvollständig. Gib das Passwort noch einmal sorgfältig ein.', AppLanguage.fr: 'Cette sauvegarde ne s\'est pas ouverte. Soit le mot de passe a été mal saisi, soit le fichier est endommagé et incomplet. Saisis le mot de passe encore une fois, avec soin.'},
  'rmBackupCorrupt': {AppLanguage.fa: 'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست.', AppLanguage.en: 'This backup file is damaged or incomplete and cannot be restored.', AppLanguage.ar: 'ملف النسخة الاحتياطية هذا تالف أو ناقص ولا يمكن استعادته.', AppLanguage.es: 'Este archivo de copia está dañado o incompleto y no se puede restaurar.', AppLanguage.de: 'Diese Sicherungsdatei ist beschädigt oder unvollständig und kann nicht wiederhergestellt werden.', AppLanguage.fr: 'Ce fichier de sauvegarde est endommagé ou incomplet et ne peut pas être restauré.'},
  'rmBackupNotOurs': {AppLanguage.fa: 'این فایل پشتیبان این برنامه نیست. فایلی رو انتخاب کن که از همین برنامه پشتیبان گرفتی.', AppLanguage.en: 'This file is not a backup of this app. Choose a file you backed up from this same app.', AppLanguage.ar: 'هذا الملف ليس نسخة احتياطية من هذا التطبيق. اختر ملفًا أخذت نسخته الاحتياطية من هذا التطبيق نفسه.', AppLanguage.es: 'Este archivo no es una copia de esta app. Elige un archivo del que hiciste copia desde esta misma app.', AppLanguage.de: 'Diese Datei ist keine Sicherung dieser App. Wähle eine Datei, die du aus genau dieser App gesichert hast.', AppLanguage.fr: 'Ce fichier n\'est pas une sauvegarde de cette app. Choisis un fichier sauvegardé depuis cette même app.'},
  'rmBackupNewerVersion': {AppLanguage.fa: 'این پشتیبان با نسخهٔ جدیدتری از برنامه ساخته شده. اول برنامه رو به‌روز کن، بعد دوباره تلاش کن.', AppLanguage.en: 'This backup was made with a newer version of the app. Update the app first, then try again.', AppLanguage.ar: 'هذه النسخة الاحتياطية صُنعت بإصدار أحدث من التطبيق. حدّث التطبيق أولًا ثم حاول مجددًا.', AppLanguage.es: 'Esta copia se hizo con una versión más nueva de la app. Actualiza primero la app y vuelve a intentarlo.', AppLanguage.de: 'Diese Sicherung wurde mit einer neueren Version der App erstellt. Aktualisiere zuerst die App und versuch es dann erneut.', AppLanguage.fr: 'Cette sauvegarde a été créée avec une version plus récente de l\'app. Mets d\'abord l\'app à jour, puis réessaie.'},
  'rmBackupTooOld': {AppLanguage.fa: 'این پشتیبان خیلی قدیمیه و این نسخهٔ برنامه دیگه نمی‌تونه بازش کنه. اگه پشتیبان تازه‌تری داری، همون رو انتخاب کن.', AppLanguage.en: 'This backup is very old and this version of the app can no longer open it. If you have a newer backup, choose that one.', AppLanguage.ar: 'هذه النسخة الاحتياطية قديمة جدًا ولم يعد هذا الإصدار من التطبيق يستطيع فتحها. إن كانت لديك نسخة أحدث، اخترها.', AppLanguage.es: 'Esta copia es muy antigua y esta versión de la app ya no puede abrirla. Si tienes una copia más nueva, elige esa.', AppLanguage.de: 'Diese Sicherung ist sehr alt und diese App-Version kann sie nicht mehr öffnen. Wenn du eine neuere Sicherung hast, wähle diese.', AppLanguage.fr: 'Cette sauvegarde est très ancienne et cette version de l\'app ne peut plus l\'ouvrir. Si tu as une sauvegarde plus récente, choisis-la.'},
  'rmBackupSnapshotFailed': {AppLanguage.fa: 'قبل از بازیابی نتونستم از وضعیت فعلیت یه نسخهٔ امن نگه دارم، پس بازیابی رو شروع نکردم و اطلاعاتت دست‌نخورده موند. یه بار دیگه تلاش کن.', AppLanguage.en: 'Before restoring, I could not keep a safe copy of your current state, so I did not start the restore and your data stayed untouched. Try once more.', AppLanguage.ar: 'قبل الاستعادة لم أستطع الاحتفاظ بنسخة آمنة من حالتك الحالية، لذا لم أبدأ الاستعادة وبقيت بياناتك دون مساس. حاول مرة أخرى.', AppLanguage.es: 'Antes de restaurar no pude guardar una copia segura de tu estado actual, así que no empecé la restauración y tus datos quedaron intactos. Inténtalo otra vez.', AppLanguage.de: 'Vor der Wiederherstellung konnte ich keine sichere Kopie deines aktuellen Stands behalten, also habe ich die Wiederherstellung nicht gestartet und deine Daten blieben unberührt. Versuch es noch einmal.', AppLanguage.fr: 'Avant la restauration, je n\'ai pas pu conserver une copie sûre de ton état actuel, donc je n\'ai pas commencé la restauration et tes données sont restées intactes. Réessaie une fois.'},
  'rmBackupNewerPartial': {AppLanguage.fa: 'این پشتیبان با نسخهٔ تازه‌تری از برنامه ساخته شده و بخشی از اطلاعاتش اینجا قابل بازیابی نیست. اول برنامه رو به‌روز کن، بعد دوباره تلاش کن. اطلاعات فعلیت دست‌نخورده موند.', AppLanguage.en: 'This backup was made with a newer version of the app and part of its data cannot be restored here. Update the app first, then try again. Your current data stayed untouched.', AppLanguage.ar: 'هذه النسخة الاحتياطية صُنعت بإصدار أحدث من التطبيق وجزء من بياناتها لا يمكن استعادته هنا. حدّث التطبيق أولًا ثم حاول مجددًا. بقيت بياناتك الحالية دون مساس.', AppLanguage.es: 'Esta copia se hizo con una versión más nueva de la app y parte de sus datos no se puede restaurar aquí. Actualiza primero la app y vuelve a intentarlo. Tus datos actuales quedaron intactos.', AppLanguage.de: 'Diese Sicherung wurde mit einer neueren App-Version erstellt und ein Teil ihrer Daten kann hier nicht wiederhergestellt werden. Aktualisiere zuerst die App und versuch es dann erneut. Deine aktuellen Daten blieben unberührt.', AppLanguage.fr: 'Cette sauvegarde a été créée avec une version plus récente de l\'app et une partie de ses données ne peut pas être restaurée ici. Mets d\'abord l\'app à jour, puis réessaie. Tes données actuelles sont restées intactes.'},
  'rmBackupCorruptUntouched': {AppLanguage.fa: 'این فایل پشتیبان خراب یا ناقصه و قابل بازیابی نیست. اطلاعات فعلیت دست‌نخورده موند.', AppLanguage.en: 'This backup file is damaged or incomplete and cannot be restored. Your current data stayed untouched.', AppLanguage.ar: 'ملف النسخة الاحتياطية هذا تالف أو ناقص ولا يمكن استعادته. بقيت بياناتك الحالية دون مساس.', AppLanguage.es: 'Este archivo de copia está dañado o incompleto y no se puede restaurar. Tus datos actuales quedaron intactos.', AppLanguage.de: 'Diese Sicherungsdatei ist beschädigt oder unvollständig und kann nicht wiederhergestellt werden. Deine aktuellen Daten blieben unberührt.', AppLanguage.fr: 'Ce fichier de sauvegarde est endommagé ou incomplet et ne peut pas être restauré. Tes données actuelles sont restées intactes.'},
  'rmBackupTableTasks': {AppLanguage.fa: 'وظیفه', AppLanguage.en: 'task', AppLanguage.ar: 'مهمة', AppLanguage.es: 'tarea', AppLanguage.de: 'Aufgabe', AppLanguage.fr: 'tâche'},
  'rmBackupTableHabits': {AppLanguage.fa: 'عادت', AppLanguage.en: 'habit', AppLanguage.ar: 'عادة', AppLanguage.es: 'hábito', AppLanguage.de: 'Gewohnheit', AppLanguage.fr: 'habitude'},
  'rmBackupTableGoals': {AppLanguage.fa: 'هدف', AppLanguage.en: 'goal', AppLanguage.ar: 'هدف', AppLanguage.es: 'objetivo', AppLanguage.de: 'Ziel', AppLanguage.fr: 'objectif'},
  'rmBackupTableProjects': {AppLanguage.fa: 'پروژه', AppLanguage.en: 'project', AppLanguage.ar: 'مشروع', AppLanguage.es: 'proyecto', AppLanguage.de: 'Projekt', AppLanguage.fr: 'projet'},
  'rmBackupTableLearningPaths': {AppLanguage.fa: 'مسیر یادگیری', AppLanguage.en: 'learning path', AppLanguage.ar: 'مسار تعلم', AppLanguage.es: 'ruta de aprendizaje', AppLanguage.de: 'Lernpfad', AppLanguage.fr: 'parcours d\'apprentissage'},
  'rmBackupTableQuitHabits': {AppLanguage.fa: 'ترک عادت', AppLanguage.en: 'quit habit', AppLanguage.ar: 'عادة إقلاع', AppLanguage.es: 'hábito a dejar', AppLanguage.de: 'Aufhör-Gewohnheit', AppLanguage.fr: 'habitude à arrêter'},
  'rmBackupTableFoodLogs': {AppLanguage.fa: 'وعدهٔ غذایی', AppLanguage.en: 'meal', AppLanguage.ar: 'وجبة', AppLanguage.es: 'comida', AppLanguage.de: 'Mahlzeit', AppLanguage.fr: 'repas'},
  'rmBackupTableWeightLogs': {AppLanguage.fa: 'ثبت وزن', AppLanguage.en: 'weight entry', AppLanguage.ar: 'تسجيل وزن', AppLanguage.es: 'registro de peso', AppLanguage.de: 'Gewichtseintrag', AppLanguage.fr: 'pesée'},
  'rmBackupTableWaterLogs': {AppLanguage.fa: 'ثبت آب', AppLanguage.en: 'water entry', AppLanguage.ar: 'تسجيل ماء', AppLanguage.es: 'registro de agua', AppLanguage.de: 'Wassereintrag', AppLanguage.fr: 'entrée d\'eau'},
  'rmBackupTableWorkoutSessions': {AppLanguage.fa: 'جلسهٔ ورزش', AppLanguage.en: 'workout session', AppLanguage.ar: 'جلسة تمرين', AppLanguage.es: 'sesión de ejercicio', AppLanguage.de: 'Trainingseinheit', AppLanguage.fr: 'séance de sport'},
  'rmBackupTableFocusSessions': {AppLanguage.fa: 'جلسهٔ پومودورو', AppLanguage.en: 'Pomodoro session', AppLanguage.ar: 'جلسة بومودورو', AppLanguage.es: 'sesión de concentración', AppLanguage.de: 'Pomodoro-Sitzung', AppLanguage.fr: 'session de concentration'},
  'rmBackupTableCoachSessions': {AppLanguage.fa: 'گفت‌وگو با مربی', AppLanguage.en: 'coach conversation', AppLanguage.ar: 'محادثة مع المدرب', AppLanguage.es: 'conversación con el entrenador', AppLanguage.de: 'Coach-Gespräch', AppLanguage.fr: 'conversation avec le coach'},
  'rmBackupTableDailyPlans': {AppLanguage.fa: 'برنامهٔ روزانه', AppLanguage.en: 'daily plan', AppLanguage.ar: 'خطة يومية', AppLanguage.es: 'plan diario', AppLanguage.de: 'Tagesplan', AppLanguage.fr: 'plan du jour'},
  'rmBackupTableWeeklyPlans': {AppLanguage.fa: 'برنامهٔ هفتگی', AppLanguage.en: 'weekly plan', AppLanguage.ar: 'خطة أسبوعية', AppLanguage.es: 'plan semanal', AppLanguage.de: 'Wochenplan', AppLanguage.fr: 'plan de la semaine'},
  'rmBackupTableMoneyTransactions': {AppLanguage.fa: 'تراکنش مالی', AppLanguage.en: 'money transaction', AppLanguage.ar: 'معاملة مالية', AppLanguage.es: 'movimiento de dinero', AppLanguage.de: 'Geldbuchung', AppLanguage.fr: 'transaction d\'argent'},
  'rmBackupTableLifeNotes': {AppLanguage.fa: 'یادداشت', AppLanguage.en: 'note', AppLanguage.ar: 'ملاحظة', AppLanguage.es: 'nota', AppLanguage.de: 'Notiz', AppLanguage.fr: 'note'},
  'rmBackupTableOther': {AppLanguage.fa: 'بقیهٔ اطلاعات', AppLanguage.en: 'other data', AppLanguage.ar: 'بقية البيانات', AppLanguage.es: 'otros datos', AppLanguage.de: 'übrige Daten', AppLanguage.fr: 'autres données'},
  'rmDbUnlockFailed': {AppLanguage.fa: 'داده‌هایت سر جاشون هستن، ولی برنامه نتونست قفلشون رو باز کنه. برنامه رو ببند و دوباره بازش کن؛ اگه باز هم نشد، برنامه رو حذف نکن و با پشتیبانی در تماس باش.', AppLanguage.en: 'Your data is right where it was, but the app could not unlock it. Close the app and open it again; if it still does not work, do not delete the app and contact support.', AppLanguage.ar: 'بياناتك في مكانها تمامًا، لكن التطبيق لم يستطع فتح قفلها. أغلق التطبيق وافتحه مجددًا؛ وإن لم يعمل بعد، فلا تحذف التطبيق وتواصل مع الدعم.', AppLanguage.es: 'Tus datos están justo donde estaban, pero la app no pudo desbloquearlos. Cierra la app y ábrela de nuevo; si sigue sin funcionar, no borres la app y contacta con soporte.', AppLanguage.de: 'Deine Daten sind genau dort, wo sie waren, aber die App konnte sie nicht entsperren. Schließe die App und öffne sie erneut; wenn es immer noch nicht geht, lösche die App nicht und wende dich an den Support.', AppLanguage.fr: 'Tes données sont bien à leur place, mais l\'app n\'a pas pu les déverrouiller. Ferme l\'app et rouvre-la ; si ça ne marche toujours pas, ne supprime pas l\'app et contacte le support.'},
  'rmDbSecureUnavailable': {AppLanguage.fa: 'این نسخه از برنامه روی این دستگاه نمی‌تونه داده‌ها رو امن نگه داره، برای همین باز نمی‌شه. داده‌هایت دست نخورده سر جاشون هستن.', AppLanguage.en: 'This version of the app cannot keep data safe on this device, so it will not open. Your data is untouched, right where it was.', AppLanguage.ar: 'هذا الإصدار من التطبيق لا يستطيع حفظ البيانات بأمان على هذا الجهاز، لذا لن يفتح. بياناتك دون مساس، في مكانها تمامًا.', AppLanguage.es: 'Esta versión de la app no puede mantener los datos seguros en este dispositivo, así que no se abrirá. Tus datos están intactos, justo donde estaban.', AppLanguage.de: 'Diese App-Version kann Daten auf diesem Gerät nicht sicher aufbewahren und öffnet sich deshalb nicht. Deine Daten sind unberührt, genau dort, wo sie waren.', AppLanguage.fr: 'Cette version de l\'app ne peut pas garder les données en sécurité sur cet appareil, donc elle ne s\'ouvrira pas. Tes données sont intactes, bien à leur place.'},
  'rmDbMigrationFailed': {AppLanguage.fa: 'امن‌سازی داده‌ها کامل نشد و داده‌هایت دقیقاً مثل قبل سر جاشون هستن. برنامه رو ببند و دوباره بازش کن تا دوباره تلاش کنه.', AppLanguage.en: 'Securing your data did not finish, and your data is exactly as before, right where it was. Close the app and open it again so it can try once more.', AppLanguage.ar: 'لم يكتمل تأمين بياناتك، وبياناتك كما كانت تمامًا في مكانها. أغلق التطبيق وافتحه مجددًا ليحاول مرة أخرى.', AppLanguage.es: 'La protección de tus datos no se completó y tus datos están exactamente como antes, en su sitio. Cierra la app y ábrela de nuevo para que lo intente otra vez.', AppLanguage.de: 'Das Sichern deiner Daten wurde nicht abgeschlossen, und deine Daten sind genau wie vorher an ihrem Platz. Schließe die App und öffne sie erneut, damit sie es noch einmal versuchen kann.', AppLanguage.fr: 'La sécurisation de tes données ne s\'est pas terminée et tes données sont exactement comme avant, à leur place. Ferme l\'app et rouvre-la pour qu\'elle réessaie.'},
  'rmStageCelebration': {AppLanguage.fa: 'آفرین به تو! مرحلهٔ «{stage}» از {track} رو تموم کردی و {xp} امتیاز رشد گرفتی. باغت داره با قدم‌های خودت بزرگ می‌شه.', AppLanguage.en: 'Well done! You finished the “{stage}” stage of {track} and earned {xp} growth points. Your garden is growing with your own steps.', AppLanguage.ar: 'أحسنت! أنهيت مرحلة «{stage}» من {track} وحصلت على {xp} نقطة نمو. حديقتك تكبر بخطواتك أنت.', AppLanguage.es: '¡Bien hecho! Terminaste la etapa «{stage}» de {track} y ganaste {xp} puntos de crecimiento. Tu jardín crece con tus propios pasos.', AppLanguage.de: 'Gut gemacht! Du hast die Stufe „{stage}“ von {track} abgeschlossen und {xp} Wachstumspunkte erhalten. Dein Garten wächst mit deinen eigenen Schritten.', AppLanguage.fr: 'Bravo ! Tu as terminé l\'étape « {stage} » de {track} et gagné {xp} points de croissance. Ton jardin grandit avec tes propres pas.'},
  'rmQuitTitleEmpty': {AppLanguage.fa: 'عنوان ترک نمی‌تواند خالی باشد.', AppLanguage.en: 'The quit title cannot be empty.', AppLanguage.ar: 'لا يمكن أن يكون عنوان الإقلاع فارغًا.', AppLanguage.es: 'El título de dejar el hábito no puede estar vacío.', AppLanguage.de: 'Der Aufhör-Titel darf nicht leer sein.', AppLanguage.fr: 'Le titre de l\'arrêt ne peut pas être vide.'},
  'rmQuitDailyCostPositive': {AppLanguage.fa: 'هزینه روزانه باید عددی مثبت باشد.', AppLanguage.en: 'The daily cost must be a positive number.', AppLanguage.ar: 'يجب أن تكون التكلفة اليومية رقمًا موجبًا.', AppLanguage.es: 'El coste diario debe ser un número positivo.', AppLanguage.de: 'Die täglichen Kosten müssen eine positive Zahl sein.', AppLanguage.fr: 'Le coût quotidien doit être un nombre positif.'},
  'rmQuitMinutesRange': {AppLanguage.fa: 'دقیقه باید عددی بین ۰ تا ۱۴۴۰ باشد.', AppLanguage.en: 'Minutes must be a number between 0 and 1440.', AppLanguage.ar: 'يجب أن تكون الدقائق رقمًا بين ٠ و١٤٤٠.', AppLanguage.es: 'Los minutos deben ser un número entre 0 y 1440.', AppLanguage.de: 'Minuten müssen eine Zahl zwischen 0 und 1440 sein.', AppLanguage.fr: 'Les minutes doivent être un nombre entre 0 et 1440.'},
  'rmPinFourDigits': {AppLanguage.fa: 'PIN باید ۴ رقم باشد.', AppLanguage.en: 'The PIN must be 4 digits.', AppLanguage.ar: 'يجب أن يكون رمز PIN من ٤ أرقام.', AppLanguage.es: 'El PIN debe tener 4 dígitos.', AppLanguage.de: 'Die PIN muss 4 Ziffern haben.', AppLanguage.fr: 'Le code PIN doit comporter 4 chiffres.'},
  'rmQuitEventKindInvalid': {AppLanguage.fa: 'نوع رویداد نامعتبر است.', AppLanguage.en: 'The event type is invalid.', AppLanguage.ar: 'نوع الحدث غير صالح.', AppLanguage.es: 'El tipo de evento no es válido.', AppLanguage.de: 'Der Ereignistyp ist ungültig.', AppLanguage.fr: 'Le type d\'événement est invalide.'},
  'rmQuitTriggerInvalid': {AppLanguage.fa: 'ماشه نامعتبر است.', AppLanguage.en: 'The trigger is invalid.', AppLanguage.ar: 'المحفّز غير صالح.', AppLanguage.es: 'El desencadenante no es válido.', AppLanguage.de: 'Der Auslöser ist ungültig.', AppLanguage.fr: 'Le déclencheur est invalide.'},
  'rmMoodRange': {AppLanguage.fa: 'حال باید بین ۱ تا ۵ باشد.', AppLanguage.en: 'Mood must be between 1 and 5.', AppLanguage.ar: 'يجب أن يكون الحال بين ١ و٥.', AppLanguage.es: 'El estado debe estar entre 1 y 5.', AppLanguage.de: 'Die Stimmung muss zwischen 1 und 5 liegen.', AppLanguage.fr: 'L\'humeur doit être entre 1 et 5.'},
  'rmRewardTitleEmpty': {AppLanguage.fa: 'عنوان پاداش نمی‌تواند خالی باشد.', AppLanguage.en: 'The reward title cannot be empty.', AppLanguage.ar: 'لا يمكن أن يكون عنوان المكافأة فارغًا.', AppLanguage.es: 'El título de la recompensa no puede estar vacío.', AppLanguage.de: 'Der Belohnungstitel darf nicht leer sein.', AppLanguage.fr: 'Le titre de la récompense ne peut pas être vide.'},
  'rmRewardCostPositive': {AppLanguage.fa: 'هزینه پاداش باید مثبت باشد.', AppLanguage.en: 'The reward cost must be positive.', AppLanguage.ar: 'يجب أن تكون تكلفة المكافأة موجبة.', AppLanguage.es: 'El coste de la recompensa debe ser positivo.', AppLanguage.de: 'Die Belohnungskosten müssen positiv sein.', AppLanguage.fr: 'Le coût de la récompense doit être positif.'},
  'rmUsageNegative': {AppLanguage.fa: 'مقادیر مصرف نمی‌توانند منفی باشند.', AppLanguage.en: 'Usage values cannot be negative.', AppLanguage.ar: 'لا يمكن أن تكون قيم الاستخدام سالبة.', AppLanguage.es: 'Los valores de uso no pueden ser negativos.', AppLanguage.de: 'Nutzungswerte dürfen nicht negativ sein.', AppLanguage.fr: 'Les valeurs d\'utilisation ne peuvent pas être négatives.'},
  'rmHabitNameEmpty': {AppLanguage.fa: 'نام عادت نمی‌تواند خالی باشد.', AppLanguage.en: 'The habit name cannot be empty.', AppLanguage.ar: 'لا يمكن أن يكون اسم العادة فارغًا.', AppLanguage.es: 'El nombre del hábito no puede estar vacío.', AppLanguage.de: 'Der Gewohnheitsname darf nicht leer sein.', AppLanguage.fr: 'Le nom de l\'habitude ne peut pas être vide.'},
  'rmProjectNameEmpty': {AppLanguage.fa: 'نام پروژه نمی‌تواند خالی باشد.', AppLanguage.en: 'The project name cannot be empty.', AppLanguage.ar: 'لا يمكن أن يكون اسم المشروع فارغًا.', AppLanguage.es: 'El nombre del proyecto no puede estar vacío.', AppLanguage.de: 'Der Projektname darf nicht leer sein.', AppLanguage.fr: 'Le nom du projet ne peut pas être vide.'},
  'rmFiberRange': {AppLanguage.fa: 'فیبر به‌ازای ۱۰۰ گرم باید بین ۰ تا ۱۰۰ باشد.', AppLanguage.en: 'Fiber per 100 g must be between 0 and 100.', AppLanguage.ar: 'يجب أن تكون الألياف لكل ١٠٠ غرام بين ٠ و١٠٠.', AppLanguage.es: 'La fibra por 100 g debe estar entre 0 y 100.', AppLanguage.de: 'Ballaststoffe pro 100 g müssen zwischen 0 und 100 liegen.', AppLanguage.fr: 'Les fibres pour 100 g doivent être entre 0 et 100.'},
  'rmFoodCategoryInvalid': {AppLanguage.fa: 'دسته غذا نامعتبر است.', AppLanguage.en: 'The food category is invalid.', AppLanguage.ar: 'فئة الطعام غير صالحة.', AppLanguage.es: 'La categoría de alimento no es válida.', AppLanguage.de: 'Die Lebensmittelkategorie ist ungültig.', AppLanguage.fr: 'La catégorie d\'aliment est invalide.'},
  'rmMealInvalid': {AppLanguage.fa: 'وعده نامعتبر است.', AppLanguage.en: 'The meal is invalid.', AppLanguage.ar: 'الوجبة غير صالحة.', AppLanguage.es: 'La comida no es válida.', AppLanguage.de: 'Die Mahlzeit ist ungültig.', AppLanguage.fr: 'Le repas est invalide.'},
  'rmFoodNotFound': {AppLanguage.fa: 'غذا پیدا نشد.', AppLanguage.en: 'Food not found.', AppLanguage.ar: 'لم يتم العثور على الطعام.', AppLanguage.es: 'Alimento no encontrado.', AppLanguage.de: 'Lebensmittel nicht gefunden.', AppLanguage.fr: 'Aliment introuvable.'},
  'rmCalorieGoalPositive': {AppLanguage.fa: 'هدف کالری باید مثبت باشد.', AppLanguage.en: 'The calorie goal must be positive.', AppLanguage.ar: 'يجب أن يكون هدف السعرات موجبًا.', AppLanguage.es: 'El objetivo de calorías debe ser positivo.', AppLanguage.de: 'Das Kalorienziel muss positiv sein.', AppLanguage.fr: 'L\'objectif de calories doit être positif.'},
  'rmWaterGoalPositive': {AppLanguage.fa: 'هدف آب باید مثبت باشد.', AppLanguage.en: 'The water goal must be positive.', AppLanguage.ar: 'يجب أن يكون هدف الماء موجبًا.', AppLanguage.es: 'El objetivo de agua debe ser positivo.', AppLanguage.de: 'Das Wasserziel muss positiv sein.', AppLanguage.fr: 'L\'objectif d\'eau doit être positif.'},
  'rmQuitNotFound': {AppLanguage.fa: 'ترک پیدا نشد.', AppLanguage.en: 'Quit habit not found.', AppLanguage.ar: 'لم يتم العثور على عادة الإقلاع.', AppLanguage.es: 'Hábito a dejar no encontrado.', AppLanguage.de: 'Aufhör-Gewohnheit nicht gefunden.', AppLanguage.fr: 'Habitude à arrêter introuvable.'},
  'rmReplacementNotSpecified': {AppLanguage.fa: 'عادت جایگزین مشخص نیست.', AppLanguage.en: 'No replacement habit is specified.', AppLanguage.ar: 'لم تُحدَّد عادة بديلة.', AppLanguage.es: 'No se ha especificado un hábito de reemplazo.', AppLanguage.de: 'Es ist keine Ersatzgewohnheit angegeben.', AppLanguage.fr: 'Aucune habitude de remplacement n\'est précisée.'},
  'rmReplacementNotFound': {AppLanguage.fa: 'عادت جایگزین پیدا نشد.', AppLanguage.en: 'Replacement habit not found.', AppLanguage.ar: 'لم يتم العثور على العادة البديلة.', AppLanguage.es: 'Hábito de reemplazo no encontrado.', AppLanguage.de: 'Ersatzgewohnheit nicht gefunden.', AppLanguage.fr: 'Habitude de remplacement introuvable.'},
  'rmReplacementUnknown': {AppLanguage.fa: 'عادت خوب انتخاب‌شده ناشناخته است.', AppLanguage.en: 'The selected good habit is unknown.', AppLanguage.ar: 'العادة الجيدة المختارة غير معروفة.', AppLanguage.es: 'El buen hábito elegido es desconocido.', AppLanguage.de: 'Die ausgewählte gute Gewohnheit ist unbekannt.', AppLanguage.fr: 'La bonne habitude choisie est inconnue.'},
  'rmDiscreetHabitName': {AppLanguage.fa: 'عادت {n}', AppLanguage.en: 'Habit {n}', AppLanguage.ar: 'عادة {n}', AppLanguage.es: 'Hábito {n}', AppLanguage.de: 'Gewohnheit {n}', AppLanguage.fr: 'Habitude {n}'},
  'rmQuitTemplatePorn': {AppLanguage.fa: 'پورن', AppLanguage.en: 'Porn', AppLanguage.ar: 'الإباحية', AppLanguage.es: 'Pornografía', AppLanguage.de: 'Porno', AppLanguage.fr: 'Porno'},
  'rmQuitTemplateMasturbation': {AppLanguage.fa: 'خودارضایی', AppLanguage.en: 'Masturbation', AppLanguage.ar: 'العادة السرية', AppLanguage.es: 'Masturbación', AppLanguage.de: 'Masturbation', AppLanguage.fr: 'Masturbation'},
  'rmQuitTemplatePhoneSocial': {AppLanguage.fa: 'موبایل و سوشیال‌مدیا', AppLanguage.en: 'Phone & social media', AppLanguage.ar: 'الهاتف ووسائل التواصل', AppLanguage.es: 'Móvil y redes sociales', AppLanguage.de: 'Handy & Social Media', AppLanguage.fr: 'Téléphone et réseaux sociaux'},
  'rmColorBlue': {AppLanguage.fa: 'آبی', AppLanguage.en: 'Blue', AppLanguage.ar: 'أزرق', AppLanguage.es: 'Azul', AppLanguage.de: 'Blau', AppLanguage.fr: 'Bleu'},
  'rmColorGreen': {AppLanguage.fa: 'سبز', AppLanguage.en: 'Green', AppLanguage.ar: 'أخضر', AppLanguage.es: 'Verde', AppLanguage.de: 'Grün', AppLanguage.fr: 'Vert'},
  'rmColorTeal': {AppLanguage.fa: 'فیروزه‌ای', AppLanguage.en: 'Teal', AppLanguage.ar: 'فيروزي', AppLanguage.es: 'Verde azulado', AppLanguage.de: 'Türkis', AppLanguage.fr: 'Turquoise'},
  'rmColorAmber': {AppLanguage.fa: 'کهربایی', AppLanguage.en: 'Amber', AppLanguage.ar: 'كهرماني', AppLanguage.es: 'Ámbar', AppLanguage.de: 'Bernstein', AppLanguage.fr: 'Ambre'},
  'rmColorRose': {AppLanguage.fa: 'صورتی', AppLanguage.en: 'Rose', AppLanguage.ar: 'وردي', AppLanguage.es: 'Rosa', AppLanguage.de: 'Rosé', AppLanguage.fr: 'Rose'},
  'rmColorRed': {AppLanguage.fa: 'قرمز', AppLanguage.en: 'Red', AppLanguage.ar: 'أحمر', AppLanguage.es: 'Rojo', AppLanguage.de: 'Rot', AppLanguage.fr: 'Rouge'},
};
