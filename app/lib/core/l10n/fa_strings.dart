import '../version.dart';

/// Persian UI strings — single source for all user-facing text.
/// Phase 2 is Persian-only; no English strings are shown in the UI.
abstract final class Fa {
  static const appTitle = 'سیستم زندگی شخصی';
  static const userName = 'محمدرضا';
  static const navHome = 'خانه';
  static const navTasks = 'وظایف';
  static const navCalendar = 'تقویم';
  static const navHabits = 'عادت‌ها';
  static const navProfile = 'نمایه';
  static const navSettings = 'تنظیمات';
  // Navigation grouping (Combo 1, 2026-11-12): mobile group labels
  // and desktop sidebar section headers.
  static const navGroupWork = 'کارها';
  static const navGroupGrowth = 'رشد';
  static const navHealth = 'سلامتی';
  static const navSectionGrowthHabits = 'رشد و عادت';
  // v5 nav — mobile search island (the 64×64 glass island next to
  // the capsule morphs the capsule into this field).
  static const navSearch = 'جستجو';
  static const navSearchClose = 'بستن جستجو';
  static const mobileSearchHint = 'جستجو در وظایف، عادت‌ها و تمرین‌ها…';

  // --- Living Garden 5-tab navigation (Steps 2–3) ---
  // امروز / برنامه / باغ / سلامت / من. The old group strings above
  // stay for compatibility; these are the labels the dock, hubs and
  // sidebar actually show now.
  static const navToday = 'امروز';
  static const navPlan = 'برنامه';
  // Identity decision (Phase 6): the garden is a subtle growth/
  // reward layer inside the product, not the product identity.
  // The tab is «رشد» (growth); garden art stays as feedback.
  static const navGarden = 'رشد';
  static const navHealthTab = 'سلامت';
  static const navMe = 'من';
  static const navBackToHub = 'بازگشت به بخش';

  // --- Today page (Living Garden) ---
  static const todayMoodTitle = 'حال امروزت چطوره؟';
  static const todayMoodSaved = 'ثبت شد؛ هر وقت خواستی عوضش کن.';
  static const todayMoodHint = 'فقط روی همین دستگاه می‌مونه.';
  static const todayBestHabitStreak = 'بهترین زنجیرهٔ عادت';
  static const todayNoHabitStreak = 'هنوز عادتی نیست';
  static const todayDayScore = 'امتیاز روز';
  static const todayDayScoreEmpty = 'چیزی برنامه‌ریزی نشده';
  static const todayFocusTitle = 'پومودورو امروز';
  static const todayFocusStart = 'شروع پومودورو';
  static const todayFocusRunning = 'جلسهٔ پومودورو در حال اجراست';
  static const todayFocusPaused = 'جلسهٔ پومودورو مکث کرده است';
  static const todayFocusBreakReady = 'وقت استراحت است';
  static const todayFocusOpen = 'باز کردن پومودورو';
  static const todayFocusResume = 'ادامهٔ جلسه';
  static const todayTasksTitle = 'کارهای امروز';
  static const todayTasksEmpty = 'برای امروز کاری نیست؛ روزت خلوت است.';
  static const todayMoreTasks = 'کار دیگر';
  static const todayTaskDeferred = 'به فردا موکول شد.';
  static const todayTaskDeleted = 'وظیفه حذف شد.';
  static const todayUndo = 'بازگردانی';
  static const todayCoachTitle = 'پیشنهاد مربی';
  static const todayCoachEmpty = 'پیشنهاد تازه‌ای نیست؛ همه‌چیز مرتبه.';
  static const todayCoachOpen = 'رفتن به مربی';
  static const todayRetry = 'تلاش دوباره';
  static const todayPhaseDawn = 'سپیده‌دم';
  static const todayPhaseDay = 'روز';
  static const todayPhaseDusk = 'غروب';
  static const todayPhaseNight = 'شب';
  static const todayHeaderSemantic = 'منظرهٔ زندهٔ باغ';
  static const todayScoreCaptionSuffix = 'کار و عادت امروز';
  static const todayFocusIdleCaption = 'یک لمس تا شروع جریان رودخانه';
  static const todayFocusRemaining = 'مانده';
  static const todayFocusElapsed = 'گذشته';

  // --- Hubs (Living Garden) ---
  static const hubPlanSubtitle =
      'مسیر سنگفرش روزت؛ کارها، تقویم، هدف‌ها و تمرکز.';
  static const hubGardenSubtitle = 'گیاهان عادت‌ها و پاک‌سازی علف‌های هرز.';
  static const hubHealthSubtitle = 'خاک و آب؛ ورزش و تغذیه در یک نگاه.';
  static const hubMeSubtitle = 'نمایه، یادگیری، مربی و تنظیمات.';
  static const hubOpenTasks = 'کار باز';
  static const hubDueThisWeek = 'سررسید این هفته';
  static const hubActiveGoals = 'هدف فعال';
  static const hubFocusTodayMinutes = 'دقیقه پومودورو امروز';
  static const hubHabitsDoneToday = 'عادت انجام‌شدهٔ امروز';
  static const hubQuitTracked = 'مورد در حال ترک';
  static const hubFitnessStreak = 'روز پیاپی ورزش';
  static const hubNutritionToday = 'کیلوکالری امروز';
  static const hubLearningDue = 'مرور سررسیده';
  static const hubCoachSuggestions = 'پیشنهاد تازهٔ مربی';
  static const hubProfileSubtitle = 'عکس، نام، بیو و تاریخ تولد';
  static const hubSettingsSubtitle = 'ظاهر، یادآورها و حریم خصوصی';
  static const hubNoDataYet = 'هنوز داده‌ای ثبت نشده است.';
  static const hubLoading = 'در حال خواندن…';

  static const today = 'امروز';
  static const tasks = 'وظایف';
  static const habits = 'عادت‌ها';
  static const goals = 'اهداف';
  static const localOnlyNote =
      'حساب محلی — بدون اینترنت، بدون سرور، بدون ارسال داده.';

  // --- Dashboard (Phase 2, Bento) ---
  static const progressToday = 'پیشرفت امروز';
  static const nextUp = 'فعالیت بعدی';
  static const todayTasks = 'وظایف امروز';
  static const todayHabits = 'عادت‌های امروز';
  static const noTasksToday = 'برای امروز وظیفه‌ای ثبت نشده است.';
  static const noHabitsYet = 'هنوز عادتی ثبت نشده است.';
  static const viewAll = 'مشاهده همه';
  static const overdueLabel = 'عقب‌افتاده';
  static const nothingScheduled = 'چیزی برای امروز برنامه‌ریزی نشده است.';
  static const loadError = 'خطا در خواندن داده‌های محلی.';
  static const ofLabel = 'از';

  // --- Tasks ---
  static const addTask = 'وظیفه جدید';
  static const editTask = 'ویرایش وظیفه';
  static const taskTitleLabel = 'عنوان وظیفه';
  static const taskTitleHint = 'مثلاً خواندن ۲۰ صفحه';
  static const taskTitleEmpty = 'عنوان وظیفه نمی‌تواند خالی باشد.';
  static const notesLabel = 'یادداشت (اختیاری)';
  static const dueDate = 'تاریخ سررسید';
  static const dueTime = 'ساعت';
  static const noDueDate = 'بدون تاریخ';
  static const priority = 'اولویت';
  static const priorityLow = 'کم';
  static const priorityMedium = 'متوسط';
  static const priorityHigh = 'زیاد';
  static const reminder = 'یادآوری';
  static const estimatedMinutesLabel = 'زمان تخمینی';
  static const estimatedMinutesDefault = 'پیش‌فرض (۳۰ دقیقه)';
  static const taskGoalLabel = 'هدف';
  static const taskGoalNone = 'بدون هدف';
  static const filterAll = 'همه';
  static const filterToday = 'امروز';
  static const filterOverdue = 'عقب‌افتاده';
  static const filterCompleted = 'تکمیل‌شده';
  static const noTasks = 'وظیفه‌ای نیست.';
  static const deleteTaskTitle = 'وظیفه حذف شود؟';
  static const deleteTaskBody =
      'این وظیفه از فهرست حذف می‌شود. (رکورد در پایگاه‌داده می‌ماند و با پشتیبان قابل بازیابی است.)';
  static const projectNone = 'بدون پروژه';
  static const projects = 'پروژه‌ها';
  static const addProject = 'پروژه جدید';
  static const projectName = 'نام پروژه';
  static const projectColor = 'رنگ پروژه';
  static const deleteProjectTitle = 'پروژه حذف شود؟';
  static const deleteProjectBody =
      'پروژه حذف می‌شود؛ وظایف آن به «بدون پروژه» منتقل می‌شوند.';
  static const completedLabel = 'تکمیل‌شده';
  static const openLabel = 'باز';

  // --- Quick add (Persian natural language) ---
  static const quickAddLabel = 'افزودن سریع کار';
  static const quickAddHint = 'مثلاً: فردا ساعت ۵ جلسه';
  static const quickAddSubmit = 'افزودن';
  static const quickAddTitlePreview = 'کار';
  static const quickAddRemoveChip = 'حذف';
  static const quickAddPriorityHigh = 'اولویت زیاد';
  static const quickAddPriorityMedium = 'اولویت متوسط';
  static const quickAddPriorityLow = 'اولویت کم';
  static const quickAddRecurrenceNote =
      'تکرار فعلاً خودکار ذخیره نمی‌شه؛ فقط اولین نوبت ساخته می‌شه '
      'و متن تکرار توی یادداشت کار می‌مونه.';
  static const quickAddTagNote =
      'برچسب فعلاً جدا ذخیره نمی‌شه؛ توی یادداشت کار می‌مونه.';
  static const quickAddAdded = 'به مسیرت اضافه شد.';
  static const quickAddError = 'نشد اضافه‌ش کنم؛ یک بار دیگه امتحان کن.';

  // --- Voice planning (برنامه‌ریزی با صدا) ---
  static const voicePlanButton = 'برنامه‌ریزی با صدا';
  static const voicePlanTitle = 'برنامه‌ریزی با صدا';
  static const voicePlanRationaleTitle = 'برنامه‌ت رو بگو، من می‌چینمش';
  static const voicePlanRationaleBody =
      'پشت سر هم بگو چی تو ذهنته؛ با روز و ساعتش. مثلاً: «فردا ساعت '
      'هشت صبح بیدار بشم، ساعت نه و نیم کلاس دارم، دوشنبه جلسه دارم». '
      'تا یک ماه جلوتر رو هم می‌تونی بگی. آخرش همه رو با هم بررسی '
      'می‌کنی و فقط وقتی خودت تأیید کردی ثبت می‌شن.';
  static const voicePlanPrivacy =
      'برای شنیدن صدات، از سرویس تشخیص گفتار خود گوشی استفاده '
      'می‌کنم (معمولاً سرویس گوگل؛ بسته به تنظیمات گوشی‌ت ممکنه صدا '
      'برای تبدیل به متن به سرور اون سرویس بره). متن حرف‌هات فقط '
      'همین‌جا توی برنامه می‌مونه و تا وقتی تأیید نکنی، هیچی ذخیره '
      'نمی‌شه.';
  static const voicePlanStart = 'شروع کن، گوش می‌دم';
  static const voicePlanTypeInstead = 'به‌جاش تایپ می‌کنم';
  static const voicePlanListening = 'دارم گوش می‌دم…';
  static const voicePlanReconnecting = 'در حال اتصال…';
  static const voicePlanListeningHint =
      'حرف‌هات همین‌جا تایپ می‌شن؛ هر وقت تموم شد «بررسی و چیدن» رو بزن.';
  static const voicePlanPaused = 'مکث کردم';
  static const voicePlanPausedHint =
      'متنت سر جاشه. ادامه بده، ویرایشش کن، یا بررسی و چیدن رو بزن.';
  static const voicePlanStop = 'بررسی و چیدن';
  static const voicePlanPause = 'مکث';
  static const voicePlanResume = 'ادامه صحبت';
  static const voicePlanEditText = 'ویرایش متن';
  static const voicePlanHeard = 'چیزی که شنیدم';
  static const voicePlanNothingYet =
      'هنوز چیزی نشنیدم. برنامه‌ت رو با روز و ساعتش بگو.';
  static const voicePlanHeardText = 'متن شنیده‌شده';
  static const voicePlanCopyHeard = 'کپی کن';
  static const voicePlanCopied = 'کپی شد.';
  static const voicePlanReviewTitle = 'برنامه‌ت رو بررسی کن';
  static const voicePlanReviewHint = 'عنوان و ساعت هر کدوم رو می‌تونی عوض کنی.';
  // Small line under a rewritten title: what was actually said.
  static const voicePlanSaidPrefix = 'گفتی:';
  static const voicePlanSaveAll = 'ثبت همه';
  static const voicePlanAllDay = 'تمام روز';
  static const voicePlanDeleteItem = 'حذف این مورد';
  static const voicePlanEditDay = 'روز';
  static const voicePlanEditTime = 'ساعت';
  static const voicePlanNoTime = 'بدون ساعت';
  static const voicePlanOverlap =
      'با یه کار دیگه هم‌زمانه؛ اگه درسته، همین‌طور ثبتش کن.';
  static const voicePlanRecurrenceNote =
      'تکرار فعلاً خودکار ذخیره نمی‌شه؛ فقط اولین نوبتش ساخته می‌شه '
      'و متن تکرار توی یادداشت کار می‌مونه.';
  static const voicePlanEmptyTitleHint =
      'برای ثبت، عنوان همهٔ موردها رو کامل کن یا حذفشون کن.';
  static const voicePlanSaved = 'برنامه‌ت ثبت شد.';
  static const voicePlanSaveError =
      'نشد برنامه‌ت رو ثبت کنم؛ یک بار دیگه امتحان کن.';
  static const voicePlanUndoAll = 'برگردون';
  static const voicePlanTypeTitle = 'برنامه‌ت رو بنویس';
  static const voicePlanTypeHint =
      'مثلاً: فردا ساعت هشت صبح بیدار بشم، ساعت نه و نیم کلاس دارم، '
      'دوشنبه جلسه دارم';
  static const voicePlanTypeSubmit = 'برنامه‌م رو بچین';
  static const voicePlanEmpty =
      'از حرف‌هات چیزی درنیومد. یک بار دیگه با روز و ساعت بگو، '
      'یا تایپش کن.';
  static const voicePlanRetry = 'دوباره امتحان کن';
  static const voicePlanPermissionTitle = 'اجازهٔ میکروفون رو ندادی';
  static const voicePlanPermissionBody =
      'بدون اجازهٔ میکروفون نمی‌تونم صدات رو بشنوم. می‌تونی دوباره '
      'امتحان کنی و این بار اجازه بدی، یا برنامه‌ت رو تایپ کنی.';
  static const voicePlanUnavailableTitle = 'تشخیص گفتار روی این گوشی نیست';
  static const voicePlanUnavailableBody =
      'روی این گوشی سرویس تشخیص گفتار پیدا نکردم. برنامه‌ت رو تایپ '
      'یا پیست کن؛ همون‌طور برات می‌چینمش.';
  static const voicePlanErrorTitle = 'صدات رو نشنیدم';
  static const voicePlanErrorBody =
      'چند بار تلاش کردم ولی چیزی نشنیدم. شاید میکروفون مشغوله یا '
      'سرویس گفتار جواب نمی‌ده. دوباره امتحان کن یا تایپش کن.';
  static const voicePlanBack = 'برگرد';
  static const voicePlanAgain = 'از اول می‌گم';
  static const voicePlanAddItem = 'افزودن کار';
  static const voicePlanBackToText = 'برگرد به متن و اصلاحش کن';
  static const voicePlanSpeakMore = 'بیشتر می‌گم';

  // --- Calendar ---
  static const calendarTitle = 'تقویم';
  static const addTaskForDay = 'افزودن وظیفه برای این روز';
  static const noTasksForDay = 'برای این روز وظیفه‌ای نیست.';
  static const tasksForDay = 'وظایف این روز';

  // --- Habits ---
  static const addHabit = 'عادت جدید';
  static const editHabit = 'ویرایش عادت';
  static const edit = 'ویرایش';
  static const habitName = 'نام عادت';
  static const habitNameHint = 'مثلاً ورزش صبحگاهی';
  static const habitNameEmpty = 'نام عادت نمی‌تواند خالی باشد.';
  static const targetPerWeek = 'هدف در هفته';
  static const daysPerWeekSuffix = 'روز در هفته';
  static const streakSuffix = 'روز پیاپی';
  static const weekProgress = 'این هفته';
  static const doneToday = 'انجام شد';
  static const markDone = 'ثبت انجام';
  static const noHabits = 'هنوز عادتی ثبت نشده است.';
  static const deleteHabitTitle = 'عادت حذف شود؟';
  static const deleteHabitBody = 'عادت و همه ثبت‌های انجام آن حذف می‌شوند.';

  // --- Coach (Phase 3, rule-based, local only) ---
  static const navCoach = 'مربی';
  static const navLearning = 'یادگیری';
  static const coachSectionSession = 'جلسه';
  static const coachSectionGoals = 'اهداف';
  static const coachSectionReport = 'گزارش';
  // Shortened from «مربیان تخصصی» (QA 2026-11-14): 13 chars wrapped
  // to two lines in the 4-segment tab row on a 390px screen; on the
  // «مربی» page «مربیان» is unambiguous.
  static const coachSectionSpecialists = 'مربیان';
  static const sessionMorning = 'صبح';
  static const sessionMidday = 'ظهر';
  static const sessionEvening = 'عصر';
  static const coachSuggestions = 'پیشنهادهای مربی';
  static const coachNoSuggestions =
      'در حال حاضر پیشنهادی نیست؛ همه‌چیز بر اساس داده‌های امروز مرتب است.';
  static const coachNoDataNote =
      'مربی فقط از داده‌های واقعی حرف می‌زند؛ هرچه وظیفه و عادت بیشتری ثبت کنی، پیشنهادهایش دقیق‌تر می‌شود.';
  static const coachEvidenceLabel = 'بر اساس داده: ';
  static const coachAccept = 'پذیرفتن';
  static const coachDismiss = 'رد کردن';
  static const coachAcceptedMessage = 'پذیرفته شد.';
  static const coachDismissedMessage = 'رد شد؛ امروز دیگر نشان داده نمی‌شود.';
  static const coachGeneralAdviceNote =
      'پیشنهادهای مربی عمومی و بر اساس داده‌های خودت است؛ جایگزین پزشک یا مربی متخصص نیست.';
  static const coachSessionNoteLabel = 'جمع‌بندی مربی';

  // --- Head Coach header (v3, Tripio pattern) ---
  // A glass header card: personal greeting + 4 real-action chips +
  // a command input wired to real commands (see coach_commands.dart).
  // No fake chat: unknown input honestly lists what the coach can do.
  static const coachHelloQuestion = 'امروز چطور می‌توانم کمک کنم؟';
  static const coachChipFocus = 'شروع پومودورو ۲۵ دقیقه‌ای';
  static const coachChipToday = 'برنامهٔ امروز';
  static const coachChipHabits = 'مرور عادت‌ها';
  static const coachChipFitness = 'پیشنهاد حرکت امروز';
  static const coachCommandHint = 'دستور بنویس… مثلاً: تمرکز';
  static const coachCommandUnknown =
      'می‌توانم این کارها را انجام دهم: شروع پومودورو، وظیفهٔ جدید، عادت‌ها، ورزش، تغذیه، برنامهٔ امروز';
  static const coachFocusStarted = 'پومودورو شروع شد.';
  // v6 — prompt-bar trust states (2026 AI bar pattern): the status
  // row shows the REAL outcome of the command that just ran, with
  // its source; undo exists only where a real undo exists (ending
  // a Pomodoro session early). Navigation commands are not undoable
  // and never show a fake undo.
  static const coachStatusSource = 'مربی محلی · بدون اینترنت';
  static const coachUndo = 'بازگردانی';
  static const coachFocusEndedEarly = 'پومودورو زودتر تمام شد.';

  // --- Sidebar search (v3, modern dark-glass sidebar) ---
  static const sidebarSearchHint = 'جستجو…  ( / )';
  static const sidebarSearchNoResults = 'چیزی پیدا نشد.';
  static const sidebarCollapse = 'جمع کردن نوار کناری';
  static const sidebarExpand = 'باز کردن نوار کناری';
  static const coachThresholdsTitle = 'آستانه‌های مربی';
  static const coachThresholdsSubtitle =
      'پیشنهادهای مربی با این‌ها تنظیم می‌شن.';
  static const coachBufferLabel = 'حاشیه اطمینان روزانه';
  static const coachMealsLabel = 'زمان غذا در روز';
  static const coachCommuteLabel = 'زمان رفت‌وآمد در روز';
  static const coachOverdueDaysLabel = 'روزهای پیاپی عقب‌افتادگی';
  static const coachHabitRiskDaysLabel = 'روزهای سکوت عادت تا هشدار';
  static const minutesUnit = 'دقیقه';
  static const daysUnit = 'روز';
  static const percentUnit = '٪';
  static const milliliterUnit = 'میلی‌لیتر';
  static const kcalUnit = 'کیلوکالری';

  // --- Goals (Phase 3) ---
  static const addGoal = 'هدف جدید';
  static const editGoal = 'ویرایش هدف';
  static const goalTitleLabel = 'عنوان هدف';
  static const goalTitleHint = 'مثلاً یادگیری ژاپنی تا پایان سال';
  static const goalTitleEmpty = 'عنوان هدف نمی‌تواند خالی باشد.';
  static const goalTargetDate = 'تاریخ هدف';
  static const goalNoTargetDate = 'بدون تاریخ';
  static const goalNoLinkedTasks = 'هنوز وظیفه‌ای به این هدف وصل نشده است.';
  static const goalLinkedTasks = 'وظایف وصل‌شده';
  static const goalLinkTask = 'وصل کردن وظیفه';
  static const goalNoTasksToLink = 'وظیفه بدون هدفی نیست.';
  static const noGoals = 'هنوز هدفی ثبت نشده است.';
  static const deleteGoalTitle = 'هدف حذف شود؟';
  static const deleteGoalBody =
      'هدف حذف می‌شود؛ وظایف وصل‌شده به آن باقی می‌مانند و به «بدون هدف» برمی‌گردند.';
  static const goalProgressLabel = 'پیشرفت';
  static const goalCompleteLabel = 'کامل شد';
  static const goalViewAll = 'مشاهده اهداف';
  static const goalDeletedMessage = 'هدف حذف شد.';

  // --- Goal milestones (نقطه‌های مسیر) ---
  static const milestonesTitle = 'نقطه‌های مسیر';
  static const milestonesSubtitle = 'نشونه‌هایی که نشون می‌دن چقدر جلو اومدی.';
  static const addMilestone = 'نقطهٔ مسیر جدید';
  static const editMilestone = 'ویرایش نقطهٔ مسیر';
  static const milestoneTitleLabel = 'عنوان نقطهٔ مسیر';
  static const milestoneTitleHint = 'مثلاً خوندن ۱۰۰ صفحه';
  static const milestoneTargetLabel = 'مقدار هدف';
  static const milestoneTargetHint = 'مثلاً ۱۰۰';
  static const milestoneCurrentLabel = 'تا حالا چقدرش رو رفتی؟';
  static const milestoneCurrentHint = 'مثلاً ۲۵';
  static const milestoneDueDate = 'تاریخ رسیدن (اختیاری)';
  static const milestoneNoDueDate = 'بدون تاریخ';
  static const milestoneDoneLabel = 'به این نقطه رسیدم';
  static const milestoneDoneHint = 'با روشن کردنش، پیشرفتت کامل حساب می‌شه.';
  static const milestoneDeletedMessage = 'نقطهٔ مسیر حذف شد.';
  static const milestoneTargetInvalid =
      'مقدار هدف باید یه عدد بیشتر از صفر باشه.';
  static const milestoneCurrentInvalid = 'مقدار انجام‌شده نمی‌تونه منفی باشه.';

  // --- Weekly report (Phase 3) ---
  static const reportTasksCreated = 'وظایف ساخته‌شده';
  static const reportTasksCompleted = 'وظایف تکمیل‌شده';
  static const reportTasksOverdue = 'وظایف عقب‌افتاده';
  static const reportHabitCheckIns = 'ثبت عادت‌ها';
  static const reportStreaks = 'رگه‌های فعال';
  static const reportSessions = 'جلسات مربی';
  static const reportSuggestionsAccepted = 'پیشنهادهای پذیرفته‌شده';
  static const reportSuggestionsDismissed = 'پیشنهادهای ردشده';
  static const reportEmpty =
      'برای این هفته هنوز داده‌ای نیست؛ با ثبت وظیفه و عادت، گزارش ساخته می‌شود.';

  // --- Learning (Phase 4: manual paths, spaced repetition, quiz) ---
  static const learningSectionPaths = 'مسیرها';
  static const learningSectionReviews = 'مرور امروز';
  static const learningSectionReport = 'کارنامه';
  static const addPath = 'مسیر جدید';
  static const editPath = 'ویرایش مسیر';
  static const pathTitleLabel = 'عنوان مسیر';
  static const pathTitleHint = 'مثلاً ژاپنی (دولینگو)';
  static const pathTitleEmpty = 'عنوان مسیر نمی‌تواند خالی باشد.';
  static const pathDescriptionLabel = 'توضیح (اختیاری)';
  static const noPaths = 'هنوز مسیری ثبت نشده است.';
  static const deletePathTitle = 'مسیر حذف شود؟';
  static const deletePathBody =
      'مسیر و همه مراحل، پرسش‌ها و آزمون‌های آن حذف می‌شوند.';
  static const addStep = 'مرحله جدید';
  static const stepTitleLabel = 'عنوان مرحله';
  static const stepTitleHint = 'مثلاً هیراگانا — ۴۶ حرف پایه';
  static const stepNotesLabel = 'یادداشت (اختیاری)';
  static const noSteps = 'هنوز مرحله‌ای ثبت نشده است.';
  static const deleteStepTitle = 'مرحله حذف شود؟';
  static const deleteStepBody = 'این مرحله و مرورهای آن حذف می‌شوند.';
  static const stepCompletedLabel = 'کامل شد';
  static const markReviewDone = 'مرور انجام شد';
  static const noReviewsDue = 'امروز مروری نیست.';
  static const reviewDueLabel = 'آماده مرور';
  static const addQuestion = 'پرسش جدید';
  static const questionLabel = 'پرسش';
  static const answerLabel = 'پاسخ';
  static const noQuestions = 'هنوز پرسشی ثبت نشده است.';
  static const deleteQuestionTitle = 'پرسش حذف شود؟';
  static const deleteQuestionBody = 'این پرسش از آزمون حذف می‌شود.';
  static const startQuiz = 'شروع آزمون';
  static const quizNeedsQuestions =
      'برای آزمون حداقل ۲ پرسش لازم است؛ اول پرسش اضافه کن.';
  static const quizQuestionOf = 'پرسش';
  static const quizNext = 'بعدی';
  static const quizFinish = 'پایان آزمون';
  static const quizResultTitle = 'نتیجه آزمون';
  static const quizScoreLabel = 'نمره';
  static const quizNoAnswer = 'بدون پاسخ';
  static const logStudy = 'ثبت جلسه مطالعه';
  static const studyMinutesLabel = 'دقیقه مطالعه';
  static const studyMinutesHint = 'مثلاً ۲۰';
  static const studyLoggedMessage = 'جلسه مطالعه ثبت شد.';
  static const reportStepsCompleted = 'مراحل کامل‌شده';
  static const reportReviewsDone = 'مرورهای انجام‌شده';
  static const reportQuizAttempts = 'آزمون‌ها';
  static const reportBestScore = 'بهترین نمره';
  static const reportLastScore = 'آخرین نمره';
  static const reportStreak = 'روزهای پیاپی یادگیری';
  static const reportStudyMinutes = 'دقیقه مطالعه';
  static const reportCardEmpty =
      'برای این مسیر هنوز داده‌ای نیست؛ مرحله کامل کن یا جلسه مطالعه ثبت کن.';
  static const specialistsNoData = 'هنوز داده‌ای برای این مربی ثبت نشده است.';
  static const specialistsNoSuggestions =
      'در حال حاضر پیشنهادی نیست؛ همه‌چیز بر اساس داده‌ها مرتب است.';

  // --- Settings ---
  static const theme = 'پوسته';
  static const themeSystem = 'سیستم';
  static const themeLight = 'روشن';
  static const themeDark = 'تیره';
  static const reduceMotionTitle = 'کاهش حرکت';
  static const reduceMotionSubtitle = 'انیمیشن‌ها کمتر می‌شن.';
  static const reduceTransparencyTitle = 'کاهش شفافیت شیشه';
  static const reduceTransparencySubtitle = 'سطح‌ها مات‌تر و خواناتر می‌شن.';
  // v4.1: the mode button in the app bar + its chooser.
  static const themeModeButton = 'تغییر حالت نمایش';
  static const themeModeChoose = 'حالت نمایش';
  static const notifications = 'اعلان‌ها';
  // Platform-split (Track B): Android users must not read about
  // Windows/web behaviour. The web variant is only shown under
  // kIsWeb at the use site.
  static const notificationsSubtitle =
      'روزی حداکثر ۲ تا؛ هیچ‌وقت توی ساعت خوابت.';
  static const notificationsSubtitleWeb =
      'روی وب اعلان واقعی ارسال نمی‌شه؛ یادآوری فقط ذخیره می‌شه.';
  // T-01b: visible "reminders off" state — a denied permission must
  // never fail silently. The settings surface shows
  // [remindersOffTitle]/[remindersOffBody] when
  // LocalNotificationService.remindersOff is true (read it via a
  // cast: the provider is typed NotificationService — see the
  // service doc), and [remindersInexactBody] when only the exact
  // alarm was denied.
  // (Wiring the tile to these strings lives in settings_page.dart,
  // owned by another agent — the strings + service getters are here.)
  static const remindersOffTitle = 'باغت فعلاً ساکته';
  static const remindersOffBody =
      'اجازهٔ اعلان داده نشده، برای همین باغت نمی‌تونه صدات کنه. '
      'هر وقت خواستی از «قابلیت اطمینان یادآورها» فعالش کن؛ '
      'روزی حداکثر ۲ تا و هیچ‌وقت توی ساعت خوابت.';
  static const remindersInexactBody =
      'اجازهٔ زنگ دقیق داده نشده؛ یادآوری‌هات ممکنه یه کم دیرتر '
      'برسن. برای سرِ وقت رسیدن، «زنگ دقیق» رو توی تنظیمات '
      'گوشی‌ات روشن کن.';
  static const remindersPermissionRequest =
      'برای اینکه باغت سرِ وقت صدات کنه، اجازهٔ اعلان و زنگ '
      'دقیق لازم داره.';
  // Phase 2 (F-00, signed decision #4): focus-alarm sound choice
  // (calm chime default, ringing alarm option) + the ringing page.
  static const alarmSoundTitle = 'صدای زنگ پومودورو';
  static const alarmSoundSubtitle = 'هر دو روی گوشی ساکت هم زنگ می‌زنن.';
  static const alarmSoundChime = 'زنگ آرام';
  static const alarmSoundRinging = 'آلارم زنگ‌دار';
  // Garden voice, warm «تو» (workstream 5 copy sweep); mirrors
  // GardenNotificationCopy in notification_policy.dart.
  static const alarmRingingFocusTitle = 'رود به استراحت رسید';
  static const alarmRingingBreakTitle = 'استراحت تموم شد';
  static const alarmRingingSnoozeTitle = 'باغت منتظرته';
  static const alarmRingingFocusBody =
      'تمرکزت تموم شد؛ یه نفس عمیق، بعد استراحت کن.';
  static const alarmRingingBreakBody =
      'باغت آماده‌ست؛ هر وقت خواستی برگرد سر کارت.';
  static const alarmRingingSnoozeBody =
      '۵ دقیقه گذشت؛ هر وقت آماده بودی ادامه بده.';
  static const alarmRingingDismiss = 'قطع زنگ';
  static const alarmRingingSnooze = '۵ دقیقه دیگر';
  static const alarmRingingStartBreak = 'شروع استراحت';
  static const language = 'زبان';
  static const languageCurrent = 'فارسی';
  static const languageSubtitle = 'فعلاً فقط فارسی';
  static const about = 'درباره';
  static const version = 'نسخه';
  // T-03: the number is NOT hardcoded here — it is composed from
  // AppVersion (single source of truth, must match pubspec.yaml).
  // The old hardcoded '۰٫۵٫۱' drifted while pubspec was 0.9.0+11.
  // The suffix after the number is the only hardcoded part.
  static const versionValue =
      '${AppVersion.displayFa} — ترک عادت + عادت خوب جایگزین';
  static const versionSuffix = ' — ترک عادت + عادت خوب جایگزین';
  static const dataState = 'وضعیت داده';
  static const dataStateValue = 'محلی، روی همین گوشی';
  static const deleteLocalData = 'حذف داده‌های محلی';
  static const deleteLocalDataSubtitle = 'همه‌چیز از این گوشی پاک می‌شه.';
  static const deleteConfirmTitle = 'داده‌های محلی پاک شوند؟';
  static const deleteConfirmBody =
      'این کار برگشت‌پذیر نیست. نمایه و تنظیماتت از روی این دستگاه حذف می‌شن.';
  static const cancel = 'لغو';
  static const delete = 'حذف';
  static const deletedMessage = 'داده‌های محلی پاک شدند.';
  static const itemDeletedMessage = 'حذف شد.';
  static const undoAction = 'بازگردانی';
  static const undoFailedMessage = 'برگرداندن انجام نشد؛ دوباره تلاش کن.';
  static const habitDeletedMessage = 'عادت حذف شد.';
  static const projectDeletedMessage = 'پروژه حذف شد.';
  static const pathDeletedMessage = 'مسیر حذف شد.';
  static const stepDeletedMessage = 'مرحله حذف شد.';
  static const questionDeletedMessage = 'پرسش حذف شد.';
  static const quitDeletedMessage = 'ترک حذف شد.';
  static const rewardDeletedMessage = 'پاداش حذف شد.';
  static const foodLogDeletedMessage = 'ثبت غذا حذف شد.';
  static const foodDeletedMessage = 'غذا حذف شد.';
  static const waterLogDeletedMessage = 'ثبت آب حذف شد.';
  static const routineDeletedMessage = 'برنامهٔ تمرین حذف شد.';
  static const workoutSessionDeletedMessage = 'جلسهٔ تمرین حذف شد.';
  static const focusSessionDeletedMessage = 'جلسهٔ پومودورو حذف شد.';
  static const taskUnlinkedMessage = 'وظیفه از هدف جدا شد.';
  static const suggestionDismissedMessage =
      'پیشنهاد برای امروز کنار گذاشته شد.';
  static const profileTile = 'نمایه';

  // --- Quit Tracker (ترک عادت) ---
  static const navQuit = 'ترک عادت';
  static const quitSectionQuits = 'ترک‌ها';
  static const quitSectionScreen = 'مصرف صفحه';
  static const quitSectionStats = 'آمار';
  static const noQuits = 'هنوز ترکی ثبت نشده است.';
  static const noQuitsHint = 'از قالب‌های آماده شروع کن یا خودت بساز.';
  static const addQuit = 'ترک جدید';
  static const editQuit = 'ویرایش ترک';
  static const quitTitleLabel = 'نام ترک';
  static const quitTitleHint = 'مثلاً سیگار';
  static const quitTypeLabel = 'نوع ترک';
  static const quitTypeSubstance = 'ماده (سیگار، الکل، …)';
  static const quitTypeBehavioral = 'رفتاری (پورن، قمار، …)';
  static const quitTypeScreen = 'صفحه (موبایل، سوشیال‌مدیا)';
  static const quitStartLabel = 'تاریخ شروع پاکی';
  static const quitCostLabel = 'هزینه روزانه (تومان)';
  static const quitCostHint = '۰ یعنی بخش پول پنهان می‌ماند';
  static const quitMinutesLabel = 'دقیقه روزانه صرف‌شده';
  static const quitMinutesHint = '۰ یعنی بخش زمان پنهان می‌ماند';
  static const quitCapLabel = 'سقف روزانه سوشیال‌مدیا (دقیقه)';
  static const quitReasonsLabel = 'دلایل ترک';
  static const quitReasonsHint = 'چرا می‌خواهی ترک کنی؟ (اختیاری)';
  static const quitReplacementHabitLabel = 'عادت جایگزین (اختیاری)';
  static const quitReplacementPathLabel = 'مسیر یادگیری جایگزین (اختیاری)';
  static const quitReplacementNone = 'بدون جایگزین';
  static const quitReplacementTitle = 'عادت خوب جایگزین';
  static const quitReplacementPick = 'انتخاب عادت خوب جایگزین';
  static const quitReplacementChange = 'تغییر';
  static const quitReplacementUnlink = 'حذف پیوند';
  static const quitReplacementUnlinked = 'پیوند عادت جایگزین حذف شد.';
  static const quitReplacementLinked = 'عادت خوب جایگزین شد.';
  static const quitReplacementCatalogTitle = 'از کاتالوگ عادت‌های خوب';
  static const quitReplacementMyHabitsTitle = 'عادت‌های من';
  static const quitReplacementCustomTitle = 'عادت خوب خودم';
  static const quitReplacementCustomHint = 'مثلاً: شنا کردن';
  static const quitReplacementTargetLabel = 'هدف در هفته (روز)';
  static const quitReplacementCheckedIn = 'ثبت شد — عادت خوب را انجام دادی.';
  static const quitReplacementDoneToday = 'امروز انجام شد';
  static const quitReplacementDoIt = 'انجامش دادم';
  static const quitReplacementStreak = 'زنجیره';
  static const quitReplacementWeek = 'این هفته';
  static const quitReplacementMissing =
      'عادت جایگزین حذف شده است — یکی دیگر انتخاب کن.';
  static const quitReplacementNoHabits =
      'هنوز عادت مثبتی نداری — از کاتالوگ انتخاب کن یا خودت بساز.';
  static const quitTemplateNote =
      'این یک قالب آماده است؛ می‌توانی عنوان، تاریخ شروع و بقیه را ویرایش یا آن را حذف کنی.';
  static const quitCurrentStreak = 'رکورد فعلی';
  static const quitBestStreak = 'طولانی‌ترین رکورد';
  static const quitMoneySaved = 'پول ذخیره‌شده';
  static const quitTimeSaved = 'زمان ذخیره‌شده';
  static const quitNextMilestone = 'مایل‌استون بعدی';
  static const quitMilestones = 'مایل‌استون‌ها';
  static const quitMilestoneReached = 'رسیده';
  static const quitAllMilestones = 'به همه مایل‌استون‌ها رسیده‌ای.';
  static const quitRecordSlip = 'لغزش را ثبت کن';
  static const quitRecordUrge = 'وسوسه را ثبت کن (پیروزی)';
  static const quitUrgeButton = 'وسوسه دارم';
  static const quitSlipTitle = 'ثبت لغزش';
  static const quitSlipNote =
      'لغزش بخشی از مسیر است. ثبتش کن، درسش را بگیر، ادامه بده.';
  static const quitSlipWhen = 'زمان لغزش';
  static const quitTriggerLabel = 'ماشه چه بود؟';
  static const quitTriggerNoteLabel = 'توضیح ماشه (اختیاری)';
  static const quitMoodLabel = 'حالت قبل از لغزش (۱ تا ۵)';
  static const quitLessonLabel = 'این بار چه یاد گرفتم؟';
  static const quitLessonHint = 'درس این لغزش را بنویس تا دفعه بعد یادت بماند.';
  static const quitMoneySpentLabel = 'پول صرف‌شده (تومان، اختیاری)';
  static const quitMinutesSpentLabel = 'دقیقه صرف‌شده (اختیاری)';
  static const quitSlipRecorded = 'لغزش ثبت شد. تاریخچه و رکوردت حفظ شده است.';
  static const quitUrgeRecorded = 'پیروزی ثبت شد — وسوسه را رد کردی.';
  static const quitEventsTitle = 'رویدادها';
  static const quitNoEvents = 'هنوز رویدادی ثبت نشده است.';
  static const quitSlipEvent = 'لغزش';
  static const quitUrgeEvent = 'وسوسه ردشده';
  static const quitRewardsTitle = 'پاداش‌ها';
  static const quitNoRewards = 'هنوز پاداشی تعریف نشده است.';
  static const quitAddReward = 'پاداش جدید';
  static const quitRewardTitleLabel = 'عنوان پاداش';
  static const quitRewardCostLabel = 'هزینه (تومان)';
  static const quitRewardPurchased = 'خریداری‌شده';
  static const quitRewardBuy = 'خریدم';
  static const quitRewardBought = 'پاداش خریداری شد.';
  static const quitDeleteTitle = 'این ترک حذف شود؟';
  static const quitDeleteBody =
      'ترک و همه رویدادها، پاداش‌ها و لاگ‌های مصرف آن حذف می‌شوند.';
  static const quitTriggerSummaryTitle = 'تحلیل ماشه‌ها';
  static const quitTriggerNotEnough =
      'برای تحلیل ماشه حداقل ۳ لغزش ثبت‌شده لازم است. تا اینجا داده کافی نیست.';
  static const quitTopTrigger = 'رایج‌ترین ماشه';
  static const quitNightSlips = 'لغزش‌های شبانه (۲۲ تا ۶ صبح)';
  static const quitAverageMood = 'میانگین حال قبل از لغزش';
  static const quitSlipsCount = 'تعداد لغزش‌ها';
  static const quitUrgesCount = 'وسوسه‌های ردشده';
  static const quitScreenTitle = 'مصرف صفحه (ثبت دستی)';
  static const quitScreenNote =
      'ردیابی خودکار در این نسخه نیست؛ هر روز مصرفت را خودت ثبت کن. ردیابی خودکار فقط با اجازه صریح تو در نسخه بعد می‌آید.';
  static const quitScreenPhoneLabel = 'دقیقه موبایل امروز';
  static const quitScreenSocialLabel = 'دقیقه سوشیال‌مدیا امروز';
  static const quitScreenOpensLabel = 'دفعات باز کردن گوشی';
  static const quitScreenSaved = 'مصرف امروز ثبت شد.';
  static const quitScreenLast7 = '۷ روز گذشته';
  static const quitScreenOverCap = 'روزهای بالای سقف';
  static const quitScreenNoLogs = 'هنوز مصرفی ثبت نشده است.';
  static const quitUrgePageTitle = 'وسوسه دارم';
  static const quitUrgeBreathNote =
      '۶۰ ثانیه نفس بکش. وسوسه موج است؛ می‌آید و می‌گذرد.';
  static const quitUrgeBreatheIn = 'دم';
  static const quitUrgeHold = 'نگه دار';
  static const quitUrgeBreatheOut = 'بازدم';
  static const quitUrgeDoInstead = 'به‌جاش این را انجام بده';
  static const quitUrgePassed = 'وسوسه گذشت — ثبت پیروزی';
  static const quitUrgeStillHere = 'هنوز وسوسه دارم';
  static const quitPinTitle = 'قفل PIN ماژول ترک عادت';
  static const quitPinSubtitle =
      'قفل فقط ماژول ترک عادت را می‌بندد، نه کل اپ را. PIN فقط به‌صورت هش ذخیره می‌شود؛ بعد از ۵ تلاش اشتباه، ۵ دقیقه قفل می‌ماند.';
  static const quitPinSet = 'تنظیم PIN';
  static const quitPinChange = 'تغییر PIN';
  static const quitPinRemove = 'حذف PIN';
  static const quitPinEnter = 'PIN چهاررقمی را وارد کن';
  static const quitPinNew = 'PIN جدید (۴ رقم)';
  static const quitPinConfirm = 'تکرار PIN جدید';
  static const quitPinMismatch = 'دو PIN یکی نیستند.';
  static const quitPinWrong = 'PIN اشتباه است.';
  static const quitPinLocked = 'قفل موقت — بعداً دوباره تلاش کن.';
  static const quitPinSetDone = 'PIN تنظیم شد.';
  static const quitPinRemoved = 'PIN حذف شد.';
  static const quitDiscreetTitle = 'حالت محتاطانه';
  static const quitDiscreetSubtitle = 'اسم ترک‌ها پنهان می‌مونه.';
  static const quitDeleteAllTitle = 'حذف همه داده ترک';
  static const quitDeleteAllSubtitle = 'برای همیشه؛ بقیهٔ اپ دست نمی‌خوره.';
  static const quitDeleteAllConfirmTitle = 'همه داده ترک پاک شود؟';
  static const quitDeleteAllConfirmBody =
      'این کار برگشت‌پذیر نیست. همه داده ماژول ترک عادت (شامل PIN) حذف می‌شود.';
  static const quitDeleteAllDone = 'همه داده ترک پاک شد.';
  static const quitDashboardTitle = 'ترک عادت';
  static const quitStatsEmpty = 'هنوز داده‌ای برای آمار نیست.';
  static const reportQuitSlips = 'لغزش‌های این هفته';
  static const reportQuitUrges = 'وسوسه‌های ردشده این هفته';
  static const reportQuitMilestones = 'مایل‌استون‌های این هفته';

  // --- Nutrition (تغذیه، زیرفاز ۵-الف) ---
  static const navNutrition = 'تغذیه';
  static const navFitness = 'ورزش';
  // Warm «تو» like the rest of the app (Track B tone sweep);
  // the medical meaning is unchanged.
  static const nutritionSafetyNote =
      'این برنامه جایگزین پزشک یا متخصص تغذیه نیست. اگه دیابت، بیماری کلیوی، بیماری قلبی، اختلال خوردن، بارداری یا شیردهی، یا هر بیماری دیگه‌ای داری، پیش از شروع هر رژیم با پزشک/متخصص تغذیه مشورت کن.';
  static const nutritionSectionToday = 'امروز';
  static const nutritionSectionWeightWater = 'وزن و آب';
  static const nutritionTodayKcal = 'کالری امروز';
  static const nutritionNoTarget =
      'هدف کالری تعیین نشده است؛ در تنظیمات تغذیه هدف دستی بگذار.';
  static const nutritionNoLogs = 'امروز هنوز غذایی ثبت نشده است.';
  static const nutritionNoLogsHint =
      'با دکمه «ثبت غذا» اولین وعده امروز را ثبت کن.';
  static const nutritionAddFood = 'ثبت غذا';
  static const nutritionSearchHint = 'نام غذا را جست‌وجو کن…';
  static const nutritionNoFoodFound = 'غذایی با این نام پیدا نشد.';
  static const nutritionAddCustomFood = 'غذای سفارشی';
  static const nutritionAmountLabel = 'مقدار (گرم)';
  static const nutritionAmountHint = 'مثلاً ۱۵۰';
  static const nutritionUnitLabel = 'واحد';
  static const nutritionUnitApproximate = 'تقریبی';
  static const nutritionMealLabel = 'وعده';
  static const nutritionTimeLabel = 'زمان خوردن';
  static const nutritionDateLabel = 'تاریخ';
  static const nutritionFoodLogged = 'غذا ثبت شد.';
  static const nutritionCustomFoodTitle = 'غذای سفارشی جدید';
  static const nutritionFoodNameLabel = 'نام غذا';
  static const nutritionFoodNameHint = 'مثلاً خورش مادربزرگ';
  static const nutritionCategoryLabel = 'دسته';
  static const nutritionKcalLabel = 'کالری به‌ازای ۱۰۰ گرم';
  static const nutritionProteinLabel = 'پروتئین به‌ازای ۱۰۰ گرم (گرم)';
  static const nutritionCarbsLabel = 'کربوهیدرات به‌ازای ۱۰۰ گرم (گرم)';
  static const nutritionFatLabel = 'چربی به‌ازای ۱۰۰ گرم (گرم)';
  static const nutritionFiberLabel = 'فیبر به‌ازای ۱۰۰ گرم (گرم، اختیاری)';
  static const nutritionPieceLabel = 'وزن هر عدد (گرم، اختیاری)';
  static const nutritionCustomFoodSaved = 'غذای سفارشی ذخیره شد.';
  static const nutritionCustomFoodNote =
      'غذای سفارشی با برچسب «سفارشی» مشخص می‌شود و فقط خودت می‌توانی آن را حذف کنی.';
  static const nutritionEstimatedLabel = 'تخمینی';
  static const nutritionCustomLabel = 'سفارشی';
  static const nutritionSeededLabel = 'پایگاه';
  static const nutritionDeleteFoodTitle = 'این غذا حذف شود؟';
  static const nutritionDeleteFoodBody =
      'فقط غذاهای سفارشی قابل حذف‌اند؛ ثبت‌های غذایی که با این غذا کرده‌ای، با نامشان باقی می‌مانند.';
  static const nutritionDeleteLogTitle = 'این ثبت حذف شود؟';
  static const nutritionDeleteLogBody = 'این ثبت غذا از امروز حذف می‌شود.';
  static const nutritionWeightTitle = 'وزن';
  static const nutritionWeightLog = 'ثبت وزن';
  static const nutritionWeightLabel = 'وزن (کیلوگرم)';
  static const nutritionWeightHint = 'مثلاً ۷۸٫۵';
  static const nutritionWeightLogged = 'وزن ثبت شد.';
  static const nutritionNoWeight = 'هنوز وزنی ثبت نشده است.';
  static const nutritionTrend7 = 'روند ۷ روزه';
  static const nutritionWeightChangeWeek = 'تغییر نسبت به هفته قبل';
  static const nutritionWaterTitle = 'آب';
  static const nutritionWaterToday = 'آب امروز';
  static const nutritionWaterAdd = 'افزودن آب';
  static const nutritionWaterGlass = '+۱ لیوان (۲۵۰ میلی‌لیتر)';
  static const nutritionWaterCustomLabel = 'مقدار (میلی‌لیتر)';
  static const nutritionWaterTargetNote =
      'هدف پیش‌فرض ۲٬۰۰۰ میلی‌لیتر است؛ می‌توانی آن را تغییر دهی.';
  static const nutritionWaterLogged = 'آب ثبت شد.';
  static const nutritionTargetsTitle = 'هدف‌های دستی تغذیه';
  static const nutritionTargetsSubtitle =
      'هدف کالری و ماکرو را خودت تعیین می‌کنی؛ برنامه‌ریز هوشمند در زیرفاز بعد می‌آید.';
  static const nutritionTargetKcalLabel = 'هدف کالری روزانه';
  static const nutritionTargetProteinLabel = 'هدف پروتئین روزانه (گرم)';
  static const nutritionTargetCarbsLabel = 'هدف کربوهیدرات روزانه (گرم)';
  static const nutritionTargetFatLabel = 'هدف چربی روزانه (گرم)';
  static const nutritionTargetWaterLabel = 'هدف آب روزانه (میلی‌لیتر)';
  static const nutritionTargetsSaved = 'هدف‌ها ذخیره شد.';
  static const nutritionFoodCount = 'غذا در پایگاه';
  static const nutritionDashboardTitle = 'تغذیه امروز';

  static const profileTitle = 'ویرایش پروفایل';
  static const profileSubtitle =
      'این اطلاعات فقط روی همین دستگاه ذخیره می‌شوند و به هیچ سروری ارسال نمی‌شوند.';
  static const displayName = 'نام نمایشی';
  static const displayNameHint = 'مثلاً محمدرضا';
  static const wakeTime = 'ساعت بیداری';
  static const sleepTime = 'ساعت خواب';
  static const save = 'ذخیره';
  static const savedMessage = 'ذخیره شد.';
  static const nameEmptyError = 'نام نمی‌تواند خالی باشد.';
  static const sameTimeError = 'ساعت بیداری و خواب نمی‌توانند یکی باشند.';

  // --- Fitness (ورزش، زیرفاز ۶-الف) ---
  // Short segment labels: four across the hero pill at 390dp
  // must not ellipsize (v8 audit).
  static const fitnessToday = 'امروز';
  static const fitnessLibrary = 'حرکت‌ها';
  static const fitnessRoutines = 'روتین‌ها';
  static const fitnessHistory = 'تاریخچه';
  static const fitnessSearchHint = 'جستجوی حرکت…';
  static const fitnessMuscleLabel = 'عضله';
  static const fitnessEquipmentLabel = 'تجهیزات';
  static const fitnessLevelLabel = 'سطح';
  static const fitnessTypeLabel = 'نوع';
  static const fitnessStepsTitle = 'اجرا';
  static const fitnessFormTipsTitle = 'نکات فرم';
  static const fitnessMistakesTitle = 'اشتباه‌های رایج';
  static const fitnessNoExercises = 'حرکتی پیدا نشد.';
  static const fitnessExerciseCount = 'حرکت در بانک';
  static const fitnessStartSession = 'شروع تمرین';
  static const fitnessQuickStart = 'شروع سریع';
  static const fitnessNoRoutine = 'هنوز روتینی انتخاب نکرده‌ای.';
  static const fitnessChooseRoutine = 'انتخاب روتین';
  static const fitnessActiveRoutine = 'روتین فعال';
  static const fitnessSetActive = 'فعال‌کردن';
  static const fitnessNewRoutine = 'روتین جدید';
  static const fitnessRoutineNameLabel = 'نام روتین';
  static const fitnessRoutineNameHint = 'مثلاً فول‌بادی A';
  static const fitnessSessionA = 'جلسه A';
  static const fitnessSessionB = 'جلسه B';
  static const fitnessWarmupTitle = 'گرم‌کردن';
  static const fitnessWarmupBody =
      '۵ دقیقه حرکت سبک + ۱–۲ ست سبک از اولین حرکت. کشش ایستا قبل از تمرین توصیه نمی‌شود.';
  static const fitnessCooldownTitle = 'سردکردن (اختیاری)';
  static const fitnessCooldownBody = '۵ دقیقه حرکت سبک + کشش ایستا.';
  static const fitnessRestTitle = 'استراحت';
  static const fitnessRestSkip = 'رد کردن';
  static const fitnessLogSet = 'ثبت ست';
  static const fitnessWeightLabel = 'وزن (کیلوگرم)';
  static const fitnessRepsLabel = 'تکرار';
  static const fitnessRpeLabel = 'سختی (۱–۱۰، اختیاری)';
  static const fitnessWarmupSet = 'ست گرم‌کردن';
  static const fitnessLastTime = 'دفعه قبل';
  static const fitnessNoLastTime = 'اولین بار';
  static const fitnessFinishSession = 'پایان تمرین';
  static const fitnessSessionSummary = 'خلاصه جلسه';
  static const fitnessDuration = 'مدت';
  static const fitnessVolume = 'حجم کل';
  static const fitnessNewPr = 'رکورد جدید!';
  static const fitnessFeedbackEasy = 'آسان';
  static const fitnessFeedbackOk = 'مناسب';
  static const fitnessFeedbackHard = 'سخت';
  static const fitnessFeedbackQuestion = 'جلسه چطور بود؟';
  static const fitnessStreakLabel = 'روز پشت سر هم';
  static const fitnessNoSessions = 'هنوز جلسه‌ای ثبت نشده است.';
  static const fitnessDeleteSessionTitle = 'این جلسه حذف شود؟';
  static const fitnessDeleteSessionBody = 'جلسه و ست‌های آن حذف می‌شوند.';
  static const fitnessPrTitle = 'رکوردهای شخصی';
  static const fitnessNoPr = 'هنوز رکوردی ثبت نشده است.';
  static const fitnessOneRm = '۱RM تخمینی';
  static const fitnessKg = 'کیلوگرم';
  static const fitnessSetsLabel = 'ست';
  static const fitnessRepsShort = 'تکرار';
  static const fitnessRestShort = 'استراحت';
  static const fitnessTemplateLabel = 'قالب آماده';
  static const fitnessCustomRoutineLabel = 'روتین شخصی';
  static const fitnessNoRoutineItems = 'هنوز حرکتی انتخاب نشده است.';
  static const fitnessAddExercise = 'افزودن حرکت';
  static const fitnessRoutineSaved = 'روتین ذخیره شد.';
  static const fitnessSessionFinished = 'تمرین تمام شد.';
  static const fitnessMinutesShort = 'دقیقه';
  static const fitnessSecondsShort = 'ثانیه';
  static const fitnessMedicalNote =
      'این برنامه اطلاعات عمومی تناسب‌اندام است، نه توصیه پزشکی و نه جایگزین مربی حضوری.';
  static const fitnessStartLight =
      'با وزنه‌ای شروع کن که ۱۰–۱۲ تکرار با فرم درست ممکن باشد.';
  // PAR-Q screening (§0): 6 yes/no questions before the first program.
  static const fitnessParqTitle = 'غربالگری سلامت (PAR-Q)';
  static const fitnessParqSubtitle =
      'قبل از اولین برنامه، این سؤال‌ها را صادقانه جواب بده. این غربالگری جای معاینه پزشک را نمی‌گیرد.';
  static const fitnessParqQ1 = 'هنگام فعالیت بدنی، درد قفسه سینه داشته‌ای؟';
  static const fitnessParqQ2 = 'سرگیجه داشته‌ای یا غش کرده‌ای؟';
  static const fitnessParqQ3 = 'درد مفصل یا آسیب فعلی داری؟';
  static const fitnessParqQ4 = 'بیماری قلبی یا فشار خون داری؟';
  static const fitnessParqQ5 = 'باردار هستی؟';
  static const fitnessParqQ6 = 'در ۶ ماه اخیر عمل جراحی داشته‌ای؟';
  static const fitnessParqYesWarning =
      'به یکی از سؤال‌ها «بله» جواب دادی. قبل از شروع برنامه، با پزشک مشورت کن و بعد تأیید کن که مشورت کرده‌ای.';
  static const fitnessParqConsultedLabel = 'با پزشک مشورت کرده‌ام.';
  static const fitnessParqStart = 'شروع برنامه';
  static const fitnessParqAllNo =
      'به همه سؤال‌ها «خیر» جواب دادی — می‌توانی برنامه را شروع کنی.';
  static const fitnessStopRulesTitle = 'قوانین توقف';
  static const fitnessStopRulesBody =
      'درد تیز مفصل، درد قفسه سینه، سرگیجه یا تنگی نفس غیرعادی = تمرین را متوقف کن و به پزشک مراجعه کن.';

  // --- Focus (تمرکز / پومودورو، زیرفاز ۶-الف) ---
  static const navFocus = 'تمرکز';
  static const focusTimer = 'تایمر';
  static const focusStats = 'آمار';
  static const focusHistory = 'تاریخچه';
  static const focusSettings = 'تنظیمات';
  static const focusModePomodoro = 'پومودورو';
  static const focusModeFlow = 'جریان';
  static const focusPhaseFocus = 'تمرکز';
  static const focusPhaseShortBreak = 'استراحت کوتاه';
  static const focusPhaseLongBreak = 'استراحت بلند';
  static const focusPhaseFlow = 'جریان';
  static const focusCycleLabel = 'جلسه';
  static const focusCycleOf = 'از';
  static const focusFlowBudgetLabel = 'بودجه استراحت';
  static const focusMinutesShort = 'دقیقه';
  static const focusStart = 'شروع پومودورو';
  static const focusStartFlow = 'شروع جریان';
  static const focusStartBreak = 'شروع استراحت';
  static const focusStartLongBreak = 'شروع استراحت بلند';
  static const focusSkipBreak = 'رد استراحت';
  static const focusPause = 'مکث';
  static const focusResume = 'ادامه';
  static const focusSkipPhase = 'رد مرحله';
  static const focusAddFiveMinutes = '+۵ دقیقه';
  static const focusTakeBreak = 'استراحت';
  static const focusFinishEarly = 'پایان زودهنگام';
  static const focusFinishEarlyTitle = 'پایان زودهنگام جلسه؟';
  static const focusFinishEarlyBody =
      'دقیقه‌های واقعی تمرکز ثبت می‌شوند و جلسه «نیمه‌تمام» محسوب می‌شود.';
  static const focusToday = 'پومودورو امروز';
  static const focusSessionsUnit = 'جلسه';
  static const focusSessionsDone = 'جلسه‌های کامل‌شده:';
  static const focusStreakLabel = 'روز پشت سر هم';
  static const focusDailyGoal = 'هدف روزانه:';
  static const focusHonestyNote = 'پومودورو تکنیک مدیریت زمانه، نه درمان.';
  static const focusWebAlarmNote =
      'روی وب، زنگ پایان جلسه فقط وقتی تب باز است کار می‌کند؛ اعلان زمان‌بندی‌شده سیستم روی وب وجود ندارد.';
  static const focusPickTask = 'انتخاب وظیفه';
  static const focusPickTaskTitle = 'انتخاب وظیفه';
  static const focusPickTaskSubtitle =
      'جلسه پومودورو به کدام وظیفه وصل شود؟ می‌توانی بدون وظیفه هم تمرکز کنی.';
  static const focusNoTask = 'بدون وظیفه';
  static const focusNoOpenTasks = 'وظیفه بازی نیست — اول یک وظیفه بساز.';
  static const focusTaskEstimateDone = 'تخمین این وظیفه کامل شده است.';
  static const focusEstimatedFinish = 'پایان حدودی:';
  static const focusWeekTotal = 'مجموع دقیقه این هفته';
  static const focusBestDay = 'بهترین روز (دقیقه)';
  static const focusLast7Days = '۷ روز گذشته';
  static const focusNoSessions = 'هنوز جلسه‌ای ثبت نشده است.';
  static const focusDaysUnit = 'روز';
  static const focusTypeFocus = 'تمرکز';
  static const focusTypeBreak = 'استراحت';
  static const focusTypeFlow = 'جریان';
  static const focusStatusComplete = 'کامل';
  static const focusStatusPartial = 'نیمه‌تمام';
  static const focusStatusSkipped = 'ردشده';
  static const focusStatusRunning = 'در حال اجرا';
  static const focusStatusPaused = 'متوقف';
  static const focusPlanned = 'برنامه';
  static const focusReal = 'واقعی';
  static const focusDeleteSessionTitle = 'این جلسه حذف شود؟';
  static const focusDeleteSessionBody = 'این جلسه پومودورو حذف می‌شود.';
  static const focusSettingFocusMinutes = 'جلسه (دقیقه)';
  static const focusSettingShortBreak = 'استراحت کوتاه (دقیقه)';
  static const focusSettingLongBreak = 'استراحت بلند (دقیقه)';
  static const focusSettingSessionsBeforeLong = 'جلسه تا استراحت بلند';
  static const focusSettingDailyGoal = 'هدف روزانه (جلسه)';
  static const focusSettingAutoStartBreak = 'شروع خودکار استراحت';
  static const focusSettingAutoStartFocus = 'شروع خودکار جلسهٔ بعدی';
  // Platform-split (Track B): see notificationsSubtitle.
  static const focusSettingsNote =
      'زنگ پایان جلسه با اعلان سیستم کار می‌کنه. تایمر در پس‌زمینه دقیق نیست — منبع حقیقت ساعت دیواریه.';
  static const focusSettingsNoteWeb =
      'زنگ پایان جلسه روی وب فقط وقتی تب بازه کار می‌کنه. تایمر در پس‌زمینه دقیق نیست — منبع حقیقت ساعت دیواریه.';
}
