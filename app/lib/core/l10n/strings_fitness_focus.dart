import '../focus/focus_logic.dart';
import '../time/jalali.dart';
import 'app_locale.dart';

/// Fitness + focus strings (migration of the legacy `Fa.` copy and
/// hard-coded Persian in lib/features/fitness + lib/features/focus).
/// Every key carries all six languages; Persian preserves the
/// original copy exactly. Stored DB values stay canonical Persian
/// (see [FfStored]) and are translated only at display time via
/// [FitnessFocusStrings.ffStoredLabel].
extension FitnessFocusStrings on AppStrings {
  String get ffAlarmRingingBreakBody =>
      _ff(language, 'ffAlarmRingingBreakBody');
  String get ffAlarmRingingBreakTitle =>
      _ff(language, 'ffAlarmRingingBreakTitle');
  String get ffAlarmRingingDismiss => _ff(language, 'ffAlarmRingingDismiss');
  String get ffAlarmRingingFocusBody =>
      _ff(language, 'ffAlarmRingingFocusBody');
  String get ffAlarmRingingFocusTitle =>
      _ff(language, 'ffAlarmRingingFocusTitle');
  String get ffAlarmRingingSnooze => _ff(language, 'ffAlarmRingingSnooze');
  String get ffAlarmRingingSnoozeBody =>
      _ff(language, 'ffAlarmRingingSnoozeBody');
  String get ffAlarmRingingSnoozeTitle =>
      _ff(language, 'ffAlarmRingingSnoozeTitle');
  String get ffAlarmRingingStartBreak =>
      _ff(language, 'ffAlarmRingingStartBreak');
  String get ffCancel => _ff(language, 'ffCancel');
  String get ffDelete => _ff(language, 'ffDelete');
  String get ffFitnessActiveRoutine => _ff(language, 'ffFitnessActiveRoutine');
  String get ffFitnessAddExercise => _ff(language, 'ffFitnessAddExercise');
  String get ffFitnessCustomRoutineLabel =>
      _ff(language, 'ffFitnessCustomRoutineLabel');
  String get ffFitnessDeleteSessionTitle =>
      _ff(language, 'ffFitnessDeleteSessionTitle');
  String get ffFitnessDuration => _ff(language, 'ffFitnessDuration');
  String get ffFitnessEquipmentLabel =>
      _ff(language, 'ffFitnessEquipmentLabel');
  String get ffFitnessExerciseCount => _ff(language, 'ffFitnessExerciseCount');
  String get ffFitnessFeedbackEasy => _ff(language, 'ffFitnessFeedbackEasy');
  String get ffFitnessFeedbackHard => _ff(language, 'ffFitnessFeedbackHard');
  String get ffFitnessFeedbackOk => _ff(language, 'ffFitnessFeedbackOk');
  String get ffFitnessFeedbackQuestion =>
      _ff(language, 'ffFitnessFeedbackQuestion');
  String get ffFitnessFinishSession => _ff(language, 'ffFitnessFinishSession');
  String get ffFitnessFormTipsTitle => _ff(language, 'ffFitnessFormTipsTitle');
  String get ffFitnessHistory => _ff(language, 'ffFitnessHistory');
  String get ffFitnessKg => _ff(language, 'ffFitnessKg');
  String get ffFitnessLastTime => _ff(language, 'ffFitnessLastTime');
  String get ffFitnessLevelLabel => _ff(language, 'ffFitnessLevelLabel');
  String get ffFitnessLibrary => _ff(language, 'ffFitnessLibrary');
  String get ffFitnessLogSet => _ff(language, 'ffFitnessLogSet');
  String get ffFitnessMedicalNote => _ff(language, 'ffFitnessMedicalNote');
  String get ffFitnessMistakesTitle => _ff(language, 'ffFitnessMistakesTitle');
  String get ffFitnessMuscleLabel => _ff(language, 'ffFitnessMuscleLabel');
  String get ffFitnessNewPr => _ff(language, 'ffFitnessNewPr');
  String get ffFitnessNewRoutine => _ff(language, 'ffFitnessNewRoutine');
  String get ffFitnessNoExercises => _ff(language, 'ffFitnessNoExercises');
  String get ffFitnessNoLastTime => _ff(language, 'ffFitnessNoLastTime');
  String get ffFitnessNoPr => _ff(language, 'ffFitnessNoPr');
  String get ffFitnessNoRoutine => _ff(language, 'ffFitnessNoRoutine');
  String get ffFitnessNoRoutineItems =>
      _ff(language, 'ffFitnessNoRoutineItems');
  String get ffFitnessNoSessions => _ff(language, 'ffFitnessNoSessions');
  String get ffFitnessOneRm => _ff(language, 'ffFitnessOneRm');
  String get ffFitnessParqAllNo => _ff(language, 'ffFitnessParqAllNo');
  String get ffFitnessParqConsultedLabel =>
      _ff(language, 'ffFitnessParqConsultedLabel');
  String get ffFitnessParqQ1 => _ff(language, 'ffFitnessParqQ1');
  String get ffFitnessParqQ2 => _ff(language, 'ffFitnessParqQ2');
  String get ffFitnessParqQ3 => _ff(language, 'ffFitnessParqQ3');
  String get ffFitnessParqQ4 => _ff(language, 'ffFitnessParqQ4');
  String get ffFitnessParqQ5 => _ff(language, 'ffFitnessParqQ5');
  String get ffFitnessParqQ6 => _ff(language, 'ffFitnessParqQ6');
  String get ffFitnessParqStart => _ff(language, 'ffFitnessParqStart');
  String get ffFitnessParqSubtitle => _ff(language, 'ffFitnessParqSubtitle');
  String get ffFitnessParqTitle => _ff(language, 'ffFitnessParqTitle');
  String get ffFitnessParqYesWarning =>
      _ff(language, 'ffFitnessParqYesWarning');
  String get ffFitnessPrTitle => _ff(language, 'ffFitnessPrTitle');
  String get ffFitnessQuickStart => _ff(language, 'ffFitnessQuickStart');
  String get ffFitnessRepsLabel => _ff(language, 'ffFitnessRepsLabel');
  String get ffFitnessRepsShort => _ff(language, 'ffFitnessRepsShort');
  String get ffFitnessRestShort => _ff(language, 'ffFitnessRestShort');
  String get ffFitnessRestSkip => _ff(language, 'ffFitnessRestSkip');
  String get ffFitnessRestTitle => _ff(language, 'ffFitnessRestTitle');
  String get ffFitnessRoutineNameHint =>
      _ff(language, 'ffFitnessRoutineNameHint');
  String get ffFitnessRoutineNameLabel =>
      _ff(language, 'ffFitnessRoutineNameLabel');
  String get ffFitnessRoutineSaved => _ff(language, 'ffFitnessRoutineSaved');
  String get ffFitnessRoutines => _ff(language, 'ffFitnessRoutines');
  String get ffFitnessRpeLabel => _ff(language, 'ffFitnessRpeLabel');
  String get ffFitnessSearchHint => _ff(language, 'ffFitnessSearchHint');
  String get ffFitnessSecondsShort => _ff(language, 'ffFitnessSecondsShort');
  String get ffFitnessSessionA => _ff(language, 'ffFitnessSessionA');
  String get ffFitnessSessionB => _ff(language, 'ffFitnessSessionB');
  String get ffFitnessSessionFinished =>
      _ff(language, 'ffFitnessSessionFinished');
  String get ffFitnessSessionSummary =>
      _ff(language, 'ffFitnessSessionSummary');
  String get ffFitnessSetActive => _ff(language, 'ffFitnessSetActive');
  String get ffFitnessSetsLabel => _ff(language, 'ffFitnessSetsLabel');
  String get ffFitnessStartLight => _ff(language, 'ffFitnessStartLight');
  String get ffFitnessStartSession => _ff(language, 'ffFitnessStartSession');
  String get ffFitnessStepsTitle => _ff(language, 'ffFitnessStepsTitle');
  String get ffFitnessStopRulesBody => _ff(language, 'ffFitnessStopRulesBody');
  String get ffFitnessStopRulesTitle =>
      _ff(language, 'ffFitnessStopRulesTitle');
  String get ffFitnessStreakLabel => _ff(language, 'ffFitnessStreakLabel');
  String get ffFitnessTemplateLabel => _ff(language, 'ffFitnessTemplateLabel');
  String get ffFitnessToday => _ff(language, 'ffFitnessToday');
  String get ffFitnessTypeLabel => _ff(language, 'ffFitnessTypeLabel');
  String get ffFitnessVolume => _ff(language, 'ffFitnessVolume');
  String get ffFitnessWarmupBody => _ff(language, 'ffFitnessWarmupBody');
  String get ffFitnessWarmupSet => _ff(language, 'ffFitnessWarmupSet');
  String get ffFitnessWarmupTitle => _ff(language, 'ffFitnessWarmupTitle');
  String get ffFitnessWeightLabel => _ff(language, 'ffFitnessWeightLabel');
  String get ffFocusAddFiveMinutes => _ff(language, 'ffFocusAddFiveMinutes');
  String get ffFocusBestDay => _ff(language, 'ffFocusBestDay');
  String get ffFocusCycleLabel => _ff(language, 'ffFocusCycleLabel');
  String get ffFocusCycleOf => _ff(language, 'ffFocusCycleOf');
  String get ffFocusDailyGoal => _ff(language, 'ffFocusDailyGoal');
  String get ffFocusDaysUnit => _ff(language, 'ffFocusDaysUnit');
  String get ffFocusEstimatedFinish => _ff(language, 'ffFocusEstimatedFinish');
  String get ffFocusFinishEarly => _ff(language, 'ffFocusFinishEarly');
  String get ffFocusFinishEarlyBody => _ff(language, 'ffFocusFinishEarlyBody');
  String get ffFocusFinishEarlyTitle =>
      _ff(language, 'ffFocusFinishEarlyTitle');
  String get ffFocusFlowBudgetLabel => _ff(language, 'ffFocusFlowBudgetLabel');
  String get ffFocusHistory => _ff(language, 'ffFocusHistory');
  String get ffFocusHonestyNote => _ff(language, 'ffFocusHonestyNote');
  String get ffFocusLast7Days => _ff(language, 'ffFocusLast7Days');
  String get ffFocusMinutesShort => _ff(language, 'ffFocusMinutesShort');
  String get ffFocusModeFlow => _ff(language, 'ffFocusModeFlow');
  String get ffFocusModePomodoro => _ff(language, 'ffFocusModePomodoro');
  String get ffFocusNoOpenTasks => _ff(language, 'ffFocusNoOpenTasks');
  String get ffFocusNoSessions => _ff(language, 'ffFocusNoSessions');
  String get ffFocusNoTask => _ff(language, 'ffFocusNoTask');
  String get ffFocusPause => _ff(language, 'ffFocusPause');
  String get ffFocusPhaseFlow => _ff(language, 'ffFocusPhaseFlow');
  String get ffFocusPhaseFocus => _ff(language, 'ffFocusPhaseFocus');
  String get ffFocusPhaseLongBreak => _ff(language, 'ffFocusPhaseLongBreak');
  String get ffFocusPhaseShortBreak => _ff(language, 'ffFocusPhaseShortBreak');
  String get ffFocusPickTask => _ff(language, 'ffFocusPickTask');
  String get ffFocusPickTaskSubtitle =>
      _ff(language, 'ffFocusPickTaskSubtitle');
  String get ffFocusPickTaskTitle => _ff(language, 'ffFocusPickTaskTitle');
  String get ffFocusPlanned => _ff(language, 'ffFocusPlanned');
  String get ffFocusReal => _ff(language, 'ffFocusReal');
  String get ffFocusResume => _ff(language, 'ffFocusResume');
  String get ffFocusSessionDeletedMessage =>
      _ff(language, 'ffFocusSessionDeletedMessage');
  String get ffFocusSessionsDone => _ff(language, 'ffFocusSessionsDone');
  String get ffFocusSessionsUnit => _ff(language, 'ffFocusSessionsUnit');
  String get ffFocusSettingAutoStartBreak =>
      _ff(language, 'ffFocusSettingAutoStartBreak');
  String get ffFocusSettingAutoStartFocus =>
      _ff(language, 'ffFocusSettingAutoStartFocus');
  String get ffFocusSettingDailyGoal =>
      _ff(language, 'ffFocusSettingDailyGoal');
  String get ffFocusSettingFocusMinutes =>
      _ff(language, 'ffFocusSettingFocusMinutes');
  String get ffFocusSettingLongBreak =>
      _ff(language, 'ffFocusSettingLongBreak');
  String get ffFocusSettingSessionsBeforeLong =>
      _ff(language, 'ffFocusSettingSessionsBeforeLong');
  String get ffFocusSettingShortBreak =>
      _ff(language, 'ffFocusSettingShortBreak');
  String get ffFocusSettings => _ff(language, 'ffFocusSettings');
  String get ffFocusSettingsNote => _ff(language, 'ffFocusSettingsNote');
  String get ffFocusSettingsNoteWeb => _ff(language, 'ffFocusSettingsNoteWeb');
  String get ffFocusSkipBreak => _ff(language, 'ffFocusSkipBreak');
  String get ffFocusSkipPhase => _ff(language, 'ffFocusSkipPhase');
  String get ffFocusStart => _ff(language, 'ffFocusStart');
  String get ffFocusStartBreak => _ff(language, 'ffFocusStartBreak');
  String get ffFocusStartFlow => _ff(language, 'ffFocusStartFlow');
  String get ffFocusStartLongBreak => _ff(language, 'ffFocusStartLongBreak');
  String get ffFocusStats => _ff(language, 'ffFocusStats');
  String get ffFocusStatusComplete => _ff(language, 'ffFocusStatusComplete');
  String get ffFocusStatusPartial => _ff(language, 'ffFocusStatusPartial');
  String get ffFocusStatusPaused => _ff(language, 'ffFocusStatusPaused');
  String get ffFocusStatusRunning => _ff(language, 'ffFocusStatusRunning');
  String get ffFocusStatusSkipped => _ff(language, 'ffFocusStatusSkipped');
  String get ffFocusStreakLabel => _ff(language, 'ffFocusStreakLabel');
  String get ffFocusTakeBreak => _ff(language, 'ffFocusTakeBreak');
  String get ffFocusTaskEstimateDone =>
      _ff(language, 'ffFocusTaskEstimateDone');
  String get ffFocusTimer => _ff(language, 'ffFocusTimer');
  String get ffFocusToday => _ff(language, 'ffFocusToday');
  String get ffFocusTypeBreak => _ff(language, 'ffFocusTypeBreak');
  String get ffFocusTypeFlow => _ff(language, 'ffFocusTypeFlow');
  String get ffFocusTypeFocus => _ff(language, 'ffFocusTypeFocus');
  String get ffFocusWebAlarmNote => _ff(language, 'ffFocusWebAlarmNote');
  String get ffFocusWeekTotal => _ff(language, 'ffFocusWeekTotal');
  String get ffHubLoading => _ff(language, 'ffHubLoading');
  String get ffLoadError => _ff(language, 'ffLoadError');
  String get ffNameEmptyError => _ff(language, 'ffNameEmptyError');
  String get ffNavFocus => _ff(language, 'ffNavFocus');
  String get ffNavPlan => _ff(language, 'ffNavPlan');
  String get ffNotesLabel => _ff(language, 'ffNotesLabel');
  String get ffRoutineDeletedMessage =>
      _ff(language, 'ffRoutineDeletedMessage');
  String get ffSave => _ff(language, 'ffSave');
  String get ffSavedMessage => _ff(language, 'ffSavedMessage');
  String get ffTodayRetry => _ff(language, 'ffTodayRetry');
  String get ffWorkoutSessionDeletedMessage =>
      _ff(language, 'ffWorkoutSessionDeletedMessage');
  String get ffLoadFailedTitle => _ff(language, 'ffLoadFailedTitle');
  String get ffFitnessEyebrow => _ff(language, 'ffFitnessEyebrow');
  String get ffWeekWorkoutSessionsLabel =>
      _ff(language, 'ffWeekWorkoutSessionsLabel');
  String ffDaysCount(Object x) =>
      _ff(language, 'ffDaysCount').replaceAll('{x}', '$x');
  String get ffStreakKeepGoing => _ff(language, 'ffStreakKeepGoing');
  String get ffStreakStartToday => _ff(language, 'ffStreakStartToday');
  String get ffThisWeekSession => _ff(language, 'ffThisWeekSession');
  String ffWeekVolume(Object x) =>
      _ff(language, 'ffWeekVolume').replaceAll('{x}', '$x');
  String get ffNoSessionYetShort => _ff(language, 'ffNoSessionYetShort');
  String get ffThisWeekSessions => _ff(language, 'ffThisWeekSessions');
  String get ffStartFirstSessionAbove =>
      _ff(language, 'ffStartFirstSessionAbove');
  String ffWeekSessionsSemantic(Object x) =>
      _ff(language, 'ffWeekSessionsSemantic').replaceAll('{x}', '$x');
  String ffWeekDaySessions(Object x, Object y) => _ff(
    language,
    'ffWeekDaySessions',
  ).replaceAll('{x}', '$x').replaceAll('{y}', '$y');
  String get ffTodaySuffix => _ff(language, 'ffTodaySuffix');
  String ffSessionsOfWeek(Object x) =>
      _ff(language, 'ffSessionsOfWeek').replaceAll('{x}', '$x');
  String get ffBeforeStart => _ff(language, 'ffBeforeStart');
  String get ffFreeSessionSubtitle => _ff(language, 'ffFreeSessionSubtitle');
  String ffDaysPerWeek(Object x) =>
      _ff(language, 'ffDaysPerWeek').replaceAll('{x}', '$x');
  String get ffTodayWorkoutDumbbellSemantic =>
      _ff(language, 'ffTodayWorkoutDumbbellSemantic');
  String get ffTodayWorkout => _ff(language, 'ffTodayWorkout');
  String get ffCompleteHealthQuestionnaireFirst =>
      _ff(language, 'ffCompleteHealthQuestionnaireFirst');
  String get ffAll => _ff(language, 'ffAll');
  String get ffNoExerciseFoundTitle => _ff(language, 'ffNoExerciseFoundTitle');
  String ffShowMoreExercises(Object x) =>
      _ff(language, 'ffShowMoreExercises').replaceAll('{x}', '$x');
  String get ffNoRoutineYetTitle => _ff(language, 'ffNoRoutineYetTitle');
  String get ffNoSessionYetTitle => _ff(language, 'ffNoSessionYetTitle');
  String get ffBestWeight => _ff(language, 'ffBestWeight');
  String get ffBestReps => _ff(language, 'ffBestReps');
  String ffMuscleDiagram(Object x) =>
      _ff(language, 'ffMuscleDiagram').replaceAll('{x}', '$x');
  String ffSecondaryMuscles(Object x) =>
      _ff(language, 'ffSecondaryMuscles').replaceAll('{x}', '$x');
  String get ffYes => _ff(language, 'ffYes');
  String get ffNo => _ff(language, 'ffNo');
  String get ffLess => _ff(language, 'ffLess');
  String get ffMore => _ff(language, 'ffMore');
  String get ffNewRoutineTag => _ff(language, 'ffNewRoutineTag');
  String get ffDaysPerWeekLabel => _ff(language, 'ffDaysPerWeekLabel');
  String ffSelectedExercises(Object x) =>
      _ff(language, 'ffSelectedExercises').replaceAll('{x}', '$x');
  String ffExerciseRemoved(Object x) =>
      _ff(language, 'ffExerciseRemoved').replaceAll('{x}', '$x');
  String get ffMinRepsLabel => _ff(language, 'ffMinRepsLabel');
  String get ffMaxRepsLabel => _ff(language, 'ffMaxRepsLabel');
  String get ffSaving => _ff(language, 'ffSaving');
  String get ffNoExercisePickedYet => _ff(language, 'ffNoExercisePickedYet');
  String ffWarmupRemaining(Object x) =>
      _ff(language, 'ffWarmupRemaining').replaceAll('{x}', '$x');
  String get ffAdded => _ff(language, 'ffAdded');
  String get ffSessionDoneTag => _ff(language, 'ffSessionDoneTag');
  String get ffListJoin => _ff(language, 'ffListJoin');
  String ffPercent(Object x) =>
      _ff(language, 'ffPercent').replaceAll('{x}', '$x');
  String get ffTaxChest => _ff(language, 'ffTaxChest');
  String get ffTaxBack => _ff(language, 'ffTaxBack');
  String get ffTaxLegs => _ff(language, 'ffTaxLegs');
  String get ffTaxShoulders => _ff(language, 'ffTaxShoulders');
  String get ffTaxBiceps => _ff(language, 'ffTaxBiceps');
  String get ffTaxTriceps => _ff(language, 'ffTaxTriceps');
  String get ffTaxAbs => _ff(language, 'ffTaxAbs');
  String get ffTaxGlutes => _ff(language, 'ffTaxGlutes');
  String get ffTaxCalves => _ff(language, 'ffTaxCalves');
  String get ffTaxForearms => _ff(language, 'ffTaxForearms');
  String get ffTaxFullBody => _ff(language, 'ffTaxFullBody');
  String get ffTaxCardio => _ff(language, 'ffTaxCardio');
  String get ffTaxBarbell => _ff(language, 'ffTaxBarbell');
  String get ffTaxDumbbell => _ff(language, 'ffTaxDumbbell');
  String get ffTaxCable => _ff(language, 'ffTaxCable');
  String get ffTaxMachine => _ff(language, 'ffTaxMachine');
  String get ffTaxBodyweight => _ff(language, 'ffTaxBodyweight');
  String get ffTaxBand => _ff(language, 'ffTaxBand');
  String get ffTaxKettlebell => _ff(language, 'ffTaxKettlebell');
  String get ffTaxBeginner => _ff(language, 'ffTaxBeginner');
  String get ffTaxIntermediate => _ff(language, 'ffTaxIntermediate');
  String get ffTaxAdvanced => _ff(language, 'ffTaxAdvanced');
  String get ffTaxCompound => _ff(language, 'ffTaxCompound');
  String get ffTaxIsolation => _ff(language, 'ffTaxIsolation');
  String get ffTaxWarmup => _ff(language, 'ffTaxWarmup');
  String get ffTaxCooldown => _ff(language, 'ffTaxCooldown');
  String get ffHeroRunningNoTask => _ff(language, 'ffHeroRunningNoTask');
  String ffHeroRunningTask(Object x) =>
      _ff(language, 'ffHeroRunningTask').replaceAll('{x}', '$x');
  String get ffHeroPaused => _ff(language, 'ffHeroPaused');
  String get ffHeroBreakTurn => _ff(language, 'ffHeroBreakTurn');
  String ffHeroTodaySessions(Object x) =>
      _ff(language, 'ffHeroTodaySessions').replaceAll('{x}', '$x');
  String get ffHeroTapToStart => _ff(language, 'ffHeroTapToStart');
  String ffMinutesValue(Object x) =>
      _ff(language, 'ffMinutesValue').replaceAll('{x}', '$x');
  String get ffPausedShort => _ff(language, 'ffPausedShort');
  String get ffModeLockedMidSession => _ff(language, 'ffModeLockedMidSession');
  String get ffRiverCalmTitle => _ff(language, 'ffRiverCalmTitle');
  String ffWeekTotalSemantic(Object x) =>
      _ff(language, 'ffWeekTotalSemantic').replaceAll('{x}', '$x');
  String ffDecreaseLabel(Object x) =>
      _ff(language, 'ffDecreaseLabel').replaceAll('{x}', '$x');
  String ffIncreaseLabel(Object x) =>
      _ff(language, 'ffIncreaseLabel').replaceAll('{x}', '$x');
  String get ffNoTaskSubtitle => _ff(language, 'ffNoTaskSubtitle');
  String get ffNoTaskOnPathTitle => _ff(language, 'ffNoTaskOnPathTitle');
  String ffFocusDoneTaskBody(Object x) =>
      _ff(language, 'ffFocusDoneTaskBody').replaceAll('{x}', '$x');
  String get ffGrowthPausedCaption => _ff(language, 'ffGrowthPausedCaption');
  String ffGrowthRunningCaption(Object x) =>
      _ff(language, 'ffGrowthRunningCaption').replaceAll('{x}', '$x');
  String get ffGrowthPlantedCaption => _ff(language, 'ffGrowthPlantedCaption');
  String get ffGrowthIdleCaption => _ff(language, 'ffGrowthIdleCaption');
  String get ffStageSeed => _ff(language, 'ffStageSeed');
  String get ffStageSprout => _ff(language, 'ffStageSprout');
  String get ffStageSapling => _ff(language, 'ffStageSapling');
  String get ffStageGrowing => _ff(language, 'ffStageGrowing');
  String get ffStageBlooming => _ff(language, 'ffStageBlooming');
  String ffGrowthSemantic(Object x, Object y) => _ff(
    language,
    'ffGrowthSemantic',
  ).replaceAll('{x}', '$x').replaceAll('{y}', '$y');
  String get ffGroveTitle => _ff(language, 'ffGroveTitle');
  String get ffGroveEmptySubtitle => _ff(language, 'ffGroveEmptySubtitle');
  String ffGroveSubtitle(Object x, Object y) => _ff(
    language,
    'ffGroveSubtitle',
  ).replaceAll('{x}', '$x').replaceAll('{y}', '$y');
  String get ffGroveEmptyTitle => _ff(language, 'ffGroveEmptyTitle');
  String get ffGroveEmptyBody => _ff(language, 'ffGroveEmptyBody');
  String ffGroveSemantic(Object x, Object y) => _ff(
    language,
    'ffGroveSemantic',
  ).replaceAll('{x}', '$x').replaceAll('{y}', '$y');
  String ffGroveHiddenTrees(Object x) =>
      _ff(language, 'ffGroveHiddenTrees').replaceAll('{x}', '$x');

  /// Locale digits for a plain number (integers plain, fractions
  /// one decimal) — the localized successor of gardenFaNum.
  String ffNum(num value) {
    final text = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
    final sep = switch (language) {
      AppLanguage.fa || AppLanguage.ar => '٫',
      AppLanguage.es || AppLanguage.de || AppLanguage.fr => ',',
      AppLanguage.en => '.',
    };
    return digits(text.replaceAll('.', sep));
  }

  String ffInt(int value) => digits(value.toString());

  /// Saturday-first week labels in the current language.
  List<String> get ffWeekLabels => [
    weekdaySat,
    weekdaySun,
    weekdayMon,
    weekdayTue,
    weekdayWed,
    weekdayThu,
    weekdayFri,
  ];

  /// Long date: Jalali for Persian (exact legacy formatJalali),
  /// Gregorian with localized month names otherwise.
  String ffDateLong(DateTime at) {
    if (language == AppLanguage.fa) return formatJalali(at);
    final months = switch (language) {
      AppLanguage.ar => const [
        'يناير',
        'فبراير',
        'مارس',
        'أبريل',
        'مايو',
        'يونيو',
        'يوليو',
        'أغسطس',
        'سبتمبر',
        'أكتوبر',
        'نوفمبر',
        'ديسمبر',
      ],
      AppLanguage.es => const [
        'enero',
        'febrero',
        'marzo',
        'abril',
        'mayo',
        'junio',
        'julio',
        'agosto',
        'septiembre',
        'octubre',
        'noviembre',
        'diciembre',
      ],
      AppLanguage.de => const [
        'Januar',
        'Februar',
        'März',
        'April',
        'Mai',
        'Juni',
        'Juli',
        'August',
        'September',
        'Oktober',
        'November',
        'Dezember',
      ],
      AppLanguage.fr => const [
        'janvier',
        'février',
        'mars',
        'avril',
        'mai',
        'juin',
        'juillet',
        'août',
        'septembre',
        'octobre',
        'novembre',
        'décembre',
      ],
      _ => const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ],
    };
    final month = months[at.month - 1];
    return switch (language) {
      AppLanguage.en => '$month ${at.day}, ${at.year}',
      AppLanguage.ar => '${ffInt(at.day)} $month ${ffInt(at.year)}',
      AppLanguage.es => '${at.day} de $month de ${at.year}',
      AppLanguage.de => '${at.day}. $month ${at.year}',
      _ => '${at.day} $month ${at.year}',
    };
  }

  /// Day-of-month chart label: Jalali day for Persian, Gregorian
  /// day otherwise, in locale digits.
  String ffDayLabel(DateTime at) => language == AppLanguage.fa
      ? formatJalali(at).split(' ').first
      : ffInt(at.day);

  /// Plant stage name by PlantStage index (0 seed … 4 blooming);
  /// the enum itself lives outside this migration's scope.
  String ffPlantStage(int index) => switch (index) {
    1 => ffStageSprout,
    2 => ffStageSapling,
    3 => ffStageGrowing,
    4 => ffStageBlooming,
    _ => ffStageSeed,
  };

  /// Display label for a canonical stored value (taxonomy, level,
  /// type, feedback, session title, quick-start snapshot). Unknown
  /// values (user-entered names) pass through unchanged.
  String ffStoredLabel(String stored) => switch (stored) {
    FfStored.taxChest => ffTaxChest,
    FfStored.taxBack => ffTaxBack,
    FfStored.taxLegs => ffTaxLegs,
    FfStored.taxShoulders => ffTaxShoulders,
    FfStored.taxBiceps => ffTaxBiceps,
    FfStored.taxTriceps => ffTaxTriceps,
    FfStored.taxAbs => ffTaxAbs,
    FfStored.taxGlutes => ffTaxGlutes,
    FfStored.taxCalves => ffTaxCalves,
    FfStored.taxForearms => ffTaxForearms,
    FfStored.taxFullBody => ffTaxFullBody,
    FfStored.taxCardio => ffTaxCardio,
    FfStored.taxBarbell => ffTaxBarbell,
    FfStored.taxDumbbell => ffTaxDumbbell,
    FfStored.taxCable => ffTaxCable,
    FfStored.taxMachine => ffTaxMachine,
    FfStored.taxBodyweight => ffTaxBodyweight,
    FfStored.taxBand => ffTaxBand,
    FfStored.taxKettlebell => ffTaxKettlebell,
    FfStored.levelBeginner => ffTaxBeginner,
    FfStored.levelIntermediate => ffTaxIntermediate,
    FfStored.levelAdvanced => ffTaxAdvanced,
    FfStored.typeCompound => ffTaxCompound,
    FfStored.typeIsolation => ffTaxIsolation,
    FfStored.typeWarmup => ffTaxWarmup,
    FfStored.typeCooldown => ffTaxCooldown,
    FfStored.feedbackEasy => ffFitnessFeedbackEasy,
    FfStored.feedbackOk => ffFitnessFeedbackOk,
    FfStored.feedbackHard => ffFitnessFeedbackHard,
    FfStored.sessionA => ffFitnessSessionA,
    FfStored.sessionB => ffFitnessSessionB,
    FfStored.quickStart => ffFitnessQuickStart,
    _ => stored,
  };
  String get ffPomoPresetClassic => _ff(language, 'ffPomoPresetClassic');
  String get ffPomoPresetDeep => _ff(language, 'ffPomoPresetDeep');
  String get ffPomoPresetGentle => _ff(language, 'ffPomoPresetGentle');
  String get ffPomoPresetCustom => _ff(language, 'ffPomoPresetCustom');
  String get ffPomoInterruption => _ff(language, 'ffPomoInterruption');
  String get ffPomoInterruptionInternal =>
      _ff(language, 'ffPomoInterruptionInternal');
  String get ffPomoInterruptionExternal =>
      _ff(language, 'ffPomoInterruptionExternal');
  String get ffPomoInterruptionHint => _ff(language, 'ffPomoInterruptionHint');
  String get ffPomoInterruptionSaved =>
      _ff(language, 'ffPomoInterruptionSaved');
  String get ffPomoInterruptionsThis =>
      _ff(language, 'ffPomoInterruptionsThis');
  String get ffPomoVoid => _ff(language, 'ffPomoVoid');
  String get ffPomoVoidTitle => _ff(language, 'ffPomoVoidTitle');
  String get ffPomoVoidBody => _ff(language, 'ffPomoVoidBody');
  String get ffPomoVoidInterruption => _ff(language, 'ffPomoVoidInterruption');
  String get ffPomoVoidWrongTask => _ff(language, 'ffPomoVoidWrongTask');
  String get ffPomoVoidTired => _ff(language, 'ffPomoVoidTired');
  String get ffPomoVoidEmergency => _ff(language, 'ffPomoVoidEmergency');
  String get ffPomoVoidOther => _ff(language, 'ffPomoVoidOther');
  String get ffPomoStatusVoided => _ff(language, 'ffPomoStatusVoided');
  String get ffPomoReviewTitle => _ff(language, 'ffPomoReviewTitle');
  String get ffPomoReviewHint => _ff(language, 'ffPomoReviewHint');
  String get ffPomoReviewSave => _ff(language, 'ffPomoReviewSave');
  String get ffPomoBreakGuideShort => _ff(language, 'ffPomoBreakGuideShort');
  String get ffPomoBreakGuideLong => _ff(language, 'ffPomoBreakGuideLong');
  String ffPomoEstimateVsActual(String x, String y) => _ff(
    language,
    'ffPomoEstimateVsActual',
  ).replaceAll('{x}', x).replaceAll('{y}', y);
  String get ffPomoEstimateSet => _ff(language, 'ffPomoEstimateSet');
  String get ffPomoShouldSplit => _ff(language, 'ffPomoShouldSplit');
  String get ffPomoStrict => _ff(language, 'ffPomoStrict');
  String get ffPomoStrictNote => _ff(language, 'ffPomoStrictNote');
  String get ffPomoLeftApp => _ff(language, 'ffPomoLeftApp');
  String get ffPomoVibrate => _ff(language, 'ffPomoVibrate');
  String get ffPomoStatsMonth => _ff(language, 'ffPomoStatsMonth');
  String get ffPomoCompletionRate => _ff(language, 'ffPomoCompletionRate');
  String get ffPomoVoidedCount => _ff(language, 'ffPomoVoidedCount');
  String get ffPomoInterruptionsTotal =>
      _ff(language, 'ffPomoInterruptionsTotal');
  String get ffPomoBestHour => _ff(language, 'ffPomoBestHour');
  String get ffPomoPerTask => _ff(language, 'ffPomoPerTask');
  String get ffPomoRecentInterruptions =>
      _ff(language, 'ffPomoRecentInterruptions');
  String get ffPomoNoInterruptions => _ff(language, 'ffPomoNoInterruptions');
  String get ffPomoNoteLabel => _ff(language, 'ffPomoNoteLabel');
  String get ffPomoAddNote => _ff(language, 'ffPomoAddNote');
  String ffPomoCycleDots(String x, String y) => _ff(
    language,
    'ffPomoCycleDots',
  ).replaceAll('{x}', x).replaceAll('{y}', y);

  // Pomodoro purpose (standalone timer, schema v14).
  String get ffPomodoroWord => _ff(language, 'ffPomodoroWord');
  String get ffPomoPurposeTitle => _ff(language, 'ffPomoPurposeTitle');
  String get ffPomoPurposeSubtitle => _ff(language, 'ffPomoPurposeSubtitle');
  String get ffPomoPurposeFocus => _ff(language, 'ffPomoPurposeFocus');
  String get ffPomoPurposeStudy => _ff(language, 'ffPomoPurposeStudy');
  String get ffPomoPurposeWork => _ff(language, 'ffPomoPurposeWork');
  String get ffPomoPurposeExercise => _ff(language, 'ffPomoPurposeExercise');
  String get ffPomoPurposeReading => _ff(language, 'ffPomoPurposeReading');
  String get ffPomoPurposeWriting => _ff(language, 'ffPomoPurposeWriting');
  String get ffPomoPurposeLanguage => _ff(language, 'ffPomoPurposeLanguage');
  String get ffPomoPurposeMusic => _ff(language, 'ffPomoPurposeMusic');
  String get ffPomoPurposeMeditation =>
      _ff(language, 'ffPomoPurposeMeditation');
  String get ffPomoPurposeCustom => _ff(language, 'ffPomoPurposeCustom');
  String get ffPomoPurposeAll => _ff(language, 'ffPomoPurposeAll');
  String get ffPomoPurposeCustomTitle =>
      _ff(language, 'ffPomoPurposeCustomTitle');
  String get ffPomoPurposeCustomHint =>
      _ff(language, 'ffPomoPurposeCustomHint');
  String ffPomoPurposeCurrent(String x) =>
      _ff(language, 'ffPomoPurposeCurrent').replaceAll('{x}', x);
  String get ffPomoPurposeStats => _ff(language, 'ffPomoPurposeStats');
  String get ffPomoPurposeNoSessions =>
      _ff(language, 'ffPomoPurposeNoSessions');

  /// Display label for a stored purpose; a custom purpose shows
  /// the user's own label (falling back to the generic custom
  /// word when no label was typed).
  String ffPurposeLabel(PomodoroPurpose purpose, [String? customLabel]) =>
      switch (purpose) {
        PomodoroPurpose.focus => ffPomoPurposeFocus,
        PomodoroPurpose.study => ffPomoPurposeStudy,
        PomodoroPurpose.work => ffPomoPurposeWork,
        PomodoroPurpose.exercise => ffPomoPurposeExercise,
        PomodoroPurpose.reading => ffPomoPurposeReading,
        PomodoroPurpose.writing => ffPomoPurposeWriting,
        PomodoroPurpose.language => ffPomoPurposeLanguage,
        PomodoroPurpose.music => ffPomoPurposeMusic,
        PomodoroPurpose.meditation => ffPomoPurposeMeditation,
        PomodoroPurpose.custom =>
          (customLabel == null || customLabel.trim().isEmpty)
              ? ffPomoPurposeCustom
              : customLabel.trim(),
      };
}

/// Canonical stored values. These strings are written to the
/// database (taxonomy, level, type, feedback, session titles,
/// routine-name snapshot) and must never change with UI language;
/// only their display label is localized.
abstract final class FfStored {
  static const taxChest = 'سینه';
  static const taxBack = 'پشت';
  static const taxLegs = 'پا';
  static const taxShoulders = 'شانه';
  static const taxBiceps = 'جلو بازو';
  static const taxTriceps = 'پشت بازو';
  static const taxAbs = 'شکم';
  static const taxGlutes = 'سرینی';
  static const taxCalves = 'ساق';
  static const taxForearms = 'ساعد';
  static const taxFullBody = 'کل بدن';
  static const taxCardio = 'کاردیو';
  static const taxBarbell = 'هالتر';
  static const taxDumbbell = 'دمبل';
  static const taxCable = 'سیم‌کش';
  static const taxMachine = 'دستگاه';
  static const taxBodyweight = 'وزن بدن';
  static const taxBand = 'کش';
  static const taxKettlebell = 'کتل‌بل';
  static const levelBeginner = 'مبتدی';
  static const levelIntermediate = 'متوسط';
  static const levelAdvanced = 'پیشرفته';
  static const typeCompound = 'مرکب';
  static const typeIsolation = 'ایزوله';
  static const typeWarmup = 'گرم‌کردن';
  static const typeCooldown = 'سردکردن';
  static const feedbackEasy = 'آسان';
  static const feedbackOk = 'مناسب';
  static const feedbackHard = 'سخت';
  static const sessionA = 'جلسه A';
  static const sessionB = 'جلسه B';
  static const quickStart = 'شروع سریع';
}

String _ff(AppLanguage l, String k) => _t[k]?[l] ?? _t[k]?[AppLanguage.en] ?? k;

const _t = <String, Map<AppLanguage, String>>{
  'ffAlarmRingingBreakBody': {
    AppLanguage.fa: 'باغت آماده‌ست؛ هر وقت خواستی برگرد سر کارت.',
    AppLanguage.en:
        'Your garden is ready; come back to your work whenever you like.',
    AppLanguage.ar: 'حديقتك جاهزة؛ عُد إلى عملك متى شئت.',
    AppLanguage.es: 'Tu jardín está listo; vuelve a tu trabajo cuando quieras.',
    AppLanguage.de:
        'Dein Garten ist bereit; komm zurück an deine Arbeit, wann du magst.',
    AppLanguage.fr:
        'Ton jardin est prêt ; reviens à ton travail quand tu veux.',
  },
  'ffAlarmRingingBreakTitle': {
    AppLanguage.fa: 'استراحت تموم شد',
    AppLanguage.en: 'Break is over',
    AppLanguage.ar: 'انتهت الاستراحة',
    AppLanguage.es: 'Se acabó el descanso',
    AppLanguage.de: 'Die Pause ist vorbei',
    AppLanguage.fr: 'La pause est terminée',
  },
  'ffAlarmRingingDismiss': {
    AppLanguage.fa: 'قطع زنگ',
    AppLanguage.en: 'Stop the alarm',
    AppLanguage.ar: 'إيقاف المنبّه',
    AppLanguage.es: 'Detener la alarma',
    AppLanguage.de: 'Alarm stoppen',
    AppLanguage.fr: 'Arrêter l\'alarme',
  },
  'ffAlarmRingingFocusBody': {
    AppLanguage.fa: 'تمرکزت تموم شد؛ یه نفس عمیق، بعد استراحت کن.',
    AppLanguage.en: 'Your focus is done; take a deep breath, then rest.',
    AppLanguage.ar: 'انتهى تركيزك؛ خذ نفسًا عميقًا ثم استرح.',
    AppLanguage.es: 'Tu concentración terminó; respira hondo y luego descansa.',
    AppLanguage.de:
        'Dein Fokus ist geschafft; atme tief durch und ruh dich dann aus.',
    AppLanguage.fr:
        'Ta concentration est terminée ; respire profondément, puis repose-toi.',
  },
  'ffAlarmRingingFocusTitle': {
    AppLanguage.fa: 'رود به استراحت رسید',
    AppLanguage.en: 'The river reached the break',
    AppLanguage.ar: 'وصل النهر إلى الاستراحة',
    AppLanguage.es: 'El río llegó al descanso',
    AppLanguage.de: 'Der Fluss hat die Pause erreicht',
    AppLanguage.fr: 'La rivière est arrivée à la pause',
  },
  'ffAlarmRingingSnooze': {
    AppLanguage.fa: '۵ دقیقه دیگر',
    AppLanguage.en: '5 more minutes',
    AppLanguage.ar: '٥ دقائق أخرى',
    AppLanguage.es: '5 minutos más',
    AppLanguage.de: 'Noch 5 Minuten',
    AppLanguage.fr: 'Encore 5 minutes',
  },
  'ffAlarmRingingSnoozeBody': {
    AppLanguage.fa: '۵ دقیقه گذشت؛ هر وقت آماده بودی ادامه بده.',
    AppLanguage.en: '5 minutes passed; continue whenever you\'re ready.',
    AppLanguage.ar: 'مرّت ٥ دقائق؛ تابع متى كنت جاهزًا.',
    AppLanguage.es: 'Pasaron 5 minutos; continúa cuando estés listo.',
    AppLanguage.de:
        '5 Minuten sind vorbei; mach weiter, sobald du bereit bist.',
    AppLanguage.fr: '5 minutes sont passées ; continue quand tu es prêt.',
  },
  'ffAlarmRingingSnoozeTitle': {
    AppLanguage.fa: 'باغت منتظرته',
    AppLanguage.en: 'Your garden is waiting for you',
    AppLanguage.ar: 'حديقتك بانتظارك',
    AppLanguage.es: 'Tu jardín te está esperando',
    AppLanguage.de: 'Dein Garten wartet auf dich',
    AppLanguage.fr: 'Ton jardin t\'attend',
  },
  'ffAlarmRingingStartBreak': {
    AppLanguage.fa: 'شروع استراحت',
    AppLanguage.en: 'Start break',
    AppLanguage.ar: 'بدء الاستراحة',
    AppLanguage.es: 'Iniciar descanso',
    AppLanguage.de: 'Pause starten',
    AppLanguage.fr: 'Commencer la pause',
  },
  'ffCancel': {
    AppLanguage.fa: 'لغو',
    AppLanguage.en: 'Cancel',
    AppLanguage.ar: 'إلغاء',
    AppLanguage.es: 'Cancelar',
    AppLanguage.de: 'Abbrechen',
    AppLanguage.fr: 'Annuler',
  },
  'ffDelete': {
    AppLanguage.fa: 'حذف',
    AppLanguage.en: 'Delete',
    AppLanguage.ar: 'حذف',
    AppLanguage.es: 'Eliminar',
    AppLanguage.de: 'Löschen',
    AppLanguage.fr: 'Supprimer',
  },
  'ffFitnessActiveRoutine': {
    AppLanguage.fa: 'روتین فعال',
    AppLanguage.en: 'Active routine',
    AppLanguage.ar: 'الروتين النشط',
    AppLanguage.es: 'Rutina activa',
    AppLanguage.de: 'Aktive Routine',
    AppLanguage.fr: 'Routine active',
  },
  'ffFitnessAddExercise': {
    AppLanguage.fa: 'افزودن حرکت',
    AppLanguage.en: 'Add exercise',
    AppLanguage.ar: 'إضافة تمرين',
    AppLanguage.es: 'Añadir ejercicio',
    AppLanguage.de: 'Übung hinzufügen',
    AppLanguage.fr: 'Ajouter un exercice',
  },
  'ffFitnessCustomRoutineLabel': {
    AppLanguage.fa: 'روتین شخصی',
    AppLanguage.en: 'Custom routine',
    AppLanguage.ar: 'روتين شخصي',
    AppLanguage.es: 'Rutina personalizada',
    AppLanguage.de: 'Eigene Routine',
    AppLanguage.fr: 'Routine personnalisée',
  },
  'ffFitnessDeleteSessionTitle': {
    AppLanguage.fa: 'این جلسه حذف شود؟',
    AppLanguage.en: 'Delete this session?',
    AppLanguage.ar: 'حذف هذه الجلسة؟',
    AppLanguage.es: '¿Eliminar esta sesión?',
    AppLanguage.de: 'Diese Einheit löschen?',
    AppLanguage.fr: 'Supprimer cette séance ?',
  },
  'ffFitnessDuration': {
    AppLanguage.fa: 'مدت',
    AppLanguage.en: 'Duration',
    AppLanguage.ar: 'المدة',
    AppLanguage.es: 'Duración',
    AppLanguage.de: 'Dauer',
    AppLanguage.fr: 'Durée',
  },
  'ffFitnessEquipmentLabel': {
    AppLanguage.fa: 'تجهیزات',
    AppLanguage.en: 'Equipment',
    AppLanguage.ar: 'المعدات',
    AppLanguage.es: 'Equipo',
    AppLanguage.de: 'Geräte',
    AppLanguage.fr: 'Équipement',
  },
  'ffFitnessExerciseCount': {
    AppLanguage.fa: 'حرکت در بانک',
    AppLanguage.en: 'exercises in the bank',
    AppLanguage.ar: 'تمرين في البنك',
    AppLanguage.es: 'ejercicios en el banco',
    AppLanguage.de: 'Übungen in der Datenbank',
    AppLanguage.fr: 'exercices dans la banque',
  },
  'ffFitnessFeedbackEasy': {
    AppLanguage.fa: 'آسان',
    AppLanguage.en: 'Easy',
    AppLanguage.ar: 'سهل',
    AppLanguage.es: 'Fácil',
    AppLanguage.de: 'Leicht',
    AppLanguage.fr: 'Facile',
  },
  'ffFitnessFeedbackHard': {
    AppLanguage.fa: 'سخت',
    AppLanguage.en: 'Hard',
    AppLanguage.ar: 'صعب',
    AppLanguage.es: 'Difícil',
    AppLanguage.de: 'Schwer',
    AppLanguage.fr: 'Difficile',
  },
  'ffFitnessFeedbackOk': {
    AppLanguage.fa: 'مناسب',
    AppLanguage.en: 'Just right',
    AppLanguage.ar: 'مناسب',
    AppLanguage.es: 'Adecuado',
    AppLanguage.de: 'Genau richtig',
    AppLanguage.fr: 'Adapté',
  },
  'ffFitnessFeedbackQuestion': {
    AppLanguage.fa: 'جلسه چطور بود؟',
    AppLanguage.en: 'How was the session?',
    AppLanguage.ar: 'كيف كانت الجلسة؟',
    AppLanguage.es: '¿Cómo fue la sesión?',
    AppLanguage.de: 'Wie war die Einheit?',
    AppLanguage.fr: 'Comment s\'est passée la séance ?',
  },
  'ffFitnessFinishSession': {
    AppLanguage.fa: 'پایان تمرین',
    AppLanguage.en: 'Finish workout',
    AppLanguage.ar: 'إنهاء التمرين',
    AppLanguage.es: 'Terminar entrenamiento',
    AppLanguage.de: 'Training beenden',
    AppLanguage.fr: 'Terminer l\'entraînement',
  },
  'ffFitnessFormTipsTitle': {
    AppLanguage.fa: 'نکات فرم',
    AppLanguage.en: 'Form tips',
    AppLanguage.ar: 'نصائح الأداء',
    AppLanguage.es: 'Consejos de técnica',
    AppLanguage.de: 'Technik-Tipps',
    AppLanguage.fr: 'Conseils de posture',
  },
  'ffFitnessHistory': {
    AppLanguage.fa: 'تاریخچه',
    AppLanguage.en: 'History',
    AppLanguage.ar: 'السجل',
    AppLanguage.es: 'Historial',
    AppLanguage.de: 'Verlauf',
    AppLanguage.fr: 'Historique',
  },
  'ffFitnessKg': {
    AppLanguage.fa: 'کیلوگرم',
    AppLanguage.en: 'kg',
    AppLanguage.ar: 'كيلوغرام',
    AppLanguage.es: 'kg',
    AppLanguage.de: 'kg',
    AppLanguage.fr: 'kg',
  },
  'ffFitnessLastTime': {
    AppLanguage.fa: 'دفعه قبل',
    AppLanguage.en: 'Last time',
    AppLanguage.ar: 'المرة الماضية',
    AppLanguage.es: 'La vez anterior',
    AppLanguage.de: 'Letztes Mal',
    AppLanguage.fr: 'La dernière fois',
  },
  'ffFitnessLevelLabel': {
    AppLanguage.fa: 'سطح',
    AppLanguage.en: 'Level',
    AppLanguage.ar: 'المستوى',
    AppLanguage.es: 'Nivel',
    AppLanguage.de: 'Level',
    AppLanguage.fr: 'Niveau',
  },
  'ffFitnessLibrary': {
    AppLanguage.fa: 'حرکت‌ها',
    AppLanguage.en: 'Exercises',
    AppLanguage.ar: 'التمارين',
    AppLanguage.es: 'Ejercicios',
    AppLanguage.de: 'Übungen',
    AppLanguage.fr: 'Exercices',
  },
  'ffFitnessLogSet': {
    AppLanguage.fa: 'ثبت ست',
    AppLanguage.en: 'Log set',
    AppLanguage.ar: 'تسجيل المجموعة',
    AppLanguage.es: 'Registrar serie',
    AppLanguage.de: 'Satz eintragen',
    AppLanguage.fr: 'Enregistrer la série',
  },
  'ffFitnessMedicalNote': {
    AppLanguage.fa:
        'این برنامه اطلاعات عمومی تناسب‌اندام است، نه توصیه پزشکی و نه جایگزین مربی حضوری.',
    AppLanguage.en:
        'This program is general fitness information, not medical advice and not a substitute for an in-person coach.',
    AppLanguage.ar:
        'هذا البرنامج معلومات عامة عن اللياقة، وليس نصيحة طبية ولا بديلًا عن مدرب حضوري.',
    AppLanguage.es:
        'Este programa es información general de fitness, no consejo médico ni sustituto de un entrenador presencial.',
    AppLanguage.de:
        'Dieses Programm ist allgemeine Fitness-Information, keine medizinische Beratung und kein Ersatz für einen Trainer vor Ort.',
    AppLanguage.fr:
        'Ce programme est une information générale sur la forme physique, pas un avis médical ni un substitut à un coach en personne.',
  },
  'ffFitnessMistakesTitle': {
    AppLanguage.fa: 'اشتباه‌های رایج',
    AppLanguage.en: 'Common mistakes',
    AppLanguage.ar: 'الأخطاء الشائعة',
    AppLanguage.es: 'Errores comunes',
    AppLanguage.de: 'Häufige Fehler',
    AppLanguage.fr: 'Erreurs fréquentes',
  },
  'ffFitnessMuscleLabel': {
    AppLanguage.fa: 'عضله',
    AppLanguage.en: 'Muscle',
    AppLanguage.ar: 'العضلة',
    AppLanguage.es: 'Músculo',
    AppLanguage.de: 'Muskel',
    AppLanguage.fr: 'Muscle',
  },
  'ffFitnessNewPr': {
    AppLanguage.fa: 'رکورد جدید!',
    AppLanguage.en: 'New record!',
    AppLanguage.ar: 'رقم قياسي جديد!',
    AppLanguage.es: '¡Nuevo récord!',
    AppLanguage.de: 'Neuer Rekord!',
    AppLanguage.fr: 'Nouveau record !',
  },
  'ffFitnessNewRoutine': {
    AppLanguage.fa: 'روتین جدید',
    AppLanguage.en: 'New routine',
    AppLanguage.ar: 'روتين جديد',
    AppLanguage.es: 'Nueva rutina',
    AppLanguage.de: 'Neue Routine',
    AppLanguage.fr: 'Nouvelle routine',
  },
  'ffFitnessNoExercises': {
    AppLanguage.fa: 'حرکتی پیدا نشد.',
    AppLanguage.en: 'No exercise found.',
    AppLanguage.ar: 'لم يتم العثور على تمرين.',
    AppLanguage.es: 'No se encontró ningún ejercicio.',
    AppLanguage.de: 'Keine Übung gefunden.',
    AppLanguage.fr: 'Aucun exercice trouvé.',
  },
  'ffFitnessNoLastTime': {
    AppLanguage.fa: 'اولین بار',
    AppLanguage.en: 'First time',
    AppLanguage.ar: 'أول مرة',
    AppLanguage.es: 'Primera vez',
    AppLanguage.de: 'Erstes Mal',
    AppLanguage.fr: 'Première fois',
  },
  'ffFitnessNoPr': {
    AppLanguage.fa: 'هنوز رکوردی ثبت نشده است.',
    AppLanguage.en: 'No record logged yet.',
    AppLanguage.ar: 'لا يوجد رقم قياسي مسجل بعد.',
    AppLanguage.es: 'Aún no hay récord registrado.',
    AppLanguage.de: 'Noch kein Rekord eingetragen.',
    AppLanguage.fr: 'Aucun record enregistré pour le moment.',
  },
  'ffFitnessNoRoutine': {
    AppLanguage.fa: 'هنوز روتینی انتخاب نکرده‌ای.',
    AppLanguage.en: 'You haven\'t chosen a routine yet.',
    AppLanguage.ar: 'لم تختر روتينًا بعد.',
    AppLanguage.es: 'Aún no has elegido una rutina.',
    AppLanguage.de: 'Du hast noch keine Routine gewählt.',
    AppLanguage.fr: 'Tu n\'as pas encore choisi de routine.',
  },
  'ffFitnessNoRoutineItems': {
    AppLanguage.fa: 'هنوز حرکتی انتخاب نشده است.',
    AppLanguage.en: 'No exercise chosen yet.',
    AppLanguage.ar: 'لم يتم اختيار تمرين بعد.',
    AppLanguage.es: 'Aún no se ha elegido ningún ejercicio.',
    AppLanguage.de: 'Noch keine Übung gewählt.',
    AppLanguage.fr: 'Aucun exercice choisi pour le moment.',
  },
  'ffFitnessNoSessions': {
    AppLanguage.fa: 'هنوز جلسه‌ای ثبت نشده است.',
    AppLanguage.en: 'No session logged yet.',
    AppLanguage.ar: 'لا توجد جلسة مسجلة بعد.',
    AppLanguage.es: 'Aún no hay sesiones registradas.',
    AppLanguage.de: 'Noch keine Einheit eingetragen.',
    AppLanguage.fr: 'Aucune séance enregistrée pour le moment.',
  },
  'ffFitnessOneRm': {
    AppLanguage.fa: '۱RM تخمینی',
    AppLanguage.en: 'Estimated 1RM',
    AppLanguage.ar: '١RM تقديري',
    AppLanguage.es: '1RM estimado',
    AppLanguage.de: 'Geschätztes 1RM',
    AppLanguage.fr: '1RM estimé',
  },
  'ffFitnessParqAllNo': {
    AppLanguage.fa:
        'به همه سؤال‌ها «خیر» جواب دادی — می‌توانی برنامه را شروع کنی.',
    AppLanguage.en:
        'You answered “No” to every question — you can start the program.',
    AppLanguage.ar: 'أجبت بـ«لا» عن كل الأسئلة — يمكنك بدء البرنامج.',
    AppLanguage.es:
        'Respondiste «No» a todas las preguntas: puedes empezar el programa.',
    AppLanguage.de:
        'Du hast alle Fragen mit „Nein“ beantwortet — du kannst mit dem Programm starten.',
    AppLanguage.fr:
        'Tu as répondu « Non » à toutes les questions — tu peux commencer le programme.',
  },
  'ffFitnessParqConsultedLabel': {
    AppLanguage.fa: 'با پزشک مشورت کرده‌ام.',
    AppLanguage.en: 'I have consulted a doctor.',
    AppLanguage.ar: 'لقد استشرت طبيبًا.',
    AppLanguage.es: 'He consultado a un médico.',
    AppLanguage.de: 'Ich habe einen Arzt konsultiert.',
    AppLanguage.fr: 'J\'ai consulté un médecin.',
  },
  'ffFitnessParqQ1': {
    AppLanguage.fa: 'هنگام فعالیت بدنی، درد قفسه سینه داشته‌ای؟',
    AppLanguage.en: 'Have you had chest pain during physical activity?',
    AppLanguage.ar: 'هل شعرت بألم في الصدر أثناء النشاط البدني؟',
    AppLanguage.es:
        '¿Has tenido dolor en el pecho durante la actividad física?',
    AppLanguage.de: 'Hattest du Brustschmerzen bei körperlicher Aktivität?',
    AppLanguage.fr:
        'As-tu eu des douleurs à la poitrine pendant l\'activité physique ?',
  },
  'ffFitnessParqQ2': {
    AppLanguage.fa: 'سرگیجه داشته‌ای یا غش کرده‌ای؟',
    AppLanguage.en: 'Have you felt dizzy or fainted?',
    AppLanguage.ar: 'هل شعرت بالدوار أو أُغمي عليك؟',
    AppLanguage.es: '¿Has tenido mareos o te has desmayado?',
    AppLanguage.de: 'War dir schwindelig oder bist du ohnmächtig geworden?',
    AppLanguage.fr: 'As-tu eu des vertiges ou perdu connaissance ?',
  },
  'ffFitnessParqQ3': {
    AppLanguage.fa: 'درد مفصل یا آسیب فعلی داری؟',
    AppLanguage.en: 'Do you have joint pain or a current injury?',
    AppLanguage.ar: 'هل لديك ألم في المفاصل أو إصابة حالية؟',
    AppLanguage.es: '¿Tienes dolor articular o una lesión actual?',
    AppLanguage.de: 'Hast du Gelenkschmerzen oder eine aktuelle Verletzung?',
    AppLanguage.fr:
        'As-tu des douleurs articulaires ou une blessure actuelle ?',
  },
  'ffFitnessParqQ4': {
    AppLanguage.fa: 'بیماری قلبی یا فشار خون داری؟',
    AppLanguage.en: 'Do you have heart disease or high blood pressure?',
    AppLanguage.ar: 'هل لديك مرض قلب أو ضغط دم مرتفع؟',
    AppLanguage.es: '¿Tienes enfermedad cardíaca o presión arterial alta?',
    AppLanguage.de: 'Hast du eine Herzerkrankung oder Bluthochdruck?',
    AppLanguage.fr: 'As-tu une maladie cardiaque ou de l\'hypertension ?',
  },
  'ffFitnessParqQ5': {
    AppLanguage.fa: 'باردار هستی؟',
    AppLanguage.en: 'Are you pregnant?',
    AppLanguage.ar: 'هل أنتِ حامل؟',
    AppLanguage.es: '¿Estás embarazada?',
    AppLanguage.de: 'Bist du schwanger?',
    AppLanguage.fr: 'Es-tu enceinte ?',
  },
  'ffFitnessParqQ6': {
    AppLanguage.fa: 'در ۶ ماه اخیر عمل جراحی داشته‌ای؟',
    AppLanguage.en: 'Have you had surgery in the last 6 months?',
    AppLanguage.ar: 'هل أجريت عملية جراحية في الأشهر الستة الأخيرة؟',
    AppLanguage.es: '¿Has tenido una cirugía en los últimos 6 meses?',
    AppLanguage.de: 'Hattest du in den letzten 6 Monaten eine Operation?',
    AppLanguage.fr: 'As-tu subi une opération au cours des 6 derniers mois ?',
  },
  'ffFitnessParqStart': {
    AppLanguage.fa: 'شروع برنامه',
    AppLanguage.en: 'Start program',
    AppLanguage.ar: 'بدء البرنامج',
    AppLanguage.es: 'Iniciar programa',
    AppLanguage.de: 'Programm starten',
    AppLanguage.fr: 'Commencer le programme',
  },
  'ffFitnessParqSubtitle': {
    AppLanguage.fa:
        'قبل از اولین برنامه، این سؤال‌ها را صادقانه جواب بده. این غربالگری جای معاینه پزشک را نمی‌گیرد.',
    AppLanguage.en:
        'Before your first program, answer these questions honestly. This screening does not replace a doctor\'s examination.',
    AppLanguage.ar:
        'قبل أول برنامج، أجب عن هذه الأسئلة بصدق. هذا الفحص لا يغني عن فحص الطبيب.',
    AppLanguage.es:
        'Antes de tu primer programa, responde estas preguntas con sinceridad. Esta evaluación no sustituye el examen de un médico.',
    AppLanguage.de:
        'Beantworte diese Fragen vor deinem ersten Programm ehrlich. Dieses Screening ersetzt keine ärztliche Untersuchung.',
    AppLanguage.fr:
        'Avant ton premier programme, réponds honnêtement à ces questions. Ce dépistage ne remplace pas l\'examen d\'un médecin.',
  },
  'ffFitnessParqTitle': {
    AppLanguage.fa: 'غربالگری سلامت (PAR-Q)',
    AppLanguage.en: 'Health screening (PAR-Q)',
    AppLanguage.ar: 'الفحص الصحي (PAR-Q)',
    AppLanguage.es: 'Evaluación de salud (PAR-Q)',
    AppLanguage.de: 'Gesundheits-Screening (PAR-Q)',
    AppLanguage.fr: 'Dépistage de santé (PAR-Q)',
  },
  'ffFitnessParqYesWarning': {
    AppLanguage.fa:
        'به یکی از سؤال‌ها «بله» جواب دادی. قبل از شروع برنامه، با پزشک مشورت کن و بعد تأیید کن که مشورت کرده‌ای.',
    AppLanguage.en:
        'You answered “Yes” to one of the questions. Before starting the program, consult a doctor and then confirm that you have.',
    AppLanguage.ar:
        'أجبت بـ«نعم» عن أحد الأسئلة. قبل بدء البرنامج، استشر طبيبًا ثم أكّد أنك فعلت.',
    AppLanguage.es:
        'Respondiste «Sí» a una de las preguntas. Antes de empezar el programa, consulta a un médico y luego confirma que lo hiciste.',
    AppLanguage.de:
        'Du hast eine Frage mit „Ja“ beantwortet. Konsultiere vor Programmstart einen Arzt und bestätige das dann.',
    AppLanguage.fr:
        'Tu as répondu « Oui » à l\'une des questions. Avant de commencer le programme, consulte un médecin puis confirme que tu l\'as fait.',
  },
  'ffFitnessPrTitle': {
    AppLanguage.fa: 'رکوردهای شخصی',
    AppLanguage.en: 'Personal records',
    AppLanguage.ar: 'الأرقام القياسية الشخصية',
    AppLanguage.es: 'Récords personales',
    AppLanguage.de: 'Persönliche Rekorde',
    AppLanguage.fr: 'Records personnels',
  },
  'ffFitnessQuickStart': {
    AppLanguage.fa: 'شروع سریع',
    AppLanguage.en: 'Quick start',
    AppLanguage.ar: 'بدء سريع',
    AppLanguage.es: 'Inicio rápido',
    AppLanguage.de: 'Schnellstart',
    AppLanguage.fr: 'Démarrage rapide',
  },
  'ffFitnessRepsLabel': {
    AppLanguage.fa: 'تکرار',
    AppLanguage.en: 'Reps',
    AppLanguage.ar: 'التكرارات',
    AppLanguage.es: 'Repeticiones',
    AppLanguage.de: 'Wiederholungen',
    AppLanguage.fr: 'Répétitions',
  },
  'ffFitnessRepsShort': {
    AppLanguage.fa: 'تکرار',
    AppLanguage.en: 'reps',
    AppLanguage.ar: 'تكرار',
    AppLanguage.es: 'repeticiones',
    AppLanguage.de: 'Wdh.',
    AppLanguage.fr: 'répétitions',
  },
  'ffFitnessRestShort': {
    AppLanguage.fa: 'استراحت',
    AppLanguage.en: 'Rest',
    AppLanguage.ar: 'الراحة',
    AppLanguage.es: 'Descanso',
    AppLanguage.de: 'Pause',
    AppLanguage.fr: 'Repos',
  },
  'ffFitnessRestSkip': {
    AppLanguage.fa: 'رد کردن',
    AppLanguage.en: 'Skip',
    AppLanguage.ar: 'تخطي',
    AppLanguage.es: 'Saltar',
    AppLanguage.de: 'Überspringen',
    AppLanguage.fr: 'Passer',
  },
  'ffFitnessRestTitle': {
    AppLanguage.fa: 'استراحت',
    AppLanguage.en: 'Rest',
    AppLanguage.ar: 'الراحة',
    AppLanguage.es: 'Descanso',
    AppLanguage.de: 'Pause',
    AppLanguage.fr: 'Repos',
  },
  'ffFitnessRoutineNameHint': {
    AppLanguage.fa: 'مثلاً فول‌بادی A',
    AppLanguage.en: 'e.g. Full body A',
    AppLanguage.ar: 'مثلًا الجسم الكامل A',
    AppLanguage.es: 'p. ej. Cuerpo completo A',
    AppLanguage.de: 'z. B. Ganzkörper A',
    AppLanguage.fr: 'ex. Corps entier A',
  },
  'ffFitnessRoutineNameLabel': {
    AppLanguage.fa: 'نام روتین',
    AppLanguage.en: 'Routine name',
    AppLanguage.ar: 'اسم الروتين',
    AppLanguage.es: 'Nombre de la rutina',
    AppLanguage.de: 'Name der Routine',
    AppLanguage.fr: 'Nom de la routine',
  },
  'ffFitnessRoutineSaved': {
    AppLanguage.fa: 'روتین ذخیره شد.',
    AppLanguage.en: 'Routine saved.',
    AppLanguage.ar: 'تم حفظ الروتين.',
    AppLanguage.es: 'Rutina guardada.',
    AppLanguage.de: 'Routine gespeichert.',
    AppLanguage.fr: 'Routine enregistrée.',
  },
  'ffFitnessRoutines': {
    AppLanguage.fa: 'روتین‌ها',
    AppLanguage.en: 'Routines',
    AppLanguage.ar: 'الروتينات',
    AppLanguage.es: 'Rutinas',
    AppLanguage.de: 'Routinen',
    AppLanguage.fr: 'Routines',
  },
  'ffFitnessRpeLabel': {
    AppLanguage.fa: 'سختی (۱–۱۰، اختیاری)',
    AppLanguage.en: 'Difficulty (1–10, optional)',
    AppLanguage.ar: 'الصعوبة (١–١٠، اختياري)',
    AppLanguage.es: 'Dificultad (1–10, opcional)',
    AppLanguage.de: 'Schwierigkeit (1–10, optional)',
    AppLanguage.fr: 'Difficulté (1–10, optionnel)',
  },
  'ffFitnessSearchHint': {
    AppLanguage.fa: 'جستجوی حرکت…',
    AppLanguage.en: 'Search exercises…',
    AppLanguage.ar: 'البحث عن تمرين…',
    AppLanguage.es: 'Buscar ejercicios…',
    AppLanguage.de: 'Übungen suchen…',
    AppLanguage.fr: 'Rechercher un exercice…',
  },
  'ffFitnessSecondsShort': {
    AppLanguage.fa: 'ثانیه',
    AppLanguage.en: 'seconds',
    AppLanguage.ar: 'ثانية',
    AppLanguage.es: 'segundos',
    AppLanguage.de: 'Sekunden',
    AppLanguage.fr: 'secondes',
  },
  'ffFitnessSessionA': {
    AppLanguage.fa: 'جلسه A',
    AppLanguage.en: 'Session A',
    AppLanguage.ar: 'الجلسة A',
    AppLanguage.es: 'Sesión A',
    AppLanguage.de: 'Einheit A',
    AppLanguage.fr: 'Séance A',
  },
  'ffFitnessSessionB': {
    AppLanguage.fa: 'جلسه B',
    AppLanguage.en: 'Session B',
    AppLanguage.ar: 'الجلسة B',
    AppLanguage.es: 'Sesión B',
    AppLanguage.de: 'Einheit B',
    AppLanguage.fr: 'Séance B',
  },
  'ffFitnessSessionFinished': {
    AppLanguage.fa: 'تمرین تمام شد.',
    AppLanguage.en: 'Workout finished.',
    AppLanguage.ar: 'انتهى التمرين.',
    AppLanguage.es: 'Entrenamiento terminado.',
    AppLanguage.de: 'Training beendet.',
    AppLanguage.fr: 'Entraînement terminé.',
  },
  'ffFitnessSessionSummary': {
    AppLanguage.fa: 'خلاصه جلسه',
    AppLanguage.en: 'Session summary',
    AppLanguage.ar: 'ملخص الجلسة',
    AppLanguage.es: 'Resumen de la sesión',
    AppLanguage.de: 'Zusammenfassung der Einheit',
    AppLanguage.fr: 'Résumé de la séance',
  },
  'ffFitnessSetActive': {
    AppLanguage.fa: 'فعال‌کردن',
    AppLanguage.en: 'Activate',
    AppLanguage.ar: 'تفعيل',
    AppLanguage.es: 'Activar',
    AppLanguage.de: 'Aktivieren',
    AppLanguage.fr: 'Activer',
  },
  'ffFitnessSetsLabel': {
    AppLanguage.fa: 'ست',
    AppLanguage.en: 'Sets',
    AppLanguage.ar: 'المجموعات',
    AppLanguage.es: 'Series',
    AppLanguage.de: 'Sätze',
    AppLanguage.fr: 'Séries',
  },
  'ffFitnessStartLight': {
    AppLanguage.fa: 'با وزنه‌ای شروع کن که ۱۰–۱۲ تکرار با فرم درست ممکن باشد.',
    AppLanguage.en:
        'Start with a weight that allows 10–12 reps with correct form.',
    AppLanguage.ar: 'ابدأ بوزن يسمح بـ١٠–١٢ تكرارًا بأداء صحيح.',
    AppLanguage.es:
        'Empieza con un peso que permita 10–12 repeticiones con técnica correcta.',
    AppLanguage.de:
        'Beginne mit einem Gewicht, das 10–12 Wiederholungen mit korrekter Form erlaubt.',
    AppLanguage.fr:
        'Commence avec un poids qui permet 10 à 12 répétitions avec une forme correcte.',
  },
  'ffFitnessStartSession': {
    AppLanguage.fa: 'شروع تمرین',
    AppLanguage.en: 'Start workout',
    AppLanguage.ar: 'بدء التمرين',
    AppLanguage.es: 'Iniciar entrenamiento',
    AppLanguage.de: 'Training starten',
    AppLanguage.fr: 'Commencer l\'entraînement',
  },
  'ffFitnessStepsTitle': {
    AppLanguage.fa: 'اجرا',
    AppLanguage.en: 'Execution',
    AppLanguage.ar: 'التنفيذ',
    AppLanguage.es: 'Ejecución',
    AppLanguage.de: 'Ausführung',
    AppLanguage.fr: 'Exécution',
  },
  'ffFitnessStopRulesBody': {
    AppLanguage.fa:
        'درد تیز مفصل، درد قفسه سینه، سرگیجه یا تنگی نفس غیرعادی = تمرین را متوقف کن و به پزشک مراجعه کن.',
    AppLanguage.en:
        'Sharp joint pain, chest pain, dizziness or unusual shortness of breath = stop the workout and see a doctor.',
    AppLanguage.ar:
        'ألم حاد في المفصل، ألم في الصدر، دوار أو ضيق نفس غير معتاد = أوقف التمرين وراجع طبيبًا.',
    AppLanguage.es:
        'Dolor articular agudo, dolor en el pecho, mareos o falta de aire inusual = detén el entrenamiento y acude a un médico.',
    AppLanguage.de:
        'Stechender Gelenkschmerz, Brustschmerz, Schwindel oder ungewöhnliche Atemnot = Training stoppen und einen Arzt aufsuchen.',
    AppLanguage.fr:
        'Douleur articulaire vive, douleur à la poitrine, vertiges ou essoufflement inhabituel = arrête l\'entraînement et consulte un médecin.',
  },
  'ffFitnessStopRulesTitle': {
    AppLanguage.fa: 'قوانین توقف',
    AppLanguage.en: 'Stop rules',
    AppLanguage.ar: 'قواعد التوقف',
    AppLanguage.es: 'Reglas de parada',
    AppLanguage.de: 'Stopp-Regeln',
    AppLanguage.fr: 'Règles d\'arrêt',
  },
  'ffFitnessStreakLabel': {
    AppLanguage.fa: 'روز پشت سر هم',
    AppLanguage.en: 'day streak',
    AppLanguage.ar: 'يوم متتالٍ',
    AppLanguage.es: 'días seguidos',
    AppLanguage.de: 'Tage in Folge',
    AppLanguage.fr: 'jours de suite',
  },
  'ffFitnessTemplateLabel': {
    AppLanguage.fa: 'قالب آماده',
    AppLanguage.en: 'Ready template',
    AppLanguage.ar: 'قالب جاهز',
    AppLanguage.es: 'Plantilla lista',
    AppLanguage.de: 'Fertige Vorlage',
    AppLanguage.fr: 'Modèle prêt',
  },
  'ffFitnessToday': {
    AppLanguage.fa: 'امروز',
    AppLanguage.en: 'Today',
    AppLanguage.ar: 'اليوم',
    AppLanguage.es: 'Hoy',
    AppLanguage.de: 'Heute',
    AppLanguage.fr: 'Aujourd\'hui',
  },
  'ffFitnessTypeLabel': {
    AppLanguage.fa: 'نوع',
    AppLanguage.en: 'Type',
    AppLanguage.ar: 'النوع',
    AppLanguage.es: 'Tipo',
    AppLanguage.de: 'Typ',
    AppLanguage.fr: 'Type',
  },
  'ffFitnessVolume': {
    AppLanguage.fa: 'حجم کل',
    AppLanguage.en: 'Total volume',
    AppLanguage.ar: 'الحجم الكلي',
    AppLanguage.es: 'Volumen total',
    AppLanguage.de: 'Gesamtvolumen',
    AppLanguage.fr: 'Volume total',
  },
  'ffFitnessWarmupBody': {
    AppLanguage.fa:
        '۵ دقیقه حرکت سبک + ۱–۲ ست سبک از اولین حرکت. کشش ایستا قبل از تمرین توصیه نمی‌شود.',
    AppLanguage.en:
        '5 minutes of light movement + 1–2 light sets of the first exercise. Static stretching before the workout is not recommended.',
    AppLanguage.ar:
        '٥ دقائق حركة خفيفة + ١–٢ مجموعة خفيفة من أول تمرين. لا يُنصح بالإطالة الثابتة قبل التمرين.',
    AppLanguage.es:
        '5 minutos de movimiento ligero + 1–2 series ligeras del primer ejercicio. No se recomienda estiramiento estático antes de entrenar.',
    AppLanguage.de:
        '5 Minuten leichte Bewegung + 1–2 leichte Sätze der ersten Übung. Statisches Dehnen vor dem Training wird nicht empfohlen.',
    AppLanguage.fr:
        '5 minutes de mouvement léger + 1 à 2 séries légères du premier exercice. Les étirements statiques avant l\'entraînement ne sont pas recommandés.',
  },
  'ffFitnessWarmupSet': {
    AppLanguage.fa: 'ست گرم‌کردن',
    AppLanguage.en: 'Warm-up set',
    AppLanguage.ar: 'مجموعة إحماء',
    AppLanguage.es: 'Serie de calentamiento',
    AppLanguage.de: 'Aufwärmsatz',
    AppLanguage.fr: 'Série d\'échauffement',
  },
  'ffFitnessWarmupTitle': {
    AppLanguage.fa: 'گرم‌کردن',
    AppLanguage.en: 'Warm-up',
    AppLanguage.ar: 'الإحماء',
    AppLanguage.es: 'Calentamiento',
    AppLanguage.de: 'Aufwärmen',
    AppLanguage.fr: 'Échauffement',
  },
  'ffFitnessWeightLabel': {
    AppLanguage.fa: 'وزن (کیلوگرم)',
    AppLanguage.en: 'Weight (kg)',
    AppLanguage.ar: 'الوزن (كيلوغرام)',
    AppLanguage.es: 'Peso (kg)',
    AppLanguage.de: 'Gewicht (kg)',
    AppLanguage.fr: 'Poids (kg)',
  },
  'ffFocusAddFiveMinutes': {
    AppLanguage.fa: '+۵ دقیقه',
    AppLanguage.en: '+5 minutes',
    AppLanguage.ar: '+٥ دقائق',
    AppLanguage.es: '+5 minutos',
    AppLanguage.de: '+5 Minuten',
    AppLanguage.fr: '+5 minutes',
  },
  'ffFocusBestDay': {
    AppLanguage.fa: 'بهترین روز (دقیقه)',
    AppLanguage.en: 'Best day (minutes)',
    AppLanguage.ar: 'أفضل يوم (دقائق)',
    AppLanguage.es: 'Mejor día (minutos)',
    AppLanguage.de: 'Bester Tag (Minuten)',
    AppLanguage.fr: 'Meilleur jour (minutes)',
  },
  'ffFocusCycleLabel': {
    AppLanguage.fa: 'جلسه',
    AppLanguage.en: 'Session',
    AppLanguage.ar: 'الجلسة',
    AppLanguage.es: 'Sesión',
    AppLanguage.de: 'Einheit',
    AppLanguage.fr: 'Séance',
  },
  'ffFocusCycleOf': {
    AppLanguage.fa: 'از',
    AppLanguage.en: 'of',
    AppLanguage.ar: 'من',
    AppLanguage.es: 'de',
    AppLanguage.de: 'von',
    AppLanguage.fr: 'sur',
  },
  'ffFocusDailyGoal': {
    AppLanguage.fa: 'هدف روزانه:',
    AppLanguage.en: 'Daily goal:',
    AppLanguage.ar: 'الهدف اليومي:',
    AppLanguage.es: 'Objetivo diario:',
    AppLanguage.de: 'Tagesziel:',
    AppLanguage.fr: 'Objectif quotidien :',
  },
  'ffFocusDaysUnit': {
    AppLanguage.fa: 'روز',
    AppLanguage.en: 'days',
    AppLanguage.ar: 'يوم',
    AppLanguage.es: 'días',
    AppLanguage.de: 'Tage',
    AppLanguage.fr: 'jours',
  },
  'ffFocusEstimatedFinish': {
    AppLanguage.fa: 'پایان حدودی:',
    AppLanguage.en: 'Estimated finish:',
    AppLanguage.ar: 'الانتهاء التقريبي:',
    AppLanguage.es: 'Fin estimado:',
    AppLanguage.de: 'Voraussichtliches Ende:',
    AppLanguage.fr: 'Fin estimée :',
  },
  'ffFocusFinishEarly': {
    AppLanguage.fa: 'پایان زودهنگام',
    AppLanguage.en: 'Finish early',
    AppLanguage.ar: 'الإنهاء المبكر',
    AppLanguage.es: 'Terminar antes',
    AppLanguage.de: 'Früher beenden',
    AppLanguage.fr: 'Terminer plus tôt',
  },
  'ffFocusFinishEarlyBody': {
    AppLanguage.fa:
        'دقیقه‌های واقعی تمرکز ثبت می‌شوند و جلسه «نیمه‌تمام» محسوب می‌شود.',
    AppLanguage.en:
        'Your real Pomodoro minutes are logged and the session counts as “partial”.',
    AppLanguage.ar: 'تُسجَّل دقائق تركيزك الحقيقية وتُحسب الجلسة «جزئية».',
    AppLanguage.es:
        'Tus minutos reales de concentración se registran y la sesión cuenta como «parcial».',
    AppLanguage.de:
        'Deine echten Fokus-Minuten werden eingetragen und die Einheit zählt als „teilweise“.',
    AppLanguage.fr:
        'Tes vraies minutes de Pomodoro sont enregistrées et la séance compte comme « partielle ».',
  },
  'ffFocusFinishEarlyTitle': {
    AppLanguage.fa: 'پایان زودهنگام جلسه؟',
    AppLanguage.en: 'Finish the session early?',
    AppLanguage.ar: 'إنهاء الجلسة مبكرًا؟',
    AppLanguage.es: '¿Terminar la sesión antes?',
    AppLanguage.de: 'Einheit früher beenden?',
    AppLanguage.fr: 'Terminer la séance plus tôt ?',
  },
  'ffFocusFlowBudgetLabel': {
    AppLanguage.fa: 'بودجه استراحت',
    AppLanguage.en: 'Break budget',
    AppLanguage.ar: 'ميزانية الاستراحة',
    AppLanguage.es: 'Presupuesto de descanso',
    AppLanguage.de: 'Pausenbudget',
    AppLanguage.fr: 'Budget de pause',
  },
  'ffFocusHistory': {
    AppLanguage.fa: 'تاریخچه',
    AppLanguage.en: 'History',
    AppLanguage.ar: 'السجل',
    AppLanguage.es: 'Historial',
    AppLanguage.de: 'Verlauf',
    AppLanguage.fr: 'Historique',
  },
  'ffFocusHonestyNote': {
    AppLanguage.fa: 'پومودورو تکنیک مدیریت زمانه، نه درمان.',
    AppLanguage.en: 'Pomodoro is a time-management technique, not a treatment.',
    AppLanguage.ar: 'البومودورو تقنية لإدارة الوقت، وليست علاجًا.',
    AppLanguage.es:
        'Pomodoro es una técnica de gestión del tiempo, no un tratamiento.',
    AppLanguage.de:
        'Pomodoro ist eine Zeitmanagement-Technik, keine Behandlung.',
    AppLanguage.fr:
        'Pomodoro est une technique de gestion du temps, pas un traitement.',
  },
  'ffFocusLast7Days': {
    AppLanguage.fa: '۷ روز گذشته',
    AppLanguage.en: 'Last 7 days',
    AppLanguage.ar: 'آخر ٧ أيام',
    AppLanguage.es: 'Últimos 7 días',
    AppLanguage.de: 'Letzte 7 Tage',
    AppLanguage.fr: '7 derniers jours',
  },
  'ffFocusMinutesShort': {
    AppLanguage.fa: 'دقیقه',
    AppLanguage.en: 'minutes',
    AppLanguage.ar: 'دقيقة',
    AppLanguage.es: 'minutos',
    AppLanguage.de: 'Minuten',
    AppLanguage.fr: 'minutes',
  },
  'ffFocusModeFlow': {
    AppLanguage.fa: 'جریان',
    AppLanguage.en: 'Flow',
    AppLanguage.ar: 'التدفق',
    AppLanguage.es: 'Flujo',
    AppLanguage.de: 'Flow',
    AppLanguage.fr: 'Flux',
  },
  'ffFocusModePomodoro': {
    AppLanguage.fa: 'پومودورو',
    AppLanguage.en: 'Pomodoro',
    AppLanguage.ar: 'بومودورو',
    AppLanguage.es: 'Pomodoro',
    AppLanguage.de: 'Pomodoro',
    AppLanguage.fr: 'Pomodoro',
  },
  'ffFocusNoOpenTasks': {
    AppLanguage.fa: 'وظیفه بازی نیست — اول یک وظیفه بساز.',
    AppLanguage.en: 'No open task — create a task first.',
    AppLanguage.ar: 'لا توجد مهمة مفتوحة — أنشئ مهمة أولًا.',
    AppLanguage.es: 'No hay tareas abiertas: crea primero una tarea.',
    AppLanguage.de: 'Keine offene Aufgabe — erstelle zuerst eine Aufgabe.',
    AppLanguage.fr: 'Aucune tâche ouverte — crée d\'abord une tâche.',
  },
  'ffFocusNoSessions': {
    AppLanguage.fa: 'هنوز جلسه‌ای ثبت نشده است.',
    AppLanguage.en: 'No session logged yet.',
    AppLanguage.ar: 'لا توجد جلسة مسجلة بعد.',
    AppLanguage.es: 'Aún no hay sesiones registradas.',
    AppLanguage.de: 'Noch keine Einheit eingetragen.',
    AppLanguage.fr: 'Aucune séance enregistrée pour le moment.',
  },
  'ffFocusNoTask': {
    AppLanguage.fa: 'بدون وظیفه',
    AppLanguage.en: 'No task',
    AppLanguage.ar: 'بدون مهمة',
    AppLanguage.es: 'Sin tarea',
    AppLanguage.de: 'Keine Aufgabe',
    AppLanguage.fr: 'Sans tâche',
  },
  'ffFocusPause': {
    AppLanguage.fa: 'مکث',
    AppLanguage.en: 'Pause',
    AppLanguage.ar: 'إيقاف مؤقت',
    AppLanguage.es: 'Pausar',
    AppLanguage.de: 'Pause',
    AppLanguage.fr: 'Pause',
  },
  'ffFocusPhaseFlow': {
    AppLanguage.fa: 'جریان',
    AppLanguage.en: 'Flow',
    AppLanguage.ar: 'التدفق',
    AppLanguage.es: 'Flujo',
    AppLanguage.de: 'Flow',
    AppLanguage.fr: 'Flux',
  },
  'ffFocusPhaseFocus': {
    AppLanguage.fa: 'تمرکز',
    AppLanguage.en: 'Focus',
    AppLanguage.ar: 'التركيز',
    AppLanguage.es: 'Concentración',
    AppLanguage.de: 'Fokus',
    AppLanguage.fr: 'Concentration',
  },
  'ffFocusPhaseLongBreak': {
    AppLanguage.fa: 'استراحت بلند',
    AppLanguage.en: 'Long break',
    AppLanguage.ar: 'استراحة طويلة',
    AppLanguage.es: 'Descanso largo',
    AppLanguage.de: 'Lange Pause',
    AppLanguage.fr: 'Pause longue',
  },
  'ffFocusPhaseShortBreak': {
    AppLanguage.fa: 'استراحت کوتاه',
    AppLanguage.en: 'Short break',
    AppLanguage.ar: 'استراحة قصيرة',
    AppLanguage.es: 'Descanso corto',
    AppLanguage.de: 'Kurze Pause',
    AppLanguage.fr: 'Pause courte',
  },
  'ffFocusPickTask': {
    AppLanguage.fa: 'انتخاب وظیفه',
    AppLanguage.en: 'Pick a task',
    AppLanguage.ar: 'اختيار مهمة',
    AppLanguage.es: 'Elegir tarea',
    AppLanguage.de: 'Aufgabe wählen',
    AppLanguage.fr: 'Choisir une tâche',
  },
  'ffFocusPickTaskSubtitle': {
    AppLanguage.fa:
        'جلسه پومودورو به کدام وظیفه وصل شود؟ می‌توانی بدون وظیفه هم تمرکز کنی.',
    AppLanguage.en:
        'Which task should the Pomodoro session connect to? You can also focus without a task.',
    AppLanguage.ar:
        'بأي مهمة ترتبط جلسة البومودورو؟ يمكنك أيضًا التركيز بدون مهمة.',
    AppLanguage.es:
        '¿A qué tarea se conecta la sesión de concentración? También puedes concentrarte sin tarea.',
    AppLanguage.de:
        'Mit welcher Aufgabe soll die Fokus-Einheit verbunden sein? Du kannst auch ohne Aufgabe fokussieren.',
    AppLanguage.fr:
        'À quelle tâche la séance Pomodoro doit-elle être liée ? Tu peux aussi te concentrer sans tâche.',
  },
  'ffFocusPickTaskTitle': {
    AppLanguage.fa: 'انتخاب وظیفه',
    AppLanguage.en: 'Pick a task',
    AppLanguage.ar: 'اختيار مهمة',
    AppLanguage.es: 'Elegir tarea',
    AppLanguage.de: 'Aufgabe wählen',
    AppLanguage.fr: 'Choisir une tâche',
  },
  'ffFocusPlanned': {
    AppLanguage.fa: 'برنامه',
    AppLanguage.en: 'Planned',
    AppLanguage.ar: 'المخطط',
    AppLanguage.es: 'Planificado',
    AppLanguage.de: 'Geplant',
    AppLanguage.fr: 'Prévu',
  },
  'ffFocusReal': {
    AppLanguage.fa: 'واقعی',
    AppLanguage.en: 'Real',
    AppLanguage.ar: 'الفعلي',
    AppLanguage.es: 'Real',
    AppLanguage.de: 'Tatsächlich',
    AppLanguage.fr: 'Réel',
  },
  'ffFocusResume': {
    AppLanguage.fa: 'ادامه',
    AppLanguage.en: 'Resume',
    AppLanguage.ar: 'استئناف',
    AppLanguage.es: 'Continuar',
    AppLanguage.de: 'Fortsetzen',
    AppLanguage.fr: 'Reprendre',
  },
  'ffFocusSessionDeletedMessage': {
    AppLanguage.fa: 'جلسهٔ پومودورو حذف شد.',
    AppLanguage.en: 'Pomodoro session deleted.',
    AppLanguage.ar: 'تم حذف جلسة البومودورو.',
    AppLanguage.es: 'Sesión de concentración eliminada.',
    AppLanguage.de: 'Fokus-Einheit gelöscht.',
    AppLanguage.fr: 'Séance Pomodoro supprimée.',
  },
  'ffFocusSessionsDone': {
    AppLanguage.fa: 'جلسه‌های کامل‌شده:',
    AppLanguage.en: 'Completed sessions:',
    AppLanguage.ar: 'الجلسات المكتملة:',
    AppLanguage.es: 'Sesiones completadas:',
    AppLanguage.de: 'Abgeschlossene Einheiten:',
    AppLanguage.fr: 'Séances terminées :',
  },
  'ffFocusSessionsUnit': {
    AppLanguage.fa: 'جلسه',
    AppLanguage.en: 'sessions',
    AppLanguage.ar: 'جلسة',
    AppLanguage.es: 'sesiones',
    AppLanguage.de: 'Einheiten',
    AppLanguage.fr: 'séances',
  },
  'ffFocusSettingAutoStartBreak': {
    AppLanguage.fa: 'شروع خودکار استراحت',
    AppLanguage.en: 'Auto-start break',
    AppLanguage.ar: 'بدء الاستراحة تلقائيًا',
    AppLanguage.es: 'Iniciar descanso automáticamente',
    AppLanguage.de: 'Pause automatisch starten',
    AppLanguage.fr: 'Démarrer la pause automatiquement',
  },
  'ffFocusSettingAutoStartFocus': {
    AppLanguage.fa: 'شروع خودکار جلسهٔ بعدی',
    AppLanguage.en: 'Auto-start next focus',
    AppLanguage.ar: 'بدء الجلسة التالية تلقائيًا',
    AppLanguage.es: 'Iniciar la siguiente concentración automáticamente',
    AppLanguage.de: 'Nächsten Fokus automatisch starten',
    AppLanguage.fr: 'Démarrer la concentration suivante automatiquement',
  },
  'ffFocusSettingDailyGoal': {
    AppLanguage.fa: 'هدف روزانه (جلسه)',
    AppLanguage.en: 'Daily goal (sessions)',
    AppLanguage.ar: 'الهدف اليومي (جلسات)',
    AppLanguage.es: 'Objetivo diario (sesiones)',
    AppLanguage.de: 'Tagesziel (Einheiten)',
    AppLanguage.fr: 'Objectif quotidien (séances)',
  },
  'ffFocusSettingFocusMinutes': {
    AppLanguage.fa: 'جلسه (دقیقه)',
    AppLanguage.en: 'Focus (minutes)',
    AppLanguage.ar: 'التركيز (دقائق)',
    AppLanguage.es: 'Concentración (minutos)',
    AppLanguage.de: 'Fokus (Minuten)',
    AppLanguage.fr: 'Concentration (minutes)',
  },
  'ffFocusSettingLongBreak': {
    AppLanguage.fa: 'استراحت بلند (دقیقه)',
    AppLanguage.en: 'Long break (minutes)',
    AppLanguage.ar: 'استراحة طويلة (دقائق)',
    AppLanguage.es: 'Descanso largo (minutos)',
    AppLanguage.de: 'Lange Pause (Minuten)',
    AppLanguage.fr: 'Pause longue (minutes)',
  },
  'ffFocusSettingSessionsBeforeLong': {
    AppLanguage.fa: 'جلسه تا استراحت بلند',
    AppLanguage.en: 'Sessions until long break',
    AppLanguage.ar: 'جلسات حتى الاستراحة الطويلة',
    AppLanguage.es: 'Sesiones hasta el descanso largo',
    AppLanguage.de: 'Einheiten bis zur langen Pause',
    AppLanguage.fr: 'Séances avant la pause longue',
  },
  'ffFocusSettingShortBreak': {
    AppLanguage.fa: 'استراحت کوتاه (دقیقه)',
    AppLanguage.en: 'Short break (minutes)',
    AppLanguage.ar: 'استراحة قصيرة (دقائق)',
    AppLanguage.es: 'Descanso corto (minutos)',
    AppLanguage.de: 'Kurze Pause (Minuten)',
    AppLanguage.fr: 'Pause courte (minutes)',
  },
  'ffFocusSettings': {
    AppLanguage.fa: 'تنظیمات',
    AppLanguage.en: 'Settings',
    AppLanguage.ar: 'الإعدادات',
    AppLanguage.es: 'Ajustes',
    AppLanguage.de: 'Einstellungen',
    AppLanguage.fr: 'Réglages',
  },
  'ffFocusSettingsNote': {
    AppLanguage.fa:
        'زنگ پایان جلسه با اعلان سیستم کار می‌کنه. تایمر در پس‌زمینه دقیق نیست — منبع حقیقت ساعت دیواریه.',
    AppLanguage.en:
        'The session-end alarm works with the system notification. The background timer isn\'t exact — the wall clock is the source of truth.',
    AppLanguage.ar:
        'منبّه نهاية الجلسة يعمل مع إشعار النظام. المؤقّت في الخلفية غير دقيق — ساعة الحائط هي مصدر الحقيقة.',
    AppLanguage.es:
        'La alarma de fin de sesión funciona con la notificación del sistema. El temporizador en segundo plano no es exacto: el reloj es la fuente de verdad.',
    AppLanguage.de:
        'Der Alarm zum Einheitsende läuft über die Systembenachrichtigung. Der Hintergrund-Timer ist nicht exakt — die Wanduhr ist die Wahrheitsquelle.',
    AppLanguage.fr:
        'L\'alarme de fin de séance fonctionne avec la notification système. Le minuteur en arrière-plan n\'est pas exact — l\'horloge murale est la source de vérité.',
  },
  'ffFocusSettingsNoteWeb': {
    AppLanguage.fa:
        'زنگ پایان جلسه روی وب فقط وقتی تب بازه کار می‌کنه. تایمر در پس‌زمینه دقیق نیست — منبع حقیقت ساعت دیواریه.',
    AppLanguage.en:
        'On the web, the session-end alarm only works while the tab is open. The background timer isn\'t exact — the wall clock is the source of truth.',
    AppLanguage.ar:
        'على الويب، منبّه نهاية الجلسة يعمل فقط عندما تكون علامة التبويب مفتوحة. المؤقّت في الخلفية غير دقيق — ساعة الحائط هي مصدر الحقيقة.',
    AppLanguage.es:
        'En la web, la alarma de fin de sesión solo funciona con la pestaña abierta. El temporizador en segundo plano no es exacto: el reloj es la fuente de verdad.',
    AppLanguage.de:
        'Im Web funktioniert der Alarm zum Einheitsende nur bei offenem Tab. Der Hintergrund-Timer ist nicht exakt — die Wanduhr ist die Wahrheitsquelle.',
    AppLanguage.fr:
        'Sur le web, l\'alarme de fin de séance ne fonctionne que lorsque l\'onglet est ouvert. Le minuteur en arrière-plan n\'est pas exact — l\'horloge murale est la source de vérité.',
  },
  'ffFocusSkipBreak': {
    AppLanguage.fa: 'رد استراحت',
    AppLanguage.en: 'Skip break',
    AppLanguage.ar: 'تخطي الاستراحة',
    AppLanguage.es: 'Saltar descanso',
    AppLanguage.de: 'Pause überspringen',
    AppLanguage.fr: 'Passer la pause',
  },
  'ffFocusSkipPhase': {
    AppLanguage.fa: 'رد مرحله',
    AppLanguage.en: 'Skip phase',
    AppLanguage.ar: 'تخطي المرحلة',
    AppLanguage.es: 'Saltar fase',
    AppLanguage.de: 'Phase überspringen',
    AppLanguage.fr: 'Passer la phase',
  },
  'ffFocusStart': {
    AppLanguage.fa: 'شروع پومودورو',
    AppLanguage.en: 'Start Pomodoro',
    AppLanguage.ar: 'بدء البومودورو',
    AppLanguage.es: 'Iniciar Pomodoro',
    AppLanguage.de: 'Pomodoro starten',
    AppLanguage.fr: 'Lancer le Pomodoro',
  },
  'ffFocusStartBreak': {
    AppLanguage.fa: 'شروع استراحت',
    AppLanguage.en: 'Start break',
    AppLanguage.ar: 'بدء الاستراحة',
    AppLanguage.es: 'Iniciar descanso',
    AppLanguage.de: 'Pause starten',
    AppLanguage.fr: 'Commencer la pause',
  },
  'ffFocusStartFlow': {
    AppLanguage.fa: 'شروع جریان',
    AppLanguage.en: 'Start flow',
    AppLanguage.ar: 'بدء التدفق',
    AppLanguage.es: 'Iniciar flujo',
    AppLanguage.de: 'Flow starten',
    AppLanguage.fr: 'Commencer le flux',
  },
  'ffFocusStartLongBreak': {
    AppLanguage.fa: 'شروع استراحت بلند',
    AppLanguage.en: 'Start long break',
    AppLanguage.ar: 'بدء الاستراحة الطويلة',
    AppLanguage.es: 'Iniciar descanso largo',
    AppLanguage.de: 'Lange Pause starten',
    AppLanguage.fr: 'Commencer la pause longue',
  },
  'ffFocusStats': {
    AppLanguage.fa: 'آمار',
    AppLanguage.en: 'Stats',
    AppLanguage.ar: 'الإحصائيات',
    AppLanguage.es: 'Estadísticas',
    AppLanguage.de: 'Statistik',
    AppLanguage.fr: 'Statistiques',
  },
  'ffFocusStatusComplete': {
    AppLanguage.fa: 'کامل',
    AppLanguage.en: 'Complete',
    AppLanguage.ar: 'مكتملة',
    AppLanguage.es: 'Completa',
    AppLanguage.de: 'Abgeschlossen',
    AppLanguage.fr: 'Terminée',
  },
  'ffFocusStatusPartial': {
    AppLanguage.fa: 'نیمه‌تمام',
    AppLanguage.en: 'Partial',
    AppLanguage.ar: 'جزئية',
    AppLanguage.es: 'Parcial',
    AppLanguage.de: 'Teilweise',
    AppLanguage.fr: 'Partielle',
  },
  'ffFocusStatusPaused': {
    AppLanguage.fa: 'متوقف',
    AppLanguage.en: 'Paused',
    AppLanguage.ar: 'متوقفة',
    AppLanguage.es: 'Pausada',
    AppLanguage.de: 'Pausiert',
    AppLanguage.fr: 'En pause',
  },
  'ffFocusStatusRunning': {
    AppLanguage.fa: 'در حال اجرا',
    AppLanguage.en: 'Running',
    AppLanguage.ar: 'قيد التنفيذ',
    AppLanguage.es: 'En curso',
    AppLanguage.de: 'Läuft',
    AppLanguage.fr: 'En cours',
  },
  'ffFocusStatusSkipped': {
    AppLanguage.fa: 'ردشده',
    AppLanguage.en: 'Skipped',
    AppLanguage.ar: 'تم تخطيها',
    AppLanguage.es: 'Saltada',
    AppLanguage.de: 'Übersprungen',
    AppLanguage.fr: 'Passée',
  },
  'ffFocusStreakLabel': {
    AppLanguage.fa: 'روز پشت سر هم',
    AppLanguage.en: 'day streak',
    AppLanguage.ar: 'يوم متتالٍ',
    AppLanguage.es: 'días seguidos',
    AppLanguage.de: 'Tage in Folge',
    AppLanguage.fr: 'jours de suite',
  },
  'ffFocusTakeBreak': {
    AppLanguage.fa: 'استراحت',
    AppLanguage.en: 'Take a break',
    AppLanguage.ar: 'خذ استراحة',
    AppLanguage.es: 'Tomar un descanso',
    AppLanguage.de: 'Pause machen',
    AppLanguage.fr: 'Prendre une pause',
  },
  'ffFocusTaskEstimateDone': {
    AppLanguage.fa: 'تخمین این وظیفه کامل شده است.',
    AppLanguage.en: 'This task\'s estimate is complete.',
    AppLanguage.ar: 'اكتمل تقدير هذه المهمة.',
    AppLanguage.es: 'La estimación de esta tarea está completa.',
    AppLanguage.de: 'Die Schätzung dieser Aufgabe ist erfüllt.',
    AppLanguage.fr: 'L\'estimation de cette tâche est terminée.',
  },
  'ffFocusTimer': {
    AppLanguage.fa: 'تایمر',
    AppLanguage.en: 'Timer',
    AppLanguage.ar: 'المؤقّت',
    AppLanguage.es: 'Temporizador',
    AppLanguage.de: 'Timer',
    AppLanguage.fr: 'Minuteur',
  },
  'ffFocusToday': {
    AppLanguage.fa: 'پومودورو امروز',
    AppLanguage.en: 'Today\'s focus',
    AppLanguage.ar: 'بومودورو اليوم',
    AppLanguage.es: 'Concentración de hoy',
    AppLanguage.de: 'Fokus heute',
    AppLanguage.fr: 'Concentration du jour',
  },
  'ffFocusTypeBreak': {
    AppLanguage.fa: 'استراحت',
    AppLanguage.en: 'Break',
    AppLanguage.ar: 'استراحة',
    AppLanguage.es: 'Descanso',
    AppLanguage.de: 'Pause',
    AppLanguage.fr: 'Pause',
  },
  'ffFocusTypeFlow': {
    AppLanguage.fa: 'جریان',
    AppLanguage.en: 'Flow',
    AppLanguage.ar: 'تدفق',
    AppLanguage.es: 'Flujo',
    AppLanguage.de: 'Flow',
    AppLanguage.fr: 'Flux',
  },
  'ffFocusTypeFocus': {
    AppLanguage.fa: 'تمرکز',
    AppLanguage.en: 'Focus',
    AppLanguage.ar: 'تركيز',
    AppLanguage.es: 'Concentración',
    AppLanguage.de: 'Fokus',
    AppLanguage.fr: 'Concentration',
  },
  'ffFocusWebAlarmNote': {
    AppLanguage.fa:
        'روی وب، زنگ پایان جلسه فقط وقتی تب باز است کار می‌کند؛ اعلان زمان‌بندی‌شده سیستم روی وب وجود ندارد.',
    AppLanguage.en:
        'On the web, the session-end alarm only works while the tab is open; there is no scheduled system notification on the web.',
    AppLanguage.ar:
        'على الويب، منبّه نهاية الجلسة يعمل فقط عندما تكون علامة التبويب مفتوحة؛ لا يوجد إشعار نظام مجدول على الويب.',
    AppLanguage.es:
        'En la web, la alarma de fin de sesión solo funciona con la pestaña abierta; no hay notificación del sistema programada en la web.',
    AppLanguage.de:
        'Im Web funktioniert der Alarm zum Einheitsende nur bei offenem Tab; eine geplante Systembenachrichtigung gibt es im Web nicht.',
    AppLanguage.fr:
        'Sur le web, l\'alarme de fin de séance ne fonctionne que lorsque l\'onglet est ouvert ; il n\'y a pas de notification système programmée sur le web.',
  },
  'ffFocusWeekTotal': {
    AppLanguage.fa: 'مجموع دقیقه این هفته',
    AppLanguage.en: 'Total minutes this week',
    AppLanguage.ar: 'مجموع دقائق هذا الأسبوع',
    AppLanguage.es: 'Minutos totales esta semana',
    AppLanguage.de: 'Minuten gesamt diese Woche',
    AppLanguage.fr: 'Minutes totales cette semaine',
  },
  'ffHubLoading': {
    AppLanguage.fa: 'در حال خواندن…',
    AppLanguage.en: 'Loading…',
    AppLanguage.ar: 'جارٍ التحميل…',
    AppLanguage.es: 'Cargando…',
    AppLanguage.de: 'Lädt…',
    AppLanguage.fr: 'Chargement…',
  },
  'ffLoadError': {
    AppLanguage.fa: 'خطا در خواندن داده‌های محلی.',
    AppLanguage.en: 'Error reading local data.',
    AppLanguage.ar: 'خطأ في قراءة البيانات المحلية.',
    AppLanguage.es: 'Error al leer los datos locales.',
    AppLanguage.de: 'Fehler beim Lesen der lokalen Daten.',
    AppLanguage.fr: 'Erreur de lecture des données locales.',
  },
  'ffNameEmptyError': {
    AppLanguage.fa: 'نام نمی‌تواند خالی باشد.',
    AppLanguage.en: 'Name cannot be empty.',
    AppLanguage.ar: 'لا يمكن أن يكون الاسم فارغًا.',
    AppLanguage.es: 'El nombre no puede estar vacío.',
    AppLanguage.de: 'Der Name darf nicht leer sein.',
    AppLanguage.fr: 'Le nom ne peut pas être vide.',
  },
  'ffNavFocus': {
    AppLanguage.fa: 'تمرکز',
    AppLanguage.en: 'Focus',
    AppLanguage.ar: 'التركيز',
    AppLanguage.es: 'Concentración',
    AppLanguage.de: 'Fokus',
    AppLanguage.fr: 'Concentration',
  },
  'ffNavPlan': {
    AppLanguage.fa: 'برنامه',
    AppLanguage.en: 'Plan',
    AppLanguage.ar: 'الخطة',
    AppLanguage.es: 'Plan',
    AppLanguage.de: 'Plan',
    AppLanguage.fr: 'Plan',
  },
  'ffNotesLabel': {
    AppLanguage.fa: 'یادداشت (اختیاری)',
    AppLanguage.en: 'Note (optional)',
    AppLanguage.ar: 'ملاحظة (اختياري)',
    AppLanguage.es: 'Nota (opcional)',
    AppLanguage.de: 'Notiz (optional)',
    AppLanguage.fr: 'Note (optionnel)',
  },
  'ffRoutineDeletedMessage': {
    AppLanguage.fa: 'برنامهٔ تمرین حذف شد.',
    AppLanguage.en: 'Workout routine deleted.',
    AppLanguage.ar: 'تم حذف روتين التمرين.',
    AppLanguage.es: 'Rutina de entrenamiento eliminada.',
    AppLanguage.de: 'Trainingsroutine gelöscht.',
    AppLanguage.fr: 'Routine d\'entraînement supprimée.',
  },
  'ffSave': {
    AppLanguage.fa: 'ذخیره',
    AppLanguage.en: 'Save',
    AppLanguage.ar: 'حفظ',
    AppLanguage.es: 'Guardar',
    AppLanguage.de: 'Speichern',
    AppLanguage.fr: 'Enregistrer',
  },
  'ffSavedMessage': {
    AppLanguage.fa: 'ذخیره شد.',
    AppLanguage.en: 'Saved.',
    AppLanguage.ar: 'تم الحفظ.',
    AppLanguage.es: 'Guardado.',
    AppLanguage.de: 'Gespeichert.',
    AppLanguage.fr: 'Enregistré.',
  },
  'ffTodayRetry': {
    AppLanguage.fa: 'تلاش دوباره',
    AppLanguage.en: 'Try again',
    AppLanguage.ar: 'حاول مجددًا',
    AppLanguage.es: 'Intentar de nuevo',
    AppLanguage.de: 'Erneut versuchen',
    AppLanguage.fr: 'Réessayer',
  },
  'ffWorkoutSessionDeletedMessage': {
    AppLanguage.fa: 'جلسهٔ تمرین حذف شد.',
    AppLanguage.en: 'Workout session deleted.',
    AppLanguage.ar: 'تم حذف جلسة التمرين.',
    AppLanguage.es: 'Sesión de entrenamiento eliminada.',
    AppLanguage.de: 'Trainingseinheit gelöscht.',
    AppLanguage.fr: 'Séance d\'entraînement supprimée.',
  },
  'ffLoadFailedTitle': {
    AppLanguage.fa: 'خواندن اطلاعات نشد',
    AppLanguage.en: 'Couldn\'t read the data',
    AppLanguage.ar: 'تعذّرت قراءة البيانات',
    AppLanguage.es: 'No se pudieron leer los datos',
    AppLanguage.de: 'Daten konnten nicht gelesen werden',
    AppLanguage.fr: 'Impossible de lire les données',
  },
  'ffFitnessEyebrow': {
    AppLanguage.fa: 'ورزش',
    AppLanguage.en: 'Fitness',
    AppLanguage.ar: 'الرياضة',
    AppLanguage.es: 'Ejercicio',
    AppLanguage.de: 'Fitness',
    AppLanguage.fr: 'Sport',
  },
  'ffWeekWorkoutSessionsLabel': {
    AppLanguage.fa: 'جلسهٔ ورزش در این هفته',
    AppLanguage.en: 'workout sessions this week',
    AppLanguage.ar: 'جلسات تمرين هذا الأسبوع',
    AppLanguage.es: 'sesiones de entrenamiento esta semana',
    AppLanguage.de: 'Trainingseinheiten diese Woche',
    AppLanguage.fr: 'séances de sport cette semaine',
  },
  'ffDaysCount': {
    AppLanguage.fa: '{x} روز',
    AppLanguage.en: '{x} days',
    AppLanguage.ar: '{x} يوم',
    AppLanguage.es: '{x} días',
    AppLanguage.de: '{x} Tage',
    AppLanguage.fr: '{x} jours',
  },
  'ffStreakKeepGoing': {
    AppLanguage.fa: 'آفرین، همین‌طور ادامه بده',
    AppLanguage.en: 'Well done, keep it going',
    AppLanguage.ar: 'أحسنت، تابع هكذا',
    AppLanguage.es: 'Bien hecho, sigue así',
    AppLanguage.de: 'Gut gemacht, weiter so',
    AppLanguage.fr: 'Bravo, continue comme ça',
  },
  'ffStreakStartToday': {
    AppLanguage.fa: 'از امروز شروعش کن',
    AppLanguage.en: 'Start it from today',
    AppLanguage.ar: 'ابدأ من اليوم',
    AppLanguage.es: 'Empieza desde hoy',
    AppLanguage.de: 'Fang heute damit an',
    AppLanguage.fr: 'Commence dès aujourd\'hui',
  },
  'ffThisWeekSession': {
    AppLanguage.fa: 'جلسهٔ این هفته',
    AppLanguage.en: 'This week\'s session',
    AppLanguage.ar: 'جلسة هذا الأسبوع',
    AppLanguage.es: 'Sesión de esta semana',
    AppLanguage.de: 'Einheit dieser Woche',
    AppLanguage.fr: 'Séance de cette semaine',
  },
  'ffWeekVolume': {
    AppLanguage.fa: 'حجم هفته: {x} کیلوگرم',
    AppLanguage.en: 'Week volume: {x} kg',
    AppLanguage.ar: 'حجم الأسبوع: {x} كيلوغرام',
    AppLanguage.es: 'Volumen de la semana: {x} kg',
    AppLanguage.de: 'Wochenvolumen: {x} kg',
    AppLanguage.fr: 'Volume de la semaine : {x} kg',
  },
  'ffNoSessionYetShort': {
    AppLanguage.fa: 'هنوز جلسه‌ای ثبت نشده',
    AppLanguage.en: 'No session logged yet',
    AppLanguage.ar: 'لا توجد جلسة مسجلة بعد',
    AppLanguage.es: 'Aún no hay sesiones registradas',
    AppLanguage.de: 'Noch keine Einheit eingetragen',
    AppLanguage.fr: 'Aucune séance enregistrée pour le moment',
  },
  'ffThisWeekSessions': {
    AppLanguage.fa: 'جلسه‌های این هفته',
    AppLanguage.en: 'This week\'s sessions',
    AppLanguage.ar: 'جلسات هذا الأسبوع',
    AppLanguage.es: 'Sesiones de esta semana',
    AppLanguage.de: 'Einheiten dieser Woche',
    AppLanguage.fr: 'Séances de cette semaine',
  },
  'ffStartFirstSessionAbove': {
    AppLanguage.fa: 'اولین جلسه‌ت رو از کارت بالا شروع کن.',
    AppLanguage.en: 'Start your first session from the card above.',
    AppLanguage.ar: 'ابدأ جلستك الأولى من البطاقة أعلاه.',
    AppLanguage.es: 'Empieza tu primera sesión desde la tarjeta de arriba.',
    AppLanguage.de: 'Starte deine erste Einheit über die Karte oben.',
    AppLanguage.fr: 'Commence ta première séance depuis la carte ci-dessus.',
  },
  'ffWeekSessionsSemantic': {
    AppLanguage.fa: 'جلسه‌های این هفته: {x}',
    AppLanguage.en: 'This week\'s sessions: {x}',
    AppLanguage.ar: 'جلسات هذا الأسبوع: {x}',
    AppLanguage.es: 'Sesiones de esta semana: {x}',
    AppLanguage.de: 'Einheiten dieser Woche: {x}',
    AppLanguage.fr: 'Séances de cette semaine : {x}',
  },
  'ffWeekDaySessions': {
    AppLanguage.fa: '{x} {y} جلسه',
    AppLanguage.en: '{x} {y} sessions',
    AppLanguage.ar: '{x} {y} جلسة',
    AppLanguage.es: '{x} {y} sesiones',
    AppLanguage.de: '{x} {y} Einheiten',
    AppLanguage.fr: '{x} {y} séances',
  },
  'ffTodaySuffix': {
    AppLanguage.fa: ' (امروز)',
    AppLanguage.en: ' (today)',
    AppLanguage.ar: ' (اليوم)',
    AppLanguage.es: ' (hoy)',
    AppLanguage.de: ' (heute)',
    AppLanguage.fr: ' (aujourd\'hui)',
  },
  'ffSessionsOfWeek': {
    AppLanguage.fa: '{x} جلسه از ۷ روز هفته',
    AppLanguage.en: '{x} sessions out of 7 days of the week',
    AppLanguage.ar: '{x} جلسة من ٧ أيام في الأسبوع',
    AppLanguage.es: '{x} sesiones de 7 días de la semana',
    AppLanguage.de: '{x} Einheiten an 7 Wochentagen',
    AppLanguage.fr: '{x} séances sur 7 jours de la semaine',
  },
  'ffBeforeStart': {
    AppLanguage.fa: 'قبل از شروع',
    AppLanguage.en: 'Before you start',
    AppLanguage.ar: 'قبل البدء',
    AppLanguage.es: 'Antes de empezar',
    AppLanguage.de: 'Vor dem Start',
    AppLanguage.fr: 'Avant de commencer',
  },
  'ffFreeSessionSubtitle': {
    AppLanguage.fa:
        'یه جلسهٔ آزاد، با ریتم خودت؛ مثل رودخونه که راهش رو پیدا می‌کنه.',
    AppLanguage.en:
        'A free session, at your own pace; like a river finding its way.',
    AppLanguage.ar: 'جلسة حرة، بإيقاعك الخاص؛ مثل نهر يجد طريقه.',
    AppLanguage.es:
        'Una sesión libre, a tu ritmo; como un río que encuentra su camino.',
    AppLanguage.de:
        'Eine freie Einheit, in deinem Tempo; wie ein Fluss, der seinen Weg findet.',
    AppLanguage.fr:
        'Une séance libre, à ton rythme ; comme une rivière qui trouve son chemin.',
  },
  'ffDaysPerWeek': {
    AppLanguage.fa: '{x} روز در هفته',
    AppLanguage.en: '{x} days a week',
    AppLanguage.ar: '{x} أيام في الأسبوع',
    AppLanguage.es: '{x} días por semana',
    AppLanguage.de: '{x} Tage pro Woche',
    AppLanguage.fr: '{x} jours par semaine',
  },
  'ffTodayWorkoutDumbbellSemantic': {
    AppLanguage.fa: 'دمبل سه‌بعدی تمرین امروز',
    AppLanguage.en: '3D dumbbell of today\'s workout',
    AppLanguage.ar: 'دمبل ثلاثي الأبعاد لتمرين اليوم',
    AppLanguage.es: 'Mancuerna 3D del entrenamiento de hoy',
    AppLanguage.de: '3D-Hantel des heutigen Trainings',
    AppLanguage.fr: 'Haltère 3D de l\'entraînement du jour',
  },
  'ffTodayWorkout': {
    AppLanguage.fa: 'تمرین امروز',
    AppLanguage.en: 'Today\'s workout',
    AppLanguage.ar: 'تمرين اليوم',
    AppLanguage.es: 'Entrenamiento de hoy',
    AppLanguage.de: 'Heutiges Training',
    AppLanguage.fr: 'Entraînement du jour',
  },
  'ffCompleteHealthQuestionnaireFirst': {
    AppLanguage.fa: 'اول پرسشنامهٔ سلامت رو کامل کن',
    AppLanguage.en: 'Complete the health questionnaire first',
    AppLanguage.ar: 'أكمل الاستبيان الصحي أولًا',
    AppLanguage.es: 'Completa primero el cuestionario de salud',
    AppLanguage.de: 'Fülle zuerst den Gesundheitsfragebogen aus',
    AppLanguage.fr: 'Complète d\'abord le questionnaire de santé',
  },
  'ffAll': {
    AppLanguage.fa: 'همه',
    AppLanguage.en: 'All',
    AppLanguage.ar: 'الكل',
    AppLanguage.es: 'Todo',
    AppLanguage.de: 'Alle',
    AppLanguage.fr: 'Tous',
  },
  'ffNoExerciseFoundTitle': {
    AppLanguage.fa: 'حرکتی پیدا نشد',
    AppLanguage.en: 'No exercise found',
    AppLanguage.ar: 'لم يتم العثور على تمرين',
    AppLanguage.es: 'No se encontró ningún ejercicio',
    AppLanguage.de: 'Keine Übung gefunden',
    AppLanguage.fr: 'Aucun exercice trouvé',
  },
  'ffShowMoreExercises': {
    AppLanguage.fa: 'نمایش بیشتر ({x} حرکت دیگه)',
    AppLanguage.en: 'Show more ({x} more exercises)',
    AppLanguage.ar: 'عرض المزيد ({x} تمرين آخر)',
    AppLanguage.es: 'Mostrar más ({x} ejercicios más)',
    AppLanguage.de: 'Mehr anzeigen ({x} weitere Übungen)',
    AppLanguage.fr: 'Afficher plus ({x} exercices de plus)',
  },
  'ffNoRoutineYetTitle': {
    AppLanguage.fa: 'هنوز روتینی نداری',
    AppLanguage.en: 'You don\'t have a routine yet',
    AppLanguage.ar: 'ليس لديك روتين بعد',
    AppLanguage.es: 'Aún no tienes una rutina',
    AppLanguage.de: 'Du hast noch keine Routine',
    AppLanguage.fr: 'Tu n\'as pas encore de routine',
  },
  'ffNoSessionYetTitle': {
    AppLanguage.fa: 'هنوز جلسه‌ای نداری',
    AppLanguage.en: 'You don\'t have a session yet',
    AppLanguage.ar: 'ليس لديك جلسة بعد',
    AppLanguage.es: 'Aún no tienes una sesión',
    AppLanguage.de: 'Du hast noch keine Einheit',
    AppLanguage.fr: 'Tu n\'as pas encore de séance',
  },
  'ffBestWeight': {
    AppLanguage.fa: 'بهترین وزن',
    AppLanguage.en: 'Best weight',
    AppLanguage.ar: 'أفضل وزن',
    AppLanguage.es: 'Mejor peso',
    AppLanguage.de: 'Bestes Gewicht',
    AppLanguage.fr: 'Meilleur poids',
  },
  'ffBestReps': {
    AppLanguage.fa: 'بهترین تکرار',
    AppLanguage.en: 'Best reps',
    AppLanguage.ar: 'أفضل تكرارات',
    AppLanguage.es: 'Mejores repeticiones',
    AppLanguage.de: 'Beste Wiederholungen',
    AppLanguage.fr: 'Meilleures répétitions',
  },
  'ffMuscleDiagram': {
    AppLanguage.fa: 'نمودار عضله: {x}',
    AppLanguage.en: 'Muscle diagram: {x}',
    AppLanguage.ar: 'مخطط العضلة: {x}',
    AppLanguage.es: 'Diagrama del músculo: {x}',
    AppLanguage.de: 'Muskel-Diagramm: {x}',
    AppLanguage.fr: 'Schéma du muscle : {x}',
  },
  'ffSecondaryMuscles': {
    AppLanguage.fa: 'عضله‌های کمکی: {x}',
    AppLanguage.en: 'Secondary muscles: {x}',
    AppLanguage.ar: 'العضلات المساعدة: {x}',
    AppLanguage.es: 'Músculos secundarios: {x}',
    AppLanguage.de: 'Hilfsmuskeln: {x}',
    AppLanguage.fr: 'Muscles secondaires : {x}',
  },
  'ffYes': {
    AppLanguage.fa: 'بله',
    AppLanguage.en: 'Yes',
    AppLanguage.ar: 'نعم',
    AppLanguage.es: 'Sí',
    AppLanguage.de: 'Ja',
    AppLanguage.fr: 'Oui',
  },
  'ffNo': {
    AppLanguage.fa: 'خیر',
    AppLanguage.en: 'No',
    AppLanguage.ar: 'لا',
    AppLanguage.es: 'No',
    AppLanguage.de: 'Nein',
    AppLanguage.fr: 'Non',
  },
  'ffLess': {
    AppLanguage.fa: 'کمتر',
    AppLanguage.en: 'Less',
    AppLanguage.ar: 'أقل',
    AppLanguage.es: 'Menos',
    AppLanguage.de: 'Weniger',
    AppLanguage.fr: 'Moins',
  },
  'ffMore': {
    AppLanguage.fa: 'بیشتر',
    AppLanguage.en: 'More',
    AppLanguage.ar: 'أكثر',
    AppLanguage.es: 'Más',
    AppLanguage.de: 'Mehr',
    AppLanguage.fr: 'Plus',
  },
  'ffNewRoutineTag': {
    AppLanguage.fa: 'روتین تازه',
    AppLanguage.en: 'Fresh routine',
    AppLanguage.ar: 'روتين جديد',
    AppLanguage.es: 'Rutina nueva',
    AppLanguage.de: 'Frische Routine',
    AppLanguage.fr: 'Nouvelle routine',
  },
  'ffDaysPerWeekLabel': {
    AppLanguage.fa: 'روز در هفته',
    AppLanguage.en: 'Days per week',
    AppLanguage.ar: 'أيام في الأسبوع',
    AppLanguage.es: 'Días por semana',
    AppLanguage.de: 'Tage pro Woche',
    AppLanguage.fr: 'Jours par semaine',
  },
  'ffSelectedExercises': {
    AppLanguage.fa: '{x} حرکت انتخاب‌شده',
    AppLanguage.en: '{x} exercises selected',
    AppLanguage.ar: '{x} تمرين محدد',
    AppLanguage.es: '{x} ejercicios seleccionados',
    AppLanguage.de: '{x} Übungen ausgewählt',
    AppLanguage.fr: '{x} exercices sélectionnés',
  },
  'ffExerciseRemoved': {
    AppLanguage.fa: '«{x}» حذف شد.',
    AppLanguage.en: '“{x}” was removed.',
    AppLanguage.ar: 'تم حذف «{x}».',
    AppLanguage.es: '«{x}» se eliminó.',
    AppLanguage.de: '„{x}“ wurde entfernt.',
    AppLanguage.fr: '« {x} » a été supprimé.',
  },
  'ffMinRepsLabel': {
    AppLanguage.fa: 'حداقل تکرار',
    AppLanguage.en: 'Min reps',
    AppLanguage.ar: 'الحد الأدنى للتكرار',
    AppLanguage.es: 'Repeticiones mínimas',
    AppLanguage.de: 'Min. Wiederholungen',
    AppLanguage.fr: 'Répétitions min',
  },
  'ffMaxRepsLabel': {
    AppLanguage.fa: 'حداکثر تکرار',
    AppLanguage.en: 'Max reps',
    AppLanguage.ar: 'الحد الأقصى للتكرار',
    AppLanguage.es: 'Repeticiones máximas',
    AppLanguage.de: 'Max. Wiederholungen',
    AppLanguage.fr: 'Répétitions max',
  },
  'ffSaving': {
    AppLanguage.fa: 'در حال ذخیره…',
    AppLanguage.en: 'Saving…',
    AppLanguage.ar: 'جارٍ الحفظ…',
    AppLanguage.es: 'Guardando…',
    AppLanguage.de: 'Speichert…',
    AppLanguage.fr: 'Enregistrement…',
  },
  'ffNoExercisePickedYet': {
    AppLanguage.fa: 'هنوز حرکتی انتخاب نکردی',
    AppLanguage.en: 'You haven\'t picked an exercise yet',
    AppLanguage.ar: 'لم تختر تمرينًا بعد',
    AppLanguage.es: 'Aún no has elegido un ejercicio',
    AppLanguage.de: 'Du hast noch keine Übung gewählt',
    AppLanguage.fr: 'Tu n\'as pas encore choisi d\'exercice',
  },
  'ffWarmupRemaining': {
    AppLanguage.fa: 'زمان باقی‌ماندهٔ گرم‌کردن: {x}',
    AppLanguage.en: 'Warm-up time remaining: {x}',
    AppLanguage.ar: 'الوقت المتبقي للإحماء: {x}',
    AppLanguage.es: 'Tiempo de calentamiento restante: {x}',
    AppLanguage.de: 'Verbleibende Aufwärmzeit: {x}',
    AppLanguage.fr: 'Temps d\'échauffement restant : {x}',
  },
  'ffAdded': {
    AppLanguage.fa: 'افزوده شد',
    AppLanguage.en: 'Added',
    AppLanguage.ar: 'تمت الإضافة',
    AppLanguage.es: 'Añadido',
    AppLanguage.de: 'Hinzugefügt',
    AppLanguage.fr: 'Ajouté',
  },
  'ffSessionDoneTag': {
    AppLanguage.fa: 'جلسه تموم شد',
    AppLanguage.en: 'Session done',
    AppLanguage.ar: 'انتهت الجلسة',
    AppLanguage.es: 'Sesión terminada',
    AppLanguage.de: 'Einheit fertig',
    AppLanguage.fr: 'Séance terminée',
  },
  'ffListJoin': {
    AppLanguage.fa: '، ',
    AppLanguage.en: ', ',
    AppLanguage.ar: '، ',
    AppLanguage.es: ', ',
    AppLanguage.de: ', ',
    AppLanguage.fr: ', ',
  },
  'ffPercent': {
    AppLanguage.fa: '{x}٪',
    AppLanguage.en: '{x}%',
    AppLanguage.ar: '{x}٪',
    AppLanguage.es: '{x}%',
    AppLanguage.de: '{x}%',
    AppLanguage.fr: '{x} %',
  },
  'ffTaxChest': {
    AppLanguage.fa: 'سینه',
    AppLanguage.en: 'Chest',
    AppLanguage.ar: 'الصدر',
    AppLanguage.es: 'Pecho',
    AppLanguage.de: 'Brust',
    AppLanguage.fr: 'Pectoraux',
  },
  'ffTaxBack': {
    AppLanguage.fa: 'پشت',
    AppLanguage.en: 'Back',
    AppLanguage.ar: 'الظهر',
    AppLanguage.es: 'Espalda',
    AppLanguage.de: 'Rücken',
    AppLanguage.fr: 'Dos',
  },
  'ffTaxLegs': {
    AppLanguage.fa: 'پا',
    AppLanguage.en: 'Legs',
    AppLanguage.ar: 'الساقان',
    AppLanguage.es: 'Piernas',
    AppLanguage.de: 'Beine',
    AppLanguage.fr: 'Jambes',
  },
  'ffTaxShoulders': {
    AppLanguage.fa: 'شانه',
    AppLanguage.en: 'Shoulders',
    AppLanguage.ar: 'الكتفان',
    AppLanguage.es: 'Hombros',
    AppLanguage.de: 'Schultern',
    AppLanguage.fr: 'Épaules',
  },
  'ffTaxBiceps': {
    AppLanguage.fa: 'جلو بازو',
    AppLanguage.en: 'Biceps',
    AppLanguage.ar: 'العضلة ذات الرأسين',
    AppLanguage.es: 'Bíceps',
    AppLanguage.de: 'Bizeps',
    AppLanguage.fr: 'Biceps',
  },
  'ffTaxTriceps': {
    AppLanguage.fa: 'پشت بازو',
    AppLanguage.en: 'Triceps',
    AppLanguage.ar: 'العضلة ثلاثية الرؤوس',
    AppLanguage.es: 'Tríceps',
    AppLanguage.de: 'Trizeps',
    AppLanguage.fr: 'Triceps',
  },
  'ffTaxAbs': {
    AppLanguage.fa: 'شکم',
    AppLanguage.en: 'Abs',
    AppLanguage.ar: 'البطن',
    AppLanguage.es: 'Abdomen',
    AppLanguage.de: 'Bauch',
    AppLanguage.fr: 'Abdominaux',
  },
  'ffTaxGlutes': {
    AppLanguage.fa: 'سرینی',
    AppLanguage.en: 'Glutes',
    AppLanguage.ar: 'الألوية',
    AppLanguage.es: 'Glúteos',
    AppLanguage.de: 'Gesäß',
    AppLanguage.fr: 'Fessiers',
  },
  'ffTaxCalves': {
    AppLanguage.fa: 'ساق',
    AppLanguage.en: 'Calves',
    AppLanguage.ar: 'ربلة الساق',
    AppLanguage.es: 'Gemelos',
    AppLanguage.de: 'Waden',
    AppLanguage.fr: 'Mollets',
  },
  'ffTaxForearms': {
    AppLanguage.fa: 'ساعد',
    AppLanguage.en: 'Forearms',
    AppLanguage.ar: 'الساعدان',
    AppLanguage.es: 'Antebrazos',
    AppLanguage.de: 'Unterarme',
    AppLanguage.fr: 'Avant-bras',
  },
  'ffTaxFullBody': {
    AppLanguage.fa: 'کل بدن',
    AppLanguage.en: 'Full body',
    AppLanguage.ar: 'الجسم كاملًا',
    AppLanguage.es: 'Cuerpo completo',
    AppLanguage.de: 'Ganzkörper',
    AppLanguage.fr: 'Corps entier',
  },
  'ffTaxCardio': {
    AppLanguage.fa: 'کاردیو',
    AppLanguage.en: 'Cardio',
    AppLanguage.ar: 'كارديو',
    AppLanguage.es: 'Cardio',
    AppLanguage.de: 'Cardio',
    AppLanguage.fr: 'Cardio',
  },
  'ffTaxBarbell': {
    AppLanguage.fa: 'هالتر',
    AppLanguage.en: 'Barbell',
    AppLanguage.ar: 'البار',
    AppLanguage.es: 'Barra',
    AppLanguage.de: 'Langhantel',
    AppLanguage.fr: 'Barre',
  },
  'ffTaxDumbbell': {
    AppLanguage.fa: 'دمبل',
    AppLanguage.en: 'Dumbbell',
    AppLanguage.ar: 'الدمبل',
    AppLanguage.es: 'Mancuerna',
    AppLanguage.de: 'Kurzhantel',
    AppLanguage.fr: 'Haltère',
  },
  'ffTaxCable': {
    AppLanguage.fa: 'سیم‌کش',
    AppLanguage.en: 'Cable',
    AppLanguage.ar: 'الكابل',
    AppLanguage.es: 'Polea',
    AppLanguage.de: 'Kabelzug',
    AppLanguage.fr: 'Poulie',
  },
  'ffTaxMachine': {
    AppLanguage.fa: 'دستگاه',
    AppLanguage.en: 'Machine',
    AppLanguage.ar: 'الجهاز',
    AppLanguage.es: 'Máquina',
    AppLanguage.de: 'Gerät',
    AppLanguage.fr: 'Machine',
  },
  'ffTaxBodyweight': {
    AppLanguage.fa: 'وزن بدن',
    AppLanguage.en: 'Bodyweight',
    AppLanguage.ar: 'وزن الجسم',
    AppLanguage.es: 'Peso corporal',
    AppLanguage.de: 'Körpergewicht',
    AppLanguage.fr: 'Poids du corps',
  },
  'ffTaxBand': {
    AppLanguage.fa: 'کش',
    AppLanguage.en: 'Band',
    AppLanguage.ar: 'حبل المقاومة',
    AppLanguage.es: 'Banda',
    AppLanguage.de: 'Band',
    AppLanguage.fr: 'Élastique',
  },
  'ffTaxKettlebell': {
    AppLanguage.fa: 'کتل‌بل',
    AppLanguage.en: 'Kettlebell',
    AppLanguage.ar: 'كيتل بيل',
    AppLanguage.es: 'Kettlebell',
    AppLanguage.de: 'Kettlebell',
    AppLanguage.fr: 'Kettlebell',
  },
  'ffTaxBeginner': {
    AppLanguage.fa: 'مبتدی',
    AppLanguage.en: 'Beginner',
    AppLanguage.ar: 'مبتدئ',
    AppLanguage.es: 'Principiante',
    AppLanguage.de: 'Anfänger',
    AppLanguage.fr: 'Débutant',
  },
  'ffTaxIntermediate': {
    AppLanguage.fa: 'متوسط',
    AppLanguage.en: 'Intermediate',
    AppLanguage.ar: 'متوسط',
    AppLanguage.es: 'Intermedio',
    AppLanguage.de: 'Mittelstufe',
    AppLanguage.fr: 'Intermédiaire',
  },
  'ffTaxAdvanced': {
    AppLanguage.fa: 'پیشرفته',
    AppLanguage.en: 'Advanced',
    AppLanguage.ar: 'متقدم',
    AppLanguage.es: 'Avanzado',
    AppLanguage.de: 'Fortgeschritten',
    AppLanguage.fr: 'Avancé',
  },
  'ffTaxCompound': {
    AppLanguage.fa: 'مرکب',
    AppLanguage.en: 'Compound',
    AppLanguage.ar: 'مركّب',
    AppLanguage.es: 'Compuesto',
    AppLanguage.de: 'Verbund',
    AppLanguage.fr: 'Polyarticulaire',
  },
  'ffTaxIsolation': {
    AppLanguage.fa: 'ایزوله',
    AppLanguage.en: 'Isolation',
    AppLanguage.ar: 'عزل',
    AppLanguage.es: 'Aislamiento',
    AppLanguage.de: 'Isolation',
    AppLanguage.fr: 'Isolation',
  },
  'ffTaxWarmup': {
    AppLanguage.fa: 'گرم‌کردن',
    AppLanguage.en: 'Warm-up',
    AppLanguage.ar: 'الإحماء',
    AppLanguage.es: 'Calentamiento',
    AppLanguage.de: 'Aufwärmen',
    AppLanguage.fr: 'Échauffement',
  },
  'ffTaxCooldown': {
    AppLanguage.fa: 'سردکردن',
    AppLanguage.en: 'Cool-down',
    AppLanguage.ar: 'التهدئة',
    AppLanguage.es: 'Enfriamiento',
    AppLanguage.de: 'Abkühlen',
    AppLanguage.fr: 'Retour au calme',
  },
  'ffHeroRunningNoTask': {
    AppLanguage.fa: 'رودت در جریانه؛ فقط همین یک کار.',
    AppLanguage.en: 'Your river is flowing; just this one task.',
    AppLanguage.ar: 'نهرك يتدفق؛ هذه المهمة فقط.',
    AppLanguage.es: 'Tu río está fluyendo; solo esta tarea.',
    AppLanguage.de: 'Dein Fluss fließt; nur diese eine Aufgabe.',
    AppLanguage.fr: 'Ta rivière coule ; juste cette tâche.',
  },
  'ffHeroRunningTask': {
    AppLanguage.fa: 'رودت در جریانه؛ «{x}» رو تا ته برو.',
    AppLanguage.en: 'Your river is flowing; take “{x}” all the way.',
    AppLanguage.ar: 'نهرك يتدفق؛ أكمل «{x}» حتى النهاية.',
    AppLanguage.es: 'Tu río está fluyendo; lleva «{x}» hasta el final.',
    AppLanguage.de: 'Dein Fluss fließt; bring „{x}“ bis ans Ende.',
    AppLanguage.fr: 'Ta rivière coule ; mène « {x} » jusqu\'au bout.',
  },
  'ffHeroPaused': {
    AppLanguage.fa: 'مکث کرده؛ هر وقت آماده بودی ادامه بده.',
    AppLanguage.en: 'Paused; continue whenever you\'re ready.',
    AppLanguage.ar: 'متوقف مؤقتًا؛ تابع متى كنت جاهزًا.',
    AppLanguage.es: 'En pausa; continúa cuando estés listo.',
    AppLanguage.de: 'Pausiert; mach weiter, sobald du bereit bist.',
    AppLanguage.fr: 'En pause ; continue quand tu es prêt.',
  },
  'ffHeroBreakTurn': {
    AppLanguage.fa: 'حالا نوبت استراحته.',
    AppLanguage.en: 'Now it\'s time for a break.',
    AppLanguage.ar: 'الآن وقت الاستراحة.',
    AppLanguage.es: 'Ahora es momento de un descanso.',
    AppLanguage.de: 'Jetzt ist Zeit für eine Pause.',
    AppLanguage.fr: 'C\'est maintenant l\'heure de la pause.',
  },
  'ffHeroTodaySessions': {
    AppLanguage.fa: 'امروز {x} جلسه داشتی.',
    AppLanguage.en: 'You had {x} sessions today.',
    AppLanguage.ar: 'كان لديك {x} جلسة اليوم.',
    AppLanguage.es: 'Hoy tuviste {x} sesiones.',
    AppLanguage.de: 'Du hattest heute {x} Einheiten.',
    AppLanguage.fr: 'Tu as eu {x} séances aujourd\'hui.',
  },
  'ffHeroTapToStart': {
    AppLanguage.fa: 'با یک لمس شروع کن.',
    AppLanguage.en: 'Start with one tap.',
    AppLanguage.ar: 'ابدأ بلمسة واحدة.',
    AppLanguage.es: 'Empieza con un toque.',
    AppLanguage.de: 'Starte mit einem Tippen.',
    AppLanguage.fr: 'Commence d\'un seul toucher.',
  },
  'ffMinutesValue': {
    AppLanguage.fa: '{x} دقیقه',
    AppLanguage.en: '{x} minutes',
    AppLanguage.ar: '{x} دقيقة',
    AppLanguage.es: '{x} minutos',
    AppLanguage.de: '{x} Minuten',
    AppLanguage.fr: '{x} minutes',
  },
  'ffPausedShort': {
    AppLanguage.fa: 'مکث کرده',
    AppLanguage.en: 'Paused',
    AppLanguage.ar: 'متوقف مؤقتًا',
    AppLanguage.es: 'En pausa',
    AppLanguage.de: 'Pausiert',
    AppLanguage.fr: 'En pause',
  },
  'ffModeLockedMidSession': {
    AppLanguage.fa: 'وسط جلسه نمی‌شه حالت رو عوض کرد.',
    AppLanguage.en: 'The mode can\'t be changed mid-session.',
    AppLanguage.ar: 'لا يمكن تغيير الوضع أثناء الجلسة.',
    AppLanguage.es: 'El modo no se puede cambiar en mitad de la sesión.',
    AppLanguage.de:
        'Der Modus kann mitten in der Einheit nicht gewechselt werden.',
    AppLanguage.fr: 'Le mode ne peut pas être changé en pleine séance.',
  },
  'ffRiverCalmTitle': {
    AppLanguage.fa: 'رود هنوز آرومه',
    AppLanguage.en: 'The river is still calm',
    AppLanguage.ar: 'النهر ما زال هادئًا',
    AppLanguage.es: 'El río aún está en calma',
    AppLanguage.de: 'Der Fluss ist noch ruhig',
    AppLanguage.fr: 'La rivière est encore calme',
  },
  'ffWeekTotalSemantic': {
    AppLanguage.fa: '۷ روز گذشته، مجموع {x} دقیقه',
    AppLanguage.en: 'Last 7 days, {x} minutes in total',
    AppLanguage.ar: 'آخر ٧ أيام، مجموع {x} دقيقة',
    AppLanguage.es: 'Últimos 7 días, {x} minutos en total',
    AppLanguage.de: 'Letzte 7 Tage, insgesamt {x} Minuten',
    AppLanguage.fr: '7 derniers jours, {x} minutes au total',
  },
  'ffDecreaseLabel': {
    AppLanguage.fa: 'کم کردن {x}',
    AppLanguage.en: 'Decrease {x}',
    AppLanguage.ar: 'تقليل {x}',
    AppLanguage.es: 'Disminuir {x}',
    AppLanguage.de: '{x} verringern',
    AppLanguage.fr: 'Diminuer {x}',
  },
  'ffIncreaseLabel': {
    AppLanguage.fa: 'زیاد کردن {x}',
    AppLanguage.en: 'Increase {x}',
    AppLanguage.ar: 'زيادة {x}',
    AppLanguage.es: 'Aumentar {x}',
    AppLanguage.de: '{x} erhöhen',
    AppLanguage.fr: 'Augmenter {x}',
  },
  'ffNoTaskSubtitle': {
    AppLanguage.fa: 'فقط جریان، بدون سنگ مشخصی روی مسیر',
    AppLanguage.en: 'Just flow, with no particular stone on the path',
    AppLanguage.ar: 'تدفق فقط، دون حجر معين على الطريق',
    AppLanguage.es: 'Solo flujo, sin ninguna piedra en el camino',
    AppLanguage.de: 'Nur Flow, ohne bestimmten Stein auf dem Weg',
    AppLanguage.fr: 'Juste le flux, sans pierre particulière sur le chemin',
  },
  'ffNoTaskOnPathTitle': {
    AppLanguage.fa: 'کاری روی مسیر نیست',
    AppLanguage.en: 'No task on the path',
    AppLanguage.ar: 'لا مهمة على الطريق',
    AppLanguage.es: 'No hay tarea en el camino',
    AppLanguage.de: 'Keine Aufgabe auf dem Weg',
    AppLanguage.fr: 'Aucune tâche sur le chemin',
  },
  'ffFocusDoneTaskBody': {
    AppLanguage.fa: 'تمرکز روی «{x}» تموم شد؛ یه نفس عمیق، بعد استراحت کن.',
    AppLanguage.en: 'Focus on “{x}” is done; take a deep breath, then rest.',
    AppLanguage.ar: 'انتهى التركيز على «{x}»؛ خذ نفسًا عميقًا ثم استرح.',
    AppLanguage.es:
        'La concentración en «{x}» terminó; respira hondo y luego descansa.',
    AppLanguage.de:
        'Fokus auf „{x}“ ist geschafft; atme tief durch und ruh dich dann aus.',
    AppLanguage.fr:
        'La concentration sur « {x} » est terminée ; respire profondément, puis repose-toi.',
  },
  'ffGrowthPausedCaption': {
    AppLanguage.fa:
        'رشدش مکث کرده؛ گیاهت پژمرده نمی‌شه و از همین‌جا ادامه می‌ده، هر وقت که برگردی.',
    AppLanguage.en:
        'Its growth is paused; your plant won\'t wither and will continue right from here whenever you return.',
    AppLanguage.ar:
        'نموّها متوقف مؤقتًا؛ نبتتك لن تذبل وستتابع من هنا متى عدت.',
    AppLanguage.es:
        'Su crecimiento está en pausa; tu planta no se marchitará y seguirá desde aquí cuando vuelvas.',
    AppLanguage.de:
        'Ihr Wachstum pausiert; deine Pflanze verwelkt nicht und wächst genau hier weiter, wann immer du zurückkehrst.',
    AppLanguage.fr:
        'Sa croissance est en pause ; ta plante ne fanera pas et reprendra d\'ici même quand tu reviendras.',
  },
  'ffGrowthRunningCaption': {
    AppLanguage.fa: 'گیاه تمرکزت داره رشد می‌کنه؛ الان {x}ه.',
    AppLanguage.en: 'Your focus plant is growing; it\'s now a {x}.',
    AppLanguage.ar: 'نبتة تركيزك تنمو؛ إنها الآن {x}.',
    AppLanguage.es: 'Tu planta de concentración está creciendo; ahora es {x}.',
    AppLanguage.de: 'Deine Fokus-Pflanze wächst; sie ist jetzt {x}.',
    AppLanguage.fr:
        'Ta plante de concentration pousse ; c\'est maintenant {x}.',
  },
  'ffGrowthPlantedCaption': {
    AppLanguage.fa: 'آفرین! درختت توی بیشهٔ باغ کاشته شد. حالا استراحت کن.',
    AppLanguage.en:
        'Well done! Your tree was planted in the focus grove. Now rest.',
    AppLanguage.ar: 'أحسنت! زُرعت شجرتك في بستان الحديقة. استرح الآن.',
    AppLanguage.es:
        '¡Bien hecho! Tu árbol se plantó en el bosque de concentración. Ahora descansa.',
    AppLanguage.de:
        'Gut gemacht! Dein Baum wurde im Fokus-Hain gepflanzt. Ruh dich jetzt aus.',
    AppLanguage.fr:
        'Bravo ! Ton arbre a été planté dans le bosquet de concentration. Repose-toi maintenant.',
  },
  'ffGrowthIdleCaption': {
    AppLanguage.fa:
        'با شروع پومودورو، این دانه کم‌کم رشد می‌کنه و با تموم شدن جلسه، درختش توی بیشهٔ باغ کاشته می‌شه.',
    AppLanguage.en:
        'When focus starts, this seed grows little by little, and when the session ends, its tree is planted in the focus grove.',
    AppLanguage.ar:
        'عند بدء البومودورو، تنمو هذه البذرة شيئًا فشيئًا، وعند انتهاء الجلسة تُزرع شجرتها في بستان الحديقة.',
    AppLanguage.es:
        'Al empezar la concentración, esta semilla crece poco a poco y, al terminar la sesión, su árbol se planta en el bosque de concentración.',
    AppLanguage.de:
        'Wenn der Fokus beginnt, wächst dieser Samen nach und nach, und am Ende der Einheit wird sein Baum im Fokus-Hain gepflanzt.',
    AppLanguage.fr:
        'Quand la concentration commence, cette graine pousse peu à peu, et à la fin de la séance, son arbre est planté dans le bosquet de concentration.',
  },
  'ffStageSeed': {
    AppLanguage.fa: 'دانه',
    AppLanguage.en: 'seed',
    AppLanguage.ar: 'بذرة',
    AppLanguage.es: 'semilla',
    AppLanguage.de: 'Samen',
    AppLanguage.fr: 'graine',
  },
  'ffStageSprout': {
    AppLanguage.fa: 'جوانه',
    AppLanguage.en: 'sprout',
    AppLanguage.ar: 'برعم',
    AppLanguage.es: 'brote',
    AppLanguage.de: 'Spross',
    AppLanguage.fr: 'pousse',
  },
  'ffStageSapling': {
    AppLanguage.fa: 'نهال',
    AppLanguage.en: 'sapling',
    AppLanguage.ar: 'شتلة',
    AppLanguage.es: 'plantón',
    AppLanguage.de: 'Setzling',
    AppLanguage.fr: 'jeune plant',
  },
  'ffStageGrowing': {
    AppLanguage.fa: 'گیاه در حال رشد',
    AppLanguage.en: 'growing plant',
    AppLanguage.ar: 'نبتة نامية',
    AppLanguage.es: 'planta en crecimiento',
    AppLanguage.de: 'wachsende Pflanze',
    AppLanguage.fr: 'plante en croissance',
  },
  'ffStageBlooming': {
    AppLanguage.fa: 'گل‌داده',
    AppLanguage.en: 'blooming',
    AppLanguage.ar: 'مزهرة',
    AppLanguage.es: 'en flor',
    AppLanguage.de: 'blühend',
    AppLanguage.fr: 'en fleurs',
  },
  'ffGrowthSemantic': {
    AppLanguage.fa: 'گیاه تمرکز، مرحلهٔ {x}، {y} درصد رشد کرده',
    AppLanguage.en: 'Focus plant, {x} stage, grown {y} percent',
    AppLanguage.ar: 'نبتة التركيز، مرحلة {x}، نمت {y} بالمئة',
    AppLanguage.es:
        'Planta de concentración, etapa {x}, ha crecido {y} por ciento',
    AppLanguage.de: 'Fokus-Pflanze, Stufe {x}, {y} Prozent gewachsen',
    AppLanguage.fr:
        'Plante de concentration, stade {x}, a poussé de {y} pour cent',
  },
  'ffGroveTitle': {
    AppLanguage.fa: 'بیشهٔ باغ تو',
    AppLanguage.en: 'Your focus grove',
    AppLanguage.ar: 'بستان تركيزك',
    AppLanguage.es: 'Tu bosque de concentración',
    AppLanguage.de: 'Dein Fokus-Hain',
    AppLanguage.fr: 'Ton bosquet de concentration',
  },
  'ffGroveEmptySubtitle': {
    AppLanguage.fa: 'هر جلسهٔ پومودوروی که تموم کنی، یه درخت اینجا می‌کاره.',
    AppLanguage.en: 'Every Pomodoro session you finish plants a tree here.',
    AppLanguage.ar: 'كل جلسة بومودورو تنهيها تزرع شجرة هنا.',
    AppLanguage.es:
        'Cada sesión de concentración que termines planta un árbol aquí.',
    AppLanguage.de: 'Jede beendete Fokus-Einheit pflanzt hier einen Baum.',
    AppLanguage.fr:
        'Chaque séance Pomodoro terminée plante un arbre ici.',
  },
  'ffGroveSubtitle': {
    AppLanguage.fa: '{x} درخت کاشته‌شده • {y} دقیقه پومودورو',
    AppLanguage.en: '{x} trees planted • {y} minutes of Pomodoro',
    AppLanguage.ar: '{x} شجرة مزروعة • {y} دقيقة تركيز',
    AppLanguage.es: '{x} árboles plantados • {y} minutos de concentración',
    AppLanguage.de: '{x} Bäume gepflanzt • {y} Minuten Fokus',
    AppLanguage.fr: '{x} arbres plantés • {y} minutes de Pomodoro',
  },
  'ffGroveEmptyTitle': {
    AppLanguage.fa: 'بیشه هنوز خالیه',
    AppLanguage.en: 'The grove is still empty',
    AppLanguage.ar: 'البستان ما زال فارغًا',
    AppLanguage.es: 'El bosque aún está vacío',
    AppLanguage.de: 'Der Hain ist noch leer',
    AppLanguage.fr: 'Le bosquet est encore vide',
  },
  'ffGroveEmptyBody': {
    AppLanguage.fa:
        'اولین جلسهٔ پومودوروت رو تموم کن تا اولین درختت اینجا کاشته بشه. اگه وسط جلسه مکث کنی، گیاهت پژمرده نمی‌شه؛ رشدش فقط مکث می‌کنه.',
    AppLanguage.en:
        'Finish your first Pomodoro session so your first tree is planted here. If you pause mid-session, your plant won\'t wither; its growth just pauses.',
    AppLanguage.ar:
        'أنهِ أول جلسة بومودورو لتُزرع أول شجرة لك هنا. إذا توقفت أثناء الجلسة، لن تذبل نبتتك؛ نموّها يتوقف مؤقتًا فقط.',
    AppLanguage.es:
        'Termina tu primera sesión de concentración para que tu primer árbol se plante aquí. Si pausas en mitad de la sesión, tu planta no se marchitará; su crecimiento solo se pausa.',
    AppLanguage.de:
        'Beende deine erste Fokus-Einheit, damit dein erster Baum hier gepflanzt wird. Wenn du mitten in der Einheit pausierst, verwelkt deine Pflanze nicht; ihr Wachstum pausiert nur.',
    AppLanguage.fr:
        'Termine ta première séance Pomodoro pour que ton premier arbre soit planté ici. Si tu fais une pause en pleine séance, ta plante ne fanera pas ; sa croissance se met simplement en pause.',
  },
  'ffGroveSemantic': {
    AppLanguage.fa: '{x} درخت در بیشهٔ باغ، مجموع {y} دقیقه پومودورو',
    AppLanguage.en:
        '{x} trees in the focus grove, {y} minutes of Pomodoro in total',
    AppLanguage.ar: '{x} شجرة في بستان الحديقة، مجموع {y} دقيقة تركيز',
    AppLanguage.es:
        '{x} árboles en el bosque de concentración, {y} minutos de concentración en total',
    AppLanguage.de: '{x} Bäume im Fokus-Hain, insgesamt {y} Minuten Fokus',
    AppLanguage.fr:
        '{x} arbres dans le bosquet de concentration, {y} minutes de Pomodoro au total',
  },
  'ffGroveHiddenTrees': {
    AppLanguage.fa: 'و {x} درخت دیگه هم توی بیشه‌ته.',
    AppLanguage.en: 'And {x} more trees are in your grove too.',
    AppLanguage.ar: 'وهناك {x} شجرة أخرى في بستانك أيضًا.',
    AppLanguage.es: 'Y hay {x} árboles más en tu bosque.',
    AppLanguage.de: 'Und {x} weitere Bäume stehen auch in deinem Hain.',
    AppLanguage.fr: 'Et {x} arbres de plus sont aussi dans ton bosquet.',
  },
  'ffPomoPresetClassic': {
    AppLanguage.fa: 'کلاسیک ۲۵/۵',
    AppLanguage.en: 'Classic 25/5',
    AppLanguage.ar: 'الكلاسيكي ٢٥/٥',
    AppLanguage.es: 'Clásico 25/5',
    AppLanguage.de: 'Klassisch 25/5',
    AppLanguage.fr: 'Classique 25/5',
  },
  'ffPomoPresetDeep': {
    AppLanguage.fa: 'عمیق ۵۰/۱۰',
    AppLanguage.en: 'Deep 50/10',
    AppLanguage.ar: 'العميق ٥٠/١٠',
    AppLanguage.es: 'Profundo 50/10',
    AppLanguage.de: 'Tief 50/10',
    AppLanguage.fr: 'Profond 50/10',
  },
  'ffPomoPresetGentle': {
    AppLanguage.fa: 'ملایم ۱۵/۳',
    AppLanguage.en: 'Gentle 15/3',
    AppLanguage.ar: 'اللطيف ١٥/٣',
    AppLanguage.es: 'Suave 15/3',
    AppLanguage.de: 'Sanft 15/3',
    AppLanguage.fr: 'Doux 15/3',
  },
  'ffPomoPresetCustom': {
    AppLanguage.fa: 'سفارشی',
    AppLanguage.en: 'Custom',
    AppLanguage.ar: 'مخصص',
    AppLanguage.es: 'Personalizado',
    AppLanguage.de: 'Individuell',
    AppLanguage.fr: 'Personnalisé',
  },
  'ffPomoInterruption': {
    AppLanguage.fa: 'ثبت حواس‌پرتی',
    AppLanguage.en: 'Log interruption',
    AppLanguage.ar: 'تسجيل مقاطعة',
    AppLanguage.es: 'Registrar distracción',
    AppLanguage.de: 'Ablenkung notieren',
    AppLanguage.fr: 'Noter une distraction',
  },
  'ffPomoInterruptionInternal': {
    AppLanguage.fa: 'فکر خودم',
    AppLanguage.en: 'My own thought',
    AppLanguage.ar: 'فكرتي',
    AppLanguage.es: 'Mi propio pensamiento',
    AppLanguage.de: 'Eigener Gedanke',
    AppLanguage.fr: 'Ma propre pensée',
  },
  'ffPomoInterruptionExternal': {
    AppLanguage.fa: 'از بیرون',
    AppLanguage.en: 'From outside',
    AppLanguage.ar: 'من الخارج',
    AppLanguage.es: 'Externa',
    AppLanguage.de: 'Von außen',
    AppLanguage.fr: 'De l’extérieur',
  },
  'ffPomoInterruptionHint': {
    AppLanguage.fa: 'بنویسش و برگرد به کارت؛ بعداً بهش می‌رسی',
    AppLanguage.en:
        'Write it down and return to your task; you will get to it later',
    AppLanguage.ar: 'اكتبها وعد إلى مهمتك؛ ستصل إليها لاحقًا',
    AppLanguage.es: 'Anótalo y vuelve a tu tarea; ya lo atenderás',
    AppLanguage.de:
        'Notiere es und kehre zur Aufgabe zurück; später kümmerst du dich darum',
    AppLanguage.fr:
        'Note-le et reviens à ta tâche ; tu t’en occuperas plus tard',
  },
  'ffPomoInterruptionSaved': {
    AppLanguage.fa: 'ثبت شد؛ ادامه بده',
    AppLanguage.en: 'Saved; keep going',
    AppLanguage.ar: 'تم الحفظ؛ واصل',
    AppLanguage.es: 'Guardado; sigue',
    AppLanguage.de: 'Gespeichert; weiter geht’s',
    AppLanguage.fr: 'Enregistré ; continue',
  },
  'ffPomoInterruptionsThis': {
    AppLanguage.fa: 'حواس‌پرتی‌های این جلسه',
    AppLanguage.en: 'Interruptions this session',
    AppLanguage.ar: 'مقاطعات هذه الجلسة',
    AppLanguage.es: 'Distracciones de esta sesión',
    AppLanguage.de: 'Ablenkungen dieser Einheit',
    AppLanguage.fr: 'Distractions de cette séance',
  },
  'ffPomoVoid': {
    AppLanguage.fa: 'باطل کردن پومودورو',
    AppLanguage.en: 'Void pomodoro',
    AppLanguage.ar: 'إلغاء البومودورو',
    AppLanguage.es: 'Anular pomodoro',
    AppLanguage.de: 'Pomodoro verwerfen',
    AppLanguage.fr: 'Annuler le pomodoro',
  },
  'ffPomoVoidTitle': {
    AppLanguage.fa: 'این پومودورو باطل شود؟',
    AppLanguage.en: 'Void this pomodoro?',
    AppLanguage.ar: 'هل تُلغي هذا البومودورو؟',
    AppLanguage.es: '¿Anular este pomodoro?',
    AppLanguage.de: 'Diesen Pomodoro verwerfen?',
    AppLanguage.fr: 'Annuler ce pomodoro ?',
  },
  'ffPomoVoidBody': {
    AppLanguage.fa:
        'پومودوروی رها‌شده شمرده نمی‌شود؛ دقیقه‌های واقعی و دلیلش ثبت می‌شود',
    AppLanguage.en:
        'An abandoned pomodoro does not count; its real minutes and reason are recorded',
    AppLanguage.ar:
        'البومودورو المهجور لا يُحتسب؛ تُسجَّل دقائقه الحقيقية وسببه',
    AppLanguage.es:
        'Un pomodoro abandonado no cuenta; se registran sus minutos reales y el motivo',
    AppLanguage.de:
        'Ein abgebrochener Pomodoro zählt nicht; echte Minuten und Grund werden festgehalten',
    AppLanguage.fr:
        'Un pomodoro abandonné ne compte pas ; ses minutes réelles et la raison sont enregistrées',
  },
  'ffPomoVoidInterruption': {
    AppLanguage.fa: 'حواس‌پرتی',
    AppLanguage.en: 'Interruption',
    AppLanguage.ar: 'مقاطعة',
    AppLanguage.es: 'Distracción',
    AppLanguage.de: 'Ablenkung',
    AppLanguage.fr: 'Distraction',
  },
  'ffPomoVoidWrongTask': {
    AppLanguage.fa: 'کار اشتباه بود',
    AppLanguage.en: 'Wrong task',
    AppLanguage.ar: 'مهمة خاطئة',
    AppLanguage.es: 'Tarea equivocada',
    AppLanguage.de: 'Falsche Aufgabe',
    AppLanguage.fr: 'Mauvaise tâche',
  },
  'ffPomoVoidTired': {
    AppLanguage.fa: 'خسته‌ام',
    AppLanguage.en: 'Tired',
    AppLanguage.ar: 'متعب',
    AppLanguage.es: 'Cansancio',
    AppLanguage.de: 'Müde',
    AppLanguage.fr: 'Fatigue',
  },
  'ffPomoVoidEmergency': {
    AppLanguage.fa: 'کار فوری',
    AppLanguage.en: 'Emergency',
    AppLanguage.ar: 'طارئ',
    AppLanguage.es: 'Urgencia',
    AppLanguage.de: 'Notfall',
    AppLanguage.fr: 'Urgence',
  },
  'ffPomoVoidOther': {
    AppLanguage.fa: 'دلیل دیگر',
    AppLanguage.en: 'Other reason',
    AppLanguage.ar: 'سبب آخر',
    AppLanguage.es: 'Otro motivo',
    AppLanguage.de: 'Anderer Grund',
    AppLanguage.fr: 'Autre raison',
  },
  'ffPomoStatusVoided': {
    AppLanguage.fa: 'باطل‌شده',
    AppLanguage.en: 'Voided',
    AppLanguage.ar: 'ملغي',
    AppLanguage.es: 'Anulado',
    AppLanguage.de: 'Verworfen',
    AppLanguage.fr: 'Annulé',
  },
  'ffPomoReviewTitle': {
    AppLanguage.fa: 'مرور کوتاه',
    AppLanguage.en: 'Quick review',
    AppLanguage.ar: 'مراجعة سريعة',
    AppLanguage.es: 'Repaso rápido',
    AppLanguage.de: 'Kurze Rückschau',
    AppLanguage.fr: 'Petit bilan',
  },
  'ffPomoReviewHint': {
    AppLanguage.fa: 'چه چیزی انجام شد؟ چه چیزی حواست را پرت کرد؟',
    AppLanguage.en: 'What got done? What pulled you away?',
    AppLanguage.ar: 'ما الذي أُنجز؟ وما الذي شتّتك؟',
    AppLanguage.es: '¿Qué lograste? ¿Qué te distrajo?',
    AppLanguage.de: 'Was wurde geschafft? Was hat abgelenkt?',
    AppLanguage.fr: 'Qu’est-ce qui est fait ? Qu’est-ce qui t’a distrait ?',
  },
  'ffPomoReviewSave': {
    AppLanguage.fa: 'ثبت مرور',
    AppLanguage.en: 'Save review',
    AppLanguage.ar: 'حفظ المراجعة',
    AppLanguage.es: 'Guardar repaso',
    AppLanguage.de: 'Rückschau speichern',
    AppLanguage.fr: 'Enregistrer le bilan',
  },
  'ffPomoBreakGuideShort': {
    AppLanguage.fa:
        'استراحت کوتاه: بلند شو، آب بخور، چشم‌ها را از صفحه بردار؛ سراغ فید نرو',
    AppLanguage.en:
        'Short break: stand up, drink water, look away from the screen; skip the feed',
    AppLanguage.ar:
        'استراحة قصيرة: قف، اشرب الماء، أبعد عينيك عن الشاشة؛ تجنّب الخلاصات',
    AppLanguage.es:
        'Descanso corto: levántate, bebe agua, aparta la vista de la pantalla; nada de feeds',
    AppLanguage.de:
        'Kurze Pause: Aufstehen, Wasser trinken, weg vom Bildschirm; kein Feed',
    AppLanguage.fr:
        'Petite pause : lève-toi, bois de l’eau, détourne les yeux de l’écran ; pas de fil d’actu',
  },
  'ffPomoBreakGuideLong': {
    AppLanguage.fa:
        'استراحت بلند: راه برو، کشش بده، هوای تازه بگیر؛ ذهنت را واقعاً رها کن',
    AppLanguage.en:
        'Long break: walk, stretch, get fresh air; truly let your mind go',
    AppLanguage.ar:
        'استراحة طويلة: امشِ، تمدّد، استنشق هواءً نقيًا؛ حرّر ذهنك فعلًا',
    AppLanguage.es:
        'Descanso largo: camina, estírate, toma aire fresco; suelta la mente de verdad',
    AppLanguage.de:
        'Lange Pause: Gehen, dehnen, frische Luft; den Kopf wirklich frei machen',
    AppLanguage.fr:
        'Grande pause : marche, étire-toi, prends l’air ; libère vraiment ton esprit',
  },
  'ffPomoEstimateVsActual': {
    AppLanguage.fa: 'برآورد {x} پومودورو، انجام‌شده {y}',
    AppLanguage.en: 'Estimated {x} pomodoros, done {y}',
    AppLanguage.ar: 'التقدير {x} بومودورو، أُنجز {y}',
    AppLanguage.es: 'Estimado {x} pomodoros, hechos {y}',
    AppLanguage.de: 'Geschätzt {x} Pomodoros, erledigt {y}',
    AppLanguage.fr: 'Estimé {x} pomodoros, faits {y}',
  },
  'ffPomoEstimateSet': {
    AppLanguage.fa: 'برآورد پومودورو',
    AppLanguage.en: 'Pomodoro estimate',
    AppLanguage.ar: 'تقدير البومودورو',
    AppLanguage.es: 'Estimación de pomodoros',
    AppLanguage.de: 'Pomodoro-Schätzung',
    AppLanguage.fr: 'Estimation en pomodoros',
  },
  'ffPomoShouldSplit': {
    AppLanguage.fa: 'این کار بزرگ است؛ به تکه‌های کوچک‌تر تقسیمش کن',
    AppLanguage.en: 'This task is big; split it into smaller pieces',
    AppLanguage.ar: 'هذه المهمة كبيرة؛ قسّمها إلى أجزاء أصغر',
    AppLanguage.es: 'Esta tarea es grande; divídela en partes menores',
    AppLanguage.de: 'Diese Aufgabe ist groß; teile sie in kleinere Stücke',
    AppLanguage.fr:
        'Cette tâche est grande ; divise-la en morceaux plus petits',
  },
  'ffPomoStrict': {
    AppLanguage.fa: 'حالت سخت‌گیرانه',
    AppLanguage.en: 'Strict mode',
    AppLanguage.ar: 'الوضع الصارم',
    AppLanguage.es: 'Modo estricto',
    AppLanguage.de: 'Strenger Modus',
    AppLanguage.fr: 'Mode strict',
  },
  'ffPomoStrictNote': {
    AppLanguage.fa:
        'بیرون رفتن از اپ وسط تمرکز به‌عنوان حواس‌پرتی ثبت می‌شود؛ اپ نمی‌تواند برنامه‌های دیگر را ببندد',
    AppLanguage.en:
        'Leaving the app mid-focus is logged as an interruption; the app cannot block other apps',
    AppLanguage.ar:
        'مغادرة التطبيق أثناء التركيز تُسجَّل كمقاطعة؛ لا يستطيع التطبيق حظر التطبيقات الأخرى',
    AppLanguage.es:
        'Salir de la app durante el enfoque se registra como distracción; la app no puede bloquear otras apps',
    AppLanguage.de:
        'Die App mitten im Fokus zu verlassen wird als Ablenkung gezählt; andere Apps kann sie nicht sperren',
    AppLanguage.fr:
        'Quitter l’app en pleine concentration est noté comme distraction ; l’app ne peut pas bloquer les autres apps',
  },
  'ffPomoLeftApp': {
    AppLanguage.fa: 'وسط تمرکز از اپ بیرون رفتی و به‌عنوان حواس‌پرتی ثبت شد',
    AppLanguage.en:
        'You left the app mid-focus; it was logged as an interruption',
    AppLanguage.ar: 'غادرت التطبيق أثناء التركيز؛ سُجّلت كمقاطعة',
    AppLanguage.es:
        'Saliste de la app durante el enfoque; se registró como distracción',
    AppLanguage.de:
        'Du hast die App mitten im Fokus verlassen; als Ablenkung gezählt',
    AppLanguage.fr:
        'Tu as quitté l’app en pleine concentration ; noté comme distraction',
  },
  'ffPomoVibrate': {
    AppLanguage.fa: 'لرزش پایان مرحله',
    AppLanguage.en: 'Vibrate at phase end',
    AppLanguage.ar: 'اهتزاز عند انتهاء المرحلة',
    AppLanguage.es: 'Vibrar al terminar la fase',
    AppLanguage.de: 'Vibration am Phasenende',
    AppLanguage.fr: 'Vibrer à la fin de la phase',
  },
  'ffPomoStatsMonth': {
    AppLanguage.fa: '۳۰ روز اخیر',
    AppLanguage.en: 'Last 30 days',
    AppLanguage.ar: 'آخر ٣٠ يومًا',
    AppLanguage.es: 'Últimos 30 días',
    AppLanguage.de: 'Letzte 30 Tage',
    AppLanguage.fr: '30 derniers jours',
  },
  'ffPomoCompletionRate': {
    AppLanguage.fa: 'نرخ تکمیل',
    AppLanguage.en: 'Completion rate',
    AppLanguage.ar: 'معدل الإكمال',
    AppLanguage.es: 'Tasa de finalización',
    AppLanguage.de: 'Abschlussquote',
    AppLanguage.fr: 'Taux d’achèvement',
  },
  'ffPomoVoidedCount': {
    AppLanguage.fa: 'باطل‌شده',
    AppLanguage.en: 'Voided',
    AppLanguage.ar: 'الملغية',
    AppLanguage.es: 'Anulados',
    AppLanguage.de: 'Verworfen',
    AppLanguage.fr: 'Annulés',
  },
  'ffPomoInterruptionsTotal': {
    AppLanguage.fa: 'حواس‌پرتی‌ها',
    AppLanguage.en: 'Interruptions',
    AppLanguage.ar: 'المقاطعات',
    AppLanguage.es: 'Distracciones',
    AppLanguage.de: 'Ablenkungen',
    AppLanguage.fr: 'Distractions',
  },
  'ffPomoBestHour': {
    AppLanguage.fa: 'بهترین ساعت تمرکز',
    AppLanguage.en: 'Best focus hour',
    AppLanguage.ar: 'أفضل ساعة تركيز',
    AppLanguage.es: 'Mejor hora de enfoque',
    AppLanguage.de: 'Beste Fokusstunde',
    AppLanguage.fr: 'Meilleure heure de concentration',
  },
  'ffPomoPerTask': {
    AppLanguage.fa: 'تمرکز به‌ازای کار',
    AppLanguage.en: 'Focus per task',
    AppLanguage.ar: 'التركيز حسب المهمة',
    AppLanguage.es: 'Enfoque por tarea',
    AppLanguage.de: 'Fokus pro Aufgabe',
    AppLanguage.fr: 'Concentration par tâche',
  },
  'ffPomoRecentInterruptions': {
    AppLanguage.fa: 'حواس‌پرتی‌های اخیر',
    AppLanguage.en: 'Recent interruptions',
    AppLanguage.ar: 'المقاطعات الأخيرة',
    AppLanguage.es: 'Distracciones recientes',
    AppLanguage.de: 'Letzte Ablenkungen',
    AppLanguage.fr: 'Distractions récentes',
  },
  'ffPomoNoInterruptions': {
    AppLanguage.fa: 'هنوز حواس‌پرتی‌ای ثبت نشده است',
    AppLanguage.en: 'No interruptions logged yet',
    AppLanguage.ar: 'لا مقاطعات مسجلة بعد',
    AppLanguage.es: 'Aún no hay distracciones registradas',
    AppLanguage.de: 'Noch keine Ablenkungen notiert',
    AppLanguage.fr: 'Aucune distraction notée pour l’instant',
  },
  'ffPomoNoteLabel': {
    AppLanguage.fa: 'یادداشت مرور',
    AppLanguage.en: 'Review note',
    AppLanguage.ar: 'ملاحظة المراجعة',
    AppLanguage.es: 'Nota de repaso',
    AppLanguage.de: 'Rückschau-Notiz',
    AppLanguage.fr: 'Note de bilan',
  },
  'ffPomoAddNote': {
    AppLanguage.fa: 'افزودن یادداشت',
    AppLanguage.en: 'Add note',
    AppLanguage.ar: 'إضافة ملاحظة',
    AppLanguage.es: 'Añadir nota',
    AppLanguage.de: 'Notiz hinzufügen',
    AppLanguage.fr: 'Ajouter une note',
  },
  'ffPomoCycleDots': {
    AppLanguage.fa: 'چرخه {x} از {y}',
    AppLanguage.en: 'Cycle {x} of {y}',
    AppLanguage.ar: 'الدورة {x} من {y}',
    AppLanguage.es: 'Ciclo {x} de {y}',
    AppLanguage.de: 'Zyklus {x} von {y}',
    AppLanguage.fr: 'Cycle {x} sur {y}',
  },
  'ffPomodoroWord': {
    AppLanguage.fa: 'پومودورو',
    AppLanguage.en: 'Pomodoro',
    AppLanguage.ar: 'بومودورو',
    AppLanguage.es: 'Pomodoro',
    AppLanguage.de: 'Pomodoro',
    AppLanguage.fr: 'Pomodoro',
  },
  'ffPomoPurposeTitle': {
    AppLanguage.fa: 'این پومودورو برای چیست؟',
    AppLanguage.en: 'What is this Pomodoro for?',
    AppLanguage.ar: 'لأيّ شيء هذا البومودورو؟',
    AppLanguage.es: '¿Para qué es este Pomodoro?',
    AppLanguage.de: 'Wofür ist dieser Pomodoro?',
    AppLanguage.fr: 'À quoi sert ce Pomodoro ?',
  },
  'ffPomoPurposeSubtitle': {
    AppLanguage.fa: 'هدفت را انتخاب کن؛ انتخابت برای جلسه‌های بعدی هم می‌ماند.',
    AppLanguage.en:
        'Pick your purpose; it stays selected for the next sessions.',
    AppLanguage.ar: 'اختر هدفك؛ سيبقى مختارًا للجلسات التالية.',
    AppLanguage.es:
        'Elige tu propósito; quedará seleccionado para las próximas sesiones.',
    AppLanguage.de:
        'Wähle deinen Zweck; er bleibt für die nächsten Sitzungen ausgewählt.',
    AppLanguage.fr:
        'Choisis ton objectif ; il restera sélectionné pour les prochaines sessions.',
  },
  'ffPomoPurposeFocus': {
    AppLanguage.fa: 'تمرکز کلی',
    AppLanguage.en: 'General focus',
    AppLanguage.ar: 'تركيز عام',
    AppLanguage.es: 'Concentración general',
    AppLanguage.de: 'Allgemeiner Fokus',
    AppLanguage.fr: 'Concentration générale',
  },
  'ffPomoPurposeStudy': {
    AppLanguage.fa: 'مطالعه',
    AppLanguage.en: 'Study',
    AppLanguage.ar: 'الدراسة',
    AppLanguage.es: 'Estudio',
    AppLanguage.de: 'Lernen',
    AppLanguage.fr: 'Étude',
  },
  'ffPomoPurposeWork': {
    AppLanguage.fa: 'کار',
    AppLanguage.en: 'Work',
    AppLanguage.ar: 'العمل',
    AppLanguage.es: 'Trabajo',
    AppLanguage.de: 'Arbeit',
    AppLanguage.fr: 'Travail',
  },
  'ffPomoPurposeExercise': {
    AppLanguage.fa: 'ورزش',
    AppLanguage.en: 'Exercise',
    AppLanguage.ar: 'الرياضة',
    AppLanguage.es: 'Ejercicio',
    AppLanguage.de: 'Sport',
    AppLanguage.fr: 'Sport',
  },
  'ffPomoPurposeReading': {
    AppLanguage.fa: 'خواندن',
    AppLanguage.en: 'Reading',
    AppLanguage.ar: 'القراءة',
    AppLanguage.es: 'Lectura',
    AppLanguage.de: 'Lesen',
    AppLanguage.fr: 'Lecture',
  },
  'ffPomoPurposeWriting': {
    AppLanguage.fa: 'نوشتن',
    AppLanguage.en: 'Writing',
    AppLanguage.ar: 'الكتابة',
    AppLanguage.es: 'Escritura',
    AppLanguage.de: 'Schreiben',
    AppLanguage.fr: 'Écriture',
  },
  'ffPomoPurposeLanguage': {
    AppLanguage.fa: 'زبان',
    AppLanguage.en: 'Language',
    AppLanguage.ar: 'اللغة',
    AppLanguage.es: 'Idiomas',
    AppLanguage.de: 'Sprache',
    AppLanguage.fr: 'Langue',
  },
  'ffPomoPurposeMusic': {
    AppLanguage.fa: 'موسیقی',
    AppLanguage.en: 'Music',
    AppLanguage.ar: 'الموسيقى',
    AppLanguage.es: 'Música',
    AppLanguage.de: 'Musik',
    AppLanguage.fr: 'Musique',
  },
  'ffPomoPurposeMeditation': {
    AppLanguage.fa: 'مراقبه',
    AppLanguage.en: 'Meditation',
    AppLanguage.ar: 'التأمل',
    AppLanguage.es: 'Meditación',
    AppLanguage.de: 'Meditation',
    AppLanguage.fr: 'Méditation',
  },
  'ffPomoPurposeCustom': {
    AppLanguage.fa: 'سفارشی',
    AppLanguage.en: 'Custom',
    AppLanguage.ar: 'مخصّص',
    AppLanguage.es: 'Personalizado',
    AppLanguage.de: 'Eigenes',
    AppLanguage.fr: 'Personnalisé',
  },
  'ffPomoPurposeAll': {
    AppLanguage.fa: 'همه',
    AppLanguage.en: 'All',
    AppLanguage.ar: 'الكل',
    AppLanguage.es: 'Todos',
    AppLanguage.de: 'Alle',
    AppLanguage.fr: 'Tous',
  },
  'ffPomoPurposeCustomTitle': {
    AppLanguage.fa: 'هدف سفارشی',
    AppLanguage.en: 'Custom purpose',
    AppLanguage.ar: 'هدف مخصّص',
    AppLanguage.es: 'Propósito personalizado',
    AppLanguage.de: 'Eigener Zweck',
    AppLanguage.fr: 'Objectif personnalisé',
  },
  'ffPomoPurposeCustomHint': {
    AppLanguage.fa: 'مثلاً: تمرین پیانو',
    AppLanguage.en: 'e.g. Piano practice',
    AppLanguage.ar: 'مثال: التدرّب على البيانو',
    AppLanguage.es: 'p. ej. Práctica de piano',
    AppLanguage.de: 'z. B. Klavier üben',
    AppLanguage.fr: 'ex. Pratique du piano',
  },
  'ffPomoPurposeCurrent': {
    AppLanguage.fa: 'هدف: {x}',
    AppLanguage.en: 'Purpose: {x}',
    AppLanguage.ar: 'الهدف: {x}',
    AppLanguage.es: 'Propósito: {x}',
    AppLanguage.de: 'Zweck: {x}',
    AppLanguage.fr: 'Objectif : {x}',
  },
  'ffPomoPurposeStats': {
    AppLanguage.fa: 'به‌تفکیک هدف (۳۰ روز اخیر)',
    AppLanguage.en: 'By purpose (last 30 days)',
    AppLanguage.ar: 'حسب الهدف (آخر ٣٠ يومًا)',
    AppLanguage.es: 'Por propósito (últimos 30 días)',
    AppLanguage.de: 'Nach Zweck (letzte 30 Tage)',
    AppLanguage.fr: 'Par objectif (30 derniers jours)',
  },
  'ffPomoPurposeNoSessions': {
    AppLanguage.fa: 'هنوز جلسه‌ای با هدفی ثبت نشده است',
    AppLanguage.en: 'No purpose sessions logged yet',
    AppLanguage.ar: 'لا جلسات مسجّلة بهدف بعد',
    AppLanguage.es: 'Aún no hay sesiones con propósito',
    AppLanguage.de: 'Noch keine Sitzungen mit Zweck',
    AppLanguage.fr: 'Aucune session avec objectif pour l’instant',
  },
};
