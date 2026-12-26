import 'app_locale.dart';

/// Learning + coach strings (Task B migration). Every key carries
/// all six languages; templates use {0}, {1}, ... placeholders
/// filled with already-localised values (numbers, user titles).
extension LearningCoachStrings on AppStrings {
  String get lcAddGoal => _lc(language, 'lcAddGoal');
  String get lcAddPath => _lc(language, 'lcAddPath');
  String get lcAddQuestion => _lc(language, 'lcAddQuestion');
  String get lcAddStep => _lc(language, 'lcAddStep');
  String get lcAnswerLabel => _lc(language, 'lcAnswerLabel');
  String get lcCoachAccepted => _lc(language, 'lcCoachAccepted');
  String get lcCoachChipFitness => _lc(language, 'lcCoachChipFitness');
  String get lcCoachChipFocus => _lc(language, 'lcCoachChipFocus');
  String get lcCoachChipHabits => _lc(language, 'lcCoachChipHabits');
  String get lcCoachChipToday => _lc(language, 'lcCoachChipToday');
  String get lcCoachCommandHint => _lc(language, 'lcCoachCommandHint');
  String get lcCoachCommandUnknown => _lc(language, 'lcCoachCommandUnknown');
  String get lcCoachFocusEndedEarly => _lc(language, 'lcCoachFocusEndedEarly');
  String get lcCoachFocusStarted => _lc(language, 'lcCoachFocusStarted');
  String get lcCoachGeneralAdvice => _lc(language, 'lcCoachGeneralAdvice');
  String get lcCoachHello => _lc(language, 'lcCoachHello');
  String get lcCoachNoData => _lc(language, 'lcCoachNoData');
  String get lcCoachNoSuggestions => _lc(language, 'lcCoachNoSuggestions');
  String get lcCoachSectionGoals => _lc(language, 'lcCoachSectionGoals');
  String get lcCoachSectionReport => _lc(language, 'lcCoachSectionReport');
  String get lcCoachSectionSession => _lc(language, 'lcCoachSectionSession');
  String get lcCoachSectionSpecialists =>
      _lc(language, 'lcCoachSectionSpecialists');
  String get lcCoachSessionNoteLabel =>
      _lc(language, 'lcCoachSessionNoteLabel');
  String get lcCoachStatusSource => _lc(language, 'lcCoachStatusSource');
  String get lcCoachSuggestions => _lc(language, 'lcCoachSuggestions');
  String get lcCoachUndo => _lc(language, 'lcCoachUndo');
  String get lcEditPath => _lc(language, 'lcEditPath');
  String get lcGoalTargetDate => _lc(language, 'lcGoalTargetDate');
  String get lcLearningPaths => _lc(language, 'lcLearningPaths');
  String get lcLearningReviews => _lc(language, 'lcLearningReviews');
  String get lcLearningReport => _lc(language, 'lcLearningReport');
  String get lcLogStudy => _lc(language, 'lcLogStudy');
  String get lcMarkReviewDone => _lc(language, 'lcMarkReviewDone');
  String get lcNoGoals => _lc(language, 'lcNoGoals');
  String get lcNoPaths => _lc(language, 'lcNoPaths');
  String get lcNoQuestions => _lc(language, 'lcNoQuestions');
  String get lcNoReviewsDue => _lc(language, 'lcNoReviewsDue');
  String get lcNoSteps => _lc(language, 'lcNoSteps');
  String get lcPathDeleted => _lc(language, 'lcPathDeleted');
  String get lcPathDescription => _lc(language, 'lcPathDescription');
  String get lcPathTitleHint => _lc(language, 'lcPathTitleHint');
  String get lcPathTitle => _lc(language, 'lcPathTitle');
  String get lcQuestionDeleted => _lc(language, 'lcQuestionDeleted');
  String get lcQuestionLabel => _lc(language, 'lcQuestionLabel');
  String get lcQuizFinish => _lc(language, 'lcQuizFinish');
  String get lcQuizNeedsQuestions => _lc(language, 'lcQuizNeedsQuestions');
  String get lcQuizNext => _lc(language, 'lcQuizNext');
  String get lcQuizResult => _lc(language, 'lcQuizResult');
  String get lcQuizScore => _lc(language, 'lcQuizScore');
  String get lcReportBest => _lc(language, 'lcReportBest');
  String get lcReportCardEmpty => _lc(language, 'lcReportCardEmpty');
  String get lcReportEmpty => _lc(language, 'lcReportEmpty');
  String get lcReportHabitCheckIns => _lc(language, 'lcReportHabitCheckIns');
  String get lcReportLast => _lc(language, 'lcReportLast');
  String get lcReportQuitMilestones => _lc(language, 'lcReportQuitMilestones');
  String get lcReportQuitSlips => _lc(language, 'lcReportQuitSlips');
  String get lcReportQuitUrges => _lc(language, 'lcReportQuitUrges');
  String get lcReportQuizAttempts => _lc(language, 'lcReportQuizAttempts');
  String get lcReportReviewsDone => _lc(language, 'lcReportReviewsDone');
  String get lcReportSessions => _lc(language, 'lcReportSessions');
  String get lcReportStepsCompleted => _lc(language, 'lcReportStepsCompleted');
  String get lcReportStreak => _lc(language, 'lcReportStreak');
  String get lcReportStreaks => _lc(language, 'lcReportStreaks');
  String get lcReportStudyMinutes => _lc(language, 'lcReportStudyMinutes');
  String get lcReportSuggestionsAccepted =>
      _lc(language, 'lcReportSuggestionsAccepted');
  String get lcReportSuggestionsDismissed =>
      _lc(language, 'lcReportSuggestionsDismissed');
  String get lcReportTasksCompleted => _lc(language, 'lcReportTasksCompleted');
  String get lcReportTasksCreated => _lc(language, 'lcReportTasksCreated');
  String get lcReportTasksOverdue => _lc(language, 'lcReportTasksOverdue');
  String get lcSave => _lc(language, 'lcSave');
  String get lcSessionEvening => _lc(language, 'lcSessionEvening');
  String get lcSessionMidday => _lc(language, 'lcSessionMidday');
  String get lcSessionMorning => _lc(language, 'lcSessionMorning');
  String get lcSpecialistsNoData => _lc(language, 'lcSpecialistsNoData');
  String get lcSpecialistsNoSuggestions =>
      _lc(language, 'lcSpecialistsNoSuggestions');
  String get lcStartQuiz => _lc(language, 'lcStartQuiz');
  String get lcStepDeleted => _lc(language, 'lcStepDeleted');
  String get lcStepNotes => _lc(language, 'lcStepNotes');
  String get lcStepTitleHint => _lc(language, 'lcStepTitleHint');
  String get lcStepTitle => _lc(language, 'lcStepTitle');
  String get lcStudyLogged => _lc(language, 'lcStudyLogged');
  String get lcStudyMinutesHint => _lc(language, 'lcStudyMinutesHint');
  String get lcStudyMinutes => _lc(language, 'lcStudyMinutes');
  String get lcSuggestionDismissed => _lc(language, 'lcSuggestionDismissed');
  String get lcUserName => _lc(language, 'lcUserName');
  String get lcLoadFailedTitle => _lc(language, 'lcLoadFailedTitle');
  String get lcRetry => _lc(language, 'lcRetry');
  String get lcLearning => _lc(language, 'lcLearning');
  String get lcLearningBookSemantic => _lc(language, 'lcLearningBookSemantic');
  String lcMinutesValue(String a0) =>
      _fmt(_lc(language, 'lcMinutesValue'), [a0]);
  String lcHoursValue(String a0) => _fmt(_lc(language, 'lcHoursValue'), [a0]);
  String lcHoursMinutesValue(String a0, String a1) =>
      _fmt(_lc(language, 'lcHoursMinutesValue'), [a0, a1]);
  String get lcStudySoFar => _lc(language, 'lcStudySoFar');
  String get lcPlantFirstBranch => _lc(language, 'lcPlantFirstBranch');
  String lcStepsDoneSemantic(String a0, String a1) =>
      _fmt(_lc(language, 'lcStepsDoneSemantic'), [a0, a1]);
  String get lcNoBranchYet => _lc(language, 'lcNoBranchYet');
  String get lcPathNoSteps => _lc(language, 'lcPathNoSteps');
  String lcStepsOf(String a0, String a1) =>
      _fmt(_lc(language, 'lcStepsOf'), [a0, a1]);
  String lcPathProgressSemantic(String a0, String a1, String a2) =>
      _fmt(_lc(language, 'lcPathProgressSemantic'), [a0, a1, a2]);
  String lcStreakDays(String a0) => _fmt(_lc(language, 'lcStreakDays'), [a0]);
  String get lcNoReviewsToday => _lc(language, 'lcNoReviewsToday');
  String lcOfTotal(String a0, String a1) =>
      _fmt(_lc(language, 'lcOfTotal'), [a0, a1]);
  String get lcNewBranch => _lc(language, 'lcNewBranch');
  String get lcQuizNotReady => _lc(language, 'lcQuizNotReady');
  String get lcBack => _lc(language, 'lcBack');
  String get lcBranchQuiz => _lc(language, 'lcBranchQuiz');
  String lcQuestionOf(String a0, String a1) =>
      _fmt(_lc(language, 'lcQuestionOf'), [a0, a1]);
  String lcScoreOf(String a0, String a1, String a2) =>
      _fmt(_lc(language, 'lcScoreOf'), [a0, a1, a2]);
  String get lcAllLeavesGreen => _lc(language, 'lcAllLeavesGreen');
  String get lcQuizWatering => _lc(language, 'lcQuizWatering');
  String get lcBackToBranch => _lc(language, 'lcBackToBranch');
  String get lcEnterValidMinutes => _lc(language, 'lcEnterValidMinutes');
  String get lcLearningBranch => _lc(language, 'lcLearningBranch');
  String get lcSteps => _lc(language, 'lcSteps');
  String get lcNoLeafYet => _lc(language, 'lcNoLeafYet');
  String get lcQuizQuestions => _lc(language, 'lcQuizQuestions');
  String get lcNoQuestionsYetTitle => _lc(language, 'lcNoQuestionsYetTitle');
  String get lcPathNotFound => _lc(language, 'lcPathNotFound');
  String get lcValidatePathTitle => _lc(language, 'lcValidatePathTitle');
  String get lcValidateStepTitle => _lc(language, 'lcValidateStepTitle');
  String get lcValidateQuestion => _lc(language, 'lcValidateQuestion');
  String get lcValidateAnswer => _lc(language, 'lcValidateAnswer');
  String get lcStudyMinutesPositive => _lc(language, 'lcStudyMinutesPositive');
  String get lcSeedPathTitle => _lc(language, 'lcSeedPathTitle');
  String get lcSeedPathDesc => _lc(language, 'lcSeedPathDesc');
  String get lcSeedStep1 => _lc(language, 'lcSeedStep1');
  String get lcSeedStep2 => _lc(language, 'lcSeedStep2');
  String get lcSeedStep3 => _lc(language, 'lcSeedStep3');
  String get lcSeedStep4 => _lc(language, 'lcSeedStep4');
  String get lcSeedStep5 => _lc(language, 'lcSeedStep5');
  String get lcSeedStep6 => _lc(language, 'lcSeedStep6');
  String get lcSeedStep7 => _lc(language, 'lcSeedStep7');
  String get lcSeedStep8 => _lc(language, 'lcSeedStep8');
  String get lcSeedQ1 => _lc(language, 'lcSeedQ1');
  String get lcSeedA1 => _lc(language, 'lcSeedA1');
  String get lcSeedQ2 => _lc(language, 'lcSeedQ2');
  String get lcSeedA2 => _lc(language, 'lcSeedA2');
  String get lcSeedQ3 => _lc(language, 'lcSeedQ3');
  String get lcSeedA3 => _lc(language, 'lcSeedA3');
  String get lcNoSuggestionsYet => _lc(language, 'lcNoSuggestionsYet');
  String get lcNoMountainYet => _lc(language, 'lcNoMountainYet');
  String lcGoalProgressSemantic(String a0, String a1, String a2) =>
      _fmt(_lc(language, 'lcGoalProgressSemantic'), [a0, a1, a2]);
  String lcTasksOf(String a0, String a1) =>
      _fmt(_lc(language, 'lcTasksOf'), [a0, a1]);
  String lcGoalTargetValue(String a0, String a1) =>
      _fmt(_lc(language, 'lcGoalTargetValue'), [a0, a1]);
  String lcInsightTasksTitle(String a0) =>
      _fmt(_lc(language, 'lcInsightTasksTitle'), [a0]);
  String get lcInsightTasksBody => _lc(language, 'lcInsightTasksBody');
  String lcInsightHabitsTitle(String a0) =>
      _fmt(_lc(language, 'lcInsightHabitsTitle'), [a0]);
  String get lcInsightHabitsBody => _lc(language, 'lcInsightHabitsBody');
  String lcInsightOverdueTitle(String a0) =>
      _fmt(_lc(language, 'lcInsightOverdueTitle'), [a0]);
  String get lcInsightOverdueBody => _lc(language, 'lcInsightOverdueBody');
  String get lcInsightStartTitle => _lc(language, 'lcInsightStartTitle');
  String get lcInsightStartBody => _lc(language, 'lcInsightStartBody');
  String get lcReportImageFailed => _lc(language, 'lcReportImageFailed');
  String get lcShareSubject => _lc(language, 'lcShareSubject');
  String get lcShareText => _lc(language, 'lcShareText');
  String get lcShareCancelled => _lc(language, 'lcShareCancelled');
  String get lcShareFailed => _lc(language, 'lcShareFailed');
  String get lcSaveWeeklyReport => _lc(language, 'lcSaveWeeklyReport');
  String get lcReportSaved => _lc(language, 'lcReportSaved');
  String get lcSaveFailed => _lc(language, 'lcSaveFailed');
  String get lcMoodLast28 => _lc(language, 'lcMoodLast28');
  String get lcReadingMood => _lc(language, 'lcReadingMood');
  String get lcMoodNoneYet => _lc(language, 'lcMoodNoneYet');
  String lcMoodFewCheckIns(String a0) =>
      _fmt(_lc(language, 'lcMoodFewCheckIns'), [a0]);
  String lcDaysValue(String a0) => _fmt(_lc(language, 'lcDaysValue'), [a0]);
  String lcMoodDaysSemantic(String a0, String a1) =>
      _fmt(_lc(language, 'lcMoodDaysSemantic'), [a0, a1]);
  String get lcWeekReportEmptyTitle => _lc(language, 'lcWeekReportEmptyTitle');
  String get lcWeeklyReport => _lc(language, 'lcWeeklyReport');
  String get lcWeeklyTrophySemantic => _lc(language, 'lcWeeklyTrophySemantic');
  String lcTasksDoneValue(String a0) =>
      _fmt(_lc(language, 'lcTasksDoneValue'), [a0]);
  String lcDateRange(String a0, String a1) =>
      _fmt(_lc(language, 'lcDateRange'), [a0, a1]);
  String get lcWeeklyReportYours => _lc(language, 'lcWeeklyReportYours');
  String get lcRuleBased => _lc(language, 'lcRuleBased');
  String get lcActivityTrend => _lc(language, 'lcActivityTrend');
  String get lcActivityTrendCaption => _lc(language, 'lcActivityTrendCaption');
  String get lcWeekJustStarted => _lc(language, 'lcWeekJustStarted');
  String lcActivityTrendSemantic(String a0) =>
      _fmt(_lc(language, 'lcActivityTrendSemantic'), [a0]);
  String lcActivityItem(String a0, String a1, String a2) =>
      _fmt(_lc(language, 'lcActivityItem'), [a0, a1, a2]);
  String get lcTodaySuffix => _lc(language, 'lcTodaySuffix');
  String get lcListSeparator => _lc(language, 'lcListSeparator');
  String get lcWeekInsight => _lc(language, 'lcWeekInsight');
  String lcSessionTimes(String a0, String a1) =>
      _fmt(_lc(language, 'lcSessionTimes'), [a0, a1]);
  String get lcReportHonestNote => _lc(language, 'lcReportHonestNote');
  String get lcPreparingImage => _lc(language, 'lcPreparingImage');
  String get lcShareReportImage => _lc(language, 'lcShareReportImage');
  String get lcSaveReportImage => _lc(language, 'lcSaveReportImage');
  String get lcCoach => _lc(language, 'lcCoach');
  String get lcCoachBubbleSemantic => _lc(language, 'lcCoachBubbleSemantic');
  String lcSuggestionsValue(String a0) =>
      _fmt(_lc(language, 'lcSuggestionsValue'), [a0]);
  String get lcTodaySuggestions => _lc(language, 'lcTodaySuggestions');
  String lcGreetingName(String a0, String a1) =>
      _fmt(_lc(language, 'lcGreetingName'), [a0, a1]);
  String get lcOrbThinking => _lc(language, 'lcOrbThinking');
  String get lcOrbListening => _lc(language, 'lcOrbListening');
  String get lcOrbDone => _lc(language, 'lcOrbDone');
  String get lcOrbUnknown => _lc(language, 'lcOrbUnknown');
  String get lcPreparingGarden => _lc(language, 'lcPreparingGarden');
  String get lcClose => _lc(language, 'lcClose');
  String get lcWeekSat => _lc(language, 'lcWeekSat');
  String get lcWeekSun => _lc(language, 'lcWeekSun');
  String get lcWeekMon => _lc(language, 'lcWeekMon');
  String get lcWeekTue => _lc(language, 'lcWeekTue');
  String get lcWeekWed => _lc(language, 'lcWeekWed');
  String get lcWeekThu => _lc(language, 'lcWeekThu');
  String get lcWeekFri => _lc(language, 'lcWeekFri');
  String get lcMoodSun => _lc(language, 'lcMoodSun');
  String get lcMoodLeaf => _lc(language, 'lcMoodLeaf');
  String get lcMoodCloud => _lc(language, 'lcMoodCloud');
  String get lcMoodRain => _lc(language, 'lcMoodRain');
  String get lcMoodStorm => _lc(language, 'lcMoodStorm');
  String get lcMoodGardenTitle => _lc(language, 'lcMoodGardenTitle');
  String get lcMoodGardenA => _lc(language, 'lcMoodGardenA');
  String get lcMoodGardenB => _lc(language, 'lcMoodGardenB');
  String lcMoodHabitTitle(String a0) =>
      _fmt(_lc(language, 'lcMoodHabitTitle'), [a0]);
  String lcMoodHabitA(String a0) => _fmt(_lc(language, 'lcMoodHabitA'), [a0]);
  String get lcMoodHabitB => _lc(language, 'lcMoodHabitB');
  String get lcMoodFocusTitle => _lc(language, 'lcMoodFocusTitle');
  String lcMoodFocusA(String a0) => _fmt(_lc(language, 'lcMoodFocusA'), [a0]);
  String get lcMoodFocusB => _lc(language, 'lcMoodFocusB');
  String get lcYourMood => _lc(language, 'lcYourMood');
  String get lcMoodNoneBasic => _lc(language, 'lcMoodNoneBasic');
  String lcMoodSummary(String a0, String a1, String a2) =>
      _fmt(_lc(language, 'lcMoodSummary'), [a0, a1, a2]);
  String lcMoodAverageSuffix(String a0) =>
      _fmt(_lc(language, 'lcMoodAverageSuffix'), [a0]);
  String lcDayMoodSemantic(String a0, String a1, String a2, String a3) =>
      _fmt(_lc(language, 'lcDayMoodSemantic'), [a0, a1, a2, a3]);
  String get lcTodayComma => _lc(language, 'lcTodayComma');
  String get lcNoCheckIn => _lc(language, 'lcNoCheckIn');
  String lcMoodValue(String a0) => _fmt(_lc(language, 'lcMoodValue'), [a0]);
  String get lcMoodBesideGarden => _lc(language, 'lcMoodBesideGarden');
  String lcMoodCompareCaption(String a0) =>
      _fmt(_lc(language, 'lcMoodCompareCaption'), [a0]);
  String lcMoodNotEnough1(String a0, String a1) =>
      _fmt(_lc(language, 'lcMoodNotEnough1'), [a0, a1]);
  String lcMoodNotEnough2(String a0, String a1) =>
      _fmt(_lc(language, 'lcMoodNotEnough2'), [a0, a1]);
  String get lcMoodAssociationNote => _lc(language, 'lcMoodAssociationNote');
  String get lcMoodNoDifference => _lc(language, 'lcMoodNoDifference');
  String lcMoodHigherFirst(String a0) =>
      _fmt(_lc(language, 'lcMoodHigherFirst'), [a0]);
  String lcMoodHigherSecond(String a0) =>
      _fmt(_lc(language, 'lcMoodHigherSecond'), [a0]);
  String lcComparisonSemantic(
    String a0,
    String a1,
    String a2,
    String a3,
    String a4,
    String a5,
    String a6,
    String a7,
  ) => _fmt(_lc(language, 'lcComparisonSemantic'), [
    a0,
    a1,
    a2,
    a3,
    a4,
    a5,
    a6,
    a7,
  ]);
  String lcAverageOf5(String a0) => _fmt(_lc(language, 'lcAverageOf5'), [a0]);
  String lcDaysWithCheckIn(String a0) =>
      _fmt(_lc(language, 'lcDaysWithCheckIn'), [a0]);
  String lcPercent(String a0) => _fmt(_lc(language, 'lcPercent'), [a0]);
  String get lcRuleOverloadTitle => _lc(language, 'lcRuleOverloadTitle');
  String get lcRuleOverloadBody => _lc(language, 'lcRuleOverloadBody');
  String lcRuleOverloadEvidence(String a0, String a1) =>
      _fmt(_lc(language, 'lcRuleOverloadEvidence'), [a0, a1]);
  String get lcRuleOverdueTitle => _lc(language, 'lcRuleOverdueTitle');
  String get lcRuleOverdueBody => _lc(language, 'lcRuleOverdueBody');
  String lcRuleOverdueEvidence(String a0, String a1) =>
      _fmt(_lc(language, 'lcRuleOverdueEvidence'), [a0, a1]);
  String lcRuleHabitRiskTitle(String a0) =>
      _fmt(_lc(language, 'lcRuleHabitRiskTitle'), [a0]);
  String lcRuleHabitRiskBody(String a0, String a1) =>
      _fmt(_lc(language, 'lcRuleHabitRiskBody'), [a0, a1]);
  String lcRuleHabitRiskEvidence(String a0, String a1) =>
      _fmt(_lc(language, 'lcRuleHabitRiskEvidence'), [a0, a1]);
  String lcRuleTomorrowTitle(String a0) =>
      _fmt(_lc(language, 'lcRuleTomorrowTitle'), [a0]);
  String get lcRuleTomorrowBody => _lc(language, 'lcRuleTomorrowBody');
  String lcRuleTomorrowEvidence(String a0) =>
      _fmt(_lc(language, 'lcRuleTomorrowEvidence'), [a0]);
  String get lcRuleTrendTitle => _lc(language, 'lcRuleTrendTitle');
  String get lcRuleTrendBody => _lc(language, 'lcRuleTrendBody');
  String lcRuleTrendEvidence(String a0, String a1) =>
      _fmt(_lc(language, 'lcRuleTrendEvidence'), [a0, a1]);
  String get lcQuitSlipTitle => _lc(language, 'lcQuitSlipTitle');
  String lcQuitSlipBody(String a0) =>
      _fmt(_lc(language, 'lcQuitSlipBody'), [a0]);
  String lcQuitSlipEvidence(String a0) =>
      _fmt(_lc(language, 'lcQuitSlipEvidence'), [a0]);
  String lcQuitMilestoneTitle(String a0) =>
      _fmt(_lc(language, 'lcQuitMilestoneTitle'), [a0]);
  String lcQuitMilestoneBody(String a0, String a1) =>
      _fmt(_lc(language, 'lcQuitMilestoneBody'), [a0, a1]);
  String lcQuitMilestoneEvidence(String a0) =>
      _fmt(_lc(language, 'lcQuitMilestoneEvidence'), [a0]);
  String lcQuitUrge3Title(String a0) =>
      _fmt(_lc(language, 'lcQuitUrge3Title'), [a0]);
  String lcQuitUrge3BodyPath(String a0) =>
      _fmt(_lc(language, 'lcQuitUrge3BodyPath'), [a0]);
  String lcQuitUrge3BodyHabit(String a0) =>
      _fmt(_lc(language, 'lcQuitUrge3BodyHabit'), [a0]);
  String get lcQuitUrge3BodyNone => _lc(language, 'lcQuitUrge3BodyNone');
  String get lcQuitUrge3Evidence => _lc(language, 'lcQuitUrge3Evidence');
  String lcQuitUrgeWinTitle(String a0) =>
      _fmt(_lc(language, 'lcQuitUrgeWinTitle'), [a0]);
  String get lcQuitUrgeWinBody => _lc(language, 'lcQuitUrgeWinBody');
  String lcQuitUrgeWinEvidence(String a0) =>
      _fmt(_lc(language, 'lcQuitUrgeWinEvidence'), [a0]);
  String get lcQuitScreenTitle => _lc(language, 'lcQuitScreenTitle');
  String get lcQuitScreenBody => _lc(language, 'lcQuitScreenBody');
  String lcQuitScreenEvidence(String a0, String a1) =>
      _fmt(_lc(language, 'lcQuitScreenEvidence'), [a0, a1]);
  String lcStreakShortDays(String a0) =>
      _fmt(_lc(language, 'lcStreakShortDays'), [a0]);
  String lcStreakShortHours(String a0) =>
      _fmt(_lc(language, 'lcStreakShortHours'), [a0]);
  String lcStreakShortMinutes(String a0) =>
      _fmt(_lc(language, 'lcStreakShortMinutes'), [a0]);
  String get lcSesTodayTasks => _lc(language, 'lcSesTodayTasks');
  String lcSesTasksValue(String a0, String a1) =>
      _fmt(_lc(language, 'lcSesTasksValue'), [a0, a1]);
  String get lcSesCapacity => _lc(language, 'lcSesCapacity');
  String lcSesCapacityValue(String a0, String a1) =>
      _fmt(_lc(language, 'lcSesCapacityValue'), [a0, a1]);
  String get lcSesTodayHabits => _lc(language, 'lcSesTodayHabits');
  String get lcSesAllLogged => _lc(language, 'lcSesAllLogged');
  String lcSesHabitsPending(String a0) =>
      _fmt(_lc(language, 'lcSesHabitsPending'), [a0]);
  String get lcSesMorningNoteEmpty => _lc(language, 'lcSesMorningNoteEmpty');
  String get lcSesMorningNoteOverload =>
      _lc(language, 'lcSesMorningNoteOverload');
  String get lcSesMorningNoteTop => _lc(language, 'lcSesMorningNoteTop');
  String get lcSesMorningNoteHabits => _lc(language, 'lcSesMorningNoteHabits');
  String get lcSesMorningTitle => _lc(language, 'lcSesMorningTitle');
  String get lcSesProgressNoon => _lc(language, 'lcSesProgressNoon');
  String get lcSesNoTaskToday => _lc(language, 'lcSesNoTaskToday');
  String lcSesTasksDoneValue(String a0, String a1) =>
      _fmt(_lc(language, 'lcSesTasksDoneValue'), [a0, a1]);
  String get lcSesRemaining => _lc(language, 'lcSesRemaining');
  String get lcSesNothingLeft => _lc(language, 'lcSesNothingLeft');
  String lcSesTasksValueOnly(String a0) =>
      _fmt(_lc(language, 'lcSesTasksValueOnly'), [a0]);
  String get lcSesHabitsLoggedToday => _lc(language, 'lcSesHabitsLoggedToday');
  String get lcSesNoHabitLogged => _lc(language, 'lcSesNoHabitLogged');
  String get lcSesMiddayNoteNone => _lc(language, 'lcSesMiddayNoteNone');
  String get lcSesMiddayNoteAllDone => _lc(language, 'lcSesMiddayNoteAllDone');
  String get lcSesMiddayNoteLessHalf =>
      _lc(language, 'lcSesMiddayNoteLessHalf');
  String get lcSesMiddayNoteMost => _lc(language, 'lcSesMiddayNoteMost');
  String get lcSesMiddayTitle => _lc(language, 'lcSesMiddayTitle');
  String get lcSesDoneVsPlan => _lc(language, 'lcSesDoneVsPlan');
  String get lcSesNoTaskWas => _lc(language, 'lcSesNoTaskWas');
  String get lcSesOverdue => _lc(language, 'lcSesOverdue');
  String get lcSesNoOverdue => _lc(language, 'lcSesNoOverdue');
  String lcSesOverdueValue(String a0) =>
      _fmt(_lc(language, 'lcSesOverdueValue'), [a0]);
  String lcSesHabitsValue(String a0, String a1, String a2) =>
      _fmt(_lc(language, 'lcSesHabitsValue'), [a0, a1, a2]);
  String get lcSesEveningNotePerfect =>
      _lc(language, 'lcSesEveningNotePerfect');
  String lcSesEveningNoteOverdue(String a0) =>
      _fmt(_lc(language, 'lcSesEveningNoteOverdue'), [a0]);
  String get lcSesEveningNoteNone => _lc(language, 'lcSesEveningNoteNone');
  String lcSesEveningNoteLeft(String a0) =>
      _fmt(_lc(language, 'lcSesEveningNoteLeft'), [a0]);
  String get lcSesEveningTitle => _lc(language, 'lcSesEveningTitle');
  String get lcSpecTimeTitle => _lc(language, 'lcSpecTimeTitle');
  String get lcSpecTimeDesc => _lc(language, 'lcSpecTimeDesc');
  String get lcSpecLearningTitle => _lc(language, 'lcSpecLearningTitle');
  String get lcSpecLearningDesc => _lc(language, 'lcSpecLearningDesc');
  String get lcSpecFitnessTitle => _lc(language, 'lcSpecFitnessTitle');
  String get lcSpecFitnessDesc => _lc(language, 'lcSpecFitnessDesc');
  String get lcSpecCalmTitle => _lc(language, 'lcSpecCalmTitle');
  String get lcSpecCalmDesc => _lc(language, 'lcSpecCalmDesc');
  String get lcSpecBusinessTitle => _lc(language, 'lcSpecBusinessTitle');
  String get lcSpecBusinessDesc => _lc(language, 'lcSpecBusinessDesc');
  String get lcSpecTechnicalTitle => _lc(language, 'lcSpecTechnicalTitle');
  String get lcSpecTechnicalDesc => _lc(language, 'lcSpecTechnicalDesc');
  String get lcSpecLanguageTitle => _lc(language, 'lcSpecLanguageTitle');
  String get lcSpecLanguageDesc => _lc(language, 'lcSpecLanguageDesc');
  String get lcSpecMusicTitle => _lc(language, 'lcSpecMusicTitle');
  String get lcSpecMusicDesc => _lc(language, 'lcSpecMusicDesc');
  String lcSpecUndatedTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecUndatedTitle'), [a0]);
  String get lcSpecUndatedBody => _lc(language, 'lcSpecUndatedBody');
  String lcSpecUndatedEvidence(String a0, String a1) =>
      _fmt(_lc(language, 'lcSpecUndatedEvidence'), [a0, a1]);
  String get lcSpecLoadTitle => _lc(language, 'lcSpecLoadTitle');
  String get lcSpecLoadBody => _lc(language, 'lcSpecLoadBody');
  String lcSpecPathStalledTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecPathStalledTitle'), [a0]);
  String get lcSpecLearningStalledBody =>
      _lc(language, 'lcSpecLearningStalledBody');
  String lcSpecNoActivityPathSteps(String a0) =>
      _fmt(_lc(language, 'lcSpecNoActivityPathSteps'), [a0]);
  String lcSpecNoActivitySteps(String a0) =>
      _fmt(_lc(language, 'lcSpecNoActivitySteps'), [a0]);
  String lcSpecQuietSteps(String a0, String a1) =>
      _fmt(_lc(language, 'lcSpecQuietSteps'), [a0, a1]);
  String lcSpecReviewsTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecReviewsTitle'), [a0]);
  String get lcSpecReviewsBody => _lc(language, 'lcSpecReviewsBody');
  String lcSpecReviewsEvidence(String a0) =>
      _fmt(_lc(language, 'lcSpecReviewsEvidence'), [a0]);
  String lcSpecHabitWeekTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecHabitWeekTitle'), [a0]);
  String get lcSpecFitnessBody => _lc(language, 'lcSpecFitnessBody');
  String lcSpecWeekGapEvidence(String a0) =>
      _fmt(_lc(language, 'lcSpecWeekGapEvidence'), [a0]);
  String get lcSpecCalmOverloadTitle =>
      _lc(language, 'lcSpecCalmOverloadTitle');
  String get lcSpecCalmOverloadBody => _lc(language, 'lcSpecCalmOverloadBody');
  String lcSpecCalmOverloadEvidence(String a0, String a1) =>
      _fmt(_lc(language, 'lcSpecCalmOverloadEvidence'), [a0, a1]);
  String get lcSpecCalmNoneTitle => _lc(language, 'lcSpecCalmNoneTitle');
  String get lcSpecCalmNoneBody => _lc(language, 'lcSpecCalmNoneBody');
  String lcSpecCalmNoneEvidence(String a0) =>
      _fmt(_lc(language, 'lcSpecCalmNoneEvidence'), [a0]);
  String lcSpecProjectStalledTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecProjectStalledTitle'), [a0]);
  String get lcSpecProjectStalledBody =>
      _lc(language, 'lcSpecProjectStalledBody');
  String lcSpecProjectStalledEvidence(String a0, String a1, String a2) =>
      _fmt(_lc(language, 'lcSpecProjectStalledEvidence'), [a0, a1, a2]);
  String lcSpecProjectOverdueTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecProjectOverdueTitle'), [a0]);
  String get lcSpecProjectOverdueBody =>
      _lc(language, 'lcSpecProjectOverdueBody');
  String lcSpecProjectOverdueEvidence(String a0, String a1) =>
      _fmt(_lc(language, 'lcSpecProjectOverdueEvidence'), [a0, a1]);
  String lcSpecTechStalledTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecTechStalledTitle'), [a0]);
  String get lcSpecTechStalledBody => _lc(language, 'lcSpecTechStalledBody');
  String lcSpecPathReviewsTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecPathReviewsTitle'), [a0]);
  String get lcSpecTechReviewsBody => _lc(language, 'lcSpecTechReviewsBody');
  String lcSpecReviewsReady(String a0) =>
      _fmt(_lc(language, 'lcSpecReviewsReady'), [a0]);
  String lcSpecLangGapTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecLangGapTitle'), [a0]);
  String get lcSpecLangGapBody => _lc(language, 'lcSpecLangGapBody');
  String get lcSpecLangEvidenceNone => _lc(language, 'lcSpecLangEvidenceNone');
  String lcSpecLangEvidenceQuiet(String a0) =>
      _fmt(_lc(language, 'lcSpecLangEvidenceQuiet'), [a0]);
  String get lcSpecLangReviewsBody => _lc(language, 'lcSpecLangReviewsBody');
  String get lcSpecMusicBody => _lc(language, 'lcSpecMusicBody');
  String lcSpecMusicStalledTitle(String a0) =>
      _fmt(_lc(language, 'lcSpecMusicStalledTitle'), [a0]);
  String get lcSpecMusicStalledBody => _lc(language, 'lcSpecMusicStalledBody');

  /// Specialist coach title by stable id (the data model keeps
  /// its Persian reference text; display goes through here).
  String lcSpecialistTitle(String id) => switch (id) {
    'time' => lcSpecTimeTitle,
    'learning' => lcSpecLearningTitle,
    'fitness' => lcSpecFitnessTitle,
    'calm' => lcSpecCalmTitle,
    'business' => lcSpecBusinessTitle,
    'technical' => lcSpecTechnicalTitle,
    'language' => lcSpecLanguageTitle,
    'music' => lcSpecMusicTitle,
    _ => id,
  };

  String lcSpecialistDescription(String id) => switch (id) {
    'time' => lcSpecTimeDesc,
    'learning' => lcSpecLearningDesc,
    'fitness' => lcSpecFitnessDesc,
    'calm' => lcSpecCalmDesc,
    'business' => lcSpecBusinessDesc,
    'technical' => lcSpecTechnicalDesc,
    'language' => lcSpecLanguageDesc,
    'music' => lcSpecMusicDesc,
    _ => '',
  };

  /// Mood label by stable GardenMood name (sun/leaf/cloud/rain/storm).
  String lcMoodLabel(String name) => switch (name) {
    'sun' => lcMoodSun,
    'leaf' => lcMoodLeaf,
    'cloud' => lcMoodCloud,
    'rain' => lcMoodRain,
    'storm' => lcMoodStorm,
    _ => name,
  };

  /// Saturday-first week labels.
  List<String> get lcWeekLabels => [
    lcWeekSat,
    lcWeekSun,
    lcWeekMon,
    lcWeekTue,
    lcWeekWed,
    lcWeekThu,
    lcWeekFri,
  ];
}

String _lc(AppLanguage l, String k) => _t[k]?[l] ?? _t[k]?[AppLanguage.en] ?? k;

String _fmt(String template, List<String> args) {
  var result = template;
  for (var i = 0; i < args.length; i++) {
    result = result.replaceAll('{$i}', args[i]);
  }
  return result;
}

const _t = <String, Map<AppLanguage, String>>{
  'lcAddGoal': {
    AppLanguage.fa: 'هدف جدید',
    AppLanguage.en: 'New goal',
    AppLanguage.ar: 'هدف جديد',
    AppLanguage.es: 'Nuevo objetivo',
    AppLanguage.de: 'Neues Ziel',
    AppLanguage.fr: 'Nouvel objectif',
  },
  'lcAddPath': {
    AppLanguage.fa: 'مسیر جدید',
    AppLanguage.en: 'New path',
    AppLanguage.ar: 'مسار جديد',
    AppLanguage.es: 'Nueva ruta',
    AppLanguage.de: 'Neuer Pfad',
    AppLanguage.fr: 'Nouveau parcours',
  },
  'lcAddQuestion': {
    AppLanguage.fa: 'پرسش جدید',
    AppLanguage.en: 'New question',
    AppLanguage.ar: 'سؤال جديد',
    AppLanguage.es: 'Nueva pregunta',
    AppLanguage.de: 'Neue Frage',
    AppLanguage.fr: 'Nouvelle question',
  },
  'lcAddStep': {
    AppLanguage.fa: 'مرحله جدید',
    AppLanguage.en: 'New step',
    AppLanguage.ar: 'خطوة جديدة',
    AppLanguage.es: 'Nuevo paso',
    AppLanguage.de: 'Neuer Schritt',
    AppLanguage.fr: 'Nouvelle étape',
  },
  'lcAnswerLabel': {
    AppLanguage.fa: 'پاسخ',
    AppLanguage.en: 'Answer',
    AppLanguage.ar: 'الإجابة',
    AppLanguage.es: 'Respuesta',
    AppLanguage.de: 'Antwort',
    AppLanguage.fr: 'Réponse',
  },
  'lcCoachAccepted': {
    AppLanguage.fa: 'پذیرفته شد.',
    AppLanguage.en: 'Accepted.',
    AppLanguage.ar: 'تم القبول.',
    AppLanguage.es: 'Aceptado.',
    AppLanguage.de: 'Angenommen.',
    AppLanguage.fr: 'Accepté.',
  },
  'lcCoachChipFitness': {
    AppLanguage.fa: 'پیشنهاد حرکت امروز',
    AppLanguage.en: 'Movement idea for today',
    AppLanguage.ar: 'اقتراح حركة اليوم',
    AppLanguage.es: 'Idea de movimiento de hoy',
    AppLanguage.de: 'Bewegungsidee für heute',
    AppLanguage.fr: 'Idée de mouvement du jour',
  },
  'lcCoachChipFocus': {
    AppLanguage.fa: 'شروع پومودورو ۲۵ دقیقه‌ای',
    AppLanguage.en: 'Start 25-minute Pomodoro',
    AppLanguage.ar: 'بدء بومودورو ٢٥ دقيقة',
    AppLanguage.es: 'Iniciar Pomodoro de 25 minutos',
    AppLanguage.de: '25-Minuten-Pomodoro starten',
    AppLanguage.fr: 'Démarrer 25 minutes de Pomodoro',
  },
  'lcCoachChipHabits': {
    AppLanguage.fa: 'مرور عادت‌ها',
    AppLanguage.en: 'Review habits',
    AppLanguage.ar: 'مراجعة العادات',
    AppLanguage.es: 'Revisar hábitos',
    AppLanguage.de: 'Gewohnheiten ansehen',
    AppLanguage.fr: 'Revoir les habitudes',
  },
  'lcCoachChipToday': {
    AppLanguage.fa: 'برنامهٔ امروز',
    AppLanguage.en: 'Today\'s plan',
    AppLanguage.ar: 'خطة اليوم',
    AppLanguage.es: 'Plan de hoy',
    AppLanguage.de: 'Plan für heute',
    AppLanguage.fr: 'Plan du jour',
  },
  'lcCoachCommandHint': {
    AppLanguage.fa: 'دستور بنویس… مثلاً: تمرکز',
    AppLanguage.en: 'Type a command… e.g. focus',
    AppLanguage.ar: 'اكتب أمرًا… مثلًا: تركيز',
    AppLanguage.es: 'Escribe un comando… p. ej. enfoque',
    AppLanguage.de: 'Befehl eingeben… z. B. Fokus',
    AppLanguage.fr: 'Tapez une commande… ex. concentration',
  },
  'lcCoachCommandUnknown': {
    AppLanguage.fa:
        'می‌توانم این کارها را انجام دهم: شروع پومودورو، وظیفهٔ جدید، عادت‌ها، ورزش، تغذیه، برنامهٔ امروز',
    AppLanguage.en:
        'I can do these: start Pomodoro, new task, habits, fitness, nutrition, today’s plan',
    AppLanguage.ar:
        'يمكنني فعل هذا: بدء البومودورو، مهمة جديدة، العادات، الرياضة، التغذية، خطة اليوم',
    AppLanguage.es:
        'Puedo hacer esto: iniciar enfoque, nueva tarea, hábitos, ejercicio, nutrición, plan de hoy',
    AppLanguage.de:
        'Ich kann: Pomodoro starten, neue Aufgabe, Gewohnheiten, Sport, Ernährung, Plan für heute',
    AppLanguage.fr:
        'Je peux : démarrer la concentration, nouvelle tâche, habitudes, sport, nutrition, plan du jour',
  },
  'lcCoachFocusEndedEarly': {
    AppLanguage.fa: 'پومودورو زودتر تمام شد.',
    AppLanguage.en: 'Focus ended early.',
    AppLanguage.ar: 'انتهى التركيز مبكرًا.',
    AppLanguage.es: 'El enfoque terminó antes.',
    AppLanguage.de: 'Fokus vorzeitig beendet.',
    AppLanguage.fr: 'Concentration terminée plus tôt.',
  },
  'lcCoachFocusStarted': {
    AppLanguage.fa: 'پومودورو شروع شد.',
    AppLanguage.en: 'Focus started.',
    AppLanguage.ar: 'بدأ التركيز.',
    AppLanguage.es: 'Enfoque iniciado.',
    AppLanguage.de: 'Fokus gestartet.',
    AppLanguage.fr: 'Concentration démarrée.',
  },
  'lcCoachGeneralAdvice': {
    AppLanguage.fa:
        'پیشنهادهای مربی عمومی و بر اساس داده‌های خودت است؛ جایگزین پزشک یا مربی متخصص نیست.',
    AppLanguage.en:
        'Coach suggestions are general and based on your own data; they do not replace a doctor or specialist coach.',
    AppLanguage.ar:
        'اقتراحات المدرب عامة ومبنية على بياناتك؛ لا تحل محل طبيب أو مدرب متخصص.',
    AppLanguage.es:
        'Las sugerencias del entrenador son generales y se basan en tus datos; no sustituyen a un médico ni a un entrenador especialista.',
    AppLanguage.de:
        'Die Vorschläge des Coaches sind allgemein und beruhen auf deinen Daten; sie ersetzen keinen Arzt oder Spezialtrainer.',
    AppLanguage.fr:
        'Les suggestions du coach sont générales et basées sur vos données ; elles ne remplacent ni un médecin ni un coach spécialiste.',
  },
  'lcCoachHello': {
    AppLanguage.fa: 'امروز چطور می‌توانم کمک کنم؟',
    AppLanguage.en: 'How can I help today?',
    AppLanguage.ar: 'كيف يمكنني المساعدة اليوم؟',
    AppLanguage.es: '¿Cómo puedo ayudar hoy?',
    AppLanguage.de: 'Wie kann ich heute helfen ?',
    AppLanguage.fr: 'Comment puis-je aider aujourd’hui ?',
  },
  'lcCoachNoData': {
    AppLanguage.fa:
        'مربی فقط از داده‌های واقعی حرف می‌زند؛ هرچه وظیفه و عادت بیشتری ثبت کنی، پیشنهادهایش دقیق‌تر می‌شود.',
    AppLanguage.en:
        'The coach only speaks from real data; the more tasks and habits you log, the more precise its suggestions become.',
    AppLanguage.ar:
        'المدرب يتحدث فقط من بيانات حقيقية؛ كلما سجلت مهام وعادات أكثر، صارت اقتراحاته أدق.',
    AppLanguage.es:
        'El entrenador solo habla desde datos reales; cuantas más tareas y hábitos registres, más precisas serán sus sugerencias.',
    AppLanguage.de:
        'Der Coach spricht nur aus echten Daten; je mehr Aufgaben und Gewohnheiten du erfasst, desto genauer werden seine Vorschläge.',
    AppLanguage.fr:
        'Le coach ne parle qu’à partir de données réelles ; plus vous enregistrez de tâches et d’habitudes, plus ses suggestions sont précises.',
  },
  'lcCoachNoSuggestions': {
    AppLanguage.fa:
        'در حال حاضر پیشنهادی نیست؛ همه‌چیز بر اساس داده‌های امروز مرتب است.',
    AppLanguage.en:
        'No suggestions right now; everything looks in order based on today’s data.',
    AppLanguage.ar: 'لا اقتراحات الآن؛ كل شيء مرتب بناءً على بيانات اليوم.',
    AppLanguage.es:
        'No hay sugerencias ahora; todo parece en orden según los datos de hoy.',
    AppLanguage.de:
        'Gerade keine Vorschläge; nach den heutigen Daten ist alles in Ordnung.',
    AppLanguage.fr:
        'Aucune suggestion pour le moment ; tout semble en ordre selon les données du jour.',
  },
  'lcCoachSectionGoals': {
    AppLanguage.fa: 'اهداف',
    AppLanguage.en: 'Goals',
    AppLanguage.ar: 'الأهداف',
    AppLanguage.es: 'Objetivos',
    AppLanguage.de: 'Ziele',
    AppLanguage.fr: 'Objectifs',
  },
  'lcCoachSectionReport': {
    AppLanguage.fa: 'گزارش',
    AppLanguage.en: 'Report',
    AppLanguage.ar: 'التقرير',
    AppLanguage.es: 'Informe',
    AppLanguage.de: 'Bericht',
    AppLanguage.fr: 'Rapport',
  },
  'lcCoachSectionSession': {
    AppLanguage.fa: 'جلسه',
    AppLanguage.en: 'Session',
    AppLanguage.ar: 'الجلسة',
    AppLanguage.es: 'Sesión',
    AppLanguage.de: 'Sitzung',
    AppLanguage.fr: 'Séance',
  },
  'lcCoachSectionSpecialists': {
    AppLanguage.fa: 'مربیان',
    AppLanguage.en: 'Coaches',
    AppLanguage.ar: 'المدربون',
    AppLanguage.es: 'Entrenadores',
    AppLanguage.de: 'Trainer',
    AppLanguage.fr: 'Coachs',
  },
  'lcCoachSessionNoteLabel': {
    AppLanguage.fa: 'جمع‌بندی مربی',
    AppLanguage.en: 'Coach summary',
    AppLanguage.ar: 'ملخص المدرب',
    AppLanguage.es: 'Resumen del entrenador',
    AppLanguage.de: 'Coach-Zusammenfassung',
    AppLanguage.fr: 'Résumé du coach',
  },
  'lcCoachStatusSource': {
    AppLanguage.fa: 'مربی محلی · بدون اینترنت',
    AppLanguage.en: 'Local coach · no internet',
    AppLanguage.ar: 'مدرب محلي · بلا إنترنت',
    AppLanguage.es: 'Entrenador local · sin internet',
    AppLanguage.de: 'Lokaler Coach · kein Internet',
    AppLanguage.fr: 'Coach local · sans internet',
  },
  'lcCoachSuggestions': {
    AppLanguage.fa: 'پیشنهادهای مربی',
    AppLanguage.en: 'Coach suggestions',
    AppLanguage.ar: 'اقتراحات المدرب',
    AppLanguage.es: 'Sugerencias del entrenador',
    AppLanguage.de: 'Coach-Vorschläge',
    AppLanguage.fr: 'Suggestions du coach',
  },
  'lcCoachUndo': {
    AppLanguage.fa: 'بازگردانی',
    AppLanguage.en: 'Undo',
    AppLanguage.ar: 'تراجع',
    AppLanguage.es: 'Deshacer',
    AppLanguage.de: 'Rückgängig',
    AppLanguage.fr: 'Annuler',
  },
  'lcEditPath': {
    AppLanguage.fa: 'ویرایش مسیر',
    AppLanguage.en: 'Edit path',
    AppLanguage.ar: 'تعديل المسار',
    AppLanguage.es: 'Editar ruta',
    AppLanguage.de: 'Pfad bearbeiten',
    AppLanguage.fr: 'Modifier le parcours',
  },
  'lcGoalTargetDate': {
    AppLanguage.fa: 'تاریخ هدف',
    AppLanguage.en: 'Target date',
    AppLanguage.ar: 'تاريخ الهدف',
    AppLanguage.es: 'Fecha objetivo',
    AppLanguage.de: 'Zieldatum',
    AppLanguage.fr: 'Date cible',
  },
  'lcLearningPaths': {
    AppLanguage.fa: 'مسیرها',
    AppLanguage.en: 'Paths',
    AppLanguage.ar: 'المسارات',
    AppLanguage.es: 'Rutas',
    AppLanguage.de: 'Pfade',
    AppLanguage.fr: 'Parcours',
  },
  'lcLearningReviews': {
    AppLanguage.fa: 'مرور امروز',
    AppLanguage.en: 'Today\'s reviews',
    AppLanguage.ar: 'مراجعات اليوم',
    AppLanguage.es: 'Repasos de hoy',
    AppLanguage.de: 'Wiederholungen heute',
    AppLanguage.fr: 'Révisions du jour',
  },
  'lcLearningReport': {
    AppLanguage.fa: 'کارنامه',
    AppLanguage.en: 'Report card',
    AppLanguage.ar: 'بطاقة التقرير',
    AppLanguage.es: 'Informe',
    AppLanguage.de: 'Zeugnis',
    AppLanguage.fr: 'Bilan',
  },
  'lcLogStudy': {
    AppLanguage.fa: 'ثبت جلسه مطالعه',
    AppLanguage.en: 'Log a study session',
    AppLanguage.ar: 'تسجيل جلسة دراسة',
    AppLanguage.es: 'Registrar sesión de estudio',
    AppLanguage.de: 'Lernsitzung eintragen',
    AppLanguage.fr: 'Enregistrer une séance d\'étude',
  },
  'lcMarkReviewDone': {
    AppLanguage.fa: 'مرور انجام شد',
    AppLanguage.en: 'Review done',
    AppLanguage.ar: 'تمت المراجعة',
    AppLanguage.es: 'Repaso hecho',
    AppLanguage.de: 'Wiederholung erledigt',
    AppLanguage.fr: 'Révision faite',
  },
  'lcNoGoals': {
    AppLanguage.fa: 'هنوز هدفی ثبت نشده است.',
    AppLanguage.en: 'No goals logged yet.',
    AppLanguage.ar: 'لا أهداف مسجلة بعد.',
    AppLanguage.es: 'Aún no hay objetivos.',
    AppLanguage.de: 'Noch keine Ziele eingetragen.',
    AppLanguage.fr: 'Aucun objectif enregistré.',
  },
  'lcNoPaths': {
    AppLanguage.fa: 'هنوز مسیری ثبت نشده است.',
    AppLanguage.en: 'No paths logged yet.',
    AppLanguage.ar: 'لا مسارات مسجلة بعد.',
    AppLanguage.es: 'Aún no hay rutas.',
    AppLanguage.de: 'Noch keine Pfade eingetragen.',
    AppLanguage.fr: 'Aucun parcours enregistré.',
  },
  'lcNoQuestions': {
    AppLanguage.fa: 'هنوز پرسشی ثبت نشده است.',
    AppLanguage.en: 'No questions logged yet.',
    AppLanguage.ar: 'لا أسئلة مسجلة بعد.',
    AppLanguage.es: 'Aún no hay preguntas.',
    AppLanguage.de: 'Noch keine Fragen eingetragen.',
    AppLanguage.fr: 'Aucune question enregistrée.',
  },
  'lcNoReviewsDue': {
    AppLanguage.fa: 'امروز مروری نیست.',
    AppLanguage.en: 'No reviews today.',
    AppLanguage.ar: 'لا مراجعات اليوم.',
    AppLanguage.es: 'Hoy no hay repasos.',
    AppLanguage.de: 'Heute keine Wiederholungen.',
    AppLanguage.fr: 'Aucune révision aujourd’hui.',
  },
  'lcNoSteps': {
    AppLanguage.fa: 'هنوز مرحله‌ای ثبت نشده است.',
    AppLanguage.en: 'No steps logged yet.',
    AppLanguage.ar: 'لا خطوات مسجلة بعد.',
    AppLanguage.es: 'Aún no hay pasos.',
    AppLanguage.de: 'Noch keine Schritte eingetragen.',
    AppLanguage.fr: 'Aucune étape enregistrée.',
  },
  'lcPathDeleted': {
    AppLanguage.fa: 'مسیر حذف شد.',
    AppLanguage.en: 'Path deleted.',
    AppLanguage.ar: 'حُذف المسار.',
    AppLanguage.es: 'Ruta eliminada.',
    AppLanguage.de: 'Pfad gelöscht.',
    AppLanguage.fr: 'Parcours supprimé.',
  },
  'lcPathDescription': {
    AppLanguage.fa: 'توضیح (اختیاری)',
    AppLanguage.en: 'Description (optional)',
    AppLanguage.ar: 'الوصف (اختياري)',
    AppLanguage.es: 'Descripción (opcional)',
    AppLanguage.de: 'Beschreibung (optional)',
    AppLanguage.fr: 'Description (facultatif)',
  },
  'lcPathTitleHint': {
    AppLanguage.fa: 'مثلاً ژاپنی (دولینگو)',
    AppLanguage.en: 'e.g. Japanese (Duolingo)',
    AppLanguage.ar: 'مثلًا اليابانية (دولينجو)',
    AppLanguage.es: 'p. ej. Japonés (Duolingo)',
    AppLanguage.de: 'z. B. Japanisch (Duolingo)',
    AppLanguage.fr: 'ex. Japonais (Duolingo)',
  },
  'lcPathTitle': {
    AppLanguage.fa: 'عنوان مسیر',
    AppLanguage.en: 'Path title',
    AppLanguage.ar: 'عنوان المسار',
    AppLanguage.es: 'Título de la ruta',
    AppLanguage.de: 'Pfadtitel',
    AppLanguage.fr: 'Titre du parcours',
  },
  'lcQuestionDeleted': {
    AppLanguage.fa: 'پرسش حذف شد.',
    AppLanguage.en: 'Question deleted.',
    AppLanguage.ar: 'حُذف السؤال.',
    AppLanguage.es: 'Pregunta eliminada.',
    AppLanguage.de: 'Frage gelöscht.',
    AppLanguage.fr: 'Question supprimée.',
  },
  'lcQuestionLabel': {
    AppLanguage.fa: 'پرسش',
    AppLanguage.en: 'Question',
    AppLanguage.ar: 'السؤال',
    AppLanguage.es: 'Pregunta',
    AppLanguage.de: 'Frage',
    AppLanguage.fr: 'Question',
  },
  'lcQuizFinish': {
    AppLanguage.fa: 'پایان آزمون',
    AppLanguage.en: 'Finish quiz',
    AppLanguage.ar: 'إنهاء الاختبار',
    AppLanguage.es: 'Terminar cuestionario',
    AppLanguage.de: 'Quiz beenden',
    AppLanguage.fr: 'Terminer le quiz',
  },
  'lcQuizNeedsQuestions': {
    AppLanguage.fa: 'برای آزمون حداقل ۲ پرسش لازم است؛ اول پرسش اضافه کن.',
    AppLanguage.en: 'A quiz needs at least 2 questions; add questions first.',
    AppLanguage.ar: 'الاختبار يحتاج سؤالين على الأقل؛ أضف أسئلة أولًا.',
    AppLanguage.es:
        'Un cuestionario necesita al menos 2 preguntas; añade preguntas primero.',
    AppLanguage.de:
        'Ein Quiz braucht mindestens 2 Fragen; füge zuerst Fragen hinzu.',
    AppLanguage.fr:
        'Un quiz demande au moins 2 questions ; ajoutez d’abord des questions.',
  },
  'lcQuizNext': {
    AppLanguage.fa: 'بعدی',
    AppLanguage.en: 'Next',
    AppLanguage.ar: 'التالي',
    AppLanguage.es: 'Siguiente',
    AppLanguage.de: 'Weiter',
    AppLanguage.fr: 'Suivant',
  },
  'lcQuizResult': {
    AppLanguage.fa: 'نتیجه آزمون',
    AppLanguage.en: 'Quiz result',
    AppLanguage.ar: 'نتيجة الاختبار',
    AppLanguage.es: 'Resultado del cuestionario',
    AppLanguage.de: 'Quiz-Ergebnis',
    AppLanguage.fr: 'Résultat du quiz',
  },
  'lcQuizScore': {
    AppLanguage.fa: 'نمره',
    AppLanguage.en: 'Score',
    AppLanguage.ar: 'النتيجة',
    AppLanguage.es: 'Puntuación',
    AppLanguage.de: 'Punkte',
    AppLanguage.fr: 'Score',
  },
  'lcReportBest': {
    AppLanguage.fa: 'بهترین نمره',
    AppLanguage.en: 'Best score',
    AppLanguage.ar: 'أفضل نتيجة',
    AppLanguage.es: 'Mejor puntuación',
    AppLanguage.de: 'Bestes Ergebnis',
    AppLanguage.fr: 'Meilleur score',
  },
  'lcReportCardEmpty': {
    AppLanguage.fa:
        'برای این مسیر هنوز داده‌ای نیست؛ مرحله کامل کن یا جلسه مطالعه ثبت کن.',
    AppLanguage.en:
        'No data for this path yet; complete a step or log a study session.',
    AppLanguage.ar: 'لا بيانات لهذا المسار بعد؛ أكمل خطوة أو سجل جلسة دراسة.',
    AppLanguage.es:
        'Aún no hay datos de esta ruta; completa un paso o registra una sesión de estudio.',
    AppLanguage.de:
        'Noch keine Daten für diesen Pfad; schließe einen Schritt ab oder trage eine Lernsitzung ein.',
    AppLanguage.fr:
        'Aucune donnée pour ce parcours ; terminez une étape ou enregistrez une séance d’étude.',
  },
  'lcReportEmpty': {
    AppLanguage.fa:
        'برای این هفته هنوز داده‌ای نیست؛ با ثبت وظیفه و عادت، گزارش ساخته می‌شود.',
    AppLanguage.en:
        'No data for this week yet; logging tasks and habits builds the report.',
    AppLanguage.ar:
        'لا بيانات لهذا الأسبوع بعد؛ تسجيل المهام والعادات يبني التقرير.',
    AppLanguage.es:
        'Aún no hay datos de esta semana; registrar tareas y hábitos crea el informe.',
    AppLanguage.de:
        'Noch keine Daten für diese Woche; Aufgaben und Gewohnheiten erzeugen den Bericht.',
    AppLanguage.fr:
        'Aucune donnée cette semaine ; enregistrer tâches et habitudes crée le rapport.',
  },
  'lcReportHabitCheckIns': {
    AppLanguage.fa: 'ثبت عادت‌ها',
    AppLanguage.en: 'Habit check-ins',
    AppLanguage.ar: 'تسجيلات العادات',
    AppLanguage.es: 'Registros de hábitos',
    AppLanguage.de: 'Gewohnheits-Einträge',
    AppLanguage.fr: 'Enregistrements d\'habitudes',
  },
  'lcReportLast': {
    AppLanguage.fa: 'آخرین نمره',
    AppLanguage.en: 'Latest score',
    AppLanguage.ar: 'آخر نتيجة',
    AppLanguage.es: 'Última puntuación',
    AppLanguage.de: 'Letztes Ergebnis',
    AppLanguage.fr: 'Dernier score',
  },
  'lcReportQuitMilestones': {
    AppLanguage.fa: 'مایل‌استون‌های این هفته',
    AppLanguage.en: 'This week\'s milestones',
    AppLanguage.ar: 'إنجازات هذا الأسبوع',
    AppLanguage.es: 'Hitos de esta semana',
    AppLanguage.de: 'Meilensteine dieser Woche',
    AppLanguage.fr: 'Jalons de cette semaine',
  },
  'lcReportQuitSlips': {
    AppLanguage.fa: 'لغزش‌های این هفته',
    AppLanguage.en: 'This week\'s slips',
    AppLanguage.ar: 'زلات هذا الأسبوع',
    AppLanguage.es: 'Deslices de esta semana',
    AppLanguage.de: 'Rückfälle dieser Woche',
    AppLanguage.fr: 'Écarts de cette semaine',
  },
  'lcReportQuitUrges': {
    AppLanguage.fa: 'وسوسه‌های ردشده این هفته',
    AppLanguage.en: 'This week\'s resisted urges',
    AppLanguage.ar: 'رغبات تمت مقاومتها هذا الأسبوع',
    AppLanguage.es: 'Impulsos resistidos esta semana',
    AppLanguage.de: 'Widerstandene Gelüste dieser Woche',
    AppLanguage.fr: 'Envies repoussées cette semaine',
  },
  'lcReportQuizAttempts': {
    AppLanguage.fa: 'آزمون‌ها',
    AppLanguage.en: 'Quizzes',
    AppLanguage.ar: 'الاختبارات',
    AppLanguage.es: 'Cuestionarios',
    AppLanguage.de: 'Quizze',
    AppLanguage.fr: 'Quiz',
  },
  'lcReportReviewsDone': {
    AppLanguage.fa: 'مرورهای انجام‌شده',
    AppLanguage.en: 'Reviews done',
    AppLanguage.ar: 'المراجعات المنجزة',
    AppLanguage.es: 'Repasos hechos',
    AppLanguage.de: 'Erledigte Wiederholungen',
    AppLanguage.fr: 'Révisions faites',
  },
  'lcReportSessions': {
    AppLanguage.fa: 'جلسات مربی',
    AppLanguage.en: 'Coach sessions',
    AppLanguage.ar: 'جلسات المدرب',
    AppLanguage.es: 'Sesiones del entrenador',
    AppLanguage.de: 'Coach-Sitzungen',
    AppLanguage.fr: 'Séances du coach',
  },
  'lcReportStepsCompleted': {
    AppLanguage.fa: 'مراحل کامل‌شده',
    AppLanguage.en: 'Completed steps',
    AppLanguage.ar: 'الخطوات المكتملة',
    AppLanguage.es: 'Pasos completados',
    AppLanguage.de: 'Abgeschlossene Schritte',
    AppLanguage.fr: 'Étapes terminées',
  },
  'lcReportStreak': {
    AppLanguage.fa: 'روزهای پیاپی یادگیری',
    AppLanguage.en: 'Learning streak days',
    AppLanguage.ar: 'أيام التعلم المتتالية',
    AppLanguage.es: 'Días seguidos de aprendizaje',
    AppLanguage.de: 'Lerntage in Folge',
    AppLanguage.fr: 'Jours d\'apprentissage consécutifs',
  },
  'lcReportStreaks': {
    AppLanguage.fa: 'رگه‌های فعال',
    AppLanguage.en: 'Active streaks',
    AppLanguage.ar: 'السلاسل النشطة',
    AppLanguage.es: 'Rachas activas',
    AppLanguage.de: 'Aktive Serien',
    AppLanguage.fr: 'Séries actives',
  },
  'lcReportStudyMinutes': {
    AppLanguage.fa: 'دقیقه مطالعه',
    AppLanguage.en: 'Study minutes',
    AppLanguage.ar: 'دقائق الدراسة',
    AppLanguage.es: 'Minutos de estudio',
    AppLanguage.de: 'Lernminuten',
    AppLanguage.fr: 'Minutes d\'étude',
  },
  'lcReportSuggestionsAccepted': {
    AppLanguage.fa: 'پیشنهادهای پذیرفته‌شده',
    AppLanguage.en: 'Accepted suggestions',
    AppLanguage.ar: 'الاقتراحات المقبولة',
    AppLanguage.es: 'Sugerencias aceptadas',
    AppLanguage.de: 'Angenommene Vorschläge',
    AppLanguage.fr: 'Suggestions acceptées',
  },
  'lcReportSuggestionsDismissed': {
    AppLanguage.fa: 'پیشنهادهای ردشده',
    AppLanguage.en: 'Dismissed suggestions',
    AppLanguage.ar: 'الاقتراحات المرفوضة',
    AppLanguage.es: 'Sugerencias descartadas',
    AppLanguage.de: 'Abgelehnte Vorschläge',
    AppLanguage.fr: 'Suggestions rejetées',
  },
  'lcReportTasksCompleted': {
    AppLanguage.fa: 'وظایف تکمیل‌شده',
    AppLanguage.en: 'Completed tasks',
    AppLanguage.ar: 'المهام المكتملة',
    AppLanguage.es: 'Tareas completadas',
    AppLanguage.de: 'Erledigte Aufgaben',
    AppLanguage.fr: 'Tâches terminées',
  },
  'lcReportTasksCreated': {
    AppLanguage.fa: 'وظایف ساخته‌شده',
    AppLanguage.en: 'Created tasks',
    AppLanguage.ar: 'المهام المنشأة',
    AppLanguage.es: 'Tareas creadas',
    AppLanguage.de: 'Erstellte Aufgaben',
    AppLanguage.fr: 'Tâches créées',
  },
  'lcReportTasksOverdue': {
    AppLanguage.fa: 'وظایف عقب‌افتاده',
    AppLanguage.en: 'Overdue tasks',
    AppLanguage.ar: 'المهام المتأخرة',
    AppLanguage.es: 'Tareas vencidas',
    AppLanguage.de: 'Überfällige Aufgaben',
    AppLanguage.fr: 'Tâches en retard',
  },
  'lcSave': {
    AppLanguage.fa: 'ذخیره',
    AppLanguage.en: 'Save',
    AppLanguage.ar: 'حفظ',
    AppLanguage.es: 'Guardar',
    AppLanguage.de: 'Speichern',
    AppLanguage.fr: 'Enregistrer',
  },
  'lcSessionEvening': {
    AppLanguage.fa: 'عصر',
    AppLanguage.en: 'Evening',
    AppLanguage.ar: 'المساء',
    AppLanguage.es: 'Tarde',
    AppLanguage.de: 'Abend',
    AppLanguage.fr: 'Soir',
  },
  'lcSessionMidday': {
    AppLanguage.fa: 'ظهر',
    AppLanguage.en: 'Midday',
    AppLanguage.ar: 'الظهر',
    AppLanguage.es: 'Mediodía',
    AppLanguage.de: 'Mittag',
    AppLanguage.fr: 'Midi',
  },
  'lcSessionMorning': {
    AppLanguage.fa: 'صبح',
    AppLanguage.en: 'Morning',
    AppLanguage.ar: 'الصباح',
    AppLanguage.es: 'Mañana',
    AppLanguage.de: 'Morgen',
    AppLanguage.fr: 'Matin',
  },
  'lcSpecialistsNoData': {
    AppLanguage.fa: 'هنوز داده‌ای برای این مربی ثبت نشده است.',
    AppLanguage.en: 'No data logged for this coach yet.',
    AppLanguage.ar: 'لا بيانات مسجلة لهذا المدرب بعد.',
    AppLanguage.es: 'Aún no hay datos para este entrenador.',
    AppLanguage.de: 'Noch keine Daten für diesen Trainer.',
    AppLanguage.fr: 'Aucune donnée pour ce coach.',
  },
  'lcSpecialistsNoSuggestions': {
    AppLanguage.fa:
        'در حال حاضر پیشنهادی نیست؛ همه‌چیز بر اساس داده‌ها مرتب است.',
    AppLanguage.en:
        'No suggestions right now; everything looks in order based on the data.',
    AppLanguage.ar: 'لا اقتراحات الآن؛ كل شيء مرتب بناءً على البيانات.',
    AppLanguage.es:
        'No hay sugerencias ahora; todo parece en orden según los datos.',
    AppLanguage.de:
        'Gerade keine Vorschläge; nach den Daten ist alles in Ordnung.',
    AppLanguage.fr:
        'Aucune suggestion pour le moment ; tout semble en ordre selon les données.',
  },
  'lcStartQuiz': {
    AppLanguage.fa: 'شروع آزمون',
    AppLanguage.en: 'Start quiz',
    AppLanguage.ar: 'بدء الاختبار',
    AppLanguage.es: 'Iniciar cuestionario',
    AppLanguage.de: 'Quiz starten',
    AppLanguage.fr: 'Démarrer le quiz',
  },
  'lcStepDeleted': {
    AppLanguage.fa: 'مرحله حذف شد.',
    AppLanguage.en: 'Step deleted.',
    AppLanguage.ar: 'حُذفت الخطوة.',
    AppLanguage.es: 'Paso eliminado.',
    AppLanguage.de: 'Schritt gelöscht.',
    AppLanguage.fr: 'Étape supprimée.',
  },
  'lcStepNotes': {
    AppLanguage.fa: 'یادداشت (اختیاری)',
    AppLanguage.en: 'Notes (optional)',
    AppLanguage.ar: 'ملاحظات (اختياري)',
    AppLanguage.es: 'Notas (opcional)',
    AppLanguage.de: 'Notizen (optional)',
    AppLanguage.fr: 'Notes (facultatif)',
  },
  'lcStepTitleHint': {
    AppLanguage.fa: 'مثلاً هیراگانا — ۴۶ حرف پایه',
    AppLanguage.en: 'e.g. Hiragana — 46 basic characters',
    AppLanguage.ar: 'مثلًا هيراغانا — ٤٦ حرفًا أساسيًا',
    AppLanguage.es: 'p. ej. Hiragana — 46 caracteres básicos',
    AppLanguage.de: 'z. B. Hiragana — 46 Grundzeichen',
    AppLanguage.fr: 'ex. Hiragana — 46 caractères de base',
  },
  'lcStepTitle': {
    AppLanguage.fa: 'عنوان مرحله',
    AppLanguage.en: 'Step title',
    AppLanguage.ar: 'عنوان الخطوة',
    AppLanguage.es: 'Título del paso',
    AppLanguage.de: 'Schritttitel',
    AppLanguage.fr: 'Titre de l\'étape',
  },
  'lcStudyLogged': {
    AppLanguage.fa: 'جلسه مطالعه ثبت شد.',
    AppLanguage.en: 'Study session logged.',
    AppLanguage.ar: 'سُجلت جلسة الدراسة.',
    AppLanguage.es: 'Sesión de estudio registrada.',
    AppLanguage.de: 'Lernsitzung eingetragen.',
    AppLanguage.fr: 'Séance d\'étude enregistrée.',
  },
  'lcStudyMinutesHint': {
    AppLanguage.fa: 'مثلاً ۲۰',
    AppLanguage.en: 'e.g. 20',
    AppLanguage.ar: 'مثلًا ٢٠',
    AppLanguage.es: 'p. ej. 20',
    AppLanguage.de: 'z. B. 20',
    AppLanguage.fr: 'ex. 20',
  },
  'lcStudyMinutes': {
    AppLanguage.fa: 'دقیقه مطالعه',
    AppLanguage.en: 'Study minutes',
    AppLanguage.ar: 'دقائق الدراسة',
    AppLanguage.es: 'Minutos de estudio',
    AppLanguage.de: 'Lernminuten',
    AppLanguage.fr: 'Minutes d\'étude',
  },
  'lcSuggestionDismissed': {
    AppLanguage.fa: 'پیشنهاد برای امروز کنار گذاشته شد.',
    AppLanguage.en: 'Suggestion set aside for today.',
    AppLanguage.ar: 'أُجل الاقتراح لليوم.',
    AppLanguage.es: 'Sugerencia apartada por hoy.',
    AppLanguage.de: 'Vorschlag für heute beiseitegelegt.',
    AppLanguage.fr: 'Suggestion mise de côté pour aujourd’hui.',
  },
  'lcUserName': {
    AppLanguage.fa: 'محمدرضا',
    AppLanguage.en: 'Mohammadreza',
    AppLanguage.ar: 'محمد رضا',
    AppLanguage.es: 'Mohammadreza',
    AppLanguage.de: 'Mohammadreza',
    AppLanguage.fr: 'Mohammadreza',
  },
  'lcLoadFailedTitle': {
    AppLanguage.fa: 'خواندن اطلاعات نشد',
    AppLanguage.en: 'Could not read data',
    AppLanguage.ar: 'تعذرت قراءة البيانات',
    AppLanguage.es: 'No se pudieron leer los datos',
    AppLanguage.de: 'Daten konnten nicht gelesen werden',
    AppLanguage.fr: 'Lecture des données impossible',
  },
  'lcRetry': {
    AppLanguage.fa: 'تلاش دوباره',
    AppLanguage.en: 'Try again',
    AppLanguage.ar: 'حاول مجددًا',
    AppLanguage.es: 'Intentar de nuevo',
    AppLanguage.de: 'Erneut versuchen',
    AppLanguage.fr: 'Réessayer',
  },
  'lcLearning': {
    AppLanguage.fa: 'یادگیری',
    AppLanguage.en: 'Learning',
    AppLanguage.ar: 'التعلم',
    AppLanguage.es: 'Aprendizaje',
    AppLanguage.de: 'Lernen',
    AppLanguage.fr: 'Apprentissage',
  },
  'lcLearningBookSemantic': {
    AppLanguage.fa: 'کتاب سه‌بعدی یادگیری تو',
    AppLanguage.en: 'Your 3D learning book',
    AppLanguage.ar: 'كتاب التعلم ثلاثي الأبعاد الخاص بك',
    AppLanguage.es: 'Tu libro 3D de aprendizaje',
    AppLanguage.de: 'Dein 3D-Lernbuch',
    AppLanguage.fr: 'Votre livre d\'apprentissage 3D',
  },
  'lcMinutesValue': {
    AppLanguage.fa: '{0} دقیقه',
    AppLanguage.en: '{0} minutes',
    AppLanguage.ar: '{0} دقيقة',
    AppLanguage.es: '{0} minutos',
    AppLanguage.de: '{0} Minuten',
    AppLanguage.fr: '{0} minutes',
  },
  'lcHoursValue': {
    AppLanguage.fa: '{0} ساعت',
    AppLanguage.en: '{0} hours',
    AppLanguage.ar: '{0} ساعة',
    AppLanguage.es: '{0} horas',
    AppLanguage.de: '{0} Stunden',
    AppLanguage.fr: '{0} heures',
  },
  'lcHoursMinutesValue': {
    AppLanguage.fa: '{0} ساعت و {1} دقیقه',
    AppLanguage.en: '{0} hours and {1} minutes',
    AppLanguage.ar: '{0} ساعة و{1} دقيقة',
    AppLanguage.es: '{0} horas y {1} minutos',
    AppLanguage.de: '{0} Stunden und {1} Minuten',
    AppLanguage.fr: '{0} heures et {1} minutes',
  },
  'lcStudySoFar': {
    AppLanguage.fa: 'مطالعه تا حالا',
    AppLanguage.en: 'studied so far',
    AppLanguage.ar: 'دراسة حتى الآن',
    AppLanguage.es: 'estudiado hasta ahora',
    AppLanguage.de: 'bisher gelernt',
    AppLanguage.fr: 'étudié jusqu’ici',
  },
  'lcPlantFirstBranch': {
    AppLanguage.fa: 'اولین شاخه رو بکار',
    AppLanguage.en: 'Plant your first branch',
    AppLanguage.ar: 'ازرع أول غصن لك',
    AppLanguage.es: 'Planta tu primera rama',
    AppLanguage.de: 'Pflanze deinen ersten Zweig',
    AppLanguage.fr: 'Plantez votre première branche',
  },
  'lcStepsDoneSemantic': {
    AppLanguage.fa: '{0} مرحله از {1} مرحلهٔ یادگیری تموم شده',
    AppLanguage.en: '{0} of {1} learning steps done',
    AppLanguage.ar: '{0} من {1} خطوة تعلم منجزة',
    AppLanguage.es: '{0} de {1} pasos de aprendizaje hechos',
    AppLanguage.de: '{0} von {1} Lernschritten erledigt',
    AppLanguage.fr: '{0} étapes d’apprentissage sur {1} terminées',
  },
  'lcNoBranchYet': {
    AppLanguage.fa: 'هنوز شاخه‌ای نکاشتی',
    AppLanguage.en: 'You have not planted a branch yet',
    AppLanguage.ar: 'لم تزرع غصنًا بعد',
    AppLanguage.es: 'Aún no has plantado una rama',
    AppLanguage.de: 'Du hast noch keinen Zweig gepflanzt',
    AppLanguage.fr: 'Vous n’avez pas encore planté de branche',
  },
  'lcPathNoSteps': {
    AppLanguage.fa: 'هنوز مرحله‌ای نداره؛ اولین برگ رو اضافه کن.',
    AppLanguage.en: 'No steps yet; add the first leaf.',
    AppLanguage.ar: 'لا خطوات بعد؛ أضف أول ورقة.',
    AppLanguage.es: 'Aún no hay pasos; añade la primera hoja.',
    AppLanguage.de: 'Noch keine Schritte; füge das erste Blatt hinzu.',
    AppLanguage.fr: 'Aucune étape ; ajoutez la première feuille.',
  },
  'lcStepsOf': {
    AppLanguage.fa: '{0} از {1} مرحله',
    AppLanguage.en: '{0} of {1} steps',
    AppLanguage.ar: '{0} من {1} خطوة',
    AppLanguage.es: '{0} de {1} pasos',
    AppLanguage.de: '{0} von {1} Schritten',
    AppLanguage.fr: '{0} étapes sur {1}',
  },
  'lcPathProgressSemantic': {
    AppLanguage.fa: 'پیشرفت {0}: {1} از {2} مرحله',
    AppLanguage.en: 'Progress {0}: {1} of {2} steps',
    AppLanguage.ar: 'تقدم {0}: {1} من {2} خطوة',
    AppLanguage.es: 'Progreso {0}: {1} de {2} pasos',
    AppLanguage.de: 'Fortschritt {0}: {1} von {2} Schritten',
    AppLanguage.fr: 'Progression {0} : {1} étapes sur {2}',
  },
  'lcStreakDays': {
    AppLanguage.fa: '{0} روز پشت سر هم',
    AppLanguage.en: '{0} days in a row',
    AppLanguage.ar: '{0} يوم متتالٍ',
    AppLanguage.es: '{0} días seguidos',
    AppLanguage.de: '{0} Tage in Folge',
    AppLanguage.fr: '{0} jours consécutifs',
  },
  'lcNoReviewsToday': {
    AppLanguage.fa: 'امروز مروری نداری',
    AppLanguage.en: 'No reviews today',
    AppLanguage.ar: 'لا مراجعات اليوم',
    AppLanguage.es: 'Hoy no tienes repasos',
    AppLanguage.de: 'Heute keine Wiederholungen',
    AppLanguage.fr: 'Aucune révision aujourd’hui',
  },
  'lcOfTotal': {
    AppLanguage.fa: '{0} از {1}',
    AppLanguage.en: '{0} of {1}',
    AppLanguage.ar: '{0} من {1}',
    AppLanguage.es: '{0} de {1}',
    AppLanguage.de: '{0} von {1}',
    AppLanguage.fr: '{0} sur {1}',
  },
  'lcNewBranch': {
    AppLanguage.fa: 'شاخهٔ تازه',
    AppLanguage.en: 'New branch',
    AppLanguage.ar: 'غصن جديد',
    AppLanguage.es: 'Nueva rama',
    AppLanguage.de: 'Neuer Zweig',
    AppLanguage.fr: 'Nouvelle branche',
  },
  'lcQuizNotReady': {
    AppLanguage.fa: 'آزمون هنوز آماده نیست',
    AppLanguage.en: 'The quiz is not ready yet',
    AppLanguage.ar: 'الاختبار غير جاهز بعد',
    AppLanguage.es: 'El cuestionario aún no está listo',
    AppLanguage.de: 'Das Quiz ist noch nicht bereit',
    AppLanguage.fr: 'Le quiz n’est pas encore prêt',
  },
  'lcBack': {
    AppLanguage.fa: 'بازگشت',
    AppLanguage.en: 'Back',
    AppLanguage.ar: 'رجوع',
    AppLanguage.es: 'Volver',
    AppLanguage.de: 'Zurück',
    AppLanguage.fr: 'Retour',
  },
  'lcBranchQuiz': {
    AppLanguage.fa: 'آزمون شاخه',
    AppLanguage.en: 'Branch quiz',
    AppLanguage.ar: 'اختبار الغصن',
    AppLanguage.es: 'Cuestionario de la rama',
    AppLanguage.de: 'Zweig-Quiz',
    AppLanguage.fr: 'Quiz de la branche',
  },
  'lcQuestionOf': {
    AppLanguage.fa: 'پرسش {0} از {1}',
    AppLanguage.en: 'Question {0} of {1}',
    AppLanguage.ar: 'السؤال {0} من {1}',
    AppLanguage.es: 'Pregunta {0} de {1}',
    AppLanguage.de: 'Frage {0} von {1}',
    AppLanguage.fr: 'Question {0} sur {1}',
  },
  'lcScoreOf': {
    AppLanguage.fa: '{0}: {1} از {2}',
    AppLanguage.en: '{0}: {1} of {2}',
    AppLanguage.ar: '{0}: {1} من {2}',
    AppLanguage.es: '{0}: {1} de {2}',
    AppLanguage.de: '{0}: {1} von {2}',
    AppLanguage.fr: '{0} : {1} sur {2}',
  },
  'lcAllLeavesGreen': {
    AppLanguage.fa: 'همهٔ برگ‌ها سبز شدن؛ آفرین!',
    AppLanguage.en: 'All the leaves turned green; well done!',
    AppLanguage.ar: 'اخضرت كل الأوراق؛ أحسنت!',
    AppLanguage.es: 'Todas las hojas se pusieron verdes; ¡bien hecho!',
    AppLanguage.de: 'Alle Blätter sind grün geworden; gut gemacht!',
    AppLanguage.fr: 'Toutes les feuilles sont devenues vertes ; bravo !',
  },
  'lcQuizWatering': {
    AppLanguage.fa: 'هر آزمون، یه آبیاری برای شاخه‌ته.',
    AppLanguage.en: 'Every quiz is a watering for your branch.',
    AppLanguage.ar: 'كل اختبار سقيٌ لغصنك.',
    AppLanguage.es: 'Cada cuestionario riega tu rama.',
    AppLanguage.de: 'Jedes Quiz ist ein Gießen für deinen Zweig.',
    AppLanguage.fr: 'Chaque quiz arrose votre branche.',
  },
  'lcBackToBranch': {
    AppLanguage.fa: 'بازگشت به شاخه',
    AppLanguage.en: 'Back to branch',
    AppLanguage.ar: 'العودة إلى الغصن',
    AppLanguage.es: 'Volver a la rama',
    AppLanguage.de: 'Zurück zum Zweig',
    AppLanguage.fr: 'Retour à la branche',
  },
  'lcEnterValidMinutes': {
    AppLanguage.fa: 'دقیقه معتبر وارد کن.',
    AppLanguage.en: 'Enter valid minutes.',
    AppLanguage.ar: 'أدخل دقائق صالحة.',
    AppLanguage.es: 'Introduce minutos válidos.',
    AppLanguage.de: 'Gültige Minuten eingeben.',
    AppLanguage.fr: 'Entrez des minutes valides.',
  },
  'lcLearningBranch': {
    AppLanguage.fa: 'شاخهٔ یادگیری',
    AppLanguage.en: 'Learning branch',
    AppLanguage.ar: 'غصن التعلم',
    AppLanguage.es: 'Rama de aprendizaje',
    AppLanguage.de: 'Lernzweig',
    AppLanguage.fr: 'Branche d\'apprentissage',
  },
  'lcSteps': {
    AppLanguage.fa: 'مراحل',
    AppLanguage.en: 'Steps',
    AppLanguage.ar: 'الخطوات',
    AppLanguage.es: 'Pasos',
    AppLanguage.de: 'Schritte',
    AppLanguage.fr: 'Étapes',
  },
  'lcNoLeafYet': {
    AppLanguage.fa: 'هنوز برگی روی این شاخه نیست',
    AppLanguage.en: 'No leaf on this branch yet',
    AppLanguage.ar: 'لا ورقة على هذا الغصن بعد',
    AppLanguage.es: 'Aún no hay hojas en esta rama',
    AppLanguage.de: 'Noch kein Blatt an diesem Zweig',
    AppLanguage.fr: 'Aucune feuille sur cette branche',
  },
  'lcQuizQuestions': {
    AppLanguage.fa: 'پرسش‌های آزمون',
    AppLanguage.en: 'Quiz questions',
    AppLanguage.ar: 'أسئلة الاختبار',
    AppLanguage.es: 'Preguntas del cuestionario',
    AppLanguage.de: 'Quizfragen',
    AppLanguage.fr: 'Questions du quiz',
  },
  'lcNoQuestionsYetTitle': {
    AppLanguage.fa: 'هنوز پرسشی نداری',
    AppLanguage.en: 'No questions yet',
    AppLanguage.ar: 'لا أسئلة بعد',
    AppLanguage.es: 'Aún no tienes preguntas',
    AppLanguage.de: 'Noch keine Fragen',
    AppLanguage.fr: 'Aucune question pour le moment',
  },
  'lcPathNotFound': {
    AppLanguage.fa: 'مسیر پیدا نشد.',
    AppLanguage.en: 'Path not found.',
    AppLanguage.ar: 'المسار غير موجود.',
    AppLanguage.es: 'Ruta no encontrada.',
    AppLanguage.de: 'Pfad nicht gefunden.',
    AppLanguage.fr: 'Parcours introuvable.',
  },
  'lcValidatePathTitle': {
    AppLanguage.fa: 'عنوان مسیر نمی‌تواند خالی باشد.',
    AppLanguage.en: 'Path title cannot be empty.',
    AppLanguage.ar: 'لا يمكن أن يكون عنوان المسار فارغًا.',
    AppLanguage.es: 'El título de la ruta no puede estar vacío.',
    AppLanguage.de: 'Der Pfadtitel darf nicht leer sein.',
    AppLanguage.fr: 'Le titre du parcours ne peut pas être vide.',
  },
  'lcValidateStepTitle': {
    AppLanguage.fa: 'عنوان مرحله نمی‌تواند خالی باشد.',
    AppLanguage.en: 'Step title cannot be empty.',
    AppLanguage.ar: 'لا يمكن أن يكون عنوان الخطوة فارغًا.',
    AppLanguage.es: 'El título del paso no puede estar vacío.',
    AppLanguage.de: 'Der Schritttitel darf nicht leer sein.',
    AppLanguage.fr: 'Le titre de l\'étape ne peut pas être vide.',
  },
  'lcValidateQuestion': {
    AppLanguage.fa: 'پرسش نمی‌تواند خالی باشد.',
    AppLanguage.en: 'Question cannot be empty.',
    AppLanguage.ar: 'لا يمكن أن يكون السؤال فارغًا.',
    AppLanguage.es: 'La pregunta no puede estar vacía.',
    AppLanguage.de: 'Die Frage darf nicht leer sein.',
    AppLanguage.fr: 'La question ne peut pas être vide.',
  },
  'lcValidateAnswer': {
    AppLanguage.fa: 'پاسخ نمی‌تواند خالی باشد.',
    AppLanguage.en: 'Answer cannot be empty.',
    AppLanguage.ar: 'لا يمكن أن تكون الإجابة فارغة.',
    AppLanguage.es: 'La respuesta no puede estar vacía.',
    AppLanguage.de: 'Die Antwort darf nicht leer sein.',
    AppLanguage.fr: 'La réponse ne peut pas être vide.',
  },
  'lcStudyMinutesPositive': {
    AppLanguage.fa: 'دقیقه مطالعه باید مثبت باشد.',
    AppLanguage.en: 'Study minutes must be positive.',
    AppLanguage.ar: 'يجب أن تكون دقائق الدراسة موجبة.',
    AppLanguage.es: 'Los minutos de estudio deben ser positivos.',
    AppLanguage.de: 'Lernminuten müssen positiv sein.',
    AppLanguage.fr: 'Les minutes d\'étude doivent être positives.',
  },
  'lcSeedPathTitle': {
    AppLanguage.fa: 'ژاپنی (دولینگو)',
    AppLanguage.en: 'Japanese (Duolingo)',
    AppLanguage.ar: 'اليابانية (دولينجو)',
    AppLanguage.es: 'Japonés (Duolingo)',
    AppLanguage.de: 'Japanisch (Duolingo)',
    AppLanguage.fr: 'Japonais (Duolingo)',
  },
  'lcSeedPathDesc': {
    AppLanguage.fa:
        'قالب شروع برای مطالعه ژاپنی با دولینگو — مراحل و پرسش‌ها را می‌توانی ویرایش یا حذف کنی؛ برنامه درسی رسمی نیست.',
    AppLanguage.en:
        'A starter template for studying Japanese with Duolingo — you can edit or delete the steps and questions; it is not an official curriculum.',
    AppLanguage.ar:
        'قالب بداية لدراسة اليابانية مع دولينجو — يمكنك تعديل الخطوات والأسئلة أو حذفها؛ ليس منهجًا رسميًا.',
    AppLanguage.es:
        'Plantilla inicial para estudiar japonés con Duolingo — puedes editar o borrar los pasos y preguntas; no es un plan oficial.',
    AppLanguage.de:
        'Startvorlage zum Japanischlernen mit Duolingo — Schritte und Fragen kannst du bearbeiten oder löschen; kein offizieller Lehrplan.',
    AppLanguage.fr:
        'Modèle de départ pour étudier le japonais avec Duolingo — vous pouvez modifier ou supprimer étapes et questions ; ce n’est pas un programme officiel.',
  },
  'lcSeedStep1': {
    AppLanguage.fa: 'هیراگانا — ۴۶ حرف پایه',
    AppLanguage.en: 'Hiragana — 46 basic characters',
    AppLanguage.ar: 'هيراغانا — ٤٦ حرفًا أساسيًا',
    AppLanguage.es: 'Hiragana — 46 caracteres básicos',
    AppLanguage.de: 'Hiragana — 46 Grundzeichen',
    AppLanguage.fr: 'Hiragana — 46 caractères de base',
  },
  'lcSeedStep2': {
    AppLanguage.fa: 'کاتاکانا — ۴۶ حرف پایه',
    AppLanguage.en: 'Katakana — 46 basic characters',
    AppLanguage.ar: 'كاتاكانا — ٤٦ حرفًا أساسيًا',
    AppLanguage.es: 'Katakana — 46 caracteres básicos',
    AppLanguage.de: 'Katakana — 46 Grundzeichen',
    AppLanguage.fr: 'Katakana — 46 caractères de base',
  },
  'lcSeedStep3': {
    AppLanguage.fa: 'سلام و معرفی خود (はじめまして)',
    AppLanguage.en: 'Greetings and introducing yourself (はじめまして)',
    AppLanguage.ar: 'التحية وتقديم النفس (はじめまして)',
    AppLanguage.es: 'Saludos y presentarse (はじめまして)',
    AppLanguage.de: 'Begrüßung und sich vorstellen (はじめまして)',
    AppLanguage.fr: 'Salutations et se présenter (はじめまして)',
  },
  'lcSeedStep4': {
    AppLanguage.fa: 'اعداد ۱ تا ۱۰۰',
    AppLanguage.en: 'Numbers 1 to 100',
    AppLanguage.ar: 'الأعداد ١ إلى ١٠٠',
    AppLanguage.es: 'Números del 1 al 100',
    AppLanguage.de: 'Zahlen 1 bis 100',
    AppLanguage.fr: 'Nombres de 1 à 100',
  },
  'lcSeedStep5': {
    AppLanguage.fa: 'واژگان پایه N5 — ۵۰ واژه',
    AppLanguage.en: 'Basic N5 vocabulary — 50 words',
    AppLanguage.ar: 'مفردات N5 الأساسية — ٥٠ كلمة',
    AppLanguage.es: 'Vocabulario básico N5 — 50 palabras',
    AppLanguage.de: 'N5-Grundwortschatz — 50 Wörter',
    AppLanguage.fr: 'Vocabulaire de base N5 — 50 mots',
  },
  'lcSeedStep6': {
    AppLanguage.fa: 'ذرات پایه (は、が、を、に、で)',
    AppLanguage.en: 'Basic particles (は、が、を、に、で)',
    AppLanguage.ar: 'الأدوات الأساسية (は、が、を、に、で)',
    AppLanguage.es: 'Partículas básicas (は、が、を、に、で)',
    AppLanguage.de: 'Grundpartikel (は、が、を、に、で)',
    AppLanguage.fr: 'Particules de base (は、が、を、に、で)',
  },
  'lcSeedStep7': {
    AppLanguage.fa: 'افعال پایه — شکل ます',
    AppLanguage.en: 'Basic verbs — ます form',
    AppLanguage.ar: 'الأفعال الأساسية — صيغة ます',
    AppLanguage.es: 'Verbos básicos — forma ます',
    AppLanguage.de: 'Grundverben — ます-Form',
    AppLanguage.fr: 'Verbes de base — forme ます',
  },
  'lcSeedStep8': {
    AppLanguage.fa: 'کانجی پایه N5 — ۱۰۰ کانجی',
    AppLanguage.en: 'Basic N5 kanji — 100 kanji',
    AppLanguage.ar: 'كانجي N5 الأساسي — ١٠٠ كانجي',
    AppLanguage.es: 'Kanji básicos N5 — 100 kanji',
    AppLanguage.de: 'N5-Grundkanji — 100 Kanji',
    AppLanguage.fr: 'Kanji de base N5 — 100 kanji',
  },
  'lcSeedQ1': {
    AppLanguage.fa: '«ありがとう» یعنی چه؟',
    AppLanguage.en: 'What does «ありがとう» mean?',
    AppLanguage.ar: 'ماذا يعني «ありがとう»؟',
    AppLanguage.es: '¿Qué significa «ありがとう»?',
    AppLanguage.de: 'Was bedeutet «ありがとう»?',
    AppLanguage.fr: 'Que signifie «ありがとう» ?',
  },
  'lcSeedA1': {
    AppLanguage.fa: 'ممنونم',
    AppLanguage.en: 'Thank you',
    AppLanguage.ar: 'شكرًا',
    AppLanguage.es: 'Gracias',
    AppLanguage.de: 'Danke',
    AppLanguage.fr: 'Merci',
  },
  'lcSeedQ2': {
    AppLanguage.fa: '«おはよう» یعنی چه؟',
    AppLanguage.en: 'What does «おはよう» mean?',
    AppLanguage.ar: 'ماذا يعني «おはよう»؟',
    AppLanguage.es: '¿Qué significa «おはよう»?',
    AppLanguage.de: 'Was bedeutet «おはよう»?',
    AppLanguage.fr: 'Que signifie «おはよう» ?',
  },
  'lcSeedA2': {
    AppLanguage.fa: 'صبح بخیر',
    AppLanguage.en: 'Good morning',
    AppLanguage.ar: 'صباح الخير',
    AppLanguage.es: 'Buenos días',
    AppLanguage.de: 'Guten Morgen',
    AppLanguage.fr: 'Bonjour',
  },
  'lcSeedQ3': {
    AppLanguage.fa: 'عدد ۳ به ژاپنی چیست؟',
    AppLanguage.en: 'What is the number 3 in Japanese?',
    AppLanguage.ar: 'ما العدد ٣ باليابانية؟',
    AppLanguage.es: '¿Cómo se dice el número 3 en japonés?',
    AppLanguage.de: 'Wie heißt die Zahl 3 auf Japanisch?',
    AppLanguage.fr: 'Comment dit-on le nombre 3 en japonais ?',
  },
  'lcSeedA3': {
    AppLanguage.fa: 'さん',
    AppLanguage.en: 'さん',
    AppLanguage.ar: 'さん',
    AppLanguage.es: 'さん',
    AppLanguage.de: 'さん',
    AppLanguage.fr: 'さん',
  },
  'lcNoSuggestionsYet': {
    AppLanguage.fa: 'هنوز پیشنهادی نیست',
    AppLanguage.en: 'No suggestions yet',
    AppLanguage.ar: 'لا اقتراحات بعد',
    AppLanguage.es: 'Aún no hay sugerencias',
    AppLanguage.de: 'Noch keine Vorschläge',
    AppLanguage.fr: 'Aucune suggestion pour le moment',
  },
  'lcNoMountainYet': {
    AppLanguage.fa: 'هنوز کوهی انتخاب نکردی',
    AppLanguage.en: 'You have not chosen a mountain yet',
    AppLanguage.ar: 'لم تختر جبلًا بعد',
    AppLanguage.es: 'Aún no has elegido una montaña',
    AppLanguage.de: 'Du hast noch keinen Berg gewählt',
    AppLanguage.fr: 'Vous n’avez pas encore choisi de montagne',
  },
  'lcGoalProgressSemantic': {
    AppLanguage.fa: 'پیشرفت {0}: {1} از {2} وظیفه',
    AppLanguage.en: 'Progress {0}: {1} of {2} tasks',
    AppLanguage.ar: 'تقدم {0}: {1} من {2} مهمة',
    AppLanguage.es: 'Progreso {0}: {1} de {2} tareas',
    AppLanguage.de: 'Fortschritt {0}: {1} von {2} Aufgaben',
    AppLanguage.fr: 'Progression {0} : {1} tâches sur {2}',
  },
  'lcTasksOf': {
    AppLanguage.fa: '{0} از {1} وظیفه',
    AppLanguage.en: '{0} of {1} tasks',
    AppLanguage.ar: '{0} من {1} مهمة',
    AppLanguage.es: '{0} de {1} tareas',
    AppLanguage.de: '{0} von {1} Aufgaben',
    AppLanguage.fr: '{0} tâches sur {1}',
  },
  'lcGoalTargetValue': {
    AppLanguage.fa: '{0}: {1}',
    AppLanguage.en: '{0}: {1}',
    AppLanguage.ar: '{0}: {1}',
    AppLanguage.es: '{0}: {1}',
    AppLanguage.de: '{0}: {1}',
    AppLanguage.fr: '{0} : {1}',
  },
  'lcInsightTasksTitle': {
    AppLanguage.fa: 'این هفته {0} وظیفه رو تموم کردی',
    AppLanguage.en: 'This week you finished {0} tasks',
    AppLanguage.ar: 'هذا الأسبوع أنجزت {0} مهمة',
    AppLanguage.es: 'Esta semana terminaste {0} tareas',
    AppLanguage.de: 'Diese Woche hast du {0} Aufgaben erledigt',
    AppLanguage.fr: 'Cette semaine, vous avez terminé {0} tâches',
  },
  'lcInsightTasksBody': {
    AppLanguage.fa:
        'همین قدم‌های کوچیک باغت رو جلو می‌برن؛ یه وظیفهٔ کوچیک برای فردا انتخاب کن تا ریتمت حفظ بشه.',
    AppLanguage.en:
        'These small steps move your garden forward; pick a small task for tomorrow to keep your rhythm.',
    AppLanguage.ar:
        'هذه الخطوات الصغيرة تقدم حديقتك؛ اختر مهمة صغيرة للغد لتحافظ على إيقاعك.',
    AppLanguage.es:
        'Estos pasos pequeños hacen avanzar tu jardín; elige una tarea pequeña para mañana y mantén tu ritmo.',
    AppLanguage.de:
        'Diese kleinen Schritte bringen deinen Garten voran; wähle eine kleine Aufgabe für morgen, um deinen Rhythmus zu halten.',
    AppLanguage.fr:
        'Ces petits pas font avancer votre jardin ; choisissez une petite tâche pour demain pour garder votre rythme.',
  },
  'lcInsightHabitsTitle': {
    AppLanguage.fa: '{0} ثبت عادت در این هفته',
    AppLanguage.en: '{0} habit check-ins this week',
    AppLanguage.ar: '{0} تسجيل عادة هذا الأسبوع',
    AppLanguage.es: '{0} registros de hábitos esta semana',
    AppLanguage.de: '{0} Gewohnheits-Einträge diese Woche',
    AppLanguage.fr: '{0} enregistrements d\'habitudes cette semaine',
  },
  'lcInsightHabitsBody': {
    AppLanguage.fa:
        'گیاه‌هات دارن آب می‌خورن. امروز هم یه ثبت کوچیک بهشون اضافه کن.',
    AppLanguage.en:
        'Your plants are being watered. Add a small check-in today too.',
    AppLanguage.ar: 'نباتاتك تُسقى. أضف تسجيلًا صغيرًا اليوم أيضًا.',
    AppLanguage.es:
        'Tus plantas reciben agua. Añade hoy también un registro pequeño.',
    AppLanguage.de:
        'Deine Pflanzen werden gegossen. Füge heute noch einen kleinen Eintrag hinzu.',
    AppLanguage.fr:
        'Vos plantes sont arrosées. Ajoutez aussi un petit enregistrement aujourd’hui.',
  },
  'lcInsightOverdueTitle': {
    AppLanguage.fa: '{0} وظیفه عقب افتاده',
    AppLanguage.en: '{0} overdue tasks',
    AppLanguage.ar: '{0} مهمة متأخرة',
    AppLanguage.es: '{0} tareas vencidas',
    AppLanguage.de: '{0} überfällige Aufgaben',
    AppLanguage.fr: '{0} tâches en retard',
  },
  'lcInsightOverdueBody': {
    AppLanguage.fa: 'بدون سرزنش؛ فقط کوچیک‌ترینش رو بردار و امروز تمومش کن.',
    AppLanguage.en: 'No blame; just take the smallest one and finish it today.',
    AppLanguage.ar: 'دون لوم؛ خذ الأصغر فقط وأنهها اليوم.',
    AppLanguage.es: 'Sin culpa; toma la más pequeña y termínala hoy.',
    AppLanguage.de:
        'Ohne Vorwurf; nimm einfach die kleinste und erledige sie heute.',
    AppLanguage.fr:
        'Sans reproche ; prenez la plus petite et terminez-la aujourd’hui.',
  },
  'lcInsightStartTitle': {
    AppLanguage.fa: 'از یه قدم کوچیک شروع کن',
    AppLanguage.en: 'Start with a small step',
    AppLanguage.ar: 'ابدأ بخطوة صغيرة',
    AppLanguage.es: 'Empieza con un paso pequeño',
    AppLanguage.de: 'Beginne mit einem kleinen Schritt',
    AppLanguage.fr: 'Commencez par un petit pas',
  },
  'lcInsightStartBody': {
    AppLanguage.fa:
        'یه وظیفهٔ پنج‌دقیقه‌ای برای امروز بنویس؛ گزارش هفتهٔ بعد از همین‌جا ساخته می‌شه.',
    AppLanguage.en:
        'Write a five-minute task for today; next week’s report is built from right here.',
    AppLanguage.ar:
        'اكتب مهمة من خمس دقائق لليوم؛ تقرير الأسبوع القادم يُبنى من هنا.',
    AppLanguage.es:
        'Escribe una tarea de cinco minutos para hoy; el informe de la próxima semana nace aquí.',
    AppLanguage.de:
        'Schreibe eine Fünf-Minuten-Aufgabe für heute; der Bericht nächster Woche entsteht genau hier.',
    AppLanguage.fr:
        'Écrivez une tâche de cinq minutes pour aujourd’hui ; le rapport de la semaine prochaine naît ici.',
  },
  'lcReportImageFailed': {
    AppLanguage.fa: 'تصویر گزارش ساخته نشد. یه بار دیگه تلاش کن.',
    AppLanguage.en: 'The report image could not be created. Try once more.',
    AppLanguage.ar: 'تعذر إنشاء صورة التقرير. حاول مرة أخرى.',
    AppLanguage.es:
        'No se pudo crear la imagen del informe. Inténtalo otra vez.',
    AppLanguage.de:
        'Das Berichtsbild konnte nicht erstellt werden. Versuche es noch einmal.',
    AppLanguage.fr: 'Impossible de créer l’image du rapport. Réessayez.',
  },
  'lcShareSubject': {
    AppLanguage.fa: 'گزارش هفتگی مدیریت زندگی',
    AppLanguage.en: 'Weekly life-management report',
    AppLanguage.ar: 'تقرير إدارة الحياة الأسبوعي',
    AppLanguage.es: 'Informe semanal de gestión de vida',
    AppLanguage.de: 'Wöchentlicher Lebensbericht',
    AppLanguage.fr: 'Rapport hebdomadaire de gestion de vie',
  },
  'lcShareText': {
    AppLanguage.fa: 'گزارش هفتگی من از «سیستم زندگی شخصی»',
    AppLanguage.en: 'My weekly report from “Personal Life System”',
    AppLanguage.ar: 'تقريري الأسبوعي من «نظام الحياة الشخصي»',
    AppLanguage.es: 'Mi informe semanal de «Sistema de Vida Personal»',
    AppLanguage.de: 'Mein Wochenbericht aus „Persönliches Lebenssystem“',
    AppLanguage.fr: 'Mon rapport hebdomadaire de « Système de vie personnel »',
  },
  'lcShareCancelled': {
    AppLanguage.fa: 'اشتراک‌گذاری لغو شد؛ گزارشت همین‌جا می‌مونه.',
    AppLanguage.en: 'Sharing cancelled; your report stays right here.',
    AppLanguage.ar: 'أُلغيت المشاركة؛ تقريرك يبقى هنا.',
    AppLanguage.es: 'Compartir cancelado; tu informe se queda aquí.',
    AppLanguage.de: 'Teilen abgebrochen; dein Bericht bleibt hier.',
    AppLanguage.fr: 'Partage annulé ; votre rapport reste ici.',
  },
  'lcShareFailed': {
    AppLanguage.fa: 'اشتراک‌گذاری نشد. یه بار دیگه تلاش کن.',
    AppLanguage.en: 'Sharing failed. Try once more.',
    AppLanguage.ar: 'فشلت المشاركة. حاول مرة أخرى.',
    AppLanguage.es: 'No se pudo compartir. Inténtalo otra vez.',
    AppLanguage.de: 'Teilen fehlgeschlagen. Versuche es noch einmal.',
    AppLanguage.fr: 'Échec du partage. Réessayez.',
  },
  'lcSaveWeeklyReport': {
    AppLanguage.fa: 'ذخیرهٔ گزارش هفتگی',
    AppLanguage.en: 'Save weekly report',
    AppLanguage.ar: 'حفظ التقرير الأسبوعي',
    AppLanguage.es: 'Guardar informe semanal',
    AppLanguage.de: 'Wochenbericht speichern',
    AppLanguage.fr: 'Enregistrer le rapport hebdomadaire',
  },
  'lcReportSaved': {
    AppLanguage.fa: 'تصویر گزارش هفتگی ذخیره شد.',
    AppLanguage.en: 'Weekly report image saved.',
    AppLanguage.ar: 'حُفظت صورة التقرير الأسبوعي.',
    AppLanguage.es: 'Imagen del informe semanal guardada.',
    AppLanguage.de: 'Bild des Wochenberichts gespeichert.',
    AppLanguage.fr: 'Image du rapport hebdomadaire enregistrée.',
  },
  'lcSaveFailed': {
    AppLanguage.fa: 'ذخیره نشد. یه بار دیگه تلاش کن.',
    AppLanguage.en: 'Saving failed. Try once more.',
    AppLanguage.ar: 'فشل الحفظ. حاول مرة أخرى.',
    AppLanguage.es: 'No se pudo guardar. Inténtalo otra vez.',
    AppLanguage.de: 'Speichern fehlgeschlagen. Versuche es noch einmal.',
    AppLanguage.fr: 'Échec de l’enregistrement. Réessayez.',
  },
  'lcMoodLast28': {
    AppLanguage.fa: 'حال‌وهوای ۲۸ روز گذشته',
    AppLanguage.en: 'Mood of the last 28 days',
    AppLanguage.ar: 'مزاج آخر ٢٨ يومًا',
    AppLanguage.es: 'Ánimo de los últimos 28 días',
    AppLanguage.de: 'Stimmung der letzten 28 Tage',
    AppLanguage.fr: 'Humeur des 28 derniers jours',
  },
  'lcReadingMood': {
    AppLanguage.fa: 'در حال خواندن چک‌این‌های حال…',
    AppLanguage.en: 'Reading mood check-ins…',
    AppLanguage.ar: 'جارٍ قراءة تسجيلات المزاج…',
    AppLanguage.es: 'Leyendo registros de ánimo…',
    AppLanguage.de: 'Stimmungs-Einträge werden gelesen…',
    AppLanguage.fr: 'Lecture des enregistrements d’humeur…',
  },
  'lcMoodNoneYet': {
    AppLanguage.fa:
        'هنوز چک‌این حالی ثبت نکردی. از صفحهٔ «امروز» هر روز حالت رو ثبت کن تا اینجا تصویرش رو ببینی؛ بدون داده، چیزی حدس نمی‌زنیم.',
    AppLanguage.en:
        'You have not logged a mood check-in yet. Log your mood every day from the “Today” page to see its picture here; without data, we guess nothing.',
    AppLanguage.ar:
        'لم تسجل مزاجك بعد. سجل مزاجك كل يوم من صفحة «اليوم» لترى صورته هنا؛ دون بيانات لا نخمن شيئًا.',
    AppLanguage.es:
        'Aún no has registrado tu ánimo. Regístralo cada día desde la página «Hoy» para ver su imagen aquí; sin datos no adivinamos nada.',
    AppLanguage.de:
        'Du hast noch keine Stimmung eingetragen. Trage sie jeden Tag auf der Seite „Heute“ ein, um hier ihr Bild zu sehen; ohne Daten raten wir nichts.',
    AppLanguage.fr:
        'Vous n’avez pas encore enregistré votre humeur. Enregistrez-la chaque jour depuis la page « Aujourd’hui » pour en voir l’image ici ; sans données, nous ne devinons rien.',
  },
  'lcMoodFewCheckIns': {
    AppLanguage.fa:
        'تا حالا {0} چک‌این حال ثبت کردی؛ برای یه توزیع قابل اعتماد دست‌کم ۳ ثبت لازم داریم. ادامه بده، نزدیکه.',
    AppLanguage.en:
        'So far you have logged {0} mood check-ins; we need at least 3 for a reliable distribution. Keep going, it is close.',
    AppLanguage.ar:
        'حتى الآن سجلت {0} تسجيل مزاج؛ نحتاج ٣ على الأقل لتوزيع موثوق. تابع، اقتربت.',
    AppLanguage.es:
        'Hasta ahora registraste {0} ánimos; necesitamos al menos 3 para una distribución fiable. Sigue, está cerca.',
    AppLanguage.de:
        'Bisher hast du {0} Stimmungen eingetragen; für eine verlässliche Verteilung brauchen wir mindestens 3. Weiter so, es ist nah.',
    AppLanguage.fr:
        'Vous avez enregistré {0} humeurs ; il en faut au moins 3 pour une répartition fiable. Continuez, c’est proche.',
  },
  'lcDaysValue': {
    AppLanguage.fa: '{0} روز',
    AppLanguage.en: '{0} days',
    AppLanguage.ar: '{0} يوم',
    AppLanguage.es: '{0} días',
    AppLanguage.de: '{0} Tage',
    AppLanguage.fr: '{0} jours',
  },
  'lcMoodDaysSemantic': {
    AppLanguage.fa: '{0}: {1} روز',
    AppLanguage.en: '{0}: {1} days',
    AppLanguage.ar: '{0}: {1} يوم',
    AppLanguage.es: '{0}: {1} días',
    AppLanguage.de: '{0}: {1} Tage',
    AppLanguage.fr: '{0} : {1} jours',
  },
  'lcWeekReportEmptyTitle': {
    AppLanguage.fa: 'گزارش این هفته هنوز خالیه',
    AppLanguage.en: 'This week’s report is still empty',
    AppLanguage.ar: 'تقرير هذا الأسبوع فارغ بعد',
    AppLanguage.es: 'El informe de esta semana aún está vacío',
    AppLanguage.de: 'Der Bericht dieser Woche ist noch leer',
    AppLanguage.fr: 'Le rapport de cette semaine est encore vide',
  },
  'lcWeeklyReport': {
    AppLanguage.fa: 'گزارش هفتگی',
    AppLanguage.en: 'Weekly report',
    AppLanguage.ar: 'التقرير الأسبوعي',
    AppLanguage.es: 'Informe semanal',
    AppLanguage.de: 'Wochenbericht',
    AppLanguage.fr: 'Rapport hebdomadaire',
  },
  'lcWeeklyTrophySemantic': {
    AppLanguage.fa: 'جام سه‌بعدی گزارش هفتگی',
    AppLanguage.en: '3D weekly report trophy',
    AppLanguage.ar: 'كأس التقرير الأسبوعي ثلاثي الأبعاد',
    AppLanguage.es: 'Trofeo 3D del informe semanal',
    AppLanguage.de: '3D-Pokal des Wochenberichts',
    AppLanguage.fr: 'Trophée 3D du rapport hebdomadaire',
  },
  'lcTasksDoneValue': {
    AppLanguage.fa: '{0} کار تموم‌شده',
    AppLanguage.en: '{0} tasks done',
    AppLanguage.ar: '{0} مهمة منجزة',
    AppLanguage.es: '{0} tareas hechas',
    AppLanguage.de: '{0} Aufgaben erledigt',
    AppLanguage.fr: '{0} tâches terminées',
  },
  'lcDateRange': {
    AppLanguage.fa: '{0} تا {1}',
    AppLanguage.en: '{0} to {1}',
    AppLanguage.ar: '{0} إلى {1}',
    AppLanguage.es: '{0} a {1}',
    AppLanguage.de: '{0} bis {1}',
    AppLanguage.fr: '{0} au {1}',
  },
  'lcWeeklyReportYours': {
    AppLanguage.fa: 'گزارش هفتگی زندگی تو',
    AppLanguage.en: 'Your weekly life report',
    AppLanguage.ar: 'تقرير حياتك الأسبوعي',
    AppLanguage.es: 'Tu informe semanal de vida',
    AppLanguage.de: 'Dein wöchentlicher Lebensbericht',
    AppLanguage.fr: 'Votre rapport hebdomadaire de vie',
  },
  'lcRuleBased': {
    AppLanguage.fa: 'قانون‌محور',
    AppLanguage.en: 'Rule-based',
    AppLanguage.ar: 'قائم على القواعد',
    AppLanguage.es: 'Basado en reglas',
    AppLanguage.de: 'Regelbasiert',
    AppLanguage.fr: 'Basé sur des règles',
  },
  'lcActivityTrend': {
    AppLanguage.fa: 'روند فعالیت این هفته',
    AppLanguage.en: 'This week’s activity trend',
    AppLanguage.ar: 'اتجاه نشاط هذا الأسبوع',
    AppLanguage.es: 'Tendencia de actividad de esta semana',
    AppLanguage.de: 'Aktivitätstrend dieser Woche',
    AppLanguage.fr: 'Tendance d’activité de cette semaine',
  },
  'lcActivityTrendCaption': {
    AppLanguage.fa: 'ثبت عادت‌ها و وظایف تموم‌شدهٔ هر روز، از شنبه تا امروز.',
    AppLanguage.en:
        'Habit check-ins and finished tasks each day, from Saturday to today.',
    AppLanguage.ar:
        'تسجيلات العادات والمهام المنجزة كل يوم، من السبت إلى اليوم.',
    AppLanguage.es:
        'Registros de hábitos y tareas terminadas cada día, del sábado a hoy.',
    AppLanguage.de:
        'Gewohnheits-Einträge und erledigte Aufgaben jeden Tag, von Samstag bis heute.',
    AppLanguage.fr:
        'Enregistrements d’habitudes et tâches terminées chaque jour, de samedi à aujourd’hui.',
  },
  'lcWeekJustStarted': {
    AppLanguage.fa:
        'هفته تازه شروع شده؛ از فردا روند فعالیتت اینجا کشیده می‌شه.',
    AppLanguage.en:
        'The week has just started; from tomorrow your activity trend is drawn here.',
    AppLanguage.ar: 'بدأ الأسبوع للتو؛ من الغد يُرسم اتجاه نشاطك هنا.',
    AppLanguage.es:
        'La semana acaba de empezar; desde mañana tu tendencia de actividad se dibuja aquí.',
    AppLanguage.de:
        'Die Woche hat gerade begonnen; ab morgen wird dein Aktivitätstrend hier gezeichnet.',
    AppLanguage.fr:
        'La semaine vient de commencer ; dès demain, votre tendance d’activité se dessine ici.',
  },
  'lcActivityTrendSemantic': {
    AppLanguage.fa: 'روند فعالیت هفته: {0}',
    AppLanguage.en: 'Week activity trend: {0}',
    AppLanguage.ar: 'اتجاه نشاط الأسبوع: {0}',
    AppLanguage.es: 'Tendencia de actividad semanal: {0}',
    AppLanguage.de: 'Aktivitätstrend der Woche: {0}',
    AppLanguage.fr: 'Tendance d’activité de la semaine : {0}',
  },
  'lcActivityItem': {
    AppLanguage.fa: '{0} {1} فعالیت{2}',
    AppLanguage.en: '{0} {1} activities{2}',
    AppLanguage.ar: '{0} {1} نشاط{2}',
    AppLanguage.es: '{0} {1} actividades{2}',
    AppLanguage.de: '{0} {1} Aktivitäten{2}',
    AppLanguage.fr: '{0} {1} activités{2}',
  },
  'lcTodaySuffix': {
    AppLanguage.fa: ' (امروز)',
    AppLanguage.en: ' (today)',
    AppLanguage.ar: ' (اليوم)',
    AppLanguage.es: ' (hoy)',
    AppLanguage.de: ' (heute)',
    AppLanguage.fr: ' (aujourd’hui)',
  },
  'lcListSeparator': {
    AppLanguage.fa: '، ',
    AppLanguage.en: ', ',
    AppLanguage.ar: '، ',
    AppLanguage.es: ', ',
    AppLanguage.de: ', ',
    AppLanguage.fr: ', ',
  },
  'lcWeekInsight': {
    AppLanguage.fa: 'بینش این هفته',
    AppLanguage.en: 'This week’s insight',
    AppLanguage.ar: 'بصيرة هذا الأسبوع',
    AppLanguage.es: 'Idea de esta semana',
    AppLanguage.de: 'Erkenntnis dieser Woche',
    AppLanguage.fr: 'Aperçu de cette semaine',
  },
  'lcSessionTimes': {
    AppLanguage.fa: 'جلسه {0}: {1} بار',
    AppLanguage.en: '{0} session: {1} times',
    AppLanguage.ar: 'جلسة {0}: {1} مرة',
    AppLanguage.es: 'Sesión de {0}: {1} veces',
    AppLanguage.de: '{0}-Sitzung: {1} Mal',
    AppLanguage.fr: 'Séance du {0} : {1} fois',
  },
  'lcReportHonestNote': {
    AppLanguage.fa:
        'این گزارش قانون‌محوره و فقط از داده‌های روی همین گوشی ساخته شده؛ هیچ حدس و هوش مصنوعی‌ای در کار نیست.',
    AppLanguage.en:
        'This report is rule-based and built only from data on this phone; there is no guessing and no AI involved.',
    AppLanguage.ar:
        'هذا التقرير قائم على القواعد ومبني فقط على بيانات هذا الهاتف؛ لا تخمين ولا ذكاء اصطناعي.',
    AppLanguage.es:
        'Este informe se basa en reglas y solo en datos de este teléfono; sin adivinanzas ni IA.',
    AppLanguage.de:
        'Dieser Bericht ist regelbasiert und nur aus Daten auf diesem Telefon gebaut; kein Raten und keine KI.',
    AppLanguage.fr:
        'Ce rapport est basé sur des règles et uniquement sur les données de ce téléphone ; aucune devinette, aucune IA.',
  },
  'lcPreparingImage': {
    AppLanguage.fa: 'در حال آماده‌کردن تصویر…',
    AppLanguage.en: 'Preparing image…',
    AppLanguage.ar: 'جارٍ تجهيز الصورة…',
    AppLanguage.es: 'Preparando imagen…',
    AppLanguage.de: 'Bild wird vorbereitet…',
    AppLanguage.fr: 'Préparation de l’image…',
  },
  'lcShareReportImage': {
    AppLanguage.fa: 'اشتراک‌گذاری تصویر گزارش',
    AppLanguage.en: 'Share report image',
    AppLanguage.ar: 'مشاركة صورة التقرير',
    AppLanguage.es: 'Compartir imagen del informe',
    AppLanguage.de: 'Berichtsbild teilen',
    AppLanguage.fr: 'Partager l’image du rapport',
  },
  'lcSaveReportImage': {
    AppLanguage.fa: 'ذخیرهٔ تصویر گزارش',
    AppLanguage.en: 'Save report image',
    AppLanguage.ar: 'حفظ صورة التقرير',
    AppLanguage.es: 'Guardar imagen del informe',
    AppLanguage.de: 'Berichtsbild speichern',
    AppLanguage.fr: 'Enregistrer l’image du rapport',
  },
  'lcCoach': {
    AppLanguage.fa: 'مربی',
    AppLanguage.en: 'Coach',
    AppLanguage.ar: 'المدرب',
    AppLanguage.es: 'Entrenador',
    AppLanguage.de: 'Coach',
    AppLanguage.fr: 'Coach',
  },
  'lcCoachBubbleSemantic': {
    AppLanguage.fa: 'حباب گفت‌وگوی سه‌بعدی مربی',
    AppLanguage.en: '3D coach chat bubble',
    AppLanguage.ar: 'فقاعة محادثة المدرب ثلاثية الأبعاد',
    AppLanguage.es: 'Burbuja 3D de chat del entrenador',
    AppLanguage.de: '3D-Chatblase des Coaches',
    AppLanguage.fr: 'Bulle de discussion 3D du coach',
  },
  'lcSuggestionsValue': {
    AppLanguage.fa: '{0} پیشنهاد',
    AppLanguage.en: '{0} suggestions',
    AppLanguage.ar: '{0} اقتراح',
    AppLanguage.es: '{0} sugerencias',
    AppLanguage.de: '{0} Vorschläge',
    AppLanguage.fr: '{0} suggestions',
  },
  'lcTodaySuggestions': {
    AppLanguage.fa: 'پیشنهاد امروز',
    AppLanguage.en: 'Today\'s suggestions',
    AppLanguage.ar: 'اقتراحات اليوم',
    AppLanguage.es: 'Sugerencias de hoy',
    AppLanguage.de: 'Vorschläge für heute',
    AppLanguage.fr: 'Suggestions du jour',
  },
  'lcGreetingName': {
    AppLanguage.fa: '{0}، {1}',
    AppLanguage.en: '{0}, {1}',
    AppLanguage.ar: '{0}، {1}',
    AppLanguage.es: '{0}, {1}',
    AppLanguage.de: '{0}, {1}',
    AppLanguage.fr: '{0}, {1}',
  },
  'lcOrbThinking': {
    AppLanguage.fa: 'مربی در حال فکر کردن است',
    AppLanguage.en: 'The coach is thinking',
    AppLanguage.ar: 'المدرب يفكر',
    AppLanguage.es: 'El entrenador está pensando',
    AppLanguage.de: 'Der Coach denkt nach',
    AppLanguage.fr: 'Le coach réfléchit',
  },
  'lcOrbListening': {
    AppLanguage.fa: 'مربی گوش می‌دهد',
    AppLanguage.en: 'The coach is listening',
    AppLanguage.ar: 'المدرب يستمع',
    AppLanguage.es: 'El entrenador escucha',
    AppLanguage.de: 'Der Coach hört zu',
    AppLanguage.fr: 'Le coach écoute',
  },
  'lcOrbDone': {
    AppLanguage.fa: 'انجام شد',
    AppLanguage.en: 'Done',
    AppLanguage.ar: 'تم',
    AppLanguage.es: 'Hecho',
    AppLanguage.de: 'Erledigt',
    AppLanguage.fr: 'Fait',
  },
  'lcOrbUnknown': {
    AppLanguage.fa: 'دستور شناخته نشد',
    AppLanguage.en: 'Command not recognised',
    AppLanguage.ar: 'الأمر غير معروف',
    AppLanguage.es: 'Comando no reconocido',
    AppLanguage.de: 'Befehl nicht erkannt',
    AppLanguage.fr: 'Commande non reconnue',
  },
  'lcPreparingGarden': {
    AppLanguage.fa: 'در حال آماده‌کردن باغت…',
    AppLanguage.en: 'Preparing your garden…',
    AppLanguage.ar: 'جارٍ تجهيز حديقتك…',
    AppLanguage.es: 'Preparando tu jardín…',
    AppLanguage.de: 'Dein Garten wird vorbereitet…',
    AppLanguage.fr: 'Préparation de votre jardin…',
  },
  'lcClose': {
    AppLanguage.fa: 'بستن',
    AppLanguage.en: 'Close',
    AppLanguage.ar: 'إغلاق',
    AppLanguage.es: 'Cerrar',
    AppLanguage.de: 'Schließen',
    AppLanguage.fr: 'Fermer',
  },
  'lcWeekSat': {
    AppLanguage.fa: 'شنبه',
    AppLanguage.en: 'Saturday',
    AppLanguage.ar: 'السبت',
    AppLanguage.es: 'Sábado',
    AppLanguage.de: 'Samstag',
    AppLanguage.fr: 'Samedi',
  },
  'lcWeekSun': {
    AppLanguage.fa: 'یکشنبه',
    AppLanguage.en: 'Sunday',
    AppLanguage.ar: 'الأحد',
    AppLanguage.es: 'Domingo',
    AppLanguage.de: 'Sonntag',
    AppLanguage.fr: 'Dimanche',
  },
  'lcWeekMon': {
    AppLanguage.fa: 'دوشنبه',
    AppLanguage.en: 'Monday',
    AppLanguage.ar: 'الاثنين',
    AppLanguage.es: 'Lunes',
    AppLanguage.de: 'Montag',
    AppLanguage.fr: 'Lundi',
  },
  'lcWeekTue': {
    AppLanguage.fa: 'سه‌شنبه',
    AppLanguage.en: 'Tuesday',
    AppLanguage.ar: 'الثلاثاء',
    AppLanguage.es: 'Martes',
    AppLanguage.de: 'Dienstag',
    AppLanguage.fr: 'Mardi',
  },
  'lcWeekWed': {
    AppLanguage.fa: 'چهارشنبه',
    AppLanguage.en: 'Wednesday',
    AppLanguage.ar: 'الأربعاء',
    AppLanguage.es: 'Miércoles',
    AppLanguage.de: 'Mittwoch',
    AppLanguage.fr: 'Mercredi',
  },
  'lcWeekThu': {
    AppLanguage.fa: 'پنجشنبه',
    AppLanguage.en: 'Thursday',
    AppLanguage.ar: 'الخميس',
    AppLanguage.es: 'Jueves',
    AppLanguage.de: 'Donnerstag',
    AppLanguage.fr: 'Jeudi',
  },
  'lcWeekFri': {
    AppLanguage.fa: 'جمعه',
    AppLanguage.en: 'Friday',
    AppLanguage.ar: 'الجمعة',
    AppLanguage.es: 'Viernes',
    AppLanguage.de: 'Freitag',
    AppLanguage.fr: 'Vendredi',
  },
  'lcMoodSun': {
    AppLanguage.fa: 'آفتابی',
    AppLanguage.en: 'Sunny',
    AppLanguage.ar: 'مشمس',
    AppLanguage.es: 'Soleado',
    AppLanguage.de: 'Sonnig',
    AppLanguage.fr: 'Ensoleillé',
  },
  'lcMoodLeaf': {
    AppLanguage.fa: 'آرام',
    AppLanguage.en: 'Calm',
    AppLanguage.ar: 'هادئ',
    AppLanguage.es: 'Tranquilo',
    AppLanguage.de: 'Ruhig',
    AppLanguage.fr: 'Calme',
  },
  'lcMoodCloud': {
    AppLanguage.fa: 'ابری',
    AppLanguage.en: 'Cloudy',
    AppLanguage.ar: 'غائم',
    AppLanguage.es: 'Nublado',
    AppLanguage.de: 'Bewölkt',
    AppLanguage.fr: 'Nuageux',
  },
  'lcMoodRain': {
    AppLanguage.fa: 'بارانی',
    AppLanguage.en: 'Rainy',
    AppLanguage.ar: 'ممطر',
    AppLanguage.es: 'Lluvioso',
    AppLanguage.de: 'Regnerisch',
    AppLanguage.fr: 'Pluvieux',
  },
  'lcMoodStorm': {
    AppLanguage.fa: 'طوفانی',
    AppLanguage.en: 'Stormy',
    AppLanguage.ar: 'عاصف',
    AppLanguage.es: 'Tormentoso',
    AppLanguage.de: 'Stürmisch',
    AppLanguage.fr: 'Orageux',
  },
  'lcMoodGardenTitle': {
    AppLanguage.fa: 'روزهای آبیاری باغ',
    AppLanguage.en: 'Garden watering days',
    AppLanguage.ar: 'أيام سقي الحديقة',
    AppLanguage.es: 'Días de riego del jardín',
    AppLanguage.de: 'Garten-Gießtage',
    AppLanguage.fr: 'Jours d’arrosage du jardin',
  },
  'lcMoodGardenA': {
    AppLanguage.fa: 'روزهایی که دست‌کم یه گیاه آب خورد',
    AppLanguage.en: 'Days at least one plant was watered',
    AppLanguage.ar: 'أيام سُقي فيها نبات واحد على الأقل',
    AppLanguage.es: 'Días en que al menos una planta recibió agua',
    AppLanguage.de: 'Tage, an denen mindestens eine Pflanze gegossen wurde',
    AppLanguage.fr: 'Jours où au moins une plante a été arrosée',
  },
  'lcMoodGardenB': {
    AppLanguage.fa: 'روزهایی که هیچ گیاهی آب نخورد',
    AppLanguage.en: 'Days no plant was watered',
    AppLanguage.ar: 'أيام لم يُسقَ فيها أي نبات',
    AppLanguage.es: 'Días en que ninguna planta recibió agua',
    AppLanguage.de: 'Tage, an denen keine Pflanze gegossen wurde',
    AppLanguage.fr: 'Jours où aucune plante n’a été arrosée',
  },
  'lcMoodHabitTitle': {
    AppLanguage.fa: '«{0}» و حالت',
    AppLanguage.en: '“{0}” and your mood',
    AppLanguage.ar: '«{0}» ومزاجك',
    AppLanguage.es: '«{0}» y tu ánimo',
    AppLanguage.de: '„{0}“ und deine Stimmung',
    AppLanguage.fr: '« {0} » et votre humeur',
  },
  'lcMoodHabitA': {
    AppLanguage.fa: 'روزهایی که «{0}» رو انجام دادی',
    AppLanguage.en: 'Days you did “{0}”',
    AppLanguage.ar: 'أيام فعلت فيها «{0}»',
    AppLanguage.es: 'Días en que hiciste «{0}»',
    AppLanguage.de: 'Tage, an denen du „{0}“ gemacht hast',
    AppLanguage.fr: 'Jours où vous avez fait « {0} »',
  },
  'lcMoodHabitB': {
    AppLanguage.fa: 'روزهایی که انجامش ندادی',
    AppLanguage.en: 'Days you did not do it',
    AppLanguage.ar: 'أيام لم تفعلها',
    AppLanguage.es: 'Días en que no lo hiciste',
    AppLanguage.de: 'Tage, an denen du es nicht gemacht hast',
    AppLanguage.fr: 'Jours où vous ne l’avez pas fait',
  },
  'lcMoodFocusTitle': {
    AppLanguage.fa: 'روزهای تمرکز',
    AppLanguage.en: 'Focus days',
    AppLanguage.ar: 'أيام التركيز',
    AppLanguage.es: 'Días de enfoque',
    AppLanguage.de: 'Fokustage',
    AppLanguage.fr: 'Jours de concentration',
  },
  'lcMoodFocusA': {
    AppLanguage.fa: 'روزهایی که دست‌کم {0} دقیقه پومودورو داشتی',
    AppLanguage.en: 'Days with at least {0} minutes of Pomodoro',
    AppLanguage.ar: 'أيام فيها {0} دقيقة تركيز على الأقل',
    AppLanguage.es: 'Días con al menos {0} minutos de enfoque',
    AppLanguage.de: 'Tage mit mindestens {0} Minuten Fokus',
    AppLanguage.fr: 'Jours avec au moins {0} minutes de Pomodoro',
  },
  'lcMoodFocusB': {
    AppLanguage.fa: 'روزهایی که تمرکزت کمتر از این بود',
    AppLanguage.en: 'Days your focus was less than that',
    AppLanguage.ar: 'أيام كان تركيزك أقل من ذلك',
    AppLanguage.es: 'Días con menos enfoque que eso',
    AppLanguage.de: 'Tage mit weniger Fokus',
    AppLanguage.fr: 'Jours avec moins de concentration',
  },
  'lcYourMood': {
    AppLanguage.fa: 'حال‌وهوای تو',
    AppLanguage.en: 'Your mood',
    AppLanguage.ar: 'مزاجك',
    AppLanguage.es: 'Tu ánimo',
    AppLanguage.de: 'Deine Stimmung',
    AppLanguage.fr: 'Votre humeur',
  },
  'lcMoodNoneBasic': {
    AppLanguage.fa:
        'هنوز چک‌این حالی ثبت نکردی. از صفحهٔ «امروز» هر روز حالت رو با یه لمس ثبت کن تا اینجا تصویرش رو ببینی؛ بدون داده، چیزی حدس نمی‌زنیم.',
    AppLanguage.en:
        'You have not logged a mood check-in yet. Log your mood with one tap every day from the “Today” page to see its picture here; without data, we guess nothing.',
    AppLanguage.ar:
        'لم تسجل مزاجك بعد. سجل مزاجك بلمسة كل يوم من صفحة «اليوم» لترى صورته هنا؛ دون بيانات لا نخمن شيئًا.',
    AppLanguage.es:
        'Aún no has registrado tu ánimo. Regístralo con un toque cada día desde la página «Hoy» para ver su imagen aquí; sin datos no adivinamos nada.',
    AppLanguage.de:
        'Du hast noch keine Stimmung eingetragen. Trage sie jeden Tag mit einem Tipp auf der Seite „Heute“ ein, um hier ihr Bild zu sehen; ohne Daten raten wir nichts.',
    AppLanguage.fr:
        'Vous n’avez pas encore enregistré votre humeur. Enregistrez-la d’un toucher chaque jour depuis la page « Aujourd’hui » pour en voir l’image ici ; sans données, nous ne devinons rien.',
  },
  'lcMoodSummary': {
    AppLanguage.fa: 'در {0} روز گذشته {1} چک‌این حال ثبت کردی{2}.',
    AppLanguage.en: 'In the last {0} days you logged {1} mood check-ins{2}.',
    AppLanguage.ar: 'في آخر {0} يوم سجلت {1} تسجيل مزاج{2}.',
    AppLanguage.es: 'En los últimos {0} días registraste {1} ánimos{2}.',
    AppLanguage.de:
        'In den letzten {0} Tagen hast du {1} Stimmungen eingetragen{2}.',
    AppLanguage.fr:
        'Ces {0} derniers jours, vous avez enregistré {1} humeurs{2}.',
  },
  'lcMoodAverageSuffix': {
    AppLanguage.fa: ' و میانگین حالت نزدیک به «{0}» بوده',
    AppLanguage.en: ' and your average mood was near “{0}”',
    AppLanguage.ar: ' وكان متوسط مزاجك قريبًا من «{0}»',
    AppLanguage.es: ' y tu ánimo medio estuvo cerca de «{0}»',
    AppLanguage.de: ' und deine durchschnittliche Stimmung lag nahe „{0}“',
    AppLanguage.fr: ' et votre humeur moyenne était proche de « {0} »',
  },
  'lcDayMoodSemantic': {
    AppLanguage.fa: '{0}، {1}{2}: {3}',
    AppLanguage.en: '{0}, {1}{2}: {3}',
    AppLanguage.ar: '{0}، {1}{2}: {3}',
    AppLanguage.es: '{0}, {1}{2}: {3}',
    AppLanguage.de: '{0}, {1}{2}: {3}',
    AppLanguage.fr: '{0}, {1}{2} : {3}',
  },
  'lcTodayComma': {
    AppLanguage.fa: '، امروز',
    AppLanguage.en: ', today',
    AppLanguage.ar: '، اليوم',
    AppLanguage.es: ', hoy',
    AppLanguage.de: ', heute',
    AppLanguage.fr: ', aujourd’hui',
  },
  'lcNoCheckIn': {
    AppLanguage.fa: 'چک‌این نشده',
    AppLanguage.en: 'not checked in',
    AppLanguage.ar: 'غير مسجل',
    AppLanguage.es: 'sin registro',
    AppLanguage.de: 'nicht eingetragen',
    AppLanguage.fr: 'non enregistré',
  },
  'lcMoodValue': {
    AppLanguage.fa: 'حال {0}',
    AppLanguage.en: 'mood {0}',
    AppLanguage.ar: 'مزاج {0}',
    AppLanguage.es: 'ánimo {0}',
    AppLanguage.de: 'Stimmung {0}',
    AppLanguage.fr: 'humeur {0}',
  },
  'lcMoodBesideGarden': {
    AppLanguage.fa: 'حال‌وهوا کنار باغت',
    AppLanguage.en: 'Mood beside your garden',
    AppLanguage.ar: 'المزاج بجانب حديقتك',
    AppLanguage.es: 'Ánimo junto a tu jardín',
    AppLanguage.de: 'Stimmung neben deinem Garten',
    AppLanguage.fr: 'Humeur à côté de votre jardin',
  },
  'lcMoodCompareCaption': {
    AppLanguage.fa:
        'مقایسهٔ میانگین حالت در روزهای مختلف، از {0} روز گذشته و فقط از عددهای واقعی خودت.',
    AppLanguage.en:
        'Comparing average mood on different days, from the last {0} days and only from your real numbers.',
    AppLanguage.ar:
        'مقارنة متوسط المزاج في أيام مختلفة، من آخر {0} يوم ومن أرقامك الحقيقية فقط.',
    AppLanguage.es:
        'Comparación del ánimo medio en distintos días, de los últimos {0} días y solo con tus números reales.',
    AppLanguage.de:
        'Vergleich der durchschnittlichen Stimmung an verschiedenen Tagen, aus den letzten {0} Tagen und nur aus deinen echten Zahlen.',
    AppLanguage.fr:
        'Comparaison de l’humeur moyenne selon les jours, sur les {0} derniers jours et uniquement à partir de vos chiffres réels.',
  },
  'lcMoodNotEnough1': {
    AppLanguage.fa:
        'داده کافی نیست: تا حالا {0} چک‌این حال داری و برای یه مقایسهٔ قابل اعتماد دست‌کم {1} چک‌این لازم داریم. هر روز حالت رو ثبت کن؛ وقتی داده کافی شد، اینجا می‌بینی حالت کنار آبیاری و تمرکزت چطور بوده — بدون حدس و بدون ادعای علت.',
    AppLanguage.en:
        'Not enough data: you have {0} mood check-ins so far and we need at least {1} for a reliable comparison. Log your mood every day; when there is enough data, you will see here how your mood sat beside your watering and focus — no guessing and no claim of cause.',
    AppLanguage.ar:
        'بيانات غير كافية: لديك {0} تسجيل مزاج حتى الآن ونحتاج {1} على الأقل لمقارنة موثوقة. سجل مزاجك كل يوم؛ عندما تكفي البيانات سترى هنا كيف كان مزاجك بجانب سقيك وتركيزك — دون تخمين ودون ادعاء سبب.',
    AppLanguage.es:
        'Datos insuficientes: tienes {0} registros de ánimo y necesitamos al menos {1} para una comparación fiable. Registra tu ánimo cada día; cuando haya datos suficientes verás aquí cómo estuvo tu ánimo junto a tu riego y enfoque — sin adivinar ni afirmar causas.',
    AppLanguage.de:
        'Nicht genug Daten: Du hast bisher {0} Stimmungs-Einträge und wir brauchen mindestens {1} für einen verlässlichen Vergleich. Trage deine Stimmung jeden Tag ein; wenn genug Daten da sind, siehst du hier, wie deine Stimmung neben Gießen und Fokus lag — ohne Raten und ohne Ursachenbehauptung.',
    AppLanguage.fr:
        'Données insuffisantes : vous avez {0} enregistrements d’humeur et il en faut au moins {1} pour une comparaison fiable. Enregistrez votre humeur chaque jour ; quand les données suffiront, vous verrez ici comment votre humeur se situait à côté de votre arrosage et de votre concentration — sans deviner ni affirmer de cause.',
  },
  'lcMoodNotEnough2': {
    AppLanguage.fa:
        'داده کافی نیست: چک‌این‌هات به {0} رسیده، ولی برای هر مقایسه دست‌کم {1} روز در هر دو گروه لازم داریم و هنوز هیچ مقایسه‌ای به این حد نرسیده. ادامه بده، نزدیکه.',
    AppLanguage.en:
        'Not enough data: your check-ins reached {0}, but each comparison needs at least {1} days in both groups and no comparison has reached that yet. Keep going, it is close.',
    AppLanguage.ar:
        'بيانات غير كافية: وصلت تسجيلاتك إلى {0}، لكن كل مقارنة تحتاج {1} أيام على الأقل في كل مجموعة ولم تصل أي مقارنة إلى ذلك بعد. تابع، اقتربت.',
    AppLanguage.es:
        'Datos insuficientes: tus registros llegaron a {0}, pero cada comparación necesita al menos {1} días en ambos grupos y ninguna lo ha alcanzado aún. Sigue, está cerca.',
    AppLanguage.de:
        'Nicht genug Daten: Deine Einträge erreichten {0}, aber jeder Vergleich braucht mindestens {1} Tage in beiden Gruppen und noch keiner hat das erreicht. Weiter so, es ist nah.',
    AppLanguage.fr:
        'Données insuffisantes : vos enregistrements ont atteint {0}, mais chaque comparaison demande au moins {1} jours dans les deux groupes et aucune ne l’a encore atteint. Continuez, c’est proche.',
  },
  'lcMoodAssociationNote': {
    AppLanguage.fa:
        'این‌ها فقط همراهی‌ان، نه دلیل: نشون می‌دن حالت در چه روزهایی بالاتر یا پایین‌تر بوده، نه اینکه چی باعثش شده.',
    AppLanguage.en:
        'These are only associations, not causes: they show on which days your mood was higher or lower, not what caused it.',
    AppLanguage.ar:
        'هذه مجرد مصاحبة لا سبب: تظهر في أي أيام كان مزاجك أعلى أو أدنى، لا ما سببه.',
    AppLanguage.es:
        'Esto es solo asociación, no causa: muestra en qué días tu ánimo fue más alto o bajo, no qué lo causó.',
    AppLanguage.de:
        'Das sind nur Zusammenhänge, keine Ursachen: Sie zeigen, an welchen Tagen deine Stimmung höher oder niedriger war, nicht was sie verursacht hat.',
    AppLanguage.fr:
        'Ce ne sont que des associations, pas des causes : elles montrent quels jours votre humeur était plus haute ou plus basse, pas ce qui l’a causée.',
  },
  'lcMoodNoDifference': {
    AppLanguage.fa: 'تفاوت چشمگیری بین این دو دسته روز دیده نمی‌شه.',
    AppLanguage.en:
        'No striking difference is seen between these two kinds of days.',
    AppLanguage.ar: 'لا فرق لافت بين هذين النوعين من الأيام.',
    AppLanguage.es:
        'No se ve una diferencia notable entre estos dos tipos de días.',
    AppLanguage.de:
        'Kein auffälliger Unterschied zwischen diesen beiden Tagesarten.',
    AppLanguage.fr:
        'Aucune différence marquante entre ces deux types de jours.',
  },
  'lcMoodHigherFirst': {
    AppLanguage.fa: 'میانگین حالت در دستهٔ اول {0} از ۵ بالاتر بوده.',
    AppLanguage.en: 'Average mood in the first group was {0} out of 5 higher.',
    AppLanguage.ar: 'كان متوسط المزاج في المجموعة الأولى أعلى بمقدار {0} من ٥.',
    AppLanguage.es: 'El ánimo medio en el primer grupo fue {0} de 5 más alto.',
    AppLanguage.de:
        'Die durchschnittliche Stimmung in der ersten Gruppe war um {0} von 5 höher.',
    AppLanguage.fr:
        'L’humeur moyenne du premier groupe était supérieure de {0} sur 5.',
  },
  'lcMoodHigherSecond': {
    AppLanguage.fa: 'میانگین حالت در دستهٔ دوم {0} از ۵ بالاتر بوده.',
    AppLanguage.en: 'Average mood in the second group was {0} out of 5 higher.',
    AppLanguage.ar:
        'كان متوسط المزاج في المجموعة الثانية أعلى بمقدار {0} من ٥.',
    AppLanguage.es: 'El ánimo medio en el segundo grupo fue {0} de 5 más alto.',
    AppLanguage.de:
        'Die durchschnittliche Stimmung in der zweiten Gruppe war um {0} von 5 höher.',
    AppLanguage.fr:
        'L’humeur moyenne du second groupe était supérieure de {0} sur 5.',
  },
  'lcComparisonSemantic': {
    AppLanguage.fa:
        '{0}. {1}: میانگین {2} از ۵ در {3} روز. {4}: میانگین {5} از ۵ در {6} روز. {7}',
    AppLanguage.en:
        '{0}. {1}: average {2} out of 5 over {3} days. {4}: average {5} out of 5 over {6} days. {7}',
    AppLanguage.ar:
        '{0}. {1}: المتوسط {2} من ٥ في {3} يوم. {4}: المتوسط {5} من ٥ في {6} يوم. {7}',
    AppLanguage.es:
        '{0}. {1}: media {2} de 5 en {3} días. {4}: media {5} de 5 en {6} días. {7}',
    AppLanguage.de:
        '{0}. {1}: Durchschnitt {2} von 5 an {3} Tagen. {4}: Durchschnitt {5} von 5 an {6} Tagen. {7}',
    AppLanguage.fr:
        '{0}. {1} : moyenne {2} sur 5 sur {3} jours. {4} : moyenne {5} sur 5 sur {6} jours. {7}',
  },
  'lcAverageOf5': {
    AppLanguage.fa: '{0} از ۵',
    AppLanguage.en: '{0} of 5',
    AppLanguage.ar: '{0} من ٥',
    AppLanguage.es: '{0} de 5',
    AppLanguage.de: '{0} von 5',
    AppLanguage.fr: '{0} sur 5',
  },
  'lcDaysWithCheckIn': {
    AppLanguage.fa: '{0} روز با چک‌این',
    AppLanguage.en: '{0} days with check-in',
    AppLanguage.ar: '{0} يوم مع تسجيل',
    AppLanguage.es: '{0} días con registro',
    AppLanguage.de: '{0} Tage mit Eintrag',
    AppLanguage.fr: '{0} jours avec enregistrement',
  },
  'lcPercent': {
    AppLanguage.fa: '{0}٪',
    AppLanguage.en: '{0}%',
    AppLanguage.ar: '{0}٪',
    AppLanguage.es: '{0}%',
    AppLanguage.de: '{0} %',
    AppLanguage.fr: '{0} %',
  },
  'lcRuleOverloadTitle': {
    AppLanguage.fa: 'بار امروز بیشتر از ظرفیت است',
    AppLanguage.en: 'Today’s load is more than capacity',
    AppLanguage.ar: 'حمل اليوم أكبر من السعة',
    AppLanguage.es: 'La carga de hoy supera la capacidad',
    AppLanguage.de: 'Die heutige Last ist größer als die Kapazität',
    AppLanguage.fr: 'La charge du jour dépasse la capacité',
  },
  'lcRuleOverloadBody': {
    AppLanguage.fa:
        'زمان تخمینی وظایف امروز از ظرفیت روزانه‌ات بیشتر است. یکی از وظایف را به روز دیگری منتقل کن یا زمانش را کمتر کن.',
    AppLanguage.en:
        'The estimated time of today’s tasks is more than your daily capacity. Move one task to another day or reduce its time.',
    AppLanguage.ar:
        'الوقت المقدر لمهام اليوم أكبر من سعتك اليومية. انقل مهمة إلى يوم آخر أو قلل وقتها.',
    AppLanguage.es:
        'El tiempo estimado de las tareas de hoy supera tu capacidad diaria. Mueve una tarea a otro día o reduce su tiempo.',
    AppLanguage.de:
        'Die geschätzte Zeit der heutigen Aufgaben ist größer als deine Tageskapazität. Verschiebe eine Aufgabe auf einen anderen Tag oder verkürze ihre Zeit.',
    AppLanguage.fr:
        'Le temps estimé des tâches du jour dépasse votre capacité quotidienne. Déplacez une tâche à un autre jour ou réduisez son temps.',
  },
  'lcRuleOverloadEvidence': {
    AppLanguage.fa: 'بار امروز {0}، ظرفیت امروز {1}',
    AppLanguage.en: 'Today’s load {0}, today’s capacity {1}',
    AppLanguage.ar: 'حمل اليوم {0}، سعة اليوم {1}',
    AppLanguage.es: 'Carga de hoy {0}, capacidad de hoy {1}',
    AppLanguage.de: 'Heutige Last {0}, heutige Kapazität {1}',
    AppLanguage.fr: 'Charge du jour {0}, capacité du jour {1}',
  },
  'lcRuleOverdueTitle': {
    AppLanguage.fa: 'چند روز است وظیفه عقب‌افتاده داری',
    AppLanguage.en: 'You have had overdue tasks for several days',
    AppLanguage.ar: 'لديك مهام متأخرة منذ أيام',
    AppLanguage.es: 'Llevas varios días con tareas vencidas',
    AppLanguage.de: 'Du hast seit mehreren Tagen überfällige Aufgaben',
    AppLanguage.fr: 'Vous avez des tâches en retard depuis plusieurs jours',
  },
  'lcRuleOverdueBody': {
    AppLanguage.fa:
        'به‌جای اضافه کردن کار جدید، اول عقب‌افتاده‌ها را جمع کن. می‌توانی بعضی را به روزهای بعد منتقل کنی.',
    AppLanguage.en:
        'Instead of adding new work, first clear the overdue ones. You can move some to later days.',
    AppLanguage.ar:
        'بدل إضافة عمل جديد، اجمع المتأخرات أولًا. يمكنك نقل بعضها إلى أيام لاحقة.',
    AppLanguage.es:
        'En vez de añadir trabajo nuevo, primero recoge las vencidas. Puedes mover algunas a días posteriores.',
    AppLanguage.de:
        'Statt neue Arbeit hinzuzufügen, räume zuerst die überfälligen ab. Einige kannst du auf spätere Tage verschieben.',
    AppLanguage.fr:
        'Au lieu d’ajouter du travail, réglez d’abord les retards. Vous pouvez en déplacer certains à des jours ultérieurs.',
  },
  'lcRuleOverdueEvidence': {
    AppLanguage.fa:
        '{0} روز پیاپی وظیفه عقب‌افتاده؛ الان {1} وظیفه عقب‌افتاده است',
    AppLanguage.en:
        '{0} consecutive days with overdue tasks; now {1} tasks are overdue',
    AppLanguage.ar: '{0} يوم متتالٍ بمهام متأخرة؛ الآن {1} مهمة متأخرة',
    AppLanguage.es:
        '{0} días seguidos con tareas vencidas; ahora hay {1} tareas vencidas',
    AppLanguage.de:
        '{0} Tage in Folge mit überfälligen Aufgaben; jetzt sind {1} Aufgaben überfällig',
    AppLanguage.fr:
        '{0} jours consécutifs avec des tâches en retard ; {1} tâches sont en retard',
  },
  'lcRuleHabitRiskTitle': {
    AppLanguage.fa: 'گیاه «{0}» تشنه‌ست',
    AppLanguage.en: 'The plant “{0}” is thirsty',
    AppLanguage.ar: 'النبات «{0}» عطشان',
    AppLanguage.es: 'La planta «{0}» tiene sed',
    AppLanguage.de: 'Die Pflanze „{0}“ ist durstig',
    AppLanguage.fr: 'La plante « {0} » a soif',
  },
  'lcRuleHabitRiskBody': {
    AppLanguage.fa:
        'این گیاه {0} روز پیاپی آب خورده و {1} روزه آبیاری نشده. یه جرعهٔ کوچیک امروز کافیه؛ روزهای آبیاریت هیچ‌وقت از بین نمی‌رن.',
    AppLanguage.en:
        'This plant was watered {0} days in a row and has not been watered for {1} days. A small sip today is enough; your watering days never disappear.',
    AppLanguage.ar:
        'سُقي هذا النبات {0} يوم متتالٍ ولم يُسقَ منذ {1} يوم. رشفة صغيرة اليوم تكفي؛ أيام سقيك لا تختفي أبدًا.',
    AppLanguage.es:
        'Esta planta recibió agua {0} días seguidos y lleva {1} días sin riego. Un sorbo pequeño hoy basta; tus días de riego nunca desaparecen.',
    AppLanguage.de:
        'Diese Pflanze wurde {0} Tage in Folge gegossen und seit {1} Tagen nicht. Ein kleiner Schluck heute genügt; deine Gießtage verschwinden nie.',
    AppLanguage.fr:
        'Cette plante a été arrosée {0} jours de suite et ne l’a pas été depuis {1} jours. Une petite gorgée aujourd’hui suffit ; vos jours d’arrosage ne disparaissent jamais.',
  },
  'lcRuleHabitRiskEvidence': {
    AppLanguage.fa: 'رگه {0} روزه؛ {1} روز بدون ثبت',
    AppLanguage.en: '{0}-day streak; {1} days without a check-in',
    AppLanguage.ar: 'سلسلة {0} يوم؛ {1} يوم دون تسجيل',
    AppLanguage.es: 'Racha de {0} días; {1} días sin registro',
    AppLanguage.de: '{0}-Tage-Serie; {1} Tage ohne Eintrag',
    AppLanguage.fr: 'Série de {0} jours ; {1} jours sans enregistrement',
  },
  'lcRuleTomorrowTitle': {
    AppLanguage.fa: 'فردا {0} وظیفه داری',
    AppLanguage.en: 'Tomorrow you have {0} tasks',
    AppLanguage.ar: 'غدًا لديك {0} مهمة',
    AppLanguage.es: 'Mañana tienes {0} tareas',
    AppLanguage.de: 'Morgen hast du {0} Aufgaben',
    AppLanguage.fr: 'Demain, vous avez {0} tâches',
  },
  'lcRuleTomorrowBody': {
    AppLanguage.fa: 'نگاهی به وظایف فردا بینداز تا امروز برایشان آماده شوی.',
    AppLanguage.en:
        'Take a look at tomorrow’s tasks so you are ready for them today.',
    AppLanguage.ar: 'ألق نظرة على مهام الغد لتستعد لها اليوم.',
    AppLanguage.es: 'Mira las tareas de mañana para prepararte hoy.',
    AppLanguage.de:
        'Schau dir die Aufgaben von morgen an, damit du heute bereit bist.',
    AppLanguage.fr:
        'Regardez les tâches de demain pour vous y préparer aujourd’hui.',
  },
  'lcRuleTomorrowEvidence': {
    AppLanguage.fa: '{0} وظیفه با سررسید فردا',
    AppLanguage.en: '{0} tasks due tomorrow',
    AppLanguage.ar: '{0} مهمة تستحق غدًا',
    AppLanguage.es: '{0} tareas con vencimiento mañana',
    AppLanguage.de: '{0} Aufgaben fällig morgen',
    AppLanguage.fr: '{0} tâches dues demain',
  },
  'lcRuleTrendTitle': {
    AppLanguage.fa: 'نرخ تکمیل این هفته پایین‌تر از هفته قبل است',
    AppLanguage.en: 'This week’s completion rate is lower than last week',
    AppLanguage.ar: 'معدل إنجاز هذا الأسبوع أدنى من الأسبوع الماضي',
    AppLanguage.es:
        'La tasa de finalización de esta semana es menor que la pasada',
    AppLanguage.de:
        'Die Abschlussrate dieser Woche ist niedriger als letzte Woche',
    AppLanguage.fr:
        'Le taux d’achèvement de cette semaine est inférieur à celui de la semaine dernière',
  },
  'lcRuleTrendBody': {
    AppLanguage.fa:
        'این هفته کمتر از هفته قبل کامل کرده‌ای. اگر بار زیاد است، چند وظیفه را سبک‌تر یا به بعد موکول کن.',
    AppLanguage.en:
        'This week you completed less than last week. If the load is high, lighten a few tasks or postpone them.',
    AppLanguage.ar:
        'هذا الأسبوع أنجزت أقل من الأسبوع الماضي. إذا كان الحمل كبيرًا، خفف بعض المهام أو أجلها.',
    AppLanguage.es:
        'Esta semana completaste menos que la pasada. Si la carga es alta, aligera algunas tareas o posponlas.',
    AppLanguage.de:
        'Diese Woche hast du weniger abgeschlossen als letzte Woche. Wenn die Last hoch ist, erleichtere ein paar Aufgaben oder verschiebe sie.',
    AppLanguage.fr:
        'Cette semaine, vous avez terminé moins que la semaine dernière. Si la charge est lourde, allégez quelques tâches ou reportez-les.',
  },
  'lcRuleTrendEvidence': {
    AppLanguage.fa: 'این هفته {0}، هفته قبل {1}',
    AppLanguage.en: 'This week {0}, last week {1}',
    AppLanguage.ar: 'هذا الأسبوع {0}، الأسبوع الماضي {1}',
    AppLanguage.es: 'Esta semana {0}, la pasada {1}',
    AppLanguage.de: 'Diese Woche {0}, letzte Woche {1}',
    AppLanguage.fr: 'Cette semaine {0}, semaine dernière {1}',
  },
  'lcQuitSlipTitle': {
    AppLanguage.fa: 'لغزش بخشی از مسیر است، نه پایان آن',
    AppLanguage.en: 'A slip is part of the path, not its end',
    AppLanguage.ar: 'الزلة جزء من الطريق لا نهايته',
    AppLanguage.es: 'Un desliz es parte del camino, no su fin',
    AppLanguage.de: 'Ein Rückfall ist Teil des Weges, nicht sein Ende',
    AppLanguage.fr: 'Un écart fait partie du chemin, pas sa fin',
  },
  'lcQuitSlipBody': {
    AppLanguage.fa:
        'برای «{0}» لغزشی ثبت شده. ژورنال آن را کامل کن و یک قدم کوچک بردار — تایمر از نو شروع شده و رکوردت حفظ شده است.',
    AppLanguage.en:
        'A slip was logged for “{0}”. Complete its journal and take one small step — the timer restarted and your record is preserved.',
    AppLanguage.ar:
        'سُجلت زلة لـ«{0}». أكمل يومياتها واخط خطوة صغيرة — أعيد المؤقت وحُفظ سجلك.',
    AppLanguage.es:
        'Se registró un desliz en «{0}». Completa su diario y da un paso pequeño — el temporizador reinició y tu récord se conserva.',
    AppLanguage.de:
        'Für „{0}“ wurde ein Rückfall eingetragen. Vervollständige sein Journal und mache einen kleinen Schritt — der Timer startete neu und dein Rekord bleibt.',
    AppLanguage.fr:
        'Un écart a été enregistré pour « {0} ». Complétez son journal et faites un petit pas — le minuteur a redémarré et votre record est conservé.',
  },
  'lcQuitSlipEvidence': {
    AppLanguage.fa: 'لغزش {0} ساعت پیش',
    AppLanguage.en: 'Slip {0} hours ago',
    AppLanguage.ar: 'زلة قبل {0} ساعة',
    AppLanguage.es: 'Desliz hace {0} horas',
    AppLanguage.de: 'Rückfall vor {0} Stunden',
    AppLanguage.fr: 'Écart il y a {0} heures',
  },
  'lcQuitMilestoneTitle': {
    AppLanguage.fa: 'به مایل‌استون {0} رسیدی',
    AppLanguage.en: 'You reached the {0} milestone',
    AppLanguage.ar: 'وصلت إلى إنجاز {0}',
    AppLanguage.es: 'Llegaste al hito de {0}',
    AppLanguage.de: 'Du hast den Meilenstein {0} erreicht',
    AppLanguage.fr: 'Vous avez atteint le jalon {0}',
  },
  'lcQuitMilestoneBody': {
    AppLanguage.fa:
        '«{0}» به {1} پاکی رسید. این رکورد واقعی است — با همین ریتم ادامه بده.',
    AppLanguage.en:
        '“{0}” reached {1} clean. This record is real — keep this rhythm.',
    AppLanguage.ar:
        'وصل «{0}» إلى {1} نظافة. هذا سجل حقيقي — تابع بهذا الإيقاع.',
    AppLanguage.es:
        '«{0}» llegó a {1} limpio. Este récord es real — sigue con este ritmo.',
    AppLanguage.de:
        '„{0}“ erreichte {1} sauber. Dieser Rekord ist echt — behalte diesen Rhythmus.',
    AppLanguage.fr:
        '« {0} » a atteint {1} propre. Ce record est réel — gardez ce rythme.',
  },
  'lcQuitMilestoneEvidence': {
    AppLanguage.fa: 'رکورد فعلی {0}',
    AppLanguage.en: 'Current record {0}',
    AppLanguage.ar: 'السجل الحالي {0}',
    AppLanguage.es: 'Récord actual {0}',
    AppLanguage.de: 'Aktueller Rekord {0}',
    AppLanguage.fr: 'Record actuel {0}',
  },
  'lcQuitUrge3Title': {
    AppLanguage.fa: '۳ روز پیاپی وسوسه برای «{0}»',
    AppLanguage.en: '3 consecutive days of urges for “{0}”',
    AppLanguage.ar: '٣ أيام متتالية من الرغبة لـ«{0}»',
    AppLanguage.es: '3 días seguidos de impulsos en «{0}»',
    AppLanguage.de: '3 Tage in Folge Gelüste bei „{0}“',
    AppLanguage.fr: '3 jours consécutifs d’envies pour « {0} »',
  },
  'lcQuitUrge3BodyPath': {
    AppLanguage.fa:
        'وسوسه سه روز پشت سر هم آمده. به‌جای آن، ۱۰ دقیقه «{0}» را انجام بده؟',
    AppLanguage.en:
        'The urge came three days in a row. Instead, do 10 minutes of “{0}”?',
    AppLanguage.ar:
        'جاءت الرغبة ثلاثة أيام متتالية. بدلًا منها، افعل ١٠ دقائق من «{0}»؟',
    AppLanguage.es:
        'El impulso vino tres días seguidos. En su lugar, ¿haces 10 minutos de «{0}»?',
    AppLanguage.de:
        'Das Gelüst kam drei Tage in Folge. Stattdessen 10 Minuten „{0}“ machen?',
    AppLanguage.fr:
        'L’envie est venue trois jours de suite. À la place, faites 10 minutes de « {0} » ?',
  },
  'lcQuitUrge3BodyHabit': {
    AppLanguage.fa: 'وسوسه سه روز پشت سر هم آمده. به‌جاش «{0}» را انجام بده؟',
    AppLanguage.en: 'The urge came three days in a row. Do “{0}” instead?',
    AppLanguage.ar: 'جاءت الرغبة ثلاثة أيام متتالية. افعل «{0}» بدلًا منها؟',
    AppLanguage.es:
        'El impulso vino tres días seguidos. ¿Haces «{0}» en su lugar?',
    AppLanguage.de:
        'Das Gelüst kam drei Tage in Folge. Stattdessen „{0}“ machen?',
    AppLanguage.fr:
        'L’envie est venue trois jours de suite. Faites « {0} » à la place ?',
  },
  'lcQuitUrge3BodyNone': {
    AppLanguage.fa:
        'وسوسه سه روز پشت سر هم آمده. یک عادت جایگزین برای این ترک تعریف کن تا در لحظه وسوسه، به‌جاش آن را انجام بدهی.',
    AppLanguage.en:
        'The urge came three days in a row. Define a replacement habit for this quit so that in the urge moment, you do that instead.',
    AppLanguage.ar:
        'جاءت الرغبة ثلاثة أيام متتالية. عرّف عادة بديلة لهذا الترك لتفعلها بدلًا منها لحظة الرغبة.',
    AppLanguage.es:
        'El impulso vino tres días seguidos. Define un hábito sustituto para este abandono para hacerlo en el momento del impulso.',
    AppLanguage.de:
        'Das Gelüst kam drei Tage in Folge. Lege eine Ersatzgewohnheit für diesen Verzicht fest, damit du im Gelüst-Moment sie stattdessen machst.',
    AppLanguage.fr:
        'L’envie est venue trois jours de suite. Définissez une habitude de remplacement pour cet arrêt afin de la faire au moment de l’envie.',
  },
  'lcQuitUrge3Evidence': {
    AppLanguage.fa: 'وسوسه در ۳ روز پیاپی ثبت شده',
    AppLanguage.en: 'Urges logged on 3 consecutive days',
    AppLanguage.ar: 'سُجلت الرغبة في ٣ أيام متتالية',
    AppLanguage.es: 'Impulsos registrados en 3 días seguidos',
    AppLanguage.de: 'Gelüste an 3 Tagen in Folge eingetragen',
    AppLanguage.fr: 'Envies enregistrées 3 jours de suite',
  },
  'lcQuitUrgeWinTitle': {
    AppLanguage.fa: 'امروز {0} وسوسه را رد کردی',
    AppLanguage.en: 'Today you turned away {0} urges',
    AppLanguage.ar: 'اليوم رددت {0} رغبة',
    AppLanguage.es: 'Hoy rechazaste {0} impulsos',
    AppLanguage.de: 'Heute hast du {0} Gelüste abgewehrt',
    AppLanguage.fr: 'Aujourd’hui, vous avez repoussé {0} envies',
  },
  'lcQuitUrgeWinBody': {
    AppLanguage.fa:
        'مقاومت هم دیده می‌شود، نه فقط لغزش. اگر وسوسه دوباره آمد، یک تمرین تنفس ۲ دقیقه‌ای بگیر.',
    AppLanguage.en:
        'Resistance is seen too, not only slips. If the urge comes again, take a 2-minute breathing exercise.',
    AppLanguage.ar:
        'المقاومة تُرى أيضًا لا الزلات فقط. إذا عادت الرغبة، خذ تمرين تنفس لدقيقتين.',
    AppLanguage.es:
        'La resistencia también se ve, no solo los deslices. Si el impulso vuelve, haz un ejercicio de respiración de 2 minutos.',
    AppLanguage.de:
        'Widerstand wird auch gesehen, nicht nur Rückfälle. Wenn das Gelüst wiederkommt, mache eine 2-minütige Atemübung.',
    AppLanguage.fr:
        'La résistance se voit aussi, pas seulement les écarts. Si l’envie revient, faites un exercice de respiration de 2 minutes.',
  },
  'lcQuitUrgeWinEvidence': {
    AppLanguage.fa: '{0} وسوسه ثبت‌شده بدون لغزش امروز',
    AppLanguage.en: '{0} urges logged today without a slip',
    AppLanguage.ar: '{0} رغبة مسجلة اليوم دون زلة',
    AppLanguage.es: '{0} impulsos registrados hoy sin desliz',
    AppLanguage.de: '{0} Gelüste heute ohne Rückfall eingetragen',
    AppLanguage.fr: '{0} envies enregistrées aujourd’hui sans écart',
  },
  'lcQuitScreenTitle': {
    AppLanguage.fa: 'امروز از سقف سوشیال‌مدیا گذشتی',
    AppLanguage.en: 'Today you passed the social-media cap',
    AppLanguage.ar: 'اليوم تجاوزت سقف وسائل التواصل',
    AppLanguage.es: 'Hoy superaste el límite de redes sociales',
    AppLanguage.de: 'Heute hast du die Social-Media-Grenze überschritten',
    AppLanguage.fr:
        'Aujourd’hui, vous avez dépassé le plafond des réseaux sociaux',
  },
  'lcQuitScreenBody': {
    AppLanguage.fa:
        'ساعت ۲۳ به بعد گوشی را کنار بگذار و فردا با سقف تازه شروع کن. یک روز بد، رکورد را پاک نمی‌کند.',
    AppLanguage.en:
        'Put the phone aside after 23:00 and start tomorrow with a fresh cap. One bad day does not erase the record.',
    AppLanguage.ar:
        'ضع الهاتف جانبًا بعد ٢٣:٠٠ وابدأ غدًا بسقف جديد. يوم سيئ لا يمحو السجل.',
    AppLanguage.es:
        'Deja el teléfono después de las 23:00 y empieza mañana con un límite nuevo. Un mal día no borra el récord.',
    AppLanguage.de:
        'Lege das Telefon nach 23 Uhr beiseite und beginne morgen mit einer frischen Grenze. Ein schlechter Tag löscht den Rekord nicht.',
    AppLanguage.fr:
        'Posez le téléphone après 23 h et recommencez demain avec un plafond neuf. Un mauvais jour n’efface pas le record.',
  },
  'lcQuitScreenEvidence': {
    AppLanguage.fa: 'امروز {0} دقیقه، سقف {1} دقیقه',
    AppLanguage.en: 'Today {0} minutes, cap {1} minutes',
    AppLanguage.ar: 'اليوم {0} دقيقة، السقف {1} دقيقة',
    AppLanguage.es: 'Hoy {0} minutos, límite {1} minutos',
    AppLanguage.de: 'Heute {0} Minuten, Grenze {1} Minuten',
    AppLanguage.fr: 'Aujourd’hui {0} minutes, plafond {1} minutes',
  },
  'lcStreakShortDays': {
    AppLanguage.fa: '{0} روز',
    AppLanguage.en: '{0} days',
    AppLanguage.ar: '{0} يوم',
    AppLanguage.es: '{0} días',
    AppLanguage.de: '{0} Tage',
    AppLanguage.fr: '{0} jours',
  },
  'lcStreakShortHours': {
    AppLanguage.fa: '{0} ساعت',
    AppLanguage.en: '{0} hours',
    AppLanguage.ar: '{0} ساعة',
    AppLanguage.es: '{0} horas',
    AppLanguage.de: '{0} Stunden',
    AppLanguage.fr: '{0} heures',
  },
  'lcStreakShortMinutes': {
    AppLanguage.fa: '{0} دقیقه',
    AppLanguage.en: '{0} minutes',
    AppLanguage.ar: '{0} دقيقة',
    AppLanguage.es: '{0} minutos',
    AppLanguage.de: '{0} Minuten',
    AppLanguage.fr: '{0} minutes',
  },
  'lcSesTodayTasks': {
    AppLanguage.fa: 'وظایف امروز',
    AppLanguage.en: 'Today\'s tasks',
    AppLanguage.ar: 'مهام اليوم',
    AppLanguage.es: 'Tareas de hoy',
    AppLanguage.de: 'Aufgaben heute',
    AppLanguage.fr: 'Tâches du jour',
  },
  'lcSesTasksValue': {
    AppLanguage.fa: '{0} وظیفه ({1} انجام‌شده)',
    AppLanguage.en: '{0} tasks ({1} done)',
    AppLanguage.ar: '{0} مهمة ({1} منجزة)',
    AppLanguage.es: '{0} tareas ({1} hechas)',
    AppLanguage.de: '{0} Aufgaben ({1} erledigt)',
    AppLanguage.fr: '{0} tâches ({1} terminées)',
  },
  'lcSesCapacity': {
    AppLanguage.fa: 'ظرفیت امروز',
    AppLanguage.en: 'Today\'s capacity',
    AppLanguage.ar: 'سعة اليوم',
    AppLanguage.es: 'Capacidad de hoy',
    AppLanguage.de: 'Kapazität heute',
    AppLanguage.fr: 'Capacité du jour',
  },
  'lcSesCapacityValue': {
    AppLanguage.fa: '{0} بار در برابر {1} ظرفیت',
    AppLanguage.en: '{0} load against {1} capacity',
    AppLanguage.ar: '{0} حمل مقابل {1} سعة',
    AppLanguage.es: '{0} de carga frente a {1} de capacidad',
    AppLanguage.de: '{0} Last gegen {1} Kapazität',
    AppLanguage.fr: '{0} de charge contre {1} de capacité',
  },
  'lcSesTodayHabits': {
    AppLanguage.fa: 'عادت‌های امروز',
    AppLanguage.en: 'Today\'s habits',
    AppLanguage.ar: 'عادات اليوم',
    AppLanguage.es: 'Hábitos de hoy',
    AppLanguage.de: 'Gewohnheiten heute',
    AppLanguage.fr: 'Habitudes du jour',
  },
  'lcSesAllLogged': {
    AppLanguage.fa: 'همه ثبت شده‌اند',
    AppLanguage.en: 'All logged',
    AppLanguage.ar: 'الكل مسجل',
    AppLanguage.es: 'Todos registrados',
    AppLanguage.de: 'Alle eingetragen',
    AppLanguage.fr: 'Tout est enregistré',
  },
  'lcSesHabitsPending': {
    AppLanguage.fa: '{0} عادت هنوز ثبت نشده',
    AppLanguage.en: '{0} habits not yet logged',
    AppLanguage.ar: '{0} عادة لم تُسجل بعد',
    AppLanguage.es: '{0} hábitos aún sin registrar',
    AppLanguage.de: '{0} Gewohnheiten noch nicht eingetragen',
    AppLanguage.fr: '{0} habitudes non encore enregistrées',
  },
  'lcSesMorningNoteEmpty': {
    AppLanguage.fa:
        'برای امروز چیزی ثبت نشده است؛ اگر کاری داری، اول آن را در وظایف ثبت کن تا مربی بتواند برنامه‌ریزی کند.',
    AppLanguage.en:
        'Nothing is logged for today; if you have work, first log it in tasks so the coach can plan.',
    AppLanguage.ar:
        'لا شيء مسجل لليوم؛ إذا لديك عمل، سجله أولًا في المهام ليخطط المدرب.',
    AppLanguage.es:
        'No hay nada registrado para hoy; si tienes trabajo, regístralo primero en tareas para que el entrenador pueda planificar.',
    AppLanguage.de:
        'Für heute ist nichts eingetragen; wenn du Arbeit hast, trage sie zuerst in Aufgaben ein, damit der Coach planen kann.',
    AppLanguage.fr:
        'Rien n’est enregistré pour aujourd’hui ; si vous avez du travail, enregistrez-le d’abord dans les tâches pour que le coach puisse planifier.',
  },
  'lcSesMorningNoteOverload': {
    AppLanguage.fa:
        'امروز بار زیادی داری؛ سه وظیفه اول را مشخص کن و بقیه را به روزهای بعد منتقل کن.',
    AppLanguage.en:
        'You have a heavy load today; mark the first three tasks and move the rest to later days.',
    AppLanguage.ar:
        'حملك كبير اليوم؛ حدد أول ثلاث مهام وانقل الباقي إلى أيام لاحقة.',
    AppLanguage.es:
        'Hoy tienes mucha carga; marca las tres primeras tareas y mueve el resto a días posteriores.',
    AppLanguage.de:
        'Du hast heute eine schwere Last; markiere die ersten drei Aufgaben und verschiebe den Rest auf spätere Tage.',
    AppLanguage.fr:
        'Votre charge est lourde aujourd’hui ; marquez les trois premières tâches et déplacez le reste à des jours ultérieurs.',
  },
  'lcSesMorningNoteTop': {
    AppLanguage.fa:
        'با مهم‌ترین وظیفه امروز شروع کن؛ بقیه بعد از آن راحت‌تر انجام می‌شوند.',
    AppLanguage.en:
        'Start with today’s most important task; the rest become easier after it.',
    AppLanguage.ar: 'ابدأ بأهم مهمة اليوم؛ الباقي يصير أسهل بعدها.',
    AppLanguage.es:
        'Empieza con la tarea más importante de hoy; el resto se hace más fácil después.',
    AppLanguage.de:
        'Beginne mit der wichtigsten Aufgabe heute; der Rest wird danach leichter.',
    AppLanguage.fr:
        'Commencez par la tâche la plus importante du jour ; le reste devient plus facile ensuite.',
  },
  'lcSesMorningNoteHabits': {
    AppLanguage.fa: 'وظیفه بازی برای امروز نیست؛ روز را با عادت‌ها شروع کن.',
    AppLanguage.en: 'No open task for today; start the day with habits.',
    AppLanguage.ar: 'لا مهمة مفتوحة لليوم؛ ابدأ اليوم بالعادات.',
    AppLanguage.es:
        'No hay tarea abierta para hoy; empieza el día con los hábitos.',
    AppLanguage.de:
        'Keine offene Aufgabe für heute; beginne den Tag mit Gewohnheiten.',
    AppLanguage.fr:
        'Aucune tâche ouverte aujourd’hui ; commencez la journée par les habitudes.',
  },
  'lcSesMorningTitle': {
    AppLanguage.fa: 'جلسه صبح — برنامه امروز',
    AppLanguage.en: 'Morning session — today’s plan',
    AppLanguage.ar: 'جلسة الصباح — خطة اليوم',
    AppLanguage.es: 'Sesión de mañana — plan de hoy',
    AppLanguage.de: 'Morgensitzung — Plan für heute',
    AppLanguage.fr: 'Séance du matin — plan du jour',
  },
  'lcSesProgressNoon': {
    AppLanguage.fa: 'پیشرفت تا ظهر',
    AppLanguage.en: 'Progress by midday',
    AppLanguage.ar: 'التقدم حتى الظهر',
    AppLanguage.es: 'Progreso hasta el mediodía',
    AppLanguage.de: 'Fortschritt bis Mittag',
    AppLanguage.fr: 'Progression jusqu’à midi',
  },
  'lcSesNoTaskToday': {
    AppLanguage.fa: 'وظیفه‌ای برای امروز ثبت نشده است',
    AppLanguage.en: 'No task logged for today',
    AppLanguage.ar: 'لا مهمة مسجلة لليوم',
    AppLanguage.es: 'Ninguna tarea registrada para hoy',
    AppLanguage.de: 'Keine Aufgabe für heute eingetragen',
    AppLanguage.fr: 'Aucune tâche enregistrée aujourd’hui',
  },
  'lcSesTasksDoneValue': {
    AppLanguage.fa: '{0} از {1} وظیفه انجام شده',
    AppLanguage.en: '{0} of {1} tasks done',
    AppLanguage.ar: '{0} من {1} مهمة منجزة',
    AppLanguage.es: '{0} de {1} tareas hechas',
    AppLanguage.de: '{0} von {1} Aufgaben erledigt',
    AppLanguage.fr: '{0} tâches sur {1} terminées',
  },
  'lcSesRemaining': {
    AppLanguage.fa: 'باقی‌مانده امروز',
    AppLanguage.en: 'Remaining today',
    AppLanguage.ar: 'المتبقي اليوم',
    AppLanguage.es: 'Restante hoy',
    AppLanguage.de: 'Übrig heute',
    AppLanguage.fr: 'Restant aujourd’hui',
  },
  'lcSesNothingLeft': {
    AppLanguage.fa: 'چیزی باقی نمانده است',
    AppLanguage.en: 'Nothing remains',
    AppLanguage.ar: 'لم يتبق شيء',
    AppLanguage.es: 'No queda nada',
    AppLanguage.de: 'Nichts übrig',
    AppLanguage.fr: 'Rien ne reste',
  },
  'lcSesTasksValueOnly': {
    AppLanguage.fa: '{0} وظیفه',
    AppLanguage.en: '{0} tasks',
    AppLanguage.ar: '{0} مهمة',
    AppLanguage.es: '{0} tareas',
    AppLanguage.de: '{0} Aufgaben',
    AppLanguage.fr: '{0} tâches',
  },
  'lcSesHabitsLoggedToday': {
    AppLanguage.fa: 'عادت‌های ثبت‌شده امروز',
    AppLanguage.en: 'Habits logged today',
    AppLanguage.ar: 'العادات المسجلة اليوم',
    AppLanguage.es: 'Hábitos registrados hoy',
    AppLanguage.de: 'Heute eingetragene Gewohnheiten',
    AppLanguage.fr: 'Habitudes enregistrées aujourd’hui',
  },
  'lcSesNoHabitLogged': {
    AppLanguage.fa: 'عادتی ثبت نشده است',
    AppLanguage.en: 'No habit logged',
    AppLanguage.ar: 'لا عادة مسجلة',
    AppLanguage.es: 'Ningún hábito registrado',
    AppLanguage.de: 'Keine Gewohnheit eingetragen',
    AppLanguage.fr: 'Aucune habitude enregistrée',
  },
  'lcSesMiddayNoteNone': {
    AppLanguage.fa:
        'برای امروز وظیفه‌ای ثبت نشده است؛ اگر کاری در ذهنت هست، حالا ثبتش کن.',
    AppLanguage.en:
        'No task is logged for today; if something is on your mind, log it now.',
    AppLanguage.ar: 'لا مهمة مسجلة لليوم؛ إذا في ذهنك شيء، سجله الآن.',
    AppLanguage.es:
        'No hay tarea registrada para hoy; si tienes algo en mente, regístralo ahora.',
    AppLanguage.de:
        'Für heute ist keine Aufgabe eingetragen; wenn dir etwas im Kopf ist, trage es jetzt ein.',
    AppLanguage.fr:
        'Aucune tâche enregistrée aujourd’hui ; si quelque chose vous occupe, enregistrez-le maintenant.',
  },
  'lcSesMiddayNoteAllDone': {
    AppLanguage.fa:
        'همه وظایف امروز تا ظهر انجام شده‌اند؛ بقیه روز را با عادت‌ها یا استراحت بگذران.',
    AppLanguage.en:
        'All of today’s tasks were done by midday; spend the rest of the day with habits or rest.',
    AppLanguage.ar:
        'أُنجزت كل مهام اليوم حتى الظهر؛ اقض بقية اليوم بالعادات أو الراحة.',
    AppLanguage.es:
        'Todas las tareas de hoy se hicieron antes del mediodía; pasa el resto del día con hábitos o descanso.',
    AppLanguage.de:
        'Alle Aufgaben heute waren bis Mittag erledigt; verbringe den Rest des Tages mit Gewohnheiten oder Ruhe.',
    AppLanguage.fr:
        'Toutes les tâches du jour étaient terminées avant midi ; passez le reste de la journée avec les habitudes ou le repos.',
  },
  'lcSesMiddayNoteLessHalf': {
    AppLanguage.fa:
        'کمتر از نصف وظایف امروز انجام شده است؛ یک وظیفه کوچک را همین حالا انجام بده تا جریان برگردد.',
    AppLanguage.en:
        'Less than half of today’s tasks are done; do one small task right now to bring the flow back.',
    AppLanguage.ar:
        'أُنجز أقل من نصف مهام اليوم؛ افعل مهمة صغيرة الآن ليعود التدفق.',
    AppLanguage.es:
        'Menos de la mitad de las tareas de hoy están hechas; haz una tarea pequeña ahora para que vuelva el flujo.',
    AppLanguage.de:
        'Weniger als die Hälfte der heutigen Aufgaben ist erledigt; mache jetzt eine kleine Aufgabe, damit der Fluss zurückkommt.',
    AppLanguage.fr:
        'Moins de la moitié des tâches du jour sont terminées ; faites une petite tâche maintenant pour relancer le flux.',
  },
  'lcSesMiddayNoteMost': {
    AppLanguage.fa:
        'بیشتر از نصف راه را رفته‌ای؛ باقی‌مانده را یکی‌یکی جلو ببر.',
    AppLanguage.en:
        'You have gone more than half the way; move the remaining ones forward one by one.',
    AppLanguage.ar: 'قطعت أكثر من نصف الطريق؛ قدم الباقي واحدًا واحدًا.',
    AppLanguage.es:
        'Ya recorriste más de la mitad del camino; avanza las restantes una a una.',
    AppLanguage.de:
        'Du hast mehr als den halben Weg geschafft; bringe die übrigen eine nach der anderen voran.',
    AppLanguage.fr:
        'Vous avez fait plus de la moitié du chemin ; avancez les restantes une à une.',
  },
  'lcSesMiddayTitle': {
    AppLanguage.fa: 'جلسه ظهر — بررسی میانه روز',
    AppLanguage.en: 'Midday session — midday check',
    AppLanguage.ar: 'جلسة الظهر — فحص منتصف اليوم',
    AppLanguage.es: 'Sesión de mediodía — revisión del mediodía',
    AppLanguage.de: 'Mittagssitzung — Prüfung zur Tagesmitte',
    AppLanguage.fr: 'Séance de midi — point de mi-journée',
  },
  'lcSesDoneVsPlan': {
    AppLanguage.fa: 'انجام‌شده در برابر برنامه',
    AppLanguage.en: 'Done against plan',
    AppLanguage.ar: 'المنجز مقابل الخطة',
    AppLanguage.es: 'Hecho frente al plan',
    AppLanguage.de: 'Erledigt gegen Plan',
    AppLanguage.fr: 'Fait par rapport au plan',
  },
  'lcSesNoTaskWas': {
    AppLanguage.fa: 'وظیفه‌ای برای امروز ثبت نشده بود',
    AppLanguage.en: 'No task had been logged for today',
    AppLanguage.ar: 'لم تكن مهمة مسجلة لليوم',
    AppLanguage.es: 'No se había registrado tarea para hoy',
    AppLanguage.de: 'Für heute war keine Aufgabe eingetragen',
    AppLanguage.fr: 'Aucune tâche n’avait été enregistrée aujourd’hui',
  },
  'lcSesOverdue': {
    AppLanguage.fa: 'عقب‌افتاده',
    AppLanguage.en: 'Overdue',
    AppLanguage.ar: 'المتأخر',
    AppLanguage.es: 'Vencidas',
    AppLanguage.de: 'Überfällig',
    AppLanguage.fr: 'En retard',
  },
  'lcSesNoOverdue': {
    AppLanguage.fa: 'وظیفه عقب‌افتاده‌ای نیست',
    AppLanguage.en: 'No overdue task',
    AppLanguage.ar: 'لا مهمة متأخرة',
    AppLanguage.es: 'Ninguna tarea vencida',
    AppLanguage.de: 'Keine überfällige Aufgabe',
    AppLanguage.fr: 'Aucune tâche en retard',
  },
  'lcSesOverdueValue': {
    AppLanguage.fa: '{0} وظیفه عقب‌افتاده',
    AppLanguage.en: '{0} overdue tasks',
    AppLanguage.ar: '{0} مهمة متأخرة',
    AppLanguage.es: '{0} tareas vencidas',
    AppLanguage.de: '{0} überfällige Aufgaben',
    AppLanguage.fr: '{0} tâches en retard',
  },
  'lcSesHabitsValue': {
    AppLanguage.fa: '{0} از {1} ثبت شد؛ {2} رگه فعال',
    AppLanguage.en: '{0} of {1} logged; {2} active streaks',
    AppLanguage.ar: 'سُجل {0} من {1}؛ {2} سلسلة نشطة',
    AppLanguage.es: '{0} de {1} registrados; {2} rachas activas',
    AppLanguage.de: '{0} von {1} eingetragen; {2} aktive Serien',
    AppLanguage.fr: '{0} sur {1} enregistrées ; {2} séries actives',
  },
  'lcSesEveningNotePerfect': {
    AppLanguage.fa: 'امروز همه وظایف انجام شد و چیزی عقب نیفتاد؛ یک روز کامل.',
    AppLanguage.en:
        'Today all tasks were done and nothing fell behind; a complete day.',
    AppLanguage.ar: 'اليوم أُنجزت كل المهام ولم يتأخر شيء؛ يوم كامل.',
    AppLanguage.es:
        'Hoy se hicieron todas las tareas y nada quedó atrás; un día completo.',
    AppLanguage.de:
        'Heute wurden alle Aufgaben erledigt und nichts blieb zurück; ein kompletter Tag.',
    AppLanguage.fr:
        'Aujourd’hui, toutes les tâches ont été terminées et rien n’est resté en arrière ; une journée complète.',
  },
  'lcSesEveningNoteOverdue': {
    AppLanguage.fa:
        '{0} وظیفه عقب‌افتاده است؛ فردا صبح اول سراغ آن‌ها برو، نه سراغ کار جدید.',
    AppLanguage.en:
        '{0} tasks are overdue; tomorrow morning go to them first, not to new work.',
    AppLanguage.ar:
        '{0} مهمة متأخرة؛ غدًا صباحًا اذهب إليها أولًا لا إلى عمل جديد.',
    AppLanguage.es:
        '{0} tareas están vencidas; mañana por la mañana ve primero a ellas, no a trabajo nuevo.',
    AppLanguage.de:
        '{0} Aufgaben sind überfällig; gehe morgen früh zuerst zu ihnen, nicht zu neuer Arbeit.',
    AppLanguage.fr:
        '{0} tâches sont en retard ; demain matin, allez d’abord à elles, pas à du nouveau travail.',
  },
  'lcSesEveningNoteNone': {
    AppLanguage.fa:
        'امروز وظیفه‌ای ثبت نشده بود؛ فردا را از شب قبل برنامه‌ریزی کن.',
    AppLanguage.en:
        'No task was logged today; plan tomorrow from the night before.',
    AppLanguage.ar: 'لم تُسجل مهمة اليوم؛ خطط للغد من الليلة السابقة.',
    AppLanguage.es:
        'Hoy no se registró ninguna tarea; planifica mañana desde la noche anterior.',
    AppLanguage.de:
        'Heute war keine Aufgabe eingetragen; plane morgen schon am Abend davor.',
    AppLanguage.fr:
        'Aucune tâche enregistrée aujourd’hui ; planifiez demain dès la veille au soir.',
  },
  'lcSesEveningNoteLeft': {
    AppLanguage.fa:
        '{0} وظیفه از امروز ماند؛ تصمیم بگیر کدام به فردا منتقل شود و کدام حذف شود.',
    AppLanguage.en:
        '{0} tasks remain from today; decide which moves to tomorrow and which is deleted.',
    AppLanguage.ar: 'بقيت {0} مهمة من اليوم؛ قرر أيها ينتقل للغد وأيها يُحذف.',
    AppLanguage.es:
        'Quedan {0} tareas de hoy; decide cuál pasa a mañana y cuál se elimina.',
    AppLanguage.de:
        '{0} Aufgaben bleiben von heute; entscheide, welche auf morgen verschoben und welche gelöscht wird.',
    AppLanguage.fr:
        'Il reste {0} tâches d’aujourd’hui ; décidez laquelle passe à demain et laquelle est supprimée.',
  },
  'lcSesEveningTitle': {
    AppLanguage.fa: 'جلسه عصر — مرور روز',
    AppLanguage.en: 'Evening session — day review',
    AppLanguage.ar: 'جلسة المساء — مراجعة اليوم',
    AppLanguage.es: 'Sesión de tarde — revisión del día',
    AppLanguage.de: 'Abendsitzung — Tagesrückblick',
    AppLanguage.fr: 'Séance du soir — bilan du jour',
  },
  'lcSpecTimeTitle': {
    AppLanguage.fa: 'مربی زمان',
    AppLanguage.en: 'Time coach',
    AppLanguage.ar: 'مدرب الوقت',
    AppLanguage.es: 'Entrenador de tiempo',
    AppLanguage.de: 'Zeit-Coach',
    AppLanguage.fr: 'Coach du temps',
  },
  'lcSpecTimeDesc': {
    AppLanguage.fa: 'مدیریت بار روزانه و سررسیدها',
    AppLanguage.en: 'Managing daily load and due dates',
    AppLanguage.ar: 'إدارة الحمل اليومي والمواعيد',
    AppLanguage.es: 'Gestión de la carga diaria y vencimientos',
    AppLanguage.de: 'Tägliche Last und Fälligkeiten verwalten',
    AppLanguage.fr: 'Gestion de la charge quotidienne et des échéances',
  },
  'lcSpecLearningTitle': {
    AppLanguage.fa: 'مربی یادگیری',
    AppLanguage.en: 'Learning coach',
    AppLanguage.ar: 'مدرب التعلم',
    AppLanguage.es: 'Entrenador de aprendizaje',
    AppLanguage.de: 'Lern-Coach',
    AppLanguage.fr: 'Coach d\'apprentissage',
  },
  'lcSpecLearningDesc': {
    AppLanguage.fa: 'پیگیری مسیرها و مرورها',
    AppLanguage.en: 'Following paths and reviews',
    AppLanguage.ar: 'متابعة المسارات والمراجعات',
    AppLanguage.es: 'Seguimiento de rutas y repasos',
    AppLanguage.de: 'Pfade und Wiederholungen verfolgen',
    AppLanguage.fr: 'Suivi des parcours et des révisions',
  },
  'lcSpecFitnessTitle': {
    AppLanguage.fa: 'مربی تناسب',
    AppLanguage.en: 'Fitness coach',
    AppLanguage.ar: 'مدرب اللياقة',
    AppLanguage.es: 'Entrenador de forma física',
    AppLanguage.de: 'Fitness-Coach',
    AppLanguage.fr: 'Coach de forme',
  },
  'lcSpecFitnessDesc': {
    AppLanguage.fa: 'عادت‌های ورزشی و تحرک',
    AppLanguage.en: 'Exercise and movement habits',
    AppLanguage.ar: 'عادات الرياضة والحركة',
    AppLanguage.es: 'Hábitos de ejercicio y movimiento',
    AppLanguage.de: 'Sport- und Bewegungsgewohnheiten',
    AppLanguage.fr: 'Habitudes d\'exercice et de mouvement',
  },
  'lcSpecCalmTitle': {
    AppLanguage.fa: 'مربی آرامش',
    AppLanguage.en: 'Calm coach',
    AppLanguage.ar: 'مدرب الهدوء',
    AppLanguage.es: 'Entrenador de calma',
    AppLanguage.de: 'Ruhe-Coach',
    AppLanguage.fr: 'Coach du calme',
  },
  'lcSpecCalmDesc': {
    AppLanguage.fa: 'توقف و تجدید قوا زیر فشار',
    AppLanguage.en: 'Pausing and recovering under pressure',
    AppLanguage.ar: 'التوقف واستعادة القوة تحت الضغط',
    AppLanguage.es: 'Pausa y recuperación bajo presión',
    AppLanguage.de: 'Pausieren und Erholen unter Druck',
    AppLanguage.fr: 'Pause et récupération sous pression',
  },
  'lcSpecBusinessTitle': {
    AppLanguage.fa: 'مربی کسب‌وکار',
    AppLanguage.en: 'Business coach',
    AppLanguage.ar: 'مدرب الأعمال',
    AppLanguage.es: 'Entrenador de negocios',
    AppLanguage.de: 'Business-Coach',
    AppLanguage.fr: 'Coach des affaires',
  },
  'lcSpecBusinessDesc': {
    AppLanguage.fa: 'پیگیری پروژه‌ها و کارهای مانده',
    AppLanguage.en: 'Following projects and remaining work',
    AppLanguage.ar: 'متابعة المشاريع والأعمال المتبقية',
    AppLanguage.es: 'Seguimiento de proyectos y trabajo restante',
    AppLanguage.de: 'Projekte und übrige Arbeit verfolgen',
    AppLanguage.fr: 'Suivi des projets et du travail restant',
  },
  'lcSpecTechnicalTitle': {
    AppLanguage.fa: 'مربی فنی',
    AppLanguage.en: 'Technical coach',
    AppLanguage.ar: 'المدرب التقني',
    AppLanguage.es: 'Entrenador técnico',
    AppLanguage.de: 'Technischer Coach',
    AppLanguage.fr: 'Coach technique',
  },
  'lcSpecTechnicalDesc': {
    AppLanguage.fa: 'پیشرفت مسیرهای فنی',
    AppLanguage.en: 'Progress of technical paths',
    AppLanguage.ar: 'تقدم المسارات التقنية',
    AppLanguage.es: 'Progreso de rutas técnicas',
    AppLanguage.de: 'Fortschritt technischer Pfade',
    AppLanguage.fr: 'Progression des parcours techniques',
  },
  'lcSpecLanguageTitle': {
    AppLanguage.fa: 'مربی زبان',
    AppLanguage.en: 'Language coach',
    AppLanguage.ar: 'مدرب اللغة',
    AppLanguage.es: 'Entrenador de idiomas',
    AppLanguage.de: 'Sprach-Coach',
    AppLanguage.fr: 'Coach de langue',
  },
  'lcSpecLanguageDesc': {
    AppLanguage.fa: 'پیگیری مطالعه زبان',
    AppLanguage.en: 'Following language study',
    AppLanguage.ar: 'متابعة دراسة اللغة',
    AppLanguage.es: 'Seguimiento del estudio de idiomas',
    AppLanguage.de: 'Sprachlernen verfolgen',
    AppLanguage.fr: 'Suivi de l\'étude des langues',
  },
  'lcSpecMusicTitle': {
    AppLanguage.fa: 'مربی موسیقی',
    AppLanguage.en: 'Music coach',
    AppLanguage.ar: 'مدرب الموسيقى',
    AppLanguage.es: 'Entrenador de música',
    AppLanguage.de: 'Musik-Coach',
    AppLanguage.fr: 'Coach de musique',
  },
  'lcSpecMusicDesc': {
    AppLanguage.fa: 'تمرین منظم ساز و موسیقی',
    AppLanguage.en: 'Regular instrument and music practice',
    AppLanguage.ar: 'تمرين منتظم على الآلة والموسيقى',
    AppLanguage.es: 'Práctica regular de instrumento y música',
    AppLanguage.de: 'Regelmäßiges Instrument- und Musiküben',
    AppLanguage.fr: 'Pratique régulière d\'instrument et de musique',
  },
  'lcSpecUndatedTitle': {
    AppLanguage.fa: '{0} وظیفه بدون تاریخ سررسید داری',
    AppLanguage.en: 'You have {0} tasks without a due date',
    AppLanguage.ar: 'لديك {0} مهمة بلا تاريخ استحقاق',
    AppLanguage.es: 'Tienes {0} tareas sin fecha de vencimiento',
    AppLanguage.de: 'Du hast {0} Aufgaben ohne Fälligkeitsdatum',
    AppLanguage.fr: 'Vous avez {0} tâches sans échéance',
  },
  'lcSpecUndatedBody': {
    AppLanguage.fa:
        'وظیفه‌های بدون سررسید در لیست گم می‌شوند. به هر کدام یک تاریخ بده تا مربی بتواند برایشان برنامه بریزد.',
    AppLanguage.en:
        'Tasks without a due date get lost in the list. Give each one a date so the coach can plan for them.',
    AppLanguage.ar:
        'المهام بلا استحقاق تضيع في القائمة. أعط كل واحدة تاريخًا ليخطط المدرب لها.',
    AppLanguage.es:
        'Las tareas sin vencimiento se pierden en la lista. Dales una fecha para que el entrenador pueda planificarlas.',
    AppLanguage.de:
        'Aufgaben ohne Fälligkeit gehen in der Liste verloren. Gib jeder ein Datum, damit der Coach für sie planen kann.',
    AppLanguage.fr:
        'Les tâches sans échéance se perdent dans la liste. Donnez-leur une date pour que le coach puisse les planifier.',
  },
  'lcSpecUndatedEvidence': {
    AppLanguage.fa: '{0} وظیفه باز بدون سررسید؛ قدیمی‌ترین از {1} روز پیش',
    AppLanguage.en:
        '{0} open tasks without a due date; oldest from {1} days ago',
    AppLanguage.ar: '{0} مهمة مفتوحة بلا استحقاق؛ الأقدم قبل {1} يوم',
    AppLanguage.es:
        '{0} tareas abiertas sin vencimiento; la más antigua de hace {1} días',
    AppLanguage.de:
        '{0} offene Aufgaben ohne Fälligkeit; älteste von vor {1} Tagen',
    AppLanguage.fr:
        '{0} tâches ouvertes sans échéance ; la plus ancienne d’il y a {1} jours',
  },
  'lcSpecLoadTitle': {
    AppLanguage.fa: 'بار امروز نزدیک ظرفیت است',
    AppLanguage.en: 'Today’s load is near capacity',
    AppLanguage.ar: 'حمل اليوم قريب من السعة',
    AppLanguage.es: 'La carga de hoy está cerca de la capacidad',
    AppLanguage.de: 'Die heutige Last ist nahe der Kapazität',
    AppLanguage.fr: 'La charge du jour est proche de la capacité',
  },
  'lcSpecLoadBody': {
    AppLanguage.fa:
        'زمان تخمینی وظایف امروز به ۸۰٪ ظرفیت روزانه رسیده. اگر کاری اضافه شد، اول یکی را جابه‌جا کن.',
    AppLanguage.en:
        'The estimated time of today’s tasks reached 80% of daily capacity. If work is added, move one first.',
    AppLanguage.ar:
        'وصل الوقت المقدر لمهام اليوم إلى ٨٠٪ من السعة اليومية. إذا أُضيف عمل، انقل واحدًا أولًا.',
    AppLanguage.es:
        'El tiempo estimado de las tareas de hoy llegó al 80% de la capacidad diaria. Si se añade trabajo, mueve primero una.',
    AppLanguage.de:
        'Die geschätzte Zeit der heutigen Aufgaben erreichte 80 % der Tageskapazität. Wenn Arbeit hinzukommt, verschiebe zuerst eine.',
    AppLanguage.fr:
        'Le temps estimé des tâches du jour a atteint 80 % de la capacité quotidienne. Si du travail s’ajoute, déplacez-en d’abord une.',
  },
  'lcSpecPathStalledTitle': {
    AppLanguage.fa: 'مسیر «{0}» چند روز است متوقف مانده',
    AppLanguage.en: 'The path “{0}” has been stalled for several days',
    AppLanguage.ar: 'المسار «{0}» متوقف منذ أيام',
    AppLanguage.es: 'La ruta «{0}» lleva varios días detenida',
    AppLanguage.de: 'Der Pfad „{0}“ steht seit mehreren Tagen',
    AppLanguage.fr: 'Le parcours « {0} » est arrêté depuis plusieurs jours',
  },
  'lcSpecLearningStalledBody': {
    AppLanguage.fa:
        'یک جلسه کوتاه امروز (حتی ۱۰ دقیقه) مسیر را دوباره به حرکت می‌اندازد.',
    AppLanguage.en:
        'A short session today (even 10 minutes) gets the path moving again.',
    AppLanguage.ar: 'جلسة قصيرة اليوم (حتى ١٠ دقائق) تحرك المسار مجددًا.',
    AppLanguage.es:
        'Una sesión corta hoy (incluso 10 minutos) vuelve a mover la ruta.',
    AppLanguage.de:
        'Eine kurze Sitzung heute (sogar 10 Minuten) bringt den Pfad wieder in Bewegung.',
    AppLanguage.fr:
        'Une courte séance aujourd’hui (même 10 minutes) relance le parcours.',
  },
  'lcSpecNoActivityPathSteps': {
    AppLanguage.fa: 'هنوز هیچ فعالیتی در این مسیر ثبت نشده؛ {0} مرحله مانده',
    AppLanguage.en: 'No activity logged in this path yet; {0} steps remain',
    AppLanguage.ar: 'لا نشاط مسجل في هذا المسار بعد؛ بقيت {0} خطوة',
    AppLanguage.es: 'Aún no hay actividad en esta ruta; quedan {0} pasos',
    AppLanguage.de: 'Noch keine Aktivität in diesem Pfad; {0} Schritte bleiben',
    AppLanguage.fr: 'Aucune activité dans ce parcours ; il reste {0} étapes',
  },
  'lcSpecNoActivitySteps': {
    AppLanguage.fa: 'هنوز هیچ فعالیتی ثبت نشده؛ {0} مرحله مانده',
    AppLanguage.en: 'No activity logged yet; {0} steps remain',
    AppLanguage.ar: 'لا نشاط مسجل بعد؛ بقيت {0} خطوة',
    AppLanguage.es: 'Aún no hay actividad registrada; quedan {0} pasos',
    AppLanguage.de: 'Noch keine Aktivität eingetragen; {0} Schritte bleiben',
    AppLanguage.fr: 'Aucune activité enregistrée ; il reste {0} étapes',
  },
  'lcSpecQuietSteps': {
    AppLanguage.fa: '{0} روز است فعالیتی ثبت نشده؛ {1} مرحله مانده',
    AppLanguage.en: 'No activity logged for {0} days; {1} steps remain',
    AppLanguage.ar: 'لا نشاط مسجل منذ {0} يوم؛ بقيت {1} خطوة',
    AppLanguage.es:
        'Sin actividad registrada desde hace {0} días; quedan {1} pasos',
    AppLanguage.de: 'Seit {0} Tagen keine Aktivität; {1} Schritte bleiben',
    AppLanguage.fr: 'Aucune activité depuis {0} jours ; il reste {1} étapes',
  },
  'lcSpecReviewsTitle': {
    AppLanguage.fa: '{0} مرور عقب‌افتاده داری',
    AppLanguage.en: 'You have {0} overdue reviews',
    AppLanguage.ar: 'لديك {0} مراجعة متأخرة',
    AppLanguage.es: 'Tienes {0} repasos vencidos',
    AppLanguage.de: 'Du hast {0} überfällige Wiederholungen',
    AppLanguage.fr: 'Vous avez {0} révisions en retard',
  },
  'lcSpecReviewsBody': {
    AppLanguage.fa:
        'مرورهای عقب‌افتاده را یکی‌یکی رد کن؛ هر مرور چند دقیقه بیشتر طول نمی‌کشد.',
    AppLanguage.en:
        'Clear the overdue reviews one by one; each review takes only a few minutes.',
    AppLanguage.ar:
        'اجتز المراجعات المتأخرة واحدة واحدة؛ كل مراجعة تأخذ دقائق فقط.',
    AppLanguage.es:
        'Despacha los repasos vencidos uno a uno; cada repaso lleva solo unos minutos.',
    AppLanguage.de:
        'Arbeite die überfälligen Wiederholungen eine nach der anderen ab; jede dauert nur wenige Minuten.',
    AppLanguage.fr:
        'Écouler les révisions en retard une à une ; chacune ne prend que quelques minutes.',
  },
  'lcSpecReviewsEvidence': {
    AppLanguage.fa: '{0} مرحله آماده مرور است',
    AppLanguage.en: '{0} steps are ready for review',
    AppLanguage.ar: '{0} خطوة جاهزة للمراجعة',
    AppLanguage.es: '{0} pasos están listos para repasar',
    AppLanguage.de: '{0} Schritte sind bereit zur Wiederholung',
    AppLanguage.fr: '{0} étapes sont prêtes à réviser',
  },
  'lcSpecHabitWeekTitle': {
    AppLanguage.fa: 'عادت «{0}» یک هفته است ثبت نشده',
    AppLanguage.en: 'The habit “{0}” has not been logged for a week',
    AppLanguage.ar: 'العادة «{0}» لم تُسجل منذ أسبوع',
    AppLanguage.es: 'El hábito «{0}» no se registra desde hace una semana',
    AppLanguage.de:
        'Die Gewohnheit „{0}“ wurde seit einer Woche nicht eingetragen',
    AppLanguage.fr:
        'L’habitude « {0} » n’a pas été enregistrée depuis une semaine',
  },
  'lcSpecFitnessBody': {
    AppLanguage.fa:
        'یک جلسه سبک امروز کافی است؛ لازم نیست از همان جایی که مانده بودی ادامه بدهی.',
    AppLanguage.en:
        'A light session today is enough; you do not need to continue from where you stopped.',
    AppLanguage.ar: 'جلسة خفيفة اليوم تكفي؛ لا حاجة للمتابعة من حيث توقفت.',
    AppLanguage.es:
        'Una sesión ligera hoy basta; no necesitas seguir desde donde paraste.',
    AppLanguage.de:
        'Eine leichte Sitzung heute genügt; du musst nicht dort weitermachen, wo du aufgehört hast.',
    AppLanguage.fr:
        'Une séance légère aujourd’hui suffit ; inutile de reprendre où vous vous étiez arrêté.',
  },
  'lcSpecWeekGapEvidence': {
    AppLanguage.fa: '۷ روز بدون ثبت؛ رگه فعلی {0} روز',
    AppLanguage.en: '7 days without a check-in; current streak {0} days',
    AppLanguage.ar: '٧ أيام دون تسجيل؛ السلسلة الحالية {0} يوم',
    AppLanguage.es: '7 días sin registro; racha actual {0} días',
    AppLanguage.de: '7 Tage ohne Eintrag; aktuelle Serie {0} Tage',
    AppLanguage.fr: '7 jours sans enregistrement ; série actuelle {0} jours',
  },
  'lcSpecCalmOverloadTitle': {
    AppLanguage.fa: 'چند روز است زیر فشار عقب‌افتادگی هستی',
    AppLanguage.en: 'You have been under overdue pressure for several days',
    AppLanguage.ar: 'أنت تحت ضغط التأخر منذ أيام',
    AppLanguage.es: 'Llevas varios días bajo presión de vencidos',
    AppLanguage.de: 'Du stehst seit mehreren Tagen unter Überfälligkeitsdruck',
    AppLanguage.fr:
        'Vous êtes sous pression des retards depuis plusieurs jours',
  },
  'lcSpecCalmOverloadBody': {
    AppLanguage.fa:
        'قبل از اضافه کردن کار جدید، یک توقف کوتاه بگیر؛ حتی چند دقیقه تنفس عمیق یا قدم زدن.',
    AppLanguage.en:
        'Before adding new work, take a short pause; even a few minutes of deep breathing or walking.',
    AppLanguage.ar:
        'قبل إضافة عمل جديد، خذ توقفًا قصيرًا؛ حتى دقائق من التنفس العميق أو المشي.',
    AppLanguage.es:
        'Antes de añadir trabajo nuevo, haz una pausa corta; incluso unos minutos de respiración profunda o caminar.',
    AppLanguage.de:
        'Bevor du neue Arbeit hinzufügst, mache eine kurze Pause; sogar wenige Minuten tiefes Atmen oder Gehen.',
    AppLanguage.fr:
        'Avant d’ajouter du travail, faites une courte pause ; même quelques minutes de respiration profonde ou de marche.',
  },
  'lcSpecCalmOverloadEvidence': {
    AppLanguage.fa:
        '{0} روز پیاپی عقب‌افتادگی؛ {1} روز است عادت آرامش ثبت نشده',
    AppLanguage.en:
        '{0} consecutive days overdue; calm habit not logged for {1} days',
    AppLanguage.ar: '{0} يوم متتالٍ تأخر؛ عادة الهدوء لم تُسجل منذ {1} يوم',
    AppLanguage.es:
        '{0} días seguidos de vencidos; hábito de calma sin registrar desde hace {1} días',
    AppLanguage.de:
        '{0} Tage in Folge überfällig; Ruhe-Gewohnheit seit {1} Tagen nicht eingetragen',
    AppLanguage.fr:
        '{0} jours consécutifs de retard ; habitude de calme non enregistrée depuis {1} jours',
  },
  'lcSpecCalmNoneTitle': {
    AppLanguage.fa: 'عادت آرامش ثبت نکرده‌ای',
    AppLanguage.en: 'You have not logged a calm habit',
    AppLanguage.ar: 'لم تسجل عادة هدوء',
    AppLanguage.es: 'No has registrado un hábito de calma',
    AppLanguage.de: 'Du hast keine Ruhe-Gewohnheit eingetragen',
    AppLanguage.fr: 'Vous n’avez pas enregistré d’habitude de calme',
  },
  'lcSpecCalmNoneBody': {
    AppLanguage.fa:
        'یک عادت آرامش کوتاه (مثلاً تنفس یا مدیتیشن ۵ دقیقه‌ای) بساز تا مربی بتواند زیر فشار، یادآوری‌اش کند.',
    AppLanguage.en:
        'Create a short calm habit (for example 5-minute breathing or meditation) so the coach can remind you of it under pressure.',
    AppLanguage.ar:
        'أنشئ عادة هدوء قصيرة (مثلًا تنفس أو تأمل ٥ دقائق) ليذكرك المدرب بها تحت الضغط.',
    AppLanguage.es:
        'Crea un hábito corto de calma (por ejemplo respiración o meditación de 5 minutos) para que el entrenador te lo recuerde bajo presión.',
    AppLanguage.de:
        'Lege eine kurze Ruhe-Gewohnheit an (zum Beispiel 5 Minuten Atmen oder Meditation), damit der Coach dich unter Druck daran erinnern kann.',
    AppLanguage.fr:
        'Créez une courte habitude de calme (par exemple respiration ou méditation de 5 minutes) pour que le coach vous la rappelle sous pression.',
  },
  'lcSpecCalmNoneEvidence': {
    AppLanguage.fa: '{0} روز پیاپی عقب‌افتادگی؛ هیچ عادت آرامشی ثبت نشده',
    AppLanguage.en: '{0} consecutive days overdue; no calm habit logged',
    AppLanguage.ar: '{0} يوم متتالٍ تأخر؛ لا عادة هدوء مسجلة',
    AppLanguage.es:
        '{0} días seguidos de vencidos; ningún hábito de calma registrado',
    AppLanguage.de:
        '{0} Tage in Folge überfällig; keine Ruhe-Gewohnheit eingetragen',
    AppLanguage.fr:
        '{0} jours consécutifs de retard ; aucune habitude de calme enregistrée',
  },
  'lcSpecProjectStalledTitle': {
    AppLanguage.fa: 'پروژه «{0}» چند روز است جلو نرفته',
    AppLanguage.en: 'The project “{0}” has not moved for several days',
    AppLanguage.ar: 'المشروع «{0}» لم يتقدم منذ أيام',
    AppLanguage.es: 'El proyecto «{0}» no avanza desde hace días',
    AppLanguage.de: 'Das Projekt „{0}“ kommt seit mehreren Tagen nicht voran',
    AppLanguage.fr: 'Le projet « {0} » n’avance pas depuis plusieurs jours',
  },
  'lcSpecProjectStalledBody': {
    AppLanguage.fa:
        'وظیفه‌های باز این پروژه را مرور کن؛ شاید بعضی‌ها دیگر لازم نیستند یا باید تقسیم شوند.',
    AppLanguage.en:
        'Review this project’s open tasks; some may no longer be needed or should be split.',
    AppLanguage.ar:
        'راجع مهام هذا المشروع المفتوحة؛ ربما بعضها لم يعد لازمًا أو يجب تقسيمه.',
    AppLanguage.es:
        'Revisa las tareas abiertas de este proyecto; algunas quizá ya no hacen falta o deben dividirse.',
    AppLanguage.de:
        'Sieh dir die offenen Aufgaben dieses Projekts an; manche sind vielleicht nicht mehr nötig oder sollten geteilt werden.',
    AppLanguage.fr:
        'Revoir les tâches ouvertes de ce projet ; certaines ne sont peut-être plus nécessaires ou doivent être divisées.',
  },
  'lcSpecProjectStalledEvidence': {
    AppLanguage.fa: 'پروژه {0}: {1} وظیفه باز؛ قدیمی‌ترین از {2} روز پیش',
    AppLanguage.en: 'Project {0}: {1} open tasks; oldest from {2} days ago',
    AppLanguage.ar: 'المشروع {0}: {1} مهمة مفتوحة؛ الأقدم قبل {2} يوم',
    AppLanguage.es:
        'Proyecto {0}: {1} tareas abiertas; la más antigua de hace {2} días',
    AppLanguage.de:
        'Projekt {0}: {1} offene Aufgaben; älteste von vor {2} Tagen',
    AppLanguage.fr:
        'Projet {0} : {1} tâches ouvertes ; la plus ancienne d’il y a {2} jours',
  },
  'lcSpecProjectOverdueTitle': {
    AppLanguage.fa: 'پروژه «{0}» وظیفه عقب‌افتاده دارد',
    AppLanguage.en: 'The project “{0}” has overdue tasks',
    AppLanguage.ar: 'المشروع «{0}» فيه مهام متأخرة',
    AppLanguage.es: 'El proyecto «{0}» tiene tareas vencidas',
    AppLanguage.de: 'Das Projekt „{0}“ hat überfällige Aufgaben',
    AppLanguage.fr: 'Le projet « {0} » a des tâches en retard',
  },
  'lcSpecProjectOverdueBody': {
    AppLanguage.fa:
        'وظیفه‌های عقب‌افتاده این پروژه را اولویت‌بندی کن؛ اول قدیمی‌ترین‌ها.',
    AppLanguage.en:
        'Prioritise this project’s overdue tasks; the oldest first.',
    AppLanguage.ar: 'رتب مهام هذا المشروع المتأخرة حسب الأولوية؛ الأقدم أولًا.',
    AppLanguage.es:
        'Prioriza las tareas vencidas de este proyecto; primero las más antiguas.',
    AppLanguage.de:
        'Priorisiere die überfälligen Aufgaben dieses Projekts; die ältesten zuerst.',
    AppLanguage.fr:
        'Priorisez les tâches en retard de ce projet ; les plus anciennes d’abord.',
  },
  'lcSpecProjectOverdueEvidence': {
    AppLanguage.fa: '{0} وظیفه عقب‌افتاده در پروژه {1}',
    AppLanguage.en: '{0} overdue tasks in project {1}',
    AppLanguage.ar: '{0} مهمة متأخرة في المشروع {1}',
    AppLanguage.es: '{0} tareas vencidas en el proyecto {1}',
    AppLanguage.de: '{0} überfällige Aufgaben im Projekt {1}',
    AppLanguage.fr: '{0} tâches en retard dans le projet {1}',
  },
  'lcSpecTechStalledTitle': {
    AppLanguage.fa: 'مسیر فنی «{0}» یک هفته است متوقف مانده',
    AppLanguage.en: 'The technical path “{0}” has been stalled for a week',
    AppLanguage.ar: 'المسار التقني «{0}» متوقف منذ أسبوع',
    AppLanguage.es: 'La ruta técnica «{0}» lleva una semana detenida',
    AppLanguage.de: 'Der technische Pfad „{0}“ steht seit einer Woche',
    AppLanguage.fr:
        'Le parcours technique « {0} » est arrêté depuis une semaine',
  },
  'lcSpecTechStalledBody': {
    AppLanguage.fa: 'یک مرحله کوچک را امروز کامل کن تا ریتم برگردد.',
    AppLanguage.en: 'Complete one small step today so the rhythm returns.',
    AppLanguage.ar: 'أكمل خطوة صغيرة اليوم ليعود الإيقاع.',
    AppLanguage.es: 'Completa un paso pequeño hoy para que vuelva el ritmo.',
    AppLanguage.de:
        'Schließe heute einen kleinen Schritt ab, damit der Rhythmus zurückkommt.',
    AppLanguage.fr:
        'Terminez une petite étape aujourd’hui pour que le rythme revienne.',
  },
  'lcSpecPathReviewsTitle': {
    AppLanguage.fa: 'مسیر «{0}» مرور دارد',
    AppLanguage.en: 'The path “{0}” has reviews',
    AppLanguage.ar: 'المسار «{0}» فيه مراجعات',
    AppLanguage.es: 'La ruta «{0}» tiene repasos',
    AppLanguage.de: 'Der Pfad „{0}“ hat Wiederholungen',
    AppLanguage.fr: 'Le parcours « {0} » a des révisions',
  },
  'lcSpecTechReviewsBody': {
    AppLanguage.fa: 'مرورهای این مسیر را انجام بده تا مطلب تثبیت شود.',
    AppLanguage.en: 'Do this path’s reviews so the material settles.',
    AppLanguage.ar: 'افعل مراجعات هذا المسار لتثبت المادة.',
    AppLanguage.es: 'Haz los repasos de esta ruta para fijar el material.',
    AppLanguage.de:
        'Mache die Wiederholungen dieses Pfades, damit der Stoff sitzt.',
    AppLanguage.fr:
        'Faites les révisions de ce parcours pour fixer la matière.',
  },
  'lcSpecReviewsReady': {
    AppLanguage.fa: '{0} مرور آماده است',
    AppLanguage.en: '{0} reviews are ready',
    AppLanguage.ar: '{0} مراجعة جاهزة',
    AppLanguage.es: '{0} repasos están listos',
    AppLanguage.de: '{0} Wiederholungen sind bereit',
    AppLanguage.fr: '{0} révisions sont prêtes',
  },
  'lcSpecLangGapTitle': {
    AppLanguage.fa: 'مسیر «{0}» چند روز است مطالعه نشده',
    AppLanguage.en: 'The path “{0}” has not been studied for several days',
    AppLanguage.ar: 'المسار «{0}» لم يُدرس منذ أيام',
    AppLanguage.es: 'La ruta «{0}» no se estudia desde hace días',
    AppLanguage.de: 'Der Pfad „{0}“ wurde seit mehreren Tagen nicht gelernt',
    AppLanguage.fr:
        'Le parcours « {0} » n’a pas été étudié depuis plusieurs jours',
  },
  'lcSpecLangGapBody': {
    AppLanguage.fa:
        'یک جلسه کوتاه مطالعه (حتی ۱۰ دقیقه دولینگو) زنجیره یادگیری را حفظ می‌کند.',
    AppLanguage.en:
        'A short study session (even 10 minutes of Duolingo) keeps the learning chain.',
    AppLanguage.ar:
        'جلسة دراسة قصيرة (حتى ١٠ دقائق دولينجو) تحفظ سلسلة التعلم.',
    AppLanguage.es:
        'Una sesión corta de estudio (incluso 10 minutos de Duolingo) mantiene la cadena de aprendizaje.',
    AppLanguage.de:
        'Eine kurze Lernsitzung (sogar 10 Minuten Duolingo) hält die Lernkette.',
    AppLanguage.fr:
        'Une courte séance d’étude (même 10 minutes de Duolingo) garde la chaîne d’apprentissage.',
  },
  'lcSpecLangEvidenceNone': {
    AppLanguage.fa: 'هنوز هیچ جلسه مطالعه‌ای ثبت نشده',
    AppLanguage.en: 'No study session logged yet',
    AppLanguage.ar: 'لا جلسة دراسة مسجلة بعد',
    AppLanguage.es: 'Aún no hay sesión de estudio registrada',
    AppLanguage.de: 'Noch keine Lernsitzung eingetragen',
    AppLanguage.fr: 'Aucune séance d’étude enregistrée',
  },
  'lcSpecLangEvidenceQuiet': {
    AppLanguage.fa: '{0} روز است مطالعه‌ای ثبت نشده',
    AppLanguage.en: 'No study logged for {0} days',
    AppLanguage.ar: 'لا دراسة مسجلة منذ {0} يوم',
    AppLanguage.es: 'Sin estudio registrado desde hace {0} días',
    AppLanguage.de: 'Seit {0} Tagen kein Lernen eingetragen',
    AppLanguage.fr: 'Aucune étude depuis {0} jours',
  },
  'lcSpecLangReviewsBody': {
    AppLanguage.fa: 'واژه‌ها و درس‌های مرور را انجام بده.',
    AppLanguage.en: 'Do the review words and lessons.',
    AppLanguage.ar: 'افعل كلمات ودروس المراجعة.',
    AppLanguage.es: 'Haz las palabras y lecciones de repaso.',
    AppLanguage.de: 'Mache die Wiederholungswörter und -lektionen.',
    AppLanguage.fr: 'Faites les mots et leçons de révision.',
  },
  'lcSpecMusicBody': {
    AppLanguage.fa: 'یک تمرین کوتاه امروز، ریتم هفتگی را برمی‌گرداند.',
    AppLanguage.en: 'A short practice today brings back the weekly rhythm.',
    AppLanguage.ar: 'تمرين قصير اليوم يعيد الإيقاع الأسبوعي.',
    AppLanguage.es: 'Una práctica corta hoy devuelve el ritmo semanal.',
    AppLanguage.de: 'Eine kurze Übung heute bringt den Wochenrhythmus zurück.',
    AppLanguage.fr:
        'Une courte pratique aujourd’hui ramène le rythme hebdomadaire.',
  },
  'lcSpecMusicStalledTitle': {
    AppLanguage.fa: 'مسیر «{0}» یک هفته است متوقف مانده',
    AppLanguage.en: 'The path “{0}” has been stalled for a week',
    AppLanguage.ar: 'المسار «{0}» متوقف منذ أسبوع',
    AppLanguage.es: 'La ruta «{0}» lleva una semana detenida',
    AppLanguage.de: 'Der Pfad „{0}“ steht seit einer Woche',
    AppLanguage.fr: 'Le parcours « {0} » est arrêté depuis une semaine',
  },
  'lcSpecMusicStalledBody': {
    AppLanguage.fa: 'یک مرحله کوتاه را امروز تمرین کن.',
    AppLanguage.en: 'Practise one short step today.',
    AppLanguage.ar: 'تمرن على خطوة قصيرة اليوم.',
    AppLanguage.es: 'Practica un paso corto hoy.',
    AppLanguage.de: 'Übe heute einen kurzen Schritt.',
    AppLanguage.fr: 'Pratiquez une courte étape aujourd’hui.',
  },
};
