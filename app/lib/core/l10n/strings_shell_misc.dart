import '../time/jalali.dart';
import 'app_locale.dart';

/// Shell / misc strings (Task D migration): premium, onboarding,
/// profile, settings remnants, lock, hubs, goals, calendar,
/// gallery, app shell, navigation, garden chrome, error page,
/// personalization and notification display copy.
///
/// Display copy only: stored values, ids, prices and terms keep
/// their exact meaning; templates carry `{0}`, `{1}` …
/// placeholders filled with [ShellMiscTemplate.smArgs].
extension ShellMiscStrings on AppStrings {
  String get smCafeBazaar => _sm(language, 'smCafeBazaar');
  String get smMyket => _sm(language, 'smMyket');
  String get smGooglePlay => _sm(language, 'smGooglePlay');
  String get smTheStore => _sm(language, 'smTheStore');
  String get smMonthly => _sm(language, 'smMonthly');
  String get smSixMonths => _sm(language, 'smSixMonths');
  String get smYearly => _sm(language, 'smYearly');
  String get smEverySixMonthsAutoRenewsOnCancelAnytime =>
      _sm(language, 'smEverySixMonthsAutoRenewsOnCancelAnytime');
  String get smSixMonthsNoAutoRenewal =>
      _sm(language, 'smSixMonthsNoAutoRenewal');
  String get smEveryMonthAutoRenewsOnCancelAnytime =>
      _sm(language, 'smEveryMonthAutoRenewsOnCancelAnytime');
  String get smDaysNoAutoRenewal => _sm(language, 'smDaysNoAutoRenewal');
  String get smEveryYearTomanMonthAutoRenewsOn =>
      _sm(language, 'smEveryYearTomanMonthAutoRenewsOn');
  String get smMonthsTomanMonthNoAutoRenewal =>
      _sm(language, 'smMonthsTomanMonthNoAutoRenewal');
  String get smPurchasesAreNotActiveInThisVersion =>
      _sm(language, 'smPurchasesAreNotActiveInThisVersion');
  String get smIsNotAvailableRightNowCheckYour =>
      _sm(language, 'smIsNotAvailableRightNowCheckYour');
  String get smYouClosedThePurchaseNoProblemYour =>
      _sm(language, 'smYouClosedThePurchaseNoProblemYour');
  String get smThePurchaseReceiptCouldNotBeVerified =>
      _sm(language, 'smThePurchaseReceiptCouldNotBeVerified');
  String get smThePurchaseDidNotCompleteTryOnce =>
      _sm(language, 'smThePurchaseDidNotCompleteTryOnce');
  String get smYourPremiumIsActiveWelcomeToThe =>
      _sm(language, 'smYourPremiumIsActiveWelcomeToThe');
  String get smYourPurchaseWasFoundAndPremiumIs =>
      _sm(language, 'smYourPurchaseWasFoundAndPremiumIs');
  String get smNoActivePurchaseWasFoundForThis =>
      _sm(language, 'smNoActivePurchaseWasFoundForThis');
  String get smYourTrialWeekHasStartedAllOf =>
      _sm(language, 'smYourTrialWeekHasStartedAllOf');
  String get smLifeManagementPremium =>
      _sm(language, 'smLifeManagementPremium');
  String get smConnectingTo => _sm(language, 'smConnectingTo');
  String get smBuyWith => _sm(language, 'smBuyWith');
  String get smNotNow => _sm(language, 'smNotNow');
  String get smRestorePurchase => _sm(language, 'smRestorePurchase');
  String get smYearlyPlanSpecialOffer =>
      _sm(language, 'smYearlyPlanSpecialOffer');
  String get smDPremiumTrophy => _sm(language, 'smDPremiumTrophy');
  String get smToman => _sm(language, 'smToman');
  String get smPerYearTomanMonth => _sm(language, 'smPerYearTomanMonth');
  String get smDBloomingPlantInAClayPot =>
      _sm(language, 'smDBloomingPlantInAClayPot');
  String get smChooseYourPlan => _sm(language, 'smChooseYourPlan');
  String get smYouAreAnEarlyUserLifetimePremium =>
      _sm(language, 'smYouAreAnEarlyUserLifetimePremium');
  String get smPurchasesAreNotActiveInThisVersion2 =>
      _sm(language, 'smPurchasesAreNotActiveInThisVersion2');
  String get smHowDoesTheTrialWeekGo =>
      _sm(language, 'smHowDoesTheTrialWeekGo');
  String get smNoCardNoPaymentNoAutoRenewal =>
      _sm(language, 'smNoCardNoPaymentNoAutoRenewal');
  String get smStartTheFreeTrialWeekNoPayment =>
      _sm(language, 'smStartTheFreeTrialWeekNoPayment');
  String get smYourTrialWeekWasAlreadyUsedYour =>
      _sm(language, 'smYourTrialWeekWasAlreadyUsedYour');
  String get smWhatDoesPremiumUnlock =>
      _sm(language, 'smWhatDoesPremiumUnlock');
  String get smUntil => _sm(language, 'smUntil');
  String get smYourTrialWeekIsActiveNoPayment =>
      _sm(language, 'smYourTrialWeekIsActiveNoPayment');
  String get smYourSubscriptionIsActiveCancelOrRenew =>
      _sm(language, 'smYourSubscriptionIsActiveCancelOrRenew');
  String get smYourPremiumPassIsActiveItDoes =>
      _sm(language, 'smYourPremiumPassIsActiveItDoes');
  String get smYourPremiumIsActiveConnectToThe =>
      _sm(language, 'smYourPremiumIsActiveConnectToThe');
  String get smYourPremiumIsActive => _sm(language, 'smYourPremiumIsActive');
  String get smPlan => _sm(language, 'smPlan');
  String get smSpecialOffer => _sm(language, 'smSpecialOffer');
  String get smToday => _sm(language, 'smToday');
  String get smAllOfPremiumOpensNoCardAnd =>
      _sm(language, 'smAllOfPremiumOpensNoCardAnd');
  String get smYouWillSeeAGentleReminderIn =>
      _sm(language, 'smYouWillSeeAGentleReminderIn');
  String get smTheTrialEndsAndYouReturnTo =>
      _sm(language, 'smTheTrialEndsAndYouReturnTo');
  String get smTrialWeekSchedule => _sm(language, 'smTrialWeekSchedule');
  String get smStep => _sm(language, 'smStep');
  String get smYourDataStaysOnYourOwnPhone =>
      _sm(language, 'smYourDataStaysOnYourOwnPhone');
  String get smHandlesThePaymentTheAppNeverSees =>
      _sm(language, 'smHandlesThePaymentTheAppNeverSees');
  String get smInternetIsOnlyNeededForPurchaseAnd =>
      _sm(language, 'smInternetIsOnlyNeededForPurchaseAnd');
  String get smNoLimits => _sm(language, 'smNoLimits');
  String get smUnlimitedPlantsAndGoalsAllHealthLearning =>
      _sm(language, 'smUnlimitedPlantsAndGoalsAllHealthLearning');
  String get smWeeklyReportAndAdvancedCoach =>
      _sm(language, 'smWeeklyReportAndAdvancedCoach');
  String get smDeeperTrendsAndInsightsFromYourOwn =>
      _sm(language, 'smDeeperTrendsAndInsightsFromYourOwn');
  String get smEncryptedAutoBackupAndAppLock =>
      _sm(language, 'smEncryptedAutoBackupAndAppLock');
  String get smDailyEncryptedBackupHomeWidgetAndFull =>
      _sm(language, 'smDailyEncryptedBackupHomeWidgetAndFull');
  String get smYourPlanIsGettingMoreComplete =>
      _sm(language, 'smYourPlanIsGettingMoreComplete');
  String get smWantAnotherPeak => _sm(language, 'smWantAnotherPeak');
  String get smYourWeeklyLifeReport => _sm(language, 'smYourWeeklyLifeReport');
  String get smADeeperCoach => _sm(language, 'smADeeperCoach');
  String get smEncryptedAutoBackup => _sm(language, 'smEncryptedAutoBackup');
  String get smExtraThemes => _sm(language, 'smExtraThemes');
  String get smHomeScreenWidget => _sm(language, 'smHomeScreenWidget');
  String get smFullAppLock => _sm(language, 'smFullAppLock');
  String get smMorePaths => _sm(language, 'smMorePaths');
  String get smTrialWeekEnded => _sm(language, 'smTrialWeekEnded');
  String get smTheFreeVersionHasUpToActive =>
      _sm(language, 'smTheFreeVersionHasUpToActive');
  String get smTheFreeVersionHasOneActiveGoal =>
      _sm(language, 'smTheFreeVersionHasOneActiveGoal');
  String get smTheWeekSTrendMoodAndA =>
      _sm(language, 'smTheWeekSTrendMoodAndA');
  String get smSeeTheCoachSpecialistsAndPatternsAcross =>
      _sm(language, 'smSeeTheCoachSpecialistsAndPatternsAcross');
  String get smAnAutomaticEncryptedCopyEveryDayOn =>
      _sm(language, 'smAnAutomaticEncryptedCopyEveryDayOn');
  String get smExtraLooksForYourGardenTheMain =>
      _sm(language, 'smExtraLooksForYourGardenTheMain');
  String get smSeeTodaySTasksAndThirstyPlants =>
      _sm(language, 'smSeeTodaySTasksAndThirstyPlants');
  String get smTheWholeGardenLocksWithPinAnd =>
      _sm(language, 'smTheWholeGardenLocksWithPinAnd');
  String get smYourFirstChallengeIsFreeAndIts =>
      _sm(language, 'smYourFirstChallengeIsFreeAndIts');
  String get smMoreDepthAndEaseForYourGarden =>
      _sm(language, 'smMoreDepthAndEaseForYourGarden');
  String get smYourDataIsIntactAndNothingWas =>
      _sm(language, 'smYourDataIsIntactAndNothingWas');
  String get smThisSectionIsPremium => _sm(language, 'smThisSectionIsPremium');
  String get smPremiumSection => _sm(language, 'smPremiumSection');
  String get smPremiumLock => _sm(language, 'smPremiumLock');
  String get smSeePremiumAndTheTrialWeek =>
      _sm(language, 'smSeePremiumAndTheTrialWeek');
  String get smLifetimePremiumAGiftFromTheApp =>
      _sm(language, 'smLifetimePremiumAGiftFromTheApp');
  String get smFreeVersion => _sm(language, 'smFreeVersion');
  String get smPremiumTrialWeek => _sm(language, 'smPremiumTrialWeek');
  String get smPremiumSubscriptionActive =>
      _sm(language, 'smPremiumSubscriptionActive');
  String get smPremiumPassActive => _sm(language, 'smPremiumPassActive');
  String get smLifetimePremium => _sm(language, 'smLifetimePremium');
  String get smPremiumActive => _sm(language, 'smPremiumActive');
  String get smAllOfPremiumIsFreeForever =>
      _sm(language, 'smAllOfPremiumIsFreeForever');
  String get smTheDailyCoreIsFree => _sm(language, 'smTheDailyCoreIsFree');
  String get smTheDailyCoreIsFreeYourData =>
      _sm(language, 'smTheDailyCoreIsFreeYourData');
  String get smLeft => _sm(language, 'smLeft');
  String get smAllOfPremiumIsOpen => _sm(language, 'smAllOfPremiumIsOpen');
  String get smRenewalAndCancellationHappenInTheStore =>
      _sm(language, 'smRenewalAndCancellationHappenInTheStore');
  String get smNoAutoRenewalBuyAgainWheneverYou =>
      _sm(language, 'smNoAutoRenewalBuyAgainWheneverYou');
  String get smConnectToTheInternetOnceToVerify =>
      _sm(language, 'smConnectToTheInternetOnceToVerify');
  String get smPremiumStatus => _sm(language, 'smPremiumStatus');
  String get smStartTheFreeTrialWeek =>
      _sm(language, 'smStartTheFreeTrialWeek');
  String get smDaysNoPaymentUntil => _sm(language, 'smDaysNoPaymentUntil');
  String get smYourTrialWeekHasStartedTheWhole =>
      _sm(language, 'smYourTrialWeekHasStartedTheWhole');
  String get smBoughtBeforeActivateItWithoutPayingAgain =>
      _sm(language, 'smBoughtBeforeActivateItWithoutPayingAgain');
  String get smNoActivePurchaseFoundIfYouJust =>
      _sm(language, 'smNoActivePurchaseFoundIfYouJust');
  String get smYourTrialWeekIsEnding =>
      _sm(language, 'smYourTrialWeekIsEnding');
  String get smOfYourFreePremiumIsLeftContinue =>
      _sm(language, 'smOfYourFreePremiumIsLeftContinue');
  String get smGardenPremium => _sm(language, 'smGardenPremium');
  String get smUpgrade => _sm(language, 'smUpgrade');
  String get smWelcomeToManagingYourDay =>
      _sm(language, 'smWelcomeToManagingYourDay');
  String get smHaveYouBeenHereBeforeOrAre =>
      _sm(language, 'smHaveYouBeenHereBeforeOrAre');
  String get smIHaveAnAccount => _sm(language, 'smIHaveAnAccount');
  String get smYouSignInWithYourGoogleAccount =>
      _sm(language, 'smYouSignInWithYourGoogleAccount');
  String get smIAmANewUser => _sm(language, 'smIAmANewUser');
  String get smYourTasksHabitsAndGoalsTogetherOn =>
      _sm(language, 'smYourTasksHabitsAndGoalsTogetherOn');
  String get smYourDayGetsOrganizedRightHere =>
      _sm(language, 'smYourDayGetsOrganizedRightHere');
  String get smYourTasksAndHabitsGrowTogetherAll =>
      _sm(language, 'smYourTasksAndHabitsGrowTogetherAll');
  String get smEveryHabitAPlant => _sm(language, 'smEveryHabitAPlant');
  String get smDoItAndItGetsWateredMiss =>
      _sm(language, 'smDoItAndItGetsWateredMiss');
  String get smDSproutWithTwoLeavesInA =>
      _sm(language, 'smDSproutWithTwoLeavesInA');
  String get smFocusLikeAQuietCornerOfThe =>
      _sm(language, 'smFocusLikeAQuietCornerOfThe');
  String get smOneTapAndEverythingGoesQuietUntil =>
      _sm(language, 'smOneTapAndEverythingGoesQuietUntil');
  String get smCalmLeafyDPlantInAClay =>
      _sm(language, 'smCalmLeafyDPlantInAClay');
  String get smPersonalization => _sm(language, 'smPersonalization');
  String get smMakeTheGrowthSpaceYourOwn =>
      _sm(language, 'smMakeTheGrowthSpaceYourOwn');
  String get smOptionalYouCanChangeItLaterIn =>
      _sm(language, 'smOptionalYouCanChangeItLaterIn');
  String get smDSaplingInAClayPot => _sm(language, 'smDSaplingInAClayPot');
  String get smWhichSectionsMatterMoreToYou =>
      _sm(language, 'smWhichSectionsMatterMoreToYou');
  String get smOffOnesAreHiddenNotDeletedThey =>
      _sm(language, 'smOffOnesAreHiddenNotDeletedThey');
  String get smPlantYourFirstSeed => _sm(language, 'smPlantYourFirstSeed');
  String get smASmallTaskOrASimpleHabit =>
      _sm(language, 'smASmallTaskOrASimpleHabit');
  String get smEmptyClayPotWithSoilAndA =>
      _sm(language, 'smEmptyClayPotWithSoilAndA');
  String get smWakeAndSleepTimesCannotBeThe =>
      _sm(language, 'smWakeAndSleepTimesCannotBeThe');
  String get smFirstWriteYourHabitNameSoWe =>
      _sm(language, 'smFirstWriteYourHabitNameSoWe');
  String get smFirstWriteYourTaskNameSoWe =>
      _sm(language, 'smFirstWriteYourTaskNameSoWe');
  String get smPlantingTheSeedFailedTryOnceMore =>
      _sm(language, 'smPlantingTheSeedFailedTryOnceMore');
  String get smStepOf => _sm(language, 'smStepOf');
  String get smPageOf => _sm(language, 'smPageOf');
  String get smPrevious => _sm(language, 'smPrevious');
  String get smNext => _sm(language, 'smNext');
  String get smPlanting => _sm(language, 'smPlanting');
  String get smPlantTheSeed => _sm(language, 'smPlantTheSeed');
  String get smSkipThisStep => _sm(language, 'smSkipThisStep');
  String get smStartWithoutASeedForNow =>
      _sm(language, 'smStartWithoutASeedForNow');
  String get smSystemNotificationsAreNotAvailableOnThis =>
      _sm(language, 'smSystemNotificationsAreNotAvailableOnThis');
  String get smRemindersAreOnYourGardenWillCall =>
      _sm(language, 'smRemindersAreOnYourGardenWillCall');
  String get smNoProblemTurnItOnAnytimeFrom =>
      _sm(language, 'smNoProblemTurnItOnAnytimeFrom');
  String get smRemindersAreOffForNowTurnThem =>
      _sm(language, 'smRemindersAreOffForNowTurnThem');
  String get smMinuteWalk => _sm(language, 'smMinuteWalk');
  String get smReadPagesOfABook => _sm(language, 'smReadPagesOfABook');
  String get smAGlassOfWaterInTheMorning =>
      _sm(language, 'smAGlassOfWaterInTheMorning');
  String get smTidyTheDesk => _sm(language, 'smTidyTheDesk');
  String get smWriteTomorrowSPlan => _sm(language, 'smWriteTomorrowSPlan');
  String get smCallAFriend => _sm(language, 'smCallAFriend');
  String get smADailyHabit => _sm(language, 'smADailyHabit');
  String get smATask => _sm(language, 'smATask');
  String get smWhatIsYourHabitCalled =>
      _sm(language, 'smWhatIsYourHabitCalled');
  String get smWhatIsYourTaskCalled => _sm(language, 'smWhatIsYourTaskCalled');
  String get smEGMinuteWalk => _sm(language, 'smEGMinuteWalk');
  String get smEGTidyTheDesk => _sm(language, 'smEGTidyTheDesk');
  String get smSuggestion => _sm(language, 'smSuggestion');
  String get smFreshlyPlantedSproutInYourGardenAmong =>
      _sm(language, 'smFreshlyPlantedSproutInYourGardenAmong');
  String get smDayOfYourGarden => _sm(language, 'smDayOfYourGarden');
  String get smYourSeedIsPlanted => _sm(language, 'smYourSeedIsPlanted');
  String get smYourSeedIsPlanted2 => _sm(language, 'smYourSeedIsPlanted2');
  String get smIsNowTheFirstPlantInYour =>
      _sm(language, 'smIsNowTheFirstPlantInYour');
  String get smIsNowInYourGardenWhenYou =>
      _sm(language, 'smIsNowInYourGardenWhenYou');
  String get smLetSStart => _sm(language, 'smLetSStart');
  String get smYourGardenIsPersonalized =>
      _sm(language, 'smYourGardenIsPersonalized');
  String get smPersonalizeGarden => _sm(language, 'smPersonalizeGarden');
  String get smDPersonalizationSun => _sm(language, 'smDPersonalizationSun');
  String get smArrangeTheGardenYourWay =>
      _sm(language, 'smArrangeTheGardenYourWay');
  String get smYourNameAndTimesHelpTheCoach =>
      _sm(language, 'smYourNameAndTimesHelpTheCoach');
  String get smSaving => _sm(language, 'smSaving');
  String get smSaveMyPlan => _sm(language, 'smSaveMyPlan');
  String get smPersonalizeYourGarden =>
      _sm(language, 'smPersonalizeYourGarden');
  String get smItTakesAMinuteChangeItWhenever =>
      _sm(language, 'smItTakesAMinuteChangeItWhenever');
  String get smStart => _sm(language, 'smStart');
  String get smLater => _sm(language, 'smLater');
  String get smNameAndSectionsYouSee =>
      _sm(language, 'smNameAndSectionsYouSee');
  String get smEGSara => _sm(language, 'smEGSara');
  String get smAt => _sm(language, 'smAt');
  String get smWhatSYourNameOptional =>
      _sm(language, 'smWhatSYourNameOptional');
  String get smWakeTime => _sm(language, 'smWakeTime');
  String get smYourGardenWakesUpAtThisTime =>
      _sm(language, 'smYourGardenWakesUpAtThisTime');
  String get smSleepTime => _sm(language, 'smSleepTime');
  String get smFromThisTimeTheGardenSettlesDown =>
      _sm(language, 'smFromThisTimeTheGardenSettlesDown');
  String get smTheCoachUsesTheseTimesToCalculate =>
      _sm(language, 'smTheCoachUsesTheseTimesToCalculate');
  String get smChooseANameForYourGarden =>
      _sm(language, 'smChooseANameForYourGarden');
  String get smYourGardenNameAppearsInTheToday =>
      _sm(language, 'smYourGardenNameAppearsInTheToday');
  String get smGardenName => _sm(language, 'smGardenName');
  String get smYourGardenNameOptional =>
      _sm(language, 'smYourGardenNameOptional');
  String get smEGMoonlightGarden => _sm(language, 'smEGMoonlightGarden');
  String get smTurningAnyOffOnlyHidesItFrom =>
      _sm(language, 'smTurningAnyOffOnlyHidesItFrom');
  String get smChoice => _sm(language, 'smChoice');
  String get smThisPhotoCouldNotBeReadChoose =>
      _sm(language, 'smThisPhotoCouldNotBeReadChoose');
  String get smAdjustProfilePhoto => _sm(language, 'smAdjustProfilePhoto');
  String get smMoveThePhotoWithOneFingerAnd =>
      _sm(language, 'smMoveThePhotoWithOneFingerAnd');
  String get smThisPhotoCouldNotBeRead =>
      _sm(language, 'smThisPhotoCouldNotBeRead');
  String get smChooseAnotherPhotoFromTheGallery =>
      _sm(language, 'smChooseAnotherPhotoFromTheGallery');
  String get smGoBack => _sm(language, 'smGoBack');
  String get smPhotoCropFrameDragToMoveTwo =>
      _sm(language, 'smPhotoCropFrameDragToMoveTwo');
  String get smThisIsGood => _sm(language, 'smThisIsGood');
  String get smFarvardin => _sm(language, 'smFarvardin');
  String get smOrdibehesht => _sm(language, 'smOrdibehesht');
  String get smKhordad => _sm(language, 'smKhordad');
  String get smTir => _sm(language, 'smTir');
  String get smMordad => _sm(language, 'smMordad');
  String get smShahrivar => _sm(language, 'smShahrivar');
  String get smMehr => _sm(language, 'smMehr');
  String get smAban => _sm(language, 'smAban');
  String get smAzar => _sm(language, 'smAzar');
  String get smDey => _sm(language, 'smDey');
  String get smBahman => _sm(language, 'smBahman');
  String get smEsfand => _sm(language, 'smEsfand');
  String get smYourBirthDate => _sm(language, 'smYourBirthDate');
  String get smOnlyYouSeeItForBirthdayWishes =>
      _sm(language, 'smOnlyYouSeeItForBirthdayWishes');
  String get smThisDateHasNotComeYetChoose =>
      _sm(language, 'smThisDateHasNotComeYetChoose');
  String get smYearsOld => _sm(language, 'smYearsOld');
  String get smSaveBirthDate => _sm(language, 'smSaveBirthDate');
  String get smDeleteBirthDate => _sm(language, 'smDeleteBirthDate');
  String get smTrialWeek => _sm(language, 'smTrialWeek');
  String get smFree => _sm(language, 'smFree');
  String get smMyProfile => _sm(language, 'smMyProfile');
  String get smEditProfile => _sm(language, 'smEditProfile');
  String get smSubscription => _sm(language, 'smSubscription');
  String get smFemale => _sm(language, 'smFemale');
  String get smMale => _sm(language, 'smMale');
  String get smPreferNotToSay => _sm(language, 'smPreferNotToSay');
  String get smYourProfilePhoto => _sm(language, 'smYourProfilePhoto');
  String get smProfileCouldNotBeRead =>
      _sm(language, 'smProfileCouldNotBeRead');
  String get smYourNameCanBeAtMostCharacters =>
      _sm(language, 'smYourNameCanBeAtMostCharacters');
  String get smYourProfilePhotoChanged =>
      _sm(language, 'smYourProfilePhotoChanged');
  String get smPhotoWasNotSelectedTryAgain =>
      _sm(language, 'smPhotoWasNotSelectedTryAgain');
  String get smYourProfilePhotoWasDeleted =>
      _sm(language, 'smYourProfilePhotoWasDeleted');
  String get smProfilePhoto => _sm(language, 'smProfilePhoto');
  String get smTakeAPhoto => _sm(language, 'smTakeAPhoto');
  String get smChooseFromGallery => _sm(language, 'smChooseFromGallery');
  String get smDeleteCurrentPhoto => _sm(language, 'smDeleteCurrentPhoto');
  String get smGender => _sm(language, 'smGender');
  String get smOptionalAndOnlyYouSeeIt =>
      _sm(language, 'smOptionalAndOnlyYouSeeIt');
  String get smDonTSave => _sm(language, 'smDonTSave');
  String get smChangeProfilePhoto => _sm(language, 'smChangeProfilePhoto');
  String get smSetYourProfilePhoto => _sm(language, 'smSetYourProfilePhoto');
  String get smBio => _sm(language, 'smBio');
  String get smASentenceAboutYourself =>
      _sm(language, 'smASentenceAboutYourself');
  String get smOf => _sm(language, 'smOf');
  String get smPersonalInformation => _sm(language, 'smPersonalInformation');
  String get smBirthDate => _sm(language, 'smBirthDate');
  String get smYourDayRhythm => _sm(language, 'smYourDayRhythm');
  String get smAccount => _sm(language, 'smAccount');
  String get smYourGardenName => _sm(language, 'smYourGardenName');
  String get smNoNameYet => _sm(language, 'smNoNameYet');
  String get smNameCannotBeEmpty => _sm(language, 'smNameCannotBeEmpty');
  String get smSaveToFile => _sm(language, 'smSaveToFile');
  String get smYouChooseWhereItIsSaved =>
      _sm(language, 'smYouChooseWhereItIsSaved');
  String get smShare => _sm(language, 'smShare');
  String get smSendItToYourselfEGTo => _sm(language, 'smSendItToYourselfEGTo');
  String get smCreatingEncryptedBackup =>
      _sm(language, 'smCreatingEncryptedBackup');
  String get smBackupFailedTryOnceMore =>
      _sm(language, 'smBackupFailedTryOnceMore');
  String get smSaveBackup => _sm(language, 'smSaveBackup');
  String get smEncryptedBackupSavedKeepYourPasswordSomewhere =>
      _sm(language, 'smEncryptedBackupSavedKeepYourPasswordSomewhere');
  String get smPersonalLifeOsBackup => _sm(language, 'smPersonalLifeOsBackup');
  String get smEncryptedPersonalLifeOsBackupFile =>
      _sm(language, 'smEncryptedPersonalLifeOsBackupFile');
  String get smEncryptedBackupSentKeepYourPasswordSomewhere =>
      _sm(language, 'smEncryptedBackupSentKeepYourPasswordSomewhere');
  String get smAnAutomaticCopyIsKeptOnThis =>
      _sm(language, 'smAnAutomaticCopyIsKeptOnThis');
  String get smLatestAutomaticCopyCopiesKeptOnThis =>
      _sm(language, 'smLatestAutomaticCopyCopiesKeptOnThis');
  String get smBackupAndRestore => _sm(language, 'smBackupAndRestore');
  String get smCreateEncryptedBackup =>
      _sm(language, 'smCreateEncryptedBackup');
  String get smItLocksWithAPasswordYouChoose =>
      _sm(language, 'smItLocksWithAPasswordYouChoose');
  String get smRestoreFromBackupFile =>
      _sm(language, 'smRestoreFromBackupFile');
  String get smChooseTheBackupFileBeforeRestoringI =>
      _sm(language, 'smChooseTheBackupFileBeforeRestoringI');
  String get smAutomaticBackupsOnThisPhone =>
      _sm(language, 'smAutomaticBackupsOnThisPhone');
  String get smDailyAutomaticCreationIsPremiumManualEncrypted =>
      _sm(language, 'smDailyAutomaticCreationIsPremiumManualEncrypted');
  String get smChooseBackupFile => _sm(language, 'smChooseBackupFile');
  String get smThisFileCouldNotBeReadTry =>
      _sm(language, 'smThisFileCouldNotBeReadTry');
  String get smCheckingBackup => _sm(language, 'smCheckingBackup');
  String get smThisBackupDidNotOpenTryOnce =>
      _sm(language, 'smThisBackupDidNotOpenTryOnce');
  String get smChooseACopyToRestore => _sm(language, 'smChooseACopyToRestore');
  String get smThisAutomaticBackupDidNotOpenTry =>
      _sm(language, 'smThisAutomaticBackupDidNotOpenTry');
  String get smBackupDate => _sm(language, 'smBackupDate');
  String get smThisBackupIsFromAnOldApp =>
      _sm(language, 'smThisBackupIsFromAnOldApp');
  String get smThisBackupIsEmptyThereIsNothing =>
      _sm(language, 'smThisBackupIsEmptyThereIsNothing');
  String get smRestoreForSure => _sm(language, 'smRestoreForSure');
  String get smWithRestoreYourCurrentDataIsReplaced =>
      _sm(language, 'smWithRestoreYourCurrentDataIsReplaced');
  String get smNoIChangedMyMind => _sm(language, 'smNoIChangedMyMind');
  String get smYesRestore => _sm(language, 'smYesRestore');
  String get smRestoring => _sm(language, 'smRestoring');
  String get smRestoreCompleteIAlsoKeptACopy =>
      _sm(language, 'smRestoreCompleteIAlsoKeptACopy');
  String get smRestoreComplete => _sm(language, 'smRestoreComplete');
  String get smRestoreFailedAndYourCurrentDataStayed =>
      _sm(language, 'smRestoreFailedAndYourCurrentDataStayed');
  String get smAt2 => _sm(language, 'smAt2');
  String get smWaitAMomentIAmDoingIt =>
      _sm(language, 'smWaitAMomentIAmDoingIt');
  String get smChooseTheBackupPassword =>
      _sm(language, 'smChooseTheBackupPassword');
  String get smBackupPassword => _sm(language, 'smBackupPassword');
  String get smNeverMind => _sm(language, 'smNeverMind');
  String get smContinue => _sm(language, 'smContinue');
  String get smOpenIt => _sm(language, 'smOpenIt');
  String get smYourPasswordShouldBeAtLeastCharacters =>
      _sm(language, 'smYourPasswordShouldBeAtLeastCharacters');
  String get smTheTwoPasswordsDoNotMatchEnter =>
      _sm(language, 'smTheTwoPasswordsDoNotMatchEnter');
  String get smEnterThisBackupSPassword =>
      _sm(language, 'smEnterThisBackupSPassword');
  String get smThisPasswordIsTheBackupSLock =>
      _sm(language, 'smThisPasswordIsTheBackupSLock');
  String get smEnterThisBackupSPasswordSoI =>
      _sm(language, 'smEnterThisBackupSPasswordSoI');
  String get smPassword => _sm(language, 'smPassword');
  String get smHidePassword => _sm(language, 'smHidePassword');
  String get smShowPassword => _sm(language, 'smShowPassword');
  String get smRepeatPassword => _sm(language, 'smRepeatPassword');
  String get smSettingsDidNotOpenTurnItOn =>
      _sm(language, 'smSettingsDidNotOpenTurnItOn');
  String get smLastReminderRestore => _sm(language, 'smLastReminderRestore');
  String get smAfterPhoneRestartTimeOrTimeZone =>
      _sm(language, 'smAfterPhoneRestartTimeOrTimeZone');
  String get smYourPhoneStatusCouldNotBeRead =>
      _sm(language, 'smYourPhoneStatusCouldNotBeRead');
  String get smEverythingIsInOrderYourRemindersAnd =>
      _sm(language, 'smEverythingIsInOrderYourRemindersAnd');
  String get smThereAreAFewThingsWhichIf =>
      _sm(language, 'smThereAreAFewThingsWhichIf');
  String get smYourPhoneAndroidApi => _sm(language, 'smYourPhoneAndroidApi');
  String get smManualCheck => _sm(language, 'smManualCheck');
  String get smOnAndroidThisPageShowsThePhone =>
      _sm(language, 'smOnAndroidThisPageShowsThePhone');
  String get smOpenAppSettings => _sm(language, 'smOpenAppSettings');
  String get smSettingsDidNotOpenOpenPersonalLife =>
      _sm(language, 'smSettingsDidNotOpenOpenPersonalLife');
  String get smNotificationPermission =>
      _sm(language, 'smNotificationPermission');
  String get smOnRemindersCanBeShown =>
      _sm(language, 'smOnRemindersCanBeShown');
  String get smOffUntilYouTurnItOnNo =>
      _sm(language, 'smOffUntilYouTurnItOnNo');
  String get smOpenNotificationSettings =>
      _sm(language, 'smOpenNotificationSettings');
  String get smExactAlarm => _sm(language, 'smExactAlarm');
  String get smOnThisAndroidVersionThereIsNo =>
      _sm(language, 'smOnThisAndroidVersionThereIsNo');
  String get smOnRemindersArriveExactlyAtTheirTime =>
      _sm(language, 'smOnRemindersArriveExactlyAtTheirTime');
  String get smTurnOnExactAlarm => _sm(language, 'smTurnOnExactAlarm');
  String get smSettingsPageDidNotOpenSearchPhone =>
      _sm(language, 'smSettingsPageDidNotOpenSearchPhone');
  String get smFullScreenAlarmDisplay =>
      _sm(language, 'smFullScreenAlarmDisplay');
  String get smOnThisAndroidVersionThereIsNo2 =>
      _sm(language, 'smOnThisAndroidVersionThereIsNo2');
  String get smOnTheFocusEndAlarmOpensFull =>
      _sm(language, 'smOnTheFocusEndAlarmOpensFull');
  String get smTurnOnFullScreenDisplay =>
      _sm(language, 'smTurnOnFullScreenDisplay');
  String get smSettingsPageDidNotOpenSearchPhone2 =>
      _sm(language, 'smSettingsPageDidNotOpenSearchPhone2');
  String get smBatteryOptimization => _sm(language, 'smBatteryOptimization');
  String get smThisAppIsExemptFromBatteryOptimization =>
      _sm(language, 'smThisAppIsExemptFromBatteryOptimization');
  String get smIfThePhonePutsTheAppTo =>
      _sm(language, 'smIfThePhonePutsTheAppTo');
  String get smOpenBatterySettings => _sm(language, 'smOpenBatterySettings');
  String get smSettingsDidNotOpenFollowThisCard =>
      _sm(language, 'smSettingsDidNotOpenFollowThisCard');
  String get smAutostartAfterRestart =>
      _sm(language, 'smAutostartAfterRestart');
  String get smForRemindersToReturnByThemselvesAfter =>
      _sm(language, 'smForRemindersToReturnByThemselvesAfter');
  String get smOpenAutostartSettings =>
      _sm(language, 'smOpenAutostartSettings');
  String get smAutostartPageWasNotFoundFollowThis =>
      _sm(language, 'smAutostartPageWasNotFoundFollowThis');
  String get smThisItemSStatusCouldNotBe =>
      _sm(language, 'smThisItemSStatusCouldNotBe');
  String get smOk => _sm(language, 'smOk');
  String get smNeedsAction => _sm(language, 'smNeedsAction');
  String get smUnknown => _sm(language, 'smUnknown');
  String get smDateTimeAt => _sm(language, 'smDateTimeAt');
  String get smThatPinWasNotCorrectCalmlyTry =>
      _sm(language, 'smThatPinWasNotCorrectCalmlyTry');
  String get smPinCheckFailedTryOnceMoreYour =>
      _sm(language, 'smPinCheckFailedTryOnceMoreYour');
  String get smBiometricVerificationDidNotCompleteUnlockWith =>
      _sm(language, 'smBiometricVerificationDidNotCompleteUnlockWith');
  String get smDPlantOfYourGardenInA =>
      _sm(language, 'smDPlantOfYourGardenInA');
  String get smYourGardenIsLocked => _sm(language, 'smYourGardenIsLocked');
  String get smWaitAMomentWeArePreparingThe =>
      _sm(language, 'smWaitAMomentWeArePreparingThe');
  String get smAppLockCouldNotBeReadYour =>
      _sm(language, 'smAppLockCouldNotBeReadYour');
  String get smEnterYourPinToEnterYourGarden =>
      _sm(language, 'smEnterYourPinToEnterYourGarden');
  String get smPreparingTheGarden => _sm(language, 'smPreparingTheGarden');
  String get smWrongPinEnteredSeveralTimesWaitSeconds =>
      _sm(language, 'smWrongPinEnteredSeveralTimesWaitSeconds');
  String get smUnlockWithFingerprintOrFace =>
      _sm(language, 'smUnlockWithFingerprintOrFace');
  String get smCheckingPin => _sm(language, 'smCheckingPin');
  String get smForgotYourPinThereIsNoRecovery =>
      _sm(language, 'smForgotYourPinThereIsNoRecovery');
  String get smAppLock => _sm(language, 'smAppLock');
  String get smIfYouForgetYourPinThereIs =>
      _sm(language, 'smIfYouForgetYourPinThereIs');
  String get smTheHomeScreenWidgetShowsTodayS =>
      _sm(language, 'smTheHomeScreenWidgetShowsTodayS');
  String get smBiometricVerificationDidNotCompleteSoFor =>
      _sm(language, 'smBiometricVerificationDidNotCompleteSoFor');
  String get smAppLockIsOnNextTimeYou =>
      _sm(language, 'smAppLockIsOnNextTimeYou');
  String get smTurningOnTheLockFailedTryOnce =>
      _sm(language, 'smTurningOnTheLockFailedTryOnce');
  String get smToChangeThePinEnterTheCurrent =>
      _sm(language, 'smToChangeThePinEnterTheCurrent');
  String get smYourGardenPinChanged => _sm(language, 'smYourGardenPinChanged');
  String get smCurrentPinWasNotCorrectNothingChanged =>
      _sm(language, 'smCurrentPinWasNotCorrectNothingChanged');
  String get smToTurnOffTheLockEnterYour =>
      _sm(language, 'smToTurnOffTheLockEnterYour');
  String get smAppLockTurnedOff => _sm(language, 'smAppLockTurnedOff');
  String get smPinWasNotCorrectTheLockStayed =>
      _sm(language, 'smPinWasNotCorrectTheLockStayed');
  String get smToChangeLockTimingEnterYourPin =>
      _sm(language, 'smToChangeLockTimingEnterYourPin');
  String get smLockTimingSetTo => _sm(language, 'smLockTimingSetTo');
  String get smPinWasNotCorrectNothingChanged =>
      _sm(language, 'smPinWasNotCorrectNothingChanged');
  String get smToTurnOffFingerprintEnterYourPin =>
      _sm(language, 'smToTurnOffFingerprintEnterYourPin');
  String get smFingerprintOrFaceUnlockIsOn =>
      _sm(language, 'smFingerprintOrFaceUnlockIsOn');
  String get smBiometricUnlockTurnedOffOnlyThePin =>
      _sm(language, 'smBiometricUnlockTurnedOffOnlyThePin');
  String get smItDidNotWorkNothingChanged =>
      _sm(language, 'smItDidNotWorkNothingChanged');
  String get smCheckingAppLock => _sm(language, 'smCheckingAppLock');
  String get smAppLockIsNotAvailableOnThis =>
      _sm(language, 'smAppLockIsNotAvailableOnThis');
  String get smSecureStorageIsNotActiveInThis =>
      _sm(language, 'smSecureStorageIsNotActiveInThis');
  String get smAppLockCouldNotBeRead =>
      _sm(language, 'smAppLockCouldNotBeRead');
  String get smYourDataIsIntactTryAgain =>
      _sm(language, 'smYourDataIsIntactTryAgain');
  String get smSetADigitPinSoEveryTime =>
      _sm(language, 'smSetADigitPinSoEveryTime');
  String get smTurnOnAppLock => _sm(language, 'smTurnOnAppLock');
  String get smAppLockIsOn => _sm(language, 'smAppLockIsOn');
  String get smAfterLeavingTheAppWhenShouldIt =>
      _sm(language, 'smAfterLeavingTheAppWhenShouldIt');
  String get smImmediatelyMeansItAsksForThePin =>
      _sm(language, 'smImmediatelyMeansItAsksForThePin');
  String get smUnlockWithFingerprintOrFace2 =>
      _sm(language, 'smUnlockWithFingerprintOrFace2');
  String get smBesidesYourPinItAlsoOpensWith =>
      _sm(language, 'smBesidesYourPinItAlsoOpensWith');
  String get smNoFingerprintOrFaceIsActiveOn =>
      _sm(language, 'smNoFingerprintOrFaceIsActiveOn');
  String get smYourPhoneHasFingerprintOrFaceBut =>
      _sm(language, 'smYourPhoneHasFingerprintOrFaceBut');
  String get smChangeGardenPin => _sm(language, 'smChangeGardenPin');
  String get smTurnOffAppLock => _sm(language, 'smTurnOffAppLock');
  String get smWithCurrentPinOrBiometricVerification =>
      _sm(language, 'smWithCurrentPinOrBiometricVerification');
  String get smPinMustBeToDigits => _sm(language, 'smPinMustBeToDigits');
  String get smTheTwoPinsDidNotMatchEnter =>
      _sm(language, 'smTheTwoPinsDidNotMatchEnter');
  String get smChooseAPinForYourGarden =>
      _sm(language, 'smChooseAPinForYourGarden');
  String get smEnterTheSamePinAgain => _sm(language, 'smEnterTheSamePinAgain');
  String get smHowShouldTheLockWork => _sm(language, 'smHowShouldTheLockWork');
  String get smToDigits => _sm(language, 'smToDigits');
  String get smSoWeAreSureYouDidNot => _sm(language, 'smSoWeAreSureYouDidNot');
  String get smChangeThemInSettingsAnytimeChangingThem =>
      _sm(language, 'smChangeThemInSettingsAnytimeChangingThem');
  String get smAfterLeavingTheAppWhenShouldIt2 =>
      _sm(language, 'smAfterLeavingTheAppWhenShouldIt2');
  String get smBesidesYourPinThePinIsAlways =>
      _sm(language, 'smBesidesYourPinThePinIsAlways');
  String get smTurnOnLock => _sm(language, 'smTurnOnLock');
  String get smDAppLockShield => _sm(language, 'smDAppLockShield');
  String get smDigitsEnteredOf => _sm(language, 'smDigitsEnteredOf');
  String get smDigit => _sm(language, 'smDigit');
  String get smDeleteLastDigit => _sm(language, 'smDeleteLastDigit');
  String get smYourDay => _sm(language, 'smYourDay');
  String get smPartOfTodaySDataCouldNot =>
      _sm(language, 'smPartOfTodaySDataCouldNot');
  String get smPairComma => _sm(language, 'smPairComma');
  String get smYourTodaySTasksAreDone =>
      _sm(language, 'smYourTodaySTasksAreDone');
  String get smTasksRemainOnYourTodaySPath =>
      _sm(language, 'smTasksRemainOnYourTodaySPath');
  String get smYourAppSections => _sm(language, 'smYourAppSections');
  String get smThisMonthSIncomeAndExpenseLedger =>
      _sm(language, 'smThisMonthSIncomeAndExpenseLedger');
  String get smYourTodaySThoughtsAndJournalPrivate =>
      _sm(language, 'smYourTodaySThoughtsAndJournalPrivate');
  String get smGardenWeedClearing => _sm(language, 'smGardenWeedClearing');
  String get smWorkoutSessionsInTheLastDaysThe =>
      _sm(language, 'smWorkoutSessionsInTheLastDaysThe');
  String get smWorkoutSessionsInTheLastDays =>
      _sm(language, 'smWorkoutSessionsInTheLastDays');
  String get smHealthSectionsAreHidden =>
      _sm(language, 'smHealthSectionsAreHidden');
  String get smBringThemBackFromPersonalizeGarden =>
      _sm(language, 'smBringThemBackFromPersonalizeGarden');
  String get smSleepAndWaking => _sm(language, 'smSleepAndWaking');
  String get smYourSleepAndWakeTimes =>
      _sm(language, 'smYourSleepAndWakeTimes');
  String get smCheckYourConnectionAndTryAgainYour =>
      _sm(language, 'smCheckYourConnectionAndTryAgainYour');
  String get smPercentValue => _sm(language, 'smPercentValue');
  String get smSmallStepsThatTakeYouToThe =>
      _sm(language, 'smSmallStepsThatTakeYouToThe');
  String get smYouHaveNotTakenAStepYet =>
      _sm(language, 'smYouHaveNotTakenAStepYet');
  String get smYouReachedThePeakThisMountainIs =>
      _sm(language, 'smYouReachedThePeakThisMountainIs');
  String get smThePeakIsSetNowConnectA =>
      _sm(language, 'smThePeakIsSetNowConnectA');
  String get smYouTookStepsOfStepsRemain =>
      _sm(language, 'smYouTookStepsOfStepsRemain');
  String get smTaskCompleted => _sm(language, 'smTaskCompleted');
  String get smDaysLeft => _sm(language, 'smDaysLeft');
  String get smTomorrow => _sm(language, 'smTomorrow');
  String get smToday2 => _sm(language, 'smToday2');
  String get smPastItsDate => _sm(language, 'smPastItsDate');
  String get smNoMarkerMidWayYet => _sm(language, 'smNoMarkerMidWayYet');
  String get smNoMilestoneIsRecordedForThisGoal =>
      _sm(language, 'smNoMilestoneIsRecordedForThisGoal');
  String get smProgressOfMarker => _sm(language, 'smProgressOfMarker');
  String get smOfWithSuffix => _sm(language, 'smOfWithSuffix');
  String get smDecreaseByOneUnit => _sm(language, 'smDecreaseByOneUnit');
  String get smIncreaseByOneUnit => _sm(language, 'smIncreaseByOneUnit');
  String get smNameYourPeakYouBuildItsPath =>
      _sm(language, 'smNameYourPeakYouBuildItsPath');
  String get smSamePeakYouAreJustRefiningIts =>
      _sm(language, 'smSamePeakYouAreJustRefiningIts');
  String get smGoalTitleCannotBeEmpty =>
      _sm(language, 'smGoalTitleCannotBeEmpty');
  String get smGoalNotFound => _sm(language, 'smGoalNotFound');
  String get smMilestoneNotFound => _sm(language, 'smMilestoneNotFound');
  String get smGoals => _sm(language, 'smGoals');
  String get smYouHaveNotChosenAPeakYet =>
      _sm(language, 'smYouHaveNotChosenAPeakYet');
  String get smChooseYourFirstPeakYourGardenGrows =>
      _sm(language, 'smChooseYourFirstPeakYourGardenGrows');
  String get smPeaksAheadOfYouOneByOne =>
      _sm(language, 'smPeaksAheadOfYouOneByOne');
  String get smPeaksOnTheWayAndYouConquered =>
      _sm(language, 'smPeaksOnTheWayAndYouConquered');
  String get smCommaSpace => _sm(language, 'smCommaSpace');
  String get smProgressOfGoal => _sm(language, 'smProgressOfGoal');
  String get smDecimalSeparator => _sm(language, 'smDecimalSeparator');
  String get smSetAMarkerMidWayToSee =>
      _sm(language, 'smSetAMarkerMidWayToSee');
  String get smSameMarkerYouAreJustRefiningIt =>
      _sm(language, 'smSameMarkerYouAreJustRefiningIt');
  String get smS => _sm(language, 'smS');
  String get smS2 => _sm(language, 'smS2');
  String get smM => _sm(language, 'smM');
  String get smT => _sm(language, 'smT');
  String get smW => _sm(language, 'smW');
  String get smT2 => _sm(language, 'smT2');
  String get smF => _sm(language, 'smF');
  String get smWeekdayDateSuffix => _sm(language, 'smWeekdayDateSuffix');
  String get smPreviousMonth => _sm(language, 'smPreviousMonth');
  String get smNextMonth => _sm(language, 'smNextMonth');
  String get smBackToToday => _sm(language, 'smBackToToday');
  String get smThisDayIsQuiet => _sm(language, 'smThisDayIsQuiet');
  String get smTasksDone => _sm(language, 'smTasksDone');
  String get smDayCellSemantic => _sm(language, 'smDayCellSemantic');
  String get smWaterTheGardenPlants => _sm(language, 'smWaterTheGardenPlants');
  String get smInTheMorning => _sm(language, 'smInTheMorning');
  String get smWalkByTheRiver => _sm(language, 'smWalkByTheRiver');
  String get smMinutes => _sm(language, 'smMinutes');
  String get smReadTenPagesOfABook => _sm(language, 'smReadTenPagesOfABook');
  String get smBeforeSleep => _sm(language, 'smBeforeSleep');
  String get smBack => _sm(language, 'smBack');
  String get smComponentGallery => _sm(language, 'smComponentGallery');
  String get smGallerySampleData => _sm(language, 'smGallerySampleData');
  String get smMaterialLevelsVersion =>
      _sm(language, 'smMaterialLevelsVersion');
  String get smDGardenPlants => _sm(language, 'smDGardenPlants');
  String get smConcentricRadiusAndTypography =>
      _sm(language, 'smConcentricRadiusAndTypography');
  String get smGlassCard => _sm(language, 'smGlassCard');
  String get smExogenousHero => _sm(language, 'smExogenousHero');
  String get smDBloomingPlant => _sm(language, 'smDBloomingPlant');
  String get smGoalRunInTheForest => _sm(language, 'smGoalRunInTheForest');
  String get smStonePathToTheGardenSNext =>
      _sm(language, 'smStonePathToTheGardenSNext');
  String get smGoal => _sm(language, 'smGoal');
  String get smHeroTapped => _sm(language, 'smHeroTapped');
  String get smMoodCheckIn => _sm(language, 'smMoodCheckIn');
  String get smCapsuleSegmentation => _sm(language, 'smCapsuleSegmentation');
  String get smProgressAndStats => _sm(language, 'smProgressAndStats');
  String get smWeeklyBarChart => _sm(language, 'smWeeklyBarChart');
  String get smSoftAreaChart => _sm(language, 'smSoftAreaChart');
  String get smTasks => _sm(language, 'smTasks');
  String get smQuote => _sm(language, 'smQuote');
  String get smWithEverySmallDayOfCareThe =>
      _sm(language, 'smWithEverySmallDayOfCareThe');
  String get smGardenerSNote => _sm(language, 'smGardenerSNote');
  String get smLabels => _sm(language, 'smLabels');
  String get smNature => _sm(language, 'smNature');
  String get smStreakChain => _sm(language, 'smStreakChain');
  String get smEmptyState => _sm(language, 'smEmptyState');
  String get smNothingPlantedYet => _sm(language, 'smNothingPlantedYet');
  String get smPlantYourGardenSFirstSeedTo =>
      _sm(language, 'smPlantYourGardenSFirstSeedTo');
  String get smSamplePlanting => _sm(language, 'smSamplePlanting');
  String get smButtonsChipsAndCelebration =>
      _sm(language, 'smButtonsChipsAndCelebration');
  String get smDirectionalIcon => _sm(language, 'smDirectionalIcon');
  String get smReply => _sm(language, 'smReply');
  String get smDone => _sm(language, 'smDone');
  String get smGardenIconSystemVersion =>
      _sm(language, 'smGardenIconSystemVersion');
  String get smChromeDockHeaderSheet =>
      _sm(language, 'smChromeDockHeaderSheet');
  String get smTheOnlySurfaceAllowedLiveBlurCap =>
      _sm(language, 'smTheOnlySurfaceAllowedLiveBlurCap');
  String get smContentCards => _sm(language, 'smContentCards');
  String get smFakeGlassWithAShinyEdgeNever =>
      _sm(language, 'smFakeGlassWithAShinyEdgeNever');
  String get smSunkenInputAndSelectionPath =>
      _sm(language, 'smSunkenInputAndSelectionPath');
  String get smMatteRecessedSurfaceForTextAndForms =>
      _sm(language, 'smMatteRecessedSurfaceForTextAndForms');
  String get smRaisedMainAction => _sm(language, 'smRaisedMainAction');
  String get smTheOnlyColoredElementOnEachPage =>
      _sm(language, 'smTheOnlyColoredElementOnEachPage');
  String get smScrollEdgeFade => _sm(language, 'smScrollEdgeFade');
  String get smContentDissolvesUnderTheChromeWithNo =>
      _sm(language, 'smContentDissolvesUnderTheChromeWithNo');
  String get smGrowing => _sm(language, 'smGrowing');
  String get smEmptyPot => _sm(language, 'smEmptyPot');
  String get smBloomingCelebration => _sm(language, 'smBloomingCelebration');
  String get smDPlant => _sm(language, 'smDPlant');
  String get smInnerSurfaceWithConcentricRadiusCardMinus =>
      _sm(language, 'smInnerSurfaceWithConcentricRadiusCardMinus');
  String get smHeroTitleWithLeila => _sm(language, 'smHeroTitleWithLeila');
  String get smBodyTextWithPinarReadableAndCalm =>
      _sm(language, 'smBodyTextWithPinarReadableAndCalm');
  String get smBloomed => _sm(language, 'smBloomed');
  String get smPaperOnlyForOneShortDecorativeWord =>
      _sm(language, 'smPaperOnlyForOneShortDecorativeWord');
  String get smDarkMode => _sm(language, 'smDarkMode');
  String get smLargeText => _sm(language, 'smLargeText');
  String get smRightToLeftDirection => _sm(language, 'smRightToLeftDirection');
  String get smPerformanceModeNoLiveBlurAndParticles =>
      _sm(language, 'smPerformanceModeNoLiveBlurAndParticles');
  String get smAmbientParticles => _sm(language, 'smAmbientParticles');
  String get smEffectsStatusAnimationLiveBlurParticles =>
      _sm(language, 'smEffectsStatusAnimationLiveBlurParticles');
  String get smBasicContentFakeNoLiveBlur =>
      _sm(language, 'smBasicContentFakeNoLiveBlur');
  String get smRaisedContent => _sm(language, 'smRaisedContent');
  String get smSampleTappableFloatingCard =>
      _sm(language, 'smSampleTappableFloatingCard');
  String get smCardTapped => _sm(language, 'smCardTapped');
  String get smTappableFloatingChromePressToCollapse =>
      _sm(language, 'smTappableFloatingChromePressToCollapse');
  String get smStreakDays => _sm(language, 'smStreakDays');
  String get smBestRecordIsNear => _sm(language, 'smBestRecordIsNear');
  String get smStreakStats => _sm(language, 'smStreakStats');
  String get smTodaySGlassesOfWater => _sm(language, 'smTodaySGlassesOfWater');
  String get smTwoGlassesLeft => _sm(language, 'smTwoGlassesLeft');
  String get smProgressRingWithPersianDigits =>
      _sm(language, 'smProgressRingWithPersianDigits');
  String get smDecreaseSampleProgress =>
      _sm(language, 'smDecreaseSampleProgress');
  String get smIncreaseSampleProgress =>
      _sm(language, 'smIncreaseSampleProgress');
  String get smAllTasksAreGone => _sm(language, 'smAllTasksAreGone');
  String get smToSeeTheSamplesAgainRestoreThe =>
      _sm(language, 'smToSeeTheSamplesAgainRestoreThe');
  String get smRestoreSamples => _sm(language, 'smRestoreSamples');
  String get smWasPostponed => _sm(language, 'smWasPostponed');
  String get smWasDeleted => _sm(language, 'smWasDeleted');
  String get smUndo => _sm(language, 'smUndo');
  String get smTapToOpenFocus => _sm(language, 'smTapToOpenFocus');
  String get smGoodMorningGardener => _sm(language, 'smGoodMorningGardener');
  String get smTodayYourGardenWantsJustOneGlass =>
      _sm(language, 'smTodayYourGardenWantsJustOneGlass');
  String get smWateringStreak => _sm(language, 'smWateringStreak');
  String get smTodaySActions => _sm(language, 'smTodaySActions');
  String get smThreeSmallStepsThatIsEnough =>
      _sm(language, 'smThreeSmallStepsThatIsEnough');
  String get smRemindMeLater => _sm(language, 'smRemindMeLater');
  String get smDeleteHabit => _sm(language, 'smDeleteHabit');
  String get smSaving2 => _sm(language, 'smSaving2');
  String get smDisabled => _sm(language, 'smDisabled');
  String get smWellDoneTodaySWateringIsComplete =>
      _sm(language, 'smWellDoneTodaySWateringIsComplete');
  String get smSuccessCelebration => _sm(language, 'smSuccessCelebration');
  String get smWithTheWaterButtonPetalsOpen =>
      _sm(language, 'smWithTheWaterButtonPetalsOpen');
  String get smOpenSheet => _sm(language, 'smOpenSheet');
  String get smWateringReminder => _sm(language, 'smWateringReminder');
  String get smEveryDayAtEightInTheMorning =>
      _sm(language, 'smEveryDayAtEightInTheMorning');
  String get smDialog => _sm(language, 'smDialog');
  String get smLeavingTheGarden => _sm(language, 'smLeavingTheGarden');
  String get smYourPlantsStayHereWaitingForYou =>
      _sm(language, 'smYourPlantsStayHereWaitingForYou');
  String get smIWillStay => _sm(language, 'smIWillStay');
  String get smSnackbar => _sm(language, 'smSnackbar');
  String get smTodaySWateringWasRecorded =>
      _sm(language, 'smTodaySWateringWasRecorded');
  String get smMyAccount => _sm(language, 'smMyAccount');
  String get smNinePlus => _sm(language, 'smNinePlus');
  String get smDigitSample => _sm(language, 'smDigitSample');
  String get smOopsSomethingDidNotGoRight =>
      _sm(language, 'smOopsSomethingDidNotGoRight');
  String get smDonTWorryYourDataIsIntact =>
      _sm(language, 'smDonTWorryYourDataIsIntact');
  String get smIfItStillDoesNotWorkClose =>
      _sm(language, 'smIfItStillDoesNotWorkClose');
  String get smBackToHomePage => _sm(language, 'smBackToHomePage');
  String get smGoals2 => _sm(language, 'smGoals2');
  String get smFitness => _sm(language, 'smFitness');
  String get smCoach => _sm(language, 'smCoach');
  String get smMoonlightGarden => _sm(language, 'smMoonlightGarden');
  String get smMyLittleGreenhouse => _sm(language, 'smMyLittleGreenhouse');
  String get smShade => _sm(language, 'smShade');
  String get smSpringGarden => _sm(language, 'smSpringGarden');
  String get smStudy => _sm(language, 'smStudy');
  String get smRemindersLookExactlyLikeThis =>
      _sm(language, 'smRemindersLookExactlyLikeThis');
  String get smBeforeThePhoneAsksYourPermissionSee =>
      _sm(language, 'smBeforeThePhoneAsksYourPermissionSee');
  String get smTurnOn => _sm(language, 'smTurnOn');
  String get smIfYouSayNotNowWeWill => _sm(language, 'smIfYouSayNotNowWeWill');
  String get smReminderPreview => _sm(language, 'smReminderPreview');
  String get smTo => _sm(language, 'smTo');
  String get smYourGardenIsCallingYou =>
      _sm(language, 'smYourGardenIsCallingYou');
  String get smIsWaitingForYouOnTodayS =>
      _sm(language, 'smIsWaitingForYouOnTodayS');
  String get smYourTodaySPathIsReadyStart =>
      _sm(language, 'smYourTodaySPathIsReadyStart');
  String get smAGlassOfWaterForYourGarden =>
      _sm(language, 'smAGlassOfWaterForYourGarden');
  String get smPlantIsThirstyAndWaitingForYou =>
      _sm(language, 'smPlantIsThirstyAndWaitingForYou');
  String get smTheRiverReachedRest => _sm(language, 'smTheRiverReachedRest');
  String get smYourFocusIsDoneADeepBreath =>
      _sm(language, 'smYourFocusIsDoneADeepBreath');
  String get smRestIsOver => _sm(language, 'smRestIsOver');
  String get smYourGardenIsReadyComeBackTo =>
      _sm(language, 'smYourGardenIsReadyComeBackTo');
  String get smYourGardenIsWaitingForYou =>
      _sm(language, 'smYourGardenIsWaitingForYou');
  String get smMinutesPassedContinueWheneverYouAreReady =>
      _sm(language, 'smMinutesPassedContinueWheneverYouAreReady');
  String get smExactAlarmPermissionIsOffSoYour =>
      _sm(language, 'smExactAlarmPermissionIsOffSoYour');
  String get smFullScreenDisplayPermissionIsOffThe =>
      _sm(language, 'smFullScreenDisplayPermissionIsOffThe');
  String get smXiaomiMiuiHyperos => _sm(language, 'smXiaomiMiuiHyperos');
  String get smOpenPhoneSettingsAppsManageAppsPersonal =>
      _sm(language, 'smOpenPhoneSettingsAppsManageAppsPersonal');
  String get smSetBatterySaverToNoRestrictions =>
      _sm(language, 'smSetBatterySaverToNoRestrictions');
  String get smOnTheSamePageTurnOnNotifications =>
      _sm(language, 'smOnTheSamePageTurnOnNotifications');
  String get smOpenPhoneSettingsAppsPermissionsAutostart =>
      _sm(language, 'smOpenPhoneSettingsAppsPermissionsAutostart');
  String get smTurnOnAutostartForPersonalLifeOs =>
      _sm(language, 'smTurnOnAutostartForPersonalLifeOs');
  String get smIfTheOpenAutostartSettingsButtonOn =>
      _sm(language, 'smIfTheOpenAutostartSettingsButtonOn');
  String get smSamsungOneUi => _sm(language, 'smSamsungOneUi');
  String get smOpenPhoneSettingsDeviceCareBatteryBackground =>
      _sm(language, 'smOpenPhoneSettingsDeviceCareBatteryBackground');
  String get smMakeSurePersonalLifeOsIsNot =>
      _sm(language, 'smMakeSurePersonalLifeOsIsNot');
  String get smSetSettingsAppsPersonalLifeOsBattery =>
      _sm(language, 'smSetSettingsAppsPersonalLifeOsBattery');
  String get smSamsungHasNoSeparateAutostartOptionUnrestricted =>
      _sm(language, 'smSamsungHasNoSeparateAutostartOptionUnrestricted');
  String get smIfAReminderArrivesLateTurnOff =>
      _sm(language, 'smIfAReminderArrivesLateTurnOff');
  String get smHuaweiHonorEmuiMagicos =>
      _sm(language, 'smHuaweiHonorEmuiMagicos');
  String get smOpenPhoneSettingsBatteryAppLaunch =>
      _sm(language, 'smOpenPhoneSettingsBatteryAppLaunch');
  String get smFindPersonalLifeOsAndTurnOff =>
      _sm(language, 'smFindPersonalLifeOsAndTurnOff');
  String get smInTheWindowThatOpensTurnOn =>
      _sm(language, 'smInTheWindowThatOpensTurnOn');
  String get smTheSameAppLaunchPageIsHuawei =>
      _sm(language, 'smTheSameAppLaunchPageIsHuawei');
  String get smIfTheOpenAutostartSettingsButtonOn2 =>
      _sm(language, 'smIfTheOpenAutostartSettingsButtonOn2');
  String get smOppoRealmeOneplusColoros =>
      _sm(language, 'smOppoRealmeOneplusColoros');
  String get smOpenPhoneSettingsBatteryBatteryOptimizationAnd =>
      _sm(language, 'smOpenPhoneSettingsBatteryBatteryOptimizationAnd');
  String get smSetSettingsAppsPersonalLifeOsBattery2 =>
      _sm(language, 'smSetSettingsAppsPersonalLifeOsBattery2');
  String get smOnTheSameAppPageTurnOn =>
      _sm(language, 'smOnTheSameAppPageTurnOn');
  String get smOpenPhoneSettingsAppsAutoStartManagement =>
      _sm(language, 'smOpenPhoneSettingsAppsAutoStartManagement');
  String get smVivoIqooFuntouchOriginos =>
      _sm(language, 'smVivoIqooFuntouchOriginos');
  String get smOpenPhoneSettingsBatteryHighBackgroundPower =>
      _sm(language, 'smOpenPhoneSettingsBatteryHighBackgroundPower');
  String get smPutPersonalLifeOsInTheAllowed =>
      _sm(language, 'smPutPersonalLifeOsInTheAllowed');
  String get smTurnOnSettingsAppsPersonalLifeOs =>
      _sm(language, 'smTurnOnSettingsAppsPersonalLifeOs');
  String get smOpenPhoneSettingsAppsAndPermissionsPermission =>
      _sm(language, 'smOpenPhoneSettingsAppsAndPermissionsPermission');
  String get smYourPhone => _sm(language, 'smYourPhone');
  String get smOpenPhoneSettingsAppsPersonalLifeOs =>
      _sm(language, 'smOpenPhoneSettingsAppsPersonalLifeOs');
  String get smSetBatteryOptimizationForThisAppTo =>
      _sm(language, 'smSetBatteryOptimizationForThisAppTo');
  String get smIfYourPhoneHasAnAutostartSection =>
      _sm(language, 'smIfYourPhoneHasAnAutostartSection');
  String get smSomePhonesBlockAppsFromAutostartingAfter =>
      _sm(language, 'smSomePhonesBlockAppsFromAutostartingAfter');
  String get smTheButtonsOnThisPageTakeYou =>
      _sm(language, 'smTheButtonsOnThisPageTakeYou');
  String get smHubProfileSubtitle => _sm(language, 'smHubProfileSubtitle');
  String get smHubNoDataYet => _sm(language, 'smHubNoDataYet');
  String get smHubLearningDue => _sm(language, 'smHubLearningDue');
  String get smHubCoachSuggestions => _sm(language, 'smHubCoachSuggestions');
  String get smHubSettingsSubtitle => _sm(language, 'smHubSettingsSubtitle');
  String get smSavedMessage => _sm(language, 'smSavedMessage');
  String get smDisplayName => _sm(language, 'smDisplayName');
  String get smDisplayNameHint => _sm(language, 'smDisplayNameHint');
  String get smThemeLight => _sm(language, 'smThemeLight');
  String get smThemeDark => _sm(language, 'smThemeDark');
  String get smThemeSystem => _sm(language, 'smThemeSystem');
  String get smHubPlanSubtitle => _sm(language, 'smHubPlanSubtitle');
  String get smHubOpenTasks => _sm(language, 'smHubOpenTasks');
  String get smNavCalendar => _sm(language, 'smNavCalendar');
  String get smHubDueThisWeek => _sm(language, 'smHubDueThisWeek');
  String get smGoals3 => _sm(language, 'smGoals3');
  String get smHubActiveGoals => _sm(language, 'smHubActiveGoals');
  String get smHubFocusTodayMinutes => _sm(language, 'smHubFocusTodayMinutes');
  String get smHubQuitTracked => _sm(language, 'smHubQuitTracked');
  String get smHubFitnessStreak => _sm(language, 'smHubFitnessStreak');
  String get smHubNutritionToday => _sm(language, 'smHubNutritionToday');
  String get smHubHealthSubtitle => _sm(language, 'smHubHealthSubtitle');
  String get smGoalNoTasksToLink => _sm(language, 'smGoalNoTasksToLink');
  String get smGoalLinkTask => _sm(language, 'smGoalLinkTask');
  String get smMilestoneDeletedMessage =>
      _sm(language, 'smMilestoneDeletedMessage');
  String get smGoalLinkedTasks => _sm(language, 'smGoalLinkedTasks');
  String get smGoalNoLinkedTasks => _sm(language, 'smGoalNoLinkedTasks');
  String get smTaskUnlinkedMessage => _sm(language, 'smTaskUnlinkedMessage');
  String get smGoalTargetDate => _sm(language, 'smGoalTargetDate');
  String get smGoalCompleteLabel => _sm(language, 'smGoalCompleteLabel');
  String get smMilestonesTitle => _sm(language, 'smMilestonesTitle');
  String get smMilestonesSubtitle => _sm(language, 'smMilestonesSubtitle');
  String get smAddMilestone => _sm(language, 'smAddMilestone');
  String get smEditMilestone => _sm(language, 'smEditMilestone');
  String get smGoalDeletedMessage => _sm(language, 'smGoalDeletedMessage');
  String get smAddGoal => _sm(language, 'smAddGoal');
  String get smEditGoal => _sm(language, 'smEditGoal');
  String get smGoalTitleLabel => _sm(language, 'smGoalTitleLabel');
  String get smGoalTitleHint => _sm(language, 'smGoalTitleHint');
  String get smGoalNoTargetDate => _sm(language, 'smGoalNoTargetDate');
  String get smNoGoals => _sm(language, 'smNoGoals');
  String get smMilestoneTargetInvalid =>
      _sm(language, 'smMilestoneTargetInvalid');
  String get smMilestoneCurrentInvalid =>
      _sm(language, 'smMilestoneCurrentInvalid');
  String get smMilestoneTitleLabel => _sm(language, 'smMilestoneTitleLabel');
  String get smMilestoneTitleHint => _sm(language, 'smMilestoneTitleHint');
  String get smMilestoneTargetLabel => _sm(language, 'smMilestoneTargetLabel');
  String get smMilestoneTargetHint => _sm(language, 'smMilestoneTargetHint');
  String get smMilestoneCurrentLabel =>
      _sm(language, 'smMilestoneCurrentLabel');
  String get smMilestoneCurrentHint => _sm(language, 'smMilestoneCurrentHint');
  String get smMilestoneDoneLabel => _sm(language, 'smMilestoneDoneLabel');
  String get smMilestoneDoneHint => _sm(language, 'smMilestoneDoneHint');
  String get smMilestoneDueDate => _sm(language, 'smMilestoneDueDate');
  String get smNoTasksForDay => _sm(language, 'smNoTasksForDay');
  String get smAddTaskForDay => _sm(language, 'smAddTaskForDay');
  String get smNavSearch => _sm(language, 'smNavSearch');
  String get smAppTitle => _sm(language, 'smAppTitle');
  String get smSidebarExpand => _sm(language, 'smSidebarExpand');
  String get smSidebarCollapse => _sm(language, 'smSidebarCollapse');
  String get smSidebarSearchHint => _sm(language, 'smSidebarSearchHint');
  String get smNavSearchClose => _sm(language, 'smNavSearchClose');
  String get smSidebarSearchNoResults =>
      _sm(language, 'smSidebarSearchNoResults');
  String get smUserName => _sm(language, 'smUserName');
  String get smMobileSearchHint => _sm(language, 'smMobileSearchHint');
  String get smFocusPause => _sm(language, 'smFocusPause');
  String get smFocusTakeBreak => _sm(language, 'smFocusTakeBreak');
  String get smUndoFailedMessage => _sm(language, 'smUndoFailedMessage');
  String get smSave => _sm(language, 'smSave');
  String get smStreakSuffix => _sm(language, 'smStreakSuffix');
  String get smTaskGoalNone => _sm(language, 'smTaskGoalNone');
  String get smDaysLeftParen => _sm(language, 'smDaysLeftParen');
  String get smOneDay => _sm(language, 'smOneDay');
  String get smDaysCount => _sm(language, 'smDaysCount');
  String get smOnlyOneDay => _sm(language, 'smOnlyOneDay');
  String get smPeriod => _sm(language, 'smPeriod');
  String get smPreviousCopiesHere => _sm(language, 'smPreviousCopiesHere');
  String get smDotToday => _sm(language, 'smDotToday');
  String get smCommaToday => _sm(language, 'smCommaToday');
  String get smCommaHasTasks => _sm(language, 'smCommaHasTasks');
  String get smOn => _sm(language, 'smOn');
  String get smOff => _sm(language, 'smOff');
  String get smLockImmediately => _sm(language, 'smLockImmediately');
  String get smLockOneMinute => _sm(language, 'smLockOneMinute');
  String get smLockFiveMinutes => _sm(language, 'smLockFiveMinutes');
  String get smLockFifteenMinutes => _sm(language, 'smLockFifteenMinutes');
  String get smMinutesCount => _sm(language, 'smMinutesCount');

  /// Locale date: Jalali long form for Persian (unchanged),
  /// Gregorian ISO-style otherwise.
  String smDate(DateTime at) =>
      language == AppLanguage.fa ? formatJalali(at) : date(at);

  /// Locale number with one decimal when fractional; Persian
  /// decimal separator for fa/ar, comma for de/fr.
  String smNum(num value) {
    final text = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
    final sep = switch (language) {
      AppLanguage.fa || AppLanguage.ar => '٫',
      AppLanguage.de || AppLanguage.fr => ',',
      _ => '.',
    };
    return digits(text.replaceAll('.', sep));
  }
}

/// Fills `{0}`, `{1}` … placeholders in a shell-misc template.
extension ShellMiscTemplate on String {
  String smArgs(List<Object?> args) => replaceAllMapped(
    RegExp(r'\{(\d+)\}'),
    (m) => '${args[int.parse(m.group(1)!)]}',
  );
}

String _sm(AppLanguage l, String k) => _t[k]?[l] ?? _t[k]?[AppLanguage.en] ?? k;

const _t = <String, Map<AppLanguage, String>>{
  'smCafeBazaar': {
    AppLanguage.fa: 'کافه‌بازار',
    AppLanguage.en: 'Cafe Bazaar',
    AppLanguage.ar: 'كافه بازار',
    AppLanguage.es: 'Cafe Bazaar',
    AppLanguage.de: 'Cafe Bazaar',
    AppLanguage.fr: 'Cafe Bazaar',
  },
  'smMyket': {
    AppLanguage.fa: 'مایکت',
    AppLanguage.en: 'Myket',
    AppLanguage.ar: 'مایکت',
    AppLanguage.es: 'Myket',
    AppLanguage.de: 'Myket',
    AppLanguage.fr: 'Myket',
  },
  'smGooglePlay': {
    AppLanguage.fa: 'گوگل‌پلی',
    AppLanguage.en: 'Google Play',
    AppLanguage.ar: 'Google Play',
    AppLanguage.es: 'Google Play',
    AppLanguage.de: 'Google Play',
    AppLanguage.fr: 'Google Play',
  },
  'smTheStore': {
    AppLanguage.fa: 'فروشگاه',
    AppLanguage.en: 'the store',
    AppLanguage.ar: 'المتجر',
    AppLanguage.es: 'la tienda',
    AppLanguage.de: 'dem Store',
    AppLanguage.fr: 'la boutique',
  },
  'smMonthly': {
    AppLanguage.fa: 'ماهانه',
    AppLanguage.en: 'Monthly',
    AppLanguage.ar: 'شهري',
    AppLanguage.es: 'Mensual',
    AppLanguage.de: 'Monatlich',
    AppLanguage.fr: 'Mensuel',
  },
  'smSixMonths': {
    AppLanguage.fa: 'شش‌ماهه',
    AppLanguage.en: 'Six months',
    AppLanguage.ar: 'ستة أشهر',
    AppLanguage.es: 'Seis meses',
    AppLanguage.de: 'Sechs Monate',
    AppLanguage.fr: 'Six mois',
  },
  'smEverySixMonthsAutoRenewsOnCancelAnytime': {
    AppLanguage.fa:
        'هر شش ماه؛ تمدید خودکار در {0}، هر وقت خواستی لغوش می‌کنی.',
    AppLanguage.en: 'Every six months; auto-renews on {0}, cancel anytime.',
    AppLanguage.ar:
        'كل ستة أشهر؛ يتجدد تلقائيًا في {0}، ويمكنك الإلغاء في أي وقت.',
    AppLanguage.es:
        'Cada seis meses; se renueva automáticamente en {0}, cancela cuando quieras.',
    AppLanguage.de:
        'Alle sechs Monate; verlängert sich automatisch über {0}, jederzeit kündbar.',
    AppLanguage.fr:
        'Tous les six mois ; renouvellement automatique sur {0}, annulable à tout moment.',
  },
  'smSixMonthsNoAutoRenewal': {
    AppLanguage.fa: '۶ ماه؛ تمدید خودکار نداره.',
    AppLanguage.en: '6 months; no auto-renewal.',
    AppLanguage.ar: '٦ أشهر؛ بدون تجديد تلقائي.',
    AppLanguage.es: '6 meses; sin renovación automática.',
    AppLanguage.de: '6 Monate; keine automatische Verlängerung.',
    AppLanguage.fr: '6 mois ; sans renouvellement automatique.',
  },
  'smYearly': {
    AppLanguage.fa: 'سالانه',
    AppLanguage.en: 'Yearly',
    AppLanguage.ar: 'سنوي',
    AppLanguage.es: 'Anual',
    AppLanguage.de: 'Jährlich',
    AppLanguage.fr: 'Annuel',
  },
  'smEveryMonthAutoRenewsOnCancelAnytime': {
    AppLanguage.fa: 'هر ماه؛ تمدید خودکار در {0}، هر وقت خواستی لغوش می‌کنی.',
    AppLanguage.en: 'Every month; auto-renews on {0}, cancel anytime.',
    AppLanguage.ar: 'كل شهر؛ يتجدد تلقائيًا في {0}، ويمكنك الإلغاء في أي وقت.',
    AppLanguage.es:
        'Cada mes; se renueva automáticamente en {0}, cancela cuando quieras.',
    AppLanguage.de:
        'Jeden Monat; verlängert sich automatisch über {0}, jederzeit kündbar.',
    AppLanguage.fr:
        'Chaque mois ; renouvellement automatique sur {0}, annulable à tout moment.',
  },
  'smDaysNoAutoRenewal': {
    AppLanguage.fa: '۳۰ روز؛ تمدید خودکار نداره.',
    AppLanguage.en: '30 days; no auto-renewal.',
    AppLanguage.ar: '٣٠ يومًا؛ بدون تجديد تلقائي.',
    AppLanguage.es: '30 días; sin renovación automática.',
    AppLanguage.de: '30 Tage; keine automatische Verlängerung.',
    AppLanguage.fr: '30 jours ; sans renouvellement automatique.',
  },
  'smEveryYearTomanMonthAutoRenewsOn': {
    AppLanguage.fa:
        'هر سال (ماهی {0} تومان)؛ تمدید خودکار در {1}، هر وقت خواستی لغوش می‌کنی.',
    AppLanguage.en:
        'Every year ({0} Toman/month); auto-renews on {1}, cancel anytime.',
    AppLanguage.ar:
        'كل سنة ({0} تومان شهريًا)؛ يتجدد تلقائيًا في {1}، ويمكنك الإلغاء في أي وقت.',
    AppLanguage.es:
        'Cada año ({0} tomanes/mes); se renueva automáticamente en {1}, cancela cuando quieras.',
    AppLanguage.de:
        'Jedes Jahr ({0} Toman/Monat); verlängert sich automatisch über {1}, jederzeit kündbar.',
    AppLanguage.fr:
        'Chaque année ({0} tomans/mois) ; renouvellement automatique sur {1}, annulable à tout moment.',
  },
  'smMonthsTomanMonthNoAutoRenewal': {
    AppLanguage.fa: '۱۲ ماه (ماهی {0} تومان)؛ تمدید خودکار نداره.',
    AppLanguage.en: '12 months ({0} Toman/month); no auto-renewal.',
    AppLanguage.ar: '١٢ شهرًا ({0} تومان شهريًا)؛ بدون تجديد تلقائي.',
    AppLanguage.es: '12 meses ({0} tomanes/mes); sin renovación automática.',
    AppLanguage.de:
        '12 Monate ({0} Toman/Monat); keine automatische Verlängerung.',
    AppLanguage.fr:
        '12 mois ({0} tomans/mois) ; sans renouvellement automatique.',
  },
  'smPurchasesAreNotActiveInThisVersion': {
    AppLanguage.fa:
        'خرید هنوز در این نسخه فعال نشده. هفتهٔ آزمایشی رایگان رو می‌تونی همین حالا شروع کنی.',
    AppLanguage.en:
        'Purchases are not active in this version yet. You can start the free trial week right now.',
    AppLanguage.ar:
        'الشراء غير مفعّل في هذا الإصدار بعد. يمكنك بدء أسبوع التجربة المجاني الآن.',
    AppLanguage.es:
        'Las compras aún no están activas en esta versión. Puedes empezar ahora la semana de prueba gratuita.',
    AppLanguage.de:
        'Käufe sind in dieser Version noch nicht aktiv. Du kannst die kostenlose Testwoche jetzt starten.',
    AppLanguage.fr:
        'Les achats ne sont pas encore actifs dans cette version. Vous pouvez commencer dès maintenant la semaine d\'essai gratuite.',
  },
  'smIsNotAvailableRightNowCheckYour': {
    AppLanguage.fa:
        '{0} الان در دسترس نیست. اتصالت رو چک کن و یه بار دیگه تلاش کن؛ چیزی از حسابت کم نشده.',
    AppLanguage.en:
        '{0} is not available right now. Check your connection and try again; nothing was charged.',
    AppLanguage.ar:
        '{0} غير متاح الآن. تحقق من اتصالك وحاول مرة أخرى؛ لم يُخصم شيء من حسابك.',
    AppLanguage.es:
        '{0} no está disponible ahora. Revisa tu conexión e inténtalo de nuevo; no se te cobró nada.',
    AppLanguage.de:
        '{0} ist gerade nicht verfügbar. Prüfe deine Verbindung und versuche es erneut; es wurde nichts abgebucht.',
    AppLanguage.fr:
        '{0} n\'est pas disponible pour le moment. Vérifiez votre connexion et réessayez ; rien ne vous a été facturé.',
  },
  'smYouClosedThePurchaseNoProblemYour': {
    AppLanguage.fa: 'خرید رو بستی؛ اشکالی نداره، برنامه‌ات همون‌جوری می‌مونه.',
    AppLanguage.en:
        'You closed the purchase; no problem, your plan stays as it is.',
    AppLanguage.ar: 'أغلقت عملية الشراء؛ لا بأس، تبقى خطتك كما هي.',
    AppLanguage.es: 'Cerraste la compra; no pasa nada, tu plan sigue igual.',
    AppLanguage.de:
        'Du hast den Kauf geschlossen; kein Problem, dein Plan bleibt wie er ist.',
    AppLanguage.fr:
        'Vous avez fermé l\'achat ; pas de souci, votre formule reste inchangée.',
  },
  'smThePurchaseReceiptCouldNotBeVerified': {
    AppLanguage.fa:
        'رسید خرید تأیید نشد، پس پریمیوم فعال نشد. اگه مبلغی کم شده، «بازیابی خرید» رو بزن یا از {0} پیگیری کن.',
    AppLanguage.en:
        'The purchase receipt could not be verified, so Premium was not activated. If you were charged, tap Restore purchase or follow up via {0}.',
    AppLanguage.ar:
        'لم يتم التحقق من إيصال الشراء، فلم يُفعَّل بريميوم. إذا خُصم مبلغ، اضغط «استعادة الشراء» أو تابع عبر {0}.',
    AppLanguage.es:
        'No se pudo verificar el recibo, así que Premium no se activó. Si se te cobró, toca Restaurar compra o consúltalo en {0}.',
    AppLanguage.de:
        'Der Kaufbeleg konnte nicht geprüft werden, Premium wurde nicht aktiviert. Falls etwas abgebucht wurde, tippe auf Kauf wiederherstellen oder wende dich an {0}.',
    AppLanguage.fr:
        'Le reçu d\'achat n\'a pas pu être vérifié, Premium n\'a donc pas été activé. Si vous avez été facturé, touchez Restaurer l\'achat ou suivez cela via {0}.',
  },
  'smThePurchaseDidNotCompleteTryOnce': {
    AppLanguage.fa:
        'خرید کامل نشد. یه بار دیگه تلاش کن؛ اگه باز نشد، «بازیابی خرید» رو امتحان کن.',
    AppLanguage.en:
        'The purchase did not complete. Try once more; if it still fails, try Restore purchase.',
    AppLanguage.ar:
        'لم يكتمل الشراء. حاول مرة أخرى؛ وإذا لم ينجح، جرّب «استعادة الشراء».',
    AppLanguage.es:
        'La compra no se completó. Inténtalo otra vez; si sigue fallando, prueba Restaurar compra.',
    AppLanguage.de:
        'Der Kauf wurde nicht abgeschlossen. Versuche es noch einmal; falls es nicht klappt, probiere Kauf wiederherstellen.',
    AppLanguage.fr:
        'L\'achat n\'a pas abouti. Réessayez ; si cela échoue encore, essayez Restaurer l\'achat.',
  },
  'smYourPremiumIsActiveWelcomeToThe': {
    AppLanguage.fa: 'پریمیومت فعال شد. خوش اومدی به نسخهٔ کامل‌تر.',
    AppLanguage.en: 'Your Premium is active. Welcome to the fuller version.',
    AppLanguage.ar: 'بريميوم مفعّل لديك. مرحبًا بك في النسخة الأكمل.',
    AppLanguage.es:
        'Tu Premium está activo. Bienvenido a la versión más completa.',
    AppLanguage.de:
        'Dein Premium ist aktiv. Willkommen in der vollständigeren Version.',
    AppLanguage.fr:
        'Votre Premium est actif. Bienvenue dans la version plus complète.',
  },
  'smYourPurchaseWasFoundAndPremiumIs': {
    AppLanguage.fa: 'خریدت پیدا و پریمیوم فعال شد.',
    AppLanguage.en: 'Your purchase was found and Premium is active.',
    AppLanguage.ar: 'تم العثور على شرائك وفُعِّل بريميوم.',
    AppLanguage.es: 'Se encontró tu compra y Premium está activo.',
    AppLanguage.de: 'Dein Kauf wurde gefunden und Premium ist aktiv.',
    AppLanguage.fr: 'Votre achat a été retrouvé et Premium est actif.',
  },
  'smNoActivePurchaseWasFoundForThis': {
    AppLanguage.fa:
        'خرید فعالی برای این حساب {0} پیدا نشد. اگه با یه حساب دیگه خریدی، اول وارد همون حساب شو.',
    AppLanguage.en:
        'No active purchase was found for this {0} account. If you bought with another account, sign in to that one first.',
    AppLanguage.ar:
        'لم يُعثر على شراء نشط لحساب {0} هذا. إذا اشتريت بحساب آخر، سجّل الدخول إليه أولًا.',
    AppLanguage.es:
        'No se encontró una compra activa para esta cuenta de {0}. Si compraste con otra cuenta, inicia sesión primero en esa.',
    AppLanguage.de:
        'Für dieses {0}-Konto wurde kein aktiver Kauf gefunden. Falls du mit einem anderen Konto gekauft hast, melde dich zuerst dort an.',
    AppLanguage.fr:
        'Aucun achat actif trouvé pour ce compte {0}. Si vous avez acheté avec un autre compte, connectez-vous d\'abord à celui-ci.',
  },
  'smYourTrialWeekHasStartedAllOf': {
    AppLanguage.fa:
        'هفتهٔ آزمایشی‌ت شروع شد؛ تا {0} همهٔ پریمیوم بازه. هیچ پرداختی در کار نیست.',
    AppLanguage.en:
        'Your trial week has started; all of Premium is open until {0}. No payment involved.',
    AppLanguage.ar: 'بدأ أسبوع التجربة؛ بريميوم كله مفتوح حتى {0}. دون أي دفع.',
    AppLanguage.es:
        'Tu semana de prueba empezó; todo Premium está abierto hasta {0}. Sin ningún pago.',
    AppLanguage.de:
        'Deine Testwoche hat begonnen; Premium ist bis {0} komplett offen. Keine Zahlung nötig.',
    AppLanguage.fr:
        'Votre semaine d\'essai a commencé ; tout Premium est ouvert jusqu\'au {0}. Aucun paiement.',
  },
  'smLifeManagementPremium': {
    AppLanguage.fa: 'پریمیوم مدیریت زندگی',
    AppLanguage.en: 'Life Management Premium',
    AppLanguage.ar: 'بريميوم إدارة الحياة',
    AppLanguage.es: 'Premium de gestión de vida',
    AppLanguage.de: 'Premium für Lebensorganisation',
    AppLanguage.fr: 'Premium de gestion de vie',
  },
  'smConnectingTo': {
    AppLanguage.fa: 'در حال اتصال به {0}…',
    AppLanguage.en: 'Connecting to {0}…',
    AppLanguage.ar: 'جارٍ الاتصال بـ{0}…',
    AppLanguage.es: 'Conectando con {0}…',
    AppLanguage.de: 'Verbinde mit {0}…',
    AppLanguage.fr: 'Connexion à {0}…',
  },
  'smBuyWith': {
    AppLanguage.fa: 'خرید {0} با {1}',
    AppLanguage.en: 'Buy {0} with {1}',
    AppLanguage.ar: 'شراء {0} عبر {1}',
    AppLanguage.es: 'Comprar {0} con {1}',
    AppLanguage.de: '{0} mit {1} kaufen',
    AppLanguage.fr: 'Acheter {0} avec {1}',
  },
  'smNotNow': {
    AppLanguage.fa: 'فعلاً نه',
    AppLanguage.en: 'Not now',
    AppLanguage.ar: 'ليس الآن',
    AppLanguage.es: 'Ahora no',
    AppLanguage.de: 'Jetzt nicht',
    AppLanguage.fr: 'Pas maintenant',
  },
  'smRestorePurchase': {
    AppLanguage.fa: 'بازیابی خرید',
    AppLanguage.en: 'Restore purchase',
    AppLanguage.ar: 'استعادة الشراء',
    AppLanguage.es: 'Restaurar compra',
    AppLanguage.de: 'Kauf wiederherstellen',
    AppLanguage.fr: 'Restaurer l\'achat',
  },
  'smYearlyPlanSpecialOffer': {
    AppLanguage.fa: 'پلن سالانه، پیشنهاد ویژه',
    AppLanguage.en: 'Yearly plan, special offer',
    AppLanguage.ar: 'الخطة السنوية، عرض خاص',
    AppLanguage.es: 'Plan anual, oferta especial',
    AppLanguage.de: 'Jahresplan, Sonderangebot',
    AppLanguage.fr: 'Formule annuelle, offre spéciale',
  },
  'smDPremiumTrophy': {
    AppLanguage.fa: 'جام سه‌بعدی پریمیوم',
    AppLanguage.en: '3D Premium trophy',
    AppLanguage.ar: 'كأس بريميوم ثلاثي الأبعاد',
    AppLanguage.es: 'Trofeo Premium 3D',
    AppLanguage.de: '3D-Premium-Pokal',
    AppLanguage.fr: 'Trophée Premium 3D',
  },
  'smToman': {
    AppLanguage.fa: '{0} تومان',
    AppLanguage.en: '{0} Toman',
    AppLanguage.ar: '{0} تومان',
    AppLanguage.es: '{0} tomanes',
    AppLanguage.de: '{0} Toman',
    AppLanguage.fr: '{0} tomans',
  },
  'smPerYearTomanMonth': {
    AppLanguage.fa: 'در سال؛ ماهی {0} تومان',
    AppLanguage.en: 'per year; {0} Toman/month',
    AppLanguage.ar: 'سنويًا؛ {0} تومان شهريًا',
    AppLanguage.es: 'al año; {0} tomanes/mes',
    AppLanguage.de: 'pro Jahr; {0} Toman/Monat',
    AppLanguage.fr: 'par an ; {0} tomans/mois',
  },
  'smDBloomingPlantInAClayPot': {
    AppLanguage.fa: 'گیاه سه‌بعدی گل‌داده در گلدان سفالی',
    AppLanguage.en: '3D blooming plant in a clay pot',
    AppLanguage.ar: 'نبتة مزهرة ثلاثية الأبعاد في أصيص فخاري',
    AppLanguage.es: 'Planta florecida 3D en maceta de barro',
    AppLanguage.de: 'Blühende 3D-Pflanze im Tontopf',
    AppLanguage.fr: 'Plante fleurie 3D dans un pot en terre cuite',
  },
  'smChooseYourPlan': {
    AppLanguage.fa: 'پلنت رو انتخاب کن',
    AppLanguage.en: 'Choose your plan',
    AppLanguage.ar: 'اختر خطتك',
    AppLanguage.es: 'Elige tu plan',
    AppLanguage.de: 'Wähle deinen Plan',
    AppLanguage.fr: 'Choisissez votre formule',
  },
  'smYouAreAnEarlyUserLifetimePremium': {
    AppLanguage.fa:
        'تو از کاربرای قدیمی هستی؛ پریمیوم مادام‌العمر برای تو رایگانه و هیچ‌وقت ازت گرفته نمی‌شه. ممنون که از اول کنار ما بودی.',
    AppLanguage.en:
        'You are an early user; lifetime Premium is free for you and will never be taken away. Thank you for being with us from the start.',
    AppLanguage.ar:
        'أنت من المستخدمين الأوائل؛ بريميوم مدى الحياة مجاني لك ولن يُسحب منك أبدًا. شكرًا لوجودك معنا منذ البداية.',
    AppLanguage.es:
        'Eres un usuario veterano; Premium de por vida es gratis para ti y nunca te lo quitaremos. Gracias por estar desde el principio.',
    AppLanguage.de:
        'Du bist ein früher Nutzer; lebenslanges Premium ist für dich kostenlos und wird dir nie genommen. Danke, dass du von Anfang an dabei warst.',
    AppLanguage.fr:
        'Vous êtes un utilisateur de la première heure ; Premium à vie est gratuit pour vous et ne vous sera jamais retiré. Merci d\'être là depuis le début.',
  },
  'smPurchasesAreNotActiveInThisVersion2': {
    AppLanguage.fa:
        'خرید در این نسخه هنوز فعال نشده؛ قیمت‌ها همینه و {0} قبل از پرداخت، قیمت نهایی رو نشونت می‌ده.',
    AppLanguage.en:
        'Purchases are not active in this version yet; these are the prices and {0} shows the final price before payment.',
    AppLanguage.ar:
        'الشراء غير مفعّل في هذا الإصدار بعد؛ هذه هي الأسعار و{0} يعرض السعر النهائي قبل الدفع.',
    AppLanguage.es:
        'Las compras aún no están activas en esta versión; estos son los precios y {0} muestra el precio final antes de pagar.',
    AppLanguage.de:
        'Käufe sind in dieser Version noch nicht aktiv; dies sind die Preise und {0} zeigt den Endpreis vor der Zahlung.',
    AppLanguage.fr:
        'Les achats ne sont pas encore actifs dans cette version ; voici les prix et {0} affiche le prix final avant le paiement.',
  },
  'smHowDoesTheTrialWeekGo': {
    AppLanguage.fa: 'هفتهٔ آزمایشی چطور می‌گذره؟',
    AppLanguage.en: 'How does the trial week go?',
    AppLanguage.ar: 'كيف يمر أسبوع التجربة؟',
    AppLanguage.es: '¿Cómo va la semana de prueba?',
    AppLanguage.de: 'Wie läuft die Testwoche ab?',
    AppLanguage.fr: 'Comment se déroule la semaine d\'essai ?',
  },
  'smNoCardNoPaymentNoAutoRenewal': {
    AppLanguage.fa: 'بدون کارت، بدون پرداخت، بدون تمدید خودکار.',
    AppLanguage.en: 'No card, no payment, no auto-renewal.',
    AppLanguage.ar: 'بدون بطاقة، بدون دفع، بدون تجديد تلقائي.',
    AppLanguage.es: 'Sin tarjeta, sin pago, sin renovación automática.',
    AppLanguage.de:
        'Keine Karte, keine Zahlung, keine automatische Verlängerung.',
    AppLanguage.fr:
        'Sans carte, sans paiement, sans renouvellement automatique.',
  },
  'smStartTheFreeTrialWeekNoPayment': {
    AppLanguage.fa: 'شروع هفتهٔ آزمایشی رایگان، بدون پرداخت',
    AppLanguage.en: 'Start the free trial week, no payment',
    AppLanguage.ar: 'ابدأ أسبوع التجربة المجاني، دون دفع',
    AppLanguage.es: 'Empieza la semana de prueba gratuita, sin pago',
    AppLanguage.de: 'Kostenlose Testwoche starten, ohne Zahlung',
    AppLanguage.fr: 'Commencer la semaine d\'essai gratuite, sans paiement',
  },
  'smYourTrialWeekWasAlreadyUsedYour': {
    AppLanguage.fa:
        'هفتهٔ آزمایشی‌ت قبلاً استفاده شده؛ داده‌هات سر جاشونه و نسخهٔ رایگان همیشه مال توئه.',
    AppLanguage.en:
        'Your trial week was already used; your data is intact and the free version is always yours.',
    AppLanguage.ar:
        'استُخدم أسبوع التجربة من قبل؛ بياناتك كما هي والنسخة المجانية لك دائمًا.',
    AppLanguage.es:
        'Tu semana de prueba ya se usó; tus datos están intactos y la versión gratuita siempre es tuya.',
    AppLanguage.de:
        'Deine Testwoche wurde bereits genutzt; deine Daten bleiben und die kostenlose Version gehört dir immer.',
    AppLanguage.fr:
        'Votre semaine d\'essai a déjà été utilisée ; vos données sont intactes et la version gratuite reste à vous.',
  },
  'smWhatDoesPremiumUnlock': {
    AppLanguage.fa: 'با پریمیوم چی باز می‌شه؟',
    AppLanguage.en: 'What does Premium unlock?',
    AppLanguage.ar: 'ماذا يفتح بريميوم؟',
    AppLanguage.es: '¿Qué desbloquea Premium?',
    AppLanguage.de: 'Was schaltet Premium frei?',
    AppLanguage.fr: 'Que débloque Premium ?',
  },
  'smUntil': {
    AppLanguage.fa: ' تا {0}',
    AppLanguage.en: ' until {0}',
    AppLanguage.ar: ' حتى {0}',
    AppLanguage.es: ' hasta {0}',
    AppLanguage.de: ' bis {0}',
    AppLanguage.fr: ' jusqu\'au {0}',
  },
  'smYourTrialWeekIsActiveNoPayment': {
    AppLanguage.fa:
        'هفتهٔ آزمایشی‌ت فعاله{0}{1}؛ هیچ پرداختی خودبه‌خود انجام نمی‌شه.',
    AppLanguage.en:
        'Your trial week is active{0}{1}; no payment happens automatically.',
    AppLanguage.ar: 'أسبوع التجربة مفعّل{0}{1}؛ لا يحدث أي دفع تلقائيًا.',
    AppLanguage.es:
        'Tu semana de prueba está activa{0}{1}; no se realiza ningún pago automáticamente.',
    AppLanguage.de:
        'Deine Testwoche ist aktiv{0}{1}; es erfolgt keine automatische Zahlung.',
    AppLanguage.fr:
        'Votre semaine d\'essai est active{0}{1} ; aucun paiement automatique.',
  },
  'smYourSubscriptionIsActiveCancelOrRenew': {
    AppLanguage.fa: 'اشتراکت فعاله{0}. لغو یا تمدیدش از {1} انجام می‌شه.',
    AppLanguage.en:
        'Your subscription is active{0}. Cancel or renew it via {1}.',
    AppLanguage.ar: 'اشتراكك مفعّل{0}. الإلغاء أو التجديد عبر {1}.',
    AppLanguage.es:
        'Tu suscripción está activa{0}. Cancélala o renuévala en {1}.',
    AppLanguage.de: 'Dein Abo ist aktiv{0}. Kündigen oder verlängern über {1}.',
    AppLanguage.fr:
        'Votre abonnement est actif{0}. Annulation ou renouvellement via {1}.',
  },
  'smYourPremiumPassIsActiveItDoes': {
    AppLanguage.fa: 'گذرنامهٔ پریمیومت فعاله{0}؛ تمدید خودکار نداره.',
    AppLanguage.en: 'Your Premium pass is active{0}; it does not auto-renew.',
    AppLanguage.ar: 'تصريح بريميوم مفعّل لديك{0}؛ لا يتجدد تلقائيًا.',
    AppLanguage.es:
        'Tu pase Premium está activo{0}; no se renueva automáticamente.',
    AppLanguage.de:
        'Dein Premium-Pass ist aktiv{0}; er verlängert sich nicht automatisch.',
    AppLanguage.fr:
        'Votre pass Premium est actif{0} ; sans renouvellement automatique.',
  },
  'smYourPremiumIsActiveConnectToThe': {
    AppLanguage.fa:
        'پریمیومت فعاله؛ برای تأیید اشتراک یه بار به اینترنت وصل شو تا وضعیتت تازه بشه.',
    AppLanguage.en:
        'Your Premium is active; connect to the internet once to verify the subscription and refresh your status.',
    AppLanguage.ar:
        'بريميوم مفعّل لديك؛ اتصل بالإنترنت مرة للتحقق من الاشتراك وتحديث حالتك.',
    AppLanguage.es:
        'Tu Premium está activo; conéctate una vez a internet para verificar la suscripción y actualizar tu estado.',
    AppLanguage.de:
        'Dein Premium ist aktiv; verbinde dich einmal mit dem Internet, um das Abo zu prüfen und deinen Status zu aktualisieren.',
    AppLanguage.fr:
        'Votre Premium est actif ; connectez-vous une fois à Internet pour vérifier l\'abonnement et actualiser votre statut.',
  },
  'smYourPremiumIsActive': {
    AppLanguage.fa: 'پریمیومت فعاله.',
    AppLanguage.en: 'Your Premium is active.',
    AppLanguage.ar: 'بريميوم مفعّل لديك.',
    AppLanguage.es: 'Tu Premium está activo.',
    AppLanguage.de: 'Dein Premium ist aktiv.',
    AppLanguage.fr: 'Votre Premium est actif.',
  },
  'smPlan': {
    AppLanguage.fa: 'پلن {0}، {1}. {2}',
    AppLanguage.en: '{0} plan, {1}. {2}',
    AppLanguage.ar: 'خطة {0}، {1}. {2}',
    AppLanguage.es: 'Plan {0}, {1}. {2}',
    AppLanguage.de: '{0}-Plan, {1}. {2}',
    AppLanguage.fr: 'Formule {0}, {1}. {2}',
  },
  'smSpecialOffer': {
    AppLanguage.fa: 'پیشنهاد ویژه',
    AppLanguage.en: 'Special offer',
    AppLanguage.ar: 'عرض خاص',
    AppLanguage.es: 'Oferta especial',
    AppLanguage.de: 'Sonderangebot',
    AppLanguage.fr: 'Offre spéciale',
  },
  'smToday': {
    AppLanguage.fa: 'امروز، {0}',
    AppLanguage.en: 'Today, {0}',
    AppLanguage.ar: 'اليوم، {0}',
    AppLanguage.es: 'Hoy, {0}',
    AppLanguage.de: 'Heute, {0}',
    AppLanguage.fr: 'Aujourd\'hui, {0}',
  },
  'smAllOfPremiumOpensNoCardAnd': {
    AppLanguage.fa: 'همهٔ پریمیوم باز می‌شه، بدون کارت و پرداخت.',
    AppLanguage.en: 'All of Premium opens, no card and no payment.',
    AppLanguage.ar: 'يُفتح بريميوم كله، بدون بطاقة وبدون دفع.',
    AppLanguage.es: 'Todo Premium se abre, sin tarjeta ni pago.',
    AppLanguage.de: 'Premium wird komplett geöffnet, ohne Karte und Zahlung.',
    AppLanguage.fr: 'Tout Premium s\'ouvre, sans carte ni paiement.',
  },
  'smYouWillSeeAGentleReminderIn': {
    AppLanguage.fa: 'یه یادآور آروم داخل اپ می‌بینی.',
    AppLanguage.en: 'You will see a gentle reminder in the app.',
    AppLanguage.ar: 'سترى تذكيرًا لطيفًا داخل التطبيق.',
    AppLanguage.es: 'Verás un recordatorio suave en la app.',
    AppLanguage.de: 'Du siehst eine sanfte Erinnerung in der App.',
    AppLanguage.fr: 'Vous verrez un rappel discret dans l\'app.',
  },
  'smTheTrialEndsAndYouReturnTo': {
    AppLanguage.fa:
        'آزمایشی تموم می‌شه و برمی‌گردی به رایگان؛ چیزی کم نمی‌شه و داده‌ات سر جاشه.',
    AppLanguage.en:
        'The trial ends and you return to free; nothing is charged and your data stays.',
    AppLanguage.ar:
        'تنتهي التجربة وتعود إلى المجاني؛ لا يُخصم شيء وتبقى بياناتك.',
    AppLanguage.es:
        'La prueba termina y vuelves a la versión gratuita; no se cobra nada y tus datos se quedan.',
    AppLanguage.de:
        'Die Testphase endet und du kehrst zur kostenlosen Version zurück; nichts wird abgebucht und deine Daten bleiben.',
    AppLanguage.fr:
        'L\'essai se termine et vous revenez au gratuit ; rien n\'est facturé et vos données restent.',
  },
  'smTrialWeekSchedule': {
    AppLanguage.fa: 'برنامهٔ هفتهٔ آزمایشی',
    AppLanguage.en: 'Trial week schedule',
    AppLanguage.ar: 'جدول أسبوع التجربة',
    AppLanguage.es: 'Programa de la semana de prueba',
    AppLanguage.de: 'Ablauf der Testwoche',
    AppLanguage.fr: 'Programme de la semaine d\'essai',
  },
  'smStep': {
    AppLanguage.fa: 'مرحلهٔ {0}',
    AppLanguage.en: 'Step {0}',
    AppLanguage.ar: 'الخطوة {0}',
    AppLanguage.es: 'Paso {0}',
    AppLanguage.de: 'Schritt {0}',
    AppLanguage.fr: 'Étape {0}',
  },
  'smYourDataStaysOnYourOwnPhone': {
    AppLanguage.fa:
        'داده‌ت روی گوشی خودت می‌مونه؛ با پایان اشتراک چیزی حذف یا قفل نمی‌شه.',
    AppLanguage.en:
        'Your data stays on your own phone; when the subscription ends nothing is deleted or locked.',
    AppLanguage.ar:
        'تبقى بياناتك على هاتفك؛ عند انتهاء الاشتراك لا يُحذف ولا يُقفل شيء.',
    AppLanguage.es:
        'Tus datos se quedan en tu teléfono; al terminar la suscripción nada se borra ni se bloquea.',
    AppLanguage.de:
        'Deine Daten bleiben auf deinem Handy; wenn das Abo endet, wird nichts gelöscht oder gesperrt.',
    AppLanguage.fr:
        'Vos données restent sur votre téléphone ; à la fin de l\'abonnement, rien n\'est supprimé ni verrouillé.',
  },
  'smHandlesThePaymentTheAppNeverSees': {
    AppLanguage.fa: 'پرداخت رو {0} انجام می‌ده؛ اپ اطلاعات کارتت رو نمی‌بینه.',
    AppLanguage.en:
        '{0} handles the payment; the app never sees your card details.',
    AppLanguage.ar: 'الدفع عبر {0}؛ التطبيق لا يرى بيانات بطاقتك.',
    AppLanguage.es:
        '{0} procesa el pago; la app nunca ve los datos de tu tarjeta.',
    AppLanguage.de:
        '{0} wickelt die Zahlung ab; die App sieht deine Kartendaten nie.',
    AppLanguage.fr:
        '{0} traite le paiement ; l\'app ne voit jamais les données de votre carte.',
  },
  'smInternetIsOnlyNeededForPurchaseAnd': {
    AppLanguage.fa: 'اینترنت فقط برای پرداخت و بازیابی خریده.',
    AppLanguage.en: 'Internet is only needed for purchase and restore.',
    AppLanguage.ar: 'الإنترنت لازم فقط للشراء والاستعادة.',
    AppLanguage.es: 'Internet solo hace falta para comprar y restaurar.',
    AppLanguage.de:
        'Internet wird nur für Kauf und Wiederherstellung gebraucht.',
    AppLanguage.fr:
        'Internet n\'est nécessaire que pour l\'achat et la restauration.',
  },
  'smNoLimits': {
    AppLanguage.fa: 'بدون سقف',
    AppLanguage.en: 'No limits',
    AppLanguage.ar: 'بدون حدود',
    AppLanguage.es: 'Sin límites',
    AppLanguage.de: 'Ohne Grenzen',
    AppLanguage.fr: 'Sans limites',
  },
  'smUnlimitedPlantsAndGoalsAllHealthLearning': {
    AppLanguage.fa: 'گیاه و هدف نامحدود؛ همهٔ بخش‌های سلامت، یادگیری و ترک.',
    AppLanguage.en:
        'Unlimited plants and goals; all health, learning and quit sections.',
    AppLanguage.ar: 'نباتات وأهداف بلا حدود؛ كل أقسام الصحة والتعلم والإقلاع.',
    AppLanguage.es:
        'Plantas y metas ilimitadas; todas las secciones de salud, aprendizaje y dejar hábitos.',
    AppLanguage.de:
        'Unbegrenzte Pflanzen und Ziele; alle Bereiche Gesundheit, Lernen und Aufhören.',
    AppLanguage.fr:
        'Plantes et objectifs illimités ; toutes les sections santé, apprentissage et sevrage.',
  },
  'smWeeklyReportAndAdvancedCoach': {
    AppLanguage.fa: 'گزارش هفتگی و مربی پیشرفته',
    AppLanguage.en: 'Weekly report and advanced coach',
    AppLanguage.ar: 'التقرير الأسبوعي والمدرب المتقدم',
    AppLanguage.es: 'Informe semanal y entrenador avanzado',
    AppLanguage.de: 'Wochenbericht und erweiterter Coach',
    AppLanguage.fr: 'Rapport hebdomadaire et coach avancé',
  },
  'smDeeperTrendsAndInsightsFromYourOwn': {
    AppLanguage.fa:
        'روندها و بینش‌های عمیق‌تر از داده‌های خودت، روی همین گوشی.',
    AppLanguage.en:
        'Deeper trends and insights from your own data, on this phone.',
    AppLanguage.ar: 'اتجاهات ورؤى أعمق من بياناتك، على هذا الهاتف.',
    AppLanguage.es:
        'Tendencias e ideas más profundas de tus propios datos, en este teléfono.',
    AppLanguage.de:
        'Tiefere Trends und Einblicke aus deinen eigenen Daten, auf diesem Handy.',
    AppLanguage.fr:
        'Tendances et analyses plus profondes de vos propres données, sur ce téléphone.',
  },
  'smEncryptedAutoBackupAndAppLock': {
    AppLanguage.fa: 'پشتیبان خودکار رمزدار و قفل برنامه',
    AppLanguage.en: 'Encrypted auto-backup and app lock',
    AppLanguage.ar: 'النسخ الاحتياطي التلقائي المشفر وقفل التطبيق',
    AppLanguage.es: 'Copia automática cifrada y bloqueo de la app',
    AppLanguage.de: 'Verschlüsseltes Auto-Backup und App-Sperre',
    AppLanguage.fr: 'Sauvegarde automatique chiffrée et verrouillage de l\'app',
  },
  'smDailyEncryptedBackupHomeWidgetAndFull': {
    AppLanguage.fa: 'بکاپ روزانهٔ رمزدار، ویجت خانه و قفل کل اپ با اثر انگشت.',
    AppLanguage.en:
        'Daily encrypted backup, home widget and full app lock with fingerprint.',
    AppLanguage.ar:
        'نسخة مشفرة يومية، ويدجت الشاشة الرئيسية وقفل كامل للتطبيق بالبصمة.',
    AppLanguage.es:
        'Copia cifrada diaria, widget de inicio y bloqueo total de la app con huella.',
    AppLanguage.de:
        'Tägliches verschlüsseltes Backup, Home-Widget und vollständige App-Sperre mit Fingerabdruck.',
    AppLanguage.fr:
        'Sauvegarde chiffrée quotidienne, widget d\'accueil et verrouillage complet de l\'app par empreinte.',
  },
  'smYourPlanIsGettingMoreComplete': {
    AppLanguage.fa: 'برنامه‌ات داره کامل‌تر می‌شه',
    AppLanguage.en: 'Your plan is getting more complete',
    AppLanguage.ar: 'خطتك تزداد اكتمالًا',
    AppLanguage.es: 'Tu plan se está completando',
    AppLanguage.de: 'Dein Plan wird vollständiger',
    AppLanguage.fr: 'Votre plan devient plus complet',
  },
  'smWantAnotherPeak': {
    AppLanguage.fa: 'یه قلهٔ دیگه هم می‌خوای؟',
    AppLanguage.en: 'Want another peak?',
    AppLanguage.ar: 'هل تريد قمة أخرى؟',
    AppLanguage.es: '¿Quieres otra cima?',
    AppLanguage.de: 'Noch einen Gipfel?',
    AppLanguage.fr: 'Un autre sommet ?',
  },
  'smYourWeeklyLifeReport': {
    AppLanguage.fa: 'گزارش هفتگی زندگی‌ات',
    AppLanguage.en: 'Your weekly life report',
    AppLanguage.ar: 'تقرير حياتك الأسبوعي',
    AppLanguage.es: 'Tu informe semanal de vida',
    AppLanguage.de: 'Dein wöchentlicher Lebensbericht',
    AppLanguage.fr: 'Votre rapport de vie hebdomadaire',
  },
  'smADeeperCoach': {
    AppLanguage.fa: 'مربی عمیق‌تر',
    AppLanguage.en: 'A deeper coach',
    AppLanguage.ar: 'مدرب أعمق',
    AppLanguage.es: 'Un entrenador más profundo',
    AppLanguage.de: 'Ein tieferer Coach',
    AppLanguage.fr: 'Un coach plus approfondi',
  },
  'smEncryptedAutoBackup': {
    AppLanguage.fa: 'پشتیبان خودکار رمزدار',
    AppLanguage.en: 'Encrypted auto-backup',
    AppLanguage.ar: 'النسخ الاحتياطي التلقائي المشفر',
    AppLanguage.es: 'Copia automática cifrada',
    AppLanguage.de: 'Verschlüsseltes Auto-Backup',
    AppLanguage.fr: 'Sauvegarde automatique chiffrée',
  },
  'smExtraThemes': {
    AppLanguage.fa: 'تم‌های اضافه',
    AppLanguage.en: 'Extra themes',
    AppLanguage.ar: 'سمات إضافية',
    AppLanguage.es: 'Temas extra',
    AppLanguage.de: 'Zusätzliche Themes',
    AppLanguage.fr: 'Thèmes supplémentaires',
  },
  'smHomeScreenWidget': {
    AppLanguage.fa: 'ویجت روی صفحهٔ اصلی',
    AppLanguage.en: 'Home-screen widget',
    AppLanguage.ar: 'ويدجت الشاشة الرئيسية',
    AppLanguage.es: 'Widget de pantalla de inicio',
    AppLanguage.de: 'Widget auf dem Startbildschirm',
    AppLanguage.fr: 'Widget sur l\'écran d\'accueil',
  },
  'smFullAppLock': {
    AppLanguage.fa: 'قفل کل برنامه',
    AppLanguage.en: 'Full app lock',
    AppLanguage.ar: 'قفل التطبيق بالكامل',
    AppLanguage.es: 'Bloqueo total de la app',
    AppLanguage.de: 'Vollständige App-Sperre',
    AppLanguage.fr: 'Verrouillage complet de l\'app',
  },
  'smMorePaths': {
    AppLanguage.fa: 'مسیرهای بیشتر',
    AppLanguage.en: 'More paths',
    AppLanguage.ar: 'مسارات أكثر',
    AppLanguage.es: 'Más caminos',
    AppLanguage.de: 'Mehr Wege',
    AppLanguage.fr: 'Plus de parcours',
  },
  'smTrialWeekEnded': {
    AppLanguage.fa: 'هفتهٔ آزمایشی تموم شد',
    AppLanguage.en: 'Trial week ended',
    AppLanguage.ar: 'انتهى أسبوع التجربة',
    AppLanguage.es: 'La semana de prueba terminó',
    AppLanguage.de: 'Testwoche beendet',
    AppLanguage.fr: 'Semaine d\'essai terminée',
  },
  'smTheFreeVersionHasUpToActive': {
    AppLanguage.fa:
        'نسخهٔ رایگان تا ۵ گیاه فعال داره. با پریمیوم هر چند تا گیاه که بخوای می‌کاری؛ گیاه‌های فعلی‌ت سر جاشونن.',
    AppLanguage.en:
        'The free version has up to 5 active plants. With Premium you plant as many as you like; your current plants stay.',
    AppLanguage.ar:
        'النسخة المجانية فيها حتى ٥ نباتات نشطة. مع بريميوم تزرع ما تشاء؛ نباتاتك الحالية تبقى.',
    AppLanguage.es:
        'La versión gratuita tiene hasta 5 plantas activas. Con Premium plantas las que quieras; tus plantas actuales se quedan.',
    AppLanguage.de:
        'Die kostenlose Version hat bis zu 5 aktive Pflanzen. Mit Premium pflanzt du so viele du willst; deine bisherigen Pflanzen bleiben.',
    AppLanguage.fr:
        'La version gratuite compte jusqu\'à 5 plantes actives. Avec Premium, plantez-en autant que vous voulez ; vos plantes actuelles restent.',
  },
  'smTheFreeVersionHasOneActiveGoal': {
    AppLanguage.fa:
        'نسخهٔ رایگان یه هدف فعال داره. با پریمیوم هر چند تا قله که بخوای هم‌زمان جلوت می‌ذاری.',
    AppLanguage.en:
        'The free version has one active goal. With Premium you set as many peaks ahead as you like at once.',
    AppLanguage.ar:
        'النسخة المجانية فيها هدف نشط واحد. مع بريميوم تضع قممًا بقدر ما تشاء في وقت واحد.',
    AppLanguage.es:
        'La versión gratuita tiene una meta activa. Con Premium pones todas las cimas que quieras a la vez.',
    AppLanguage.de:
        'Die kostenlose Version hat ein aktives Ziel. Mit Premium stellst du so viele Gipfel gleichzeitig auf, wie du willst.',
    AppLanguage.fr:
        'La version gratuite compte un objectif actif. Avec Premium, placez autant de sommets que vous voulez en même temps.',
  },
  'smTheWeekSTrendMoodAndA': {
    AppLanguage.fa:
        'روند هفته، حال‌وهوا و یه بینش روشن از عددهای واقعی خودت؛ قابل ذخیره به‌صورت تصویر.',
    AppLanguage.en:
        'The week\'s trend, mood and a clear insight from your real numbers; savable as an image.',
    AppLanguage.ar:
        'اتجاه الأسبوع والمزاج ورؤية واضحة من أرقامك الحقيقية؛ قابلة للحفظ كصورة.',
    AppLanguage.es:
        'La tendencia de la semana, el ánimo y una idea clara de tus números reales; guardable como imagen.',
    AppLanguage.de:
        'Wochentrend, Stimmung und eine klare Einsicht aus deinen echten Zahlen; als Bild speicherbar.',
    AppLanguage.fr:
        'Tendance de la semaine, humeur et analyse claire de vos vrais chiffres ; enregistrable en image.',
  },
  'smSeeTheCoachSpecialistsAndPatternsAcross': {
    AppLanguage.fa:
        'متخصص‌های مربی و الگوهای بین بخش‌های باغت رو می‌بینی. پیشنهاد روزانهٔ مربی همیشه رایگانه.',
    AppLanguage.en:
        'See the coach specialists and patterns across your garden sections. The daily coach tip is always free.',
    AppLanguage.ar:
        'ترى مختصي المدرب والأنماط بين أقسام حديقتك. نصيحة المدرب اليومية مجانية دائمًا.',
    AppLanguage.es:
        'Ves a los especialistas del entrenador y patrones entre secciones de tu jardín. El consejo diario siempre es gratis.',
    AppLanguage.de:
        'Sieh die Coach-Spezialisten und Muster über deine Gartenbereiche. Der tägliche Coach-Tipp ist immer kostenlos.',
    AppLanguage.fr:
        'Découvrez les spécialistes du coach et les schémas entre sections de votre jardin. Le conseil quotidien du coach reste gratuit.',
  },
  'smAnAutomaticEncryptedCopyEveryDayOn': {
    AppLanguage.fa:
        'هر روز یه نسخهٔ رمزدار خودکار روی همین گوشی. پشتیبان دستی رمزدار همیشه رایگانه.',
    AppLanguage.en:
        'An automatic encrypted copy every day on this phone. Manual encrypted backup is always free.',
    AppLanguage.ar:
        'نسخة مشفرة تلقائية كل يوم على هذا الهاتف. النسخ اليدوي المشفر مجاني دائمًا.',
    AppLanguage.es:
        'Una copia cifrada automática cada día en este teléfono. La copia manual cifrada siempre es gratis.',
    AppLanguage.de:
        'Jeden Tag eine automatische verschlüsselte Kopie auf diesem Handy. Manuelles verschlüsseltes Backup ist immer kostenlos.',
    AppLanguage.fr:
        'Une copie chiffrée automatique chaque jour sur ce téléphone. La sauvegarde manuelle chiffrée reste gratuite.',
  },
  'smExtraLooksForYourGardenTheMain': {
    AppLanguage.fa:
        'ظاهرهای اضافه برای باغت. تم روشن و تیرهٔ اصلی همیشه کامل و رایگانه.',
    AppLanguage.en:
        'Extra looks for your garden. The main light and dark themes are always complete and free.',
    AppLanguage.ar:
        'مظاهر إضافية لحديقتك. السمتان الفاتحة والداكنة الأساسيتان كاملتان ومجانيتان دائمًا.',
    AppLanguage.es:
        'Aspectos extra para tu jardín. Los temas claro y oscuro principales siempre son completos y gratis.',
    AppLanguage.de:
        'Zusätzliche Looks für deinen Garten. Die hellen und dunklen Hauptthemes sind immer vollständig und kostenlos.',
    AppLanguage.fr:
        'Des apparences supplémentaires pour votre jardin. Les thèmes clair et sombre principaux restent complets et gratuits.',
  },
  'smSeeTodaySTasksAndThirstyPlants': {
    AppLanguage.fa:
        'کارهای امروز و گیاه‌های تشنه رو بدون باز کردن اپ، روی صفحهٔ اصلی گوشی ببین.',
    AppLanguage.en:
        'See today\'s tasks and thirsty plants on your home screen without opening the app.',
    AppLanguage.ar:
        'شاهد مهام اليوم والنباتات العطشى على الشاشة الرئيسية دون فتح التطبيق.',
    AppLanguage.es:
        'Ve las tareas de hoy y las plantas sedientas en tu pantalla de inicio sin abrir la app.',
    AppLanguage.de:
        'Sieh die heutigen Aufgaben und durstigen Pflanzen auf dem Startbildschirm, ohne die App zu öffnen.',
    AppLanguage.fr:
        'Voyez les tâches du jour et les plantes assoiffées sur l\'écran d\'accueil sans ouvrir l\'app.',
  },
  'smTheWholeGardenLocksWithPinAnd': {
    AppLanguage.fa:
        'کل باغ با رمز و اثر انگشت قفل می‌شه. اگه قفلت الان فعاله، با پایان اشتراک هم خاموش نمی‌شه.',
    AppLanguage.en:
        'The whole garden locks with PIN and fingerprint. If your lock is active now, it will not turn off when the subscription ends.',
    AppLanguage.ar:
        'تُقفل الحديقة كلها بالرمز والبصمة. إذا كان قفلك مفعّلًا الآن، لن ينطفئ عند انتهاء الاشتراك.',
    AppLanguage.es:
        'Todo el jardín se bloquea con PIN y huella. Si tu bloqueo está activo ahora, no se apagará al terminar la suscripción.',
    AppLanguage.de:
        'Der ganze Garten wird mit PIN und Fingerabdruck gesperrt. Ist deine Sperre jetzt aktiv, schaltet sie sich bei Abo-Ende nicht ab.',
    AppLanguage.fr:
        'Tout le jardin se verrouille par code et empreinte. Si votre verrou est actif, il ne s\'éteindra pas à la fin de l\'abonnement.',
  },
  'smYourFirstChallengeIsFreeAndIts': {
    AppLanguage.fa:
        'اولین چالشت رایگانه و مسیرش سر جاش می‌مونه. با پریمیوم همهٔ مسیرهای باغ رو هر وقت خواستی شروع می‌کنی.',
    AppLanguage.en:
        'Your first challenge is free and its path stays. With Premium you start every garden path whenever you like.',
    AppLanguage.ar:
        'تحديك الأول مجاني ومساره يبقى. مع بريميوم تبدأ كل مسارات الحديقة متى تشاء.',
    AppLanguage.es:
        'Tu primer reto es gratis y su camino se queda. Con Premium empiezas cada camino del jardín cuando quieras.',
    AppLanguage.de:
        'Deine erste Challenge ist kostenlos und ihr Weg bleibt. Mit Premium startest du jeden Gartenweg, wann du willst.',
    AppLanguage.fr:
        'Votre premier défi est gratuit et son parcours reste. Avec Premium, lancez chaque parcours du jardin quand vous voulez.',
  },
  'smMoreDepthAndEaseForYourGarden': {
    AppLanguage.fa: 'عمق و راحتی بیشتر برای باغت؛ هستهٔ روزانه همیشه رایگانه.',
    AppLanguage.en:
        'More depth and ease for your garden; the daily core is always free.',
    AppLanguage.ar: 'عمق وراحة أكثر لحديقتك؛ الأساس اليومي مجاني دائمًا.',
    AppLanguage.es:
        'Más profundidad y comodidad para tu jardín; el núcleo diario siempre es gratis.',
    AppLanguage.de:
        'Mehr Tiefe und Komfort für deinen Garten; der tägliche Kern ist immer kostenlos.',
    AppLanguage.fr:
        'Plus de profondeur et de confort pour votre jardin ; le cœur quotidien reste gratuit.',
  },
  'smYourDataIsIntactAndNothingWas': {
    AppLanguage.fa:
        'داده‌هات سر جاشونه و چیزی قفل یا حذف نشده. اگه دوست داشتی، پریمیوم رو ادامه بده.',
    AppLanguage.en:
        'Your data is intact and nothing was locked or deleted. Continue Premium if you like.',
    AppLanguage.ar:
        'بياناتك كما هي ولم يُقفل أو يُحذف شيء. تابع بريميوم إن أحببت.',
    AppLanguage.es:
        'Tus datos están intactos y nada se bloqueó ni se borró. Continúa con Premium si quieres.',
    AppLanguage.de:
        'Deine Daten sind intakt, nichts wurde gesperrt oder gelöscht. Fahre mit Premium fort, wenn du magst.',
    AppLanguage.fr:
        'Vos données sont intactes, rien n\'a été verrouillé ni supprimé. Continuez Premium si vous le souhaitez.',
  },
  'smThisSectionIsPremium': {
    AppLanguage.fa: '{0}. این بخش پریمیومه.',
    AppLanguage.en: '{0}. This section is Premium.',
    AppLanguage.ar: '{0}. هذا القسم بريميوم.',
    AppLanguage.es: '{0}. Esta sección es Premium.',
    AppLanguage.de: '{0}. Dieser Bereich ist Premium.',
    AppLanguage.fr: '{0}. Cette section est Premium.',
  },
  'smPremiumSection': {
    AppLanguage.fa: 'بخش پریمیوم',
    AppLanguage.en: 'Premium section',
    AppLanguage.ar: 'قسم بريميوم',
    AppLanguage.es: 'Sección Premium',
    AppLanguage.de: 'Premium-Bereich',
    AppLanguage.fr: 'Section Premium',
  },
  'smPremiumLock': {
    AppLanguage.fa: 'قفل پریمیوم',
    AppLanguage.en: 'Premium lock',
    AppLanguage.ar: 'قفل بريميوم',
    AppLanguage.es: 'Bloqueo Premium',
    AppLanguage.de: 'Premium-Sperre',
    AppLanguage.fr: 'Verrou Premium',
  },
  'smSeePremiumAndTheTrialWeek': {
    AppLanguage.fa: 'دیدن پریمیوم و هفتهٔ آزمایشی',
    AppLanguage.en: 'See Premium and the trial week',
    AppLanguage.ar: 'شاهد بريميوم وأسبوع التجربة',
    AppLanguage.es: 'Ver Premium y la semana de prueba',
    AppLanguage.de: 'Premium und Testwoche ansehen',
    AppLanguage.fr: 'Voir Premium et la semaine d\'essai',
  },
  'smLifetimePremiumAGiftFromTheApp': {
    AppLanguage.fa: 'پریمیوم مادام‌العمر، هدیهٔ برنامه',
    AppLanguage.en: 'Lifetime Premium, a gift from the app',
    AppLanguage.ar: 'بريميوم مدى الحياة، هدية التطبيق',
    AppLanguage.es: 'Premium de por vida, regalo de la app',
    AppLanguage.de: 'Lebenslanges Premium, Geschenk der App',
    AppLanguage.fr: 'Premium à vie, cadeau de l\'app',
  },
  'smFreeVersion': {
    AppLanguage.fa: 'نسخهٔ رایگان',
    AppLanguage.en: 'Free version',
    AppLanguage.ar: 'النسخة المجانية',
    AppLanguage.es: 'Versión gratuita',
    AppLanguage.de: 'Kostenlose Version',
    AppLanguage.fr: 'Version gratuite',
  },
  'smPremiumTrialWeek': {
    AppLanguage.fa: 'هفتهٔ آزمایشی پریمیوم',
    AppLanguage.en: 'Premium trial week',
    AppLanguage.ar: 'أسبوع تجربة بريميوم',
    AppLanguage.es: 'Semana de prueba Premium',
    AppLanguage.de: 'Premium-Testwoche',
    AppLanguage.fr: 'Semaine d\'essai Premium',
  },
  'smPremiumSubscriptionActive': {
    AppLanguage.fa: 'اشتراک پریمیوم فعاله',
    AppLanguage.en: 'Premium subscription active',
    AppLanguage.ar: 'اشتراك بريميوم مفعّل',
    AppLanguage.es: 'Suscripción Premium activa',
    AppLanguage.de: 'Premium-Abo aktiv',
    AppLanguage.fr: 'Abonnement Premium actif',
  },
  'smPremiumPassActive': {
    AppLanguage.fa: 'گذرنامهٔ پریمیوم فعاله',
    AppLanguage.en: 'Premium pass active',
    AppLanguage.ar: 'تصريح بريميوم مفعّل',
    AppLanguage.es: 'Pase Premium activo',
    AppLanguage.de: 'Premium-Pass aktiv',
    AppLanguage.fr: 'Pass Premium actif',
  },
  'smLifetimePremium': {
    AppLanguage.fa: 'پریمیوم مادام‌العمر',
    AppLanguage.en: 'Lifetime Premium',
    AppLanguage.ar: 'بريميوم مدى الحياة',
    AppLanguage.es: 'Premium de por vida',
    AppLanguage.de: 'Lebenslanges Premium',
    AppLanguage.fr: 'Premium à vie',
  },
  'smPremiumActive': {
    AppLanguage.fa: 'پریمیوم فعاله',
    AppLanguage.en: 'Premium active',
    AppLanguage.ar: 'بريميوم مفعّل',
    AppLanguage.es: 'Premium activo',
    AppLanguage.de: 'Premium aktiv',
    AppLanguage.fr: 'Premium actif',
  },
  'smAllOfPremiumIsFreeForever': {
    AppLanguage.fa: 'همهٔ پریمیوم برای همیشه رایگانه.',
    AppLanguage.en: 'All of Premium is free forever.',
    AppLanguage.ar: 'بريميوم كله مجاني للأبد.',
    AppLanguage.es: 'Todo Premium es gratis para siempre.',
    AppLanguage.de: 'Premium ist komplett für immer kostenlos.',
    AppLanguage.fr: 'Tout Premium est gratuit pour toujours.',
  },
  'smTheDailyCoreIsFree': {
    AppLanguage.fa: 'هستهٔ روزانه رایگانه.',
    AppLanguage.en: 'The daily core is free.',
    AppLanguage.ar: 'الأساس اليومي مجاني.',
    AppLanguage.es: 'El núcleo diario es gratis.',
    AppLanguage.de: 'Der tägliche Kern ist kostenlos.',
    AppLanguage.fr: 'Le cœur quotidien est gratuit.',
  },
  'smTheDailyCoreIsFreeYourData': {
    AppLanguage.fa: 'هستهٔ روزانه رایگانه؛ داده‌ت قفل نمی‌شه.',
    AppLanguage.en: 'The daily core is free; your data is not locked.',
    AppLanguage.ar: 'الأساس اليومي مجاني؛ بياناتك ليست مقفلة.',
    AppLanguage.es:
        'El núcleo diario es gratis; tus datos no están bloqueados.',
    AppLanguage.de:
        'Der tägliche Kern ist kostenlos; deine Daten sind nicht gesperrt.',
    AppLanguage.fr:
        'Le cœur quotidien est gratuit ; vos données ne sont pas verrouillées.',
  },
  'smLeft': {
    AppLanguage.fa: '؛ {0} مونده',
    AppLanguage.en: '; {0} left',
    AppLanguage.ar: '؛ تبقّى {0}',
    AppLanguage.es: '; quedan {0}',
    AppLanguage.de: '; noch {0}',
    AppLanguage.fr: ' ; plus que {0}',
  },
  'smAllOfPremiumIsOpen': {
    AppLanguage.fa: 'همهٔ پریمیوم بازه{0}{1}.',
    AppLanguage.en: 'All of Premium is open{0}{1}.',
    AppLanguage.ar: 'بريميوم كله مفتوح{0}{1}.',
    AppLanguage.es: 'Todo Premium está abierto{0}{1}.',
    AppLanguage.de: 'Premium ist komplett offen{0}{1}.',
    AppLanguage.fr: 'Tout Premium est ouvert{0}{1}.',
  },
  'smRenewalAndCancellationHappenInTheStore': {
    AppLanguage.fa: 'تمدید و لغوش از فروشگاه انجام می‌شه{0}.',
    AppLanguage.en: 'Renewal and cancellation happen in the store{0}.',
    AppLanguage.ar: 'التجديد والإلغاء من المتجر{0}.',
    AppLanguage.es: 'La renovación y cancelación se hacen en la tienda{0}.',
    AppLanguage.de: 'Verlängerung und Kündigung erfolgen im Store{0}.',
    AppLanguage.fr: 'Renouvellement et annulation via la boutique{0}.',
  },
  'smNoAutoRenewalBuyAgainWheneverYou': {
    AppLanguage.fa: 'تمدید خودکار نداره{0}؛ هر وقت خواستی دوباره می‌خری.',
    AppLanguage.en: 'No auto-renewal{0}; buy again whenever you like.',
    AppLanguage.ar: 'بدون تجديد تلقائي{0}؛ اشترِ مجددًا متى تشاء.',
    AppLanguage.es:
        'Sin renovación automática{0}; compra de nuevo cuando quieras.',
    AppLanguage.de:
        'Keine automatische Verlängerung{0}; kaufe erneut, wann du willst.',
    AppLanguage.fr:
        'Sans renouvellement automatique{0} ; rachetez quand vous voulez.',
  },
  'smConnectToTheInternetOnceToVerify': {
    AppLanguage.fa:
        'برای تأیید اشتراک یه بار به اینترنت وصل شو تا وضعیتت تازه بشه؛ فعلاً همه‌چیز بازه.',
    AppLanguage.en:
        'Connect to the internet once to verify the subscription and refresh your status; for now everything is open.',
    AppLanguage.ar:
        'اتصل بالإنترنت مرة للتحقق من الاشتراك وتحديث حالتك؛ حاليًا كل شيء مفتوح.',
    AppLanguage.es:
        'Conéctate una vez a internet para verificar la suscripción y actualizar tu estado; por ahora todo está abierto.',
    AppLanguage.de:
        'Verbinde dich einmal mit dem Internet, um das Abo zu prüfen und deinen Status zu aktualisieren; vorerst ist alles offen.',
    AppLanguage.fr:
        'Connectez-vous une fois à Internet pour vérifier l\'abonnement et actualiser votre statut ; pour l\'instant tout est ouvert.',
  },
  'smPremiumStatus': {
    AppLanguage.fa: 'وضعیت پریمیوم',
    AppLanguage.en: 'Premium status',
    AppLanguage.ar: 'حالة بريميوم',
    AppLanguage.es: 'Estado de Premium',
    AppLanguage.de: 'Premium-Status',
    AppLanguage.fr: 'Statut Premium',
  },
  'smStartTheFreeTrialWeek': {
    AppLanguage.fa: 'شروع هفتهٔ آزمایشی رایگان',
    AppLanguage.en: 'Start the free trial week',
    AppLanguage.ar: 'ابدأ أسبوع التجربة المجاني',
    AppLanguage.es: 'Empieza la semana de prueba gratuita',
    AppLanguage.de: 'Kostenlose Testwoche starten',
    AppLanguage.fr: 'Commencer la semaine d\'essai gratuite',
  },
  'smDaysNoPaymentUntil': {
    AppLanguage.fa: '۷ روز، بدون پرداخت؛ تا {0}.',
    AppLanguage.en: '7 days, no payment; until {0}.',
    AppLanguage.ar: '٧ أيام، بدون دفع؛ حتى {0}.',
    AppLanguage.es: '7 días, sin pago; hasta {0}.',
    AppLanguage.de: '7 Tage, keine Zahlung; bis {0}.',
    AppLanguage.fr: '7 jours, sans paiement ; jusqu\'au {0}.',
  },
  'smYourTrialWeekHasStartedTheWhole': {
    AppLanguage.fa: 'هفتهٔ آزمایشی‌ت شروع شد؛ همهٔ برنامه بازه.',
    AppLanguage.en: 'Your trial week has started; the whole app is open.',
    AppLanguage.ar: 'بدأ أسبوع التجربة؛ التطبيق كله مفتوح.',
    AppLanguage.es: 'Tu semana de prueba empezó; toda la app está abierta.',
    AppLanguage.de: 'Deine Testwoche hat begonnen; die ganze App ist offen.',
    AppLanguage.fr:
        'Votre semaine d\'essai a commencé ; toute l\'app est ouverte.',
  },
  'smBoughtBeforeActivateItWithoutPayingAgain': {
    AppLanguage.fa: 'قبلاً خریدی؟ بدون پرداخت دوباره فعالش کن.',
    AppLanguage.en: 'Bought before? Activate it without paying again.',
    AppLanguage.ar: 'اشتريت من قبل؟ فعّله دون دفع مجددًا.',
    AppLanguage.es: '¿Ya compraste? Actívalo sin pagar de nuevo.',
    AppLanguage.de: 'Schon gekauft? Aktiviere es ohne erneut zu zahlen.',
    AppLanguage.fr: 'Déjà acheté ? Activez-le sans repayer.',
  },
  'smNoActivePurchaseFoundIfYouJust': {
    AppLanguage.fa: 'خرید فعالی پیدا نشد. اگه تازه خریدی، یه بار دیگه تلاش کن.',
    AppLanguage.en:
        'No active purchase found. If you just bought, try once more.',
    AppLanguage.ar: 'لم يُعثر على شراء نشط. إذا اشتريت للتو، حاول مرة أخرى.',
    AppLanguage.es:
        'No se encontró una compra activa. Si acabas de comprar, inténtalo otra vez.',
    AppLanguage.de:
        'Kein aktiver Kauf gefunden. Falls du gerade gekauft hast, versuche es noch einmal.',
    AppLanguage.fr:
        'Aucun achat actif trouvé. Si vous venez d\'acheter, réessayez.',
  },
  'smYourTrialWeekIsEnding': {
    AppLanguage.fa: 'هفتهٔ آزمایشی‌ت داره تموم می‌شه',
    AppLanguage.en: 'Your trial week is ending',
    AppLanguage.ar: 'أسبوع التجربة يوشك على الانتهاء',
    AppLanguage.es: 'Tu semana de prueba está terminando',
    AppLanguage.de: 'Deine Testwoche endet bald',
    AppLanguage.fr: 'Votre semaine d\'essai se termine',
  },
  'smOfYourFreePremiumIsLeftContinue': {
    AppLanguage.fa:
        '{0} از پریمیوم رایگانت مونده. اگه دوست داشتی، بدون وقفه ادامه‌ش بده.',
    AppLanguage.en:
        '{0} of your free Premium is left. Continue without a break if you like.',
    AppLanguage.ar: 'تبقّى {0} من بريميوم المجاني. تابع دون انقطاع إن أحببت.',
    AppLanguage.es:
        'Quedan {0} de tu Premium gratuito. Continúa sin interrupción si quieres.',
    AppLanguage.de:
        'Noch {0} deines kostenlosen Premium. Fahre ohne Unterbrechung fort, wenn du magst.',
    AppLanguage.fr:
        'Plus que {0} de votre Premium gratuit. Continuez sans interruption si vous le souhaitez.',
  },
  'smGardenPremium': {
    AppLanguage.fa: 'پریمیوم باغ',
    AppLanguage.en: 'Garden Premium',
    AppLanguage.ar: 'بريميوم الحديقة',
    AppLanguage.es: 'Premium del jardín',
    AppLanguage.de: 'Garten-Premium',
    AppLanguage.fr: 'Premium du jardin',
  },
  'smUpgrade': {
    AppLanguage.fa: 'ارتقا بده',
    AppLanguage.en: 'Upgrade',
    AppLanguage.ar: 'الترقية',
    AppLanguage.es: 'Mejorar',
    AppLanguage.de: 'Upgrade',
    AppLanguage.fr: 'Passer à Premium',
  },
  'smWelcomeToManagingYourDay': {
    AppLanguage.fa: 'به مدیریت روزت خوش اومدی',
    AppLanguage.en: 'Welcome to managing your day',
    AppLanguage.ar: 'مرحبًا بك في إدارة يومك',
    AppLanguage.es: 'Bienvenido a organizar tu día',
    AppLanguage.de: 'Willkommen bei deiner Tagesorganisation',
    AppLanguage.fr: 'Bienvenue dans l\'organisation de votre journée',
  },
  'smHaveYouBeenHereBeforeOrAre': {
    AppLanguage.fa: 'قبلاً اینجا بودی یا تازه داری شروع می‌کنی؟',
    AppLanguage.en: 'Have you been here before, or are you just starting?',
    AppLanguage.ar: 'هل كنت هنا من قبل أم تبدأ الآن؟',
    AppLanguage.es: '¿Ya estuviste aquí o recién empiezas?',
    AppLanguage.de: 'Warst du schon hier oder fängst du gerade an?',
    AppLanguage.fr: 'Êtes-vous déjà venu ici ou commencez-vous ?',
  },
  'smIHaveAnAccount': {
    AppLanguage.fa: 'حساب دارم',
    AppLanguage.en: 'I have an account',
    AppLanguage.ar: 'لدي حساب',
    AppLanguage.es: 'Tengo una cuenta',
    AppLanguage.de: 'Ich habe ein Konto',
    AppLanguage.fr: 'J\'ai un compte',
  },
  'smYouSignInWithYourGoogleAccount': {
    AppLanguage.fa: 'با حساب گوگل وارد می‌شی و اطلاعاتت خودکار برمی‌گرده.',
    AppLanguage.en:
        'You sign in with your Google account and your data comes back automatically.',
    AppLanguage.ar: 'تسجّل الدخول بحساب Google وتعود بياناتك تلقائيًا.',
    AppLanguage.es:
        'Inicias sesión con tu cuenta de Google y tus datos vuelven automáticamente.',
    AppLanguage.de:
        'Du meldest dich mit deinem Google-Konto an und deine Daten kommen automatisch zurück.',
    AppLanguage.fr:
        'Vous vous connectez avec votre compte Google et vos données reviennent automatiquement.',
  },
  'smIAmANewUser': {
    AppLanguage.fa: 'کاربر جدید هستم',
    AppLanguage.en: 'I am a new user',
    AppLanguage.ar: 'أنا مستخدم جديد',
    AppLanguage.es: 'Soy un usuario nuevo',
    AppLanguage.de: 'Ich bin neu hier',
    AppLanguage.fr: 'Je suis un nouvel utilisateur',
  },
  'smYourTasksHabitsAndGoalsTogetherOn': {
    AppLanguage.fa: 'کارت، عادتت و هدفت کنار هم، روی گوشی خودت.',
    AppLanguage.en: 'Your tasks, habits and goals together, on your own phone.',
    AppLanguage.ar: 'مهامك وعاداتك وأهدافك معًا، على هاتفك.',
    AppLanguage.es: 'Tus tareas, hábitos y metas juntos, en tu teléfono.',
    AppLanguage.de:
        'Deine Aufgaben, Gewohnheiten und Ziele zusammen, auf deinem Handy.',
    AppLanguage.fr:
        'Vos tâches, habitudes et objectifs ensemble, sur votre téléphone.',
  },
  'smYourDayGetsOrganizedRightHere': {
    AppLanguage.fa: 'روزت از همین‌جا مرتب می‌شه',
    AppLanguage.en: 'Your day gets organized right here',
    AppLanguage.ar: 'يومك يترتب من هنا',
    AppLanguage.es: 'Tu día se organiza desde aquí',
    AppLanguage.de: 'Dein Tag wird genau hier geordnet',
    AppLanguage.fr: 'Votre journée s\'organise ici même',
  },
  'smYourTasksAndHabitsGrowTogetherAll': {
    AppLanguage.fa: 'کارها و عادت‌هات کنار هم رشد می‌کنن؛ همه روی گوشی خودت.',
    AppLanguage.en:
        'Your tasks and habits grow together; all on your own phone.',
    AppLanguage.ar: 'مهامك وعاداتك تنمو معًا؛ كلها على هاتفك.',
    AppLanguage.es: 'Tus tareas y hábitos crecen juntos; todo en tu teléfono.',
    AppLanguage.de:
        'Deine Aufgaben und Gewohnheiten wachsen zusammen; alles auf deinem Handy.',
    AppLanguage.fr:
        'Vos tâches et habitudes grandissent ensemble ; le tout sur votre téléphone.',
  },
  'smEveryHabitAPlant': {
    AppLanguage.fa: 'هر عادت، یک گیاه',
    AppLanguage.en: 'Every habit, a plant',
    AppLanguage.ar: 'كل عادة، نبتة',
    AppLanguage.es: 'Cada hábito, una planta',
    AppLanguage.de: 'Jede Gewohnheit, eine Pflanze',
    AppLanguage.fr: 'Chaque habitude, une plante',
  },
  'smDoItAndItGetsWateredMiss': {
    AppLanguage.fa:
        'انجامش بدی، آبیاری می‌شه. یه روز نشد؟ فقط تشنه می‌مونه، نمی‌میره.',
    AppLanguage.en:
        'Do it and it gets watered. Miss a day? It just stays thirsty, it does not die.',
    AppLanguage.ar: 'افعلها فتُسقى. فاتك يوم؟ تبقى عطشى فقط، لا تموت.',
    AppLanguage.es:
        'Hazlo y se riega. ¿Un día no? Solo queda sedienta, no muere.',
    AppLanguage.de:
        'Tu es und sie wird gegossen. Einen Tag verpasst? Sie bleibt nur durstig, sie stirbt nicht.',
    AppLanguage.fr:
        'Faites-le et elle est arrosée. Un jour manqué ? Elle reste assoiffée, elle ne meurt pas.',
  },
  'smDSproutWithTwoLeavesInA': {
    AppLanguage.fa: 'جوانهٔ سه‌بعدی با دو برگ در گلدان سفالی',
    AppLanguage.en: '3D sprout with two leaves in a clay pot',
    AppLanguage.ar: 'برعم ثلاثي الأبعاد بورقتين في أصيص فخاري',
    AppLanguage.es: 'Brote 3D con dos hojas en maceta de barro',
    AppLanguage.de: '3D-Spross mit zwei Blättern im Tontopf',
    AppLanguage.fr: 'Pousse 3D à deux feuilles dans un pot en terre cuite',
  },
  'smFocusLikeAQuietCornerOfThe': {
    AppLanguage.fa: 'تمرکز، مثل گوشه‌ای آرام از جنگل',
    AppLanguage.en: 'Focus, like a quiet corner of the forest',
    AppLanguage.ar: 'التركيز، كركن هادئ من الغابة',
    AppLanguage.es: 'Concentración, como un rincón tranquilo del bosque',
    AppLanguage.de: 'Fokus, wie eine ruhige Ecke im Wald',
    AppLanguage.fr: 'La concentration, comme un coin tranquille de la forêt',
  },
  'smOneTapAndEverythingGoesQuietUntil': {
    AppLanguage.fa: 'یه لمس، همه‌چیز ساکت می‌شه تا کارت تموم بشه.',
    AppLanguage.en:
        'One tap and everything goes quiet until your task is done.',
    AppLanguage.ar: 'لمسة واحدة وكل شيء يهدأ حتى تنتهي مهمتك.',
    AppLanguage.es: 'Un toque y todo se silencia hasta terminar tu tarea.',
    AppLanguage.de:
        'Ein Tippen und alles wird still, bis deine Aufgabe fertig ist.',
    AppLanguage.fr:
        'Un toucher et tout devient silencieux jusqu\'à la fin de votre tâche.',
  },
  'smCalmLeafyDPlantInAClay': {
    AppLanguage.fa: 'گیاه سه‌بعدی پربرگ و آرام در گلدان سفالی',
    AppLanguage.en: 'Calm, leafy 3D plant in a clay pot',
    AppLanguage.ar: 'نبتة ثلاثية الأبعاد هادئة كثيفة الأوراق في أصيص فخاري',
    AppLanguage.es: 'Planta 3D tranquila y frondosa en maceta de barro',
    AppLanguage.de: 'Ruhige, blattreiche 3D-Pflanze im Tontopf',
    AppLanguage.fr: 'Plante 3D calme et feuillue dans un pot en terre cuite',
  },
  'smPersonalization': {
    AppLanguage.fa: 'شخصی‌سازی',
    AppLanguage.en: 'Personalization',
    AppLanguage.ar: 'التخصيص',
    AppLanguage.es: 'Personalización',
    AppLanguage.de: 'Personalisierung',
    AppLanguage.fr: 'Personnalisation',
  },
  'smMakeTheGrowthSpaceYourOwn': {
    AppLanguage.fa: 'فضای رشد رو به اسم خودت کن',
    AppLanguage.en: 'Make the growth space your own',
    AppLanguage.ar: 'اجعل مساحة النمو باسمك',
    AppLanguage.es: 'Haz tuyo el espacio de crecimiento',
    AppLanguage.de: 'Mach den Wachstumsraum zu deinem',
    AppLanguage.fr: 'Faites de l\'espace de croissance le vôtre',
  },
  'smOptionalYouCanChangeItLaterIn': {
    AppLanguage.fa: 'اختیاریه؛ بعداً از تنظیمات هم می‌تونی عوضش کنی.',
    AppLanguage.en: 'Optional; you can change it later in Settings too.',
    AppLanguage.ar: 'اختياري؛ يمكنك تغييره لاحقًا من الإعدادات أيضًا.',
    AppLanguage.es: 'Opcional; también puedes cambiarlo luego en Ajustes.',
    AppLanguage.de:
        'Optional; du kannst es später auch in den Einstellungen ändern.',
    AppLanguage.fr: 'Facultatif ; modifiable plus tard dans les Réglages.',
  },
  'smDSaplingInAClayPot': {
    AppLanguage.fa: 'نهال سه‌بعدی در گلدان سفالی',
    AppLanguage.en: '3D sapling in a clay pot',
    AppLanguage.ar: 'شتلة ثلاثية الأبعاد في أصيص فخاري',
    AppLanguage.es: 'Plantón 3D en maceta de barro',
    AppLanguage.de: '3D-Setzling im Tontopf',
    AppLanguage.fr: 'Jeune arbre 3D dans un pot en terre cuite',
  },
  'smWhichSectionsMatterMoreToYou': {
    AppLanguage.fa: 'کدوم بخش‌ها برات مهم‌ترن؟',
    AppLanguage.en: 'Which sections matter more to you?',
    AppLanguage.ar: 'أي الأقسام أهم لك؟',
    AppLanguage.es: '¿Qué secciones te importan más?',
    AppLanguage.de: 'Welche Bereiche sind dir wichtiger?',
    AppLanguage.fr: 'Quelles sections comptent le plus pour vous ?',
  },
  'smOffOnesAreHiddenNotDeletedThey': {
    AppLanguage.fa: 'خاموش‌ها پنهان می‌شن، حذف نه؛ هر وقت خواستی برمی‌گردن.',
    AppLanguage.en:
        'Off ones are hidden, not deleted; they return whenever you like.',
    AppLanguage.ar: 'المطفأة تُخفى لا تُحذف؛ تعود متى تشاء.',
    AppLanguage.es:
        'Las apagadas se ocultan, no se borran; vuelven cuando quieras.',
    AppLanguage.de:
        'Ausgeschaltete werden versteckt, nicht gelöscht; sie kommen jederzeit zurück.',
    AppLanguage.fr:
        'Les désactivées sont masquées, pas supprimées ; elles reviennent quand vous voulez.',
  },
  'smPlantYourFirstSeed': {
    AppLanguage.fa: 'اولین دانه‌ت رو بکار',
    AppLanguage.en: 'Plant your first seed',
    AppLanguage.ar: 'ازرع بذرتك الأولى',
    AppLanguage.es: 'Planta tu primera semilla',
    AppLanguage.de: 'Pflanze deinen ersten Samen',
    AppLanguage.fr: 'Plantez votre première graine',
  },
  'smASmallTaskOrASimpleHabit': {
    AppLanguage.fa: 'یه کار کوچیک یا یه عادت ساده؛ اسمش رو بنویس.',
    AppLanguage.en: 'A small task or a simple habit; write its name.',
    AppLanguage.ar: 'مهمة صغيرة أو عادة بسيطة؛ اكتب اسمها.',
    AppLanguage.es: 'Una tarea pequeña o un hábito simple; escribe su nombre.',
    AppLanguage.de:
        'Eine kleine Aufgabe oder einfache Gewohnheit; schreib ihren Namen.',
    AppLanguage.fr:
        'Une petite tâche ou une habitude simple ; écrivez son nom.',
  },
  'smEmptyClayPotWithSoilAndA': {
    AppLanguage.fa: 'گلدان سفالی خالی با خاک و تابلوی چوبی، آمادهٔ کاشتن دانه',
    AppLanguage.en:
        'Empty clay pot with soil and a wooden sign, ready for planting a seed',
    AppLanguage.ar: 'أصيص فخاري فارغ فيه تراب ولافتة خشبية، جاهز لزرع بذرة',
    AppLanguage.es:
        'Maceta de barro vacía con tierra y un cartel de madera, lista para plantar una semilla',
    AppLanguage.de:
        'Leerer Tontopf mit Erde und Holzschild, bereit zum Pflanzen eines Samens',
    AppLanguage.fr:
        'Pot en terre cuite vide avec terre et pancarte en bois, prêt à planter une graine',
  },
  'smWakeAndSleepTimesCannotBeThe': {
    AppLanguage.fa: 'ساعت بیداری و خواب نمی‌توانند یکی باشند.',
    AppLanguage.en: 'Wake and sleep times cannot be the same.',
    AppLanguage.ar: 'لا يمكن أن يكون وقتا الاستيقاظ والنوم واحدًا.',
    AppLanguage.es: 'La hora de despertar y de dormir no pueden ser la misma.',
    AppLanguage.de: 'Aufsteh- und Schlafzeit können nicht gleich sein.',
    AppLanguage.fr:
        'Les heures de réveil et de coucher ne peuvent pas être identiques.',
  },
  'smFirstWriteYourHabitNameSoWe': {
    AppLanguage.fa: 'اول اسم عادتت را بنویس تا بکاریمش.',
    AppLanguage.en: 'First write your habit name so we can plant it.',
    AppLanguage.ar: 'اكتب اسم عادتك أولًا لنزرعها.',
    AppLanguage.es: 'Primero escribe el nombre de tu hábito para plantarlo.',
    AppLanguage.de:
        'Schreib zuerst den Namen deiner Gewohnheit, damit wir sie pflanzen.',
    AppLanguage.fr:
        'Écrivez d\'abord le nom de votre habitude pour la planter.',
  },
  'smFirstWriteYourTaskNameSoWe': {
    AppLanguage.fa: 'اول اسم کارت را بنویس تا بکاریمش.',
    AppLanguage.en: 'First write your task name so we can plant it.',
    AppLanguage.ar: 'اكتب اسم مهمتك أولًا لنزرعها.',
    AppLanguage.es: 'Primero escribe el nombre de tu tarea para plantarla.',
    AppLanguage.de:
        'Schreib zuerst den Namen deiner Aufgabe, damit wir sie pflanzen.',
    AppLanguage.fr: 'Écrivez d\'abord le nom de votre tâche pour la planter.',
  },
  'smPlantingTheSeedFailedTryOnceMore': {
    AppLanguage.fa:
        'کاشتن دانه نشد؛ یک بار دیگر تلاش کن، یا بدون دانه شروع کن و بعداً از داخل باغ بکارش.',
    AppLanguage.en:
        'Planting the seed failed; try once more, or start without a seed and plant it later from inside the garden.',
    AppLanguage.ar:
        'فشل زرع البذرة؛ حاول مرة أخرى، أو ابدأ دون بذرة وازرعها لاحقًا من داخل الحديقة.',
    AppLanguage.es:
        'No se pudo plantar la semilla; inténtalo otra vez, o empieza sin semilla y plántala luego desde el jardín.',
    AppLanguage.de:
        'Das Pflanzen ist fehlgeschlagen; versuche es noch einmal oder starte ohne Samen und pflanze ihn später im Garten.',
    AppLanguage.fr:
        'La plantation a échoué ; réessayez, ou commencez sans graine et plantez-la plus tard depuis le jardin.',
  },
  'smStepOf': {
    AppLanguage.fa: 'مرحلهٔ {0} از {1}',
    AppLanguage.en: 'Step {0} of {1}',
    AppLanguage.ar: 'الخطوة {0} من {1}',
    AppLanguage.es: 'Paso {0} de {1}',
    AppLanguage.de: 'Schritt {0} von {1}',
    AppLanguage.fr: 'Étape {0} sur {1}',
  },
  'smPageOf': {
    AppLanguage.fa: 'صفحهٔ {0} از {1}',
    AppLanguage.en: 'Page {0} of {1}',
    AppLanguage.ar: 'الصفحة {0} من {1}',
    AppLanguage.es: 'Página {0} de {1}',
    AppLanguage.de: 'Seite {0} von {1}',
    AppLanguage.fr: 'Page {0} sur {1}',
  },
  'smPrevious': {
    AppLanguage.fa: 'قبلی',
    AppLanguage.en: 'Previous',
    AppLanguage.ar: 'السابق',
    AppLanguage.es: 'Anterior',
    AppLanguage.de: 'Zurück',
    AppLanguage.fr: 'Précédent',
  },
  'smNext': {
    AppLanguage.fa: 'بعدی',
    AppLanguage.en: 'Next',
    AppLanguage.ar: 'التالي',
    AppLanguage.es: 'Siguiente',
    AppLanguage.de: 'Weiter',
    AppLanguage.fr: 'Suivant',
  },
  'smPlanting': {
    AppLanguage.fa: 'در حال کاشتن…',
    AppLanguage.en: 'Planting…',
    AppLanguage.ar: 'جارٍ الزرع…',
    AppLanguage.es: 'Plantando…',
    AppLanguage.de: 'Pflanzen…',
    AppLanguage.fr: 'Plantation…',
  },
  'smPlantTheSeed': {
    AppLanguage.fa: 'کاشتن دانه',
    AppLanguage.en: 'Plant the seed',
    AppLanguage.ar: 'ازرع البذرة',
    AppLanguage.es: 'Plantar la semilla',
    AppLanguage.de: 'Samen pflanzen',
    AppLanguage.fr: 'Planter la graine',
  },
  'smSkipThisStep': {
    AppLanguage.fa: 'رد کردن این مرحله',
    AppLanguage.en: 'Skip this step',
    AppLanguage.ar: 'تخطي هذه الخطوة',
    AppLanguage.es: 'Saltar este paso',
    AppLanguage.de: 'Diesen Schritt überspringen',
    AppLanguage.fr: 'Passer cette étape',
  },
  'smStartWithoutASeedForNow': {
    AppLanguage.fa: 'فعلاً بدون دانه شروع می‌کنم',
    AppLanguage.en: 'Start without a seed for now',
    AppLanguage.ar: 'أبدأ دون بذرة الآن',
    AppLanguage.es: 'Empiezo sin semilla por ahora',
    AppLanguage.de: 'Ich starte vorerst ohne Samen',
    AppLanguage.fr: 'Je commence sans graine pour l\'instant',
  },
  'smSystemNotificationsAreNotAvailableOnThis': {
    AppLanguage.fa: 'در این دستگاه اعلان سیستمی در دسترس نیست.',
    AppLanguage.en: 'System notifications are not available on this device.',
    AppLanguage.ar: 'إشعارات النظام غير متاحة على هذا الجهاز.',
    AppLanguage.es:
        'Las notificaciones del sistema no están disponibles en este dispositivo.',
    AppLanguage.de:
        'Systembenachrichtigungen sind auf diesem Gerät nicht verfügbar.',
    AppLanguage.fr:
        'Les notifications système ne sont pas disponibles sur cet appareil.',
  },
  'smRemindersAreOnYourGardenWillCall': {
    AppLanguage.fa: 'یادآوری‌ها فعال شد؛ باغت سرِ وقت صدات می‌کنه.',
    AppLanguage.en: 'Reminders are on; your garden will call you on time.',
    AppLanguage.ar: 'التذكيرات مفعّلة؛ حديقتك ستناديك في الوقت.',
    AppLanguage.es:
        'Los recordatorios están activados; tu jardín te llamará a tiempo.',
    AppLanguage.de: 'Erinnerungen sind an; dein Garten meldet sich pünktlich.',
    AppLanguage.fr:
        'Les rappels sont activés ; votre jardin vous appellera à temps.',
  },
  'smNoProblemTurnItOnAnytimeFrom': {
    AppLanguage.fa:
        'اشکالی نداره؛ هر وقت خواستی از تنظیمات ← قابلیت اطمینان یادآورها فعالش کن.',
    AppLanguage.en:
        'No problem; turn it on anytime from Settings → Reminder reliability.',
    AppLanguage.ar: 'لا بأس؛ فعّله متى تشاء من الإعدادات ← موثوقية التذكيرات.',
    AppLanguage.es:
        'No pasa nada; actívalo cuando quieras desde Ajustes → Fiabilidad de recordatorios.',
    AppLanguage.de:
        'Kein Problem; schalte es jederzeit unter Einstellungen → Erinnerungs-Zuverlässigkeit ein.',
    AppLanguage.fr:
        'Pas de souci ; activez-le quand vous voulez via Réglages → Fiabilité des rappels.',
  },
  'smRemindersAreOffForNowTurnThem': {
    AppLanguage.fa:
        'یادآوری‌ها فعلاً خاموشن؛ هر وقت خواستی از تنظیمات ← قابلیت اطمینان یادآورها فعالشون کن.',
    AppLanguage.en:
        'Reminders are off for now; turn them on anytime from Settings → Reminder reliability.',
    AppLanguage.ar:
        'التذكيرات مطفأة الآن؛ فعّلها متى تشاء من الإعدادات ← موثوقية التذكيرات.',
    AppLanguage.es:
        'Los recordatorios están apagados por ahora; actívalos cuando quieras desde Ajustes → Fiabilidad de recordatorios.',
    AppLanguage.de:
        'Erinnerungen sind vorerst aus; schalte sie jederzeit unter Einstellungen → Erinnerungs-Zuverlässigkeit ein.',
    AppLanguage.fr:
        'Les rappels sont désactivés pour l\'instant ; activez-les quand vous voulez via Réglages → Fiabilité des rappels.',
  },
  'smMinuteWalk': {
    AppLanguage.fa: '۱۰ دقیقه پیاده‌روی',
    AppLanguage.en: '10-minute walk',
    AppLanguage.ar: 'مشي ١٠ دقائق',
    AppLanguage.es: 'Caminar 10 minutos',
    AppLanguage.de: '10 Minuten spazieren',
    AppLanguage.fr: 'Marcher 10 minutes',
  },
  'smReadPagesOfABook': {
    AppLanguage.fa: 'خواندن ۵ صفحه کتاب',
    AppLanguage.en: 'Read 5 pages of a book',
    AppLanguage.ar: 'قراءة ٥ صفحات من كتاب',
    AppLanguage.es: 'Leer 5 páginas de un libro',
    AppLanguage.de: '5 Seiten eines Buchs lesen',
    AppLanguage.fr: 'Lire 5 pages d\'un livre',
  },
  'smAGlassOfWaterInTheMorning': {
    AppLanguage.fa: 'یک لیوان آب صبحگاهی',
    AppLanguage.en: 'A glass of water in the morning',
    AppLanguage.ar: 'كوب ماء صباحًا',
    AppLanguage.es: 'Un vaso de agua por la mañana',
    AppLanguage.de: 'Ein Glas Wasser am Morgen',
    AppLanguage.fr: 'Un verre d\'eau le matin',
  },
  'smTidyTheDesk': {
    AppLanguage.fa: 'مرتب‌کردن میز کار',
    AppLanguage.en: 'Tidy the desk',
    AppLanguage.ar: 'ترتيب المكتب',
    AppLanguage.es: 'Ordenar el escritorio',
    AppLanguage.de: 'Schreibtisch aufräumen',
    AppLanguage.fr: 'Ranger le bureau',
  },
  'smWriteTomorrowSPlan': {
    AppLanguage.fa: 'نوشتن برنامهٔ فردا',
    AppLanguage.en: 'Write tomorrow\'s plan',
    AppLanguage.ar: 'كتابة خطة الغد',
    AppLanguage.es: 'Escribir el plan de mañana',
    AppLanguage.de: 'Plan für morgen schreiben',
    AppLanguage.fr: 'Écrire le plan de demain',
  },
  'smCallAFriend': {
    AppLanguage.fa: 'تماس با یک دوست',
    AppLanguage.en: 'Call a friend',
    AppLanguage.ar: 'الاتصال بصديق',
    AppLanguage.es: 'Llamar a un amigo',
    AppLanguage.de: 'Einen Freund anrufen',
    AppLanguage.fr: 'Appeler un ami',
  },
  'smADailyHabit': {
    AppLanguage.fa: 'یک عادت روزانه',
    AppLanguage.en: 'A daily habit',
    AppLanguage.ar: 'عادة يومية',
    AppLanguage.es: 'Un hábito diario',
    AppLanguage.de: 'Eine tägliche Gewohnheit',
    AppLanguage.fr: 'Une habitude quotidienne',
  },
  'smATask': {
    AppLanguage.fa: 'یک کار',
    AppLanguage.en: 'A task',
    AppLanguage.ar: 'مهمة',
    AppLanguage.es: 'Una tarea',
    AppLanguage.de: 'Eine Aufgabe',
    AppLanguage.fr: 'Une tâche',
  },
  'smWhatIsYourHabitCalled': {
    AppLanguage.fa: 'اسم عادتت چیست؟',
    AppLanguage.en: 'What is your habit called?',
    AppLanguage.ar: 'ما اسم عادتك؟',
    AppLanguage.es: '¿Cómo se llama tu hábito?',
    AppLanguage.de: 'Wie heißt deine Gewohnheit?',
    AppLanguage.fr: 'Quel est le nom de votre habitude ?',
  },
  'smWhatIsYourTaskCalled': {
    AppLanguage.fa: 'اسم کارت چیست؟',
    AppLanguage.en: 'What is your task called?',
    AppLanguage.ar: 'ما اسم مهمتك؟',
    AppLanguage.es: '¿Cómo se llama tu tarea?',
    AppLanguage.de: 'Wie heißt deine Aufgabe?',
    AppLanguage.fr: 'Quel est le nom de votre tâche ?',
  },
  'smEGMinuteWalk': {
    AppLanguage.fa: 'مثلاً: ۱۰ دقیقه پیاده‌روی',
    AppLanguage.en: 'e.g. 10-minute walk',
    AppLanguage.ar: 'مثلًا: مشي ١٠ دقائق',
    AppLanguage.es: 'ej.: caminar 10 minutos',
    AppLanguage.de: 'z. B. 10 Minuten spazieren',
    AppLanguage.fr: 'ex. : marcher 10 minutes',
  },
  'smEGTidyTheDesk': {
    AppLanguage.fa: 'مثلاً: مرتب‌کردن میز کار',
    AppLanguage.en: 'e.g. tidy the desk',
    AppLanguage.ar: 'مثلًا: ترتيب المكتب',
    AppLanguage.es: 'ej.: ordenar el escritorio',
    AppLanguage.de: 'z. B. Schreibtisch aufräumen',
    AppLanguage.fr: 'ex. : ranger le bureau',
  },
  'smSuggestion': {
    AppLanguage.fa: 'پیشنهاد: {0}',
    AppLanguage.en: 'Suggestion: {0}',
    AppLanguage.ar: 'اقتراح: {0}',
    AppLanguage.es: 'Sugerencia: {0}',
    AppLanguage.de: 'Vorschlag: {0}',
    AppLanguage.fr: 'Suggestion : {0}',
  },
  'smFreshlyPlantedSproutInYourGardenAmong': {
    AppLanguage.fa: 'جوانهٔ تازه کاشته‌شده در باغ تو، میان گل‌های جشن',
    AppLanguage.en:
        'Freshly planted sprout in your garden, among celebration flowers',
    AppLanguage.ar: 'برعم زُرع حديثًا في حديقتك، بين زهور الاحتفال',
    AppLanguage.es:
        'Brote recién plantado en tu jardín, entre flores de celebración',
    AppLanguage.de:
        'Frisch gepflanzter Spross in deinem Garten, zwischen Festblumen',
    AppLanguage.fr:
        'Pousse fraîchement plantée dans votre jardin, parmi des fleurs de fête',
  },
  'smDayOfYourGarden': {
    AppLanguage.fa: 'روز ۱ باغ تو',
    AppLanguage.en: 'Day 1 of your garden',
    AppLanguage.ar: 'اليوم ١ لحديقتك',
    AppLanguage.es: 'Día 1 de tu jardín',
    AppLanguage.de: 'Tag 1 deines Gartens',
    AppLanguage.fr: 'Jour 1 de votre jardin',
  },
  'smYourSeedIsPlanted': {
    AppLanguage.fa: 'دانه‌ات کاشته شد',
    AppLanguage.en: 'Your seed is planted',
    AppLanguage.ar: 'زُرعت بذرتك',
    AppLanguage.es: 'Tu semilla está plantada',
    AppLanguage.de: 'Dein Samen ist gepflanzt',
    AppLanguage.fr: 'Votre graine est plantée',
  },
  'smYourSeedIsPlanted2': {
    AppLanguage.fa: 'دانه‌ات کاشته شد، {0}',
    AppLanguage.en: 'Your seed is planted, {0}',
    AppLanguage.ar: 'زُرعت بذرتك، {0}',
    AppLanguage.es: 'Tu semilla está plantada, {0}',
    AppLanguage.de: 'Dein Samen ist gepflanzt, {0}',
    AppLanguage.fr: 'Votre graine est plantée, {0}',
  },
  'smIsNowTheFirstPlantInYour': {
    AppLanguage.fa:
        '«{0}» حالا اولین گیاه باغت است؛ هر روز آبیاری‌اش کن تا رشدش را ببینی.',
    AppLanguage.en:
        '“{0}” is now the first plant in your garden; water it every day to see it grow.',
    AppLanguage.ar: '«{0}» الآن أول نبتة في حديقتك؛ اسقها كل يوم لترى نموها.',
    AppLanguage.es:
        '«{0}» es ahora la primera planta de tu jardín; riégala cada día para verla crecer.',
    AppLanguage.de:
        '„{0}“ ist jetzt die erste Pflanze in deinem Garten; gieße sie jeden Tag, um ihr Wachstum zu sehen.',
    AppLanguage.fr:
        '« {0} » est maintenant la première plante de votre jardin ; arrosez-la chaque jour pour la voir grandir.',
  },
  'smIsNowInYourGardenWhenYou': {
    AppLanguage.fa:
        '«{0}» حالا در باغت است؛ وقتی انجامش دادی، اولین برگش باز می‌شود.',
    AppLanguage.en:
        '“{0}” is now in your garden; when you do it, its first leaf opens.',
    AppLanguage.ar: '«{0}» الآن في حديقتك؛ عندما تنجزها تنفتح أول ورقة.',
    AppLanguage.es:
        '«{0}» ya está en tu jardín; cuando lo hagas, se abrirá su primera hoja.',
    AppLanguage.de:
        '„{0}“ ist jetzt in deinem Garten; wenn du es erledigst, öffnet sich sein erstes Blatt.',
    AppLanguage.fr:
        '« {0} » est maintenant dans votre jardin ; quand vous l\'aurez fait, sa première feuille s\'ouvrira.',
  },
  'smLetSStart': {
    AppLanguage.fa: 'شروع کنم',
    AppLanguage.en: 'Let\'s start',
    AppLanguage.ar: 'لنبدأ',
    AppLanguage.es: 'Empezar',
    AppLanguage.de: 'Los geht\'s',
    AppLanguage.fr: 'C\'est parti',
  },
  'smYourGardenIsPersonalized': {
    AppLanguage.fa: 'باغت شخصی‌سازی شد.',
    AppLanguage.en: 'Your garden is personalized.',
    AppLanguage.ar: 'تم تخصيص حديقتك.',
    AppLanguage.es: 'Tu jardín está personalizado.',
    AppLanguage.de: 'Dein Garten ist personalisiert.',
    AppLanguage.fr: 'Votre jardin est personnalisé.',
  },
  'smPersonalizeGarden': {
    AppLanguage.fa: 'شخصی‌سازی باغ',
    AppLanguage.en: 'Personalize garden',
    AppLanguage.ar: 'تخصيص الحديقة',
    AppLanguage.es: 'Personalizar el jardín',
    AppLanguage.de: 'Garten personalisieren',
    AppLanguage.fr: 'Personnaliser le jardin',
  },
  'smDPersonalizationSun': {
    AppLanguage.fa: 'خورشید سه‌بعدی شخصی‌سازی',
    AppLanguage.en: '3D personalization sun',
    AppLanguage.ar: 'شمس التخصيص ثلاثية الأبعاد',
    AppLanguage.es: 'Sol de personalización 3D',
    AppLanguage.de: '3D-Personalisierungs-Sonne',
    AppLanguage.fr: 'Soleil de personnalisation 3D',
  },
  'smArrangeTheGardenYourWay': {
    AppLanguage.fa: 'باغ رو به سلیقهٔ خودت بچین',
    AppLanguage.en: 'Arrange the garden your way',
    AppLanguage.ar: 'رتّب الحديقة على ذوقك',
    AppLanguage.es: 'Organiza el jardín a tu gusto',
    AppLanguage.de: 'Gestalte den Garten nach deinem Geschmack',
    AppLanguage.fr: 'Aménagez le jardin à votre goût',
  },
  'smYourNameAndTimesHelpTheCoach': {
    AppLanguage.fa:
        'اسم و ساعت‌هات به مربی کمک می‌کنه ظرفیت روزت رو درست حساب کنه؛ ماژول‌ها هم تعیین می‌کنن توی هر صفحه چی ببینی. همه‌اش اختیاریه و هر وقت خواستی برمی‌گردی همین‌جا.',
    AppLanguage.en:
        'Your name and times help the coach calculate your day\'s capacity correctly; modules decide what you see on each page. All optional, and you can come back here anytime.',
    AppLanguage.ar:
        'اسمك وأوقاتك يساعدان المدرب على حساب سعة يومك بدقة؛ والوحدات تحدد ما تراه في كل صفحة. كل ذلك اختياري ويمكنك العودة هنا متى تشاء.',
    AppLanguage.es:
        'Tu nombre y horarios ayudan al entrenador a calcular bien la capacidad de tu día; los módulos deciden qué ves en cada página. Todo opcional, y puedes volver aquí cuando quieras.',
    AppLanguage.de:
        'Dein Name und deine Zeiten helfen dem Coach, die Kapazität deines Tages richtig zu berechnen; Module bestimmen, was du auf jeder Seite siehst. Alles optional, du kannst jederzeit hierher zurück.',
    AppLanguage.fr:
        'Votre nom et vos horaires aident le coach à calculer correctement la capacité de votre journée ; les modules décident de ce que vous voyez sur chaque page. Tout est facultatif, revenez ici quand vous voulez.',
  },
  'smSaving': {
    AppLanguage.fa: 'در حال ذخیره…',
    AppLanguage.en: 'Saving…',
    AppLanguage.ar: 'جارٍ الحفظ…',
    AppLanguage.es: 'Guardando…',
    AppLanguage.de: 'Speichern…',
    AppLanguage.fr: 'Enregistrement…',
  },
  'smSaveMyPlan': {
    AppLanguage.fa: 'ذخیرهٔ برنامهٔ من',
    AppLanguage.en: 'Save my plan',
    AppLanguage.ar: 'حفظ خطتي',
    AppLanguage.es: 'Guardar mi plan',
    AppLanguage.de: 'Meinen Plan speichern',
    AppLanguage.fr: 'Enregistrer mon plan',
  },
  'smPersonalizeYourGarden': {
    AppLanguage.fa: 'باغت رو شخصی‌سازی کن',
    AppLanguage.en: 'Personalize your garden',
    AppLanguage.ar: 'خصّص حديقتك',
    AppLanguage.es: 'Personaliza tu jardín',
    AppLanguage.de: 'Personalisiere deinen Garten',
    AppLanguage.fr: 'Personnalisez votre jardin',
  },
  'smItTakesAMinuteChangeItWhenever': {
    AppLanguage.fa: 'یه دقیقه طول می‌کشه؛ هر وقت خواستی عوضش می‌کنی.',
    AppLanguage.en: 'It takes a minute; change it whenever you like.',
    AppLanguage.ar: 'يأخذ دقيقة؛ غيّره متى تشاء.',
    AppLanguage.es: 'Toma un minuto; cámbialo cuando quieras.',
    AppLanguage.de: 'Es dauert eine Minute; ändere es, wann du willst.',
    AppLanguage.fr: 'Cela prend une minute ; changez-le quand vous voulez.',
  },
  'smStart': {
    AppLanguage.fa: 'شروع',
    AppLanguage.en: 'Start',
    AppLanguage.ar: 'ابدأ',
    AppLanguage.es: 'Empezar',
    AppLanguage.de: 'Starten',
    AppLanguage.fr: 'Commencer',
  },
  'smLater': {
    AppLanguage.fa: 'بعداً',
    AppLanguage.en: 'Later',
    AppLanguage.ar: 'لاحقًا',
    AppLanguage.es: 'Más tarde',
    AppLanguage.de: 'Später',
    AppLanguage.fr: 'Plus tard',
  },
  'smNameAndSectionsYouSee': {
    AppLanguage.fa: 'اسم و بخش‌هایی که می‌بینی',
    AppLanguage.en: 'Name and sections you see',
    AppLanguage.ar: 'الاسم والأقسام التي تراها',
    AppLanguage.es: 'Nombre y secciones que ves',
    AppLanguage.de: 'Name und Bereiche, die du siehst',
    AppLanguage.fr: 'Nom et sections que vous voyez',
  },
  'smEGSara': {
    AppLanguage.fa: 'مثلاً: سارا',
    AppLanguage.en: 'e.g. Sara',
    AppLanguage.ar: 'مثلًا: سارة',
    AppLanguage.es: 'ej.: Sara',
    AppLanguage.de: 'z. B. Sara',
    AppLanguage.fr: 'ex. : Sara',
  },
  'smAt': {
    AppLanguage.fa: '{0}، ساعت {1}. {2}',
    AppLanguage.en: '{0}, at {1}. {2}',
    AppLanguage.ar: '{0}، الساعة {1}. {2}',
    AppLanguage.es: '{0}, a las {1}. {2}',
    AppLanguage.de: '{0}, um {1}. {2}',
    AppLanguage.fr: '{0}, à {1}. {2}',
  },
  'smWhatSYourNameOptional': {
    AppLanguage.fa: 'اسمت چیه؟ (اختیاری)',
    AppLanguage.en: 'What\'s your name? (optional)',
    AppLanguage.ar: 'ما اسمك؟ (اختياري)',
    AppLanguage.es: '¿Cómo te llamas? (opcional)',
    AppLanguage.de: 'Wie heißt du? (optional)',
    AppLanguage.fr: 'Quel est votre nom ? (facultatif)',
  },
  'smWakeTime': {
    AppLanguage.fa: 'ساعت بیداری',
    AppLanguage.en: 'Wake time',
    AppLanguage.ar: 'وقت الاستيقاظ',
    AppLanguage.es: 'Hora de despertar',
    AppLanguage.de: 'Aufstehzeit',
    AppLanguage.fr: 'Heure de réveil',
  },
  'smYourGardenWakesUpAtThisTime': {
    AppLanguage.fa: 'باغت از این ساعت بیدار می‌شه',
    AppLanguage.en: 'Your garden wakes up at this time',
    AppLanguage.ar: 'حديقتك تستيقظ في هذا الوقت',
    AppLanguage.es: 'Tu jardín despierta a esta hora',
    AppLanguage.de: 'Dein Garten wacht zu dieser Zeit auf',
    AppLanguage.fr: 'Votre jardin se réveille à cette heure',
  },
  'smSleepTime': {
    AppLanguage.fa: 'ساعت خواب',
    AppLanguage.en: 'Sleep time',
    AppLanguage.ar: 'وقت النوم',
    AppLanguage.es: 'Hora de dormir',
    AppLanguage.de: 'Schlafzeit',
    AppLanguage.fr: 'Heure de coucher',
  },
  'smFromThisTimeTheGardenSettlesDown': {
    AppLanguage.fa: 'از این ساعت باغ آروم می‌گیره',
    AppLanguage.en: 'From this time the garden settles down',
    AppLanguage.ar: 'من هذا الوقت تهدأ الحديقة',
    AppLanguage.es: 'Desde esta hora el jardín se calma',
    AppLanguage.de: 'Ab dieser Zeit wird der Garten ruhig',
    AppLanguage.fr: 'À partir de cette heure, le jardin se calme',
  },
  'smTheCoachUsesTheseTimesToCalculate': {
    AppLanguage.fa:
        'مربی با همین ساعت‌ها حساب می‌کنه روزی چقدر جا برای کار داری؛ هر وقت خواستی از تنظیمات عوضشون کن.',
    AppLanguage.en:
        'The coach uses these times to calculate how much room your day has for tasks; change them in Settings anytime.',
    AppLanguage.ar:
        'المدرب يستخدم هذين الوقتين لحساب مقدار ما يتسع له يومك من مهام؛ غيّرهما من الإعدادات متى تشاء.',
    AppLanguage.es:
        'El entrenador usa estos horarios para calcular cuánto espacio tiene tu día para tareas; cámbialos en Ajustes cuando quieras.',
    AppLanguage.de:
        'Der Coach nutzt diese Zeiten, um zu berechnen, wie viel Platz dein Tag für Aufgaben hat; ändere sie jederzeit in den Einstellungen.',
    AppLanguage.fr:
        'Le coach utilise ces horaires pour calculer la place de votre journée pour les tâches ; modifiez-les dans les Réglages quand vous voulez.',
  },
  'smChooseANameForYourGarden': {
    AppLanguage.fa: 'برای باغت یه اسم انتخاب کن',
    AppLanguage.en: 'Choose a name for your garden',
    AppLanguage.ar: 'اختر اسمًا لحديقتك',
    AppLanguage.es: 'Elige un nombre para tu jardín',
    AppLanguage.de: 'Wähle einen Namen für deinen Garten',
    AppLanguage.fr: 'Choisissez un nom pour votre jardin',
  },
  'smYourGardenNameAppearsInTheToday': {
    AppLanguage.fa:
        'اسم باغت توی سلام صفحهٔ امروز و یادآوری‌هات میاد. اگه الان حوصله‌اش رو نداری، ردش کن؛ بعداً از تنظیمات می‌تونی بذاری یا عوضش کنی.',
    AppLanguage.en:
        'Your garden name appears in the Today greeting and your reminders. If you don\'t feel like it now, skip it; you can set or change it later in Settings.',
    AppLanguage.ar:
        'اسم حديقتك يظهر في تحية صفحة اليوم وتذكيراتك. إن لم ترغب الآن، تخطَّه؛ يمكنك وضعه أو تغييره لاحقًا من الإعدادات.',
    AppLanguage.es:
        'El nombre de tu jardín aparece en el saludo de Hoy y en tus recordatorios. Si ahora no te apetece, sáltalo; puedes ponerlo o cambiarlo luego en Ajustes.',
    AppLanguage.de:
        'Dein Gartenname erscheint in der Heute-Begrüßung und deinen Erinnerungen. Wenn dir jetzt nicht danach ist, überspringe es; du kannst ihn später in den Einstellungen setzen oder ändern.',
    AppLanguage.fr:
        'Le nom de votre jardin apparaît dans le salut d\'Aujourd\'hui et vos rappels. Si vous n\'en avez pas envie maintenant, passez ; vous pourrez le définir ou le changer plus tard dans les Réglages.',
  },
  'smGardenName': {
    AppLanguage.fa: 'اسم باغ: {0}',
    AppLanguage.en: 'Garden name: {0}',
    AppLanguage.ar: 'اسم الحديقة: {0}',
    AppLanguage.es: 'Nombre del jardín: {0}',
    AppLanguage.de: 'Gartenname: {0}',
    AppLanguage.fr: 'Nom du jardin : {0}',
  },
  'smYourGardenNameOptional': {
    AppLanguage.fa: 'اسم باغت (اختیاری)',
    AppLanguage.en: 'Your garden name (optional)',
    AppLanguage.ar: 'اسم حديقتك (اختياري)',
    AppLanguage.es: 'Nombre de tu jardín (opcional)',
    AppLanguage.de: 'Dein Gartenname (optional)',
    AppLanguage.fr: 'Nom de votre jardin (facultatif)',
  },
  'smEGMoonlightGarden': {
    AppLanguage.fa: 'مثلاً: باغ مهتاب',
    AppLanguage.en: 'e.g. Moonlight Garden',
    AppLanguage.ar: 'مثلًا: حديقة ضوء القمر',
    AppLanguage.es: 'ej.: Jardín de Luna',
    AppLanguage.de: 'z. B. Mondscheingarten',
    AppLanguage.fr: 'ex. : Jardin au clair de lune',
  },
  'smTurningAnyOffOnlyHidesItFrom': {
    AppLanguage.fa:
        'هر کدوم رو خاموش کنی، فقط از صفحهٔ خودش پنهان می‌شه؛ داده‌اش سر جاشه و هر وقت خواستی از «شخصی‌سازی باغ» در تنظیمات برش می‌گردونی. ترتیب انتخابت، ترتیب کارت‌ها توی باغه.',
    AppLanguage.en:
        'Turning any off only hides it from its page; its data stays and you can bring it back anytime from Personalize garden in Settings. Your selection order is the card order in the garden.',
    AppLanguage.ar:
        'إطفاء أي منها يخفيه فقط من صفحته؛ بياناته تبقى ويمكنك إعادته متى تشاء من «تخصيص الحديقة» في الإعدادات. ترتيب اختيارك هو ترتيب البطاقات في الحديقة.',
    AppLanguage.es:
        'Apagar cualquiera solo lo oculta de su página; sus datos se quedan y puedes traerlo de vuelta cuando quieras desde Personalizar el jardín en Ajustes. El orden de selección es el orden de tarjetas en el jardín.',
    AppLanguage.de:
        'Ausschalten versteckt es nur von seiner Seite; seine Daten bleiben und du kannst es jederzeit über Garten personalisieren in den Einstellungen zurückholen. Deine Auswahlreihenfolge ist die Kartenreihenfolge im Garten.',
    AppLanguage.fr:
        'En désactiver un le masque seulement de sa page ; ses données restent et vous pouvez le ramener quand vous voulez via Personnaliser le jardin dans les Réglages. L\'ordre de sélection est l\'ordre des cartes dans le jardin.',
  },
  'smChoice': {
    AppLanguage.fa: '{0}، انتخاب {1}',
    AppLanguage.en: '{0}, choice {1}',
    AppLanguage.ar: '{0}، الاختيار {1}',
    AppLanguage.es: '{0}, elección {1}',
    AppLanguage.de: '{0}, Auswahl {1}',
    AppLanguage.fr: '{0}, choix {1}',
  },
  'smThisPhotoCouldNotBeReadChoose': {
    AppLanguage.fa: 'این عکس خونده نشد؛ یه عکس دیگه انتخاب کن.',
    AppLanguage.en: 'This photo could not be read; choose another photo.',
    AppLanguage.ar: 'تعذّرت قراءة هذه الصورة؛ اختر صورة أخرى.',
    AppLanguage.es: 'Esta foto no se pudo leer; elige otra.',
    AppLanguage.de:
        'Dieses Foto konnte nicht gelesen werden; wähle ein anderes.',
    AppLanguage.fr:
        'Cette photo n\'a pas pu être lue ; choisissez-en une autre.',
  },
  'smAdjustProfilePhoto': {
    AppLanguage.fa: 'تنظیم عکس پروفایل',
    AppLanguage.en: 'Adjust profile photo',
    AppLanguage.ar: 'ضبط صورة الملف الشخصي',
    AppLanguage.es: 'Ajustar foto de perfil',
    AppLanguage.de: 'Profilfoto anpassen',
    AppLanguage.fr: 'Ajuster la photo de profil',
  },
  'smMoveThePhotoWithOneFingerAnd': {
    AppLanguage.fa:
        'عکس رو با انگشت جابه‌جا کن و با دو انگشت بزرگ‌ترش کن؛ همین دایره، عکس پروفایلت می‌شه.',
    AppLanguage.en:
        'Move the photo with one finger and zoom with two; this circle becomes your profile photo.',
    AppLanguage.ar:
        'حرّك الصورة بإصبع وكبّرها بإصبعين؛ هذه الدائرة تصبح صورة ملفك.',
    AppLanguage.es:
        'Mueve la foto con un dedo y amplíala con dos; este círculo será tu foto de perfil.',
    AppLanguage.de:
        'Bewege das Foto mit einem Finger und zoome mit zweien; dieser Kreis wird dein Profilfoto.',
    AppLanguage.fr:
        'Déplacez la photo d\'un doigt et zoomez avec deux ; ce cercle devient votre photo de profil.',
  },
  'smThisPhotoCouldNotBeRead': {
    AppLanguage.fa: 'این عکس خونده نشد',
    AppLanguage.en: 'This photo could not be read',
    AppLanguage.ar: 'تعذّرت قراءة هذه الصورة',
    AppLanguage.es: 'Esta foto no se pudo leer',
    AppLanguage.de: 'Dieses Foto konnte nicht gelesen werden',
    AppLanguage.fr: 'Cette photo n\'a pas pu être lue',
  },
  'smChooseAnotherPhotoFromTheGallery': {
    AppLanguage.fa: 'یه عکس دیگه از گالری انتخاب کن.',
    AppLanguage.en: 'Choose another photo from the gallery.',
    AppLanguage.ar: 'اختر صورة أخرى من المعرض.',
    AppLanguage.es: 'Elige otra foto de la galería.',
    AppLanguage.de: 'Wähle ein anderes Foto aus der Galerie.',
    AppLanguage.fr: 'Choisissez une autre photo dans la galerie.',
  },
  'smGoBack': {
    AppLanguage.fa: 'برگرد',
    AppLanguage.en: 'Go back',
    AppLanguage.ar: 'رجوع',
    AppLanguage.es: 'Volver',
    AppLanguage.de: 'Zurück',
    AppLanguage.fr: 'Retour',
  },
  'smPhotoCropFrameDragToMoveTwo': {
    AppLanguage.fa: 'قاب برش عکس؛ با کشیدن جابه‌جا کن، با دو انگشت بزرگ کن',
    AppLanguage.en: 'Photo crop frame; drag to move, two fingers to zoom',
    AppLanguage.ar: 'إطار قص الصورة؛ اسحب للتحريك، وإصبعان للتكبير',
    AppLanguage.es:
        'Marco de recorte; arrastra para mover, dos dedos para ampliar',
    AppLanguage.de:
        'Foto-Zuschnittrahmen; ziehen zum Bewegen, zwei Finger zum Zoomen',
    AppLanguage.fr:
        'Cadre de recadrage ; glisser pour déplacer, deux doigts pour zoomer',
  },
  'smThisIsGood': {
    AppLanguage.fa: 'همین خوبه',
    AppLanguage.en: 'This is good',
    AppLanguage.ar: 'هذا جيد',
    AppLanguage.es: 'Así está bien',
    AppLanguage.de: 'So ist es gut',
    AppLanguage.fr: 'C\'est bien ainsi',
  },
  'smFarvardin': {
    AppLanguage.fa: 'فروردین',
    AppLanguage.en: 'Farvardin',
    AppLanguage.ar: 'فروردين',
    AppLanguage.es: 'Farvardin',
    AppLanguage.de: 'Farvardin',
    AppLanguage.fr: 'Farvardin',
  },
  'smOrdibehesht': {
    AppLanguage.fa: 'اردیبهشت',
    AppLanguage.en: 'Ordibehesht',
    AppLanguage.ar: 'أرديبهشت',
    AppLanguage.es: 'Ordibehesht',
    AppLanguage.de: 'Ordibehesht',
    AppLanguage.fr: 'Ordibehesht',
  },
  'smKhordad': {
    AppLanguage.fa: 'خرداد',
    AppLanguage.en: 'Khordad',
    AppLanguage.ar: 'خرداد',
    AppLanguage.es: 'Khordad',
    AppLanguage.de: 'Khordad',
    AppLanguage.fr: 'Khordad',
  },
  'smTir': {
    AppLanguage.fa: 'تیر',
    AppLanguage.en: 'Tir',
    AppLanguage.ar: 'تير',
    AppLanguage.es: 'Tir',
    AppLanguage.de: 'Tir',
    AppLanguage.fr: 'Tir',
  },
  'smMordad': {
    AppLanguage.fa: 'مرداد',
    AppLanguage.en: 'Mordad',
    AppLanguage.ar: 'مرداد',
    AppLanguage.es: 'Mordad',
    AppLanguage.de: 'Mordad',
    AppLanguage.fr: 'Mordad',
  },
  'smShahrivar': {
    AppLanguage.fa: 'شهریور',
    AppLanguage.en: 'Shahrivar',
    AppLanguage.ar: 'شهريور',
    AppLanguage.es: 'Shahrivar',
    AppLanguage.de: 'Shahrivar',
    AppLanguage.fr: 'Shahrivar',
  },
  'smMehr': {
    AppLanguage.fa: 'مهر',
    AppLanguage.en: 'Mehr',
    AppLanguage.ar: 'مهر',
    AppLanguage.es: 'Mehr',
    AppLanguage.de: 'Mehr',
    AppLanguage.fr: 'Mehr',
  },
  'smAban': {
    AppLanguage.fa: 'آبان',
    AppLanguage.en: 'Aban',
    AppLanguage.ar: 'آبان',
    AppLanguage.es: 'Aban',
    AppLanguage.de: 'Aban',
    AppLanguage.fr: 'Aban',
  },
  'smAzar': {
    AppLanguage.fa: 'آذر',
    AppLanguage.en: 'Azar',
    AppLanguage.ar: 'آذر',
    AppLanguage.es: 'Azar',
    AppLanguage.de: 'Azar',
    AppLanguage.fr: 'Azar',
  },
  'smDey': {
    AppLanguage.fa: 'دی',
    AppLanguage.en: 'Dey',
    AppLanguage.ar: 'دي',
    AppLanguage.es: 'Dey',
    AppLanguage.de: 'Dey',
    AppLanguage.fr: 'Dey',
  },
  'smBahman': {
    AppLanguage.fa: 'بهمن',
    AppLanguage.en: 'Bahman',
    AppLanguage.ar: 'بهمن',
    AppLanguage.es: 'Bahman',
    AppLanguage.de: 'Bahman',
    AppLanguage.fr: 'Bahman',
  },
  'smEsfand': {
    AppLanguage.fa: 'اسفند',
    AppLanguage.en: 'Esfand',
    AppLanguage.ar: 'إسفند',
    AppLanguage.es: 'Esfand',
    AppLanguage.de: 'Esfand',
    AppLanguage.fr: 'Esfand',
  },
  'smYourBirthDate': {
    AppLanguage.fa: 'تاریخ تولدت',
    AppLanguage.en: 'Your birth date',
    AppLanguage.ar: 'تاريخ ميلادك',
    AppLanguage.es: 'Tu fecha de nacimiento',
    AppLanguage.de: 'Dein Geburtsdatum',
    AppLanguage.fr: 'Votre date de naissance',
  },
  'smOnlyYouSeeItForBirthdayWishes': {
    AppLanguage.fa: 'فقط خودت می‌بینیش؛ برای تبریک تولد و شخصی‌تر شدن باغت.',
    AppLanguage.en:
        'Only you see it; for birthday wishes and a more personal garden.',
    AppLanguage.ar: 'تراه أنت فقط؛ لتهنئة الميلاد وحديقة أكثر شخصية.',
    AppLanguage.es:
        'Solo tú lo ves; para felicitarte y un jardín más personal.',
    AppLanguage.de:
        'Nur du siehst es; für Geburtstagswünsche und einen persönlicheren Garten.',
    AppLanguage.fr:
        'Vous seul le voyez ; pour les vœux d\'anniversaire et un jardin plus personnel.',
  },
  'smThisDateHasNotComeYetChoose': {
    AppLanguage.fa: 'این تاریخ هنوز نیومده؛ تاریخ تولدت رو درست انتخاب کن.',
    AppLanguage.en:
        'This date has not come yet; choose your birth date correctly.',
    AppLanguage.ar: 'هذا التاريخ لم يأتِ بعد؛ اختر تاريخ ميلادك بشكل صحيح.',
    AppLanguage.es:
        'Esta fecha aún no llegó; elige bien tu fecha de nacimiento.',
    AppLanguage.de:
        'Dieses Datum liegt noch in der Zukunft; wähle dein Geburtsdatum richtig.',
    AppLanguage.fr:
        'Cette date n\'est pas encore arrivée ; choisissez correctement votre date de naissance.',
  },
  'smYearsOld': {
    AppLanguage.fa: '{0} — {1} ساله',
    AppLanguage.en: '{0} — {1} years old',
    AppLanguage.ar: '{0} — {1} سنة',
    AppLanguage.es: '{0} — {1} años',
    AppLanguage.de: '{0} — {1} Jahre alt',
    AppLanguage.fr: '{0} — {1} ans',
  },
  'smSaveBirthDate': {
    AppLanguage.fa: 'ثبت تاریخ تولد',
    AppLanguage.en: 'Save birth date',
    AppLanguage.ar: 'حفظ تاريخ الميلاد',
    AppLanguage.es: 'Guardar fecha de nacimiento',
    AppLanguage.de: 'Geburtsdatum speichern',
    AppLanguage.fr: 'Enregistrer la date de naissance',
  },
  'smDeleteBirthDate': {
    AppLanguage.fa: 'حذف تاریخ تولد',
    AppLanguage.en: 'Delete birth date',
    AppLanguage.ar: 'حذف تاريخ الميلاد',
    AppLanguage.es: 'Borrar fecha de nacimiento',
    AppLanguage.de: 'Geburtsdatum löschen',
    AppLanguage.fr: 'Supprimer la date de naissance',
  },
  'smTrialWeek': {
    AppLanguage.fa: 'هفتهٔ آزمایشی',
    AppLanguage.en: 'Trial week',
    AppLanguage.ar: 'أسبوع التجربة',
    AppLanguage.es: 'Semana de prueba',
    AppLanguage.de: 'Testwoche',
    AppLanguage.fr: 'Semaine d\'essai',
  },
  'smFree': {
    AppLanguage.fa: 'رایگان',
    AppLanguage.en: 'Free',
    AppLanguage.ar: 'مجاني',
    AppLanguage.es: 'Gratis',
    AppLanguage.de: 'Kostenlos',
    AppLanguage.fr: 'Gratuit',
  },
  'smMyProfile': {
    AppLanguage.fa: 'پروفایل من',
    AppLanguage.en: 'My profile',
    AppLanguage.ar: 'ملفي الشخصي',
    AppLanguage.es: 'Mi perfil',
    AppLanguage.de: 'Mein Profil',
    AppLanguage.fr: 'Mon profil',
  },
  'smEditProfile': {
    AppLanguage.fa: 'ویرایش پروفایل',
    AppLanguage.en: 'Edit profile',
    AppLanguage.ar: 'تعديل الملف الشخصي',
    AppLanguage.es: 'Editar perfil',
    AppLanguage.de: 'Profil bearbeiten',
    AppLanguage.fr: 'Modifier le profil',
  },
  'smSubscription': {
    AppLanguage.fa: 'اشتراک',
    AppLanguage.en: 'Subscription',
    AppLanguage.ar: 'الاشتراك',
    AppLanguage.es: 'Suscripción',
    AppLanguage.de: 'Abo',
    AppLanguage.fr: 'Abonnement',
  },
  'smFemale': {
    AppLanguage.fa: 'زن',
    AppLanguage.en: 'Female',
    AppLanguage.ar: 'أنثى',
    AppLanguage.es: 'Mujer',
    AppLanguage.de: 'Weiblich',
    AppLanguage.fr: 'Femme',
  },
  'smMale': {
    AppLanguage.fa: 'مرد',
    AppLanguage.en: 'Male',
    AppLanguage.ar: 'ذكر',
    AppLanguage.es: 'Hombre',
    AppLanguage.de: 'Männlich',
    AppLanguage.fr: 'Homme',
  },
  'smPreferNotToSay': {
    AppLanguage.fa: 'نمی‌خوام بگم',
    AppLanguage.en: 'Prefer not to say',
    AppLanguage.ar: 'أفضّل عدم القول',
    AppLanguage.es: 'Prefiero no decirlo',
    AppLanguage.de: 'Möchte ich nicht sagen',
    AppLanguage.fr: 'Je préfère ne pas le dire',
  },
  'smYourProfilePhoto': {
    AppLanguage.fa: 'عکس پروفایل تو',
    AppLanguage.en: 'Your profile photo',
    AppLanguage.ar: 'صورة ملفك الشخصي',
    AppLanguage.es: 'Tu foto de perfil',
    AppLanguage.de: 'Dein Profilfoto',
    AppLanguage.fr: 'Votre photo de profil',
  },
  'smProfileCouldNotBeRead': {
    AppLanguage.fa: 'خواندن پروفایل نشد',
    AppLanguage.en: 'Profile could not be read',
    AppLanguage.ar: 'تعذّرت قراءة الملف الشخصي',
    AppLanguage.es: 'No se pudo leer el perfil',
    AppLanguage.de: 'Profil konnte nicht gelesen werden',
    AppLanguage.fr: 'Le profil n\'a pas pu être lu',
  },
  'smYourNameCanBeAtMostCharacters': {
    AppLanguage.fa: 'نامت حداکثر {0} حرف باشه.',
    AppLanguage.en: 'Your name can be at most {0} characters.',
    AppLanguage.ar: 'اسمك بحد أقصى {0} حرفًا.',
    AppLanguage.es: 'Tu nombre puede tener como máximo {0} caracteres.',
    AppLanguage.de: 'Dein Name darf höchstens {0} Zeichen haben.',
    AppLanguage.fr: 'Votre nom peut contenir au maximum {0} caractères.',
  },
  'smYourProfilePhotoChanged': {
    AppLanguage.fa: 'عکس پروفایلت عوض شد.',
    AppLanguage.en: 'Your profile photo changed.',
    AppLanguage.ar: 'تغيّرت صورة ملفك.',
    AppLanguage.es: 'Tu foto de perfil cambió.',
    AppLanguage.de: 'Dein Profilfoto wurde geändert.',
    AppLanguage.fr: 'Votre photo de profil a changé.',
  },
  'smPhotoWasNotSelectedTryAgain': {
    AppLanguage.fa: 'عکس انتخاب نشد؛ دوباره تلاش کن.',
    AppLanguage.en: 'Photo was not selected; try again.',
    AppLanguage.ar: 'لم تُختر صورة؛ حاول مجددًا.',
    AppLanguage.es: 'No se seleccionó la foto; inténtalo de nuevo.',
    AppLanguage.de: 'Foto wurde nicht ausgewählt; versuche es erneut.',
    AppLanguage.fr: 'Photo non sélectionnée ; réessayez.',
  },
  'smYourProfilePhotoWasDeleted': {
    AppLanguage.fa: 'عکس پروفایلت حذف شد.',
    AppLanguage.en: 'Your profile photo was deleted.',
    AppLanguage.ar: 'حُذفت صورة ملفك.',
    AppLanguage.es: 'Tu foto de perfil se borró.',
    AppLanguage.de: 'Dein Profilfoto wurde gelöscht.',
    AppLanguage.fr: 'Votre photo de profil a été supprimée.',
  },
  'smProfilePhoto': {
    AppLanguage.fa: 'عکس پروفایل',
    AppLanguage.en: 'Profile photo',
    AppLanguage.ar: 'صورة الملف الشخصي',
    AppLanguage.es: 'Foto de perfil',
    AppLanguage.de: 'Profilfoto',
    AppLanguage.fr: 'Photo de profil',
  },
  'smTakeAPhoto': {
    AppLanguage.fa: 'عکس بگیر',
    AppLanguage.en: 'Take a photo',
    AppLanguage.ar: 'التقط صورة',
    AppLanguage.es: 'Tomar una foto',
    AppLanguage.de: 'Foto aufnehmen',
    AppLanguage.fr: 'Prendre une photo',
  },
  'smChooseFromGallery': {
    AppLanguage.fa: 'از گالری انتخاب کن',
    AppLanguage.en: 'Choose from gallery',
    AppLanguage.ar: 'اختر من المعرض',
    AppLanguage.es: 'Elegir de la galería',
    AppLanguage.de: 'Aus Galerie wählen',
    AppLanguage.fr: 'Choisir dans la galerie',
  },
  'smDeleteCurrentPhoto': {
    AppLanguage.fa: 'حذف عکس فعلی',
    AppLanguage.en: 'Delete current photo',
    AppLanguage.ar: 'حذف الصورة الحالية',
    AppLanguage.es: 'Borrar foto actual',
    AppLanguage.de: 'Aktuelles Foto löschen',
    AppLanguage.fr: 'Supprimer la photo actuelle',
  },
  'smGender': {
    AppLanguage.fa: 'جنسیت',
    AppLanguage.en: 'Gender',
    AppLanguage.ar: 'الجنس',
    AppLanguage.es: 'Género',
    AppLanguage.de: 'Geschlecht',
    AppLanguage.fr: 'Genre',
  },
  'smOptionalAndOnlyYouSeeIt': {
    AppLanguage.fa: 'اختیاریه و فقط خودت می‌بینیش.',
    AppLanguage.en: 'Optional, and only you see it.',
    AppLanguage.ar: 'اختياري، وتراه أنت فقط.',
    AppLanguage.es: 'Opcional, y solo tú lo ves.',
    AppLanguage.de: 'Optional, und nur du siehst es.',
    AppLanguage.fr: 'Facultatif, et vous seul le voyez.',
  },
  'smDonTSave': {
    AppLanguage.fa: 'ثبت نکن',
    AppLanguage.en: 'Don\'t save',
    AppLanguage.ar: 'لا تحفظ',
    AppLanguage.es: 'No guardar',
    AppLanguage.de: 'Nicht speichern',
    AppLanguage.fr: 'Ne pas enregistrer',
  },
  'smChangeProfilePhoto': {
    AppLanguage.fa: 'تغییر عکس پروفایل',
    AppLanguage.en: 'Change profile photo',
    AppLanguage.ar: 'تغيير صورة الملف الشخصي',
    AppLanguage.es: 'Cambiar foto de perfil',
    AppLanguage.de: 'Profilfoto ändern',
    AppLanguage.fr: 'Changer la photo de profil',
  },
  'smSetYourProfilePhoto': {
    AppLanguage.fa: 'عکس پروفایلت رو بذار',
    AppLanguage.en: 'Set your profile photo',
    AppLanguage.ar: 'ضع صورة ملفك',
    AppLanguage.es: 'Pon tu foto de perfil',
    AppLanguage.de: 'Profilfoto festlegen',
    AppLanguage.fr: 'Définir votre photo de profil',
  },
  'smBio': {
    AppLanguage.fa: 'بیو',
    AppLanguage.en: 'Bio',
    AppLanguage.ar: 'النبذة',
    AppLanguage.es: 'Biografía',
    AppLanguage.de: 'Bio',
    AppLanguage.fr: 'Bio',
  },
  'smASentenceAboutYourself': {
    AppLanguage.fa: 'یه جمله دربارهٔ خودت…',
    AppLanguage.en: 'A sentence about yourself…',
    AppLanguage.ar: 'جملة عن نفسك…',
    AppLanguage.es: 'Una frase sobre ti…',
    AppLanguage.de: 'Ein Satz über dich…',
    AppLanguage.fr: 'Une phrase sur vous…',
  },
  'smOf': {
    AppLanguage.fa: '{0} از {1}',
    AppLanguage.en: '{0} of {1}',
    AppLanguage.ar: '{0} من {1}',
    AppLanguage.es: '{0} de {1}',
    AppLanguage.de: '{0} von {1}',
    AppLanguage.fr: '{0} sur {1}',
  },
  'smPersonalInformation': {
    AppLanguage.fa: 'اطلاعات شخصی',
    AppLanguage.en: 'Personal information',
    AppLanguage.ar: 'المعلومات الشخصية',
    AppLanguage.es: 'Información personal',
    AppLanguage.de: 'Persönliche Daten',
    AppLanguage.fr: 'Informations personnelles',
  },
  'smBirthDate': {
    AppLanguage.fa: 'تاریخ تولد',
    AppLanguage.en: 'Birth date',
    AppLanguage.ar: 'تاريخ الميلاد',
    AppLanguage.es: 'Fecha de nacimiento',
    AppLanguage.de: 'Geburtsdatum',
    AppLanguage.fr: 'Date de naissance',
  },
  'smYourDayRhythm': {
    AppLanguage.fa: 'ریتم روزت',
    AppLanguage.en: 'Your day rhythm',
    AppLanguage.ar: 'إيقاع يومك',
    AppLanguage.es: 'El ritmo de tu día',
    AppLanguage.de: 'Dein Tagesrhythmus',
    AppLanguage.fr: 'Le rythme de votre journée',
  },
  'smAccount': {
    AppLanguage.fa: 'حساب',
    AppLanguage.en: 'Account',
    AppLanguage.ar: 'الحساب',
    AppLanguage.es: 'Cuenta',
    AppLanguage.de: 'Konto',
    AppLanguage.fr: 'Compte',
  },
  'smYourGardenName': {
    AppLanguage.fa: 'اسم باغت',
    AppLanguage.en: 'Your garden name',
    AppLanguage.ar: 'اسم حديقتك',
    AppLanguage.es: 'Nombre de tu jardín',
    AppLanguage.de: 'Dein Gartenname',
    AppLanguage.fr: 'Nom de votre jardin',
  },
  'smNoNameYet': {
    AppLanguage.fa: 'هنوز اسمی نداره',
    AppLanguage.en: 'No name yet',
    AppLanguage.ar: 'لا اسم بعد',
    AppLanguage.es: 'Aún sin nombre',
    AppLanguage.de: 'Noch kein Name',
    AppLanguage.fr: 'Pas encore de nom',
  },
  'smNameCannotBeEmpty': {
    AppLanguage.fa: 'نام نمی‌تواند خالی باشد.',
    AppLanguage.en: 'Name cannot be empty.',
    AppLanguage.ar: 'لا يمكن أن يكون الاسم فارغًا.',
    AppLanguage.es: 'El nombre no puede estar vacío.',
    AppLanguage.de: 'Der Name darf nicht leer sein.',
    AppLanguage.fr: 'Le nom ne peut pas être vide.',
  },
  'smSaveToFile': {
    AppLanguage.fa: 'ذخیره در فایل',
    AppLanguage.en: 'Save to file',
    AppLanguage.ar: 'حفظ في ملف',
    AppLanguage.es: 'Guardar en archivo',
    AppLanguage.de: 'In Datei speichern',
    AppLanguage.fr: 'Enregistrer dans un fichier',
  },
  'smYouChooseWhereItIsSaved': {
    AppLanguage.fa: 'خودت انتخاب می‌کنی کجا ذخیره بشه.',
    AppLanguage.en: 'You choose where it is saved.',
    AppLanguage.ar: 'أنت تختار أين يُحفظ.',
    AppLanguage.es: 'Tú eliges dónde se guarda.',
    AppLanguage.de: 'Du wählst, wo es gespeichert wird.',
    AppLanguage.fr: 'Vous choisissez où l\'enregistrer.',
  },
  'smShare': {
    AppLanguage.fa: 'اشتراک‌گذاری',
    AppLanguage.en: 'Share',
    AppLanguage.ar: 'مشاركة',
    AppLanguage.es: 'Compartir',
    AppLanguage.de: 'Teilen',
    AppLanguage.fr: 'Partager',
  },
  'smSendItToYourselfEGTo': {
    AppLanguage.fa: 'بفرستش برای خودت؛ مثلاً به پیام‌رسان یا ایمیلت.',
    AppLanguage.en: 'Send it to yourself; e.g. to your messenger or email.',
    AppLanguage.ar: 'أرسله لنفسك؛ مثلًا إلى مراسلتك أو بريدك.',
    AppLanguage.es: 'Envíatelo a ti mismo; ej. a tu mensajería o correo.',
    AppLanguage.de:
        'Schick es dir selbst; z. B. an deinen Messenger oder deine E-Mail.',
    AppLanguage.fr: 'Envoyez-le-vous ; par ex. sur votre messagerie ou e-mail.',
  },
  'smCreatingEncryptedBackup': {
    AppLanguage.fa: 'در حال ساخت پشتیبان رمزدار…',
    AppLanguage.en: 'Creating encrypted backup…',
    AppLanguage.ar: 'جارٍ إنشاء نسخة مشفرة…',
    AppLanguage.es: 'Creando copia cifrada…',
    AppLanguage.de: 'Verschlüsseltes Backup wird erstellt…',
    AppLanguage.fr: 'Création de la sauvegarde chiffrée…',
  },
  'smBackupFailedTryOnceMore': {
    AppLanguage.fa: 'پشتیبان‌گیری نشد. یه بار دیگه تلاش کن.',
    AppLanguage.en: 'Backup failed. Try once more.',
    AppLanguage.ar: 'فشل النسخ الاحتياطي. حاول مرة أخرى.',
    AppLanguage.es: 'La copia falló. Inténtalo otra vez.',
    AppLanguage.de: 'Backup fehlgeschlagen. Versuche es noch einmal.',
    AppLanguage.fr: 'La sauvegarde a échoué. Réessayez.',
  },
  'smSaveBackup': {
    AppLanguage.fa: 'ذخیرهٔ پشتیبان',
    AppLanguage.en: 'Save backup',
    AppLanguage.ar: 'حفظ النسخة الاحتياطية',
    AppLanguage.es: 'Guardar copia',
    AppLanguage.de: 'Backup speichern',
    AppLanguage.fr: 'Enregistrer la sauvegarde',
  },
  'smEncryptedBackupSavedKeepYourPasswordSomewhere': {
    AppLanguage.fa:
        'پشتیبان رمزدار ذخیره شد. رمزت رو یه جای امن نگه دار؛ بدون رمز هیچ‌کس نمی‌تونه بازش کنه.',
    AppLanguage.en:
        'Encrypted backup saved. Keep your password somewhere safe; without it nobody can open it.',
    AppLanguage.ar:
        'حُفظت النسخة المشفرة. احفظ كلمة المرور في مكان آمن؛ بدونها لا يستطيع أحد فتحها.',
    AppLanguage.es:
        'Copia cifrada guardada. Guarda tu contraseña en un lugar seguro; sin ella nadie puede abrirla.',
    AppLanguage.de:
        'Verschlüsseltes Backup gespeichert. Bewahre dein Passwort sicher auf; ohne es kann es niemand öffnen.',
    AppLanguage.fr:
        'Sauvegarde chiffrée enregistrée. Gardez votre mot de passe en lieu sûr ; sans lui, personne ne peut l\'ouvrir.',
  },
  'smPersonalLifeOsBackup': {
    AppLanguage.fa: 'پشتیبان سیستم زندگی شخصی',
    AppLanguage.en: 'Personal Life OS backup',
    AppLanguage.ar: 'نسخة نظام الحياة الشخصية الاحتياطية',
    AppLanguage.es: 'Copia de Personal Life OS',
    AppLanguage.de: 'Personal Life OS Backup',
    AppLanguage.fr: 'Sauvegarde Personal Life OS',
  },
  'smEncryptedPersonalLifeOsBackupFile': {
    AppLanguage.fa: 'فایل پشتیبان رمزدار سیستم زندگی شخصی',
    AppLanguage.en: 'Encrypted Personal Life OS backup file',
    AppLanguage.ar: 'ملف نسخة نظام الحياة الشخصية المشفر',
    AppLanguage.es: 'Archivo de copia cifrada de Personal Life OS',
    AppLanguage.de: 'Verschlüsselte Personal Life OS Backup-Datei',
    AppLanguage.fr: 'Fichier de sauvegarde chiffrée Personal Life OS',
  },
  'smEncryptedBackupSentKeepYourPasswordSomewhere': {
    AppLanguage.fa:
        'پشتیبان رمزدار فرستاده شد. رمزت رو یه جای امن نگه دار؛ بدون رمز هیچ‌کس نمی‌تونه بازش کنه.',
    AppLanguage.en:
        'Encrypted backup sent. Keep your password somewhere safe; without it nobody can open it.',
    AppLanguage.ar:
        'أُرسلت النسخة المشفرة. احفظ كلمة المرور في مكان آمن؛ بدونها لا يستطيع أحد فتحها.',
    AppLanguage.es:
        'Copia cifrada enviada. Guarda tu contraseña en un lugar seguro; sin ella nadie puede abrirla.',
    AppLanguage.de:
        'Verschlüsseltes Backup gesendet. Bewahre dein Passwort sicher auf; ohne es kann es niemand öffnen.',
    AppLanguage.fr:
        'Sauvegarde chiffrée envoyée. Gardez votre mot de passe en lieu sûr ; sans lui, personne ne peut l\'ouvrir.',
  },
  'smAnAutomaticCopyIsKeptOnThis': {
    AppLanguage.fa:
        'هر روز یه نسخهٔ خودکار روی همین گوشی نگه داشته می‌شه (۷ نسخهٔ آخر). هنوز نسخه‌ای ساخته نشده.',
    AppLanguage.en:
        'An automatic copy is kept on this phone every day (last 7). No copy has been made yet.',
    AppLanguage.ar:
        'تُحفظ نسخة تلقائية على هذا الهاتف كل يوم (آخر ٧). لم تُنشأ نسخة بعد.',
    AppLanguage.es:
        'Se guarda una copia automática en este teléfono cada día (últimas 7). Aún no se creó ninguna.',
    AppLanguage.de:
        'Jeden Tag wird eine automatische Kopie auf diesem Handy aufbewahrt (letzte 7). Noch wurde keine erstellt.',
    AppLanguage.fr:
        'Une copie automatique est conservée sur ce téléphone chaque jour (7 dernières). Aucune copie pour l\'instant.',
  },
  'smLatestAutomaticCopyCopiesKeptOnThis': {
    AppLanguage.fa:
        'آخرین نسخهٔ خودکار: {0} — {1} نسخه روی همین گوشی نگه داشته شده.',
    AppLanguage.en:
        'Latest automatic copy: {0} — {1} copies kept on this phone.',
    AppLanguage.ar: 'أحدث نسخة تلقائية: {0} — {1} نسخة محفوظة على هذا الهاتف.',
    AppLanguage.es:
        'Última copia automática: {0} — {1} copias guardadas en este teléfono.',
    AppLanguage.de:
        'Neueste automatische Kopie: {0} — {1} Kopien auf diesem Handy.',
    AppLanguage.fr:
        'Dernière copie automatique : {0} — {1} copies conservées sur ce téléphone.',
  },
  'smBackupAndRestore': {
    AppLanguage.fa: 'پشتیبان‌گیری و بازیابی',
    AppLanguage.en: 'Backup and restore',
    AppLanguage.ar: 'النسخ الاحتياطي والاستعادة',
    AppLanguage.es: 'Copia y restauración',
    AppLanguage.de: 'Backup und Wiederherstellung',
    AppLanguage.fr: 'Sauvegarde et restauration',
  },
  'smCreateEncryptedBackup': {
    AppLanguage.fa: 'ساخت پشتیبان رمزدار',
    AppLanguage.en: 'Create encrypted backup',
    AppLanguage.ar: 'إنشاء نسخة مشفرة',
    AppLanguage.es: 'Crear copia cifrada',
    AppLanguage.de: 'Verschlüsseltes Backup erstellen',
    AppLanguage.fr: 'Créer une sauvegarde chiffrée',
  },
  'smItLocksWithAPasswordYouChoose': {
    AppLanguage.fa:
        'با رمزی که خودت انتخاب می‌کنی قفل می‌شه؛ ذخیره‌اش کن یا برای خودت بفرستش.',
    AppLanguage.en:
        'It locks with a password you choose; save it or send it to yourself.',
    AppLanguage.ar: 'تُقفل بكلمة مرور تختارها؛ احفظها أو أرسلها لنفسك.',
    AppLanguage.es:
        'Se bloquea con una contraseña que eliges; guárdala o envíatela.',
    AppLanguage.de:
        'Es wird mit einem Passwort deiner Wahl gesperrt; speichere es oder schick es dir selbst.',
    AppLanguage.fr:
        'Elle se verrouille avec un mot de passe de votre choix ; enregistrez-la ou envoyez-la-vous.',
  },
  'smRestoreFromBackupFile': {
    AppLanguage.fa: 'بازیابی از فایل پشتیبان',
    AppLanguage.en: 'Restore from backup file',
    AppLanguage.ar: 'الاستعادة من ملف نسخة احتياطية',
    AppLanguage.es: 'Restaurar desde archivo de copia',
    AppLanguage.de: 'Aus Backup-Datei wiederherstellen',
    AppLanguage.fr: 'Restaurer depuis un fichier de sauvegarde',
  },
  'smChooseTheBackupFileBeforeRestoringI': {
    AppLanguage.fa:
        'فایل پشتیبان رو انتخاب کن؛ قبل از بازیابی نشونت می‌دم چی توشه.',
    AppLanguage.en:
        'Choose the backup file; before restoring I will show you what is inside.',
    AppLanguage.ar: 'اختر ملف النسخة؛ قبل الاستعادة سأريك ما فيه.',
    AppLanguage.es:
        'Elige el archivo de copia; antes de restaurar te mostraré qué contiene.',
    AppLanguage.de:
        'Wähle die Backup-Datei; vor der Wiederherstellung zeige ich dir, was darin ist.',
    AppLanguage.fr:
        'Choisissez le fichier de sauvegarde ; avant la restauration, je vous montrerai son contenu.',
  },
  'smAutomaticBackupsOnThisPhone': {
    AppLanguage.fa: 'پشتیبان‌های خودکار این گوشی',
    AppLanguage.en: 'Automatic backups on this phone',
    AppLanguage.ar: 'النسخ التلقائية على هذا الهاتف',
    AppLanguage.es: 'Copias automáticas en este teléfono',
    AppLanguage.de: 'Automatische Backups auf diesem Handy',
    AppLanguage.fr: 'Sauvegardes automatiques sur ce téléphone',
  },
  'smDailyAutomaticCreationIsPremiumManualEncrypted': {
    AppLanguage.fa:
        'ساخت روزانهٔ خودکار پریمیومه؛ پشتیبان دستی رمزدار همیشه رایگانه{0}',
    AppLanguage.en:
        'Daily automatic creation is Premium; manual encrypted backup is always free{0}',
    AppLanguage.ar:
        'الإنشاء اليومي التلقائي بريميوم؛ النسخ اليدوي المشفر مجاني دائمًا{0}',
    AppLanguage.es:
        'La creación automática diaria es Premium; la copia manual cifrada siempre es gratis{0}',
    AppLanguage.de:
        'Tägliche automatische Erstellung ist Premium; manuelles verschlüsseltes Backup ist immer kostenlos{0}',
    AppLanguage.fr:
        'La création automatique quotidienne est Premium ; la sauvegarde manuelle chiffrée reste gratuite{0}',
  },
  'smChooseBackupFile': {
    AppLanguage.fa: 'انتخاب فایل پشتیبان',
    AppLanguage.en: 'Choose backup file',
    AppLanguage.ar: 'اختر ملف النسخة الاحتياطية',
    AppLanguage.es: 'Elegir archivo de copia',
    AppLanguage.de: 'Backup-Datei wählen',
    AppLanguage.fr: 'Choisir le fichier de sauvegarde',
  },
  'smThisFileCouldNotBeReadTry': {
    AppLanguage.fa: 'این فایل خونده نشد. یه بار دیگه تلاش کن.',
    AppLanguage.en: 'This file could not be read. Try once more.',
    AppLanguage.ar: 'تعذّرت قراءة هذا الملف. حاول مرة أخرى.',
    AppLanguage.es: 'Este archivo no se pudo leer. Inténtalo otra vez.',
    AppLanguage.de:
        'Diese Datei konnte nicht gelesen werden. Versuche es noch einmal.',
    AppLanguage.fr: 'Ce fichier n\'a pas pu être lu. Réessayez.',
  },
  'smCheckingBackup': {
    AppLanguage.fa: 'در حال بررسی پشتیبان…',
    AppLanguage.en: 'Checking backup…',
    AppLanguage.ar: 'جارٍ فحص النسخة الاحتياطية…',
    AppLanguage.es: 'Comprobando la copia…',
    AppLanguage.de: 'Backup wird geprüft…',
    AppLanguage.fr: 'Vérification de la sauvegarde…',
  },
  'smThisBackupDidNotOpenTryOnce': {
    AppLanguage.fa: 'این پشتیبان باز نشد. یه بار دیگه تلاش کن.',
    AppLanguage.en: 'This backup did not open. Try once more.',
    AppLanguage.ar: 'لم تُفتح هذه النسخة. حاول مرة أخرى.',
    AppLanguage.es: 'Esta copia no se abrió. Inténtalo otra vez.',
    AppLanguage.de:
        'Dieses Backup ließ sich nicht öffnen. Versuche es noch einmal.',
    AppLanguage.fr: 'Cette sauvegarde ne s\'est pas ouverte. Réessayez.',
  },
  'smChooseACopyToRestore': {
    AppLanguage.fa: 'یه نسخه رو برای بازیابی انتخاب کن:',
    AppLanguage.en: 'Choose a copy to restore:',
    AppLanguage.ar: 'اختر نسخة للاستعادة:',
    AppLanguage.es: 'Elige una copia para restaurar:',
    AppLanguage.de: 'Wähle eine Kopie zur Wiederherstellung:',
    AppLanguage.fr: 'Choisissez une copie à restaurer :',
  },
  'smThisAutomaticBackupDidNotOpenTry': {
    AppLanguage.fa: 'این پشتیبان خودکار باز نشد. یه نسخهٔ دیگه رو امتحان کن.',
    AppLanguage.en: 'This automatic backup did not open. Try another copy.',
    AppLanguage.ar: 'لم تُفتح هذه النسخة التلقائية. جرّب نسخة أخرى.',
    AppLanguage.es: 'Esta copia automática no se abrió. Prueba otra.',
    AppLanguage.de:
        'Dieses automatische Backup ließ sich nicht öffnen. Versuche eine andere Kopie.',
    AppLanguage.fr:
        'Cette sauvegarde automatique ne s\'est pas ouverte. Essayez une autre copie.',
  },
  'smBackupDate': {
    AppLanguage.fa: 'تاریخ پشتیبان: {0}',
    AppLanguage.en: 'Backup date: {0}',
    AppLanguage.ar: 'تاريخ النسخة: {0}',
    AppLanguage.es: 'Fecha de la copia: {0}',
    AppLanguage.de: 'Backup-Datum: {0}',
    AppLanguage.fr: 'Date de la sauvegarde : {0}',
  },
  'smThisBackupIsFromAnOldApp': {
    AppLanguage.fa: 'این پشتیبان از نسخهٔ قدیمی برنامه‌ست و رمز نداره.',
    AppLanguage.en:
        'This backup is from an old app version and has no password.',
    AppLanguage.ar: 'هذه النسخة من إصدار قديم للتطبيق وليس لها كلمة مرور.',
    AppLanguage.es:
        'Esta copia es de una versión antigua y no tiene contraseña.',
    AppLanguage.de:
        'Dieses Backup stammt aus einer alten App-Version und hat kein Passwort.',
    AppLanguage.fr:
        'Cette sauvegarde vient d\'une ancienne version et n\'a pas de mot de passe.',
  },
  'smThisBackupIsEmptyThereIsNothing': {
    AppLanguage.fa: 'این پشتیبان خالیه؛ چیزی برای بازیابی نداره.',
    AppLanguage.en: 'This backup is empty; there is nothing to restore.',
    AppLanguage.ar: 'هذه النسخة فارغة؛ لا شيء لاستعادته.',
    AppLanguage.es: 'Esta copia está vacía; no hay nada que restaurar.',
    AppLanguage.de:
        'Dieses Backup ist leer; es gibt nichts wiederherzustellen.',
    AppLanguage.fr: 'Cette sauvegarde est vide ; rien à restaurer.',
  },
  'smRestoreForSure': {
    AppLanguage.fa: 'بازیابی قطعی بشه؟',
    AppLanguage.en: 'Restore for sure?',
    AppLanguage.ar: 'الاستعادة نهائيًا؟',
    AppLanguage.es: '¿Restaurar seguro?',
    AppLanguage.de: 'Wirklich wiederherstellen?',
    AppLanguage.fr: 'Restaurer définitivement ?',
  },
  'smWithRestoreYourCurrentDataIsReplaced': {
    AppLanguage.fa:
        '{0}\n\nبا بازیابی، اطلاعات فعلیت با اطلاعات این پشتیبان جایگزین می‌شه. قبلش خودم یه نسخه از وضعیت فعلی نگه می‌دارم تا اگه پشیمون شدی، بتونی برگردی.',
    AppLanguage.en:
        '{0}\n\nWith restore, your current data is replaced by this backup\'s data. Beforehand I keep a copy of the current state myself, so if you change your mind you can go back.',
    AppLanguage.ar:
        '{0}\n\nبالاستعادة تُستبدل بياناتك الحالية ببيانات هذه النسخة. قبل ذلك أحتفظ بنسخة من الحالة الحالية، فإذا غيّرت رأيك يمكنك الرجوع.',
    AppLanguage.es:
        '{0}\n\nAl restaurar, tus datos actuales se reemplazan por los de esta copia. Antes guardo una copia del estado actual, para que si cambias de opinión puedas volver.',
    AppLanguage.de:
        '{0}\n\nBei der Wiederherstellung werden deine aktuellen Daten durch die dieses Backups ersetzt. Vorher behalte ich eine Kopie des aktuellen Stands, damit du zurück kannst, falls du es dir anders überlegst.',
    AppLanguage.fr:
        '{0}\n\nAvec la restauration, vos données actuelles sont remplacées par celles de cette sauvegarde. Avant, je garde une copie de l\'état actuel, pour revenir en arrière si vous changez d\'avis.',
  },
  'smNoIChangedMyMind': {
    AppLanguage.fa: 'نه، منصرف شدم',
    AppLanguage.en: 'No, I changed my mind',
    AppLanguage.ar: 'لا، غيّرت رأيي',
    AppLanguage.es: 'No, cambié de opinión',
    AppLanguage.de: 'Nein, ich habe es mir anders überlegt',
    AppLanguage.fr: 'Non, j\'ai changé d\'avis',
  },
  'smYesRestore': {
    AppLanguage.fa: 'آره، بازیابی کن',
    AppLanguage.en: 'Yes, restore',
    AppLanguage.ar: 'نعم، استعد',
    AppLanguage.es: 'Sí, restaurar',
    AppLanguage.de: 'Ja, wiederherstellen',
    AppLanguage.fr: 'Oui, restaurer',
  },
  'smRestoring': {
    AppLanguage.fa: 'در حال بازیابی…',
    AppLanguage.en: 'Restoring…',
    AppLanguage.ar: 'جارٍ الاستعادة…',
    AppLanguage.es: 'Restaurando…',
    AppLanguage.de: 'Wiederherstellung…',
    AppLanguage.fr: 'Restauration…',
  },
  'smRestoreCompleteIAlsoKeptACopy': {
    AppLanguage.fa: 'بازیابی کامل شد. از وضعیت قبلی هم یه نسخه نگه داشتم.',
    AppLanguage.en:
        'Restore complete. I also kept a copy of the previous state.',
    AppLanguage.ar: 'اكتملت الاستعادة. احتفظت أيضًا بنسخة من الحالة السابقة.',
    AppLanguage.es:
        'Restauración completa. También guardé una copia del estado anterior.',
    AppLanguage.de:
        'Wiederherstellung abgeschlossen. Ich habe auch eine Kopie des vorherigen Stands behalten.',
    AppLanguage.fr:
        'Restauration terminée. J\'ai aussi gardé une copie de l\'état précédent.',
  },
  'smRestoreComplete': {
    AppLanguage.fa: 'بازیابی کامل شد.',
    AppLanguage.en: 'Restore complete.',
    AppLanguage.ar: 'اكتملت الاستعادة.',
    AppLanguage.es: 'Restauración completa.',
    AppLanguage.de: 'Wiederherstellung abgeschlossen.',
    AppLanguage.fr: 'Restauration terminée.',
  },
  'smRestoreFailedAndYourCurrentDataStayed': {
    AppLanguage.fa:
        'بازیابی نشد و اطلاعات فعلیت دست‌نخورده موند. یه بار دیگه تلاش کن.',
    AppLanguage.en:
        'Restore failed and your current data stayed untouched. Try once more.',
    AppLanguage.ar:
        'فشلت الاستعادة وبقيت بياناتك الحالية دون مساس. حاول مرة أخرى.',
    AppLanguage.es:
        'La restauración falló y tus datos actuales quedaron intactos. Inténtalo otra vez.',
    AppLanguage.de:
        'Wiederherstellung fehlgeschlagen, deine aktuellen Daten blieben unberührt. Versuche es noch einmal.',
    AppLanguage.fr:
        'La restauration a échoué et vos données actuelles sont intactes. Réessayez.',
  },
  'smAt2': {
    AppLanguage.fa: '{0}، ساعت {1}',
    AppLanguage.en: '{0}, at {1}',
    AppLanguage.ar: '{0}، الساعة {1}',
    AppLanguage.es: '{0}, a las {1}',
    AppLanguage.de: '{0}, um {1}',
    AppLanguage.fr: '{0}, à {1}',
  },
  'smWaitAMomentIAmDoingIt': {
    AppLanguage.fa: 'یه لحظه صبر کن؛ دارم با دقت انجامش می‌دم.',
    AppLanguage.en: 'Wait a moment; I am doing it carefully.',
    AppLanguage.ar: 'انتظر لحظة؛ أفعل ذلك بعناية.',
    AppLanguage.es: 'Espera un momento; lo estoy haciendo con cuidado.',
    AppLanguage.de: 'Einen Moment; ich mache es sorgfältig.',
    AppLanguage.fr: 'Un instant ; je le fais avec soin.',
  },
  'smChooseTheBackupPassword': {
    AppLanguage.fa: 'رمز پشتیبان رو انتخاب کن',
    AppLanguage.en: 'Choose the backup password',
    AppLanguage.ar: 'اختر كلمة مرور النسخة الاحتياطية',
    AppLanguage.es: 'Elige la contraseña de la copia',
    AppLanguage.de: 'Backup-Passwort wählen',
    AppLanguage.fr: 'Choisissez le mot de passe de la sauvegarde',
  },
  'smBackupPassword': {
    AppLanguage.fa: 'رمز پشتیبان',
    AppLanguage.en: 'Backup password',
    AppLanguage.ar: 'كلمة مرور النسخة الاحتياطية',
    AppLanguage.es: 'Contraseña de la copia',
    AppLanguage.de: 'Backup-Passwort',
    AppLanguage.fr: 'Mot de passe de la sauvegarde',
  },
  'smNeverMind': {
    AppLanguage.fa: 'بی‌خیال',
    AppLanguage.en: 'Never mind',
    AppLanguage.ar: 'لا بأس',
    AppLanguage.es: 'Déjalo',
    AppLanguage.de: 'Lass gut sein',
    AppLanguage.fr: 'Laisser tomber',
  },
  'smContinue': {
    AppLanguage.fa: 'ادامه',
    AppLanguage.en: 'Continue',
    AppLanguage.ar: 'متابعة',
    AppLanguage.es: 'Continuar',
    AppLanguage.de: 'Weiter',
    AppLanguage.fr: 'Continuer',
  },
  'smOpenIt': {
    AppLanguage.fa: 'بازش کن',
    AppLanguage.en: 'Open it',
    AppLanguage.ar: 'افتحها',
    AppLanguage.es: 'Abrirla',
    AppLanguage.de: 'Öffnen',
    AppLanguage.fr: 'L\'ouvrir',
  },
  'smYourPasswordShouldBeAtLeastCharacters': {
    AppLanguage.fa: 'رمزت حداقل ۸ حرف باشه تا امن بمونه.',
    AppLanguage.en:
        'Your password should be at least 8 characters to stay safe.',
    AppLanguage.ar: 'كلمة المرور ٨ أحرف على الأقل لتبقى آمنة.',
    AppLanguage.es:
        'Tu contraseña debe tener al menos 8 caracteres para ser segura.',
    AppLanguage.de:
        'Dein Passwort sollte mindestens 8 Zeichen haben, um sicher zu bleiben.',
    AppLanguage.fr:
        'Votre mot de passe doit comporter au moins 8 caractères pour rester sûr.',
  },
  'smTheTwoPasswordsDoNotMatchEnter': {
    AppLanguage.fa: 'دو تا رمز یکی نیستن. دوباره واردشون کن.',
    AppLanguage.en: 'The two passwords do not match. Enter them again.',
    AppLanguage.ar: 'كلمتا المرور غير متطابقتين. أدخلهما مجددًا.',
    AppLanguage.es: 'Las dos contraseñas no coinciden. Ingrésalas de nuevo.',
    AppLanguage.de:
        'Die beiden Passwörter stimmen nicht überein. Gib sie erneut ein.',
    AppLanguage.fr:
        'Les deux mots de passe ne correspondent pas. Saisissez-les à nouveau.',
  },
  'smEnterThisBackupSPassword': {
    AppLanguage.fa: 'رمز این پشتیبان رو وارد کن.',
    AppLanguage.en: 'Enter this backup\'s password.',
    AppLanguage.ar: 'أدخل كلمة مرور هذه النسخة.',
    AppLanguage.es: 'Ingresa la contraseña de esta copia.',
    AppLanguage.de: 'Gib das Passwort dieses Backups ein.',
    AppLanguage.fr: 'Saisissez le mot de passe de cette sauvegarde.',
  },
  'smThisPasswordIsTheBackupSLock': {
    AppLanguage.fa:
        'این رمز قفل پشتیبانه. جایی بنویسش و نگهش دار؛ اگه یادت بره، هیچ راهی برای بازکردن این پشتیبان نیست — حتی برای خود برنامه.',
    AppLanguage.en:
        'This password is the backup\'s lock. Write it down and keep it; if you forget it, there is no way to open this backup — not even for the app itself.',
    AppLanguage.ar:
        'هذه الكلمة هي قفل النسخة. اكتبها واحفظها؛ إن نسيتها فلا سبيل لفتح هذه النسخة — ولا حتى للتطبيق نفسه.',
    AppLanguage.es:
        'Esta contraseña es el bloqueo de la copia. Escríbela y guárdala; si la olvidas, no hay forma de abrir esta copia, ni siquiera para la app.',
    AppLanguage.de:
        'Dieses Passwort ist das Schloss des Backups. Schreib es auf und bewahre es; wenn du es vergisst, gibt es keinen Weg, dieses Backup zu öffnen — nicht einmal für die App selbst.',
    AppLanguage.fr:
        'Ce mot de passe est le verrou de la sauvegarde. Notez-le et gardez-le ; si vous l\'oubliez, aucun moyen d\'ouvrir cette sauvegarde — même pas pour l\'app.',
  },
  'smEnterThisBackupSPasswordSoI': {
    AppLanguage.fa: 'رمز این پشتیبان رو وارد کن تا بازش کنم.',
    AppLanguage.en: 'Enter this backup\'s password so I can open it.',
    AppLanguage.ar: 'أدخل كلمة مرور هذه النسخة لأفتحها.',
    AppLanguage.es: 'Ingresa la contraseña de esta copia para abrirla.',
    AppLanguage.de:
        'Gib das Passwort dieses Backups ein, damit ich es öffnen kann.',
    AppLanguage.fr:
        'Saisissez le mot de passe de cette sauvegarde pour que je l\'ouvre.',
  },
  'smPassword': {
    AppLanguage.fa: 'رمز',
    AppLanguage.en: 'Password',
    AppLanguage.ar: 'كلمة المرور',
    AppLanguage.es: 'Contraseña',
    AppLanguage.de: 'Passwort',
    AppLanguage.fr: 'Mot de passe',
  },
  'smHidePassword': {
    AppLanguage.fa: 'پنهان‌کردن رمز',
    AppLanguage.en: 'Hide password',
    AppLanguage.ar: 'إخفاء كلمة المرور',
    AppLanguage.es: 'Ocultar contraseña',
    AppLanguage.de: 'Passwort verbergen',
    AppLanguage.fr: 'Masquer le mot de passe',
  },
  'smShowPassword': {
    AppLanguage.fa: 'دیدن رمز',
    AppLanguage.en: 'Show password',
    AppLanguage.ar: 'إظهار كلمة المرور',
    AppLanguage.es: 'Mostrar contraseña',
    AppLanguage.de: 'Passwort anzeigen',
    AppLanguage.fr: 'Afficher le mot de passe',
  },
  'smRepeatPassword': {
    AppLanguage.fa: 'تکرار رمز',
    AppLanguage.en: 'Repeat password',
    AppLanguage.ar: 'تكرار كلمة المرور',
    AppLanguage.es: 'Repetir contraseña',
    AppLanguage.de: 'Passwort wiederholen',
    AppLanguage.fr: 'Répéter le mot de passe',
  },
  'smSettingsDidNotOpenTurnItOn': {
    AppLanguage.fa:
        'تنظیمات باز نشد؛ از تنظیمات گوشی ← برنامه‌ها ← «سیستم زندگی شخصی» ← اعلان‌ها، روشنش کن.',
    AppLanguage.en:
        'Settings did not open; turn it on from phone Settings → Apps → “Personal Life OS” → Notifications.',
    AppLanguage.ar:
        'لم تُفتح الإعدادات؛ فعّله من إعدادات الهاتف ← التطبيقات ← «نظام الحياة الشخصية» ← الإشعارات.',
    AppLanguage.es:
        'Ajustes no se abrió; actívalo desde Ajustes del teléfono → Apps → «Personal Life OS» → Notificaciones.',
    AppLanguage.de:
        'Einstellungen ließen sich nicht öffnen; schalte es über Handy-Einstellungen → Apps → „Personal Life OS“ → Benachrichtigungen ein.',
    AppLanguage.fr:
        'Les Réglages ne se sont pas ouverts ; activez-le via Réglages du téléphone → Apps → « Personal Life OS » → Notifications.',
  },
  'smLastReminderRestore': {
    AppLanguage.fa: 'آخرین بازیابی یادآورها',
    AppLanguage.en: 'Last reminder restore',
    AppLanguage.ar: 'آخر استعادة للتذكيرات',
    AppLanguage.es: 'Última restauración de recordatorios',
    AppLanguage.de: 'Letzte Erinnerungs-Wiederherstellung',
    AppLanguage.fr: 'Dernière restauration des rappels',
  },
  'smAfterPhoneRestartTimeOrTimeZone': {
    AppLanguage.fa:
        '{0}\nبعد از ری‌استارت گوشی، تغییر ساعت یا منطقهٔ زمانی و به‌روزرسانی برنامه، یادآورهایت خودکار دوباره ثبت می‌شوند.',
    AppLanguage.en:
        '{0}\nAfter phone restart, time or time-zone change and app update, your reminders are re-registered automatically.',
    AppLanguage.ar:
        '{0}\nبعد إعادة تشغيل الهاتف أو تغيير الوقت أو المنطقة الزمنية وتحديث التطبيق، تُعاد تسجيل تذكيراتك تلقائيًا.',
    AppLanguage.es:
        '{0}\nTras reiniciar el teléfono, cambiar la hora o zona horaria y actualizar la app, tus recordatorios se vuelven a registrar automáticamente.',
    AppLanguage.de:
        '{0}\nNach Handy-Neustart, Zeit- oder Zeitzonenänderung und App-Update werden deine Erinnerungen automatisch neu registriert.',
    AppLanguage.fr:
        '{0}\nAprès redémarrage du téléphone, changement d\'heure ou de fuseau et mise à jour de l\'app, vos rappels sont réenregistrés automatiquement.',
  },
  'smYourPhoneStatusCouldNotBeRead': {
    AppLanguage.fa: 'وضعیت گوشی‌ات خوانده نشد؛ قدم‌های زیر را دستی بررسی کن.',
    AppLanguage.en:
        'Your phone status could not be read; check the steps below manually.',
    AppLanguage.ar: 'تعذّرت قراءة حالة هاتفك؛ تحقق من الخطوات أدناه يدويًا.',
    AppLanguage.es:
        'No se pudo leer el estado de tu teléfono; revisa los pasos siguientes manualmente.',
    AppLanguage.de:
        'Der Status deines Handys konnte nicht gelesen werden; prüfe die Schritte unten manuell.',
    AppLanguage.fr:
        'L\'état de votre téléphone n\'a pas pu être lu ; vérifiez les étapes ci-dessous manuellement.',
  },
  'smEverythingIsInOrderYourRemindersAnd': {
    AppLanguage.fa:
        'همه‌چیز مرتب است؛ یادآورها و زنگ تمرکزت باید سرِ وقت برسند.',
    AppLanguage.en:
        'Everything is in order; your reminders and focus alarm should arrive on time.',
    AppLanguage.ar: 'كل شيء مرتب؛ تذكيراتك ومنبه تركيزك يجب أن يصلا في الوقت.',
    AppLanguage.es:
        'Todo está en orden; tus recordatorios y alarma de concentración deberían llegar a tiempo.',
    AppLanguage.de:
        'Alles ist in Ordnung; deine Erinnerungen und der Fokus-Alarm sollten pünktlich ankommen.',
    AppLanguage.fr:
        'Tout est en ordre ; vos rappels et l\'alarme de concentration devraient arriver à temps.',
  },
  'smThereAreAFewThingsWhichIf': {
    AppLanguage.fa:
        'چند مورد هست که اگر درستشان کنی، یادآورها مطمئن‌تر سرِ وقت می‌رسند. هر کارت دکمهٔ تنظیمات خودش را دارد.',
    AppLanguage.en:
        'There are a few things which, if fixed, make reminders arrive on time more reliably. Each card has its own settings button.',
    AppLanguage.ar:
        'هناك أمور قليلة إن أصلحتها وصلت التذكيرات في الوقت بموثوقية أكبر. لكل بطاقة زر إعداداتها.',
    AppLanguage.es:
        'Hay algunas cosas que, si las corriges, hacen que los recordatorios lleguen a tiempo con más fiabilidad. Cada tarjeta tiene su botón de ajustes.',
    AppLanguage.de:
        'Es gibt ein paar Dinge, die Erinnerungen zuverlässiger pünktlich ankommen lassen, wenn du sie behebst. Jede Karte hat ihren eigenen Einstellungs-Button.',
    AppLanguage.fr:
        'Quelques points, une fois corrigés, rendent les rappels plus ponctuels. Chaque carte a son bouton de réglages.',
  },
  'smYourPhoneAndroidApi': {
    AppLanguage.fa: 'گوشی تو: {0}{1}، اندروید (API {2})',
    AppLanguage.en: 'Your phone: {0}{1}, Android (API {2})',
    AppLanguage.ar: 'هاتفك: {0}{1}، أندرويد (API {2})',
    AppLanguage.es: 'Tu teléfono: {0}{1}, Android (API {2})',
    AppLanguage.de: 'Dein Handy: {0}{1}, Android (API {2})',
    AppLanguage.fr: 'Votre téléphone : {0}{1}, Android (API {2})',
  },
  'smManualCheck': {
    AppLanguage.fa: 'بررسی دستی',
    AppLanguage.en: 'Manual check',
    AppLanguage.ar: 'فحص يدوي',
    AppLanguage.es: 'Revisión manual',
    AppLanguage.de: 'Manuelle Prüfung',
    AppLanguage.fr: 'Vérification manuelle',
  },
  'smOnAndroidThisPageShowsThePhone': {
    AppLanguage.fa:
        'این صفحه روی اندروید وضعیت واقعی گوشی را نشان می‌دهد. اگر این متن را می‌بینی، وضعیت خوانده نشده است؛ قدم‌های عمومی زیر را انجام بده.',
    AppLanguage.en:
        'On Android this page shows the phone\'s real status. If you see this text, the status was not read; follow the general steps below.',
    AppLanguage.ar:
        'على أندرويد تعرض هذه الصفحة حالة الهاتف الحقيقية. إن رأيت هذا النص فلم تُقرأ الحالة؛ اتبع الخطوات العامة أدناه.',
    AppLanguage.es:
        'En Android esta página muestra el estado real del teléfono. Si ves este texto, el estado no se leyó; sigue los pasos generales siguientes.',
    AppLanguage.de:
        'Auf Android zeigt diese Seite den echten Handy-Status. Siehst du diesen Text, wurde der Status nicht gelesen; folge den allgemeinen Schritten unten.',
    AppLanguage.fr:
        'Sur Android, cette page montre l\'état réel du téléphone. Si vous voyez ce texte, l\'état n\'a pas été lu ; suivez les étapes générales ci-dessous.',
  },
  'smOpenAppSettings': {
    AppLanguage.fa: 'باز کردن تنظیمات برنامه',
    AppLanguage.en: 'Open app settings',
    AppLanguage.ar: 'فتح إعدادات التطبيق',
    AppLanguage.es: 'Abrir ajustes de la app',
    AppLanguage.de: 'App-Einstellungen öffnen',
    AppLanguage.fr: 'Ouvrir les réglages de l\'app',
  },
  'smSettingsDidNotOpenOpenPersonalLife': {
    AppLanguage.fa:
        'تنظیمات باز نشد؛ از تنظیمات گوشی ← برنامه‌ها، «سیستم زندگی شخصی» را باز کن.',
    AppLanguage.en:
        'Settings did not open; open “Personal Life OS” from phone Settings → Apps.',
    AppLanguage.ar:
        'لم تُفتح الإعدادات؛ افتح «نظام الحياة الشخصية» من إعدادات الهاتف ← التطبيقات.',
    AppLanguage.es:
        'Ajustes no se abrió; abre «Personal Life OS» desde Ajustes del teléfono → Apps.',
    AppLanguage.de:
        'Einstellungen ließen sich nicht öffnen; öffne „Personal Life OS“ über Handy-Einstellungen → Apps.',
    AppLanguage.fr:
        'Les Réglages ne se sont pas ouverts ; ouvrez « Personal Life OS » via Réglages du téléphone → Apps.',
  },
  'smNotificationPermission': {
    AppLanguage.fa: 'اجازهٔ اعلان',
    AppLanguage.en: 'Notification permission',
    AppLanguage.ar: 'إذن الإشعارات',
    AppLanguage.es: 'Permiso de notificaciones',
    AppLanguage.de: 'Benachrichtigungs-Erlaubnis',
    AppLanguage.fr: 'Autorisation de notifications',
  },
  'smOnRemindersCanBeShown': {
    AppLanguage.fa: 'روشن است؛ یادآورها می‌توانند نمایش داده شوند.',
    AppLanguage.en: 'On; reminders can be shown.',
    AppLanguage.ar: 'مفعّل؛ يمكن عرض التذكيرات.',
    AppLanguage.es: 'Activado; los recordatorios pueden mostrarse.',
    AppLanguage.de: 'An; Erinnerungen können gezeigt werden.',
    AppLanguage.fr: 'Activée ; les rappels peuvent s\'afficher.',
  },
  'smOffUntilYouTurnItOnNo': {
    AppLanguage.fa:
        'خاموش است؛ تا روشنش نکنی هیچ یادآوری و زنگی نمایش داده نمی‌شود.',
    AppLanguage.en: 'Off; until you turn it on, no reminder or alarm is shown.',
    AppLanguage.ar: 'مطفأ؛ حتى تفعّله لن يظهر أي تذكير أو منبه.',
    AppLanguage.es:
        'Apagado; hasta activarlo no se muestra ningún recordatorio ni alarma.',
    AppLanguage.de:
        'Aus; bis du es einschaltest, wird keine Erinnerung und kein Alarm gezeigt.',
    AppLanguage.fr:
        'Désactivée ; tant qu\'elle est éteinte, aucun rappel ni alarme ne s\'affiche.',
  },
  'smOpenNotificationSettings': {
    AppLanguage.fa: 'باز کردن تنظیمات اعلان',
    AppLanguage.en: 'Open notification settings',
    AppLanguage.ar: 'فتح إعدادات الإشعارات',
    AppLanguage.es: 'Abrir ajustes de notificaciones',
    AppLanguage.de: 'Benachrichtigungs-Einstellungen öffnen',
    AppLanguage.fr: 'Ouvrir les réglages de notifications',
  },
  'smExactAlarm': {
    AppLanguage.fa: 'زنگ دقیق',
    AppLanguage.en: 'Exact alarm',
    AppLanguage.ar: 'المنبه الدقيق',
    AppLanguage.es: 'Alarma exacta',
    AppLanguage.de: 'Exakter Alarm',
    AppLanguage.fr: 'Alarme exacte',
  },
  'smOnThisAndroidVersionThereIsNo': {
    AppLanguage.fa:
        'روی این نسخهٔ اندروید محدودیت زنگ دقیق وجود ندارد؛ یادآورها سرِ وقت ثبت می‌شوند.',
    AppLanguage.en:
        'On this Android version there is no exact-alarm limit; reminders register on time.',
    AppLanguage.ar:
        'على إصدار أندرويد هذا لا حد للمنبه الدقيق؛ تُسجَّل التذكيرات في الوقت.',
    AppLanguage.es:
        'En esta versión de Android no hay límite de alarma exacta; los recordatorios se registran a tiempo.',
    AppLanguage.de:
        'Auf dieser Android-Version gibt es kein Exakt-Alarm-Limit; Erinnerungen werden pünktlich registriert.',
    AppLanguage.fr:
        'Sur cette version d\'Android, pas de limite d\'alarme exacte ; les rappels s\'enregistrent à temps.',
  },
  'smOnRemindersArriveExactlyAtTheirTime': {
    AppLanguage.fa: 'روشن است؛ یادآورها دقیقاً سرِ ساعت خودشان می‌رسند.',
    AppLanguage.en: 'On; reminders arrive exactly at their time.',
    AppLanguage.ar: 'مفعّل؛ تصل التذكيرات في وقتها بالضبط.',
    AppLanguage.es: 'Activado; los recordatorios llegan exactamente a su hora.',
    AppLanguage.de: 'An; Erinnerungen kommen genau zu ihrer Zeit.',
    AppLanguage.fr: 'Activée ; les rappels arrivent exactement à leur heure.',
  },
  'smTurnOnExactAlarm': {
    AppLanguage.fa: 'روشن کردن «زنگ دقیق»',
    AppLanguage.en: 'Turn on “Exact alarm”',
    AppLanguage.ar: 'تفعيل «المنبه الدقيق»',
    AppLanguage.es: 'Activar «Alarma exacta»',
    AppLanguage.de: '„Exakter Alarm“ einschalten',
    AppLanguage.fr: 'Activer « Alarme exacte »',
  },
  'smSettingsPageDidNotOpenSearchPhone': {
    AppLanguage.fa:
        'صفحهٔ تنظیمات باز نشد؛ در تنظیمات گوشی «زنگ دقیق» یا «Alarms & reminders» را جست‌وجو کن و برای این برنامه روشنش کن.',
    AppLanguage.en:
        'Settings page did not open; search phone Settings for “Exact alarm” or “Alarms & reminders” and turn it on for this app.',
    AppLanguage.ar:
        'لم تُفتح صفحة الإعدادات؛ ابحث في إعدادات الهاتف عن «المنبه الدقيق» أو «Alarms & reminders» وفعّله لهذا التطبيق.',
    AppLanguage.es:
        'La página de ajustes no se abrió; busca en Ajustes «Alarma exacta» o «Alarms & reminders» y actívalo para esta app.',
    AppLanguage.de:
        'Die Einstellungsseite ließ sich nicht öffnen; suche in den Handy-Einstellungen nach „Exakter Alarm“ oder „Alarms & reminders“ und schalte es für diese App ein.',
    AppLanguage.fr:
        'La page de réglages ne s\'est pas ouverte ; cherchez « Alarme exacte » ou « Alarms & reminders » dans les Réglages et activez-le pour cette app.',
  },
  'smFullScreenAlarmDisplay': {
    AppLanguage.fa: 'نمایش تمام‌صفحهٔ زنگ',
    AppLanguage.en: 'Full-screen alarm display',
    AppLanguage.ar: 'عرض المنبه بملء الشاشة',
    AppLanguage.es: 'Alarma a pantalla completa',
    AppLanguage.de: 'Vollbild-Alarm-Anzeige',
    AppLanguage.fr: 'Affichage plein écran de l\'alarme',
  },
  'smOnThisAndroidVersionThereIsNo2': {
    AppLanguage.fa:
        'روی این نسخهٔ اندروید محدودیتی نیست؛ صفحهٔ زنگ روی صفحهٔ قفل‌شده باز می‌شود.',
    AppLanguage.en:
        'On this Android version there is no limit; the alarm page opens over the lock screen.',
    AppLanguage.ar:
        'على إصدار أندرويد هذا لا حد؛ تُفتح صفحة المنبه فوق شاشة القفل.',
    AppLanguage.es:
        'En esta versión de Android no hay límite; la página de alarma se abre sobre la pantalla de bloqueo.',
    AppLanguage.de:
        'Auf dieser Android-Version gibt es kein Limit; die Alarmseite öffnet sich über dem Sperrbildschirm.',
    AppLanguage.fr:
        'Sur cette version d\'Android, pas de limite ; la page d\'alarme s\'ouvre sur l\'écran verrouillé.',
  },
  'smOnTheFocusEndAlarmOpensFull': {
    AppLanguage.fa:
        'روشن است؛ زنگ پایان تمرکز روی صفحهٔ قفل‌شده تمام‌صفحه باز می‌شود.',
    AppLanguage.en:
        'On; the focus-end alarm opens full-screen over the lock screen.',
    AppLanguage.ar:
        'مفعّل؛ منبه انتهاء التركيز يُفتح بملء الشاشة فوق شاشة القفل.',
    AppLanguage.es:
        'Activado; la alarma de fin de concentración se abre a pantalla completa sobre el bloqueo.',
    AppLanguage.de:
        'An; der Fokus-Endalarm öffnet sich im Vollbild über dem Sperrbildschirm.',
    AppLanguage.fr:
        'Activé ; l\'alarme de fin de concentration s\'ouvre en plein écran sur l\'écran verrouillé.',
  },
  'smTurnOnFullScreenDisplay': {
    AppLanguage.fa: 'روشن کردن نمایش تمام‌صفحه',
    AppLanguage.en: 'Turn on full-screen display',
    AppLanguage.ar: 'تفعيل العرض بملء الشاشة',
    AppLanguage.es: 'Activar pantalla completa',
    AppLanguage.de: 'Vollbild-Anzeige einschalten',
    AppLanguage.fr: 'Activer l\'affichage plein écran',
  },
  'smSettingsPageDidNotOpenSearchPhone2': {
    AppLanguage.fa:
        'صفحهٔ تنظیمات باز نشد؛ در تنظیمات گوشی «نمایش تمام‌صفحه» یا «Full screen notifications» را جست‌وجو کن و برای این برنامه روشنش کن.',
    AppLanguage.en:
        'Settings page did not open; search phone Settings for “Full-screen display” or “Full screen notifications” and turn it on for this app.',
    AppLanguage.ar:
        'لم تُفتح صفحة الإعدادات؛ ابحث في إعدادات الهاتف عن «العرض بملء الشاشة» أو «Full screen notifications» وفعّله لهذا التطبيق.',
    AppLanguage.es:
        'La página de ajustes no se abrió; busca en Ajustes «Pantalla completa» o «Full screen notifications» y actívalo para esta app.',
    AppLanguage.de:
        'Die Einstellungsseite ließ sich nicht öffnen; suche in den Handy-Einstellungen nach „Vollbild-Anzeige“ oder „Full screen notifications“ und schalte es für diese App ein.',
    AppLanguage.fr:
        'La page de réglages ne s\'est pas ouverte ; cherchez « Affichage plein écran » ou « Full screen notifications » dans les Réglages et activez-le pour cette app.',
  },
  'smBatteryOptimization': {
    AppLanguage.fa: 'بهینه‌سازی باتری',
    AppLanguage.en: 'Battery optimization',
    AppLanguage.ar: 'تحسين البطارية',
    AppLanguage.es: 'Optimización de batería',
    AppLanguage.de: 'Akku-Optimierung',
    AppLanguage.fr: 'Optimisation de la batterie',
  },
  'smThisAppIsExemptFromBatteryOptimization': {
    AppLanguage.fa:
        'این برنامه از بهینه‌سازی باتری مستثناست؛ گوشی یادآورها را برای صرفه‌جویی عقب نمی‌اندازد.',
    AppLanguage.en:
        'This app is exempt from battery optimization; the phone does not delay reminders to save power.',
    AppLanguage.ar:
        'هذا التطبيق مستثنى من تحسين البطارية؛ الهاتف لا يؤخر التذكيرات لتوفير الطاقة.',
    AppLanguage.es:
        'Esta app está exenta de la optimización de batería; el teléfono no retrasa recordatorios para ahorrar energía.',
    AppLanguage.de:
        'Diese App ist von der Akku-Optimierung ausgenommen; das Handy verzögert Erinnerungen nicht zum Stromsparen.',
    AppLanguage.fr:
        'Cette app est exemptée de l\'optimisation de batterie ; le téléphone ne retarde pas les rappels pour économiser l\'énergie.',
  },
  'smIfThePhonePutsTheAppTo': {
    AppLanguage.fa:
        'اگر گوشی برنامه را برای صرفه‌جویی باتری بخواباند، یادآورها دیر می‌رسند یا اصلاً نمی‌رسند. این قدم‌ها را برای گوشی‌ات انجام بده:',
    AppLanguage.en:
        'If the phone puts the app to sleep to save battery, reminders arrive late or not at all. Follow these steps for your phone:',
    AppLanguage.ar:
        'إذا أنام الهاتف التطبيق لتوفير البطارية، تصل التذكيرات متأخرة أو لا تصل أبدًا. اتبع هذه الخطوات لهاتفك:',
    AppLanguage.es:
        'Si el teléfono duerme la app para ahorrar batería, los recordatorios llegan tarde o nunca. Sigue estos pasos para tu teléfono:',
    AppLanguage.de:
        'Wenn das Handy die App zum Akkusparen schlafen legt, kommen Erinnerungen spät oder gar nicht. Folge diesen Schritten für dein Handy:',
    AppLanguage.fr:
        'Si le téléphone met l\'app en veille pour économiser la batterie, les rappels arrivent en retard ou jamais. Suivez ces étapes pour votre téléphone :',
  },
  'smOpenBatterySettings': {
    AppLanguage.fa: 'باز کردن تنظیمات باتری',
    AppLanguage.en: 'Open battery settings',
    AppLanguage.ar: 'فتح إعدادات البطارية',
    AppLanguage.es: 'Abrir ajustes de batería',
    AppLanguage.de: 'Akku-Einstellungen öffnen',
    AppLanguage.fr: 'Ouvrir les réglages de batterie',
  },
  'smSettingsDidNotOpenFollowThisCard': {
    AppLanguage.fa: 'تنظیمات باز نشد؛ قدم‌های همین کارت را دستی انجام بده.',
    AppLanguage.en:
        'Settings did not open; follow this card\'s steps manually.',
    AppLanguage.ar: 'لم تُفتح الإعدادات؛ اتبع خطوات هذه البطاقة يدويًا.',
    AppLanguage.es:
        'Ajustes no se abrió; sigue los pasos de esta tarjeta manualmente.',
    AppLanguage.de:
        'Einstellungen ließen sich nicht öffnen; folge den Schritten dieser Karte manuell.',
    AppLanguage.fr:
        'Les Réglages ne se sont pas ouverts ; suivez manuellement les étapes de cette carte.',
  },
  'smAutostartAfterRestart': {
    AppLanguage.fa: 'شروع خودکار بعد از ری‌استارت',
    AppLanguage.en: 'Autostart after restart',
    AppLanguage.ar: 'التشغيل التلقائي بعد إعادة التشغيل',
    AppLanguage.es: 'Inicio automático tras reiniciar',
    AppLanguage.de: 'Autostart nach Neustart',
    AppLanguage.fr: 'Démarrage automatique après redémarrage',
  },
  'smForRemindersToReturnByThemselvesAfter': {
    AppLanguage.fa:
        'برای اینکه بعد از روشن شدن دوبارهٔ گوشی، یادآورها خودشان برگردند، شروع خودکار برنامه باید مجاز باشد. راهنمای {0}:',
    AppLanguage.en:
        'For reminders to return by themselves after the phone turns back on, app autostart must be allowed. Guide for {0}:',
    AppLanguage.ar:
        'لكي تعود التذكيرات بنفسها بعد تشغيل الهاتف مجددًا، يجب السماح بالتشغيل التلقائي للتطبيق. دليل {0}:',
    AppLanguage.es:
        'Para que los recordatorios vuelvan solos tras encender el teléfono, el inicio automático debe estar permitido. Guía para {0}:',
    AppLanguage.de:
        'Damit Erinnerungen nach dem Wiedereinschalten von selbst zurückkommen, muss der App-Autostart erlaubt sein. Anleitung für {0}:',
    AppLanguage.fr:
        'Pour que les rappels reviennent seuls après le redémarrage, le démarrage automatique doit être autorisé. Guide pour {0} :',
  },
  'smOpenAutostartSettings': {
    AppLanguage.fa: 'باز کردن تنظیمات شروع خودکار',
    AppLanguage.en: 'Open autostart settings',
    AppLanguage.ar: 'فتح إعدادات التشغيل التلقائي',
    AppLanguage.es: 'Abrir ajustes de inicio automático',
    AppLanguage.de: 'Autostart-Einstellungen öffnen',
    AppLanguage.fr: 'Ouvrir les réglages de démarrage automatique',
  },
  'smAutostartPageWasNotFoundFollowThis': {
    AppLanguage.fa:
        'صفحهٔ شروع خودکار پیدا نشد؛ قدم‌های همین کارت را دستی انجام بده.',
    AppLanguage.en:
        'Autostart page was not found; follow this card\'s steps manually.',
    AppLanguage.ar:
        'لم تُوجد صفحة التشغيل التلقائي؛ اتبع خطوات هذه البطاقة يدويًا.',
    AppLanguage.es:
        'No se encontró la página de inicio automático; sigue los pasos de esta tarjeta manualmente.',
    AppLanguage.de:
        'Autostart-Seite wurde nicht gefunden; folge den Schritten dieser Karte manuell.',
    AppLanguage.fr:
        'Page de démarrage automatique introuvable ; suivez manuellement les étapes de cette carte.',
  },
  'smThisItemSStatusCouldNotBe': {
    AppLanguage.fa:
        'وضعیت این مورد روی گوشی‌ات خوانده نشد (نامشخص). اگر یادآوری دیر رسید، از دکمهٔ زیر بررسی‌اش کن.',
    AppLanguage.en:
        'This item\'s status could not be read on your phone (unknown). If a reminder arrives late, check it with the button below.',
    AppLanguage.ar:
        'تعذّرت قراءة حالة هذا البند على هاتفك (غير معروف). إن وصل تذكير متأخرًا، تحقق منه بالزر أدناه.',
    AppLanguage.es:
        'No se pudo leer el estado de este elemento en tu teléfono (desconocido). Si un recordatorio llega tarde, revísalo con el botón siguiente.',
    AppLanguage.de:
        'Der Status dieses Punkts konnte auf deinem Handy nicht gelesen werden (unbekannt). Kommt eine Erinnerung zu spät, prüfe ihn mit der Schaltfläche unten.',
    AppLanguage.fr:
        'L\'état de cet élément n\'a pas pu être lu sur votre téléphone (inconnu). Si un rappel arrive en retard, vérifiez-le avec le bouton ci-dessous.',
  },
  'smOk': {
    AppLanguage.fa: 'درست است',
    AppLanguage.en: 'OK',
    AppLanguage.ar: 'سليم',
    AppLanguage.es: 'Correcto',
    AppLanguage.de: 'In Ordnung',
    AppLanguage.fr: 'Correct',
  },
  'smNeedsAction': {
    AppLanguage.fa: 'نیاز به اقدام دارد',
    AppLanguage.en: 'Needs action',
    AppLanguage.ar: 'يحتاج إجراءً',
    AppLanguage.es: 'Necesita acción',
    AppLanguage.de: 'Aktion nötig',
    AppLanguage.fr: 'Action requise',
  },
  'smUnknown': {
    AppLanguage.fa: 'نامشخص',
    AppLanguage.en: 'Unknown',
    AppLanguage.ar: 'غير معروف',
    AppLanguage.es: 'Desconocido',
    AppLanguage.de: 'Unbekannt',
    AppLanguage.fr: 'Inconnu',
  },
  'smDateTimeAt': {
    AppLanguage.fa: '{0}/{1}/{2} ساعت {3}:{4}',
    AppLanguage.en: '{0}/{1}/{2} at {3}:{4}',
    AppLanguage.ar: '{0}/{1}/{2} الساعة {3}:{4}',
    AppLanguage.es: '{0}/{1}/{2} a las {3}:{4}',
    AppLanguage.de: '{0}/{1}/{2} um {3}:{4}',
    AppLanguage.fr: '{0}/{1}/{2} à {3}:{4}',
  },
  'smThatPinWasNotCorrectCalmlyTry': {
    AppLanguage.fa: 'این رمز درست نبود. آروم، دوباره تلاش کن.',
    AppLanguage.en: 'That PIN was not correct. Calmly, try again.',
    AppLanguage.ar: 'الرمز غير صحيح. بهدوء، حاول مجددًا.',
    AppLanguage.es: 'Ese PIN no era correcto. Con calma, inténtalo de nuevo.',
    AppLanguage.de: 'Diese PIN war nicht richtig. Ruhig, versuche es erneut.',
    AppLanguage.fr: 'Ce code n\'était pas correct. Calmement, réessayez.',
  },
  'smPinCheckFailedTryOnceMoreYour': {
    AppLanguage.fa: 'بررسی رمز نشد. یه بار دیگه تلاش کن؛ داده‌هات سر جاشه.',
    AppLanguage.en: 'PIN check failed. Try once more; your data is intact.',
    AppLanguage.ar: 'فشل التحقق من الرمز. حاول مرة أخرى؛ بياناتك كما هي.',
    AppLanguage.es:
        'La comprobación del PIN falló. Inténtalo otra vez; tus datos están intactos.',
    AppLanguage.de:
        'PIN-Prüfung fehlgeschlagen. Versuche es noch einmal; deine Daten sind intakt.',
    AppLanguage.fr:
        'La vérification du code a échoué. Réessayez ; vos données sont intactes.',
  },
  'smBiometricVerificationDidNotCompleteUnlockWith': {
    AppLanguage.fa: 'تأیید زیستی انجام نشد؛ با رمزت بازش کن.',
    AppLanguage.en:
        'Biometric verification did not complete; unlock with your PIN.',
    AppLanguage.ar: 'لم يكتمل التحقق البيومتري؛ افتح برمزك.',
    AppLanguage.es:
        'La verificación biométrica no se completó; desbloquea con tu PIN.',
    AppLanguage.de:
        'Biometrische Prüfung nicht abgeschlossen; entsperre mit deiner PIN.',
    AppLanguage.fr:
        'La vérification biométrique n\'a pas abouti ; déverrouillez avec votre code.',
  },
  'smDPlantOfYourGardenInA': {
    AppLanguage.fa: 'گیاه سه‌بعدی باغت در گلدان سفالی، منتظر تو',
    AppLanguage.en: '3D plant of your garden in a clay pot, waiting for you',
    AppLanguage.ar: 'نبتة حديقتك ثلاثية الأبعاد في أصيص فخاري، بانتظارك',
    AppLanguage.es: 'Planta 3D de tu jardín en maceta de barro, esperándote',
    AppLanguage.de: '3D-Pflanze deines Gartens im Tontopf, wartet auf dich',
    AppLanguage.fr:
        'Plante 3D de votre jardin dans un pot en terre cuite, qui vous attend',
  },
  'smYourGardenIsLocked': {
    AppLanguage.fa: 'باغت قفله',
    AppLanguage.en: 'Your garden is locked',
    AppLanguage.ar: 'حديقتك مقفلة',
    AppLanguage.es: 'Tu jardín está bloqueado',
    AppLanguage.de: 'Dein Garten ist gesperrt',
    AppLanguage.fr: 'Votre jardin est verrouillé',
  },
  'smWaitAMomentWeArePreparingThe': {
    AppLanguage.fa: 'یه لحظه صبر کن، داریم در باغ رو آماده می‌کنیم…',
    AppLanguage.en: 'Wait a moment, we are preparing the garden gate…',
    AppLanguage.ar: 'انتظر لحظة، نجهّز باب الحديقة…',
    AppLanguage.es:
        'Espera un momento, estamos preparando la puerta del jardín…',
    AppLanguage.de: 'Einen Moment, wir bereiten das Gartentor vor…',
    AppLanguage.fr: 'Un instant, nous préparons la porte du jardin…',
  },
  'smAppLockCouldNotBeReadYour': {
    AppLanguage.fa:
        'خواندن قفل برنامه نشد. داده‌هات سر جاشه و رمزگذاری‌شده‌ست؛ دوباره تلاش کن.',
    AppLanguage.en:
        'App lock could not be read. Your data is intact and encrypted; try again.',
    AppLanguage.ar:
        'تعذّرت قراءة قفل التطبيق. بياناتك كما هي ومشفرة؛ حاول مجددًا.',
    AppLanguage.es:
        'No se pudo leer el bloqueo de la app. Tus datos están intactos y cifrados; inténtalo de nuevo.',
    AppLanguage.de:
        'App-Sperre konnte nicht gelesen werden. Deine Daten sind intakt und verschlüsselt; versuche es erneut.',
    AppLanguage.fr:
        'Le verrouillage de l\'app n\'a pas pu être lu. Vos données sont intactes et chiffrées ; réessayez.',
  },
  'smEnterYourPinToEnterYourGarden': {
    AppLanguage.fa: 'رمزت رو بزن تا وارد باغت بشی.',
    AppLanguage.en: 'Enter your PIN to enter your garden.',
    AppLanguage.ar: 'أدخل رمزك لدخول حديقتك.',
    AppLanguage.es: 'Ingresa tu PIN para entrar a tu jardín.',
    AppLanguage.de: 'Gib deine PIN ein, um deinen Garten zu betreten.',
    AppLanguage.fr: 'Saisissez votre code pour entrer dans votre jardin.',
  },
  'smPreparingTheGarden': {
    AppLanguage.fa: 'در حال آماده‌کردن باغ',
    AppLanguage.en: 'Preparing the garden',
    AppLanguage.ar: 'جارٍ تجهيز الحديقة',
    AppLanguage.es: 'Preparando el jardín',
    AppLanguage.de: 'Garten wird vorbereitet',
    AppLanguage.fr: 'Préparation du jardin',
  },
  'smWrongPinEnteredSeveralTimesWaitSeconds': {
    AppLanguage.fa:
        'چند بار رمز اشتباه زده شد. {0} ثانیه صبر کن و بعد دوباره تلاش کن؛ هیچی پاک نمی‌شه.',
    AppLanguage.en:
        'Wrong PIN entered several times. Wait {0} seconds, then try again; nothing is deleted.',
    AppLanguage.ar:
        'أُدخل رمز خاطئ عدة مرات. انتظر {0} ثانية ثم حاول مجددًا؛ لا يُحذف شيء.',
    AppLanguage.es:
        'PIN incorrecto varias veces. Espera {0} segundos y vuelve a intentarlo; nada se borra.',
    AppLanguage.de:
        'Mehrmals falsche PIN eingegeben. Warte {0} Sekunden und versuche es dann erneut; nichts wird gelöscht.',
    AppLanguage.fr:
        'Code incorrect saisi plusieurs fois. Attendez {0} secondes, puis réessayez ; rien n\'est supprimé.',
  },
  'smUnlockWithFingerprintOrFace': {
    AppLanguage.fa: 'با اثر انگشت یا چهره باز کن',
    AppLanguage.en: 'Unlock with fingerprint or face',
    AppLanguage.ar: 'الفتح بالبصمة أو الوجه',
    AppLanguage.es: 'Desbloquear con huella o rostro',
    AppLanguage.de: 'Mit Fingerabdruck oder Gesicht entsperren',
    AppLanguage.fr: 'Déverrouiller par empreinte ou visage',
  },
  'smCheckingPin': {
    AppLanguage.fa: 'در حال بررسی رمز',
    AppLanguage.en: 'Checking PIN',
    AppLanguage.ar: 'جارٍ التحقق من الرمز',
    AppLanguage.es: 'Comprobando el PIN',
    AppLanguage.de: 'PIN wird geprüft',
    AppLanguage.fr: 'Vérification du code',
  },
  'smForgotYourPinThereIsNoRecovery': {
    AppLanguage.fa:
        'رمزت رو فراموش کردی؟ بازیابی‌ای نیست؛ فقط پشتیبان رمزدار خودت برش می‌گردونه.',
    AppLanguage.en:
        'Forgot your PIN? There is no recovery; only your own encrypted backup restores it.',
    AppLanguage.ar: 'نسيت رمزك؟ لا استعادة؛ فقط نسختك المشفرة تعيده.',
    AppLanguage.es:
        '¿Olvidaste tu PIN? No hay recuperación; solo tu copia cifrada lo restaura.',
    AppLanguage.de:
        'PIN vergessen? Es gibt keine Wiederherstellung; nur dein eigenes verschlüsseltes Backup stellt es wieder her.',
    AppLanguage.fr:
        'Code oublié ? Aucune récupération ; seule votre sauvegarde chiffrée le restaure.',
  },
  'smAppLock': {
    AppLanguage.fa: 'قفل برنامه',
    AppLanguage.en: 'App lock',
    AppLanguage.ar: 'قفل التطبيق',
    AppLanguage.es: 'Bloqueo de la app',
    AppLanguage.de: 'App-Sperre',
    AppLanguage.fr: 'Verrouillage de l\'app',
  },
  'smIfYouForgetYourPinThereIs': {
    AppLanguage.fa:
        'اگه رمزت رو فراموش کنی، راه بازیابی یا درِ پشتی وجود نداره؛ برنامه قفل می‌مونه و داده‌هات رمزگذاری‌شده روی همین گوشی می‌مونه. فقط پشتیبان رمزدار خودت می‌تونه توی یه نصب تازه برگردوندش. رمز رو جایی امن یادداشت کن.',
    AppLanguage.en:
        'If you forget your PIN, there is no recovery or back door; the app stays locked and your data stays encrypted on this phone. Only your own encrypted backup can restore it in a fresh install. Note the PIN somewhere safe.',
    AppLanguage.ar:
        'إن نسيت رمزك فلا استعادة ولا باب خلفي؛ يبقى التطبيق مقفلًا وبياناتك مشفرة على هذا الهاتف. فقط نسختك المشفرة تستعيدها في تثبيت جديد. دوّن الرمز في مكان آمن.',
    AppLanguage.es:
        'Si olvidas tu PIN, no hay recuperación ni puerta trasera; la app queda bloqueada y tus datos cifrados en este teléfono. Solo tu copia cifrada puede restaurarlos en una instalación nueva. Anota el PIN en un lugar seguro.',
    AppLanguage.de:
        'Vergisst du deine PIN, gibt es keine Wiederherstellung oder Hintertür; die App bleibt gesperrt und deine Daten verschlüsselt auf diesem Handy. Nur dein eigenes verschlüsseltes Backup kann sie in einer Neuinstallation wiederherstellen. Notiere die PIN an einem sicheren Ort.',
    AppLanguage.fr:
        'Si vous oubliez votre code, aucune récupération ni porte dérobée ; l\'app reste verrouillée et vos données chiffrées sur ce téléphone. Seule votre sauvegarde chiffrée peut les restaurer dans une nouvelle installation. Notez le code en lieu sûr.',
  },
  'smTheHomeScreenWidgetShowsTodayS': {
    AppLanguage.fa:
        'ویجت صفحهٔ اصلی گوشی تعداد کارها و عادت‌های امروز رو نشون می‌ده؛ قفل برنامه اون رو پنهان نمی‌کنه.',
    AppLanguage.en:
        'The home-screen widget shows today\'s task and habit counts; app lock does not hide it.',
    AppLanguage.ar:
        'ويدجت الشاشة الرئيسية يعرض أعداد مهام وعادات اليوم؛ قفل التطبيق لا يخفيه.',
    AppLanguage.es:
        'El widget de inicio muestra los conteos de tareas y hábitos de hoy; el bloqueo de la app no lo oculta.',
    AppLanguage.de:
        'Das Startbildschirm-Widget zeigt die heutigen Aufgaben- und Gewohnheitszahlen; die App-Sperre versteckt es nicht.',
    AppLanguage.fr:
        'Le widget d\'accueil affiche les nombres de tâches et d\'habitudes du jour ; le verrouillage ne le masque pas.',
  },
  'smBiometricVerificationDidNotCompleteSoFor': {
    AppLanguage.fa: ' تأیید زیستی انجام نشد، پس فعلاً فقط با رمز باز می‌شه.',
    AppLanguage.en:
        ' Biometric verification did not complete, so for now it only unlocks with the PIN.',
    AppLanguage.ar: ' لم يكتمل التحقق البيومتري، لذا يُفتح الآن بالرمز فقط.',
    AppLanguage.es:
        ' La verificación biométrica no se completó, así que por ahora solo se desbloquea con el PIN.',
    AppLanguage.de:
        ' Biometrische Prüfung nicht abgeschlossen, daher entsperrt es vorerst nur mit der PIN.',
    AppLanguage.fr:
        ' La vérification biométrique n\'a pas abouti, donc pour l\'instant seul le code déverrouille.',
  },
  'smAppLockIsOnNextTimeYou': {
    AppLanguage.fa:
        'قفل برنامه فعال شد. دفعهٔ بعد که برگردی، رمزت رو می‌خواد.{0}',
    AppLanguage.en:
        'App lock is on. Next time you return, it will ask for your PIN.{0}',
    AppLanguage.ar: 'قفل التطبيق مفعّل. في عودتك القادمة سيطلب رمزك.{0}',
    AppLanguage.es:
        'El bloqueo de la app está activado. La próxima vez pedirá tu PIN.{0}',
    AppLanguage.de:
        'App-Sperre ist an. Beim nächsten Mal fragt sie nach deiner PIN.{0}',
    AppLanguage.fr:
        'Le verrouillage est activé. La prochaine fois, il demandera votre code.{0}',
  },
  'smTurningOnTheLockFailedTryOnce': {
    AppLanguage.fa: 'فعال‌کردن قفل نشد. یه بار دیگه تلاش کن.',
    AppLanguage.en: 'Turning on the lock failed. Try once more.',
    AppLanguage.ar: 'فشل تفعيل القفل. حاول مرة أخرى.',
    AppLanguage.es: 'No se pudo activar el bloqueo. Inténtalo otra vez.',
    AppLanguage.de:
        'Einschalten der Sperre fehlgeschlagen. Versuche es noch einmal.',
    AppLanguage.fr: 'L\'activation du verrou a échoué. Réessayez.',
  },
  'smToChangeThePinEnterTheCurrent': {
    AppLanguage.fa: 'برای تغییر رمز، رمز فعلی رو بزن',
    AppLanguage.en: 'To change the PIN, enter the current PIN',
    AppLanguage.ar: 'لتغيير الرمز، أدخل الرمز الحالي',
    AppLanguage.es: 'Para cambiar el PIN, ingresa el PIN actual',
    AppLanguage.de: 'Zum Ändern der PIN gib die aktuelle PIN ein',
    AppLanguage.fr: 'Pour changer le code, saisissez le code actuel',
  },
  'smYourGardenPinChanged': {
    AppLanguage.fa: 'رمز باغت عوض شد.',
    AppLanguage.en: 'Your garden PIN changed.',
    AppLanguage.ar: 'تغيّر رمز حديقتك.',
    AppLanguage.es: 'El PIN de tu jardín cambió.',
    AppLanguage.de: 'Deine Garten-PIN wurde geändert.',
    AppLanguage.fr: 'Le code de votre jardin a changé.',
  },
  'smCurrentPinWasNotCorrectNothingChanged': {
    AppLanguage.fa: 'رمز فعلی درست نبود؛ چیزی عوض نشد.',
    AppLanguage.en: 'Current PIN was not correct; nothing changed.',
    AppLanguage.ar: 'الرمز الحالي غير صحيح؛ لم يتغيّر شيء.',
    AppLanguage.es: 'El PIN actual no era correcto; nada cambió.',
    AppLanguage.de: 'Aktuelle PIN war nicht richtig; nichts wurde geändert.',
    AppLanguage.fr: 'Le code actuel n\'était pas correct ; rien n\'a changé.',
  },
  'smToTurnOffTheLockEnterYour': {
    AppLanguage.fa: 'برای خاموش‌کردن قفل، رمزت رو بزن',
    AppLanguage.en: 'To turn off the lock, enter your PIN',
    AppLanguage.ar: 'لإطفاء القفل، أدخل رمزك',
    AppLanguage.es: 'Para apagar el bloqueo, ingresa tu PIN',
    AppLanguage.de: 'Zum Ausschalten der Sperre gib deine PIN ein',
    AppLanguage.fr: 'Pour désactiver le verrou, saisissez votre code',
  },
  'smAppLockTurnedOff': {
    AppLanguage.fa: 'قفل برنامه خاموش شد.',
    AppLanguage.en: 'App lock turned off.',
    AppLanguage.ar: 'أُطفئ قفل التطبيق.',
    AppLanguage.es: 'Bloqueo de la app apagado.',
    AppLanguage.de: 'App-Sperre ausgeschaltet.',
    AppLanguage.fr: 'Verrouillage de l\'app désactivé.',
  },
  'smPinWasNotCorrectTheLockStayed': {
    AppLanguage.fa: 'رمز درست نبود؛ قفل روشن موند.',
    AppLanguage.en: 'PIN was not correct; the lock stayed on.',
    AppLanguage.ar: 'الرمز غير صحيح؛ بقي القفل مفعّلًا.',
    AppLanguage.es: 'El PIN no era correcto; el bloqueo siguió activado.',
    AppLanguage.de: 'PIN war nicht richtig; die Sperre blieb an.',
    AppLanguage.fr:
        'Le code n\'était pas correct ; le verrou est resté activé.',
  },
  'smToChangeLockTimingEnterYourPin': {
    AppLanguage.fa: 'برای تغییر زمان قفل، رمزت رو بزن',
    AppLanguage.en: 'To change lock timing, enter your PIN',
    AppLanguage.ar: 'لتغيير توقيت القفل، أدخل رمزك',
    AppLanguage.es: 'Para cambiar el tiempo de bloqueo, ingresa tu PIN',
    AppLanguage.de: 'Zum Ändern der Sperrzeit gib deine PIN ein',
    AppLanguage.fr:
        'Pour changer le délai de verrouillage, saisissez votre code',
  },
  'smLockTimingSetTo': {
    AppLanguage.fa: 'زمان قفل روی «{0}» تنظیم شد.',
    AppLanguage.en: 'Lock timing set to “{0}”.',
    AppLanguage.ar: 'ضُبط توقيت القفل على «{0}».',
    AppLanguage.es: 'Tiempo de bloqueo ajustado a «{0}».',
    AppLanguage.de: 'Sperrzeit auf „{0}“ gesetzt.',
    AppLanguage.fr: 'Délai de verrouillage réglé sur « {0} ».',
  },
  'smPinWasNotCorrectNothingChanged': {
    AppLanguage.fa: 'رمز درست نبود؛ چیزی عوض نشد.',
    AppLanguage.en: 'PIN was not correct; nothing changed.',
    AppLanguage.ar: 'الرمز غير صحيح؛ لم يتغيّر شيء.',
    AppLanguage.es: 'El PIN no era correcto; nada cambió.',
    AppLanguage.de: 'PIN war nicht richtig; nichts wurde geändert.',
    AppLanguage.fr: 'Le code n\'était pas correct ; rien n\'a changé.',
  },
  'smToTurnOffFingerprintEnterYourPin': {
    AppLanguage.fa: 'برای خاموش‌کردن اثر انگشت، رمزت رو بزن',
    AppLanguage.en: 'To turn off fingerprint, enter your PIN',
    AppLanguage.ar: 'لإطفاء البصمة، أدخل رمزك',
    AppLanguage.es: 'Para apagar la huella, ingresa tu PIN',
    AppLanguage.de: 'Zum Ausschalten des Fingerabdrucks gib deine PIN ein',
    AppLanguage.fr: 'Pour désactiver l\'empreinte, saisissez votre code',
  },
  'smFingerprintOrFaceUnlockIsOn': {
    AppLanguage.fa: 'بازکردن با اثر انگشت یا چهره فعال شد.',
    AppLanguage.en: 'Fingerprint or face unlock is on.',
    AppLanguage.ar: 'فتح البصمة أو الوجه مفعّل.',
    AppLanguage.es: 'Desbloqueo por huella o rostro activado.',
    AppLanguage.de: 'Entsperren per Fingerabdruck oder Gesicht ist an.',
    AppLanguage.fr: 'Déverrouillage par empreinte ou visage activé.',
  },
  'smBiometricUnlockTurnedOffOnlyThePin': {
    AppLanguage.fa: 'بازکردن زیستی خاموش شد؛ فقط رمز می‌مونه.',
    AppLanguage.en: 'Biometric unlock turned off; only the PIN remains.',
    AppLanguage.ar: 'أُطفئ الفتح البيومتري؛ يبقى الرمز فقط.',
    AppLanguage.es: 'Desbloqueo biométrico apagado; solo queda el PIN.',
    AppLanguage.de: 'Biometrisches Entsperren aus; nur die PIN bleibt.',
    AppLanguage.fr:
        'Déverrouillage biométrique désactivé ; seul le code reste.',
  },
  'smItDidNotWorkNothingChanged': {
    AppLanguage.fa: 'انجام نشد؛ چیزی عوض نشد.',
    AppLanguage.en: 'It did not work; nothing changed.',
    AppLanguage.ar: 'لم ينجح؛ لم يتغيّر شيء.',
    AppLanguage.es: 'No funcionó; nada cambió.',
    AppLanguage.de: 'Es hat nicht geklappt; nichts wurde geändert.',
    AppLanguage.fr: 'Cela n\'a pas fonctionné ; rien n\'a changé.',
  },
  'smCheckingAppLock': {
    AppLanguage.fa: 'در حال بررسی قفل برنامه…',
    AppLanguage.en: 'Checking app lock…',
    AppLanguage.ar: 'جارٍ فحص قفل التطبيق…',
    AppLanguage.es: 'Comprobando el bloqueo de la app…',
    AppLanguage.de: 'App-Sperre wird geprüft…',
    AppLanguage.fr: 'Vérification du verrouillage…',
  },
  'smAppLockIsNotAvailableOnThis': {
    AppLanguage.fa: 'قفل برنامه روی این دستگاه در دسترس نیست',
    AppLanguage.en: 'App lock is not available on this device',
    AppLanguage.ar: 'قفل التطبيق غير متاح على هذا الجهاز',
    AppLanguage.es:
        'El bloqueo de la app no está disponible en este dispositivo',
    AppLanguage.de: 'App-Sperre ist auf diesem Gerät nicht verfügbar',
    AppLanguage.fr: 'Le verrouillage n\'est pas disponible sur cet appareil',
  },
  'smSecureStorageIsNotActiveInThis': {
    AppLanguage.fa:
        'ذخیره‌سازی امن روی این نسخه فعال نیست، پس قفل رو نمی‌تونیم امن نگه داریم و روشنش نمی‌کنیم.',
    AppLanguage.en:
        'Secure storage is not active in this version, so we cannot keep the lock safe and will not turn it on.',
    AppLanguage.ar:
        'التخزين الآمن غير مفعّل في هذا الإصدار، لذا لا نستطيع حفظ القفل بأمان ولن نفعّله.',
    AppLanguage.es:
        'El almacenamiento seguro no está activo en esta versión, así que no podemos mantener el bloqueo seguro y no lo activaremos.',
    AppLanguage.de:
        'Sicherer Speicher ist in dieser Version nicht aktiv, daher können wir die Sperre nicht sicher halten und schalten sie nicht ein.',
    AppLanguage.fr:
        'Le stockage sécurisé n\'est pas actif dans cette version, nous ne pouvons donc pas garder le verrou en sécurité et ne l\'activerons pas.',
  },
  'smAppLockCouldNotBeRead': {
    AppLanguage.fa: 'خواندن قفل برنامه نشد',
    AppLanguage.en: 'App lock could not be read',
    AppLanguage.ar: 'تعذّرت قراءة قفل التطبيق',
    AppLanguage.es: 'No se pudo leer el bloqueo de la app',
    AppLanguage.de: 'App-Sperre konnte nicht gelesen werden',
    AppLanguage.fr: 'Le verrouillage n\'a pas pu être lu',
  },
  'smYourDataIsIntactTryAgain': {
    AppLanguage.fa: 'داده‌هات سر جاشه؛ دوباره تلاش کن.',
    AppLanguage.en: 'Your data is intact; try again.',
    AppLanguage.ar: 'بياناتك كما هي؛ حاول مجددًا.',
    AppLanguage.es: 'Tus datos están intactos; inténtalo de nuevo.',
    AppLanguage.de: 'Deine Daten sind intakt; versuche es erneut.',
    AppLanguage.fr: 'Vos données sont intactes ; réessayez.',
  },
  'smSetADigitPinSoEveryTime': {
    AppLanguage.fa:
        'یه رمز ۴ تا ۶ رقمی بذار تا هر بار که برمی‌گردی، باغت فقط برای خودت باز بشه. پیش‌فرض خاموشه و تا خودت روشنش نکنی هیچی عوض نمی‌شه.',
    AppLanguage.en:
        'Set a 4–6 digit PIN so every time you return, your garden opens only for you. It is off by default and nothing changes until you turn it on.',
    AppLanguage.ar:
        'ضع رمزًا من ٤ إلى ٦ أرقام لكي تُفتح حديقتك لك وحدك كل عودة. مطفأ افتراضيًا ولا يتغيّر شيء حتى تفعّله.',
    AppLanguage.es:
        'Pon un PIN de 4 a 6 dígitos para que cada vez que vuelvas, tu jardín se abra solo para ti. Está apagado por defecto y nada cambia hasta que lo actives.',
    AppLanguage.de:
        'Setze eine 4–6-stellige PIN, damit dein Garten sich bei jeder Rückkehr nur für dich öffnet. Standardmäßig aus, nichts ändert sich, bis du sie einschaltest.',
    AppLanguage.fr:
        'Définissez un code de 4 à 6 chiffres pour que, à chaque retour, votre jardin ne s\'ouvre que pour vous. Désactivé par défaut, rien ne change tant que vous ne l\'activez pas.',
  },
  'smTurnOnAppLock': {
    AppLanguage.fa: 'فعال‌کردن قفل برنامه',
    AppLanguage.en: 'Turn on app lock',
    AppLanguage.ar: 'تفعيل قفل التطبيق',
    AppLanguage.es: 'Activar bloqueo de la app',
    AppLanguage.de: 'App-Sperre einschalten',
    AppLanguage.fr: 'Activer le verrouillage',
  },
  'smAppLockIsOn': {
    AppLanguage.fa: 'قفل برنامه روشنه',
    AppLanguage.en: 'App lock is on',
    AppLanguage.ar: 'قفل التطبيق مفعّل',
    AppLanguage.es: 'Bloqueo de la app activado',
    AppLanguage.de: 'App-Sperre ist an',
    AppLanguage.fr: 'Verrouillage activé',
  },
  'smAfterLeavingTheAppWhenShouldIt': {
    AppLanguage.fa: 'بعد از بیرون‌رفتن از برنامه، کی دوباره قفل بشه؟',
    AppLanguage.en: 'After leaving the app, when should it lock again?',
    AppLanguage.ar: 'بعد مغادرة التطبيق، متى يُقفل مجددًا؟',
    AppLanguage.es: 'Tras salir de la app, ¿cuándo debe bloquearse de nuevo?',
    AppLanguage.de: 'Nach dem Verlassen der App, wann soll sie wieder sperren?',
    AppLanguage.fr:
        'Après avoir quitté l\'app, quand doit-elle se verrouiller à nouveau ?',
  },
  'smImmediatelyMeansItAsksForThePin': {
    AppLanguage.fa:
        '«فوراً» یعنی با هر بار بیرون‌رفتن از برنامه (حتی برای انتخاب فایل پشتیبان) دوباره رمز می‌خواد.',
    AppLanguage.en:
        '“Immediately” means it asks for the PIN every time you leave the app (even to choose a backup file).',
    AppLanguage.ar:
        '«فورًا» يعني أنه يطلب الرمز كل مغادرة للتطبيق (حتى لاختيار ملف نسخة).',
    AppLanguage.es:
        '«Inmediatamente» significa que pide el PIN cada vez que sales de la app (incluso para elegir un archivo de copia).',
    AppLanguage.de:
        '„Sofort“ heißt, sie fragt bei jedem Verlassen der App nach der PIN (sogar zum Wählen einer Backup-Datei).',
    AppLanguage.fr:
        '« Immédiatement » signifie qu\'il demande le code à chaque sortie de l\'app (même pour choisir un fichier de sauvegarde).',
  },
  'smUnlockWithFingerprintOrFace2': {
    AppLanguage.fa: 'بازکردن با اثر انگشت یا چهره',
    AppLanguage.en: 'Unlock with fingerprint or face',
    AppLanguage.ar: 'الفتح بالبصمة أو الوجه',
    AppLanguage.es: 'Desbloquear con huella o rostro',
    AppLanguage.de: 'Mit Fingerabdruck oder Gesicht entsperren',
    AppLanguage.fr: 'Déverrouiller par empreinte ou visage',
  },
  'smBesidesYourPinItAlsoOpensWith': {
    AppLanguage.fa: 'کنار رمزت، با تأیید زیستی گوشی هم باز می‌شه.',
    AppLanguage.en:
        'Besides your PIN, it also opens with the phone\'s biometric verification.',
    AppLanguage.ar: 'إلى جانب رمزك، يُفتح أيضًا بتحقق الهاتف البيومتري.',
    AppLanguage.es:
        'Además de tu PIN, también se abre con la verificación biométrica del teléfono.',
    AppLanguage.de:
        'Neben deiner PIN öffnet es sich auch mit der biometrischen Prüfung des Handys.',
    AppLanguage.fr:
        'En plus de votre code, il s\'ouvre aussi avec la vérification biométrique du téléphone.',
  },
  'smNoFingerprintOrFaceIsActiveOn': {
    AppLanguage.fa:
        'الان روی گوشی اثر انگشت یا چهره‌ای فعال نیست؛ با رمزت وارد شو.',
    AppLanguage.en:
        'No fingerprint or face is active on the phone right now; sign in with your PIN.',
    AppLanguage.ar: 'لا بصمة ولا وجه مفعّل على الهاتف الآن؛ ادخل برمزك.',
    AppLanguage.es:
        'No hay huella ni rostro activos en el teléfono ahora; entra con tu PIN.',
    AppLanguage.de:
        'Aktuell ist kein Fingerabdruck oder Gesicht auf dem Handy aktiv; melde dich mit deiner PIN an.',
    AppLanguage.fr:
        'Aucune empreinte ni visage actif sur le téléphone ; connectez-vous avec votre code.',
  },
  'smYourPhoneHasFingerprintOrFaceBut': {
    AppLanguage.fa:
        'گوشی‌ات اثر انگشت یا چهره داره ولی هنوز توی تنظیمات گوشی فعالش نکردی؛ اول اونجا فعالش کن، بعد اینجا روشنش کن.',
    AppLanguage.en:
        'Your phone has fingerprint or face but you have not activated it in phone settings yet; activate it there first, then turn it on here.',
    AppLanguage.ar:
        'هاتفك فيه بصمة أو وجه لكنك لم تفعّله في إعدادات الهاتف بعد؛ فعّله هناك أولًا ثم شغّله هنا.',
    AppLanguage.es:
        'Tu teléfono tiene huella o rostro pero aún no lo activaste en ajustes del teléfono; actívalo allí primero y luego aquí.',
    AppLanguage.de:
        'Dein Handy hat Fingerabdruck oder Gesicht, aber du hast es in den Handy-Einstellungen noch nicht aktiviert; aktiviere es dort zuerst, dann hier.',
    AppLanguage.fr:
        'Votre téléphone a empreinte ou visage mais vous ne l\'avez pas encore activé dans les réglages ; activez-le là d\'abord, puis ici.',
  },
  'smChangeGardenPin': {
    AppLanguage.fa: 'تغییر رمز باغ',
    AppLanguage.en: 'Change garden PIN',
    AppLanguage.ar: 'تغيير رمز الحديقة',
    AppLanguage.es: 'Cambiar PIN del jardín',
    AppLanguage.de: 'Garten-PIN ändern',
    AppLanguage.fr: 'Changer le code du jardin',
  },
  'smTurnOffAppLock': {
    AppLanguage.fa: 'خاموش‌کردن قفل برنامه',
    AppLanguage.en: 'Turn off app lock',
    AppLanguage.ar: 'إطفاء قفل التطبيق',
    AppLanguage.es: 'Apagar bloqueo de la app',
    AppLanguage.de: 'App-Sperre ausschalten',
    AppLanguage.fr: 'Désactiver le verrouillage',
  },
  'smWithCurrentPinOrBiometricVerification': {
    AppLanguage.fa: 'با رمز فعلی یا تأیید زیستی',
    AppLanguage.en: 'With current PIN or biometric verification',
    AppLanguage.ar: 'بالرمز الحالي أو التحقق البيومتري',
    AppLanguage.es: 'Con PIN actual o verificación biométrica',
    AppLanguage.de: 'Mit aktueller PIN oder biometrischer Prüfung',
    AppLanguage.fr: 'Avec le code actuel ou la vérification biométrique',
  },
  'smPinMustBeToDigits': {
    AppLanguage.fa: 'رمز باید ۴ تا ۶ رقم باشه.',
    AppLanguage.en: 'PIN must be 4 to 6 digits.',
    AppLanguage.ar: 'الرمز يجب أن يكون ٤ إلى ٦ أرقام.',
    AppLanguage.es: 'El PIN debe tener de 4 a 6 dígitos.',
    AppLanguage.de: 'PIN muss 4 bis 6 Ziffern haben.',
    AppLanguage.fr: 'Le code doit comporter 4 à 6 chiffres.',
  },
  'smTheTwoPinsDidNotMatchEnter': {
    AppLanguage.fa: 'دو رمز یکی نشدن. از اول بزنشون.',
    AppLanguage.en: 'The two PINs did not match. Enter them from the start.',
    AppLanguage.ar: 'الرمزان غير متطابقين. أدخلهما من البداية.',
    AppLanguage.es: 'Los dos PIN no coincidieron. Ingrésalos desde el inicio.',
    AppLanguage.de:
        'Die beiden PINs stimmten nicht überein. Gib sie von vorne ein.',
    AppLanguage.fr:
        'Les deux codes ne correspondaient pas. Saisissez-les depuis le début.',
  },
  'smChooseAPinForYourGarden': {
    AppLanguage.fa: 'یه رمز برای باغت انتخاب کن',
    AppLanguage.en: 'Choose a PIN for your garden',
    AppLanguage.ar: 'اختر رمزًا لحديقتك',
    AppLanguage.es: 'Elige un PIN para tu jardín',
    AppLanguage.de: 'Wähle eine PIN für deinen Garten',
    AppLanguage.fr: 'Choisissez un code pour votre jardin',
  },
  'smEnterTheSamePinAgain': {
    AppLanguage.fa: 'همون رمز رو دوباره بزن',
    AppLanguage.en: 'Enter the same PIN again',
    AppLanguage.ar: 'أدخل الرمز نفسه مجددًا',
    AppLanguage.es: 'Ingresa el mismo PIN otra vez',
    AppLanguage.de: 'Gib dieselbe PIN erneut ein',
    AppLanguage.fr: 'Saisissez à nouveau le même code',
  },
  'smHowShouldTheLockWork': {
    AppLanguage.fa: 'قفل چطور کار کنه؟',
    AppLanguage.en: 'How should the lock work?',
    AppLanguage.ar: 'كيف يعمل القفل؟',
    AppLanguage.es: '¿Cómo debe funcionar el bloqueo?',
    AppLanguage.de: 'Wie soll die Sperre funktionieren?',
    AppLanguage.fr: 'Comment le verrou doit-il fonctionner ?',
  },
  'smToDigits': {
    AppLanguage.fa: '۴ تا ۶ رقم. {0}',
    AppLanguage.en: '4 to 6 digits. {0}',
    AppLanguage.ar: '٤ إلى ٦ أرقام. {0}',
    AppLanguage.es: 'De 4 a 6 dígitos. {0}',
    AppLanguage.de: '4 bis 6 Ziffern. {0}',
    AppLanguage.fr: '4 à 6 chiffres. {0}',
  },
  'smSoWeAreSureYouDidNot': {
    AppLanguage.fa: 'برای اینکه مطمئن بشیم اشتباه نزدی.',
    AppLanguage.en: 'So we are sure you did not mistype.',
    AppLanguage.ar: 'لنتأكد أنك لم تخطئ.',
    AppLanguage.es: 'Para asegurarnos de que no te equivocaste.',
    AppLanguage.de: 'Damit wir sicher sind, dass du dich nicht vertippt hast.',
    AppLanguage.fr: 'Pour être sûr que vous ne vous êtes pas trompé.',
  },
  'smChangeThemInSettingsAnytimeChangingThem': {
    AppLanguage.fa:
        'هر وقت خواستی از تنظیمات عوضشون می‌کنی؛ تغییرشون رمز فعلی رو می‌خواد.',
    AppLanguage.en:
        'Change them in Settings anytime; changing them requires the current PIN.',
    AppLanguage.ar: 'غيّرها من الإعدادات متى تشاء؛ تغييرها يتطلب الرمز الحالي.',
    AppLanguage.es:
        'Cámbialos en Ajustes cuando quieras; cambiarlos requiere el PIN actual.',
    AppLanguage.de:
        'Ändere sie jederzeit in den Einstellungen; dafür ist die aktuelle PIN nötig.',
    AppLanguage.fr:
        'Modifiez-les dans les Réglages quand vous voulez ; cela requiert le code actuel.',
  },
  'smAfterLeavingTheAppWhenShouldIt2': {
    AppLanguage.fa: 'بعد از بیرون‌رفتن از برنامه، کی قفل بشه؟',
    AppLanguage.en: 'After leaving the app, when should it lock?',
    AppLanguage.ar: 'بعد مغادرة التطبيق، متى يُقفل؟',
    AppLanguage.es: 'Tras salir de la app, ¿cuándo debe bloquearse?',
    AppLanguage.de: 'Nach dem Verlassen der App, wann soll sie sperren?',
    AppLanguage.fr:
        'Après avoir quitté l\'app, quand doit-elle se verrouiller ?',
  },
  'smBesidesYourPinThePinIsAlways': {
    AppLanguage.fa: 'کنار رمزت؛ رمز همیشه راه اصلیه.',
    AppLanguage.en: 'Besides your PIN; the PIN is always the main way.',
    AppLanguage.ar: 'إلى جانب رمزك؛ الرمز دائمًا هو الطريق الرئيسي.',
    AppLanguage.es: 'Además de tu PIN; el PIN siempre es la vía principal.',
    AppLanguage.de: 'Neben deiner PIN; die PIN ist immer der Hauptweg.',
    AppLanguage.fr: 'En plus de votre code ; le code reste la voie principale.',
  },
  'smTurnOnLock': {
    AppLanguage.fa: 'فعال‌کردن قفل',
    AppLanguage.en: 'Turn on lock',
    AppLanguage.ar: 'تفعيل القفل',
    AppLanguage.es: 'Activar bloqueo',
    AppLanguage.de: 'Sperre einschalten',
    AppLanguage.fr: 'Activer le verrou',
  },
  'smDAppLockShield': {
    AppLanguage.fa: 'سپر سه‌بعدی قفل برنامه',
    AppLanguage.en: '3D app-lock shield',
    AppLanguage.ar: 'درع قفل التطبيق ثلاثي الأبعاد',
    AppLanguage.es: 'Escudo 3D de bloqueo de la app',
    AppLanguage.de: '3D-App-Sperren-Schild',
    AppLanguage.fr: 'Bouclier 3D du verrouillage',
  },
  'smDigitsEnteredOf': {
    AppLanguage.fa: '{0} رقم وارد شده از {1}',
    AppLanguage.en: '{0} digits entered of {1}',
    AppLanguage.ar: 'أُدخل {0} رقم من {1}',
    AppLanguage.es: '{0} dígitos ingresados de {1}',
    AppLanguage.de: '{0} Ziffern eingegeben von {1}',
    AppLanguage.fr: '{0} chiffres saisis sur {1}',
  },
  'smDigit': {
    AppLanguage.fa: 'رقم {0}',
    AppLanguage.en: 'Digit {0}',
    AppLanguage.ar: 'الرقم {0}',
    AppLanguage.es: 'Dígito {0}',
    AppLanguage.de: 'Ziffer {0}',
    AppLanguage.fr: 'Chiffre {0}',
  },
  'smDeleteLastDigit': {
    AppLanguage.fa: 'پاک‌کردن رقم آخر',
    AppLanguage.en: 'Delete last digit',
    AppLanguage.ar: 'حذف الرقم الأخير',
    AppLanguage.es: 'Borrar último dígito',
    AppLanguage.de: 'Letzte Ziffer löschen',
    AppLanguage.fr: 'Supprimer le dernier chiffre',
  },
  'smYourDay': {
    AppLanguage.fa: 'روز تو',
    AppLanguage.en: 'Your day',
    AppLanguage.ar: 'يومك',
    AppLanguage.es: 'Tu día',
    AppLanguage.de: 'Dein Tag',
    AppLanguage.fr: 'Votre journée',
  },
  'smPartOfTodaySDataCouldNot': {
    AppLanguage.fa:
        'بخشی از داده‌های امروز خوانده نشد؛ چیزی که می‌بینی کامله نیست.',
    AppLanguage.en:
        'Part of today\'s data could not be read; what you see is incomplete.',
    AppLanguage.ar: 'تعذّرت قراءة جزء من بيانات اليوم؛ ما تراه غير كامل.',
    AppLanguage.es:
        'Parte de los datos de hoy no se pudo leer; lo que ves está incompleto.',
    AppLanguage.de:
        'Ein Teil der heutigen Daten konnte nicht gelesen werden; was du siehst, ist unvollständig.',
    AppLanguage.fr:
        'Une partie des données du jour n\'a pas pu être lue ; ce que vous voyez est incomplet.',
  },
  'smPairComma': {
    AppLanguage.fa: '{0}، {1}',
    AppLanguage.en: '{0}, {1}',
    AppLanguage.ar: '{0}، {1}',
    AppLanguage.es: '{0}, {1}',
    AppLanguage.de: '{0}, {1}',
    AppLanguage.fr: '{0}, {1}',
  },
  'smYourTodaySTasksAreDone': {
    AppLanguage.fa: 'کارهای امروزت تموم شده',
    AppLanguage.en: 'Your today\'s tasks are done',
    AppLanguage.ar: 'مهام يومك انتهت',
    AppLanguage.es: 'Tus tareas de hoy están hechas',
    AppLanguage.de: 'Deine heutigen Aufgaben sind erledigt',
    AppLanguage.fr: 'Vos tâches du jour sont terminées',
  },
  'smTasksRemainOnYourTodaySPath': {
    AppLanguage.fa: 'کار روی مسیر امروزت مونده',
    AppLanguage.en: 'Tasks remain on your today\'s path',
    AppLanguage.ar: 'تبقّت مهام في مسار يومك',
    AppLanguage.es: 'Quedan tareas en tu camino de hoy',
    AppLanguage.de: 'Auf deinem heutigen Weg bleiben Aufgaben',
    AppLanguage.fr: 'Il reste des tâches sur votre chemin du jour',
  },
  'smYourAppSections': {
    AppLanguage.fa: 'بخش‌های برنامه‌ت',
    AppLanguage.en: 'Your app sections',
    AppLanguage.ar: 'أقسام تطبيقك',
    AppLanguage.es: 'Secciones de tu app',
    AppLanguage.de: 'Deine App-Bereiche',
    AppLanguage.fr: 'Sections de votre app',
  },
  'smThisMonthSIncomeAndExpenseLedger': {
    AppLanguage.fa: 'دفتر درآمد و هزینهٔ این ماه',
    AppLanguage.en: 'This month\'s income and expense ledger',
    AppLanguage.ar: 'دفتر دخل ومصروفات هذا الشهر',
    AppLanguage.es: 'Libro de ingresos y gastos de este mes',
    AppLanguage.de: 'Einnahmen- und Ausgabenbuch dieses Monats',
    AppLanguage.fr: 'Registre des revenus et dépenses de ce mois',
  },
  'smYourTodaySThoughtsAndJournalPrivate': {
    AppLanguage.fa: 'فکر و ژورنال امروزت، خصوصی و قابل جستجو',
    AppLanguage.en:
        'Your today\'s thoughts and journal, private and searchable',
    AppLanguage.ar: 'أفكارك ويومياتك اليوم، خاصة وقابلة للبحث',
    AppLanguage.es: 'Tus pensamientos y diario de hoy, privados y buscables',
    AppLanguage.de:
        'Deine heutigen Gedanken und dein Tagebuch, privat und durchsuchbar',
    AppLanguage.fr: 'Vos pensées et journal du jour, privés et consultables',
  },
  'smGardenWeedClearing': {
    AppLanguage.fa: 'پاک‌سازی علف‌های هرز باغ • {0}',
    AppLanguage.en: 'Garden weed clearing • {0}',
    AppLanguage.ar: 'إزالة أعشاب الحديقة • {0}',
    AppLanguage.es: 'Limpieza de maleza del jardín • {0}',
    AppLanguage.de: 'Garten-Unkraut jäten • {0}',
    AppLanguage.fr: 'Désherbage du jardin • {0}',
  },
  'smWorkoutSessionsInTheLastDaysThe': {
    AppLanguage.fa: 'جلسهٔ ورزش در ۷ روز گذشته؛ اولین جلسه منتظر توئه',
    AppLanguage.en:
        'workout sessions in the last 7 days; the first session awaits you',
    AppLanguage.ar: 'جلسات تمرين في آخر ٧ أيام؛ الجلسة الأولى بانتظارك',
    AppLanguage.es:
        'sesiones de ejercicio en los últimos 7 días; la primera te espera',
    AppLanguage.de:
        'Trainingseinheiten in den letzten 7 Tagen; die erste wartet auf dich',
    AppLanguage.fr:
        'séances de sport ces 7 derniers jours ; la première vous attend',
  },
  'smWorkoutSessionsInTheLastDays': {
    AppLanguage.fa: 'جلسهٔ ورزش در ۷ روز گذشته',
    AppLanguage.en: 'workout sessions in the last 7 days',
    AppLanguage.ar: 'جلسات تمرين في آخر ٧ أيام',
    AppLanguage.es: 'sesiones de ejercicio en los últimos 7 días',
    AppLanguage.de: 'Trainingseinheiten in den letzten 7 Tagen',
    AppLanguage.fr: 'séances de sport ces 7 derniers jours',
  },
  'smHealthSectionsAreHidden': {
    AppLanguage.fa: 'بخش‌های سلامت پنهانن',
    AppLanguage.en: 'Health sections are hidden',
    AppLanguage.ar: 'أقسام الصحة مخفية',
    AppLanguage.es: 'Las secciones de salud están ocultas',
    AppLanguage.de: 'Gesundheitsbereiche sind versteckt',
    AppLanguage.fr: 'Les sections santé sont masquées',
  },
  'smBringThemBackFromPersonalizeGarden': {
    AppLanguage.fa: 'از شخصی‌سازی باغ برشون گردون',
    AppLanguage.en: 'Bring them back from Personalize garden',
    AppLanguage.ar: 'أعدها من تخصيص الحديقة',
    AppLanguage.es: 'Tráelas de vuelta desde Personalizar el jardín',
    AppLanguage.de: 'Hole sie über Garten personalisieren zurück',
    AppLanguage.fr: 'Ramenez-les via Personnaliser le jardin',
  },
  'smSleepAndWaking': {
    AppLanguage.fa: 'خواب و بیداری',
    AppLanguage.en: 'Sleep and waking',
    AppLanguage.ar: 'النوم والاستيقاظ',
    AppLanguage.es: 'Sueño y despertar',
    AppLanguage.de: 'Schlaf und Aufwachen',
    AppLanguage.fr: 'Sommeil et réveil',
  },
  'smYourSleepAndWakeTimes': {
    AppLanguage.fa: 'ساعت خواب‌وبیداریت',
    AppLanguage.en: 'Your sleep and wake times',
    AppLanguage.ar: 'أوقات نومك واستيقاظك',
    AppLanguage.es: 'Tus horarios de sueño y despertar',
    AppLanguage.de: 'Deine Schlaf- und Aufstehzeiten',
    AppLanguage.fr: 'Vos heures de coucher et de réveil',
  },
  'smCheckYourConnectionAndTryAgainYour': {
    AppLanguage.fa: 'اتصالت رو چک کن و دوباره تلاش کن؛ داده‌هات سر جاشونن.',
    AppLanguage.en: 'Check your connection and try again; your data is intact.',
    AppLanguage.ar: 'تحقق من اتصالك وحاول مجددًا؛ بياناتك كما هي.',
    AppLanguage.es:
        'Revisa tu conexión e inténtalo de nuevo; tus datos están intactos.',
    AppLanguage.de:
        'Prüfe deine Verbindung und versuche es erneut; deine Daten sind intakt.',
    AppLanguage.fr:
        'Vérifiez votre connexion et réessayez ; vos données sont intactes.',
  },
  'smPercentValue': {
    AppLanguage.fa: '{0}٪',
    AppLanguage.en: '{0}%',
    AppLanguage.ar: '{0}٪',
    AppLanguage.es: '{0}%',
    AppLanguage.de: '{0}%',
    AppLanguage.fr: '{0} %',
  },
  'smSmallStepsThatTakeYouToThe': {
    AppLanguage.fa: 'قدم‌های کوچیکی که تو رو به قله می‌رسونن.',
    AppLanguage.en: 'Small steps that take you to the peak.',
    AppLanguage.ar: 'خطوات صغيرة تأخذك إلى القمة.',
    AppLanguage.es: 'Pasos pequeños que te llevan a la cima.',
    AppLanguage.de: 'Kleine Schritte, die dich zum Gipfel bringen.',
    AppLanguage.fr: 'De petits pas qui vous mènent au sommet.',
  },
  'smYouHaveNotTakenAStepYet': {
    AppLanguage.fa: 'هنوز قدمی برنداشتی',
    AppLanguage.en: 'You have not taken a step yet',
    AppLanguage.ar: 'لم تخطُ خطوة بعد',
    AppLanguage.es: 'Aún no diste un paso',
    AppLanguage.de: 'Du hast noch keinen Schritt gemacht',
    AppLanguage.fr: 'Vous n\'avez pas encore fait de pas',
  },
  'smYouReachedThePeakThisMountainIs': {
    AppLanguage.fa: 'به قله رسیدی. این کوه دیگه مال توئه.',
    AppLanguage.en: 'You reached the peak. This mountain is yours now.',
    AppLanguage.ar: 'وصلت إلى القمة. هذا الجبل لك الآن.',
    AppLanguage.es: 'Llegaste a la cima. Esta montaña ya es tuya.',
    AppLanguage.de:
        'Du hast den Gipfel erreicht. Dieser Berg gehört jetzt dir.',
    AppLanguage.fr: 'Vous avez atteint le sommet. Cette montagne est à vous.',
  },
  'smThePeakIsSetNowConnectA': {
    AppLanguage.fa: 'قله مشخصه؛ حالا چند قدم کوچیک بهش وصل کن.',
    AppLanguage.en: 'The peak is set; now connect a few small steps to it.',
    AppLanguage.ar: 'القمة محددة؛ صِل بها الآن خطوات صغيرة.',
    AppLanguage.es:
        'La cima está definida; ahora conéctale unos pasos pequeños.',
    AppLanguage.de:
        'Der Gipfel steht; verbinde jetzt ein paar kleine Schritte damit.',
    AppLanguage.fr: 'Le sommet est défini ; reliez-lui quelques petits pas.',
  },
  'smYouTookStepsOfStepsRemain': {
    AppLanguage.fa: '{0} قدم از {1} قدم رو برداشتی؛ {2} قدم دیگه مونده.',
    AppLanguage.en: 'You took {0} steps of {1}; {2} steps remain.',
    AppLanguage.ar: 'خطوت {0} خطوة من {1}؛ تبقّى {2} خطوة.',
    AppLanguage.es: 'Diste {0} pasos de {1}; quedan {2} pasos.',
    AppLanguage.de:
        'Du hast {0} von {1} Schritten gemacht; {2} Schritte bleiben.',
    AppLanguage.fr: 'Vous avez fait {0} pas sur {1} ; il reste {2} pas.',
  },
  'smTaskCompleted': {
    AppLanguage.fa: 'وظیفه تکمیل شده',
    AppLanguage.en: 'Task completed',
    AppLanguage.ar: 'اكتملت المهمة',
    AppLanguage.es: 'Tarea completada',
    AppLanguage.de: 'Aufgabe erledigt',
    AppLanguage.fr: 'Tâche terminée',
  },
  'smDaysLeft': {
    AppLanguage.fa: ' • {0} روز مونده',
    AppLanguage.en: ' • {0} days left',
    AppLanguage.ar: ' • تبقّى {0} يوم',
    AppLanguage.es: ' • quedan {0} días',
    AppLanguage.de: ' • noch {0} Tage',
    AppLanguage.fr: ' • plus que {0} jours',
  },
  'smTomorrow': {
    AppLanguage.fa: ' • فردا',
    AppLanguage.en: ' • tomorrow',
    AppLanguage.ar: ' • غدًا',
    AppLanguage.es: ' • mañana',
    AppLanguage.de: ' • morgen',
    AppLanguage.fr: ' • demain',
  },
  'smToday2': {
    AppLanguage.fa: ' • امروز',
    AppLanguage.en: ' • today',
    AppLanguage.ar: ' • اليوم',
    AppLanguage.es: ' • hoy',
    AppLanguage.de: ' • heute',
    AppLanguage.fr: ' • aujourd\'hui',
  },
  'smPastItsDate': {
    AppLanguage.fa: ' • از تاریخش گذشته',
    AppLanguage.en: ' • past its date',
    AppLanguage.ar: ' • تجاوز تاريخه',
    AppLanguage.es: ' • pasó su fecha',
    AppLanguage.de: ' • Datum vorbei',
    AppLanguage.fr: ' • date dépassée',
  },
  'smNoMarkerMidWayYet': {
    AppLanguage.fa: 'هنوز نشونه‌ای وسط راه نیست',
    AppLanguage.en: 'No marker mid-way yet',
    AppLanguage.ar: 'لا علامة في منتصف الطريق بعد',
    AppLanguage.es: 'Aún no hay marcador en el camino',
    AppLanguage.de: 'Noch keine Markierung unterwegs',
    AppLanguage.fr: 'Pas encore de repère en chemin',
  },
  'smNoMilestoneIsRecordedForThisGoal': {
    AppLanguage.fa:
        'برای این هدف هنوز نقطهٔ مسیری ثبت نشده. یه نشونه بذار تا پیشرفتت رو قدم‌به‌قدم ببینی.',
    AppLanguage.en:
        'No milestone is recorded for this goal yet. Set a marker to see your progress step by step.',
    AppLanguage.ar:
        'لا نقطة مسار مسجلة لهذا الهدف بعد. ضع علامة لترى تقدمك خطوة بخطوة.',
    AppLanguage.es:
        'Aún no hay hitos para esta meta. Pon un marcador para ver tu progreso paso a paso.',
    AppLanguage.de:
        'Für dieses Ziel ist noch kein Meilenstein eingetragen. Setze eine Markierung, um deinen Fortschritt Schritt für Schritt zu sehen.',
    AppLanguage.fr:
        'Aucune étape enregistrée pour cet objectif. Placez un repère pour voir votre progression pas à pas.',
  },
  'smProgressOfMarker': {
    AppLanguage.fa: 'پیشرفت نشونهٔ «{0}»',
    AppLanguage.en: 'Progress of marker “{0}”',
    AppLanguage.ar: 'تقدم علامة «{0}»',
    AppLanguage.es: 'Progreso del marcador «{0}»',
    AppLanguage.de: 'Fortschritt der Markierung „{0}“',
    AppLanguage.fr: 'Progression du repère « {0} »',
  },
  'smOfWithSuffix': {
    AppLanguage.fa: '{0} از {1}{2}',
    AppLanguage.en: '{0} of {1}{2}',
    AppLanguage.ar: '{0} من {1}{2}',
    AppLanguage.es: '{0} de {1}{2}',
    AppLanguage.de: '{0} von {1}{2}',
    AppLanguage.fr: '{0} sur {1}{2}',
  },
  'smDecreaseByOneUnit': {
    AppLanguage.fa: 'یک واحد کم کن',
    AppLanguage.en: 'Decrease by one unit',
    AppLanguage.ar: 'إنقاص وحدة',
    AppLanguage.es: 'Restar una unidad',
    AppLanguage.de: 'Eine Einheit weniger',
    AppLanguage.fr: 'Diminuer d\'une unité',
  },
  'smIncreaseByOneUnit': {
    AppLanguage.fa: 'یک واحد اضافه کن',
    AppLanguage.en: 'Increase by one unit',
    AppLanguage.ar: 'زيادة وحدة',
    AppLanguage.es: 'Sumar una unidad',
    AppLanguage.de: 'Eine Einheit mehr',
    AppLanguage.fr: 'Augmenter d\'une unité',
  },
  'smNameYourPeakYouBuildItsPath': {
    AppLanguage.fa: 'قله‌ت رو اسم بذار؛ راهش رو قدم‌به‌قدم می‌سازی.',
    AppLanguage.en: 'Name your peak; you build its path step by step.',
    AppLanguage.ar: 'سمِّ قمتك؛ تبني طريقها خطوة بخطوة.',
    AppLanguage.es: 'Nombra tu cima; construyes su camino paso a paso.',
    AppLanguage.de:
        'Benenne deinen Gipfel; du baust seinen Weg Schritt für Schritt.',
    AppLanguage.fr:
        'Nommez votre sommet ; vous construisez son chemin pas à pas.',
  },
  'smSamePeakYouAreJustRefiningIts': {
    AppLanguage.fa: 'قله همونه، فقط نشونی‌ش رو دقیق‌تر می‌کنی.',
    AppLanguage.en: 'Same peak, you are just refining its marker.',
    AppLanguage.ar: 'القمة نفسها، أنت فقط تدقّق علامتها.',
    AppLanguage.es: 'La misma cima, solo refinas su marcador.',
    AppLanguage.de: 'Gleicher Gipfel, du verfeinerst nur seine Markierung.',
    AppLanguage.fr: 'Même sommet, vous affinez juste son repère.',
  },
  'smGoalTitleCannotBeEmpty': {
    AppLanguage.fa: 'عنوان هدف نمی‌تواند خالی باشد.',
    AppLanguage.en: 'Goal title cannot be empty.',
    AppLanguage.ar: 'لا يمكن أن يكون عنوان الهدف فارغًا.',
    AppLanguage.es: 'El título de la meta no puede estar vacío.',
    AppLanguage.de: 'Der Ziel-Titel darf nicht leer sein.',
    AppLanguage.fr: 'Le titre de l\'objectif ne peut pas être vide.',
  },
  'smGoalNotFound': {
    AppLanguage.fa: 'هدف پیدا نشد.',
    AppLanguage.en: 'Goal not found.',
    AppLanguage.ar: 'الهدف غير موجود.',
    AppLanguage.es: 'Meta no encontrada.',
    AppLanguage.de: 'Ziel nicht gefunden.',
    AppLanguage.fr: 'Objectif introuvable.',
  },
  'smMilestoneNotFound': {
    AppLanguage.fa: 'مایل‌استون پیدا نشد.',
    AppLanguage.en: 'Milestone not found.',
    AppLanguage.ar: 'النقطة غير موجودة.',
    AppLanguage.es: 'Hito no encontrado.',
    AppLanguage.de: 'Meilenstein nicht gefunden.',
    AppLanguage.fr: 'Étape introuvable.',
  },
  'smGoals': {
    AppLanguage.fa: '{0} هدف',
    AppLanguage.en: '{0} goals',
    AppLanguage.ar: '{0} هدف',
    AppLanguage.es: '{0} metas',
    AppLanguage.de: '{0} Ziele',
    AppLanguage.fr: '{0} objectifs',
  },
  'smYouHaveNotChosenAPeakYet': {
    AppLanguage.fa: 'هنوز قله‌ای انتخاب نکردی',
    AppLanguage.en: 'You have not chosen a peak yet',
    AppLanguage.ar: 'لم تختر قمة بعد',
    AppLanguage.es: 'Aún no elegiste una cima',
    AppLanguage.de: 'Du hast noch keinen Gipfel gewählt',
    AppLanguage.fr: 'Vous n\'avez pas encore choisi de sommet',
  },
  'smChooseYourFirstPeakYourGardenGrows': {
    AppLanguage.fa: 'اولین قله‌ت رو انتخاب کن؛ باغت از همین‌جا بزرگ می‌شه.',
    AppLanguage.en: 'Choose your first peak; your garden grows from here.',
    AppLanguage.ar: 'اختر قمتك الأولى؛ حديقتك تكبر من هنا.',
    AppLanguage.es: 'Elige tu primera cima; tu jardín crece desde aquí.',
    AppLanguage.de: 'Wähle deinen ersten Gipfel; dein Garten wächst von hier.',
    AppLanguage.fr:
        'Choisissez votre premier sommet ; votre jardin grandit d\'ici.',
  },
  'smPeaksAheadOfYouOneByOne': {
    AppLanguage.fa: '{0} قله جلوته؛ یکی‌یکی، با قدم‌های کوچیک.',
    AppLanguage.en: '{0} peaks ahead of you; one by one, with small steps.',
    AppLanguage.ar: '{0} قمة أمامك؛ واحدة واحدة، بخطوات صغيرة.',
    AppLanguage.es: '{0} cimas frente a ti; una a una, con pasos pequeños.',
    AppLanguage.de:
        '{0} Gipfel vor dir; einer nach dem anderen, mit kleinen Schritten.',
    AppLanguage.fr: '{0} sommets devant vous ; un par un, à petits pas.',
  },
  'smPeaksOnTheWayAndYouConquered': {
    AppLanguage.fa: '{0} قله در راهه و {1} تا رو فتح کردی. آفرین به تو.',
    AppLanguage.en: '{0} peaks on the way and you conquered {1}. Well done.',
    AppLanguage.ar: '{0} قمة في الطريق وفتحت {1}. أحسنت.',
    AppLanguage.es: '{0} cimas en camino y conquistaste {1}. Bien hecho.',
    AppLanguage.de:
        '{0} Gipfel unterwegs und {1} hast du erobert. Gut gemacht.',
    AppLanguage.fr: '{0} sommets en route et vous en avez conquis {1}. Bravo.',
  },
  'smCommaSpace': {
    AppLanguage.fa: '، ',
    AppLanguage.en: ', ',
    AppLanguage.ar: '، ',
    AppLanguage.es: ', ',
    AppLanguage.de: ', ',
    AppLanguage.fr: ', ',
  },
  'smProgressOfGoal': {
    AppLanguage.fa: 'پیشرفت هدف «{0}»',
    AppLanguage.en: 'Progress of goal “{0}”',
    AppLanguage.ar: 'تقدم هدف «{0}»',
    AppLanguage.es: 'Progreso de la meta «{0}»',
    AppLanguage.de: 'Fortschritt des Ziels „{0}“',
    AppLanguage.fr: 'Progression de l\'objectif « {0} »',
  },
  'smDecimalSeparator': {
    AppLanguage.fa: '٫',
    AppLanguage.en: '.',
    AppLanguage.ar: '٫',
    AppLanguage.es: '.',
    AppLanguage.de: ',',
    AppLanguage.fr: ',',
  },
  'smSetAMarkerMidWayToSee': {
    AppLanguage.fa: 'یه نشونه وسط راه بذار تا ببینی چقدر جلو اومدی.',
    AppLanguage.en: 'Set a marker mid-way to see how far you have come.',
    AppLanguage.ar: 'ضع علامة في منتصف الطريق لترى كم تقدّمت.',
    AppLanguage.es: 'Pon un marcador en el camino para ver cuánto avanzaste.',
    AppLanguage.de:
        'Setze eine Markierung unterwegs, um zu sehen, wie weit du gekommen bist.',
    AppLanguage.fr: 'Placez un repère en chemin pour voir votre avancée.',
  },
  'smSameMarkerYouAreJustRefiningIt': {
    AppLanguage.fa: 'نشونه همونه، فقط دقیق‌ترش می‌کنی.',
    AppLanguage.en: 'Same marker, you are just refining it.',
    AppLanguage.ar: 'العلامة نفسها، أنت فقط تدقّقها.',
    AppLanguage.es: 'El mismo marcador, solo lo refinas.',
    AppLanguage.de: 'Gleiche Markierung, du verfeinerst sie nur.',
    AppLanguage.fr: 'Même repère, vous l\'affinez juste.',
  },
  'smS': {
    AppLanguage.fa: 'ش',
    AppLanguage.en: 'S',
    AppLanguage.ar: 'س',
    AppLanguage.es: 'S',
    AppLanguage.de: 'S',
    AppLanguage.fr: 'S',
  },
  'smS2': {
    AppLanguage.fa: 'ی',
    AppLanguage.en: 'S',
    AppLanguage.ar: 'ح',
    AppLanguage.es: 'D',
    AppLanguage.de: 'S',
    AppLanguage.fr: 'D',
  },
  'smM': {
    AppLanguage.fa: 'د',
    AppLanguage.en: 'M',
    AppLanguage.ar: 'ن',
    AppLanguage.es: 'L',
    AppLanguage.de: 'M',
    AppLanguage.fr: 'L',
  },
  'smT': {
    AppLanguage.fa: 'س',
    AppLanguage.en: 'T',
    AppLanguage.ar: 'ث',
    AppLanguage.es: 'M',
    AppLanguage.de: 'D',
    AppLanguage.fr: 'M',
  },
  'smW': {
    AppLanguage.fa: 'چ',
    AppLanguage.en: 'W',
    AppLanguage.ar: 'ر',
    AppLanguage.es: 'X',
    AppLanguage.de: 'M',
    AppLanguage.fr: 'M',
  },
  'smT2': {
    AppLanguage.fa: 'پ',
    AppLanguage.en: 'T',
    AppLanguage.ar: 'خ',
    AppLanguage.es: 'J',
    AppLanguage.de: 'D',
    AppLanguage.fr: 'J',
  },
  'smF': {
    AppLanguage.fa: 'ج',
    AppLanguage.en: 'F',
    AppLanguage.ar: 'ج',
    AppLanguage.es: 'V',
    AppLanguage.de: 'F',
    AppLanguage.fr: 'V',
  },
  'smWeekdayDateSuffix': {
    AppLanguage.fa: '{0}، {1}{2}',
    AppLanguage.en: '{0}, {1}{2}',
    AppLanguage.ar: '{0}، {1}{2}',
    AppLanguage.es: '{0}, {1}{2}',
    AppLanguage.de: '{0}, {1}{2}',
    AppLanguage.fr: '{0}, {1}{2}',
  },
  'smPreviousMonth': {
    AppLanguage.fa: 'ماه قبل',
    AppLanguage.en: 'Previous month',
    AppLanguage.ar: 'الشهر السابق',
    AppLanguage.es: 'Mes anterior',
    AppLanguage.de: 'Vorheriger Monat',
    AppLanguage.fr: 'Mois précédent',
  },
  'smNextMonth': {
    AppLanguage.fa: 'ماه بعد',
    AppLanguage.en: 'Next month',
    AppLanguage.ar: 'الشهر التالي',
    AppLanguage.es: 'Mes siguiente',
    AppLanguage.de: 'Nächster Monat',
    AppLanguage.fr: 'Mois suivant',
  },
  'smBackToToday': {
    AppLanguage.fa: 'برگرد به امروز',
    AppLanguage.en: 'Back to today',
    AppLanguage.ar: 'العودة إلى اليوم',
    AppLanguage.es: 'Volver a hoy',
    AppLanguage.de: 'Zurück zu heute',
    AppLanguage.fr: 'Retour à aujourd\'hui',
  },
  'smThisDayIsQuiet': {
    AppLanguage.fa: 'این روز خلوته',
    AppLanguage.en: 'This day is quiet',
    AppLanguage.ar: 'هذا اليوم هادئ',
    AppLanguage.es: 'Este día está tranquilo',
    AppLanguage.de: 'Dieser Tag ist ruhig',
    AppLanguage.fr: 'Cette journée est calme',
  },
  'smTasksDone': {
    AppLanguage.fa: '{0} کار • {1} انجام‌شده',
    AppLanguage.en: '{0} tasks • {1} done',
    AppLanguage.ar: '{0} مهمة • {1} منجزة',
    AppLanguage.es: '{0} tareas • {1} hechas',
    AppLanguage.de: '{0} Aufgaben • {1} erledigt',
    AppLanguage.fr: '{0} tâches • {1} terminées',
  },
  'smDayCellSemantic': {
    AppLanguage.fa: '{0} {1}{2}{3}',
    AppLanguage.en: '{0} {1}{2}{3}',
    AppLanguage.ar: '{0} {1}{2}{3}',
    AppLanguage.es: '{0} {1}{2}{3}',
    AppLanguage.de: '{0} {1}{2}{3}',
    AppLanguage.fr: '{0} {1}{2}{3}',
  },
  'smWaterTheGardenPlants': {
    AppLanguage.fa: 'آبیاری گیاهان باغ',
    AppLanguage.en: 'Water the garden plants',
    AppLanguage.ar: 'سقي نباتات الحديقة',
    AppLanguage.es: 'Regar las plantas del jardín',
    AppLanguage.de: 'Gartenpflanzen gießen',
    AppLanguage.fr: 'Arroser les plantes du jardin',
  },
  'smInTheMorning': {
    AppLanguage.fa: 'ساعت ۸ صبح',
    AppLanguage.en: '8 in the morning',
    AppLanguage.ar: '٨ صباحًا',
    AppLanguage.es: '8 de la mañana',
    AppLanguage.de: '8 Uhr morgens',
    AppLanguage.fr: '8 h du matin',
  },
  'smWalkByTheRiver': {
    AppLanguage.fa: 'پیاده‌روی کنار رودخانه',
    AppLanguage.en: 'Walk by the river',
    AppLanguage.ar: 'مشي بجانب النهر',
    AppLanguage.es: 'Caminar junto al río',
    AppLanguage.de: 'Spaziergang am Fluss',
    AppLanguage.fr: 'Marcher au bord de la rivière',
  },
  'smMinutes': {
    AppLanguage.fa: '۳۰ دقیقه',
    AppLanguage.en: '30 minutes',
    AppLanguage.ar: '٣٠ دقيقة',
    AppLanguage.es: '30 minutos',
    AppLanguage.de: '30 Minuten',
    AppLanguage.fr: '30 minutes',
  },
  'smReadTenPagesOfABook': {
    AppLanguage.fa: 'خواندن ده صفحه کتاب',
    AppLanguage.en: 'Read ten pages of a book',
    AppLanguage.ar: 'قراءة عشر صفحات من كتاب',
    AppLanguage.es: 'Leer diez páginas de un libro',
    AppLanguage.de: 'Zehn Seiten eines Buchs lesen',
    AppLanguage.fr: 'Lire dix pages d\'un livre',
  },
  'smBeforeSleep': {
    AppLanguage.fa: 'پیش از خواب',
    AppLanguage.en: 'Before sleep',
    AppLanguage.ar: 'قبل النوم',
    AppLanguage.es: 'Antes de dormir',
    AppLanguage.de: 'Vor dem Schlafen',
    AppLanguage.fr: 'Avant de dormir',
  },
  'smBack': {
    AppLanguage.fa: 'بازگشت',
    AppLanguage.en: 'Back',
    AppLanguage.ar: 'رجوع',
    AppLanguage.es: 'Atrás',
    AppLanguage.de: 'Zurück',
    AppLanguage.fr: 'Retour',
  },
  'smComponentGallery': {
    AppLanguage.fa: 'گالری کامپوننت‌ها',
    AppLanguage.en: 'Component gallery',
    AppLanguage.ar: 'معرض المكونات',
    AppLanguage.es: 'Galería de componentes',
    AppLanguage.de: 'Komponenten-Galerie',
    AppLanguage.fr: 'Galerie de composants',
  },
  'smGallerySampleData': {
    AppLanguage.fa: 'داده‌های نمونهٔ گالری',
    AppLanguage.en: 'Gallery sample data',
    AppLanguage.ar: 'بيانات المعرض التجريبية',
    AppLanguage.es: 'Datos de ejemplo de la galería',
    AppLanguage.de: 'Galerie-Beispieldaten',
    AppLanguage.fr: 'Données d\'exemple de la galerie',
  },
  'smMaterialLevelsVersion': {
    AppLanguage.fa: 'سطح‌های متریال نسخهٔ ۳',
    AppLanguage.en: 'Material levels, version 3',
    AppLanguage.ar: 'مستويات الخامة، الإصدار ٣',
    AppLanguage.es: 'Niveles de material, versión 3',
    AppLanguage.de: 'Materialstufen, Version 3',
    AppLanguage.fr: 'Niveaux de matériau, version 3',
  },
  'smDGardenPlants': {
    AppLanguage.fa: 'گیاه‌های سه‌بعدی باغ',
    AppLanguage.en: '3D garden plants',
    AppLanguage.ar: 'نباتات الحديقة ثلاثية الأبعاد',
    AppLanguage.es: 'Plantas 3D del jardín',
    AppLanguage.de: '3D-Gartenpflanzen',
    AppLanguage.fr: 'Plantes 3D du jardin',
  },
  'smConcentricRadiusAndTypography': {
    AppLanguage.fa: 'شعاع هم‌مرکز و تایپوگرافی',
    AppLanguage.en: 'Concentric radius and typography',
    AppLanguage.ar: 'نصف قطر متحد المركز وطباعة',
    AppLanguage.es: 'Radio concéntrico y tipografía',
    AppLanguage.de: 'Konzentrischer Radius und Typografie',
    AppLanguage.fr: 'Rayon concentrique et typographie',
  },
  'smGlassCard': {
    AppLanguage.fa: 'کارت شیشه‌ای',
    AppLanguage.en: 'Glass card',
    AppLanguage.ar: 'بطاقة زجاجية',
    AppLanguage.es: 'Tarjeta de cristal',
    AppLanguage.de: 'Glaskarte',
    AppLanguage.fr: 'Carte en verre',
  },
  'smExogenousHero': {
    AppLanguage.fa: 'قهرمان برون‌زا',
    AppLanguage.en: 'Exogenous hero',
    AppLanguage.ar: 'بطل خارجي',
    AppLanguage.es: 'Héroe exógeno',
    AppLanguage.de: 'Exogener Hero',
    AppLanguage.fr: 'Héros exogène',
  },
  'smDBloomingPlant': {
    AppLanguage.fa: 'گیاه سه‌بعدی گل‌داده',
    AppLanguage.en: '3D blooming plant',
    AppLanguage.ar: 'نبتة مزهرة ثلاثية الأبعاد',
    AppLanguage.es: 'Planta florecida 3D',
    AppLanguage.de: 'Blühende 3D-Pflanze',
    AppLanguage.fr: 'Plante fleurie 3D',
  },
  'smGoalRunInTheForest': {
    AppLanguage.fa: 'هدف: دویدن در جنگل',
    AppLanguage.en: 'Goal: run in the forest',
    AppLanguage.ar: 'الهدف: الجري في الغابة',
    AppLanguage.es: 'Meta: correr en el bosque',
    AppLanguage.de: 'Ziel: im Wald laufen',
    AppLanguage.fr: 'Objectif : courir dans la forêt',
  },
  'smStonePathToTheGardenSNext': {
    AppLanguage.fa: 'مسیر سنگفرش تا قلهٔ بعدی باغ',
    AppLanguage.en: 'Stone path to the garden\'s next peak',
    AppLanguage.ar: 'طريق حجري إلى قمة الحديقة التالية',
    AppLanguage.es: 'Camino de piedra a la próxima cima del jardín',
    AppLanguage.de: 'Steinweg zum nächsten Gipfel des Gartens',
    AppLanguage.fr: 'Chemin de pierre vers le prochain sommet du jardin',
  },
  'smGoal': {
    AppLanguage.fa: 'هدف',
    AppLanguage.en: 'Goal',
    AppLanguage.ar: 'هدف',
    AppLanguage.es: 'Meta',
    AppLanguage.de: 'Ziel',
    AppLanguage.fr: 'Objectif',
  },
  'smHeroTapped': {
    AppLanguage.fa: 'قهرمان لمس شد',
    AppLanguage.en: 'Hero tapped',
    AppLanguage.ar: 'لُمس البطل',
    AppLanguage.es: 'Héroe tocado',
    AppLanguage.de: 'Hero angetippt',
    AppLanguage.fr: 'Héros touché',
  },
  'smMoodCheckIn': {
    AppLanguage.fa: 'چک‌این حال',
    AppLanguage.en: 'Mood check-in',
    AppLanguage.ar: 'تسجيل المزاج',
    AppLanguage.es: 'Registro de ánimo',
    AppLanguage.de: 'Stimmungs-Check-in',
    AppLanguage.fr: 'Point humeur',
  },
  'smCapsuleSegmentation': {
    AppLanguage.fa: 'بخش‌بندی کپسولی',
    AppLanguage.en: 'Capsule segmentation',
    AppLanguage.ar: 'تقسيم كبسولي',
    AppLanguage.es: 'Segmentación en cápsula',
    AppLanguage.de: 'Kapsel-Segmentierung',
    AppLanguage.fr: 'Segmentation en capsule',
  },
  'smProgressAndStats': {
    AppLanguage.fa: 'پیشرفت و آمار',
    AppLanguage.en: 'Progress and stats',
    AppLanguage.ar: 'التقدم والإحصائيات',
    AppLanguage.es: 'Progreso y estadísticas',
    AppLanguage.de: 'Fortschritt und Statistiken',
    AppLanguage.fr: 'Progression et statistiques',
  },
  'smWeeklyBarChart': {
    AppLanguage.fa: 'نمودار میله‌ای هفته',
    AppLanguage.en: 'Weekly bar chart',
    AppLanguage.ar: 'مخطط أعمدة أسبوعي',
    AppLanguage.es: 'Gráfico de barras semanal',
    AppLanguage.de: 'Wöchentliches Balkendiagramm',
    AppLanguage.fr: 'Graphique en barres hebdomadaire',
  },
  'smSoftAreaChart': {
    AppLanguage.fa: 'نمودار سطحی نرم',
    AppLanguage.en: 'Soft area chart',
    AppLanguage.ar: 'مخطط مساحة ناعم',
    AppLanguage.es: 'Gráfico de área suave',
    AppLanguage.de: 'Weiches Flächendiagramm',
    AppLanguage.fr: 'Graphique en aires doux',
  },
  'smTasks': {
    AppLanguage.fa: 'وظیفه‌ها',
    AppLanguage.en: 'Tasks',
    AppLanguage.ar: 'المهام',
    AppLanguage.es: 'Tareas',
    AppLanguage.de: 'Aufgaben',
    AppLanguage.fr: 'Tâches',
  },
  'smQuote': {
    AppLanguage.fa: 'نقل‌قول',
    AppLanguage.en: 'Quote',
    AppLanguage.ar: 'اقتباس',
    AppLanguage.es: 'Cita',
    AppLanguage.de: 'Zitat',
    AppLanguage.fr: 'Citation',
  },
  'smWithEverySmallDayOfCareThe': {
    AppLanguage.fa: 'باغ با هر روزِ کوچکِ مراقبت، یک برگ تازه باز می‌کند.',
    AppLanguage.en:
        'With every small day of care, the garden opens a fresh leaf.',
    AppLanguage.ar: 'مع كل يوم صغير من العناية، تفتح الحديقة ورقة جديدة.',
    AppLanguage.es:
        'Con cada pequeño día de cuidado, el jardín abre una hoja nueva.',
    AppLanguage.de:
        'Mit jedem kleinen Tag der Pflege öffnet der Garten ein frisches Blatt.',
    AppLanguage.fr:
        'Chaque petit jour de soin, le jardin ouvre une feuille nouvelle.',
  },
  'smGardenerSNote': {
    AppLanguage.fa: 'یادداشت باغبان',
    AppLanguage.en: 'Gardener\'s note',
    AppLanguage.ar: 'ملاحظة البستاني',
    AppLanguage.es: 'Nota del jardinero',
    AppLanguage.de: 'Notiz des Gärtners',
    AppLanguage.fr: 'Note du jardinier',
  },
  'smLabels': {
    AppLanguage.fa: 'برچسب‌ها',
    AppLanguage.en: 'Labels',
    AppLanguage.ar: 'الوسوم',
    AppLanguage.es: 'Etiquetas',
    AppLanguage.de: 'Etiketten',
    AppLanguage.fr: 'Étiquettes',
  },
  'smNature': {
    AppLanguage.fa: 'طبیعت',
    AppLanguage.en: 'Nature',
    AppLanguage.ar: 'الطبيعة',
    AppLanguage.es: 'Naturaleza',
    AppLanguage.de: 'Natur',
    AppLanguage.fr: 'Nature',
  },
  'smStreakChain': {
    AppLanguage.fa: 'رشتهٔ پیوستگی',
    AppLanguage.en: 'Streak chain',
    AppLanguage.ar: 'سلسلة الاستمرارية',
    AppLanguage.es: 'Cadena de racha',
    AppLanguage.de: 'Streak-Kette',
    AppLanguage.fr: 'Chaîne de série',
  },
  'smEmptyState': {
    AppLanguage.fa: 'حالت خالی',
    AppLanguage.en: 'Empty state',
    AppLanguage.ar: 'حالة فارغة',
    AppLanguage.es: 'Estado vacío',
    AppLanguage.de: 'Leerer Zustand',
    AppLanguage.fr: 'État vide',
  },
  'smNothingPlantedYet': {
    AppLanguage.fa: 'هنوز چیزی کاشته نشده',
    AppLanguage.en: 'Nothing planted yet',
    AppLanguage.ar: 'لا شيء مزروع بعد',
    AppLanguage.es: 'Nada plantado aún',
    AppLanguage.de: 'Noch nichts gepflanzt',
    AppLanguage.fr: 'Rien de planté pour l\'instant',
  },
  'smPlantYourGardenSFirstSeedTo': {
    AppLanguage.fa: 'اولین بذر باغت را بکار تا رشدش را هر روز ببینی.',
    AppLanguage.en: 'Plant your garden\'s first seed to see it grow every day.',
    AppLanguage.ar: 'ازرع أول بذرة في حديقتك لترى نموها كل يوم.',
    AppLanguage.es:
        'Planta la primera semilla de tu jardín para verla crecer cada día.',
    AppLanguage.de:
        'Pflanze den ersten Samen deines Gartens, um ihn jeden Tag wachsen zu sehen.',
    AppLanguage.fr:
        'Plantez la première graine de votre jardin pour la voir grandir chaque jour.',
  },
  'smSamplePlanting': {
    AppLanguage.fa: 'کاشت نمونه',
    AppLanguage.en: 'Sample planting',
    AppLanguage.ar: 'زرع تجريبي',
    AppLanguage.es: 'Plantación de ejemplo',
    AppLanguage.de: 'Beispiel-Pflanzung',
    AppLanguage.fr: 'Plantation d\'exemple',
  },
  'smButtonsChipsAndCelebration': {
    AppLanguage.fa: 'دکمه‌ها، چیپ‌ها و جشن',
    AppLanguage.en: 'Buttons, chips and celebration',
    AppLanguage.ar: 'الأزرار والرقائق والاحتفال',
    AppLanguage.es: 'Botones, chips y celebración',
    AppLanguage.de: 'Buttons, Chips und Feier',
    AppLanguage.fr: 'Boutons, puces et célébration',
  },
  'smDirectionalIcon': {
    AppLanguage.fa: 'آیکون جهت‌دار',
    AppLanguage.en: 'Directional icon',
    AppLanguage.ar: 'أيقونة اتجاهية',
    AppLanguage.es: 'Icono direccional',
    AppLanguage.de: 'Richtungs-Icon',
    AppLanguage.fr: 'Icône directionnelle',
  },
  'smReply': {
    AppLanguage.fa: 'پاسخ',
    AppLanguage.en: 'Reply',
    AppLanguage.ar: 'رد',
    AppLanguage.es: 'Responder',
    AppLanguage.de: 'Antworten',
    AppLanguage.fr: 'Répondre',
  },
  'smDone': {
    AppLanguage.fa: 'انجام شد',
    AppLanguage.en: 'Done',
    AppLanguage.ar: 'تم',
    AppLanguage.es: 'Hecho',
    AppLanguage.de: 'Erledigt',
    AppLanguage.fr: 'Terminé',
  },
  'smGardenIconSystemVersion': {
    AppLanguage.fa: 'سیستم آیکون باغ (نسخهٔ ۴)',
    AppLanguage.en: 'Garden icon system (version 4)',
    AppLanguage.ar: 'نظام أيقونات الحديقة (الإصدار ٤)',
    AppLanguage.es: 'Sistema de iconos del jardín (versión 4)',
    AppLanguage.de: 'Garten-Icon-System (Version 4)',
    AppLanguage.fr: 'Système d\'icônes du jardin (version 4)',
  },
  'smChromeDockHeaderSheet': {
    AppLanguage.fa: 'کروم — داک، هدر، شیت',
    AppLanguage.en: 'Chrome — dock, header, sheet',
    AppLanguage.ar: 'الكروم — الحوض والرأس والورقة',
    AppLanguage.es: 'Chrome — dock, encabezado, hoja',
    AppLanguage.de: 'Chrome — Dock, Kopfzeile, Sheet',
    AppLanguage.fr: 'Chrome — dock, en-tête, feuille',
  },
  'smTheOnlySurfaceAllowedLiveBlurCap': {
    AppLanguage.fa:
        'تنها سطحی که اجازهٔ بلور زنده دارد؛ سقف دو لایه در هر صفحه.',
    AppLanguage.en:
        'The only surface allowed live blur; cap of two layers per page.',
    AppLanguage.ar:
        'السطح الوحيد المسموح له بالتمويه الحي؛ حد طبقتين لكل صفحة.',
    AppLanguage.es:
        'La única superficie con desenfoque en vivo permitido; máximo dos capas por página.',
    AppLanguage.de:
        'Die einzige Fläche mit erlaubtem Live-Blur; maximal zwei Ebenen pro Seite.',
    AppLanguage.fr:
        'La seule surface autorisée au flou en direct ; maximum deux couches par page.',
  },
  'smContentCards': {
    AppLanguage.fa: 'محتوایی — کارت‌ها',
    AppLanguage.en: 'Content — cards',
    AppLanguage.ar: 'المحتوى — البطاقات',
    AppLanguage.es: 'Contenido — tarjetas',
    AppLanguage.de: 'Inhalt — Karten',
    AppLanguage.fr: 'Contenu — cartes',
  },
  'smFakeGlassWithAShinyEdgeNever': {
    AppLanguage.fa: 'شیشهٔ جعلی با لبهٔ براق؛ هیچ‌وقت بلور زنده ندارد.',
    AppLanguage.en: 'Fake glass with a shiny edge; never live blur.',
    AppLanguage.ar: 'زجاج مزيف بحافة لامعة؛ أبدًا تمويه حي.',
    AppLanguage.es:
        'Cristal falso con borde brillante; nunca desenfoque en vivo.',
    AppLanguage.de: 'Falsches Glas mit glänzender Kante; nie Live-Blur.',
    AppLanguage.fr: 'Verre factice à bord brillant ; jamais de flou en direct.',
  },
  'smSunkenInputAndSelectionPath': {
    AppLanguage.fa: 'فرورفته — ورودی و مسیر انتخاب',
    AppLanguage.en: 'Sunken — input and selection path',
    AppLanguage.ar: 'غائر — الإدخال ومسار الاختيار',
    AppLanguage.es: 'Hundido — entrada y ruta de selección',
    AppLanguage.de: 'Vertieft — Eingabe und Auswahlweg',
    AppLanguage.fr: 'Enfoncé — saisie et parcours de sélection',
  },
  'smMatteRecessedSurfaceForTextAndForms': {
    AppLanguage.fa: 'سطح مات و عقب‌نشسته برای متن و فرم.',
    AppLanguage.en: 'Matte, recessed surface for text and forms.',
    AppLanguage.ar: 'سطح مطفي غائر للنص والنماذج.',
    AppLanguage.es: 'Superficie mate y hundida para texto y formularios.',
    AppLanguage.de: 'Matte, vertiefte Fläche für Text und Formulare.',
    AppLanguage.fr: 'Surface mate et en retrait pour texte et formulaires.',
  },
  'smRaisedMainAction': {
    AppLanguage.fa: 'برجسته — کنش اصلی',
    AppLanguage.en: 'Raised — main action',
    AppLanguage.ar: 'بارز — الإجراء الرئيسي',
    AppLanguage.es: 'Elevado — acción principal',
    AppLanguage.de: 'Erhaben — Hauptaktion',
    AppLanguage.fr: 'Surélevé — action principale',
  },
  'smTheOnlyColoredElementOnEachPage': {
    AppLanguage.fa: 'تنها عنصر رنگی هر صفحه؛ رنگ روی سطح است، نه روی نوشته.',
    AppLanguage.en:
        'The only colored element on each page; color is on the surface, not the text.',
    AppLanguage.ar:
        'العنصر الملون الوحيد في كل صفحة؛ اللون على السطح لا على النص.',
    AppLanguage.es:
        'El único elemento de color en cada página; el color va en la superficie, no en el texto.',
    AppLanguage.de:
        'Das einzige farbige Element jeder Seite; Farbe liegt auf der Fläche, nicht auf dem Text.',
    AppLanguage.fr:
        'Le seul élément coloré de chaque page ; la couleur est sur la surface, pas sur le texte.',
  },
  'smScrollEdgeFade': {
    AppLanguage.fa: 'محو لبهٔ اسکرول',
    AppLanguage.en: 'Scroll edge fade',
    AppLanguage.ar: 'تلاشي حافة التمرير',
    AppLanguage.es: 'Desvanecimiento del borde de desplazamiento',
    AppLanguage.de: 'Scroll-Kanten-Fade',
    AppLanguage.fr: 'Fondu du bord de défilement',
  },
  'smContentDissolvesUnderTheChromeWithNo': {
    AppLanguage.fa: 'محتوا زیر کروم حل می‌شود، بدون خط سخت و بدون بلور.',
    AppLanguage.en:
        'Content dissolves under the chrome, with no hard line and no blur.',
    AppLanguage.ar: 'يذوب المحتوى تحت الكروم، بلا خط حاد وبلا تمويه.',
    AppLanguage.es:
        'El contenido se disuelve bajo el chrome, sin línea dura ni desenfoque.',
    AppLanguage.de:
        'Inhalt löst sich unter dem Chrome auf, ohne harte Linie und ohne Blur.',
    AppLanguage.fr:
        'Le contenu se dissout sous le chrome, sans ligne dure ni flou.',
  },
  'smGrowing': {
    AppLanguage.fa: 'در حال رشد',
    AppLanguage.en: 'Growing',
    AppLanguage.ar: 'ينمو',
    AppLanguage.es: 'Creciendo',
    AppLanguage.de: 'Wachsend',
    AppLanguage.fr: 'En croissance',
  },
  'smEmptyPot': {
    AppLanguage.fa: 'گلدان خالی',
    AppLanguage.en: 'Empty pot',
    AppLanguage.ar: 'أصيص فارغ',
    AppLanguage.es: 'Maceta vacía',
    AppLanguage.de: 'Leerer Topf',
    AppLanguage.fr: 'Pot vide',
  },
  'smBloomingCelebration': {
    AppLanguage.fa: 'جشن شکفتن',
    AppLanguage.en: 'Blooming celebration',
    AppLanguage.ar: 'احتفال الإزهار',
    AppLanguage.es: 'Celebración de floración',
    AppLanguage.de: 'Blüten-Feier',
    AppLanguage.fr: 'Célébration de floraison',
  },
  'smDPlant': {
    AppLanguage.fa: 'گیاه سه‌بعدی: {0}',
    AppLanguage.en: '3D plant: {0}',
    AppLanguage.ar: 'نبتة ثلاثية الأبعاد: {0}',
    AppLanguage.es: 'Planta 3D: {0}',
    AppLanguage.de: '3D-Pflanze: {0}',
    AppLanguage.fr: 'Plante 3D : {0}',
  },
  'smInnerSurfaceWithConcentricRadiusCardMinus': {
    AppLanguage.fa: 'سطح داخلی با شعاع هم‌مرکز {0} (کارت {1} منهای پدینگ {2})',
    AppLanguage.en:
        'Inner surface with concentric radius {0} (card {1} minus padding {2})',
    AppLanguage.ar:
        'سطح داخلي بنصف قطر متحد المركز {0} (البطاقة {1} ناقص الحشو {2})',
    AppLanguage.es:
        'Superficie interior con radio concéntrico {0} (tarjeta {1} menos relleno {2})',
    AppLanguage.de:
        'Innenfläche mit konzentrischem Radius {0} (Karte {1} minus Padding {2})',
    AppLanguage.fr:
        'Surface intérieure à rayon concentrique {0} (carte {1} moins marge {2})',
  },
  'smHeroTitleWithLeila': {
    AppLanguage.fa: 'عنوان قهرمانی با لیلا',
    AppLanguage.en: 'Hero title with Leila',
    AppLanguage.ar: 'عنوان بطولي مع ليلى',
    AppLanguage.es: 'Título hero con Leila',
    AppLanguage.de: 'Hero-Titel mit Leila',
    AppLanguage.fr: 'Titre héros avec Leila',
  },
  'smBodyTextWithPinarReadableAndCalm': {
    AppLanguage.fa:
        'متن بدنه با پینار، خوانا و آرام؛ ارقام فارسی {0} و تاریخ جلالی {1}.',
    AppLanguage.en:
        'Body text with Pinar, readable and calm; Persian digits {0} and Jalali date {1}.',
    AppLanguage.ar:
        'نص الجسم مع بينار، مقروء وهادئ؛ أرقام فارسية {0} وتاريخ جلالي {1}.',
    AppLanguage.es:
        'Texto con Pinar, legible y tranquilo; dígitos persas {0} y fecha jalali {1}.',
    AppLanguage.de:
        'Fließtext mit Pinar, lesbar und ruhig; persische Ziffern {0} und Jalali-Datum {1}.',
    AppLanguage.fr:
        'Texte avec Pinar, lisible et calme ; chiffres persans {0} et date jalali {1}.',
  },
  'smBloomed': {
    AppLanguage.fa: 'شکفت',
    AppLanguage.en: 'Bloomed',
    AppLanguage.ar: 'أزهر',
    AppLanguage.es: 'Floreció',
    AppLanguage.de: 'Geblüht',
    AppLanguage.fr: 'Éclos',
  },
  'smPaperOnlyForOneShortDecorativeWord': {
    AppLanguage.fa: 'کاغذ فقط برای یک واژهٔ کوتاه تزئینی.',
    AppLanguage.en: 'Paper only for one short decorative word.',
    AppLanguage.ar: 'الورق لكلمة زخرفية قصيرة واحدة فقط.',
    AppLanguage.es: 'Papel solo para una palabra decorativa corta.',
    AppLanguage.de: 'Papier nur für ein kurzes dekoratives Wort.',
    AppLanguage.fr: 'Papier seulement pour un court mot décoratif.',
  },
  'smDarkMode': {
    AppLanguage.fa: 'حالت تیره',
    AppLanguage.en: 'Dark mode',
    AppLanguage.ar: 'الوضع الداكن',
    AppLanguage.es: 'Modo oscuro',
    AppLanguage.de: 'Dunkelmodus',
    AppLanguage.fr: 'Mode sombre',
  },
  'smLargeText': {
    AppLanguage.fa: 'متن بزرگ ۲۰۰٪',
    AppLanguage.en: 'Large text 200%',
    AppLanguage.ar: 'نص كبير ٢٠٠٪',
    AppLanguage.es: 'Texto grande 200%',
    AppLanguage.de: 'Großer Text 200%',
    AppLanguage.fr: 'Grand texte 200 %',
  },
  'smRightToLeftDirection': {
    AppLanguage.fa: 'جهت راست‌به‌چپ',
    AppLanguage.en: 'Right-to-left direction',
    AppLanguage.ar: 'اتجاه من اليمين لليسار',
    AppLanguage.es: 'Dirección de derecha a izquierda',
    AppLanguage.de: 'Rechts-nach-links-Richtung',
    AppLanguage.fr: 'Direction droite-à-gauche',
  },
  'smPerformanceModeNoLiveBlurAndParticles': {
    AppLanguage.fa: 'حالت کارایی (بدون بلور زنده و ذرات)',
    AppLanguage.en: 'Performance mode (no live blur and particles)',
    AppLanguage.ar: 'وضع الأداء (بدون تمويه حي وجسيمات)',
    AppLanguage.es: 'Modo rendimiento (sin desenfoque en vivo ni partículas)',
    AppLanguage.de: 'Leistungsmodus (kein Live-Blur und Partikel)',
    AppLanguage.fr: 'Mode performance (sans flou en direct ni particules)',
  },
  'smAmbientParticles': {
    AppLanguage.fa: 'ذرات محیطی',
    AppLanguage.en: 'Ambient particles',
    AppLanguage.ar: 'جسيمات محيطة',
    AppLanguage.es: 'Partículas ambientales',
    AppLanguage.de: 'Umgebungspartikel',
    AppLanguage.fr: 'Particules d\'ambiance',
  },
  'smEffectsStatusAnimationLiveBlurParticles': {
    AppLanguage.fa: 'وضعیت افکت‌ها: انیمیشن {0}، بلور زنده {1}، ذرات {2}',
    AppLanguage.en:
        'Effects status: animation {0}, live blur {1}, particles {2}',
    AppLanguage.ar:
        'حالة التأثيرات: الحركة {0}، التمويه الحي {1}، الجسيمات {2}',
    AppLanguage.es:
        'Estado de efectos: animación {0}, desenfoque en vivo {1}, partículas {2}',
    AppLanguage.de: 'Effekt-Status: Animation {0}, Live-Blur {1}, Partikel {2}',
    AppLanguage.fr:
        'État des effets : animation {0}, flou en direct {1}, particules {2}',
  },
  'smBasicContentFakeNoLiveBlur': {
    AppLanguage.fa: 'محتوایی پایه (جعلی، بدون بلور زنده)',
    AppLanguage.en: 'Basic content (fake, no live blur)',
    AppLanguage.ar: 'محتوى أساسي (مزيف، بدون تمويه حي)',
    AppLanguage.es: 'Contenido básico (falso, sin desenfoque en vivo)',
    AppLanguage.de: 'Basis-Inhalt (falsch, kein Live-Blur)',
    AppLanguage.fr: 'Contenu de base (factice, sans flou en direct)',
  },
  'smRaisedContent': {
    AppLanguage.fa: 'محتوایی برجسته',
    AppLanguage.en: 'Raised content',
    AppLanguage.ar: 'محتوى بارز',
    AppLanguage.es: 'Contenido elevado',
    AppLanguage.de: 'Erhabener Inhalt',
    AppLanguage.fr: 'Contenu surélevé',
  },
  'smSampleTappableFloatingCard': {
    AppLanguage.fa: 'کارت شناور قابل لمس نمونه',
    AppLanguage.en: 'Sample tappable floating card',
    AppLanguage.ar: 'بطاقة عائمة تجريبية قابلة للمس',
    AppLanguage.es: 'Tarjeta flotante de ejemplo tocable',
    AppLanguage.de: 'Beispiel schwebende, antippbare Karte',
    AppLanguage.fr: 'Carte flottante d\'exemple touchable',
  },
  'smCardTapped': {
    AppLanguage.fa: 'کارت لمس شد',
    AppLanguage.en: 'Card tapped',
    AppLanguage.ar: 'لُمست البطاقة',
    AppLanguage.es: 'Tarjeta tocada',
    AppLanguage.de: 'Karte angetippt',
    AppLanguage.fr: 'Carte touchée',
  },
  'smTappableFloatingChromePressToCollapse': {
    AppLanguage.fa: 'کروم شناور قابل لمس — فشار بده تا جمع شود',
    AppLanguage.en: 'Tappable floating chrome — press to collapse',
    AppLanguage.ar: 'كروم عائم قابل للمس — اضغط لطيّه',
    AppLanguage.es: 'Chrome flotante tocable — presiona para contraer',
    AppLanguage.de: 'Antippbares schwebendes Chrome — drücken zum Einklappen',
    AppLanguage.fr: 'Chrome flottant touchable — appuyez pour replier',
  },
  'smStreakDays': {
    AppLanguage.fa: 'روز پیوستگی',
    AppLanguage.en: 'streak days',
    AppLanguage.ar: 'أيام استمرارية',
    AppLanguage.es: 'días de racha',
    AppLanguage.de: 'Streak-Tage',
    AppLanguage.fr: 'jours de série',
  },
  'smBestRecordIsNear': {
    AppLanguage.fa: 'بهترین رکورد نزدیک است',
    AppLanguage.en: 'Best record is near',
    AppLanguage.ar: 'أفضل رقم قريب',
    AppLanguage.es: 'El mejor récord está cerca',
    AppLanguage.de: 'Bestleistung ist nah',
    AppLanguage.fr: 'Le meilleur record est proche',
  },
  'smStreakStats': {
    AppLanguage.fa: 'آمار پیوستگی',
    AppLanguage.en: 'Streak stats',
    AppLanguage.ar: 'إحصائيات الاستمرارية',
    AppLanguage.es: 'Estadísticas de racha',
    AppLanguage.de: 'Streak-Statistik',
    AppLanguage.fr: 'Statistiques de série',
  },
  'smTodaySGlassesOfWater': {
    AppLanguage.fa: 'لیوان آب امروز',
    AppLanguage.en: 'Today\'s glasses of water',
    AppLanguage.ar: 'أكواب ماء اليوم',
    AppLanguage.es: 'Vasos de agua de hoy',
    AppLanguage.de: 'Heutige Gläser Wasser',
    AppLanguage.fr: 'Verres d\'eau du jour',
  },
  'smTwoGlassesLeft': {
    AppLanguage.fa: 'دو لیوان مانده',
    AppLanguage.en: 'Two glasses left',
    AppLanguage.ar: 'تبقّى كوبان',
    AppLanguage.es: 'Quedan dos vasos',
    AppLanguage.de: 'Zwei Gläser übrig',
    AppLanguage.fr: 'Plus que deux verres',
  },
  'smProgressRingWithPersianDigits': {
    AppLanguage.fa: 'حلقهٔ پیشرفت با ارقام فارسی',
    AppLanguage.en: 'Progress ring with Persian digits',
    AppLanguage.ar: 'حلقة تقدم بأرقام فارسية',
    AppLanguage.es: 'Anillo de progreso con dígitos persas',
    AppLanguage.de: 'Fortschrittsring mit persischen Ziffern',
    AppLanguage.fr: 'Anneau de progression avec chiffres persans',
  },
  'smDecreaseSampleProgress': {
    AppLanguage.fa: 'کم کردن پیشرفت نمونه',
    AppLanguage.en: 'Decrease sample progress',
    AppLanguage.ar: 'إنقاص تقدم العينة',
    AppLanguage.es: 'Disminuir progreso de ejemplo',
    AppLanguage.de: 'Beispiel-Fortschritt verringern',
    AppLanguage.fr: 'Diminuer la progression d\'exemple',
  },
  'smIncreaseSampleProgress': {
    AppLanguage.fa: 'زیاد کردن پیشرفت نمونه',
    AppLanguage.en: 'Increase sample progress',
    AppLanguage.ar: 'زيادة تقدم العينة',
    AppLanguage.es: 'Aumentar progreso de ejemplo',
    AppLanguage.de: 'Beispiel-Fortschritt erhöhen',
    AppLanguage.fr: 'Augmenter la progression d\'exemple',
  },
  'smAllTasksAreGone': {
    AppLanguage.fa: 'همهٔ وظیفه‌ها رفتند',
    AppLanguage.en: 'All tasks are gone',
    AppLanguage.ar: 'ذهبت كل المهام',
    AppLanguage.es: 'Todas las tareas se fueron',
    AppLanguage.de: 'Alle Aufgaben sind weg',
    AppLanguage.fr: 'Toutes les tâches sont parties',
  },
  'smToSeeTheSamplesAgainRestoreThe': {
    AppLanguage.fa: 'برای دیدن دوبارهٔ نمونه‌ها، فهرست را برگردان.',
    AppLanguage.en: 'To see the samples again, restore the list.',
    AppLanguage.ar: 'لرؤية العينات مجددًا، استعد القائمة.',
    AppLanguage.es: 'Para ver los ejemplos otra vez, restaura la lista.',
    AppLanguage.de:
        'Um die Beispiele wieder zu sehen, stelle die Liste wieder her.',
    AppLanguage.fr: 'Pour revoir les exemples, restaurez la liste.',
  },
  'smRestoreSamples': {
    AppLanguage.fa: 'بازگردانی نمونه‌ها',
    AppLanguage.en: 'Restore samples',
    AppLanguage.ar: 'استعادة العينات',
    AppLanguage.es: 'Restaurar ejemplos',
    AppLanguage.de: 'Beispiele wiederherstellen',
    AppLanguage.fr: 'Restaurer les exemples',
  },
  'smWasPostponed': {
    AppLanguage.fa: '«{0}» به تعویق افتاد',
    AppLanguage.en: '“{0}” was postponed',
    AppLanguage.ar: 'أُجّلت «{0}»',
    AppLanguage.es: '«{0}» se pospuso',
    AppLanguage.de: '„{0}“ wurde verschoben',
    AppLanguage.fr: '« {0} » a été reportée',
  },
  'smWasDeleted': {
    AppLanguage.fa: '«{0}» حذف شد',
    AppLanguage.en: '“{0}” was deleted',
    AppLanguage.ar: 'حُذفت «{0}»',
    AppLanguage.es: '«{0}» se borró',
    AppLanguage.de: '„{0}“ wurde gelöscht',
    AppLanguage.fr: '« {0} » a été supprimée',
  },
  'smUndo': {
    AppLanguage.fa: 'بازگردانی',
    AppLanguage.en: 'Undo',
    AppLanguage.ar: 'تراجع',
    AppLanguage.es: 'Deshacer',
    AppLanguage.de: 'Rückgängig',
    AppLanguage.fr: 'Annuler',
  },
  'smTapToOpenFocus': {
    AppLanguage.fa: '{0}، {1}، برای باز کردن پومودورو لمس کن',
    AppLanguage.en: '{0}, {1}, tap to open focus',
    AppLanguage.ar: '{0}، {1}، المس لفتح البومودورو',
    AppLanguage.es: '{0}, {1}, toca para abrir concentración',
    AppLanguage.de: '{0}, {1}, tippen um Fokus zu öffnen',
    AppLanguage.fr: '{0}, {1}, touchez pour ouvrir la concentration',
  },
  'smGoodMorningGardener': {
    AppLanguage.fa: 'صبح بخیر، باغبان',
    AppLanguage.en: 'Good morning, gardener',
    AppLanguage.ar: 'صباح الخير يا بستاني',
    AppLanguage.es: 'Buenos días, jardinero',
    AppLanguage.de: 'Guten Morgen, Gärtner',
    AppLanguage.fr: 'Bonjour, jardinier',
  },
  'smTodayYourGardenWantsJustOneGlass': {
    AppLanguage.fa: 'امروز باغت فقط یک لیوان آب می‌خواهد.',
    AppLanguage.en: 'Today your garden wants just one glass of water.',
    AppLanguage.ar: 'اليوم حديقتك تريد كوب ماء واحدًا فقط.',
    AppLanguage.es: 'Hoy tu jardín quiere solo un vaso de agua.',
    AppLanguage.de: 'Heute möchte dein Garten nur ein Glas Wasser.',
    AppLanguage.fr: 'Aujourd\'hui votre jardin ne veut qu\'un verre d\'eau.',
  },
  'smWateringStreak': {
    AppLanguage.fa: 'پیوستگی آبیاری',
    AppLanguage.en: 'Watering streak',
    AppLanguage.ar: 'استمرارية السقي',
    AppLanguage.es: 'Racha de riego',
    AppLanguage.de: 'Gieß-Streak',
    AppLanguage.fr: 'Série d\'arrosage',
  },
  'smTodaySActions': {
    AppLanguage.fa: 'اقدام‌های امروز',
    AppLanguage.en: 'Today\'s actions',
    AppLanguage.ar: 'إجراءات اليوم',
    AppLanguage.es: 'Acciones de hoy',
    AppLanguage.de: 'Heutige Aktionen',
    AppLanguage.fr: 'Actions du jour',
  },
  'smThreeSmallStepsThatIsEnough': {
    AppLanguage.fa: 'سه قدم کوچک، همین کافی است',
    AppLanguage.en: 'Three small steps, that is enough',
    AppLanguage.ar: 'ثلاث خطوات صغيرة، هذا يكفي',
    AppLanguage.es: 'Tres pasos pequeños, eso basta',
    AppLanguage.de: 'Drei kleine Schritte, das reicht',
    AppLanguage.fr: 'Trois petits pas, c\'est assez',
  },
  'smRemindMeLater': {
    AppLanguage.fa: 'بعداً یادم بنداز',
    AppLanguage.en: 'Remind me later',
    AppLanguage.ar: 'ذكّرني لاحقًا',
    AppLanguage.es: 'Recuérdame luego',
    AppLanguage.de: 'Erinnere mich später',
    AppLanguage.fr: 'Me le rappeler plus tard',
  },
  'smDeleteHabit': {
    AppLanguage.fa: 'حذف عادت',
    AppLanguage.en: 'Delete habit',
    AppLanguage.ar: 'حذف العادة',
    AppLanguage.es: 'Borrar hábito',
    AppLanguage.de: 'Gewohnheit löschen',
    AppLanguage.fr: 'Supprimer l\'habitude',
  },
  'smSaving2': {
    AppLanguage.fa: 'در حال ذخیره',
    AppLanguage.en: 'Saving',
    AppLanguage.ar: 'جارٍ الحفظ',
    AppLanguage.es: 'Guardando',
    AppLanguage.de: 'Speichern',
    AppLanguage.fr: 'Enregistrement',
  },
  'smDisabled': {
    AppLanguage.fa: 'غیرفعال',
    AppLanguage.en: 'Disabled',
    AppLanguage.ar: 'معطّل',
    AppLanguage.es: 'Desactivado',
    AppLanguage.de: 'Deaktiviert',
    AppLanguage.fr: 'Désactivé',
  },
  'smWellDoneTodaySWateringIsComplete': {
    AppLanguage.fa: 'آفرین! آبیاری امروز کامل شد',
    AppLanguage.en: 'Well done! Today\'s watering is complete',
    AppLanguage.ar: 'أحسنت! اكتمل سقي اليوم',
    AppLanguage.es: '¡Bien hecho! El riego de hoy está completo',
    AppLanguage.de: 'Gut gemacht! Heutiges Gießen ist abgeschlossen',
    AppLanguage.fr: 'Bravo ! L\'arrosage du jour est terminé',
  },
  'smSuccessCelebration': {
    AppLanguage.fa: 'جشن موفقیت',
    AppLanguage.en: 'Success celebration',
    AppLanguage.ar: 'احتفال النجاح',
    AppLanguage.es: 'Celebración de éxito',
    AppLanguage.de: 'Erfolgs-Feier',
    AppLanguage.fr: 'Célébration de réussite',
  },
  'smWithTheWaterButtonPetalsOpen': {
    AppLanguage.fa: 'با دکمه آبیاری، گل‌برگ‌ها باز می‌شوند.',
    AppLanguage.en: 'With the water button, petals open.',
    AppLanguage.ar: 'بزر السقي تنفتح البتلات.',
    AppLanguage.es: 'Con el botón de regar, los pétalos se abren.',
    AppLanguage.de: 'Mit dem Gieß-Button öffnen sich die Blütenblätter.',
    AppLanguage.fr: 'Avec le bouton d\'arrosage, les pétales s\'ouvrent.',
  },
  'smOpenSheet': {
    AppLanguage.fa: 'باز کردن شیت',
    AppLanguage.en: 'Open sheet',
    AppLanguage.ar: 'فتح الورقة',
    AppLanguage.es: 'Abrir hoja',
    AppLanguage.de: 'Sheet öffnen',
    AppLanguage.fr: 'Ouvrir la feuille',
  },
  'smWateringReminder': {
    AppLanguage.fa: 'یادآوری آبیاری',
    AppLanguage.en: 'Watering reminder',
    AppLanguage.ar: 'تذكير السقي',
    AppLanguage.es: 'Recordatorio de riego',
    AppLanguage.de: 'Gieß-Erinnerung',
    AppLanguage.fr: 'Rappel d\'arrosage',
  },
  'smEveryDayAtEightInTheMorning': {
    AppLanguage.fa: 'هر روز ساعت هشت صبح، یک یادآوری مهربان می‌گیری.',
    AppLanguage.en:
        'Every day at eight in the morning, you get a kind reminder.',
    AppLanguage.ar: 'كل يوم في الثامنة صباحًا، يصلك تذكير لطيف.',
    AppLanguage.es:
        'Cada día a las ocho de la mañana, recibes un recordatorio amable.',
    AppLanguage.de:
        'Jeden Tag um acht Uhr morgens bekommst du eine freundliche Erinnerung.',
    AppLanguage.fr:
        'Chaque jour à huit heures du matin, vous recevez un rappel bienveillant.',
  },
  'smDialog': {
    AppLanguage.fa: 'دیالوگ',
    AppLanguage.en: 'Dialog',
    AppLanguage.ar: 'حوار',
    AppLanguage.es: 'Diálogo',
    AppLanguage.de: 'Dialog',
    AppLanguage.fr: 'Boîte de dialogue',
  },
  'smLeavingTheGarden': {
    AppLanguage.fa: 'باغ را ترک می‌کنی؟',
    AppLanguage.en: 'Leaving the garden?',
    AppLanguage.ar: 'تغادر الحديقة؟',
    AppLanguage.es: '¿Dejas el jardín?',
    AppLanguage.de: 'Verlässt du den Garten?',
    AppLanguage.fr: 'Vous quittez le jardin ?',
  },
  'smYourPlantsStayHereWaitingForYou': {
    AppLanguage.fa: 'گیاه‌هایت همین‌جا منتظرت می‌مانند.',
    AppLanguage.en: 'Your plants stay here waiting for you.',
    AppLanguage.ar: 'نباتاتك تبقى هنا بانتظارك.',
    AppLanguage.es: 'Tus plantas se quedan aquí esperándote.',
    AppLanguage.de: 'Deine Pflanzen bleiben hier und warten auf dich.',
    AppLanguage.fr: 'Vos plantes restent ici à vous attendre.',
  },
  'smIWillStay': {
    AppLanguage.fa: 'می‌مانم',
    AppLanguage.en: 'I will stay',
    AppLanguage.ar: 'سأبقى',
    AppLanguage.es: 'Me quedo',
    AppLanguage.de: 'Ich bleibe',
    AppLanguage.fr: 'Je reste',
  },
  'smSnackbar': {
    AppLanguage.fa: 'اسنک‌بار',
    AppLanguage.en: 'Snackbar',
    AppLanguage.ar: 'شريط إشعار',
    AppLanguage.es: 'Snackbar',
    AppLanguage.de: 'Snackbar',
    AppLanguage.fr: 'Snackbar',
  },
  'smTodaySWateringWasRecorded': {
    AppLanguage.fa: 'آبیاری امروز ثبت شد',
    AppLanguage.en: 'Today\'s watering was recorded',
    AppLanguage.ar: 'سُجّل سقي اليوم',
    AppLanguage.es: 'El riego de hoy se registró',
    AppLanguage.de: 'Heutiges Gießen wurde eingetragen',
    AppLanguage.fr: 'L\'arrosage du jour a été enregistré',
  },
  'smMyAccount': {
    AppLanguage.fa: 'حساب من',
    AppLanguage.en: 'My account',
    AppLanguage.ar: 'حسابي',
    AppLanguage.es: 'Mi cuenta',
    AppLanguage.de: 'Mein Konto',
    AppLanguage.fr: 'Mon compte',
  },
  'smNinePlus': {
    AppLanguage.fa: '۹+',
    AppLanguage.en: '9+',
    AppLanguage.ar: '٩+',
    AppLanguage.es: '9+',
    AppLanguage.de: '9+',
    AppLanguage.fr: '9+',
  },
  'smDigitSample': {
    AppLanguage.fa: '۰۱۲۳۴۵۶۷۸۹',
    AppLanguage.en: '0123456789',
    AppLanguage.ar: '٠١٢٣٤٥٦٧٨٩',
    AppLanguage.es: '0123456789',
    AppLanguage.de: '0123456789',
    AppLanguage.fr: '0123456789',
  },
  'smOopsSomethingDidNotGoRight': {
    AppLanguage.fa: 'اوه! یه چیزی درست پیش نرفت',
    AppLanguage.en: 'Oops! Something did not go right',
    AppLanguage.ar: 'أوه! شيء لم يسر كما يجب',
    AppLanguage.es: '¡Ups! Algo no salió bien',
    AppLanguage.de: 'Hoppla! Etwas lief nicht richtig',
    AppLanguage.fr: 'Oups ! Quelque chose s\'est mal passé',
  },
  'smDonTWorryYourDataIsIntact': {
    AppLanguage.fa:
        'نگران نباش، داده‌هایت سر جاشون هستن. یه بار برگرد به صفحهٔ اصلی و دوباره تلاش کن.',
    AppLanguage.en:
        'Don\'t worry, your data is intact. Go back to the home page once and try again.',
    AppLanguage.ar:
        'لا تقلق، بياناتك كما هي. عد إلى الصفحة الرئيسية مرة وحاول مجددًا.',
    AppLanguage.es:
        'No te preocupes, tus datos están intactos. Vuelve a la página principal e inténtalo de nuevo.',
    AppLanguage.de:
        'Keine Sorge, deine Daten sind intakt. Geh einmal zur Startseite zurück und versuche es erneut.',
    AppLanguage.fr:
        'Pas d\'inquiétude, vos données sont intactes. Retournez à la page d\'accueil et réessayez.',
  },
  'smIfItStillDoesNotWorkClose': {
    AppLanguage.fa: 'اگه باز هم نشد، برنامه رو ببند و دوباره بازش کن.',
    AppLanguage.en: 'If it still does not work, close the app and reopen it.',
    AppLanguage.ar: 'إن لم ينجح بعد، أغلق التطبيق وأعد فتحه.',
    AppLanguage.es: 'Si aún no funciona, cierra la app y vuelve a abrirla.',
    AppLanguage.de:
        'Wenn es immer noch nicht geht, schließe die App und öffne sie erneut.',
    AppLanguage.fr:
        'Si cela ne marche toujours pas, fermez l\'app et rouvrez-la.',
  },
  'smBackToHomePage': {
    AppLanguage.fa: 'برگرد به صفحهٔ اصلی',
    AppLanguage.en: 'Back to home page',
    AppLanguage.ar: 'العودة إلى الصفحة الرئيسية',
    AppLanguage.es: 'Volver a la página principal',
    AppLanguage.de: 'Zurück zur Startseite',
    AppLanguage.fr: 'Retour à la page d\'accueil',
  },
  'smGoals2': {
    AppLanguage.fa: 'هدف‌ها',
    AppLanguage.en: 'Goals',
    AppLanguage.ar: 'الأهداف',
    AppLanguage.es: 'Metas',
    AppLanguage.de: 'Ziele',
    AppLanguage.fr: 'Objectifs',
  },
  'smFitness': {
    AppLanguage.fa: 'ورزش',
    AppLanguage.en: 'Fitness',
    AppLanguage.ar: 'الرياضة',
    AppLanguage.es: 'Ejercicio',
    AppLanguage.de: 'Fitness',
    AppLanguage.fr: 'Sport',
  },
  'smCoach': {
    AppLanguage.fa: 'مربی',
    AppLanguage.en: 'Coach',
    AppLanguage.ar: 'المدرب',
    AppLanguage.es: 'Entrenador',
    AppLanguage.de: 'Coach',
    AppLanguage.fr: 'Coach',
  },
  'smMoonlightGarden': {
    AppLanguage.fa: 'باغ مهتاب',
    AppLanguage.en: 'Moonlight Garden',
    AppLanguage.ar: 'حديقة ضوء القمر',
    AppLanguage.es: 'Jardín de Luna',
    AppLanguage.de: 'Mondscheingarten',
    AppLanguage.fr: 'Jardin au clair de lune',
  },
  'smMyLittleGreenhouse': {
    AppLanguage.fa: 'گلخانهٔ کوچک من',
    AppLanguage.en: 'My little greenhouse',
    AppLanguage.ar: 'دفيئتي الصغيرة',
    AppLanguage.es: 'Mi pequeño invernadero',
    AppLanguage.de: 'Mein kleines Gewächshaus',
    AppLanguage.fr: 'Ma petite serre',
  },
  'smShade': {
    AppLanguage.fa: 'سایه‌سار',
    AppLanguage.en: 'Shade',
    AppLanguage.ar: 'الظل',
    AppLanguage.es: 'Sombra',
    AppLanguage.de: 'Schatten',
    AppLanguage.fr: 'Ombre',
  },
  'smSpringGarden': {
    AppLanguage.fa: 'باغ بهار',
    AppLanguage.en: 'Spring Garden',
    AppLanguage.ar: 'حديقة الربيع',
    AppLanguage.es: 'Jardín de Primavera',
    AppLanguage.de: 'Frühlingsgarten',
    AppLanguage.fr: 'Jardin de printemps',
  },
  'smStudy': {
    AppLanguage.fa: 'مطالعه',
    AppLanguage.en: 'Study',
    AppLanguage.ar: 'الدراسة',
    AppLanguage.es: 'Estudio',
    AppLanguage.de: 'Lernen',
    AppLanguage.fr: 'Étude',
  },
  'smRemindersLookExactlyLikeThis': {
    AppLanguage.fa: 'یادآوری‌ها دقیقاً این‌شکلی‌ان',
    AppLanguage.en: 'Reminders look exactly like this',
    AppLanguage.ar: 'التذكيرات تبدو هكذا تمامًا',
    AppLanguage.es: 'Los recordatorios se ven así',
    AppLanguage.de: 'Erinnerungen sehen genau so aus',
    AppLanguage.fr: 'Les rappels ressemblent exactement à ceci',
  },
  'smBeforeThePhoneAsksYourPermissionSee': {
    AppLanguage.fa:
        'قبل از اینکه گوشی ازت اجازه بخواد، ببین چی قراره بیاد: روزی حداکثر {0} یادآوری، و توی ساعت خوابت ({1}) هیچ صدایی از باغ نمیاد؛ یادآوری اون ساعت‌ها میفته برای وقتی بیدار شدی. زنگ تمرکزی که خودت شروعش می‌کنی جداست و همیشه سر وقتشه.',
    AppLanguage.en:
        'Before the phone asks your permission, see what will come: at most {0} reminders a day, and during your sleep hours ({1}) no sound comes from the garden; reminders in those hours wait until you wake. The focus alarm you start yourself is separate and always on time.',
    AppLanguage.ar:
        'قبل أن يطلب الهاتف إذنك، شاهد ما سيأتي: بحد أقصى {0} تذكيرات يوميًا، وفي ساعات نومك ({1}) لا صوت من الحديقة؛ تذكيرات تلك الساعات تنتظر حتى تستيقظ. منبه التركيز الذي تبدأه بنفسك منفصل ودائمًا في وقته.',
    AppLanguage.es:
        'Antes de que el teléfono pida permiso, mira lo que vendrá: como máximo {0} recordatorios al día, y en tus horas de sueño ({1}) no llega sonido del jardín; los recordatorios de esas horas esperan a que despiertes. La alarma de concentración que tú inicias es aparte y siempre puntual.',
    AppLanguage.de:
        'Bevor das Handy um Erlaubnis fragt, sieh, was kommt: höchstens {0} Erinnerungen pro Tag, und in deinen Schlafstunden ({1}) kommt kein Ton aus dem Garten; Erinnerungen dieser Stunden warten, bis du wach bist. Der Fokus-Alarm, den du selbst startest, ist getrennt und immer pünktlich.',
    AppLanguage.fr:
        'Avant que le téléphone demande votre autorisation, voyez ce qui viendra : au maximum {0} rappels par jour, et pendant vos heures de sommeil ({1}) aucun son du jardin ; les rappels de ces heures attendent votre réveil. L\'alarme de concentration que vous lancez est séparée et toujours à l\'heure.',
  },
  'smTurnOn': {
    AppLanguage.fa: 'فعال کن',
    AppLanguage.en: 'Turn on',
    AppLanguage.ar: 'تفعيل',
    AppLanguage.es: 'Activar',
    AppLanguage.de: 'Einschalten',
    AppLanguage.fr: 'Activer',
  },
  'smIfYouSayNotNowWeWill': {
    AppLanguage.fa:
        'اگه فعلاً نه گفتی، دیگه خودمون سراغت نمیایم؛ هر وقت خواستی از تنظیمات ← قابلیت اطمینان یادآورها فعالش کن.',
    AppLanguage.en:
        'If you say not now, we will not come after you ourselves; turn it on anytime from Settings → Reminder reliability.',
    AppLanguage.ar:
        'إن قلت ليس الآن، لن نلاحقك بأنفسنا؛ فعّله متى تشاء من الإعدادات ← موثوقية التذكيرات.',
    AppLanguage.es:
        'Si dices ahora no, no te perseguiremos; actívalo cuando quieras desde Ajustes → Fiabilidad de recordatorios.',
    AppLanguage.de:
        'Sagst du jetzt nein, kommen wir nicht von selbst hinterher; schalte es jederzeit unter Einstellungen → Erinnerungs-Zuverlässigkeit ein.',
    AppLanguage.fr:
        'Si vous dites pas maintenant, nous ne reviendrons pas de nous-mêmes ; activez-le quand vous voulez via Réglages → Fiabilité des rappels.',
  },
  'smReminderPreview': {
    AppLanguage.fa: 'پیش‌نمایش یادآوری: {0}، {1}',
    AppLanguage.en: 'Reminder preview: {0}, {1}',
    AppLanguage.ar: 'معاينة التذكير: {0}، {1}',
    AppLanguage.es: 'Vista previa del recordatorio: {0}, {1}',
    AppLanguage.de: 'Erinnerungs-Vorschau: {0}, {1}',
    AppLanguage.fr: 'Aperçu du rappel : {0}, {1}',
  },
  'smTo': {
    AppLanguage.fa: '{0} تا {1}',
    AppLanguage.en: '{0} to {1}',
    AppLanguage.ar: '{0} إلى {1}',
    AppLanguage.es: '{0} a {1}',
    AppLanguage.de: '{0} bis {1}',
    AppLanguage.fr: '{0} à {1}',
  },
  'smYourGardenIsCallingYou': {
    AppLanguage.fa: 'باغت صدات می‌کنه',
    AppLanguage.en: 'Your garden is calling you',
    AppLanguage.ar: 'حديقتك تناديك',
    AppLanguage.es: 'Tu jardín te llama',
    AppLanguage.de: 'Dein Garten ruft dich',
    AppLanguage.fr: 'Votre jardin vous appelle',
  },
  'smIsWaitingForYouOnTodayS': {
    AppLanguage.fa: '«{0}» روی مسیر امروزت منتظرته؛ هر وقت آماده بودی.',
    AppLanguage.en:
        '“{0}” is waiting for you on today\'s path; whenever you are ready.',
    AppLanguage.ar: '«{0}» بانتظارك على مسار اليوم؛ متى كنت جاهزًا.',
    AppLanguage.es: '«{0}» te espera en el camino de hoy; cuando estés listo.',
    AppLanguage.de:
        '„{0}“ wartet auf deinem heutigen Weg; wann immer du bereit bist.',
    AppLanguage.fr:
        '« {0} » vous attend sur le chemin du jour ; quand vous serez prêt.',
  },
  'smYourTodaySPathIsReadyStart': {
    AppLanguage.fa: 'مسیر امروزت آماده‌ست؛ با یک قدم کوچیک شروع کن.',
    AppLanguage.en: 'Your today\'s path is ready; start with one small step.',
    AppLanguage.ar: 'مسار يومك جاهز؛ ابدأ بخطوة صغيرة.',
    AppLanguage.es: 'Tu camino de hoy está listo; empieza con un paso pequeño.',
    AppLanguage.de:
        'Dein heutiger Weg ist bereit; beginne mit einem kleinen Schritt.',
    AppLanguage.fr:
        'Votre chemin du jour est prêt ; commencez par un petit pas.',
  },
  'smAGlassOfWaterForYourGarden': {
    AppLanguage.fa: 'یک لیوان آب برای باغت؟',
    AppLanguage.en: 'A glass of water for your garden?',
    AppLanguage.ar: 'كوب ماء لحديقتك؟',
    AppLanguage.es: '¿Un vaso de agua para tu jardín?',
    AppLanguage.de: 'Ein Glas Wasser für deinen Garten?',
    AppLanguage.fr: 'Un verre d\'eau pour votre jardin ?',
  },
  'smPlantIsThirstyAndWaitingForYou': {
    AppLanguage.fa: 'گیاه «{0}» تشنه‌ست و منتظرته؛ عجله‌ای نیست.',
    AppLanguage.en: 'Plant “{0}” is thirsty and waiting for you; no rush.',
    AppLanguage.ar: 'نبتة «{0}» عطشى وبانتظارك؛ لا عجلة.',
    AppLanguage.es: 'La planta «{0}» tiene sed y te espera; sin prisa.',
    AppLanguage.de:
        'Pflanze „{0}“ ist durstig und wartet auf dich; keine Eile.',
    AppLanguage.fr: 'La plante « {0} » a soif et vous attend ; pas de hâte.',
  },
  'smTheRiverReachedRest': {
    AppLanguage.fa: 'رود به استراحت رسید',
    AppLanguage.en: 'The river reached rest',
    AppLanguage.ar: 'وصل النهر إلى الراحة',
    AppLanguage.es: 'El río llegó al descanso',
    AppLanguage.de: 'Der Fluss erreichte die Ruhe',
    AppLanguage.fr: 'La rivière est arrivée au repos',
  },
  'smYourFocusIsDoneADeepBreath': {
    AppLanguage.fa: 'تمرکزت تموم شد؛ یه نفس عمیق، بعد استراحت کن.',
    AppLanguage.en: 'Your focus is done; a deep breath, then rest.',
    AppLanguage.ar: 'انتهى تركيزك؛ نفس عميق، ثم استرح.',
    AppLanguage.es: 'Tu concentración terminó; respira hondo y descansa.',
    AppLanguage.de: 'Dein Fokus ist fertig; tief durchatmen, dann ruhen.',
    AppLanguage.fr:
        'Votre concentration est terminée ; respirez profondément, puis reposez-vous.',
  },
  'smRestIsOver': {
    AppLanguage.fa: 'استراحت تموم شد',
    AppLanguage.en: 'Rest is over',
    AppLanguage.ar: 'انتهت الراحة',
    AppLanguage.es: 'El descanso terminó',
    AppLanguage.de: 'Pause vorbei',
    AppLanguage.fr: 'Le repos est terminé',
  },
  'smYourGardenIsReadyComeBackTo': {
    AppLanguage.fa: 'باغت آماده‌ست؛ هر وقت خواستی برگرد سر کارت.',
    AppLanguage.en:
        'Your garden is ready; come back to your task whenever you like.',
    AppLanguage.ar: 'حديقتك جاهزة؛ عد إلى مهمتك متى تشاء.',
    AppLanguage.es: 'Tu jardín está listo; vuelve a tu tarea cuando quieras.',
    AppLanguage.de:
        'Dein Garten ist bereit; komm zu deiner Aufgabe zurück, wann du willst.',
    AppLanguage.fr:
        'Votre jardin est prêt ; revenez à votre tâche quand vous voulez.',
  },
  'smYourGardenIsWaitingForYou': {
    AppLanguage.fa: 'باغت منتظرته',
    AppLanguage.en: 'Your garden is waiting for you',
    AppLanguage.ar: 'حديقتك بانتظارك',
    AppLanguage.es: 'Tu jardín te espera',
    AppLanguage.de: 'Dein Garten wartet auf dich',
    AppLanguage.fr: 'Votre jardin vous attend',
  },
  'smMinutesPassedContinueWheneverYouAreReady': {
    AppLanguage.fa: '۵ دقیقه گذشت؛ هر وقت آماده بودی ادامه بده.',
    AppLanguage.en: '5 minutes passed; continue whenever you are ready.',
    AppLanguage.ar: 'مرت ٥ دقائق؛ تابع متى كنت جاهزًا.',
    AppLanguage.es: 'Pasaron 5 minutos; continúa cuando estés listo.',
    AppLanguage.de: '5 Minuten sind vorbei; mache weiter, wann du bereit bist.',
    AppLanguage.fr:
        '5 minutes se sont écoulées ; continuez quand vous serez prêt.',
  },
  'smExactAlarmPermissionIsOffSoYour': {
    AppLanguage.fa:
        'اجازهٔ «زنگ دقیق» خاموش است، پس یادآورهایت فعلاً با زمان‌بندی تقریبی ثبت می‌شوند و ممکن است چند دقیقه دیرتر برسند. برای سرِ وقت رسیدنشان، «زنگ دقیق» را از تنظیمات گوشی روشن کن.',
    AppLanguage.en:
        '“Exact alarm” permission is off, so your reminders are registered with approximate timing for now and may arrive a few minutes late. To make them on time, turn on “Exact alarm” in phone settings.',
    AppLanguage.ar:
        'إذن «المنبه الدقيق» مطفأ، لذا تُسجَّل تذكيراتك بتوقيت تقريبي الآن وقد تصل متأخرة دقائق. لتصل في وقتها، فعّل «المنبه الدقيق» من إعدادات الهاتف.',
    AppLanguage.es:
        'El permiso de «Alarma exacta» está apagado, así que tus recordatorios se registran con hora aproximada y pueden llegar minutos tarde. Para que sean puntuales, activa «Alarma exacta» en ajustes del teléfono.',
    AppLanguage.de:
        'Die Erlaubnis „Exakter Alarm“ ist aus, daher werden deine Erinnerungen vorerst ungefähr registriert und können Minuten zu spät kommen. Damit sie pünktlich sind, schalte „Exakter Alarm“ in den Handy-Einstellungen ein.',
    AppLanguage.fr:
        'L\'autorisation « Alarme exacte » est désactivée, vos rappels sont donc enregistrés à heure approximative et peuvent arriver quelques minutes en retard. Pour la ponctualité, activez « Alarme exacte » dans les réglages du téléphone.',
  },
  'smFullScreenDisplayPermissionIsOffThe': {
    AppLanguage.fa:
        'اجازهٔ نمایش تمام‌صفحه خاموش است؛ زنگ پایان تمرکز روی صفحهٔ قفل‌شده باز نمی‌شود و فقط به‌صورت اعلان بالای صفحه می‌آید. برای باز شدن صفحهٔ زنگ، این اجازه را از تنظیمات گوشی روشن کن.',
    AppLanguage.en:
        'Full-screen display permission is off; the focus-end alarm does not open over the lock screen and only comes as a top notification. To open the alarm page, turn this permission on in phone settings.',
    AppLanguage.ar:
        'إذن العرض بملء الشاشة مطفأ؛ منبه انتهاء التركيز لا يُفتح فوق شاشة القفل ويأتي فقط كإشعار علوي. لفتح صفحة المنبه، فعّل هذا الإذن من إعدادات الهاتف.',
    AppLanguage.es:
        'El permiso de pantalla completa está apagado; la alarma de fin de concentración no se abre sobre el bloqueo y solo llega como notificación superior. Para abrir la página de alarma, activa este permiso en ajustes del teléfono.',
    AppLanguage.de:
        'Vollbild-Erlaubnis ist aus; der Fokus-Endalarm öffnet sich nicht über dem Sperrbildschirm und kommt nur als Benachrichtigung oben. Um die Alarmseite zu öffnen, schalte diese Erlaubnis in den Handy-Einstellungen ein.',
    AppLanguage.fr:
        'L\'autorisation plein écran est désactivée ; l\'alarme de fin de concentration ne s\'ouvre pas sur l\'écran verrouillé et n\'arrive qu\'en notification. Pour ouvrir la page d\'alarme, activez cette autorisation dans les réglages du téléphone.',
  },
  'smXiaomiMiuiHyperos': {
    AppLanguage.fa: 'شیائومی (MIUI / HyperOS)',
    AppLanguage.en: 'Xiaomi (MIUI / HyperOS)',
    AppLanguage.ar: 'شاومي (MIUI / HyperOS)',
    AppLanguage.es: 'Xiaomi (MIUI / HyperOS)',
    AppLanguage.de: 'Xiaomi (MIUI / HyperOS)',
    AppLanguage.fr: 'Xiaomi (MIUI / HyperOS)',
  },
  'smOpenPhoneSettingsAppsManageAppsPersonal': {
    AppLanguage.fa:
        'تنظیمات گوشی ← برنامه‌ها ← مدیریت برنامه‌ها ← «سیستم زندگی شخصی» را باز کن.',
    AppLanguage.en:
        'Open phone Settings → Apps → Manage apps → “Personal Life OS”.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← التطبيقات ← إدارة التطبيقات ← «نظام الحياة الشخصية».',
    AppLanguage.es:
        'Abre Ajustes del teléfono → Apps → Gestionar apps → «Personal Life OS».',
    AppLanguage.de:
        'Öffne Handy-Einstellungen → Apps → Apps verwalten → „Personal Life OS“.',
    AppLanguage.fr:
        'Ouvrez Réglages du téléphone → Apps → Gérer les apps → « Personal Life OS ».',
  },
  'smSetBatterySaverToNoRestrictions': {
    AppLanguage.fa:
        '«صرفه‌جویی باتری» (Battery saver) را روی «بدون محدودیت» (No restrictions) بگذار.',
    AppLanguage.en: 'Set “Battery saver” to “No restrictions”.',
    AppLanguage.ar:
        'ضع «توفير البطارية» (Battery saver) على «بدون قيود» (No restrictions).',
    AppLanguage.es: 'Pon «Battery saver» en «No restrictions».',
    AppLanguage.de: 'Stelle „Battery saver“ auf „No restrictions“.',
    AppLanguage.fr: 'Réglez « Battery saver » sur « No restrictions ».',
  },
  'smOnTheSamePageTurnOnNotifications': {
    AppLanguage.fa:
        'در همان صفحه، «اعلان‌ها» را روشن کن و اجازهٔ نمایش روی صفحهٔ قفل را بده.',
    AppLanguage.en:
        'On the same page, turn on “Notifications” and allow display on the lock screen.',
    AppLanguage.ar:
        'في الصفحة نفسها، فعّل «الإشعارات» واسمح بالعرض على شاشة القفل.',
    AppLanguage.es:
        'En la misma página, activa «Notificaciones» y permite mostrar en pantalla de bloqueo.',
    AppLanguage.de:
        'Auf derselben Seite schalte „Benachrichtigungen“ ein und erlaube Anzeige auf dem Sperrbildschirm.',
    AppLanguage.fr:
        'Sur la même page, activez « Notifications » et autorisez l\'affichage sur l\'écran verrouillé.',
  },
  'smOpenPhoneSettingsAppsPermissionsAutostart': {
    AppLanguage.fa:
        'تنظیمات گوشی ← برنامه‌ها ← مجوزها ← «شروع خودکار» (Autostart) را باز کن.',
    AppLanguage.en: 'Open phone Settings → Apps → Permissions → “Autostart”.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← التطبيقات ← الأذونات ← «التشغيل التلقائي» (Autostart).',
    AppLanguage.es:
        'Abre Ajustes del teléfono → Apps → Permisos → «Autostart».',
    AppLanguage.de:
        'Öffne Handy-Einstellungen → Apps → Berechtigungen → „Autostart“.',
    AppLanguage.fr:
        'Ouvrez Réglages du téléphone → Apps → Autorisations → « Autostart ».',
  },
  'smTurnOnAutostartForPersonalLifeOs': {
    AppLanguage.fa:
        'شروع خودکار «سیستم زندگی شخصی» را روشن کن تا بعد از ری‌استارت گوشی، یادآورها خودشان برگردند.',
    AppLanguage.en:
        'Turn on autostart for “Personal Life OS” so reminders return by themselves after phone restart.',
    AppLanguage.ar:
        'فعّل التشغيل التلقائي لـ«نظام الحياة الشخصية» لكي تعود التذكيرات بنفسها بعد إعادة تشغيل الهاتف.',
    AppLanguage.es:
        'Activa el inicio automático de «Personal Life OS» para que los recordatorios vuelvan solos tras reiniciar el teléfono.',
    AppLanguage.de:
        'Schalte Autostart für „Personal Life OS“ ein, damit Erinnerungen nach Handy-Neustart von selbst zurückkommen.',
    AppLanguage.fr:
        'Activez le démarrage automatique de « Personal Life OS » pour que les rappels reviennent seuls après redémarrage.',
  },
  'smIfTheOpenAutostartSettingsButtonOn': {
    AppLanguage.fa:
        'اگر دکمهٔ «باز کردن تنظیمات شروع خودکار» در همین صفحه تو را مستقیم برد، همان‌جا روشنش کن.',
    AppLanguage.en:
        'If the “Open autostart settings” button on this page took you straight there, turn it on there.',
    AppLanguage.ar:
        'إذا أخذك زر «فتح إعدادات التشغيل التلقائي» في هذه الصفحة مباشرة، فعّله هناك.',
    AppLanguage.es:
        'Si el botón «Abrir ajustes de inicio automático» de esta página te llevó directo, actívalo allí.',
    AppLanguage.de:
        'Wenn dich die Schaltfläche „Autostart-Einstellungen öffnen“ auf dieser Seite direkt dorthin brachte, schalte es dort ein.',
    AppLanguage.fr:
        'Si le bouton « Ouvrir les réglages de démarrage automatique » de cette page vous y a mené directement, activez-le là.',
  },
  'smSamsungOneUi': {
    AppLanguage.fa: 'سامسونگ (One UI)',
    AppLanguage.en: 'Samsung (One UI)',
    AppLanguage.ar: 'سامسونغ (One UI)',
    AppLanguage.es: 'Samsung (One UI)',
    AppLanguage.de: 'Samsung (One UI)',
    AppLanguage.fr: 'Samsung (One UI)',
  },
  'smOpenPhoneSettingsDeviceCareBatteryBackground': {
    AppLanguage.fa:
        'تنظیمات گوشی ← مراقبت از دستگاه (Device care) ← باتری ← محدودیت‌های استفاده در پس‌زمینه را باز کن.',
    AppLanguage.en:
        'Open phone Settings → Device care → Battery → Background usage limits.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← العناية بالجهاز (Device care) ← البطارية ← حدود الاستخدام في الخلفية.',
    AppLanguage.es:
        'Abre Ajustes del teléfono → Device care → Batería → Límites de uso en segundo plano.',
    AppLanguage.de:
        'Öffne Handy-Einstellungen → Device care → Akku → Hintergrund-Nutzungsgrenzen.',
    AppLanguage.fr:
        'Ouvrez Réglages du téléphone → Device care → Batterie → Limites d\'utilisation en arrière-plan.',
  },
  'smMakeSurePersonalLifeOsIsNot': {
    AppLanguage.fa:
        'مطمئن شو «سیستم زندگی شخصی» در فهرست «برنامه‌های خوابیده/خواب عمیق» نیست؛ اگر هست، حذفش کن.',
    AppLanguage.en:
        'Make sure “Personal Life OS” is not in the sleeping/deep sleeping apps list; if it is, remove it.',
    AppLanguage.ar:
        'تأكد أن «نظام الحياة الشخصية» ليس في قائمة التطبيقات النائمة/النوم العميق؛ إن كان، أزله.',
    AppLanguage.es:
        'Asegúrate de que «Personal Life OS» no esté en la lista de apps dormidas/sueño profundo; si está, quítalo.',
    AppLanguage.de:
        'Stelle sicher, dass „Personal Life OS“ nicht in der Liste schlafender/tief schlafender Apps ist; falls doch, entferne es.',
    AppLanguage.fr:
        'Assurez-vous que « Personal Life OS » n\'est pas dans la liste des apps en veille/veille profonde ; si oui, retirez-le.',
  },
  'smSetSettingsAppsPersonalLifeOsBattery': {
    AppLanguage.fa:
        'تنظیمات ← برنامه‌ها ← «سیستم زندگی شخصی» ← باتری را روی «بدون محدودیت» (Unrestricted) بگذار.',
    AppLanguage.en:
        'Set Settings → Apps → “Personal Life OS” → Battery to “Unrestricted”.',
    AppLanguage.ar:
        'ضع الإعدادات ← التطبيقات ← «نظام الحياة الشخصية» ← البطارية على «بدون قيود» (Unrestricted).',
    AppLanguage.es:
        'Pon Ajustes → Apps → «Personal Life OS» → Batería en «Unrestricted».',
    AppLanguage.de:
        'Stelle Einstellungen → Apps → „Personal Life OS“ → Akku auf „Unrestricted“.',
    AppLanguage.fr:
        'Réglez Réglages → Apps → « Personal Life OS » → Batterie sur « Unrestricted ».',
  },
  'smSamsungHasNoSeparateAutostartOptionUnrestricted': {
    AppLanguage.fa:
        'سامسونگ گزینهٔ جداگانهٔ «شروع خودکار» ندارد؛ همان «بدون محدودیت» بودن باتری مهم‌ترین قدم است.',
    AppLanguage.en:
        'Samsung has no separate “Autostart” option; unrestricted battery is the most important step.',
    AppLanguage.ar:
        'سامسونغ ليس لديه خيار «تشغيل تلقائي» منفصل؛ البطارية بدون قيود هي الخطوة الأهم.',
    AppLanguage.es:
        'Samsung no tiene opción separada de «Autostart»; la batería sin restricciones es el paso más importante.',
    AppLanguage.de:
        'Samsung hat keine separate „Autostart“-Option; uneingeschränkter Akku ist der wichtigste Schritt.',
    AppLanguage.fr:
        'Samsung n\'a pas d\'option « Autostart » séparée ; la batterie sans restriction est l\'étape la plus importante.',
  },
  'smIfAReminderArrivesLateTurnOff': {
    AppLanguage.fa:
        'اگر یادآوری دیر رسید، در مراقبت از دستگاه گزینهٔ «بهینه‌سازی خودکار» را برای این برنامه خاموش کن.',
    AppLanguage.en:
        'If a reminder arrives late, turn off “Auto optimization” for this app in Device care.',
    AppLanguage.ar:
        'إذا وصل تذكير متأخرًا، أطفئ «التحسين التلقائي» لهذا التطبيق في العناية بالجهاز.',
    AppLanguage.es:
        'Si un recordatorio llega tarde, apaga la «Optimización automática» para esta app en Device care.',
    AppLanguage.de:
        'Kommt eine Erinnerung zu spät, schalte „Auto-Optimierung“ für diese App in Device care aus.',
    AppLanguage.fr:
        'Si un rappel arrive en retard, désactivez « Optimisation automatique » pour cette app dans Device care.',
  },
  'smHuaweiHonorEmuiMagicos': {
    AppLanguage.fa: 'هواوی / آنر (EMUI / MagicOS)',
    AppLanguage.en: 'Huawei / Honor (EMUI / MagicOS)',
    AppLanguage.ar: 'هواوي / هونر (EMUI / MagicOS)',
    AppLanguage.es: 'Huawei / Honor (EMUI / MagicOS)',
    AppLanguage.de: 'Huawei / Honor (EMUI / MagicOS)',
    AppLanguage.fr: 'Huawei / Honor (EMUI / MagicOS)',
  },
  'smOpenPhoneSettingsBatteryAppLaunch': {
    AppLanguage.fa:
        'تنظیمات گوشی ← باتری ← راه‌اندازی برنامه (App launch) را باز کن.',
    AppLanguage.en: 'Open phone Settings → Battery → App launch.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← البطارية ← تشغيل التطبيقات (App launch).',
    AppLanguage.es: 'Abre Ajustes del teléfono → Batería → App launch.',
    AppLanguage.de: 'Öffne Handy-Einstellungen → Akku → App launch.',
    AppLanguage.fr: 'Ouvrez Réglages du téléphone → Batterie → App launch.',
  },
  'smFindPersonalLifeOsAndTurnOff': {
    AppLanguage.fa:
        '«سیستم زندگی شخصی» را پیدا کن و مدیریت خودکارش را خاموش کن.',
    AppLanguage.en:
        'Find “Personal Life OS” and turn off its automatic management.',
    AppLanguage.ar: 'اعثر على «نظام الحياة الشخصية» وأطفئ إدارته التلقائية.',
    AppLanguage.es:
        'Encuentra «Personal Life OS» y apaga su gestión automática.',
    AppLanguage.de:
        'Finde „Personal Life OS“ und schalte seine automatische Verwaltung aus.',
    AppLanguage.fr:
        'Trouvez « Personal Life OS » et désactivez sa gestion automatique.',
  },
  'smInTheWindowThatOpensTurnOn': {
    AppLanguage.fa:
        'در پنجره‌ای که باز می‌شود هر سه گزینهٔ «شروع خودکار»، «شروع ثانویه» و «اجرا در پس‌زمینه» را روشن کن.',
    AppLanguage.en:
        'In the window that opens, turn on all three: “Autostart”, “Secondary start” and “Run in background”.',
    AppLanguage.ar:
        'في النافذة التي تفتح فعّل الثلاثة: «التشغيل التلقائي» و«التشغيل الثانوي» و«التشغيل في الخلفية».',
    AppLanguage.es:
        'En la ventana que se abre, activa los tres: «Autostart», «Secondary start» y «Run in background».',
    AppLanguage.de:
        'Im sich öffnenden Fenster schalte alle drei ein: „Autostart“, „Secondary start“ und „Run in background“.',
    AppLanguage.fr:
        'Dans la fenêtre qui s\'ouvre, activez les trois : « Autostart », « Secondary start » et « Run in background ».',
  },
  'smTheSameAppLaunchPageIsHuawei': {
    AppLanguage.fa:
        'همان صفحهٔ «راه‌اندازی برنامه» جای شروع خودکار هواوی است؛ هر سه گزینه باید روشن باشند.',
    AppLanguage.en:
        'The same “App launch” page is Huawei\'s autostart place; all three options must be on.',
    AppLanguage.ar:
        'صفحة «تشغيل التطبيقات» نفسها هي مكان التشغيل التلقائي في هواوي؛ يجب تفعيل الخيارات الثلاثة.',
    AppLanguage.es:
        'La misma página «App launch» es el lugar de autostart de Huawei; las tres opciones deben estar activadas.',
    AppLanguage.de:
        'Dieselbe „App launch“-Seite ist Huaweis Autostart-Ort; alle drei Optionen müssen an sein.',
    AppLanguage.fr:
        'La même page « App launch » est l\'endroit du démarrage automatique Huawei ; les trois options doivent être activées.',
  },
  'smIfTheOpenAutostartSettingsButtonOn2': {
    AppLanguage.fa:
        'اگر دکمهٔ «باز کردن تنظیمات شروع خودکار» در همین صفحه تو را مستقیم برد، همان‌جا انجامش بده.',
    AppLanguage.en:
        'If the “Open autostart settings” button on this page took you straight there, do it there.',
    AppLanguage.ar:
        'إذا أخذك زر «فتح إعدادات التشغيل التلقائي» في هذه الصفحة مباشرة، افعله هناك.',
    AppLanguage.es:
        'Si el botón «Abrir ajustes de inicio automático» de esta página te llevó directo, hazlo allí.',
    AppLanguage.de:
        'Wenn dich die Schaltfläche „Autostart-Einstellungen öffnen“ auf dieser Seite direkt dorthin brachte, mache es dort.',
    AppLanguage.fr:
        'Si le bouton « Ouvrir les réglages de démarrage automatique » de cette page vous y a mené directement, faites-le là.',
  },
  'smOppoRealmeOneplusColoros': {
    AppLanguage.fa: 'اوپو / ریلمی / وان‌پلاس (ColorOS)',
    AppLanguage.en: 'Oppo / Realme / OnePlus (ColorOS)',
    AppLanguage.ar: 'أوبو / ريلمي / وان بلس (ColorOS)',
    AppLanguage.es: 'Oppo / Realme / OnePlus (ColorOS)',
    AppLanguage.de: 'Oppo / Realme / OnePlus (ColorOS)',
    AppLanguage.fr: 'Oppo / Realme / OnePlus (ColorOS)',
  },
  'smOpenPhoneSettingsBatteryBatteryOptimizationAnd': {
    AppLanguage.fa:
        'تنظیمات گوشی ← باتری ← بهینه‌سازی مصرف باتری را باز کن و «سیستم زندگی شخصی» را روی «بهینه‌سازی نشود» بگذار.',
    AppLanguage.en:
        'Open phone Settings → Battery → Battery optimization and set “Personal Life OS” to “Do not optimize”.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← البطارية ← تحسين البطارية وضع «نظام الحياة الشخصية» على «لا تحسّن».',
    AppLanguage.es:
        'Abre Ajustes del teléfono → Batería → Optimización de batería y pon «Personal Life OS» en «No optimizar».',
    AppLanguage.de:
        'Öffne Handy-Einstellungen → Akku → Akku-Optimierung und stelle „Personal Life OS“ auf „Nicht optimieren“.',
    AppLanguage.fr:
        'Ouvrez Réglages du téléphone → Batterie → Optimisation de la batterie et réglez « Personal Life OS » sur « Ne pas optimiser ».',
  },
  'smSetSettingsAppsPersonalLifeOsBattery2': {
    AppLanguage.fa:
        'تنظیمات ← برنامه‌ها ← «سیستم زندگی شخصی» ← مصرف باتری را روی «اجازهٔ فعالیت در پس‌زمینه» بگذار.',
    AppLanguage.en:
        'Set Settings → Apps → “Personal Life OS” → Battery usage to “Allow background activity”.',
    AppLanguage.ar:
        'ضع الإعدادات ← التطبيقات ← «نظام الحياة الشخصية» ← استخدام البطارية على «السماح بنشاط الخلفية».',
    AppLanguage.es:
        'Pon Ajustes → Apps → «Personal Life OS» → Uso de batería en «Permitir actividad en segundo plano».',
    AppLanguage.de:
        'Stelle Einstellungen → Apps → „Personal Life OS“ → Akkuverbrauch auf „Hintergrundaktivität erlauben“.',
    AppLanguage.fr:
        'Réglez Réglages → Apps → « Personal Life OS » → Utilisation de la batterie sur « Autoriser l\'activité en arrière-plan ».',
  },
  'smOnTheSameAppPageTurnOn': {
    AppLanguage.fa:
        'در همان صفحهٔ برنامه، «اعلان‌ها» و نمایش روی صفحهٔ قفل را روشن کن.',
    AppLanguage.en:
        'On the same app page, turn on “Notifications” and lock-screen display.',
    AppLanguage.ar:
        'في صفحة التطبيق نفسها، فعّل «الإشعارات» والعرض على شاشة القفل.',
    AppLanguage.es:
        'En la misma página de la app, activa «Notificaciones» y mostrar en pantalla de bloqueo.',
    AppLanguage.de:
        'Auf derselben App-Seite schalte „Benachrichtigungen“ und Sperrbildschirm-Anzeige ein.',
    AppLanguage.fr:
        'Sur la même page de l\'app, activez « Notifications » et l\'affichage sur écran verrouillé.',
  },
  'smOpenPhoneSettingsAppsAutoStartManagement': {
    AppLanguage.fa:
        'تنظیمات گوشی ← برنامه‌ها ← مدیریت شروع خودکار (Auto-start) را باز کن.',
    AppLanguage.en: 'Open phone Settings → Apps → Auto-start management.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← التطبيقات ← إدارة التشغيل التلقائي (Auto-start).',
    AppLanguage.es: 'Abre Ajustes del teléfono → Apps → Gestión de Auto-start.',
    AppLanguage.de: 'Öffne Handy-Einstellungen → Apps → Auto-start-Verwaltung.',
    AppLanguage.fr: 'Ouvrez Réglages du téléphone → Apps → Gestion Auto-start.',
  },
  'smVivoIqooFuntouchOriginos': {
    AppLanguage.fa: 'ویوو / آیکو (Funtouch / OriginOS)',
    AppLanguage.en: 'Vivo / iQOO (Funtouch / OriginOS)',
    AppLanguage.ar: 'فيفو / آيكو (Funtouch / OriginOS)',
    AppLanguage.es: 'Vivo / iQOO (Funtouch / OriginOS)',
    AppLanguage.de: 'Vivo / iQOO (Funtouch / OriginOS)',
    AppLanguage.fr: 'Vivo / iQOO (Funtouch / OriginOS)',
  },
  'smOpenPhoneSettingsBatteryHighBackgroundPower': {
    AppLanguage.fa:
        'تنظیمات گوشی ← باتری ← مصرف بالای پس‌زمینه (High background power consumption) را باز کن.',
    AppLanguage.en:
        'Open phone Settings → Battery → High background power consumption.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← البطارية ← استهلاك الخلفية العالي (High background power consumption).',
    AppLanguage.es:
        'Abre Ajustes del teléfono → Batería → High background power consumption.',
    AppLanguage.de:
        'Öffne Handy-Einstellungen → Akku → High background power consumption.',
    AppLanguage.fr:
        'Ouvrez Réglages du téléphone → Batterie → High background power consumption.',
  },
  'smPutPersonalLifeOsInTheAllowed': {
    AppLanguage.fa:
        '«سیستم زندگی شخصی» را در فهرست برنامه‌های مجاز بگذار تا در پس‌زمینه متوقف نشود.',
    AppLanguage.en:
        'Put “Personal Life OS” in the allowed apps list so it is not stopped in the background.',
    AppLanguage.ar:
        'ضع «نظام الحياة الشخصية» في قائمة التطبيقات المسموحة لكي لا يتوقف في الخلفية.',
    AppLanguage.es:
        'Pon «Personal Life OS» en la lista de apps permitidas para que no se detenga en segundo plano.',
    AppLanguage.de:
        'Setze „Personal Life OS“ auf die Liste erlaubter Apps, damit es im Hintergrund nicht gestoppt wird.',
    AppLanguage.fr:
        'Mettez « Personal Life OS » dans la liste des apps autorisées pour qu\'elle ne soit pas arrêtée en arrière-plan.',
  },
  'smTurnOnSettingsAppsPersonalLifeOs': {
    AppLanguage.fa:
        'تنظیمات ← برنامه‌ها ← «سیستم زندگی شخصی» ← اعلان‌ها را روشن کن.',
    AppLanguage.en:
        'Turn on Settings → Apps → “Personal Life OS” → Notifications.',
    AppLanguage.ar:
        'فعّل الإعدادات ← التطبيقات ← «نظام الحياة الشخصية» ← الإشعارات.',
    AppLanguage.es:
        'Activa Ajustes → Apps → «Personal Life OS» → Notificaciones.',
    AppLanguage.de:
        'Schalte Einstellungen → Apps → „Personal Life OS“ → Benachrichtigungen ein.',
    AppLanguage.fr:
        'Activez Réglages → Apps → « Personal Life OS » → Notifications.',
  },
  'smOpenPhoneSettingsAppsAndPermissionsPermission': {
    AppLanguage.fa:
        'تنظیمات گوشی ← برنامه‌ها و مجوزها ← مدیریت مجوزها ← «شروع خودکار» را باز کن.',
    AppLanguage.en:
        'Open phone Settings → Apps and permissions → Permission management → “Autostart”.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← التطبيقات والأذونات ← إدارة الأذونات ← «التشغيل التلقائي».',
    AppLanguage.es:
        'Abre Ajustes del teléfono → Apps y permisos → Gestión de permisos → «Autostart».',
    AppLanguage.de:
        'Öffne Handy-Einstellungen → Apps und Berechtigungen → Berechtigungsverwaltung → „Autostart“.',
    AppLanguage.fr:
        'Ouvrez Réglages du téléphone → Apps et autorisations → Gestion des autorisations → « Autostart ».',
  },
  'smYourPhone': {
    AppLanguage.fa: 'گوشی تو',
    AppLanguage.en: 'Your phone',
    AppLanguage.ar: 'هاتفك',
    AppLanguage.es: 'Tu teléfono',
    AppLanguage.de: 'Dein Handy',
    AppLanguage.fr: 'Votre téléphone',
  },
  'smOpenPhoneSettingsAppsPersonalLifeOs': {
    AppLanguage.fa:
        'تنظیمات گوشی ← برنامه‌ها ← «سیستم زندگی شخصی» ← باتری را باز کن.',
    AppLanguage.en:
        'Open phone Settings → Apps → “Personal Life OS” → Battery.',
    AppLanguage.ar:
        'افتح إعدادات الهاتف ← التطبيقات ← «نظام الحياة الشخصية» ← البطارية.',
    AppLanguage.es:
        'Abre Ajustes del teléfono → Apps → «Personal Life OS» → Batería.',
    AppLanguage.de:
        'Öffne Handy-Einstellungen → Apps → „Personal Life OS“ → Akku.',
    AppLanguage.fr:
        'Ouvrez Réglages du téléphone → Apps → « Personal Life OS » → Batterie.',
  },
  'smSetBatteryOptimizationForThisAppTo': {
    AppLanguage.fa:
        'بهینه‌سازی باتری را برای این برنامه روی «بدون محدودیت» یا «بهینه‌سازی نشود» بگذار.',
    AppLanguage.en:
        'Set battery optimization for this app to “Unrestricted” or “Do not optimize”.',
    AppLanguage.ar:
        'ضع تحسين البطارية لهذا التطبيق على «بدون قيود» أو «لا تحسّن».',
    AppLanguage.es:
        'Pon la optimización de batería de esta app en «Sin restricciones» o «No optimizar».',
    AppLanguage.de:
        'Stelle die Akku-Optimierung für diese App auf „Uneingeschränkt“ oder „Nicht optimieren“.',
    AppLanguage.fr:
        'Réglez l\'optimisation de batterie pour cette app sur « Sans restriction » ou « Ne pas optimiser ».',
  },
  'smIfYourPhoneHasAnAutostartSection': {
    AppLanguage.fa:
        'اگر گوشی‌ات بخش «شروع خودکار» دارد، آن را هم برای این برنامه روشن کن.',
    AppLanguage.en:
        'If your phone has an “Autostart” section, turn it on for this app too.',
    AppLanguage.ar:
        'إذا كان في هاتفك قسم «تشغيل تلقائي»، فعّله لهذا التطبيق أيضًا.',
    AppLanguage.es:
        'Si tu teléfono tiene sección «Autostart», actívala también para esta app.',
    AppLanguage.de:
        'Hat dein Handy einen „Autostart“-Bereich, schalte ihn auch für diese App ein.',
    AppLanguage.fr:
        'Si votre téléphone a une section « Autostart », activez-la aussi pour cette app.',
  },
  'smSomePhonesBlockAppsFromAutostartingAfter': {
    AppLanguage.fa:
        'بعضی گوشی‌ها شروع خودکار برنامه‌ها بعد از ری‌استارت را می‌بندند؛ اگر چنین گزینه‌ای در تنظیمات گوشی‌ات هست، برای این برنامه روشنش کن.',
    AppLanguage.en:
        'Some phones block apps from autostarting after restart; if such an option exists in your phone settings, turn it on for this app.',
    AppLanguage.ar:
        'بعض الهواتف تمنع تشغيل التطبيقات تلقائيًا بعد إعادة التشغيل؛ إن وُجد خيار كهذا في إعدادات هاتفك، فعّله لهذا التطبيق.',
    AppLanguage.es:
        'Algunos teléfonos bloquean el inicio automático tras reiniciar; si esa opción existe en tus ajustes, actívala para esta app.',
    AppLanguage.de:
        'Manche Handys blockieren App-Autostart nach Neustart; gibt es diese Option in deinen Handy-Einstellungen, schalte sie für diese App ein.',
    AppLanguage.fr:
        'Certains téléphones bloquent le démarrage automatique après redémarrage ; si cette option existe dans vos réglages, activez-la pour cette app.',
  },
  'smTheButtonsOnThisPageTakeYou': {
    AppLanguage.fa:
        'دکمه‌های همین صفحه تو را به نزدیک‌ترین تنظیمات گوشی می‌برند.',
    AppLanguage.en:
        'The buttons on this page take you to the nearest phone settings.',
    AppLanguage.ar: 'أزرار هذه الصفحة تأخذك إلى أقرب إعدادات هاتف.',
    AppLanguage.es:
        'Los botones de esta página te llevan a los ajustes del teléfono más cercanos.',
    AppLanguage.de:
        'Die Schaltflächen auf dieser Seite bringen dich zu den nächstgelegenen Handy-Einstellungen.',
    AppLanguage.fr:
        'Les boutons de cette page vous mènent aux réglages du téléphone les plus proches.',
  },
  'smHubProfileSubtitle': {
    AppLanguage.fa: 'عکس، نام، بیو و تاریخ تولد',
    AppLanguage.en: 'Photo, name, bio and birth date',
    AppLanguage.ar: 'الصورة والاسم والنبذة وتاريخ الميلاد',
    AppLanguage.es: 'Foto, nombre, biografía y fecha de nacimiento',
    AppLanguage.de: 'Foto, Name, Bio und Geburtsdatum',
    AppLanguage.fr: 'Photo, nom, bio et date de naissance',
  },
  'smHubNoDataYet': {
    AppLanguage.fa: 'هنوز داده‌ای ثبت نشده است.',
    AppLanguage.en: 'No data recorded yet.',
    AppLanguage.ar: 'لا بيانات مسجلة بعد.',
    AppLanguage.es: 'Aún no hay datos registrados.',
    AppLanguage.de: 'Noch keine Daten eingetragen.',
    AppLanguage.fr: 'Aucune donnée enregistrée pour l\'instant.',
  },
  'smHubLearningDue': {
    AppLanguage.fa: 'مرور سررسیده',
    AppLanguage.en: 'Reviews due',
    AppLanguage.ar: 'مراجعات مستحقة',
    AppLanguage.es: 'Repasos vencidos',
    AppLanguage.de: 'Fällige Wiederholungen',
    AppLanguage.fr: 'Révisions dues',
  },
  'smHubCoachSuggestions': {
    AppLanguage.fa: 'پیشنهاد تازهٔ مربی',
    AppLanguage.en: 'New coach suggestions',
    AppLanguage.ar: 'اقتراحات مدرب جديدة',
    AppLanguage.es: 'Nuevas sugerencias del entrenador',
    AppLanguage.de: 'Neue Coach-Vorschläge',
    AppLanguage.fr: 'Nouvelles suggestions du coach',
  },
  'smHubSettingsSubtitle': {
    AppLanguage.fa: 'ظاهر، یادآورها و حریم خصوصی',
    AppLanguage.en: 'Appearance, reminders and privacy',
    AppLanguage.ar: 'المظهر والتذكيرات والخصوصية',
    AppLanguage.es: 'Apariencia, recordatorios y privacidad',
    AppLanguage.de: 'Aussehen, Erinnerungen und Datenschutz',
    AppLanguage.fr: 'Apparence, rappels et confidentialité',
  },
  'smSavedMessage': {
    AppLanguage.fa: 'ذخیره شد.',
    AppLanguage.en: 'Saved.',
    AppLanguage.ar: 'حُفظ.',
    AppLanguage.es: 'Guardado.',
    AppLanguage.de: 'Gespeichert.',
    AppLanguage.fr: 'Enregistré.',
  },
  'smDisplayName': {
    AppLanguage.fa: 'نام نمایشی',
    AppLanguage.en: 'Display name',
    AppLanguage.ar: 'الاسم المعروض',
    AppLanguage.es: 'Nombre visible',
    AppLanguage.de: 'Anzeigename',
    AppLanguage.fr: 'Nom affiché',
  },
  'smDisplayNameHint': {
    AppLanguage.fa: 'مثلاً محمدرضا',
    AppLanguage.en: 'e.g. Mohammadreza',
    AppLanguage.ar: 'مثلًا: محمد رضا',
    AppLanguage.es: 'ej.: Mohammadreza',
    AppLanguage.de: 'z. B. Mohammadreza',
    AppLanguage.fr: 'ex. : Mohammadreza',
  },
  'smThemeLight': {
    AppLanguage.fa: 'روشن',
    AppLanguage.en: 'Light',
    AppLanguage.ar: 'فاتح',
    AppLanguage.es: 'Claro',
    AppLanguage.de: 'Hell',
    AppLanguage.fr: 'Clair',
  },
  'smThemeDark': {
    AppLanguage.fa: 'تیره',
    AppLanguage.en: 'Dark',
    AppLanguage.ar: 'داكن',
    AppLanguage.es: 'Oscuro',
    AppLanguage.de: 'Dunkel',
    AppLanguage.fr: 'Sombre',
  },
  'smThemeSystem': {
    AppLanguage.fa: 'سیستم',
    AppLanguage.en: 'System',
    AppLanguage.ar: 'النظام',
    AppLanguage.es: 'Sistema',
    AppLanguage.de: 'System',
    AppLanguage.fr: 'Système',
  },
  'smHubPlanSubtitle': {
    AppLanguage.fa: 'مسیر سنگفرش روزت؛ کارها، تقویم، هدف‌ها و تمرکز.',
    AppLanguage.en: 'Your day\'s stone path; tasks, calendar, goals and focus.',
    AppLanguage.ar: 'طريق يومك الحجري؛ المهام والتقويم والأهداف والتركيز.',
    AppLanguage.es:
        'El camino de piedra de tu día; tareas, calendario, metas y concentración.',
    AppLanguage.de:
        'Der Steinweg deines Tages; Aufgaben, Kalender, Ziele und Fokus.',
    AppLanguage.fr:
        'Le chemin de pierre de votre journée ; tâches, calendrier, objectifs et concentration.',
  },
  'smHubOpenTasks': {
    AppLanguage.fa: 'کار باز',
    AppLanguage.en: 'open tasks',
    AppLanguage.ar: 'مهام مفتوحة',
    AppLanguage.es: 'tareas abiertas',
    AppLanguage.de: 'offene Aufgaben',
    AppLanguage.fr: 'tâches ouvertes',
  },
  'smNavCalendar': {
    AppLanguage.fa: 'تقویم',
    AppLanguage.en: 'Calendar',
    AppLanguage.ar: 'التقويم',
    AppLanguage.es: 'Calendario',
    AppLanguage.de: 'Kalender',
    AppLanguage.fr: 'Calendrier',
  },
  'smHubDueThisWeek': {
    AppLanguage.fa: 'سررسید این هفته',
    AppLanguage.en: 'due this week',
    AppLanguage.ar: 'مستحقة هذا الأسبوع',
    AppLanguage.es: 'vencen esta semana',
    AppLanguage.de: 'diese Woche fällig',
    AppLanguage.fr: 'échéances cette semaine',
  },
  'smGoals3': {
    AppLanguage.fa: 'اهداف',
    AppLanguage.en: 'Goals',
    AppLanguage.ar: 'الأهداف',
    AppLanguage.es: 'Metas',
    AppLanguage.de: 'Ziele',
    AppLanguage.fr: 'Objectifs',
  },
  'smHubActiveGoals': {
    AppLanguage.fa: 'هدف فعال',
    AppLanguage.en: 'active goals',
    AppLanguage.ar: 'أهداف نشطة',
    AppLanguage.es: 'metas activas',
    AppLanguage.de: 'aktive Ziele',
    AppLanguage.fr: 'objectifs actifs',
  },
  'smHubFocusTodayMinutes': {
    AppLanguage.fa: 'دقیقه پومودورو امروز',
    AppLanguage.en: 'Pomodoro minutes today',
    AppLanguage.ar: 'دقائق بومودورو اليوم',
    AppLanguage.es: 'minutos de concentración hoy',
    AppLanguage.de: 'Fokus-Minuten heute',
    AppLanguage.fr: 'minutes de Pomodoro aujourd\'hui',
  },
  'smHubQuitTracked': {
    AppLanguage.fa: 'مورد در حال ترک',
    AppLanguage.en: 'items being quit',
    AppLanguage.ar: 'عناصر قيد الإقلاع',
    AppLanguage.es: 'elementos en proceso de dejar',
    AppLanguage.de: 'Dinge im Aufhören',
    AppLanguage.fr: 'éléments en sevrage',
  },
  'smHubFitnessStreak': {
    AppLanguage.fa: 'روز پیاپی ورزش',
    AppLanguage.en: 'workout streak days',
    AppLanguage.ar: 'أيام استمرارية التمرين',
    AppLanguage.es: 'días de racha de ejercicio',
    AppLanguage.de: 'Trainings-Streak-Tage',
    AppLanguage.fr: 'jours de série de sport',
  },
  'smHubNutritionToday': {
    AppLanguage.fa: 'کیلوکالری امروز',
    AppLanguage.en: 'kcal today',
    AppLanguage.ar: 'سعرات اليوم',
    AppLanguage.es: 'kcal hoy',
    AppLanguage.de: 'kcal heute',
    AppLanguage.fr: 'kcal aujourd\'hui',
  },
  'smHubHealthSubtitle': {
    AppLanguage.fa: 'خاک و آب؛ ورزش و تغذیه در یک نگاه.',
    AppLanguage.en: 'Soil and water; fitness and nutrition at a glance.',
    AppLanguage.ar: 'التراب والماء؛ الرياضة والتغذية في لمحة.',
    AppLanguage.es: 'Tierra y agua; ejercicio y nutrición de un vistazo.',
    AppLanguage.de: 'Erde und Wasser; Fitness und Ernährung auf einen Blick.',
    AppLanguage.fr: 'Terre et eau ; sport et nutrition en un coup d\'œil.',
  },
  'smGoalNoTasksToLink': {
    AppLanguage.fa: 'وظیفه بدون هدفی نیست.',
    AppLanguage.en: 'There is no task without a goal.',
    AppLanguage.ar: 'لا مهمة بلا هدف.',
    AppLanguage.es: 'No hay tareas sin meta.',
    AppLanguage.de: 'Es gibt keine Aufgabe ohne Ziel.',
    AppLanguage.fr: 'Aucune tâche sans objectif.',
  },
  'smGoalLinkTask': {
    AppLanguage.fa: 'وصل کردن وظیفه',
    AppLanguage.en: 'Link a task',
    AppLanguage.ar: 'ربط مهمة',
    AppLanguage.es: 'Vincular una tarea',
    AppLanguage.de: 'Aufgabe verknüpfen',
    AppLanguage.fr: 'Lier une tâche',
  },
  'smMilestoneDeletedMessage': {
    AppLanguage.fa: 'نقطهٔ مسیر حذف شد.',
    AppLanguage.en: 'Milestone deleted.',
    AppLanguage.ar: 'حُذفت نقطة المسار.',
    AppLanguage.es: 'Hito borrado.',
    AppLanguage.de: 'Meilenstein gelöscht.',
    AppLanguage.fr: 'Étape supprimée.',
  },
  'smGoalLinkedTasks': {
    AppLanguage.fa: 'وظایف وصل‌شده',
    AppLanguage.en: 'Linked tasks',
    AppLanguage.ar: 'المهام المرتبطة',
    AppLanguage.es: 'Tareas vinculadas',
    AppLanguage.de: 'Verknüpfte Aufgaben',
    AppLanguage.fr: 'Tâches liées',
  },
  'smGoalNoLinkedTasks': {
    AppLanguage.fa: 'هنوز وظیفه‌ای به این هدف وصل نشده است.',
    AppLanguage.en: 'No task is linked to this goal yet.',
    AppLanguage.ar: 'لا مهمة مرتبطة بهذا الهدف بعد.',
    AppLanguage.es: 'Aún no hay tareas vinculadas a esta meta.',
    AppLanguage.de: 'Noch keine Aufgabe mit diesem Ziel verknüpft.',
    AppLanguage.fr: 'Aucune tâche liée à cet objectif pour l\'instant.',
  },
  'smTaskUnlinkedMessage': {
    AppLanguage.fa: 'وظیفه از هدف جدا شد.',
    AppLanguage.en: 'Task unlinked from the goal.',
    AppLanguage.ar: 'فُصلت المهمة عن الهدف.',
    AppLanguage.es: 'Tarea desvinculada de la meta.',
    AppLanguage.de: 'Aufgabe vom Ziel getrennt.',
    AppLanguage.fr: 'Tâche déliée de l\'objectif.',
  },
  'smGoalTargetDate': {
    AppLanguage.fa: 'تاریخ هدف',
    AppLanguage.en: 'Goal date',
    AppLanguage.ar: 'تاريخ الهدف',
    AppLanguage.es: 'Fecha de la meta',
    AppLanguage.de: 'Zieldatum',
    AppLanguage.fr: 'Date de l\'objectif',
  },
  'smGoalCompleteLabel': {
    AppLanguage.fa: 'کامل شد',
    AppLanguage.en: 'Completed',
    AppLanguage.ar: 'اكتمل',
    AppLanguage.es: 'Completado',
    AppLanguage.de: 'Abgeschlossen',
    AppLanguage.fr: 'Terminé',
  },
  'smMilestonesTitle': {
    AppLanguage.fa: 'نقطه‌های مسیر',
    AppLanguage.en: 'Milestones',
    AppLanguage.ar: 'نقاط المسار',
    AppLanguage.es: 'Hitos',
    AppLanguage.de: 'Meilensteine',
    AppLanguage.fr: 'Étapes',
  },
  'smMilestonesSubtitle': {
    AppLanguage.fa: 'نشونه‌هایی که نشون می‌دن چقدر جلو اومدی.',
    AppLanguage.en: 'Markers showing how far you have come.',
    AppLanguage.ar: 'علامات تُظهر كم تقدّمت.',
    AppLanguage.es: 'Marcadores que muestran cuánto avanzaste.',
    AppLanguage.de: 'Markierungen, die zeigen, wie weit du gekommen bist.',
    AppLanguage.fr: 'Repères montrant votre avancée.',
  },
  'smAddMilestone': {
    AppLanguage.fa: 'نقطهٔ مسیر جدید',
    AppLanguage.en: 'New milestone',
    AppLanguage.ar: 'نقطة مسار جديدة',
    AppLanguage.es: 'Nuevo hito',
    AppLanguage.de: 'Neuer Meilenstein',
    AppLanguage.fr: 'Nouvelle étape',
  },
  'smEditMilestone': {
    AppLanguage.fa: 'ویرایش نقطهٔ مسیر',
    AppLanguage.en: 'Edit milestone',
    AppLanguage.ar: 'تعديل نقطة المسار',
    AppLanguage.es: 'Editar hito',
    AppLanguage.de: 'Meilenstein bearbeiten',
    AppLanguage.fr: 'Modifier l\'étape',
  },
  'smGoalDeletedMessage': {
    AppLanguage.fa: 'هدف حذف شد.',
    AppLanguage.en: 'Goal deleted.',
    AppLanguage.ar: 'حُذف الهدف.',
    AppLanguage.es: 'Meta borrada.',
    AppLanguage.de: 'Ziel gelöscht.',
    AppLanguage.fr: 'Objectif supprimé.',
  },
  'smAddGoal': {
    AppLanguage.fa: 'هدف جدید',
    AppLanguage.en: 'New goal',
    AppLanguage.ar: 'هدف جديد',
    AppLanguage.es: 'Nueva meta',
    AppLanguage.de: 'Neues Ziel',
    AppLanguage.fr: 'Nouvel objectif',
  },
  'smEditGoal': {
    AppLanguage.fa: 'ویرایش هدف',
    AppLanguage.en: 'Edit goal',
    AppLanguage.ar: 'تعديل الهدف',
    AppLanguage.es: 'Editar meta',
    AppLanguage.de: 'Ziel bearbeiten',
    AppLanguage.fr: 'Modifier l\'objectif',
  },
  'smGoalTitleLabel': {
    AppLanguage.fa: 'عنوان هدف',
    AppLanguage.en: 'Goal title',
    AppLanguage.ar: 'عنوان الهدف',
    AppLanguage.es: 'Título de la meta',
    AppLanguage.de: 'Ziel-Titel',
    AppLanguage.fr: 'Titre de l\'objectif',
  },
  'smGoalTitleHint': {
    AppLanguage.fa: 'مثلاً یادگیری ژاپنی تا پایان سال',
    AppLanguage.en: 'e.g. learn Japanese by year end',
    AppLanguage.ar: 'مثلًا: تعلم اليابانية حتى نهاية العام',
    AppLanguage.es: 'ej.: aprender japonés para fin de año',
    AppLanguage.de: 'z. B. Japanisch bis Jahresende lernen',
    AppLanguage.fr: 'ex. : apprendre le japonais d\'ici la fin de l\'année',
  },
  'smGoalNoTargetDate': {
    AppLanguage.fa: 'بدون تاریخ',
    AppLanguage.en: 'No date',
    AppLanguage.ar: 'بدون تاريخ',
    AppLanguage.es: 'Sin fecha',
    AppLanguage.de: 'Kein Datum',
    AppLanguage.fr: 'Sans date',
  },
  'smNoGoals': {
    AppLanguage.fa: 'هنوز هدفی ثبت نشده است.',
    AppLanguage.en: 'No goal recorded yet.',
    AppLanguage.ar: 'لا هدف مسجل بعد.',
    AppLanguage.es: 'Aún no hay metas registradas.',
    AppLanguage.de: 'Noch kein Ziel eingetragen.',
    AppLanguage.fr: 'Aucun objectif enregistré pour l\'instant.',
  },
  'smMilestoneTargetInvalid': {
    AppLanguage.fa: 'مقدار هدف باید یه عدد بیشتر از صفر باشه.',
    AppLanguage.en: 'Target value must be a number greater than zero.',
    AppLanguage.ar: 'قيمة الهدف يجب أن تكون رقمًا أكبر من صفر.',
    AppLanguage.es: 'El valor objetivo debe ser un número mayor que cero.',
    AppLanguage.de: 'Der Zielwert muss eine Zahl größer als null sein.',
    AppLanguage.fr: 'La valeur cible doit être un nombre supérieur à zéro.',
  },
  'smMilestoneCurrentInvalid': {
    AppLanguage.fa: 'مقدار انجام‌شده نمی‌تونه منفی باشه.',
    AppLanguage.en: 'Done value cannot be negative.',
    AppLanguage.ar: 'قيمة المنجز لا يمكن أن تكون سالبة.',
    AppLanguage.es: 'El valor hecho no puede ser negativo.',
    AppLanguage.de: 'Der erledigte Wert darf nicht negativ sein.',
    AppLanguage.fr: 'La valeur réalisée ne peut pas être négative.',
  },
  'smMilestoneTitleLabel': {
    AppLanguage.fa: 'عنوان نقطهٔ مسیر',
    AppLanguage.en: 'Milestone title',
    AppLanguage.ar: 'عنوان نقطة المسار',
    AppLanguage.es: 'Título del hito',
    AppLanguage.de: 'Meilenstein-Titel',
    AppLanguage.fr: 'Titre de l\'étape',
  },
  'smMilestoneTitleHint': {
    AppLanguage.fa: 'مثلاً خوندن ۱۰۰ صفحه',
    AppLanguage.en: 'e.g. read 100 pages',
    AppLanguage.ar: 'مثلًا: قراءة ١٠٠ صفحة',
    AppLanguage.es: 'ej.: leer 100 páginas',
    AppLanguage.de: 'z. B. 100 Seiten lesen',
    AppLanguage.fr: 'ex. : lire 100 pages',
  },
  'smMilestoneTargetLabel': {
    AppLanguage.fa: 'مقدار هدف',
    AppLanguage.en: 'Target value',
    AppLanguage.ar: 'قيمة الهدف',
    AppLanguage.es: 'Valor objetivo',
    AppLanguage.de: 'Zielwert',
    AppLanguage.fr: 'Valeur cible',
  },
  'smMilestoneTargetHint': {
    AppLanguage.fa: 'مثلاً ۱۰۰',
    AppLanguage.en: 'e.g. 100',
    AppLanguage.ar: 'مثلًا: ١٠٠',
    AppLanguage.es: 'ej.: 100',
    AppLanguage.de: 'z. B. 100',
    AppLanguage.fr: 'ex. : 100',
  },
  'smMilestoneCurrentLabel': {
    AppLanguage.fa: 'تا حالا چقدرش رو رفتی؟',
    AppLanguage.en: 'How far have you got so far?',
    AppLanguage.ar: 'كم تقدّمت حتى الآن؟',
    AppLanguage.es: '¿Cuánto avanzaste hasta ahora?',
    AppLanguage.de: 'Wie weit bist du bisher gekommen?',
    AppLanguage.fr: 'Où en êtes-vous jusqu\'ici ?',
  },
  'smMilestoneCurrentHint': {
    AppLanguage.fa: 'مثلاً ۲۵',
    AppLanguage.en: 'e.g. 25',
    AppLanguage.ar: 'مثلًا: ٢٥',
    AppLanguage.es: 'ej.: 25',
    AppLanguage.de: 'z. B. 25',
    AppLanguage.fr: 'ex. : 25',
  },
  'smMilestoneDoneLabel': {
    AppLanguage.fa: 'به این نقطه رسیدم',
    AppLanguage.en: 'I reached this milestone',
    AppLanguage.ar: 'وصلت إلى هذه النقطة',
    AppLanguage.es: 'Llegué a este hito',
    AppLanguage.de: 'Ich habe diesen Meilenstein erreicht',
    AppLanguage.fr: 'J\'ai atteint cette étape',
  },
  'smMilestoneDoneHint': {
    AppLanguage.fa: 'با روشن کردنش، پیشرفتت کامل حساب می‌شه.',
    AppLanguage.en: 'Turning it on counts your progress as complete.',
    AppLanguage.ar: 'تفعيله يحسب تقدمك كاملًا.',
    AppLanguage.es: 'Al activarlo, tu progreso cuenta como completo.',
    AppLanguage.de: 'Einschalten zählt deinen Fortschritt als vollständig.',
    AppLanguage.fr: 'L\'activer compte votre progression comme complète.',
  },
  'smMilestoneDueDate': {
    AppLanguage.fa: 'تاریخ رسیدن (اختیاری)',
    AppLanguage.en: 'Arrival date (optional)',
    AppLanguage.ar: 'تاريخ الوصول (اختياري)',
    AppLanguage.es: 'Fecha de llegada (opcional)',
    AppLanguage.de: 'Ankunftsdatum (optional)',
    AppLanguage.fr: 'Date d\'arrivée (facultatif)',
  },
  'smNoTasksForDay': {
    AppLanguage.fa: 'برای این روز وظیفه‌ای نیست.',
    AppLanguage.en: 'No tasks for this day.',
    AppLanguage.ar: 'لا مهام لهذا اليوم.',
    AppLanguage.es: 'No hay tareas para este día.',
    AppLanguage.de: 'Keine Aufgaben für diesen Tag.',
    AppLanguage.fr: 'Aucune tâche pour ce jour.',
  },
  'smAddTaskForDay': {
    AppLanguage.fa: 'افزودن وظیفه برای این روز',
    AppLanguage.en: 'Add a task for this day',
    AppLanguage.ar: 'إضافة مهمة لهذا اليوم',
    AppLanguage.es: 'Añadir una tarea para este día',
    AppLanguage.de: 'Aufgabe für diesen Tag hinzufügen',
    AppLanguage.fr: 'Ajouter une tâche pour ce jour',
  },
  'smNavSearch': {
    AppLanguage.fa: 'جستجو',
    AppLanguage.en: 'Search',
    AppLanguage.ar: 'بحث',
    AppLanguage.es: 'Buscar',
    AppLanguage.de: 'Suche',
    AppLanguage.fr: 'Rechercher',
  },
  'smAppTitle': {
    AppLanguage.fa: 'سیستم زندگی شخصی',
    AppLanguage.en: 'Personal Life OS',
    AppLanguage.ar: 'نظام الحياة الشخصية',
    AppLanguage.es: 'Personal Life OS',
    AppLanguage.de: 'Personal Life OS',
    AppLanguage.fr: 'Personal Life OS',
  },
  'smSidebarExpand': {
    AppLanguage.fa: 'باز کردن نوار کناری',
    AppLanguage.en: 'Expand sidebar',
    AppLanguage.ar: 'فتح الشريط الجانبي',
    AppLanguage.es: 'Expandir barra lateral',
    AppLanguage.de: 'Seitenleiste öffnen',
    AppLanguage.fr: 'Ouvrir la barre latérale',
  },
  'smSidebarCollapse': {
    AppLanguage.fa: 'جمع کردن نوار کناری',
    AppLanguage.en: 'Collapse sidebar',
    AppLanguage.ar: 'طي الشريط الجانبي',
    AppLanguage.es: 'Contraer barra lateral',
    AppLanguage.de: 'Seitenleiste schließen',
    AppLanguage.fr: 'Fermer la barre latérale',
  },
  'smSidebarSearchHint': {
    AppLanguage.fa: 'جستجو…  ( / )',
    AppLanguage.en: 'Search…  ( / )',
    AppLanguage.ar: 'بحث…  ( / )',
    AppLanguage.es: 'Buscar…  ( / )',
    AppLanguage.de: 'Suche…  ( / )',
    AppLanguage.fr: 'Rechercher…  ( / )',
  },
  'smNavSearchClose': {
    AppLanguage.fa: 'بستن جستجو',
    AppLanguage.en: 'Close search',
    AppLanguage.ar: 'إغلاق البحث',
    AppLanguage.es: 'Cerrar búsqueda',
    AppLanguage.de: 'Suche schließen',
    AppLanguage.fr: 'Fermer la recherche',
  },
  'smSidebarSearchNoResults': {
    AppLanguage.fa: 'چیزی پیدا نشد.',
    AppLanguage.en: 'Nothing found.',
    AppLanguage.ar: 'لم يُعثر على شيء.',
    AppLanguage.es: 'No se encontró nada.',
    AppLanguage.de: 'Nichts gefunden.',
    AppLanguage.fr: 'Rien trouvé.',
  },
  'smUserName': {
    AppLanguage.fa: 'محمدرضا',
    AppLanguage.en: 'Mohammadreza',
    AppLanguage.ar: 'محمد رضا',
    AppLanguage.es: 'Mohammadreza',
    AppLanguage.de: 'Mohammadreza',
    AppLanguage.fr: 'Mohammadreza',
  },
  'smMobileSearchHint': {
    AppLanguage.fa: 'جستجو در وظایف، عادت‌ها و تمرین‌ها…',
    AppLanguage.en: 'Search tasks, habits and workouts…',
    AppLanguage.ar: 'ابحث في المهام والعادات والتمارين…',
    AppLanguage.es: 'Busca tareas, hábitos y entrenamientos…',
    AppLanguage.de: 'Aufgaben, Gewohnheiten und Trainings suchen…',
    AppLanguage.fr: 'Rechercher tâches, habitudes et entraînements…',
  },
  'smFocusPause': {
    AppLanguage.fa: 'مکث',
    AppLanguage.en: 'Pause',
    AppLanguage.ar: 'إيقاف مؤقت',
    AppLanguage.es: 'Pausar',
    AppLanguage.de: 'Pause',
    AppLanguage.fr: 'Pause',
  },
  'smFocusTakeBreak': {
    AppLanguage.fa: 'استراحت',
    AppLanguage.en: 'Take a break',
    AppLanguage.ar: 'خذ استراحة',
    AppLanguage.es: 'Tomar un descanso',
    AppLanguage.de: 'Pause machen',
    AppLanguage.fr: 'Prendre une pause',
  },
  'smUndoFailedMessage': {
    AppLanguage.fa: 'برگرداندن انجام نشد؛ دوباره تلاش کن.',
    AppLanguage.en: 'Undo failed; try again.',
    AppLanguage.ar: 'فشل التراجع؛ حاول مجددًا.',
    AppLanguage.es: 'Deshacer falló; inténtalo de nuevo.',
    AppLanguage.de: 'Rückgängig fehlgeschlagen; versuche es erneut.',
    AppLanguage.fr: 'Annulation échouée ; réessayez.',
  },
  'smSave': {
    AppLanguage.fa: 'ذخیره',
    AppLanguage.en: 'Save',
    AppLanguage.ar: 'حفظ',
    AppLanguage.es: 'Guardar',
    AppLanguage.de: 'Speichern',
    AppLanguage.fr: 'Enregistrer',
  },
  'smStreakSuffix': {
    AppLanguage.fa: 'روز پیاپی',
    AppLanguage.en: 'streak days',
    AppLanguage.ar: 'أيام متتالية',
    AppLanguage.es: 'días de racha',
    AppLanguage.de: 'Streak-Tage',
    AppLanguage.fr: 'jours de série',
  },
  'smTaskGoalNone': {
    AppLanguage.fa: 'بدون هدف',
    AppLanguage.en: 'No goal',
    AppLanguage.ar: 'بدون هدف',
    AppLanguage.es: 'Sin meta',
    AppLanguage.de: 'Kein Ziel',
    AppLanguage.fr: 'Sans objectif',
  },
  'smDaysLeftParen': {
    AppLanguage.fa: ' ({0} روز مونده)',
    AppLanguage.en: ' ({0} days left)',
    AppLanguage.ar: ' (تبقّى {0} يوم)',
    AppLanguage.es: ' (quedan {0} días)',
    AppLanguage.de: ' (noch {0} Tage)',
    AppLanguage.fr: ' (plus que {0} jours)',
  },
  'smOneDay': {
    AppLanguage.fa: '۱ روز',
    AppLanguage.en: '1 day',
    AppLanguage.ar: 'يوم واحد',
    AppLanguage.es: '1 día',
    AppLanguage.de: '1 Tag',
    AppLanguage.fr: '1 jour',
  },
  'smDaysCount': {
    AppLanguage.fa: '{0} روز',
    AppLanguage.en: '{0} days',
    AppLanguage.ar: '{0} يوم',
    AppLanguage.es: '{0} días',
    AppLanguage.de: '{0} Tage',
    AppLanguage.fr: '{0} jours',
  },
  'smOnlyOneDay': {
    AppLanguage.fa: 'فقط ۱ روز',
    AppLanguage.en: 'Only 1 day',
    AppLanguage.ar: 'يوم واحد فقط',
    AppLanguage.es: 'Solo 1 día',
    AppLanguage.de: 'Nur 1 Tag',
    AppLanguage.fr: 'Plus qu\'1 jour',
  },
  'smPeriod': {
    AppLanguage.fa: '.',
    AppLanguage.en: '.',
    AppLanguage.ar: '.',
    AppLanguage.es: '.',
    AppLanguage.de: '.',
    AppLanguage.fr: '.',
  },
  'smPreviousCopiesHere': {
    AppLanguage.fa: ' و نسخه‌های قبلی‌ت همین‌جا قابل بازیابین.',
    AppLanguage.en: ' and your previous copies can be restored right here.',
    AppLanguage.ar: ' ونسخك السابقة قابلة للاستعادة هنا.',
    AppLanguage.es: ' y tus copias anteriores se pueden restaurar aquí mismo.',
    AppLanguage.de:
        ' und deine früheren Kopien lassen sich genau hier wiederherstellen.',
    AppLanguage.fr: ' et vos copies précédentes sont restaurables ici même.',
  },
  'smDotToday': {
    AppLanguage.fa: ' · امروز',
    AppLanguage.en: ' · today',
    AppLanguage.ar: ' · اليوم',
    AppLanguage.es: ' · hoy',
    AppLanguage.de: ' · heute',
    AppLanguage.fr: ' · aujourd\'hui',
  },
  'smCommaToday': {
    AppLanguage.fa: '، امروز',
    AppLanguage.en: ', today',
    AppLanguage.ar: '، اليوم',
    AppLanguage.es: ', hoy',
    AppLanguage.de: ', heute',
    AppLanguage.fr: ', aujourd\'hui',
  },
  'smCommaHasTasks': {
    AppLanguage.fa: '، کار داره',
    AppLanguage.en: ', has tasks',
    AppLanguage.ar: '، فيه مهام',
    AppLanguage.es: ', tiene tareas',
    AppLanguage.de: ', hat Aufgaben',
    AppLanguage.fr: ', a des tâches',
  },
  'smOn': {
    AppLanguage.fa: 'روشن',
    AppLanguage.en: 'on',
    AppLanguage.ar: 'مفعّل',
    AppLanguage.es: 'activado',
    AppLanguage.de: 'an',
    AppLanguage.fr: 'activé',
  },
  'smOff': {
    AppLanguage.fa: 'خاموش',
    AppLanguage.en: 'off',
    AppLanguage.ar: 'مطفأ',
    AppLanguage.es: 'desactivado',
    AppLanguage.de: 'aus',
    AppLanguage.fr: 'désactivé',
  },
  'smLockImmediately': {
    AppLanguage.fa: 'فوراً',
    AppLanguage.en: 'Immediately',
    AppLanguage.ar: 'فورًا',
    AppLanguage.es: 'Inmediatamente',
    AppLanguage.de: 'Sofort',
    AppLanguage.fr: 'Immédiatement',
  },
  'smLockOneMinute': {
    AppLanguage.fa: '۱ دقیقه',
    AppLanguage.en: '1 minute',
    AppLanguage.ar: 'دقيقة واحدة',
    AppLanguage.es: '1 minuto',
    AppLanguage.de: '1 Minute',
    AppLanguage.fr: '1 minute',
  },
  'smLockFiveMinutes': {
    AppLanguage.fa: '۵ دقیقه',
    AppLanguage.en: '5 minutes',
    AppLanguage.ar: '٥ دقائق',
    AppLanguage.es: '5 minutos',
    AppLanguage.de: '5 Minuten',
    AppLanguage.fr: '5 minutes',
  },
  'smLockFifteenMinutes': {
    AppLanguage.fa: '۱۵ دقیقه',
    AppLanguage.en: '15 minutes',
    AppLanguage.ar: '١٥ دقيقة',
    AppLanguage.es: '15 minutos',
    AppLanguage.de: '15 Minuten',
    AppLanguage.fr: '15 minutes',
  },
  'smMinutesCount': {
    AppLanguage.fa: '{0} دقیقه',
    AppLanguage.en: '{0} minutes',
    AppLanguage.ar: '{0} دقيقة',
    AppLanguage.es: '{0} minutos',
    AppLanguage.de: '{0} Minuten',
    AppLanguage.fr: '{0} minutes',
  },
};
