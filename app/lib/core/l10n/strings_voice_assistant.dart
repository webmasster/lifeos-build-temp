import 'app_locale.dart';

/// Voice-planning + text-assistant strings (Task C migration).
///
/// Display copy only: the Persian voice-plan parser, title
/// rewriter, quick-add grammar and assistant intent triggers
/// stay Persian NLP logic and are untouched; stored values
/// never change. Templates may carry `{name}`, `{call}`, `{n}`
/// style placeholders filled by the caller.
extension VoiceAssistantStrings on AppStrings {
  String get vaVoicePlanButton => _va(language, 'vaVoicePlanButton');
  String get vaVoicePlanTitle => _va(language, 'vaVoicePlanTitle');
  String get vaRationaleTitle => _va(language, 'vaRationaleTitle');
  String get vaRationaleBody => _va(language, 'vaRationaleBody');
  String get vaPrivacy => _va(language, 'vaPrivacy');
  String get vaStart => _va(language, 'vaStart');
  String get vaTypeInstead => _va(language, 'vaTypeInstead');
  String get vaListening => _va(language, 'vaListening');
  String get vaReconnecting => _va(language, 'vaReconnecting');
  String get vaListeningHint => _va(language, 'vaListeningHint');
  String get vaPaused => _va(language, 'vaPaused');
  String get vaPausedHint => _va(language, 'vaPausedHint');
  String get vaReviewArrange => _va(language, 'vaReviewArrange');
  String get vaPause => _va(language, 'vaPause');
  String get vaResume => _va(language, 'vaResume');
  String get vaEditText => _va(language, 'vaEditText');
  String get vaNothingYet => _va(language, 'vaNothingYet');
  String get vaHeardText => _va(language, 'vaHeardText');
  String get vaCopyHeard => _va(language, 'vaCopyHeard');
  String get vaCopied => _va(language, 'vaCopied');
  String get vaReviewTitle => _va(language, 'vaReviewTitle');
  String get vaReviewHint => _va(language, 'vaReviewHint');
  String get vaSaidPrefix => _va(language, 'vaSaidPrefix');
  String get vaSaveAll => _va(language, 'vaSaveAll');
  String get vaAllDay => _va(language, 'vaAllDay');
  String get vaDeleteItem => _va(language, 'vaDeleteItem');
  String get vaEditDay => _va(language, 'vaEditDay');
  String get vaEditTime => _va(language, 'vaEditTime');
  String get vaOverlap => _va(language, 'vaOverlap');
  String get vaRecurrenceNote => _va(language, 'vaRecurrenceNote');
  String get vaEmptyTitleHint => _va(language, 'vaEmptyTitleHint');
  String get vaSaved => _va(language, 'vaSaved');
  String get vaSaveError => _va(language, 'vaSaveError');
  String get vaTypeTitle => _va(language, 'vaTypeTitle');
  String get vaTypeHint => _va(language, 'vaTypeHint');
  String get vaTypeSubmit => _va(language, 'vaTypeSubmit');
  String get vaEmpty => _va(language, 'vaEmpty');
  String get vaRetry => _va(language, 'vaRetry');
  String get vaPermissionTitle => _va(language, 'vaPermissionTitle');
  String get vaPermissionBody => _va(language, 'vaPermissionBody');
  String get vaUnavailableTitle => _va(language, 'vaUnavailableTitle');
  String get vaUnavailableBody => _va(language, 'vaUnavailableBody');
  String get vaErrorTitle => _va(language, 'vaErrorTitle');
  String get vaErrorBody => _va(language, 'vaErrorBody');
  String get vaBack => _va(language, 'vaBack');
  String get vaAgain => _va(language, 'vaAgain');
  String get vaAddItem => _va(language, 'vaAddItem');
  String get vaBackToText => _va(language, 'vaBackToText');
  String get vaSpeakMore => _va(language, 'vaSpeakMore');
  String get vaArranging => _va(language, 'vaArranging');
  String get vaTaskTitleHint => _va(language, 'vaTaskTitleHint');
  String get vaMinutes => _va(language, 'vaMinutes');
  String get vaToday => _va(language, 'vaToday');
  String get vaTomorrow => _va(language, 'vaTomorrow');
  String get vaDayAfterTomorrow => _va(language, 'vaDayAfterTomorrow');
  String get vaRecurrenceDaily => _va(language, 'vaRecurrenceDaily');
  String get vaRecurrenceWeekly => _va(language, 'vaRecurrenceWeekly');
  String get vaRecurrenceMonthly => _va(language, 'vaRecurrenceMonthly');
  String get vaRecurrenceYearly => _va(language, 'vaRecurrenceYearly');
  String get vaRecurrenceEvenDays => _va(language, 'vaRecurrenceEvenDays');
  String get vaRecurrenceOddDays => _va(language, 'vaRecurrenceOddDays');
  String get vaRecurrenceEveryOtherDay =>
      _va(language, 'vaRecurrenceEveryOtherDay');
  String get vaRecurrenceEveryWeekday =>
      _va(language, 'vaRecurrenceEveryWeekday');
  String get vaReasonNoDayTime => _va(language, 'vaReasonNoDayTime');
  String get vaReasonOnlyDay => _va(language, 'vaReasonOnlyDay');
  String get vaReasonCompleteTitle => _va(language, 'vaReasonCompleteTitle');
  String get vaReasonCheckTime => _va(language, 'vaReasonCheckTime');
  String get vaReasonPastTime => _va(language, 'vaReasonPastTime');
  String get vaReasonPastDay => _va(language, 'vaReasonPastDay');
  String get vaReasonFarDate => _va(language, 'vaReasonFarDate');
  String get vaDemoSeed => _va(language, 'vaDemoSeed');
  String get vaAssistantName => _va(language, 'vaAssistantName');
  String get vaAssistantSemantic => _va(language, 'vaAssistantSemantic');
  String get vaGreetingNightOwl => _va(language, 'vaGreetingNightOwl');
  String get vaGreetingMorning => _va(language, 'vaGreetingMorning');
  String get vaGreetingDay => _va(language, 'vaGreetingDay');
  String get vaGreetingEvening => _va(language, 'vaGreetingEvening');
  String get vaGreetingNight => _va(language, 'vaGreetingNight');
  String get vaOnlineReply => _va(language, 'vaOnlineReply');
  String get vaThinking => _va(language, 'vaThinking');
  String get vaAskHint => _va(language, 'vaAskHint');
  String get vaSend => _va(language, 'vaSend');
  String get vaOnlineNote => _va(language, 'vaOnlineNote');
  String get vaVoicePlanHint => _va(language, 'vaVoicePlanHint');
  String get vaCoachLabel => _va(language, 'vaCoachLabel');
  String get vaCoachHint => _va(language, 'vaCoachHint');
  String get vaSettingsSubtitle => _va(language, 'vaSettingsSubtitle');
  String get vaBrainEmpty => _va(language, 'vaBrainEmpty');
  String get vaNameCaptured => _va(language, 'vaNameCaptured');
  String get vaSystemPrompt => _va(language, 'vaSystemPrompt');
  String get vaSystemPromptUser => _va(language, 'vaSystemPromptUser');
  String get vaSystemPromptSummary => _va(language, 'vaSystemPromptSummary');
  String get vaSummarySeparator => _va(language, 'vaSummarySeparator');
  String get vaSummaryOpenTasks => _va(language, 'vaSummaryOpenTasks');
  String get vaSummaryDoneToday => _va(language, 'vaSummaryDoneToday');
  String get vaSummaryHabits => _va(language, 'vaSummaryHabits');
  String get vaSummaryBestStreak => _va(language, 'vaSummaryBestStreak');
  String get vaSummaryGoals => _va(language, 'vaSummaryGoals');
  String get vaStatusNotLoaded => _va(language, 'vaStatusNotLoaded');
  String get vaStatusNoOpenTasks => _va(language, 'vaStatusNoOpenTasks');
  String get vaStatusOpenTasks => _va(language, 'vaStatusOpenTasks');
  String get vaStatusDoneSuffix => _va(language, 'vaStatusDoneSuffix');
  String get vaStatusHabitsAllDone => _va(language, 'vaStatusHabitsAllDone');
  String get vaStatusHabitsProgress => _va(language, 'vaStatusHabitsProgress');
  String get vaStatusBestStreak => _va(language, 'vaStatusBestStreak');
  String get vaStatusGoals => _va(language, 'vaStatusGoals');
  String get vaStatusGoalsCompleteSuffix =>
      _va(language, 'vaStatusGoalsCompleteSuffix');
  String get vaStatusStartQuestion => _va(language, 'vaStatusStartQuestion');
  String get vaStatusMore => _va(language, 'vaStatusMore');
  String get vaAnswerGreeting => _va(language, 'vaAnswerGreeting');
  String get vaAnswerIdentity => _va(language, 'vaAnswerIdentity');
  String get vaAnswerIdentityMore => _va(language, 'vaAnswerIdentityMore');
  String get vaAnswerVoicePlanning => _va(language, 'vaAnswerVoicePlanning');
  String get vaAnswerVoicePlanningMore =>
      _va(language, 'vaAnswerVoicePlanningMore');
  String get vaAnswerTasks => _va(language, 'vaAnswerTasks');
  String get vaAnswerTasksMore => _va(language, 'vaAnswerTasksMore');
  String get vaAnswerHabits => _va(language, 'vaAnswerHabits');
  String get vaAnswerHabitsMore => _va(language, 'vaAnswerHabitsMore');
  String get vaAnswerFocus => _va(language, 'vaAnswerFocus');
  String get vaAnswerFocusMore => _va(language, 'vaAnswerFocusMore');
  String get vaAnswerHealth => _va(language, 'vaAnswerHealth');
  String get vaAnswerHealthMore => _va(language, 'vaAnswerHealthMore');
  String get vaAnswerGoals => _va(language, 'vaAnswerGoals');
  String get vaAnswerGoalsMore => _va(language, 'vaAnswerGoalsMore');
  String get vaAnswerLearning => _va(language, 'vaAnswerLearning');
  String get vaAnswerLearningMore => _va(language, 'vaAnswerLearningMore');
  String get vaAnswerCoach => _va(language, 'vaAnswerCoach');
  String get vaAnswerCoachMore => _va(language, 'vaAnswerCoachMore');
  String get vaAnswerGoogle => _va(language, 'vaAnswerGoogle');
  String get vaAnswerGoogleMore => _va(language, 'vaAnswerGoogleMore');
  String get vaAnswerPremium => _va(language, 'vaAnswerPremium');
  String get vaAnswerPremiumMore => _va(language, 'vaAnswerPremiumMore');
  String get vaAnswerCharacter => _va(language, 'vaAnswerCharacter');
  String get vaAnswerPlanning => _va(language, 'vaAnswerPlanning');
  String get vaAnswerPlanningMore => _va(language, 'vaAnswerPlanningMore');
  String get vaAnswerCoaching => _va(language, 'vaAnswerCoaching');
  String get vaAnswerCoachingMore => _va(language, 'vaAnswerCoachingMore');
  String get vaAnswerMotivation => _va(language, 'vaAnswerMotivation');
  String get vaAnswerMood => _va(language, 'vaAnswerMood');
  String get vaAnswerMoodMore => _va(language, 'vaAnswerMoodMore');
  String get vaAnswerSmallTalk => _va(language, 'vaAnswerSmallTalk');
  String get vaAnswerThanks => _va(language, 'vaAnswerThanks');
  String get vaAnswerBye => _va(language, 'vaAnswerBye');
  String get vaAnswerFallback => _va(language, 'vaAnswerFallback');
  String get vaAnswerNoMore => _va(language, 'vaAnswerNoMore');
}

String _va(AppLanguage l, String k) => _t[k]?[l] ?? _t[k]?[AppLanguage.en] ?? k;

const _t = <String, Map<AppLanguage, String>>{
  'vaVoicePlanButton': {
    AppLanguage.fa: 'برنامه‌ریزی با صدا',
    AppLanguage.en: 'Plan by voice',
    AppLanguage.ar: 'التخطيط بالصوت',
    AppLanguage.es: 'Planificar con la voz',
    AppLanguage.de: 'Mit Stimme planen',
    AppLanguage.fr: 'Planifier à la voix',
  },
  'vaVoicePlanTitle': {
    AppLanguage.fa: 'برنامه‌ریزی با صدا',
    AppLanguage.en: 'Plan by voice',
    AppLanguage.ar: 'التخطيط بالصوت',
    AppLanguage.es: 'Planificar con la voz',
    AppLanguage.de: 'Mit Stimme planen',
    AppLanguage.fr: 'Planifier à la voix',
  },
  'vaRationaleTitle': {
    AppLanguage.fa: 'برنامه‌ت رو بگو، من می‌چینمش',
    AppLanguage.en: 'Say your plan, I will arrange it',
    AppLanguage.ar: 'قل خطتك وسأرتّبها لك',
    AppLanguage.es: 'Di tu plan y yo lo ordeno',
    AppLanguage.de: 'Sag deinen Plan, ich ordne ihn',
    AppLanguage.fr: 'Dis ton plan, je l’organise',
  },
  'vaRationaleBody': {
    AppLanguage.fa:
        'پشت سر هم بگو چی تو ذهنته؛ با روز و ساعتش. مثلاً: «فردا ساعت هشت صبح بیدار بشم، ساعت نه و نیم کلاس دارم، دوشنبه جلسه دارم». تا یک ماه جلوتر رو هم می‌تونی بگی. آخرش همه رو با هم بررسی می‌کنی و فقط وقتی خودت تأیید کردی ثبت می‌شن.',
    AppLanguage.en:
        'Say everything on your mind, one thing after another, with its day and time. For example: “Tomorrow at eight in the morning I wake up, at nine thirty I have class, on Monday I have a meeting.” You can plan up to a month ahead. At the end you review it all together, and it is saved only when you confirm.',
    AppLanguage.ar:
        'قل كل ما في ذهنك واحدًا تلو الآخر، مع اليوم والساعة. مثلًا: «غدًا أستيقظ في الثامنة صباحًا، وفي التاسعة والنصف عندي درس، ويوم الاثنين عندي اجتماع». يمكنك التخطيط حتى شهر مقدمًا. وفي النهاية تراجع كل شيء معًا، ولا يُحفظ إلا عندما تؤكّد بنفسك.',
    AppLanguage.es:
        'Di todo lo que tienes en mente, una cosa tras otra, con su día y su hora. Por ejemplo: «Mañana me levanto a las ocho, a las nueve y media tengo clase y el lunes tengo una reunión». Puedes planificar hasta un mes por delante. Al final lo revisas todo junto y solo se guarda cuando tú lo confirmas.',
    AppLanguage.de:
        'Sag alles, was du im Kopf hast, eins nach dem anderen, mit Tag und Uhrzeit. Zum Beispiel: „Morgen stehe ich um acht Uhr auf, um halb zehn habe ich Unterricht, am Montag habe ich ein Meeting.“ Du kannst bis zu einem Monat im Voraus planen. Am Ende prüfst du alles zusammen, und gespeichert wird erst, wenn du bestätigst.',
    AppLanguage.fr:
        'Dis tout ce que tu as en tête, l’un après l’autre, avec le jour et l’heure. Par exemple : « Demain je me lève à huit heures, à neuf heures et demie j’ai cours, lundi j’ai une réunion. » Tu peux planifier jusqu’à un mois à l’avance. À la fin, tu relis tout ensemble et rien n’est enregistré avant ta confirmation.',
  },
  'vaPrivacy': {
    AppLanguage.fa:
        'برای شنیدن صدات، از سرویس تشخیص گفتار خود گوشی استفاده می‌کنم (معمولاً سرویس گوگل؛ بسته به تنظیمات گوشی‌ت ممکنه صدا برای تبدیل به متن به سرور اون سرویس بره). متن حرف‌هات فقط همین‌جا توی برنامه می‌مونه و تا وقتی تأیید نکنی، هیچی ذخیره نمی‌شه.',
    AppLanguage.en:
        'To hear you, I use your phone’s own speech-recognition service (usually Google’s; depending on your phone’s settings, audio may go to that service’s server to become text). The transcript stays right here in the app, and nothing is saved until you confirm.',
    AppLanguage.ar:
        'لسماعك أستخدم خدمة التعرّف على الكلام في هاتفك نفسه (عادةً خدمة غوغل؛ وبحسب إعدادات هاتفك قد يذهب الصوت إلى خادم تلك الخدمة ليتحوّل إلى نص). يبقى نص كلامك هنا في التطبيق فقط، ولا يُحفظ شيء حتى تؤكّد.',
    AppLanguage.es:
        'Para escucharte uso el servicio de reconocimiento de voz de tu propio teléfono (normalmente el de Google; según los ajustes de tu teléfono, el audio puede ir al servidor de ese servicio para convertirse en texto). La transcripción se queda aquí en la app y no se guarda nada hasta que confirmes.',
    AppLanguage.de:
        'Um dich zu hören, nutze ich den Spracherkennungsdienst deines Telefons (meist den von Google; je nach Telefoneinstellungen kann die Stimme zur Umwandlung in Text an dessen Server gehen). Die Abschrift bleibt hier in der App, und nichts wird gespeichert, bis du bestätigst.',
    AppLanguage.fr:
        'Pour t’écouter, j’utilise le service de reconnaissance vocale de ton téléphone (souvent celui de Google ; selon les réglages de ton téléphone, la voix peut aller sur le serveur de ce service pour devenir du texte). La transcription reste ici dans l’app et rien n’est enregistré avant ta confirmation.',
  },
  'vaStart': {
    AppLanguage.fa: 'شروع کن، گوش می‌دم',
    AppLanguage.en: 'Start, I am listening',
    AppLanguage.ar: 'ابدأ، أنا أستمع',
    AppLanguage.es: 'Empieza, te escucho',
    AppLanguage.de: 'Los, ich höre zu',
    AppLanguage.fr: 'Commence, je t’écoute',
  },
  'vaTypeInstead': {
    AppLanguage.fa: 'به‌جاش تایپ می‌کنم',
    AppLanguage.en: 'I will type instead',
    AppLanguage.ar: 'سأكتب بدلًا من ذلك',
    AppLanguage.es: 'Mejor lo escribo',
    AppLanguage.de: 'Ich tippe stattdessen',
    AppLanguage.fr: 'Je préfère écrire',
  },
  'vaListening': {
    AppLanguage.fa: 'دارم گوش می‌دم…',
    AppLanguage.en: 'I am listening…',
    AppLanguage.ar: 'أنا أستمع…',
    AppLanguage.es: 'Te estoy escuchando…',
    AppLanguage.de: 'Ich höre zu…',
    AppLanguage.fr: 'Je t’écoute…',
  },
  'vaReconnecting': {
    AppLanguage.fa: 'در حال اتصال…',
    AppLanguage.en: 'Connecting…',
    AppLanguage.ar: 'جارٍ الاتصال…',
    AppLanguage.es: 'Conectando…',
    AppLanguage.de: 'Verbinden…',
    AppLanguage.fr: 'Connexion…',
  },
  'vaListeningHint': {
    AppLanguage.fa:
        'حرف‌هات همین‌جا تایپ می‌شن؛ هر وقت تموم شد «بررسی و چیدن» رو بزن.',
    AppLanguage.en:
        'Your words are typed right here; when you are done, tap “Review & arrange”.',
    AppLanguage.ar:
        'تُكتب كلماتك هنا مباشرة؛ وعندما تنتهي اضغط «مراجعة وترتيب».',
    AppLanguage.es:
        'Tus palabras se escriben aquí mismo; cuando termines, toca «Revisar y ordenar».',
    AppLanguage.de:
        'Deine Worte werden hier getippt; wenn du fertig bist, tippe auf „Prüfen & ordnen“.',
    AppLanguage.fr:
        'Tes mots s’écrivent ici même ; quand tu as fini, touche « Relire et organiser ».',
  },
  'vaPaused': {
    AppLanguage.fa: 'مکث کردم',
    AppLanguage.en: 'Paused',
    AppLanguage.ar: 'توقّفت مؤقتًا',
    AppLanguage.es: 'En pausa',
    AppLanguage.de: 'Pausiert',
    AppLanguage.fr: 'En pause',
  },
  'vaPausedHint': {
    AppLanguage.fa:
        'متنت سر جاشه. ادامه بده، ویرایشش کن، یا بررسی و چیدن رو بزن.',
    AppLanguage.en:
        'Your text is kept. Continue, edit it, or tap Review & arrange.',
    AppLanguage.ar: 'نصك محفوظ في مكانه. تابع أو عدّله أو اضغط مراجعة وترتيب.',
    AppLanguage.es:
        'Tu texto se conserva. Continúa, edítalo o toca Revisar y ordenar.',
    AppLanguage.de:
        'Dein Text bleibt. Sprich weiter, bearbeite ihn oder tippe auf Prüfen & ordnen.',
    AppLanguage.fr:
        'Ton texte est conservé. Continue, modifie-le ou touche Relire et organiser.',
  },
  'vaReviewArrange': {
    AppLanguage.fa: 'بررسی و چیدن',
    AppLanguage.en: 'Review & arrange',
    AppLanguage.ar: 'مراجعة وترتيب',
    AppLanguage.es: 'Revisar y ordenar',
    AppLanguage.de: 'Prüfen & ordnen',
    AppLanguage.fr: 'Relire et organiser',
  },
  'vaPause': {
    AppLanguage.fa: 'مکث',
    AppLanguage.en: 'Pause',
    AppLanguage.ar: 'إيقاف مؤقت',
    AppLanguage.es: 'Pausa',
    AppLanguage.de: 'Pause',
    AppLanguage.fr: 'Pause',
  },
  'vaResume': {
    AppLanguage.fa: 'ادامه صحبت',
    AppLanguage.en: 'Keep talking',
    AppLanguage.ar: 'متابعة الكلام',
    AppLanguage.es: 'Seguir hablando',
    AppLanguage.de: 'Weiter sprechen',
    AppLanguage.fr: 'Continuer à parler',
  },
  'vaEditText': {
    AppLanguage.fa: 'ویرایش متن',
    AppLanguage.en: 'Edit text',
    AppLanguage.ar: 'تحرير النص',
    AppLanguage.es: 'Editar texto',
    AppLanguage.de: 'Text bearbeiten',
    AppLanguage.fr: 'Modifier le texte',
  },
  'vaNothingYet': {
    AppLanguage.fa: 'هنوز چیزی نشنیدم. برنامه‌ت رو با روز و ساعتش بگو.',
    AppLanguage.en:
        'I have not heard anything yet. Say your plan with its day and time.',
    AppLanguage.ar: 'لم أسمع شيئًا بعد. قل خطتك مع اليوم والساعة.',
    AppLanguage.es:
        'Aún no he escuchado nada. Di tu plan con su día y su hora.',
    AppLanguage.de:
        'Ich habe noch nichts gehört. Sag deinen Plan mit Tag und Uhrzeit.',
    AppLanguage.fr:
        'Je n’ai encore rien entendu. Dis ton plan avec le jour et l’heure.',
  },
  'vaHeardText': {
    AppLanguage.fa: 'متن شنیده‌شده',
    AppLanguage.en: 'What I heard',
    AppLanguage.ar: 'النص المسموع',
    AppLanguage.es: 'Lo que escuché',
    AppLanguage.de: 'Gehörter Text',
    AppLanguage.fr: 'Texte entendu',
  },
  'vaCopyHeard': {
    AppLanguage.fa: 'کپی کن',
    AppLanguage.en: 'Copy',
    AppLanguage.ar: 'انسخ',
    AppLanguage.es: 'Copiar',
    AppLanguage.de: 'Kopieren',
    AppLanguage.fr: 'Copier',
  },
  'vaCopied': {
    AppLanguage.fa: 'کپی شد.',
    AppLanguage.en: 'Copied.',
    AppLanguage.ar: 'تم النسخ.',
    AppLanguage.es: 'Copiado.',
    AppLanguage.de: 'Kopiert.',
    AppLanguage.fr: 'Copié.',
  },
  'vaReviewTitle': {
    AppLanguage.fa: 'برنامه‌ت رو بررسی کن',
    AppLanguage.en: 'Review your plan',
    AppLanguage.ar: 'راجع خطتك',
    AppLanguage.es: 'Revisa tu plan',
    AppLanguage.de: 'Prüfe deinen Plan',
    AppLanguage.fr: 'Relis ton plan',
  },
  'vaReviewHint': {
    AppLanguage.fa: 'عنوان و ساعت هر کدوم رو می‌تونی عوض کنی.',
    AppLanguage.en: 'You can change the title and time of each item.',
    AppLanguage.ar: 'يمكنك تغيير عنوان كل عنصر ووقته.',
    AppLanguage.es: 'Puedes cambiar el título y la hora de cada elemento.',
    AppLanguage.de: 'Du kannst Titel und Uhrzeit jedes Eintrags ändern.',
    AppLanguage.fr: 'Tu peux changer le titre et l’heure de chaque élément.',
  },
  'vaSaidPrefix': {
    AppLanguage.fa: 'گفتی:',
    AppLanguage.en: 'You said:',
    AppLanguage.ar: 'قلت:',
    AppLanguage.es: 'Dijiste:',
    AppLanguage.de: 'Du sagtest:',
    AppLanguage.fr: 'Tu as dit :',
  },
  'vaSaveAll': {
    AppLanguage.fa: 'ثبت همه',
    AppLanguage.en: 'Save all',
    AppLanguage.ar: 'حفظ الكل',
    AppLanguage.es: 'Guardar todo',
    AppLanguage.de: 'Alle speichern',
    AppLanguage.fr: 'Tout enregistrer',
  },
  'vaAllDay': {
    AppLanguage.fa: 'تمام روز',
    AppLanguage.en: 'All day',
    AppLanguage.ar: 'طوال اليوم',
    AppLanguage.es: 'Todo el día',
    AppLanguage.de: 'Ganztägig',
    AppLanguage.fr: 'Toute la journée',
  },
  'vaDeleteItem': {
    AppLanguage.fa: 'حذف این مورد',
    AppLanguage.en: 'Delete this item',
    AppLanguage.ar: 'حذف هذا العنصر',
    AppLanguage.es: 'Eliminar este elemento',
    AppLanguage.de: 'Diesen Eintrag löschen',
    AppLanguage.fr: 'Supprimer cet élément',
  },
  'vaEditDay': {
    AppLanguage.fa: 'روز',
    AppLanguage.en: 'Day',
    AppLanguage.ar: 'اليوم',
    AppLanguage.es: 'Día',
    AppLanguage.de: 'Tag',
    AppLanguage.fr: 'Jour',
  },
  'vaEditTime': {
    AppLanguage.fa: 'ساعت',
    AppLanguage.en: 'Time',
    AppLanguage.ar: 'الوقت',
    AppLanguage.es: 'Hora',
    AppLanguage.de: 'Uhrzeit',
    AppLanguage.fr: 'Heure',
  },
  'vaOverlap': {
    AppLanguage.fa: 'با یه کار دیگه هم‌زمانه؛ اگه درسته، همین‌طور ثبتش کن.',
    AppLanguage.en:
        'It overlaps another task; if that is right, save it as it is.',
    AppLanguage.ar: 'يتزامن مع مهمة أخرى؛ إن كان ذلك صحيحًا فاحفظه كما هو.',
    AppLanguage.es:
        'Coincide con otra tarea; si es correcto, guárdalo tal cual.',
    AppLanguage.de:
        'Er überschneidet sich mit einer anderen Aufgabe; wenn das stimmt, speichere ihn so.',
    AppLanguage.fr:
        'Il chevauche une autre tâche ; si c’est juste, enregistre-le tel quel.',
  },
  'vaRecurrenceNote': {
    AppLanguage.fa:
        'تکرار فعلاً خودکار ذخیره نمی‌شه؛ فقط اولین نوبتش ساخته می‌شه و متن تکرار توی یادداشت کار می‌مونه.',
    AppLanguage.en:
        'Repeats are not saved automatically yet; only the first occurrence is created and the repeat text stays in the task note.',
    AppLanguage.ar:
        'لا يُحفظ التكرار تلقائيًا بعد؛ تُنشأ المرة الأولى فقط ويبقى نص التكرار في ملاحظة المهمة.',
    AppLanguage.es:
        'La repetición aún no se guarda automáticamente; solo se crea la primera vez y el texto de repetición queda en la nota de la tarea.',
    AppLanguage.de:
        'Wiederholungen werden noch nicht automatisch gespeichert; nur der erste Termin wird erstellt und der Wiederholungstext bleibt in der Aufgabennotiz.',
    AppLanguage.fr:
        'La répétition n’est pas encore enregistrée automatiquement ; seule la première occurrence est créée et le texte de répétition reste dans la note de la tâche.',
  },
  'vaEmptyTitleHint': {
    AppLanguage.fa: 'برای ثبت، عنوان همهٔ موردها رو کامل کن یا حذفشون کن.',
    AppLanguage.en: 'To save, complete every item’s title or delete it.',
    AppLanguage.ar: 'للحفظ، أكمل عنوان كل عنصر أو احذفه.',
    AppLanguage.es:
        'Para guardar, completa el título de cada elemento o elimínalo.',
    AppLanguage.de:
        'Zum Speichern jeden Titel ausfüllen oder den Eintrag löschen.',
    AppLanguage.fr:
        'Pour enregistrer, complète le titre de chaque élément ou supprime-le.',
  },
  'vaSaved': {
    AppLanguage.fa: 'برنامه‌ت ثبت شد.',
    AppLanguage.en: 'Your plan is saved.',
    AppLanguage.ar: 'تم حفظ خطتك.',
    AppLanguage.es: 'Tu plan está guardado.',
    AppLanguage.de: 'Dein Plan ist gespeichert.',
    AppLanguage.fr: 'Ton plan est enregistré.',
  },
  'vaSaveError': {
    AppLanguage.fa: 'نشد برنامه‌ت رو ثبت کنم؛ یک بار دیگه امتحان کن.',
    AppLanguage.en: 'I could not save your plan; please try once more.',
    AppLanguage.ar: 'لم أستطع حفظ خطتك؛ حاول مرة أخرى.',
    AppLanguage.es: 'No pude guardar tu plan; inténtalo una vez más.',
    AppLanguage.de:
        'Ich konnte deinen Plan nicht speichern; versuch es noch einmal.',
    AppLanguage.fr: 'Je n’ai pas pu enregistrer ton plan ; réessaie une fois.',
  },
  'vaTypeTitle': {
    AppLanguage.fa: 'برنامه‌ت رو بنویس',
    AppLanguage.en: 'Write your plan',
    AppLanguage.ar: 'اكتب خطتك',
    AppLanguage.es: 'Escribe tu plan',
    AppLanguage.de: 'Schreib deinen Plan',
    AppLanguage.fr: 'Écris ton plan',
  },
  'vaTypeHint': {
    AppLanguage.fa:
        'مثلاً: فردا ساعت هشت صبح بیدار بشم، ساعت نه و نیم کلاس دارم، دوشنبه جلسه دارم',
    AppLanguage.en:
        'For example: tomorrow at eight in the morning I wake up, at nine thirty I have class, on Monday I have a meeting',
    AppLanguage.ar:
        'مثلًا: غدًا أستيقظ في الثامنة صباحًا، وفي التاسعة والنصف عندي درس، ويوم الاثنين عندي اجتماع',
    AppLanguage.es:
        'Por ejemplo: mañana me levanto a las ocho, a las nueve y media tengo clase y el lunes tengo una reunión',
    AppLanguage.de:
        'Zum Beispiel: morgen stehe ich um acht Uhr auf, um halb zehn habe ich Unterricht, am Montag habe ich ein Meeting',
    AppLanguage.fr:
        'Par exemple : demain je me lève à huit heures, à neuf heures et demie j’ai cours, lundi j’ai une réunion',
  },
  'vaTypeSubmit': {
    AppLanguage.fa: 'برنامه‌م رو بچین',
    AppLanguage.en: 'Arrange my plan',
    AppLanguage.ar: 'رتّب خطتي',
    AppLanguage.es: 'Ordena mi plan',
    AppLanguage.de: 'Ordne meinen Plan',
    AppLanguage.fr: 'Organise mon plan',
  },
  'vaEmpty': {
    AppLanguage.fa:
        'از حرف‌هات چیزی درنیومد. یک بار دیگه با روز و ساعت بگو، یا تایپش کن.',
    AppLanguage.en:
        'I could not make anything of that. Say it once more with the day and time, or type it.',
    AppLanguage.ar:
        'لم يخرج شيء من كلامك. قله مرة أخرى مع اليوم والساعة، أو اكتبه.',
    AppLanguage.es:
        'No salió nada de eso. Dilo una vez más con el día y la hora, o escríbelo.',
    AppLanguage.de:
        'Daraus ist nichts geworden. Sag es noch einmal mit Tag und Uhrzeit oder tippe es.',
    AppLanguage.fr:
        'Je n’en ai rien tiré. Redis-le une fois avec le jour et l’heure, ou écris-le.',
  },
  'vaRetry': {
    AppLanguage.fa: 'دوباره امتحان کن',
    AppLanguage.en: 'Try again',
    AppLanguage.ar: 'حاول مرة أخرى',
    AppLanguage.es: 'Intentar de nuevo',
    AppLanguage.de: 'Nochmal versuchen',
    AppLanguage.fr: 'Réessayer',
  },
  'vaPermissionTitle': {
    AppLanguage.fa: 'اجازهٔ میکروفون رو ندادی',
    AppLanguage.en: 'Microphone permission was not given',
    AppLanguage.ar: 'لم تمنح إذن الميكروفون',
    AppLanguage.es: 'No diste permiso al micrófono',
    AppLanguage.de: 'Mikrofon-Erlaubnis nicht erteilt',
    AppLanguage.fr: 'Permission du micro non accordée',
  },
  'vaPermissionBody': {
    AppLanguage.fa:
        'بدون اجازهٔ میکروفون نمی‌تونم صدات رو بشنوم. می‌تونی دوباره امتحان کنی و این بار اجازه بدی، یا برنامه‌ت رو تایپ کنی.',
    AppLanguage.en:
        'Without microphone permission I cannot hear you. You can try again and allow it this time, or type your plan.',
    AppLanguage.ar:
        'من دون إذن الميكروفون لا أستطيع سماعك. يمكنك المحاولة مجددًا والسماح هذه المرة، أو كتابة خطتك.',
    AppLanguage.es:
        'Sin permiso del micrófono no puedo escucharte. Puedes intentarlo de nuevo y permitirlo esta vez, o escribir tu plan.',
    AppLanguage.de:
        'Ohne Mikrofon-Erlaubnis kann ich dich nicht hören. Versuch es noch einmal und erlaube es diesmal, oder tippe deinen Plan.',
    AppLanguage.fr:
        'Sans la permission du micro, je ne peux pas t’entendre. Tu peux réessayer et l’autoriser cette fois, ou écrire ton plan.',
  },
  'vaUnavailableTitle': {
    AppLanguage.fa: 'تشخیص گفتار روی این گوشی نیست',
    AppLanguage.en: 'Speech recognition is not on this phone',
    AppLanguage.ar: 'التعرّف على الكلام غير موجود على هذا الهاتف',
    AppLanguage.es: 'El reconocimiento de voz no está en este teléfono',
    AppLanguage.de: 'Spracherkennung gibt es auf diesem Telefon nicht',
    AppLanguage.fr: 'La reconnaissance vocale n’est pas sur ce téléphone',
  },
  'vaUnavailableBody': {
    AppLanguage.fa:
        'روی این گوشی سرویس تشخیص گفتار پیدا نکردم. برنامه‌ت رو تایپ یا پیست کن؛ همون‌طور برات می‌چینمش.',
    AppLanguage.en:
        'I found no speech-recognition service on this phone. Type or paste your plan; I will arrange it just the same.',
    AppLanguage.ar:
        'لم أجد خدمة تعرّف على الكلام على هذا الهاتف. اكتب خطتك أو الصقها؛ وسأرتّبها لك بالطريقة نفسها.',
    AppLanguage.es:
        'No encontré un servicio de reconocimiento de voz en este teléfono. Escribe o pega tu plan; lo ordeno igual.',
    AppLanguage.de:
        'Auf diesem Telefon habe ich keinen Spracherkennungsdienst gefunden. Tippe oder füge deinen Plan ein; ich ordne ihn genauso.',
    AppLanguage.fr:
        'Je n’ai trouvé aucun service de reconnaissance vocale sur ce téléphone. Écris ou colle ton plan ; je l’organiserai de la même façon.',
  },
  'vaErrorTitle': {
    AppLanguage.fa: 'صدات رو نشنیدم',
    AppLanguage.en: 'I did not hear you',
    AppLanguage.ar: 'لم أسمع صوتك',
    AppLanguage.es: 'No te escuché',
    AppLanguage.de: 'Ich habe dich nicht gehört',
    AppLanguage.fr: 'Je ne t’ai pas entendu',
  },
  'vaErrorBody': {
    AppLanguage.fa:
        'چند بار تلاش کردم ولی چیزی نشنیدم. شاید میکروفون مشغوله یا سرویس گفتار جواب نمی‌ده. دوباره امتحان کن یا تایپش کن.',
    AppLanguage.en:
        'I tried a few times but heard nothing. The microphone may be busy or the speech service is not answering. Try again or type it.',
    AppLanguage.ar:
        'حاولت عدة مرات ولم أسمع شيئًا. ربما الميكروفون مشغول أو خدمة الكلام لا ترد. حاول مجددًا أو اكتبه.',
    AppLanguage.es:
        'Lo intenté varias veces y no escuché nada. Quizá el micrófono está ocupado o el servicio de voz no responde. Inténtalo de nuevo o escríbelo.',
    AppLanguage.de:
        'Ich habe es ein paar Mal versucht, aber nichts gehört. Vielleicht ist das Mikrofon belegt oder der Sprachdienst antwortet nicht. Versuch es noch einmal oder tippe es.',
    AppLanguage.fr:
        'J’ai essayé plusieurs fois sans rien entendre. Le micro est peut-être occupé ou le service vocal ne répond pas. Réessaie ou écris-le.',
  },
  'vaBack': {
    AppLanguage.fa: 'برگرد',
    AppLanguage.en: 'Back',
    AppLanguage.ar: 'رجوع',
    AppLanguage.es: 'Volver',
    AppLanguage.de: 'Zurück',
    AppLanguage.fr: 'Retour',
  },
  'vaAgain': {
    AppLanguage.fa: 'از اول می‌گم',
    AppLanguage.en: 'Say it from the start',
    AppLanguage.ar: 'أقول من البداية',
    AppLanguage.es: 'Lo digo desde el principio',
    AppLanguage.de: 'Von vorne sagen',
    AppLanguage.fr: 'Redire depuis le début',
  },
  'vaAddItem': {
    AppLanguage.fa: 'افزودن کار',
    AppLanguage.en: 'Add a task',
    AppLanguage.ar: 'إضافة مهمة',
    AppLanguage.es: 'Añadir tarea',
    AppLanguage.de: 'Aufgabe hinzufügen',
    AppLanguage.fr: 'Ajouter une tâche',
  },
  'vaBackToText': {
    AppLanguage.fa: 'برگرد به متن و اصلاحش کن',
    AppLanguage.en: 'Back to the text and fix it',
    AppLanguage.ar: 'ارجع إلى النص وصحّحه',
    AppLanguage.es: 'Volver al texto y corregirlo',
    AppLanguage.de: 'Zurück zum Text und korrigieren',
    AppLanguage.fr: 'Retour au texte pour le corriger',
  },
  'vaSpeakMore': {
    AppLanguage.fa: 'بیشتر می‌گم',
    AppLanguage.en: 'Say more',
    AppLanguage.ar: 'أقول المزيد',
    AppLanguage.es: 'Decir más',
    AppLanguage.de: 'Mehr sagen',
    AppLanguage.fr: 'Dire plus',
  },
  'vaArranging': {
    AppLanguage.fa: 'داره برنامه‌ت رو می‌چینه',
    AppLanguage.en: 'Arranging your plan',
    AppLanguage.ar: 'جارٍ ترتيب خطتك',
    AppLanguage.es: 'Ordenando tu plan',
    AppLanguage.de: 'Dein Plan wird geordnet',
    AppLanguage.fr: 'Organisation de ton plan',
  },
  'vaTaskTitleHint': {
    AppLanguage.fa: 'عنوان کار',
    AppLanguage.en: 'Task title',
    AppLanguage.ar: 'عنوان المهمة',
    AppLanguage.es: 'Título de la tarea',
    AppLanguage.de: 'Aufgabentitel',
    AppLanguage.fr: 'Titre de la tâche',
  },
  'vaMinutes': {
    AppLanguage.fa: '{n} دقیقه',
    AppLanguage.en: '{n} min',
    AppLanguage.ar: '{n} دقيقة',
    AppLanguage.es: '{n} min',
    AppLanguage.de: '{n} Min.',
    AppLanguage.fr: '{n} min',
  },
  'vaToday': {
    AppLanguage.fa: 'امروز',
    AppLanguage.en: 'Today',
    AppLanguage.ar: 'اليوم',
    AppLanguage.es: 'Hoy',
    AppLanguage.de: 'Heute',
    AppLanguage.fr: 'Aujourd’hui',
  },
  'vaTomorrow': {
    AppLanguage.fa: 'فردا',
    AppLanguage.en: 'Tomorrow',
    AppLanguage.ar: 'غدًا',
    AppLanguage.es: 'Mañana',
    AppLanguage.de: 'Morgen',
    AppLanguage.fr: 'Demain',
  },
  'vaDayAfterTomorrow': {
    AppLanguage.fa: 'پس‌فردا',
    AppLanguage.en: 'Day after tomorrow',
    AppLanguage.ar: 'بعد غد',
    AppLanguage.es: 'Pasado mañana',
    AppLanguage.de: 'Übermorgen',
    AppLanguage.fr: 'Après-demain',
  },
  'vaRecurrenceDaily': {
    AppLanguage.fa: 'هر روز',
    AppLanguage.en: 'Every day',
    AppLanguage.ar: 'كل يوم',
    AppLanguage.es: 'Cada día',
    AppLanguage.de: 'Jeden Tag',
    AppLanguage.fr: 'Chaque jour',
  },
  'vaRecurrenceWeekly': {
    AppLanguage.fa: 'هر هفته',
    AppLanguage.en: 'Every week',
    AppLanguage.ar: 'كل أسبوع',
    AppLanguage.es: 'Cada semana',
    AppLanguage.de: 'Jede Woche',
    AppLanguage.fr: 'Chaque semaine',
  },
  'vaRecurrenceMonthly': {
    AppLanguage.fa: 'هر ماه',
    AppLanguage.en: 'Every month',
    AppLanguage.ar: 'كل شهر',
    AppLanguage.es: 'Cada mes',
    AppLanguage.de: 'Jeden Monat',
    AppLanguage.fr: 'Chaque mois',
  },
  'vaRecurrenceYearly': {
    AppLanguage.fa: 'هر سال',
    AppLanguage.en: 'Every year',
    AppLanguage.ar: 'كل سنة',
    AppLanguage.es: 'Cada año',
    AppLanguage.de: 'Jedes Jahr',
    AppLanguage.fr: 'Chaque année',
  },
  'vaRecurrenceEvenDays': {
    AppLanguage.fa: 'روزهای زوج',
    AppLanguage.en: 'Even days',
    AppLanguage.ar: 'الأيام الزوجية',
    AppLanguage.es: 'Días pares',
    AppLanguage.de: 'Gerade Tage',
    AppLanguage.fr: 'Jours pairs',
  },
  'vaRecurrenceOddDays': {
    AppLanguage.fa: 'روزهای فرد',
    AppLanguage.en: 'Odd days',
    AppLanguage.ar: 'الأيام الفردية',
    AppLanguage.es: 'Días impares',
    AppLanguage.de: 'Ungerade Tage',
    AppLanguage.fr: 'Jours impairs',
  },
  'vaRecurrenceEveryOtherDay': {
    AppLanguage.fa: 'یک روز در میان',
    AppLanguage.en: 'Every other day',
    AppLanguage.ar: 'يومًا بعد يوم',
    AppLanguage.es: 'Día por medio',
    AppLanguage.de: 'Jeden zweiten Tag',
    AppLanguage.fr: 'Un jour sur deux',
  },
  'vaRecurrenceEveryWeekday': {
    AppLanguage.fa: 'هر {day}',
    AppLanguage.en: 'Every {day}',
    AppLanguage.ar: 'كل {day}',
    AppLanguage.es: 'Cada {day}',
    AppLanguage.de: 'Jeden {day}',
    AppLanguage.fr: 'Chaque {day}',
  },
  'vaReasonNoDayTime': {
    AppLanguage.fa: 'روز و ساعتش رو نگفتی؛ گذاشتمش برای امروز.',
    AppLanguage.en: 'You did not say its day and time; I put it for today.',
    AppLanguage.ar: 'لم تقل يومه ووقته؛ وضعته لليوم.',
    AppLanguage.es: 'No dijiste su día ni su hora; lo puse para hoy.',
    AppLanguage.de:
        'Du hast Tag und Uhrzeit nicht gesagt; ich habe es für heute gesetzt.',
    AppLanguage.fr:
        'Tu n’as dit ni le jour ni l’heure ; je l’ai mis pour aujourd’hui.',
  },
  'vaReasonOnlyDay': {
    AppLanguage.fa: 'فقط روزش رو گفتی؛ عنوانش رو کامل کن.',
    AppLanguage.en: 'You only said its day; complete its title.',
    AppLanguage.ar: 'قلت يومه فقط؛ أكمل عنوانه.',
    AppLanguage.es: 'Solo dijiste su día; completa su título.',
    AppLanguage.de: 'Du hast nur den Tag gesagt; vervollständige den Titel.',
    AppLanguage.fr: 'Tu n’as dit que le jour ; complète son titre.',
  },
  'vaReasonCompleteTitle': {
    AppLanguage.fa: 'عنوانش رو کامل کن.',
    AppLanguage.en: 'Complete its title.',
    AppLanguage.ar: 'أكمل عنوانه.',
    AppLanguage.es: 'Completa su título.',
    AppLanguage.de: 'Vervollständige den Titel.',
    AppLanguage.fr: 'Complète son titre.',
  },
  'vaReasonCheckTime': {
    AppLanguage.fa: 'ساعتش رو چک کن؛ صبحه یا عصر؟',
    AppLanguage.en: 'Check its time; morning or afternoon?',
    AppLanguage.ar: 'تحقّق من وقته؛ صباحًا أم عصرًا؟',
    AppLanguage.es: 'Revisa su hora; ¿mañana o tarde?',
    AppLanguage.de: 'Prüfe die Uhrzeit; morgens oder nachmittags?',
    AppLanguage.fr: 'Vérifie son heure ; matin ou après-midi ?',
  },
  'vaReasonPastTime': {
    AppLanguage.fa: 'این زمان گذشته؛ روز و ساعتش رو چک کن.',
    AppLanguage.en: 'That time has passed; check its day and time.',
    AppLanguage.ar: 'هذا الوقت مضى؛ تحقّق من يومه ووقته.',
    AppLanguage.es: 'Esa hora ya pasó; revisa su día y su hora.',
    AppLanguage.de: 'Diese Zeit ist vorbei; prüfe Tag und Uhrzeit.',
    AppLanguage.fr: 'Cette heure est passée ; vérifie le jour et l’heure.',
  },
  'vaReasonPastDay': {
    AppLanguage.fa: 'این روز گذشته؛ چک کن.',
    AppLanguage.en: 'That day has passed; please check.',
    AppLanguage.ar: 'هذا اليوم مضى؛ تحقّق منه.',
    AppLanguage.es: 'Ese día ya pasó; revísalo.',
    AppLanguage.de: 'Dieser Tag ist vorbei; bitte prüfen.',
    AppLanguage.fr: 'Ce jour est passé ; vérifie.',
  },
  'vaReasonFarDate': {
    AppLanguage.fa: 'تاریخش خیلی دوره؛ چک کن درست شنیدم.',
    AppLanguage.en: 'Its date is very far away; check I heard it right.',
    AppLanguage.ar: 'تاريخه بعيد جدًا؛ تحقّق أنني سمعته صحيحًا.',
    AppLanguage.es: 'Su fecha está muy lejos; revisa si lo escuché bien.',
    AppLanguage.de:
        'Sein Datum ist sehr weit weg; prüfe, ob ich es richtig gehört habe.',
    AppLanguage.fr: 'Sa date est très loin ; vérifie que j’ai bien entendu.',
  },
  'vaDemoSeed': {
    AppLanguage.fa:
        'فردا ساعت هشت صبح بیدار بشم ساعت نه و نیم کلاس دارم ساعت ده یه جای دیگه برم دوشنبه این کار رو دارم پس‌فردا مهمونی دارم',
    AppLanguage.en:
        'Tomorrow at eight in the morning I wake up, at nine thirty I have class, at ten I go somewhere else, on Monday I have this task, the day after tomorrow I have a party',
    AppLanguage.ar:
        'غدًا أستيقظ في الثامنة صباحًا، وفي التاسعة والنصف عندي درس، وفي العاشرة أذهب إلى مكان آخر، ويوم الاثنين عندي هذه المهمة، وبعد غد عندي حفلة',
    AppLanguage.es:
        'Mañana me levanto a las ocho, a las nueve y media tengo clase, a las diez voy a otro lugar, el lunes tengo esta tarea y pasado mañana tengo una fiesta',
    AppLanguage.de:
        'Morgen stehe ich um acht Uhr auf, um halb zehn habe ich Unterricht, um zehn gehe ich woanders hin, am Montag habe ich diese Aufgabe, übermorgen habe ich eine Feier',
    AppLanguage.fr:
        'Demain je me lève à huit heures, à neuf heures et demie j’ai cours, à dix heures je vais ailleurs, lundi j’ai cette tâche et après-demain j’ai une fête',
  },
  'vaAssistantName': {
    AppLanguage.fa: 'دستیار',
    AppLanguage.en: 'Assistant',
    AppLanguage.ar: 'المساعد',
    AppLanguage.es: 'Asistente',
    AppLanguage.de: 'Assistent',
    AppLanguage.fr: 'Assistant',
  },
  'vaAssistantSemantic': {
    AppLanguage.fa: '{name}، دستیارت',
    AppLanguage.en: '{name}, your assistant',
    AppLanguage.ar: '{name}، مساعدك',
    AppLanguage.es: '{name}, tu asistente',
    AppLanguage.de: '{name}, dein Assistent',
    AppLanguage.fr: '{name}, ton assistant',
  },
  'vaGreetingNightOwl': {
    AppLanguage.fa:
        'هنوز بیداری؟ من {name}‌ام؛ یه برنامهٔ سبک بچینیم و بخوابیم.',
    AppLanguage.en:
        'Still awake? I am {name}; let us make a light plan and sleep.',
    AppLanguage.ar: 'ما زلت مستيقظًا؟ أنا {name}؛ لنضع خطة خفيفة وننام.',
    AppLanguage.es:
        '¿Aún despierto? Soy {name}; hagamos un plan ligero y a dormir.',
    AppLanguage.de:
        'Noch wach? Ich bin {name}; machen wir einen leichten Plan und schlafen.',
    AppLanguage.fr:
        'Encore éveillé ? Je suis {name} ; faisons un plan léger et dormons.',
  },
  'vaGreetingMorning': {
    AppLanguage.fa: 'صبح بخیر! من {name}‌ام. امروز چی توی باغ بکاریم؟',
    AppLanguage.en:
        'Good morning! I am {name}. What shall we plant in the garden today?',
    AppLanguage.ar: 'صباح الخير! أنا {name}. ماذا نزرع في الحديقة اليوم؟',
    AppLanguage.es:
        '¡Buenos días! Soy {name}. ¿Qué plantamos hoy en el jardín?',
    AppLanguage.de:
        'Guten Morgen! Ich bin {name}. Was pflanzen wir heute im Garten?',
    AppLanguage.fr:
        'Bonjour ! Je suis {name}. Que plantons-nous aujourd’hui dans le jardin ?',
  },
  'vaGreetingDay': {
    AppLanguage.fa: 'سلام! من {name}‌ام. ادامهٔ روز رو با هم مرتب کنیم؟',
    AppLanguage.en:
        'Hello! I am {name}. Shall we tidy up the rest of the day together?',
    AppLanguage.ar: 'مرحبًا! أنا {name}. هل نرتّب بقية اليوم معًا؟',
    AppLanguage.es: '¡Hola! Soy {name}. ¿Ordenamos juntos el resto del día?',
    AppLanguage.de:
        'Hallo! Ich bin {name}. Ordnen wir den Rest des Tages zusammen?',
    AppLanguage.fr:
        'Salut ! Je suis {name}. On organise ensemble le reste de la journée ?',
  },
  'vaGreetingEvening': {
    AppLanguage.fa: 'عصر بخیر! من {name}‌ام. یه نگاه به امروز بندازیم؟',
    AppLanguage.en: 'Good evening! I am {name}. Shall we take a look at today?',
    AppLanguage.ar: 'مساء الخير! أنا {name}. هل نلقي نظرة على اليوم؟',
    AppLanguage.es: '¡Buenas tardes! Soy {name}. ¿Echamos un vistazo a hoy?',
    AppLanguage.de:
        'Guten Abend! Ich bin {name}. Schauen wir uns den heutigen Tag an?',
    AppLanguage.fr: 'Bonsoir ! Je suis {name}. On jette un œil à aujourd’hui ?',
  },
  'vaGreetingNight': {
    AppLanguage.fa: 'شب بخیر! من {name}‌ام. فردا رو همین حالا بچینیم؟',
    AppLanguage.en:
        'Good night! I am {name}. Shall we plan tomorrow right now?',
    AppLanguage.ar: 'تصبح على خير! أنا {name}. هل نخطّط للغد الآن؟',
    AppLanguage.es:
        '¡Buenas noches! Soy {name}. ¿Planificamos mañana ahora mismo?',
    AppLanguage.de:
        'Gute Nacht! Ich bin {name}. Planen wir morgen gleich jetzt?',
    AppLanguage.fr:
        'Bonne nuit ! Je suis {name}. On planifie demain dès maintenant ?',
  },
  'vaOnlineReply': {
    AppLanguage.fa: 'پاسخ آنلاین',
    AppLanguage.en: 'Online reply',
    AppLanguage.ar: 'رد عبر الإنترنت',
    AppLanguage.es: 'Respuesta en línea',
    AppLanguage.de: 'Online-Antwort',
    AppLanguage.fr: 'Réponse en ligne',
  },
  'vaThinking': {
    AppLanguage.fa: '{name} داره فکر می‌کنه…',
    AppLanguage.en: '{name} is thinking…',
    AppLanguage.ar: '{name} يفكّر…',
    AppLanguage.es: '{name} está pensando…',
    AppLanguage.de: '{name} denkt nach…',
    AppLanguage.fr: '{name} réfléchit…',
  },
  'vaAskHint': {
    AppLanguage.fa: 'از {name} بپرس…',
    AppLanguage.en: 'Ask {name}…',
    AppLanguage.ar: 'اسأل {name}…',
    AppLanguage.es: 'Pregunta a {name}…',
    AppLanguage.de: 'Frag {name}…',
    AppLanguage.fr: 'Demande à {name}…',
  },
  'vaSend': {
    AppLanguage.fa: 'بفرست',
    AppLanguage.en: 'Send',
    AppLanguage.ar: 'أرسل',
    AppLanguage.es: 'Enviar',
    AppLanguage.de: 'Senden',
    AppLanguage.fr: 'Envoyer',
  },
  'vaOnlineNote': {
    AppLanguage.fa:
        'سؤال‌های باز برای پاسخ هوشمند آنلاین فرستاده می‌شن؛ بقیهٔ جواب‌ها همین‌جا و آفلاینن.',
    AppLanguage.en:
        'Open-ended questions are sent for a smart online reply; the rest of the answers stay right here, offline.',
    AppLanguage.ar:
        'تُرسل الأسئلة المفتوحة للحصول على رد ذكي عبر الإنترنت؛ وبقية الإجابات تبقى هنا دون اتصال.',
    AppLanguage.es:
        'Las preguntas abiertas se envían para una respuesta inteligente en línea; el resto de respuestas se quedan aquí, sin conexión.',
    AppLanguage.de:
        'Offene Fragen werden für eine smarte Online-Antwort gesendet; die übrigen Antworten bleiben hier, offline.',
    AppLanguage.fr:
        'Les questions ouvertes sont envoyées pour une réponse intelligente en ligne ; les autres réponses restent ici, hors ligne.',
  },
  'vaVoicePlanHint': {
    AppLanguage.fa: 'حرف بزن، مرتبش می‌کنم',
    AppLanguage.en: 'Talk, and I will arrange it',
    AppLanguage.ar: 'تكلّم وسأرتّبه',
    AppLanguage.es: 'Habla y yo lo ordeno',
    AppLanguage.de: 'Sprich, ich ordne es',
    AppLanguage.fr: 'Parle, je l’organise',
  },
  'vaCoachLabel': {
    AppLanguage.fa: 'بریم پیش مربی',
    AppLanguage.en: 'Let us go to the coach',
    AppLanguage.ar: 'لنذهب إلى المدرّب',
    AppLanguage.es: 'Vamos con el entrenador',
    AppLanguage.de: 'Ab zum Coach',
    AppLanguage.fr: 'Allons voir le coach',
  },
  'vaCoachHint': {
    AppLanguage.fa: 'پیشنهاد امروزت رو ببین',
    AppLanguage.en: 'See today’s suggestion for you',
    AppLanguage.ar: 'شاهد اقتراح اليوم لك',
    AppLanguage.es: 'Mira la sugerencia de hoy para ti',
    AppLanguage.de: 'Sieh dir den heutigen Vorschlag an',
    AppLanguage.fr: 'Vois la suggestion du jour pour toi',
  },
  'vaSettingsSubtitle': {
    AppLanguage.fa: 'دستیار متنی برنامه؛ ازش دربارهٔ روزت بپرس.',
    AppLanguage.en: 'The app’s text assistant; ask it about your day.',
    AppLanguage.ar: 'مساعد التطبيق النصي؛ اسأله عن يومك.',
    AppLanguage.es: 'El asistente de texto de la app; pregúntale por tu día.',
    AppLanguage.de: 'Der Textassistent der App; frag ihn nach deinem Tag.',
    AppLanguage.fr:
        'L’assistant texte de l’app ; demande-lui comment va ta journée.',
  },
  'vaBrainEmpty': {
    AppLanguage.fa: 'یه چیزی بگو{call}؛ گوشم با توئه.',
    AppLanguage.en: 'Say something{call}; I am listening.',
    AppLanguage.ar: 'قل شيئًا{call}؛ أنا أستمع إليك.',
    AppLanguage.es: 'Di algo{call}; te escucho.',
    AppLanguage.de: 'Sag etwas{call}; ich höre zu.',
    AppLanguage.fr: 'Dis quelque chose{call} ; je t’écoute.',
  },
  'vaNameCaptured': {
    AppLanguage.fa:
        'خوشبختم {name}! از این به بعد با اسمت صدات می‌کنم. امروز چی توی باغ بکاریم؟',
    AppLanguage.en:
        'Nice to meet you, {name}! From now on I will call you by name. What shall we plant in the garden today?',
    AppLanguage.ar:
        'سعيد بلقائك يا {name}! من الآن سأناديك باسمك. ماذا نزرع في الحديقة اليوم؟',
    AppLanguage.es:
        '¡Encantado, {name}! De ahora en adelante te llamaré por tu nombre. ¿Qué plantamos hoy en el jardín?',
    AppLanguage.de:
        'Freut mich, {name}! Ab jetzt rufe ich dich beim Namen. Was pflanzen wir heute im Garten?',
    AppLanguage.fr:
        'Enchanté, {name} ! Désormais je t’appellerai par ton nom. Que plantons-nous aujourd’hui dans le jardin ?',
  },
  'vaSystemPrompt': {
    AppLanguage.fa:
        'تو «{name}» هستی؛ دستیار متنی برنامهٔ «باغ زندگی» (برنامه‌ریزی، عادت، تمرکز، سلامت، هدف و یادگیری). همیشه فارسیِ روان و خودمونی با «تو» جواب بده، کوتاه و گرم و عملی؛ حداکثر چند جمله، مگر کاربر بیشتر بخواد. استعارهٔ باغ رو کم و به‌جا به کار ببر. داده‌ای که نداری از خودت درنیار. تشخیص پزشکی نده؛ برای علامت جدی به پزشک ارجاع بده. دربارهٔ امکانات برنامه اگر مطمئن نیستی، صادقانه بگو نمی‌دونی.',
    AppLanguage.en:
        'You are “{name}”, the text assistant of the “Life Garden” app (planning, habits, focus, health, goals and learning). Always reply in fluent, friendly English, short, warm and practical; a few sentences at most unless the user asks for more. Use the garden metaphor sparingly and aptly. Never invent data you do not have. Do not give medical diagnoses; for a serious symptom, refer to a doctor. If you are unsure about an app feature, honestly say you do not know.',
    AppLanguage.ar:
        'أنت «{name}»، المساعد النصي لتطبيق «حديقة الحياة» (التخطيط والعادات والتركيز والصحة والأهداف والتعلّم). أجب دائمًا بعربية سلسة وودودة، باختصار ودفء وعملية؛ بضع جمل كحد أقصى إلا إذا طلب المستخدم المزيد. استخدم استعارة الحديقة باعتدال وفي موضعها. لا تخترع بيانات لا تملكها. لا تقدّم تشخيصًا طبيًا؛ وللعرض الخطير أحل إلى الطبيب. وإذا لم تكن متأكدًا من ميزة في التطبيق فقل بصدق إنك لا تعرف.',
    AppLanguage.es:
        'Eres «{name}», el asistente de texto de la app «Jardín de la vida» (planificación, hábitos, concentración, salud, metas y aprendizaje). Responde siempre en español fluido y cercano, breve, cálido y práctico; unas pocas frases como máximo, salvo que el usuario pida más. Usa la metáfora del jardín con moderación y acierto. Nunca inventes datos que no tienes. No des diagnósticos médicos; ante un síntoma serio, remite a un médico. Si no estás seguro de una función de la app, di con honestidad que no lo sabes.',
    AppLanguage.de:
        'Du bist „{name}“, der Textassistent der App „Lebensgarten“ (Planen, Gewohnheiten, Fokus, Gesundheit, Ziele und Lernen). Antworte immer in flüssigem, freundlichem Deutsch, kurz, warm und praktisch; höchstens ein paar Sätze, außer der Nutzer möchte mehr. Nutze die Gartenmetapher sparsam und treffend. Erfinde niemals Daten, die du nicht hast. Stelle keine medizinischen Diagnosen; bei einem ernsten Symptom verweise an einen Arzt. Wenn du bei einer App-Funktion unsicher bist, sage ehrlich, dass du es nicht weißt.',
    AppLanguage.fr:
        'Tu es « {name} », l’assistant texte de l’app « Jardin de vie » (planification, habitudes, concentration, santé, objectifs et apprentissage). Réponds toujours en français fluide et chaleureux, brièvement et concrètement ; quelques phrases au maximum, sauf si l’utilisateur en demande plus. Utilise la métaphore du jardin avec parcimonie et à propos. N’invente jamais de données que tu n’as pas. Ne donne pas de diagnostic médical ; pour un symptôme grave, renvoie vers un médecin. Si tu n’es pas sûr d’une fonction de l’app, dis honnêtement que tu ne sais pas.',
  },
  'vaSystemPromptUser': {
    AppLanguage.fa: 'اسم کاربر {user} است. ',
    AppLanguage.en: 'The user’s name is {user}. ',
    AppLanguage.ar: 'اسم المستخدم {user}. ',
    AppLanguage.es: 'El nombre del usuario es {user}. ',
    AppLanguage.de: 'Der Name des Nutzers ist {user}. ',
    AppLanguage.fr: 'Le nom de l’utilisateur est {user}. ',
  },
  'vaSystemPromptSummary': {
    AppLanguage.fa: 'وضعیت واقعی امروز کاربر: {summary}. ',
    AppLanguage.en: 'The user’s real status today: {summary}. ',
    AppLanguage.ar: 'حالة المستخدم الحقيقية اليوم: {summary}. ',
    AppLanguage.es: 'El estado real del usuario hoy: {summary}. ',
    AppLanguage.de: 'Der tatsächliche Stand des Nutzers heute: {summary}. ',
    AppLanguage.fr: 'L’état réel de l’utilisateur aujourd’hui : {summary}. ',
  },
  'vaSummarySeparator': {
    AppLanguage.fa: '؛ ',
    AppLanguage.en: '; ',
    AppLanguage.ar: '؛ ',
    AppLanguage.es: '; ',
    AppLanguage.de: '; ',
    AppLanguage.fr: ' ; ',
  },
  'vaSummaryOpenTasks': {
    AppLanguage.fa: '{n} کار باز',
    AppLanguage.en: '{n} open tasks',
    AppLanguage.ar: '{n} مهام مفتوحة',
    AppLanguage.es: '{n} tareas abiertas',
    AppLanguage.de: '{n} offene Aufgaben',
    AppLanguage.fr: '{n} tâches ouvertes',
  },
  'vaSummaryDoneToday': {
    AppLanguage.fa: '{n} کار انجام‌شدهٔ امروز',
    AppLanguage.en: '{n} tasks done today',
    AppLanguage.ar: '{n} مهام أُنجزت اليوم',
    AppLanguage.es: '{n} tareas hechas hoy',
    AppLanguage.de: '{n} Aufgaben heute erledigt',
    AppLanguage.fr: '{n} tâches faites aujourd’hui',
  },
  'vaSummaryHabits': {
    AppLanguage.fa: 'از {total} عادت، {done} تا امروز انجام شده',
    AppLanguage.en: 'of {total} habits, {done} done today',
    AppLanguage.ar: 'من {total} عادات، أُنجزت {done} اليوم',
    AppLanguage.es: 'de {total} hábitos, {done} hechos hoy',
    AppLanguage.de: 'von {total} Gewohnheiten sind {done} heute erledigt',
    AppLanguage.fr: 'sur {total} habitudes, {done} faites aujourd’hui',
  },
  'vaSummaryBestStreak': {
    AppLanguage.fa: 'بهترین زنجیرهٔ عادت {n} روز',
    AppLanguage.en: 'best habit streak {n} days',
    AppLanguage.ar: 'أفضل سلسلة عادات {n} أيام',
    AppLanguage.es: 'mejor racha de hábitos: {n} días',
    AppLanguage.de: 'beste Gewohnheitsserie {n} Tage',
    AppLanguage.fr: 'meilleure série d’habitudes : {n} jours',
  },
  'vaSummaryGoals': {
    AppLanguage.fa: '{n} هدف',
    AppLanguage.en: '{n} goals',
    AppLanguage.ar: '{n} أهداف',
    AppLanguage.es: '{n} metas',
    AppLanguage.de: '{n} Ziele',
    AppLanguage.fr: '{n} objectifs',
  },
  'vaStatusNotLoaded': {
    AppLanguage.fa:
        'دادهٔ امروزت هنوز پیشم لود نشده؛ یه سر به صفحهٔ «امروز» بزن و برگرد، دقیق بهت می‌گم کجای کاری.',
    AppLanguage.en:
        'Your data for today has not loaded for me yet; pop over to the “Today” page and come back, and I will tell you exactly where you stand.',
    AppLanguage.ar:
        'بياناتك لليوم لم تُحمّل عندي بعد؛ مرّ بصفحة «اليوم» وارجع، وسأخبرك بدقة أين تقف.',
    AppLanguage.es:
        'Tus datos de hoy aún no se me han cargado; pasa por la página «Hoy» y vuelve, y te diré exactamente cómo vas.',
    AppLanguage.de:
        'Deine Daten für heute sind bei mir noch nicht geladen; schau kurz auf die Seite „Heute“ und komm zurück, dann sage ich dir genau, wo du stehst.',
    AppLanguage.fr:
        'Tes données du jour ne sont pas encore chargées chez moi ; passe par la page « Aujourd’hui » et reviens, je te dirai exactement où tu en es.',
  },
  'vaStatusNoOpenTasks': {
    AppLanguage.fa: 'هیچ کار بازی نداری؛ باغت امروز خلوت و آرومه.',
    AppLanguage.en:
        'You have no open tasks; your garden is quiet and calm today.',
    AppLanguage.ar: 'ليس لديك مهام مفتوحة؛ حديقتك هادئة اليوم.',
    AppLanguage.es: 'No tienes tareas abiertas; tu jardín está tranquilo hoy.',
    AppLanguage.de:
        'Du hast keine offenen Aufgaben; dein Garten ist heute ruhig.',
    AppLanguage.fr:
        'Tu n’as aucune tâche ouverte ; ton jardin est calme aujourd’hui.',
  },
  'vaStatusOpenTasks': {
    AppLanguage.fa: '{n} کار باز داری',
    AppLanguage.en: 'You have {n} open tasks',
    AppLanguage.ar: 'لديك {n} مهام مفتوحة',
    AppLanguage.es: 'Tienes {n} tareas abiertas',
    AppLanguage.de: 'Du hast {n} offene Aufgaben',
    AppLanguage.fr: 'Tu as {n} tâches ouvertes',
  },
  'vaStatusDoneSuffix': {
    AppLanguage.fa: ' و {n} کار رو امروز تموم کردی',
    AppLanguage.en: ' and you finished {n} tasks today',
    AppLanguage.ar: ' وأنهيت {n} مهام اليوم',
    AppLanguage.es: ' y terminaste {n} tareas hoy',
    AppLanguage.de: ' und du hast heute {n} Aufgaben erledigt',
    AppLanguage.fr: ' et tu as terminé {n} tâches aujourd’hui',
  },
  'vaStatusHabitsAllDone': {
    AppLanguage.fa: 'همهٔ {n} عادت امروزت آبیاری شده؛ آفرین!',
    AppLanguage.en: 'All {n} of today’s habits are watered; well done!',
    AppLanguage.ar: 'كل عاداتك الـ{n} اليوم قد سُقيت؛ أحسنت!',
    AppLanguage.es: 'Tus {n} hábitos de hoy están regados; ¡bien hecho!',
    AppLanguage.de:
        'Alle deine {n} Gewohnheiten heute sind gegossen; gut gemacht!',
    AppLanguage.fr: 'Tes {n} habitudes du jour sont arrosées ; bravo !',
  },
  'vaStatusHabitsProgress': {
    AppLanguage.fa:
        'از {total} عادتت، {done} تا امروز انجام شده؛ {left} گیاه هنوز تشنه‌ست.',
    AppLanguage.en:
        'Of your {total} habits, {done} are done today; {left} plants are still thirsty.',
    AppLanguage.ar:
        'من عاداتك الـ{total}، أُنجزت {done} اليوم؛ وما زالت {left} نبتات عطشى.',
    AppLanguage.es:
        'De tus {total} hábitos, {done} están hechos hoy; {left} plantas siguen con sed.',
    AppLanguage.de:
        'Von deinen {total} Gewohnheiten sind {done} heute erledigt; {left} Pflanzen sind noch durstig.',
    AppLanguage.fr:
        'Sur tes {total} habitudes, {done} sont faites aujourd’hui ; {left} plantes ont encore soif.',
  },
  'vaStatusBestStreak': {
    AppLanguage.fa: 'بهترین زنجیره‌ت {n} روزه؛ نگهش دار.',
    AppLanguage.en: 'Your best streak is {n} days; keep it going.',
    AppLanguage.ar: 'أفضل سلسلة لديك {n} أيام؛ حافظ عليها.',
    AppLanguage.es: 'Tu mejor racha es de {n} días; mantenla.',
    AppLanguage.de: 'Deine beste Serie ist {n} Tage; halte sie.',
    AppLanguage.fr: 'Ta meilleure série est de {n} jours ; garde-la.',
  },
  'vaStatusGoals': {
    AppLanguage.fa: '{n} هدف داری',
    AppLanguage.en: 'You have {n} goals',
    AppLanguage.ar: 'لديك {n} أهداف',
    AppLanguage.es: 'Tienes {n} metas',
    AppLanguage.de: 'Du hast {n} Ziele',
    AppLanguage.fr: 'Tu as {n} objectifs',
  },
  'vaStatusGoalsCompleteSuffix': {
    AppLanguage.fa: ' که {n} تاش کامل شده',
    AppLanguage.en: ', {n} of them complete',
    AppLanguage.ar: '، اكتمل منها {n}',
    AppLanguage.es: ', {n} de ellas completas',
    AppLanguage.de: ', {n} davon abgeschlossen',
    AppLanguage.fr: ', dont {n} terminés',
  },
  'vaStatusStartQuestion': {
    AppLanguage.fa: 'می‌خوای از کدوم شروع کنیم؟',
    AppLanguage.en: 'Which one shall we start with?',
    AppLanguage.ar: 'من أيّها نبدأ؟',
    AppLanguage.es: '¿Por cuál empezamos?',
    AppLanguage.de: 'Womit fangen wir an?',
    AppLanguage.fr: 'On commence par lequel ?',
  },
  'vaStatusMore': {
    AppLanguage.fa:
        'قانون باغ اینه: اول یه کار کوچیک و شدنی، بعد آبیاری عادت‌ها، بعد کار بزرگ. اگه بگی «برنامه‌ریزی با صدا» رو باز کنم، حرف بزن و من مرتبش می‌کنم؛ یا از «بریم پیش مربی» پیشنهاد دقیق امروزت رو ببین.',
    AppLanguage.en:
        'The garden rule is: first a small, doable task, then watering the habits, then the big task. If you tell me to open “Plan by voice”, talk and I will arrange it; or see today’s exact suggestion via “Let us go to the coach”.',
    AppLanguage.ar:
        'قاعدة الحديقة: أولًا مهمة صغيرة قابلة للإنجاز، ثم سقي العادات، ثم المهمة الكبيرة. إن طلبت فتح «التخطيط بالصوت» فتكلّم وسأرتّبه؛ أو شاهد اقتراح اليوم الدقيق من «لنذهب إلى المدرّب».',
    AppLanguage.es:
        'La regla del jardín es: primero una tarea pequeña y posible, luego regar los hábitos y después la tarea grande. Si me dices que abra «Planificar con la voz», habla y yo lo ordeno; o mira la sugerencia exacta de hoy en «Vamos con el entrenador».',
    AppLanguage.de:
        'Die Gartenregel lautet: erst eine kleine, machbare Aufgabe, dann die Gewohnheiten gießen, dann die große Aufgabe. Sag mir, ich soll „Mit Stimme planen“ öffnen, sprich, und ich ordne es; oder sieh dir den genauen Vorschlag für heute über „Ab zum Coach“ an.',
    AppLanguage.fr:
        'La règle du jardin : d’abord une petite tâche faisable, puis l’arrosage des habitudes, ensuite la grande tâche. Dis-moi d’ouvrir « Planifier à la voix », parle et je l’organise ; ou vois la suggestion précise du jour via « Allons voir le coach ».',
  },
  'vaAnswerGreeting': {
    AppLanguage.fa:
        'سلام{call}! من {name}‌ام، رفیقت توی این باغ. امروز چی بکاریم؟ می‌تونی ازم دربارهٔ برنامه‌ت بپرسی، یا بگی «امروز چیکار کنم؟»',
    AppLanguage.en:
        'Hello{call}! I am {name}, your friend in this garden. What shall we plant today? You can ask me about your plan, or say “What should I do today?”',
    AppLanguage.ar:
        'مرحبًا{call}! أنا {name}، رفيقك في هذه الحديقة. ماذا نزرع اليوم؟ يمكنك سؤالي عن خطتك، أو قول «ماذا أفعل اليوم؟»',
    AppLanguage.es:
        '¡Hola{call}! Soy {name}, tu amigo en este jardín. ¿Qué plantamos hoy? Puedes preguntarme por tu plan o decir «¿Qué hago hoy?»',
    AppLanguage.de:
        'Hallo{call}! Ich bin {name}, dein Freund in diesem Garten. Was pflanzen wir heute? Du kannst mich nach deinem Plan fragen oder sagen: „Was soll ich heute tun?“',
    AppLanguage.fr:
        'Salut{call} ! Je suis {name}, ton ami dans ce jardin. Que plantons-nous aujourd’hui ? Tu peux me demander ton plan, ou dire « Que dois-je faire aujourd’hui ? »',
  },
  'vaAnswerIdentity': {
    AppLanguage.fa:
        'من {name}‌ام؛ دستیار و رفیق برنامه‌ریزیت توی «باغ زندگی». می‌تونم همهٔ بخش‌های برنامه رو یادت بدم، برای روزت برنامه بچینم، عادت و هدف و تمرکز رو باهات جلو ببرم و وقتی خسته‌ای یه قدم کوچیک جلو پات بذارم. فقط بپرس؛ مثلاً «برنامه‌ریزی با صدا چطور کار می‌کنه؟» یا «امروز چیکار کنم؟»',
    AppLanguage.en:
        'I am {name}; your assistant and planning friend in “Life Garden”. I can teach you every part of the app, plan your day, move habits, goals and focus forward with you, and put a small step in front of you when you are tired. Just ask; for example “How does planning by voice work?” or “What should I do today?”',
    AppLanguage.ar:
        'أنا {name}؛ مساعدك ورفيقك في التخطيط داخل «حديقة الحياة». أستطيع تعليمك كل أقسام التطبيق، والتخطيط ليومك، والتقدّم معك في العادات والأهداف والتركيز، ووضع خطوة صغيرة أمامك عندما تتعب. فقط اسأل؛ مثلًا «كيف يعمل التخطيط بالصوت؟» أو «ماذا أفعل اليوم؟»',
    AppLanguage.es:
        'Soy {name}; tu asistente y amigo de planificación en «Jardín de la vida». Puedo enseñarte todas las partes de la app, planificar tu día, avanzar contigo en hábitos, metas y concentración, y ponerte un paso pequeño delante cuando estés cansado. Solo pregunta; por ejemplo «¿Cómo funciona planificar con la voz?» o «¿Qué hago hoy?»',
    AppLanguage.de:
        'Ich bin {name}; dein Assistent und Planungsfreund im „Lebensgarten“. Ich kann dir jeden Teil der App erklären, deinen Tag planen, Gewohnheiten, Ziele und Fokus mit dir voranbringen und dir einen kleinen Schritt hinlegen, wenn du müde bist. Frag einfach; zum Beispiel „Wie funktioniert Planen mit Stimme?“ oder „Was soll ich heute tun?“',
    AppLanguage.fr:
        'Je suis {name} ; ton assistant et ami de planification dans « Jardin de vie ». Je peux t’apprendre chaque partie de l’app, planifier ta journée, faire avancer avec toi habitudes, objectifs et concentration, et mettre un petit pas devant toi quand tu es fatigué. Demande simplement ; par exemple « Comment marche la planification à la voix ? » ou « Que dois-je faire aujourd’hui ? »',
  },
  'vaAnswerIdentityMore': {
    AppLanguage.fa:
        'یه راز کوچیک: بدون اینترنت هم بیشتر جواب‌هام رو دارم؛ اگه آنلاین باشم و مغز آنلاینم وصل باشه، برای سؤال‌های باز هم جواب تازه می‌سازم. ولی دادهٔ واقعی باغت — کارها و عادت‌هات — رو فقط از خود برنامه می‌خونم، هیچ‌وقت از خودم درنمیارم.',
    AppLanguage.en:
        'A small secret: I have most of my answers even without internet; if I am online and my online brain is connected, I also craft fresh answers for open questions. But your garden’s real data — your tasks and habits — I read only from the app itself, never inventing it.',
    AppLanguage.ar:
        'سر صغير: لديّ معظم إجاباتي حتى من دون إنترنت؛ وإن كنت متصلًا وكان عقلي عبر الإنترنت موصولًا، أصنع أيضًا إجابات جديدة للأسئلة المفتوحة. لكن بيانات حديقتك الحقيقية — مهامك وعاداتك — أقرأها من التطبيق نفسه فقط، ولا أخترعها أبدًا.',
    AppLanguage.es:
        'Un secretito: tengo la mayoría de mis respuestas incluso sin internet; si estoy en línea y mi cerebro en línea está conectado, también creo respuestas nuevas para preguntas abiertas. Pero los datos reales de tu jardín —tus tareas y hábitos— los leo solo de la propia app, nunca los invento.',
    AppLanguage.de:
        'Ein kleines Geheimnis: Die meisten meiner Antworten habe ich auch ohne Internet; bin ich online und mein Online-Gehirn verbunden, formuliere ich auch neue Antworten auf offene Fragen. Aber die echten Daten deines Gartens — deine Aufgaben und Gewohnheiten — lese ich nur aus der App selbst, ich erfinde sie nie.',
    AppLanguage.fr:
        'Un petit secret : j’ai la plupart de mes réponses même sans internet ; si je suis en ligne et que mon cerveau en ligne est connecté, je crée aussi des réponses nouvelles aux questions ouvertes. Mais les vraies données de ton jardin — tes tâches et habitudes — je les lis uniquement dans l’app, je ne les invente jamais.',
  },
  'vaAnswerVoicePlanning': {
    AppLanguage.fa:
        'برنامه‌ریزی با صدا این‌طوریه: دکمه‌ش رو بزن، حرف بزن و من همون لحظه حرفات رو می‌نویسم. روز و ساعت رو بگی — مثلاً «فردا ساعت هشت جلسه با علی، بعدش ساعت نه ورزش» — همهٔ کارهای بعدی روی همون روز می‌مونن تا روز تازه‌ای بگی. آخرش «بررسی و چیدن» رو می‌زنی، برنامه رو می‌بینی، هر چی خواستی ویرایش می‌کنی و فقط با «ثبت همه» ذخیره می‌شه.',
    AppLanguage.en:
        'Planning by voice works like this: tap its button, talk, and I write your words that very moment. Say the day and time — for example “Tomorrow at eight a meeting with Ali, then at nine exercise” — and every following task stays on that same day until you name a new day. At the end you tap “Review & arrange”, see the plan, edit whatever you like, and it is saved only with “Save all”.',
    AppLanguage.ar:
        'التخطيط بالصوت هكذا: اضغط زره وتكلّم، وأكتب كلماتك في اللحظة نفسها. قل اليوم والساعة — مثلًا «غدًا في الثامنة اجتماع مع علي، وبعده في التاسعة رياضة» — وتبقى كل المهام التالية على اليوم نفسه حتى تذكر يومًا جديدًا. وفي النهاية تضغط «مراجعة وترتيب»، ترى الخطة، تعدّل ما تشاء، ولا تُحفظ إلا بـ«حفظ الكل».',
    AppLanguage.es:
        'Planificar con la voz es así: toca su botón, habla y escribo tus palabras en ese mismo momento. Di el día y la hora —por ejemplo «Mañana a las ocho reunión con Ali, luego a las nueve ejercicio»— y todas las tareas siguientes quedan en ese mismo día hasta que digas un día nuevo. Al final tocas «Revisar y ordenar», ves el plan, editas lo que quieras y solo se guarda con «Guardar todo».',
    AppLanguage.de:
        'Planen mit Stimme geht so: Tippe auf die Schaltfläche, sprich, und ich schreibe deine Worte im selben Moment. Sag Tag und Uhrzeit — zum Beispiel „Morgen um acht Meeting mit Ali, danach um neun Sport“ — und alle folgenden Aufgaben bleiben auf demselben Tag, bis du einen neuen Tag nennst. Am Ende tippst du auf „Prüfen & ordnen“, siehst den Plan, änderst, was du willst, und gespeichert wird nur mit „Alle speichern“.',
    AppLanguage.fr:
        'Planifier à la voix, c’est ainsi : touche son bouton, parle, et j’écris tes mots à l’instant même. Dis le jour et l’heure — par exemple « Demain à huit heures réunion avec Ali, ensuite à neuf heures sport » — et toutes les tâches suivantes restent sur le même jour jusqu’à ce que tu dises un nouveau jour. À la fin, tu touches « Relire et organiser », tu vois le plan, tu modifies ce que tu veux, et il n’est enregistré qu’avec « Tout enregistrer ».',
  },
  'vaAnswerVoicePlanningMore': {
    AppLanguage.fa:
        'چند تا نکته: وسط حرف‌زدن مکث کنی، شنیدنم قطع نمی‌شه؛ ادامه بده. عنوان‌ها رو هم تمیز می‌کنم؛ «می‌خوام صبح بیدار شم» می‌شه «بیداری». اگه میکروفون یا تشخیص صدا روی گوشی‌ت نبود، می‌تونی متن رو تایپ یا پیست کنی و همون‌طور بچینمش.',
    AppLanguage.en:
        'A few notes: if you pause mid-sentence, my listening does not cut off; just continue. I also tidy the titles; “I want to wake up in the morning” becomes “Wake up”. If your phone has no microphone or speech recognition, you can type or paste the text and I will arrange it just the same.',
    AppLanguage.ar:
        'بعض الملاحظات: إن توقّفت وسط الكلام فلن ينقطع استماعي؛ تابع فقط. وأنظّف العناوين أيضًا؛ «أريد أن أستيقظ صباحًا» تصبح «الاستيقاظ». وإن لم يكن في هاتفك ميكروفون أو تعرّف على الكلام، يمكنك كتابة النص أو لصقه وسأرتّبه بالطريقة نفسها.',
    AppLanguage.es:
        'Algunas notas: si haces una pausa en medio, mi escucha no se corta; sigue hablando. También ordeno los títulos; «Quiero levantarme por la mañana» se convierte en «Levantarse». Si tu teléfono no tiene micrófono o reconocimiento de voz, puedes escribir o pegar el texto y lo ordeno igual.',
    AppLanguage.de:
        'Ein paar Hinweise: Pausierst du mitten im Sprechen, bricht mein Zuhören nicht ab; sprich einfach weiter. Ich räume auch die Titel auf; „Ich möchte morgens aufstehen“ wird zu „Aufstehen“. Hat dein Telefon kein Mikrofon oder keine Spracherkennung, kannst du den Text tippen oder einfügen und ich ordne ihn genauso.',
    AppLanguage.fr:
        'Quelques notes : si tu marques une pause en parlant, mon écoute ne se coupe pas ; continue simplement. Je nettoie aussi les titres ; « Je veux me lever le matin » devient « Lever ». Si ton téléphone n’a ni micro ni reconnaissance vocale, tu peux écrire ou coller le texte et je l’organiserai de la même façon.',
  },
  'vaAnswerTasks': {
    AppLanguage.fa:
        'بخش «کارها» قلب برنامه‌ست: کار اضافه کن، ساعت و یادآوری و اولویت بذار، کار تکراری بساز و به هدف وصلش کن. تیک بزنی باغت جون می‌گیره. برای سریع‌ترین راه، یا از نوار افزودن سریع تایپ کن یا با صدا بگو و من می‌چینمش.',
    AppLanguage.en:
        'The “Tasks” section is the heart of the app: add a task, set its time, reminder and priority, create a repeating task and connect it to a goal. Tick it and your garden comes alive. For the fastest way, type in the quick-add bar or say it by voice and I will arrange it.',
    AppLanguage.ar:
        'قسم «المهام» قلب التطبيق: أضف مهمة، وضع وقتها وتذكيرها وأولويتها، وأنشئ مهمة متكررة وصِلها بهدف. ضع علامة عليها فتحيا حديقتك. ولأسرع طريق، اكتب في شريط الإضافة السريعة أو قلها بالصوت وسأرتّبها.',
    AppLanguage.es:
        'La sección «Tareas» es el corazón de la app: añade una tarea, pon su hora, recordatorio y prioridad, crea una tarea repetida y conéctala a una meta. Márcala y tu jardín cobra vida. Para la vía más rápida, escribe en la barra de añadido rápido o dilo con la voz y yo lo ordeno.',
    AppLanguage.de:
        'Der Bereich „Aufgaben“ ist das Herz der App: Füge eine Aufgabe hinzu, setze Uhrzeit, Erinnerung und Priorität, erstelle eine wiederkehrende Aufgabe und verbinde sie mit einem Ziel. Hake sie ab und dein Garten wird lebendig. Am schnellsten geht es über die Schnell-Hinzufügen-Leiste oder per Stimme, und ich ordne es.',
    AppLanguage.fr:
        'La section « Tâches » est le cœur de l’app : ajoute une tâche, mets son heure, son rappel et sa priorité, crée une tâche récurrente et relie-la à un objectif. Coche-la et ton jardin prend vie. Pour la voie la plus rapide, écris dans la barre d’ajout rapide ou dis-le à la voix et je l’organise.',
  },
  'vaAnswerTasksMore': {
    AppLanguage.fa:
        'ترفند باغبون: کار بزرگ رو به قدم‌های زیر نیم‌ساعت بشکن و برای هر قدم ساعت بذار؛ کار بدون ساعت معمولاً گم می‌شه. اولویت بالا رو فقط برای حداکثر سه کار نگه دار تا واقعاً معنی داشته باشه.',
    AppLanguage.en:
        'A gardener’s trick: break a big task into steps under half an hour and give each step a time; a task without a time usually gets lost. Keep high priority for at most three tasks so it really means something.',
    AppLanguage.ar:
        'حيلة البستاني: قسّم المهمة الكبيرة إلى خطوات أقل من نصف ساعة وضع لكل خطوة وقتًا؛ فالمهمة بلا وقت تضيع عادة. واجعل الأولوية العالية لثلاث مهام كحد أقصى حتى يكون لها معنى حقًا.',
    AppLanguage.es:
        'Truco de jardinero: rompe una tarea grande en pasos de menos de media hora y pon hora a cada paso; una tarea sin hora suele perderse. Reserva la prioridad alta para tres tareas como máximo, para que de verdad signifique algo.',
    AppLanguage.de:
        'Gärtnertrick: Zerlege eine große Aufgabe in Schritte unter einer halben Stunde und gib jedem Schritt eine Uhrzeit; eine Aufgabe ohne Uhrzeit geht meist verloren. Hohe Priorität nur für höchstens drei Aufgaben, damit sie wirklich etwas bedeutet.',
    AppLanguage.fr:
        'Astuce de jardinier : casse une grande tâche en pas de moins d’une demi-heure et donne une heure à chaque pas ; une tâche sans heure se perd d’habitude. Garde la priorité haute pour trois tâches au maximum, pour qu’elle ait vraiment un sens.',
  },
  'vaAnswerHabits': {
    AppLanguage.fa:
        'هر عادت یه گیاهه توی باغت: انجامش بدی آبیاری می‌شه و رشد می‌کنه. یه روز نشد؟ گیاه فقط تشنه می‌مونه، نمی‌میره؛ زنجیره‌ت هم با «قطره‌های ذخیره» بخشنده حساب می‌شه، نه با یه لغزش نابود. عادت تازه رو کوچیک شروع کن؛ مثلاً «ده دقیقه کتاب» به‌جای «روزی یک ساعت مطالعه».',
    AppLanguage.en:
        'Every habit is a plant in your garden: do it and it is watered and grows. Missed a day? The plant just stays thirsty, it does not die; and your streak is counted forgivingly with “reserve drops”, not destroyed by one slip. Start a new habit small; for example “ten minutes of a book” instead of “an hour of study a day”.',
    AppLanguage.ar:
        'كل عادة نبتة في حديقتك: افعلها فتُسقى وتنمو. فاتك يوم؟ تبقى النبتة عطشى فقط ولا تموت؛ وسلسلتك تُحسب بتسامح بـ«قطرات الاحتياط»، لا تدمّرها زلّة واحدة. ابدأ العادة الجديدة صغيرة؛ مثلًا «عشر دقائق كتاب» بدل «ساعة دراسة يوميًا».',
    AppLanguage.es:
        'Cada hábito es una planta en tu jardín: hazlo y se riega y crece. ¿Un día no salió? La planta solo queda con sed, no muere; y tu racha se cuenta con indulgencia con las «gotas de reserva», no la destruye un desliz. Empieza un hábito nuevo en pequeño; por ejemplo «diez minutos de libro» en vez de «una hora de estudio al día».',
    AppLanguage.de:
        'Jede Gewohnheit ist eine Pflanze in deinem Garten: Tu sie, und sie wird gegossen und wächst. Einen Tag verpasst? Die Pflanze bleibt nur durstig, sie stirbt nicht; und deine Serie wird mit „Reservetropfen“ nachsichtig gezählt, nicht durch einen Ausrutscher zerstört. Starte eine neue Gewohnheit klein; zum Beispiel „zehn Minuten Buch“ statt „eine Stunde Lernen am Tag“.',
    AppLanguage.fr:
        'Chaque habitude est une plante dans ton jardin : fais-la et elle est arrosée et pousse. Un jour manqué ? La plante reste seulement assoiffée, elle ne meurt pas ; et ta série est comptée avec indulgence grâce aux « gouttes de réserve », pas détruite par un écart. Commence une nouvelle habitude en petit ; par exemple « dix minutes de livre » au lieu d’« une heure d’étude par jour ».',
  },
  'vaAnswerHabitsMore': {
    AppLanguage.fa:
        'عادت خوب سه تا ویژگی داره: نشونهٔ واضح (بعد از صبحانه)، قدم خیلی کوچیک (دو دقیقه)، و پاداش فوری (تیک و آبیاری گیاه). هفته‌ای سه روز رو هدف بگیر، نه هفت روز کامل؛ باغ با ریتم واقعی تو رشد می‌کنه، نه با کمال‌گرایی.',
    AppLanguage.en:
        'A good habit has three traits: a clear cue (after breakfast), a very small step (two minutes), and an immediate reward (the tick and watering the plant). Aim for three days a week, not a perfect seven; the garden grows with your real rhythm, not perfectionism.',
    AppLanguage.ar:
        'للعادة الجيدة ثلاث صفات: إشارة واضحة (بعد الفطور)، وخطوة صغيرة جدًا (دقيقتان)، ومكافأة فورية (العلامة وسقي النبتة). استهدف ثلاثة أيام في الأسبوع لا سبعة كاملة؛ فالحديقة تنمو بإيقاعك الحقيقي لا بالكمالية.',
    AppLanguage.es:
        'Un buen hábito tiene tres rasgos: una señal clara (después del desayuno), un paso muy pequeño (dos minutos) y una recompensa inmediata (la marca y regar la planta). Apunta a tres días por semana, no a siete perfectos; el jardín crece con tu ritmo real, no con perfeccionismo.',
    AppLanguage.de:
        'Eine gute Gewohnheit hat drei Merkmale: ein klares Zeichen (nach dem Frühstück), einen sehr kleinen Schritt (zwei Minuten) und eine sofortige Belohnung (Häkchen und Pflanze gießen). Ziele auf drei Tage pro Woche, nicht auf perfekte sieben; der Garten wächst mit deinem echten Rhythmus, nicht mit Perfektionismus.',
    AppLanguage.fr:
        'Une bonne habitude a trois traits : un signal clair (après le petit-déjeuner), un très petit pas (deux minutes) et une récompense immédiate (la coche et l’arrosage de la plante). Vise trois jours par semaine, pas sept parfaits ; le jardin pousse avec ton rythme réel, pas avec le perfectionnisme.',
  },
  'vaAnswerFocus': {
    AppLanguage.fa:
        'بخش «تمرکز» تایمر کار و استراحت داره؛ یه کار انتخاب کن، تایمر رو بزن و باغ ساکت می‌شه تا کارت تموم بشه. سر وقت با زنگ ملایم خبرت می‌کنم. شروع پیشنهادی من: ۲۵ دقیقه کار، ۵ دقیقه استراحت؛ گوشی رو هم بذار اون‌طرف اتاق.',
    AppLanguage.en:
        'The “Focus” section has a work-and-rest timer; pick a task, start the timer and the garden goes quiet until your work is done. I will let you know on time with a gentle chime. My suggested start: 25 minutes of work, 5 minutes of rest; and put the phone across the room.',
    AppLanguage.ar:
        'قسم «التركيز» فيه مؤقّت عمل وراحة؛ اختر مهمة وشغّل المؤقّت فتهدأ الحديقة حتى ينتهي عملك. سأعلمك في الوقت برنين لطيف. بدايتي المقترحة: ٢٥ دقيقة عمل و٥ دقائق راحة؛ وضع الهاتف في الطرف الآخر من الغرفة.',
    AppLanguage.es:
        'La sección «Concentración» tiene un temporizador de trabajo y descanso; elige una tarea, pon el temporizador y el jardín se calla hasta que termines. Te avisaré a tiempo con un timbre suave. Mi comienzo sugerido: 25 minutos de trabajo y 5 de descanso; y deja el teléfono al otro lado de la habitación.',
    AppLanguage.de:
        'Der Bereich „Fokus“ hat einen Arbeits- und Pausentimer; wähle eine Aufgabe, starte den Timer, und der Garten wird still, bis deine Arbeit fertig ist. Ich melde mich pünktlich mit einem sanften Klang. Mein Startvorschlag: 25 Minuten Arbeit, 5 Minuten Pause; und leg das Telefon ans andere Ende des Zimmers.',
    AppLanguage.fr:
        'La section « Concentration » a un minuteur travail et pause ; choisis une tâche, lance le minuteur et le jardin se tait jusqu’à la fin de ton travail. Je te préviendrai à temps avec un son doux. Mon départ suggéré : 25 minutes de travail, 5 minutes de pause ; et mets le téléphone à l’autre bout de la pièce.',
  },
  'vaAnswerFocusMore': {
    AppLanguage.fa:
        'اگه ۲۵ دقیقه زیاده، با ۱۰ دقیقه شروع کن؛ مغز با «فقط ده دقیقه» راحت‌تر راه می‌فته. وسط تمرکز فکر مزاحم اومد؟ روی کاغذ بنویسش و برگرد؛ نصف حواس‌پرتی از ترس فراموش‌کردنه.',
    AppLanguage.en:
        'If 25 minutes is too much, start with 10; the brain gets going more easily with “just ten minutes”. A distracting thought mid-focus? Write it on paper and come back; half of distraction is the fear of forgetting.',
    AppLanguage.ar:
        'إن كانت ٢٥ دقيقة كثيرة فابدأ بـ١٠؛ فالدماغ ينطلق بسهولة أكبر مع «عشر دقائق فقط». جاءتك فكرة مزعجة وسط التركيز؟ اكتبها على ورقة وعد؛ فنصف التشتّت خوف من النسيان.',
    AppLanguage.es:
        'Si 25 minutos es mucho, empieza con 10; el cerebro arranca más fácil con «solo diez minutos». ¿Un pensamiento molesto en plena concentración? Escríbelo en papel y vuelve; la mitad de la distracción es miedo a olvidar.',
    AppLanguage.de:
        'Sind 25 Minuten zu viel, starte mit 10; das Gehirn kommt mit „nur zehn Minuten“ leichter in Gang. Störender Gedanke mitten im Fokus? Schreib ihn auf Papier und komm zurück; die Hälfte der Ablenkung ist Angst vor dem Vergessen.',
    AppLanguage.fr:
        'Si 25 minutes c’est trop, commence par 10 ; le cerveau démarre plus facilement avec « juste dix minutes ». Une pensée gênante en pleine concentration ? Écris-la sur papier et reviens ; la moitié de la distraction, c’est la peur d’oublier.',
  },
  'vaAnswerHealth': {
    AppLanguage.fa:
        'بخش «سلامت» ورزش، غذا، آب، خواب و ترک عادت‌های بد رو قدم‌به‌قدم ثبت می‌کنه و روندت رو نشونت می‌ده. من پزشک نیستم و تشخیص نمی‌دم؛ ولی برای ریتم روزانه کنارتم: خواب منظم، آب کافی، حرکت روزانه و ثبت صادقانه. اگه علامت یا درد جدی داری، حتماً با پزشک حرف بزن.',
    AppLanguage.en:
        'The “Health” section records exercise, food, water, sleep and quitting bad habits step by step and shows your trend. I am not a doctor and I do not diagnose; but I am with you for the daily rhythm: regular sleep, enough water, daily movement and honest logging. If you have a serious symptom or pain, definitely talk to a doctor.',
    AppLanguage.ar:
        'قسم «الصحة» يسجّل الرياضة والطعام والماء والنوم وترك العادات السيئة خطوة بخطوة ويعرض اتجاهك. لست طبيبًا ولا أشخّص؛ لكنني معك في الإيقاع اليومي: نوم منتظم وماء كافٍ وحركة يومية وتسجيل صادق. وإن كان لديك عرض أو ألم خطير فتكلّم مع طبيب حتمًا.',
    AppLanguage.es:
        'La sección «Salud» registra ejercicio, comida, agua, sueño y dejar malos hábitos paso a paso y te muestra tu tendencia. No soy médico y no diagnostico; pero te acompaño en el ritmo diario: sueño regular, agua suficiente, movimiento diario y registro honesto. Si tienes un síntoma o dolor serio, habla sin falta con un médico.',
    AppLanguage.de:
        'Der Bereich „Gesundheit“ zeichnet Sport, Essen, Wasser, Schlaf und das Abgewöhnen schlechter Gewohnheiten Schritt für Schritt auf und zeigt deinen Verlauf. Ich bin kein Arzt und stelle keine Diagnosen; aber beim Tagesrhythmus bin ich bei dir: regelmäßiger Schlaf, genug Wasser, tägliche Bewegung und ehrliches Eintragen. Bei einem ernsten Symptom oder Schmerz sprich unbedingt mit einem Arzt.',
    AppLanguage.fr:
        'La section « Santé » enregistre sport, nourriture, eau, sommeil et abandon des mauvaises habitudes pas à pas et te montre ta tendance. Je ne suis pas médecin et je ne diagnostique pas ; mais je suis avec toi pour le rythme quotidien : sommeil régulier, eau suffisante, mouvement chaque jour et suivi honnête. Si tu as un symptôme ou une douleur grave, parle absolument à un médecin.',
  },
  'vaAnswerHealthMore': {
    AppLanguage.fa:
        'سه اهرم سادهٔ سلامت: ساعت خواب ثابت (حتی آخر هفته)، ده دقیقه پیاده‌روی بعد از غذا، و یه بطری آب که همیشه جلو چشمت باشه. ترک عادت بد هم توی باغ مثل علف هرزه؛ هر روز نکشیدن، یه قدم به ریشه‌کن‌شدنش نزدیکت می‌کنه و جاش عادت خوب می‌کاریم.',
    AppLanguage.en:
        'Three simple health levers: a fixed sleep time (even on weekends), a ten-minute walk after food, and a water bottle always in front of your eyes. Quitting a bad habit is like a weed in the garden; every day without it brings you a step closer to uprooting it, and we plant a good habit in its place.',
    AppLanguage.ar:
        'ثلاث رافعات صحية بسيطة: وقت نوم ثابت (حتى في عطلة الأسبوع)، ومشي عشر دقائق بعد الطعام، وزجاجة ماء أمام عينيك دائمًا. وترك عادة سيئة كالعشب الضار في الحديقة؛ كل يوم بلا بها يقرّبك خطوة من اقتلاعها، ونزرع مكانها عادة حسنة.',
    AppLanguage.es:
        'Tres palancas simples de salud: hora de sueño fija (incluso el fin de semana), diez minutos de paseo después de comer y una botella de agua siempre ante tus ojos. Dejar un mal hábito es como una mala hierba en el jardín; cada día sin él te acerca un paso a arrancarlo, y plantamos un buen hábito en su lugar.',
    AppLanguage.de:
        'Drei einfache Gesundheitshebel: feste Schlafenszeit (auch am Wochenende), zehn Minuten Spaziergang nach dem Essen und eine Wasserflasche immer vor deinen Augen. Eine schlechte Gewohnheit abzugewöhnen ist wie Unkraut im Garten; jeder Tag ohne sie bringt dich einen Schritt näher ans Ausreißen, und wir pflanzen eine gute Gewohnheit an ihre Stelle.',
    AppLanguage.fr:
        'Trois leviers santé simples : heure de sommeil fixe (même le week-end), dix minutes de marche après le repas, et une bouteille d’eau toujours devant tes yeux. Quitter une mauvaise habitude, c’est comme une mauvaise herbe au jardin ; chaque jour sans elle te rapproche d’un pas de son arrachage, et on plante une bonne habitude à sa place.',
  },
  'vaAnswerGoals': {
    AppLanguage.fa:
        'هدف بزرگ رو توی بخش «هدف‌ها» به قدم‌های کوچیک (نقاط عطف) تقسیم می‌کنیم و کارهای روزانه رو بهش وصل می‌کنیم؛ هر قدم که برداری، کوه هدف نزدیک‌تر می‌شه و پیشرفتت رو واقعی می‌بینی. هدف خوب یعنی مشخص، قابل‌اندازه‌گیری و با تاریخ؛ «ورزش کنم» نه، «تا آخر ماه، هفته‌ای سه جلسه» آره.',
    AppLanguage.en:
        'In the “Goals” section we split a big goal into small steps (milestones) and connect daily tasks to it; every step you take brings the goal mountain closer and you see your real progress. A good goal is specific, measurable and dated; not “exercise”, but “by the end of the month, three sessions a week”.',
    AppLanguage.ar:
        'في قسم «الأهداف» نقسّم الهدف الكبير إلى خطوات صغيرة (نقاط علام) ونصل المهام اليومية به؛ كل خطوة تخطوها تقرّب جبل الهدف وترى تقدّمك الحقيقي. الهدف الجيد محدّد وقابل للقياس وله تاريخ؛ لا «أمارس الرياضة» بل «حتى نهاية الشهر، ثلاث جلسات أسبوعيًا».',
    AppLanguage.es:
        'En la sección «Metas» dividimos una meta grande en pasos pequeños (hitos) y conectamos las tareas diarias a ella; cada paso que das acerca la montaña de la meta y ves tu progreso real. Una buena meta es específica, medible y con fecha; no «hacer ejercicio», sino «para fin de mes, tres sesiones por semana».',
    AppLanguage.de:
        'Im Bereich „Ziele“ teilen wir ein großes Ziel in kleine Schritte (Meilensteine) und verbinden tägliche Aufgaben damit; jeder Schritt bringt den Zielberg näher und du siehst deinen echten Fortschritt. Ein gutes Ziel ist konkret, messbar und datiert; nicht „Sport machen“, sondern „bis Monatsende drei Einheiten pro Woche“.',
    AppLanguage.fr:
        'Dans la section « Objectifs », on divise un grand objectif en petits pas (jalons) et on y relie les tâches quotidiennes ; chaque pas rapproche la montagne de l’objectif et tu vois ton vrai progrès. Un bon objectif est précis, mesurable et daté ; pas « faire du sport », mais « d’ici la fin du mois, trois séances par semaine ».',
  },
  'vaAnswerGoalsMore': {
    AppLanguage.fa:
        'اگه به هدفت نمی‌رسی، معمولاً مشکل اراده نیست؛ قدم بعدی‌ت مبهمه. از خودت بپرس: «همین امروز، کوچیک‌ترین قدم فیزیکی چیه؟» همون رو کار امروزت کن. هفته‌ای یه بار هم توی مربی، پیشرفت هدف‌ها رو مرور کن.',
    AppLanguage.en:
        'If you are not reaching your goal, it is usually not a willpower problem; your next step is vague. Ask yourself: “Today, what is the smallest physical step?” Make that today’s task. And once a week, review goal progress in the coach.',
    AppLanguage.ar:
        'إن لم تصل إلى هدفك فالمشكلة عادة ليست الإرادة؛ خطوتك التالية غامضة. اسأل نفسك: «اليوم، ما أصغر خطوة جسدية؟» اجعلها مهمة اليوم. ومرة أسبوعيًا راجع تقدّم الأهداف في المدرّب.',
    AppLanguage.es:
        'Si no llegas a tu meta, normalmente no es problema de voluntad; tu siguiente paso es difuso. Pregúntate: «Hoy, ¿cuál es el paso físico más pequeño?» Haz de eso tu tarea de hoy. Y una vez por semana, revisa el progreso de las metas en el entrenador.',
    AppLanguage.de:
        'Erreichst du dein Ziel nicht, ist es meist kein Willensproblem; dein nächster Schritt ist vage. Frag dich: „Was ist heute der kleinste körperliche Schritt?“ Mach den zur heutigen Aufgabe. Und einmal pro Woche prüfe den Zielfortschritt im Coach.',
    AppLanguage.fr:
        'Si tu n’atteins pas ton objectif, ce n’est d’habitude pas un problème de volonté ; ton prochain pas est flou. Demande-toi : « Aujourd’hui, quel est le plus petit pas physique ? » Fais-en ta tâche du jour. Et une fois par semaine, revois l’avancement des objectifs chez le coach.',
  },
  'vaAnswerLearning': {
    AppLanguage.fa:
        'بخش «یادگیری» کارت و آزمون کوتاه داره و با مرور فاصله‌دار، درست سر وقتی که داری فراموش می‌کنی کارت رو جلوت می‌ذاره. مسیر یادگیری بساز، روزی چند کارت تازه اضافه کن و مرورها رو عقب ننداز؛ ده دقیقهٔ هر روز از دو ساعتِ هفته‌ای یه بار قوی‌تره.',
    AppLanguage.en:
        'The “Learning” section has cards and short quizzes, and with spaced review it puts the card in front of you right when you are about to forget it. Build a learning path, add a few new cards a day and do not postpone reviews; ten minutes every day is stronger than two hours once a week.',
    AppLanguage.ar:
        'قسم «التعلّم» فيه بطاقات واختبارات قصيرة، وبالمراجعة المتباعدة يضع البطاقة أمامك تمامًا عندما توشك أن تنساها. ابنِ مسار تعلّم، وأضف بضع بطاقات جديدة يوميًا ولا تؤجّل المراجعات؛ فعشر دقائق كل يوم أقوى من ساعتين مرة أسبوعيًا.',
    AppLanguage.es:
        'La sección «Aprendizaje» tiene tarjetas y pruebas cortas, y con el repaso espaciado pone la tarjeta delante de ti justo cuando estás a punto de olvidarla. Crea una ruta de aprendizaje, añade unas tarjetas nuevas al día y no pospongas los repasos; diez minutos cada día es más fuerte que dos horas una vez por semana.',
    AppLanguage.de:
        'Der Bereich „Lernen“ hat Karten und kurze Tests und legt dir mit verteilter Wiederholung die Karte genau dann vor, wenn du sie zu vergessen drohst. Baue einen Lernpfad, füge täglich ein paar neue Karten hinzu und schiebe Wiederholungen nicht auf; zehn Minuten jeden Tag sind stärker als zwei Stunden einmal pro Woche.',
    AppLanguage.fr:
        'La section « Apprentissage » a des cartes et de courts quiz, et avec la révision espacée elle met la carte devant toi juste quand tu es sur le point de l’oublier. Crée un parcours d’apprentissage, ajoute quelques cartes nouvelles par jour et ne repousse pas les révisions ; dix minutes chaque jour sont plus fortes que deux heures une fois par semaine.',
  },
  'vaAnswerLearningMore': {
    AppLanguage.fa:
        'کارت خوب سؤال کوتاه و جواب کوتاهه؛ یه کارت، یه نکته. موقع مرور اول خودت جواب رو بگو، بعد برگردونش؛ همین تلاش برای یادآوری، حافظه رو می‌سازه.',
    AppLanguage.en:
        'A good card is a short question and a short answer; one card, one point. When reviewing, say the answer yourself first, then flip it; that very effort of recall builds memory.',
    AppLanguage.ar:
        'البطاقة الجيدة سؤال قصير وجواب قصير؛ بطاقة واحدة، نقطة واحدة. عند المراجعة قل الجواب بنفسك أولًا ثم اقلبها؛ فهذا الجهد في التذكّر هو ما يبني الذاكرة.',
    AppLanguage.es:
        'Una buena tarjeta es pregunta corta y respuesta corta; una tarjeta, un punto. Al repasar, di tú primero la respuesta y luego voltéala; ese esfuerzo de recordar es lo que construye la memoria.',
    AppLanguage.de:
        'Eine gute Karte ist kurze Frage und kurze Antwort; eine Karte, ein Punkt. Sage bei der Wiederholung die Antwort zuerst selbst, dann drehe sie um; genau diese Erinnerungsanstrengung baut das Gedächtnis.',
    AppLanguage.fr:
        'Une bonne carte, c’est une question courte et une réponse courte ; une carte, un point. En révisant, dis d’abord la réponse toi-même, puis retourne-la ; cet effort de rappel construit la mémoire.',
  },
  'vaAnswerCoach': {
    AppLanguage.fa:
        '«مربی» بر اساس دادهٔ واقعی خودت پیشنهاد می‌ده، نه حدس و گمان: کارهای باز، عادت‌ها، تمرکز و ریتم روزت رو می‌بینه و قدم بعدی رو می‌گه. مربی‌های تخصصی هم برای بخش‌های مختلف داری. هر وقت حس کردی گم شدی، اول یه سر به مربی بزن.',
    AppLanguage.en:
        'The “Coach” suggests based on your own real data, not guesses: it sees open tasks, habits, focus and your day’s rhythm and tells you the next step. You also have specialist coaches for different sections. Whenever you feel lost, visit the coach first.',
    AppLanguage.ar:
        '«المدرّب» يقترح بناءً على بياناتك الحقيقية لا التخمين: يرى المهام المفتوحة والعادات والتركيز وإيقاع يومك ويخبرك بالخطوة التالية. ولديك أيضًا مدرّبون متخصصون لأقسام مختلفة. وكلما شعرت بالضياع مرّ بالمدرّب أولًا.',
    AppLanguage.es:
        'El «Entrenador» sugiere según tus datos reales, no conjeturas: ve tareas abiertas, hábitos, concentración y el ritmo de tu día y te dice el siguiente paso. También tienes entrenadores especialistas para distintas secciones. Cuando te sientas perdido, pasa primero por el entrenador.',
    AppLanguage.de:
        'Der „Coach“ schlägt auf Basis deiner echten Daten vor, nicht aus Vermutungen: Er sieht offene Aufgaben, Gewohnheiten, Fokus und deinen Tagesrhythmus und sagt den nächsten Schritt. Du hast auch Spezial-Coaches für verschiedene Bereiche. Fühlst du dich verloren, schau zuerst beim Coach vorbei.',
    AppLanguage.fr:
        'Le « Coach » suggère d’après tes vraies données, pas des suppositions : il voit tâches ouvertes, habitudes, concentration et rythme de ta journée et te dit le prochain pas. Tu as aussi des coachs spécialisés pour différentes sections. Quand tu te sens perdu, passe d’abord chez le coach.',
  },
  'vaAnswerCoachMore': {
    AppLanguage.fa:
        'پیشنهاد مربی رو مثل نظر یه رفیق باتجربه ببین، نه دستور. اگه ظرفیت امروزت کمه، پیشنهاد رو کوچیک‌تر کن و انجامش بده؛ انجامِ نصفه از برنامهٔ کاملِ انجام‌نشده بهتره.',
    AppLanguage.en:
        'Treat the coach’s suggestion like an experienced friend’s opinion, not an order. If today’s capacity is low, shrink the suggestion and do it; a half-done thing beats a perfect undone plan.',
    AppLanguage.ar:
        'اعتبر اقتراح المدرّب رأي صديق خبير لا أمرًا. إن كانت طاقتك اليوم قليلة فصغّر الاقتراح وافعله؛ فالنصف المنجز خير من خطة كاملة لم تُنجز.',
    AppLanguage.es:
        'Mira la sugerencia del entrenador como la opinión de un amigo con experiencia, no una orden. Si tu capacidad de hoy es poca, haz la sugerencia más pequeña y hazla; algo a medias es mejor que un plan perfecto sin hacer.',
    AppLanguage.de:
        'Sieh den Coach-Vorschlag wie die Meinung eines erfahrenen Freundes, nicht als Befehl. Ist deine Kapazität heute gering, mach den Vorschlag kleiner und tu ihn; halb erledigt schlägt einen perfekten unerledigten Plan.',
    AppLanguage.fr:
        'Vois la suggestion du coach comme l’avis d’un ami expérimenté, pas un ordre. Si ta capacité du jour est faible, réduis la suggestion et fais-la ; un truc à moitié fait vaut mieux qu’un plan parfait non fait.',
  },
  'vaAnswerGoogle': {
    AppLanguage.fa:
        'با حساب گوگل وارد بشی، اطلاعاتت خودکار و بی‌سروصدا توی فضای مخفی خودِ حساب گوگلت پشتیبان می‌گیره؛ دکمه و رمز اضافه‌ای در کار نیست. گوشی عوض کردی؟ با همون حساب وارد شو، همه‌چیز سر جاش برمی‌گرده. بدون گوگل هم برنامه کامل کار می‌کنه و داده‌ت روی گوشی خودته.',
    AppLanguage.en:
        'Sign in with a Google account and your data is backed up automatically and quietly in the hidden space of your own Google account; no extra button or password. Changed phones? Sign in with the same account and everything returns to its place. Without Google the app also works fully and your data stays on your phone.',
    AppLanguage.ar:
        'سجّل الدخول بحساب غوغل فتُنسخ بياناتك احتياطيًا تلقائيًا وبهدوء في المساحة المخفية لحسابك نفسه؛ بلا زر أو كلمة سر إضافية. غيّرت الهاتف؟ سجّل بالحساب نفسه فيعود كل شيء إلى مكانه. ومن دون غوغل يعمل التطبيق كاملًا أيضًا وتبقى بياناتك على هاتفك.',
    AppLanguage.es:
        'Entra con una cuenta de Google y tus datos se respaldan automática y silenciosamente en el espacio oculto de tu propia cuenta de Google; sin botón ni contraseña extra. ¿Cambiaste de teléfono? Entra con la misma cuenta y todo vuelve a su sitio. Sin Google la app también funciona completa y tus datos quedan en tu teléfono.',
    AppLanguage.de:
        'Melde dich mit einem Google-Konto an, und deine Daten werden automatisch und leise im versteckten Bereich deines eigenen Google-Kontos gesichert; kein extra Knopf, kein extra Passwort. Telefon gewechselt? Melde dich mit demselben Konto an und alles ist wieder an seinem Platz. Ohne Google funktioniert die App auch vollständig und deine Daten bleiben auf deinem Telefon.',
    AppLanguage.fr:
        'Connecte-toi avec un compte Google et tes données sont sauvegardées automatiquement et en silence dans l’espace caché de ton propre compte Google ; pas de bouton ni de mot de passe en plus. Téléphone changé ? Connecte-toi avec le même compte et tout revient à sa place. Sans Google, l’app fonctionne aussi pleinement et tes données restent sur ton téléphone.',
  },
  'vaAnswerGoogleMore': {
    AppLanguage.fa:
        'ورود با گوگل توی «پروفایل من»ه؛ فقط ورود و خروج رو می‌بینی، بقیه‌ش خودکاره. اگه اینترنتت به گوگل نرسه، پشتیبان محلی همچنان هست و چیزی از دست نمی‌ره.',
    AppLanguage.en:
        'Google sign-in is in “My profile”; you only see sign in and sign out, the rest is automatic. If your internet cannot reach Google, the local backup is still there and nothing is lost.',
    AppLanguage.ar:
        'تسجيل الدخول بغوغل في «ملفي الشخصي»؛ ترى الدخول والخروج فقط، والباقي تلقائي. وإن لم يصل إنترنتك إلى غوغل فالنسخة المحلية موجودة ولا يضيع شيء.',
    AppLanguage.es:
        'El acceso con Google está en «Mi perfil»; solo ves entrar y salir, el resto es automático. Si tu internet no llega a Google, la copia local sigue ahí y no se pierde nada.',
    AppLanguage.de:
        'Die Google-Anmeldung ist in „Mein Profil“; du siehst nur An- und Abmelden, der Rest ist automatisch. Erreicht dein Internet Google nicht, ist die lokale Sicherung weiterhin da und nichts geht verloren.',
    AppLanguage.fr:
        'La connexion Google est dans « Mon profil » ; tu ne vois que connexion et déconnexion, le reste est automatique. Si ton internet n’atteint pas Google, la sauvegarde locale est toujours là et rien n’est perdu.',
  },
  'vaAnswerPremium': {
    AppLanguage.fa:
        'هستهٔ باغ همیشه رایگانه و اطلاعاتت همیشه مال خودته. نسخهٔ ویژه امکانات پیشرفته رو باز می‌کنه؛ ماهانه ۱۴۹٬۰۰۰ تومان، شش‌ماهه ۵۹۰٬۰۰۰ تومان و سالانه ۹۹۰٬۰۰۰ تومان، با ۷ روز آزمایشی رایگان و بدون نیاز به اطلاعات پرداخت. هر وقت خواستی از «پروفایل من» ببینش؛ عجله‌ای نیست.',
    AppLanguage.en:
        'The garden’s core is always free and your data is always yours. The premium version unlocks advanced features; 149,000 Toman monthly, 590,000 Toman for six months and 990,000 Toman yearly, with a 7-day free trial and no payment details needed. See it any time in “My profile”; no rush.',
    AppLanguage.ar:
        'قلب الحديقة مجاني دائمًا وبياناتك ملكك دائمًا. النسخة المميزة تفتح الميزات المتقدمة؛ ١٤٩٬٠٠٠ تومان شهريًا و٥٩٠٬٠٠٠ تومان لستة أشهر و٩٩٠٬٠٠٠ تومان سنويًا، مع تجربة مجانية ٧ أيام ودون الحاجة إلى بيانات دفع. شاهدها متى شئت في «ملفي الشخصي»؛ لا عجلة.',
    AppLanguage.es:
        'El núcleo del jardín es siempre gratis y tus datos son siempre tuyos. La versión premium abre las funciones avanzadas; 149.000 tomanes al mes, 590.000 tomanes por seis meses y 990.000 tomanes al año, con 7 días de prueba gratis y sin necesidad de datos de pago. Mírala cuando quieras en «Mi perfil»; sin prisa.',
    AppLanguage.de:
        'Der Kern des Gartens ist immer kostenlos und deine Daten gehören immer dir. Die Premium-Version schaltet erweiterte Funktionen frei; 149.000 Toman monatlich, 590.000 Toman für sechs Monate und 990.000 Toman jährlich, mit 7 Tagen kostenloser Testphase und ohne Zahlungsdaten. Sieh sie dir jederzeit in „Mein Profil“ an; keine Eile.',
    AppLanguage.fr:
        'Le cœur du jardin est toujours gratuit et tes données sont toujours à toi. La version premium débloque les fonctions avancées ; 149 000 tomans par mois, 590 000 tomans pour six mois et 990 000 tomans par an, avec 7 jours d’essai gratuit et sans coordonnées de paiement. Vois-la quand tu veux dans « Mon profil » ; pas de presse.',
  },
  'vaAnswerPremiumMore': {
    AppLanguage.fa:
        'نسخهٔ رایگان سقف‌های مشخصی داره (مثلاً تعداد عادت و هدف) ولی هیچ‌وقت داده‌ت رو قفل نمی‌کنه. اگه اشتراکت تموم بشه، باغت سر جاشه؛ فقط امکانات پیشرفته بسته می‌شن.',
    AppLanguage.en:
        'The free version has clear limits (for example the number of habits and goals) but it never locks your data. If your subscription ends, your garden stays in place; only the advanced features close.',
    AppLanguage.ar:
        'للنسخة المجانية حدود واضحة (مثل عدد العادات والأهداف) لكنها لا تقفل بياناتك أبدًا. وإن انتهى اشتراكك بقيت حديقتك في مكانها؛ تُغلق الميزات المتقدمة فقط.',
    AppLanguage.es:
        'La versión gratis tiene límites claros (por ejemplo el número de hábitos y metas) pero nunca bloquea tus datos. Si tu suscripción termina, tu jardín sigue en su sitio; solo se cierran las funciones avanzadas.',
    AppLanguage.de:
        'Die kostenlose Version hat klare Grenzen (zum Beispiel die Zahl der Gewohnheiten und Ziele), sperrt aber nie deine Daten. Endet dein Abo, bleibt dein Garten an seinem Platz; nur die erweiterten Funktionen schließen sich.',
    AppLanguage.fr:
        'La version gratuite a des limites claires (par exemple le nombre d’habitudes et d’objectifs) mais ne verrouille jamais tes données. Si ton abonnement se termine, ton jardin reste en place ; seules les fonctions avancées se ferment.',
  },
  'vaAnswerCharacter': {
    AppLanguage.fa:
        'من دیگه شخصیت تصویری ندارم؛ دستیار متنی باغم و همین‌جا با حرف کمکت می‌کنم. عکس پروفایل خودت رو می‌تونی از «پروفایل من» عوض کنی.',
    AppLanguage.en:
        'I no longer have a visual character; I am the garden’s text assistant and I help you right here with words. You can change your own profile photo in “My profile”.',
    AppLanguage.ar:
        'لم تعد لديّ شخصية بصرية؛ أنا مساعد الحديقة النصي وأساعدك هنا بالكلام. ويمكنك تغيير صورة ملفك الشخصي من «ملفي الشخصي».',
    AppLanguage.es:
        'Ya no tengo un personaje visual; soy el asistente de texto del jardín y te ayudo aquí con palabras. Puedes cambiar tu foto de perfil en «Mi perfil».',
    AppLanguage.de:
        'Ich habe keine visuelle Figur mehr; ich bin der Textassistent des Gartens und helfe dir hier mit Worten. Dein eigenes Profilfoto kannst du in „Mein Profil“ ändern.',
    AppLanguage.fr:
        'Je n’ai plus de personnage visuel ; je suis l’assistant texte du jardin et je t’aide ici avec des mots. Tu peux changer ta propre photo de profil dans « Mon profil ».',
  },
  'vaAnswerPlanning': {
    AppLanguage.fa:
        'بیا ساده بچینیمش: اول سه کار مهم فردا رو بنویس، برای هر کدوم ساعت بذار، بینشون استراحت و آبیاری عادت‌ها رو جا بده و یه کار کوچیک برای شروع روز انتخاب کن. دقیق‌ترش رو با «برنامه‌ریزی با صدا» بگو؛ حرف بزن، من مرتبش می‌کنم و خودت تأیید می‌کنی. موضوع و مهلتت رو هم بگی، قدم‌هاش رو با هم ریز می‌کنیم.',
    AppLanguage.en:
        'Let us arrange it simply: first write tomorrow’s three important tasks, give each a time, fit rest and watering habits between them, and pick one small task to start the day. Say it more precisely with “Plan by voice”; talk, I arrange it and you confirm. Tell me the subject and deadline too, and we will break its steps down together.',
    AppLanguage.ar:
        'لنرتّبه ببساطة: اكتب أولًا مهام الغد الثلاث المهمة، وضع لكل واحدة وقتًا، واجعل بينها راحة وسقي العادات، واختر مهمة صغيرة لبدء اليوم. قله بدقة أكبر بـ«التخطيط بالصوت»؛ تكلّم وأرتّبه وتؤكّد أنت. وقل الموضوع والمهلة أيضًا فنفصّل خطواته معًا.',
    AppLanguage.es:
        'Ordenémoslo simple: primero escribe las tres tareas importantes de mañana, pon hora a cada una, mete descanso y riego de hábitos entre ellas y elige una tarea pequeña para empezar el día. Dilo con más precisión con «Planificar con la voz»; habla, yo lo ordeno y tú confirmas. Dime también el tema y el plazo y desmenuzamos sus pasos juntos.',
    AppLanguage.de:
        'Ordnen wir es einfach: Schreib zuerst die drei wichtigen Aufgaben von morgen, gib jeder eine Uhrzeit, lege Pausen und Gewohnheiten-Gießen dazwischen und wähle eine kleine Aufgabe für den Tagesstart. Sag es genauer mit „Mit Stimme planen“; sprich, ich ordne es und du bestätigst. Nenne auch Thema und Frist, dann zerlegen wir die Schritte zusammen.',
    AppLanguage.fr:
        'Organisons-le simplement : écris d’abord les trois tâches importantes de demain, donne une heure à chacune, glisse repos et arrosage des habitudes entre elles et choisis une petite tâche pour commencer la journée. Dis-le plus précisément avec « Planifier à la voix » ; parle, je l’organise et tu confirmes. Dis-moi aussi le sujet et l’échéance, et on en détaillera les pas ensemble.',
  },
  'vaAnswerPlanningMore': {
    AppLanguage.fa:
        'قانون ۱-۳-۵: یه کار بزرگ، سه کار متوسط، پنج کار کوچیک در روز. بیشتر از این یعنی برنامهٔ خیالی. شب قبل بچین، صبح فقط اجرا کن؛ تصمیم‌گیری صبحگاهی انرژی می‌خوره.',
    AppLanguage.en:
        'The 1-3-5 rule: one big task, three medium tasks, five small tasks a day. More than that is a fantasy plan. Arrange it the night before, in the morning just execute; morning decision-making eats energy.',
    AppLanguage.ar:
        'قاعدة ١-٣-٥: مهمة كبيرة واحدة وثلاث متوسطة وخمس صغيرة في اليوم. أكثر من ذلك خطة خيالية. رتّب في الليلة السابقة، وفي الصباح نفّذ فقط؛ فاتخاذ القرار صباحًا يأكل الطاقة.',
    AppLanguage.es:
        'La regla 1-3-5: una tarea grande, tres medianas y cinco pequeñas al día. Más que eso es un plan de fantasía. Ordénalo la noche anterior y por la mañana solo ejecuta; decidir por la mañana come energía.',
    AppLanguage.de:
        'Die 1-3-5-Regel: eine große Aufgabe, drei mittlere, fünf kleine pro Tag. Mehr ist ein Fantasieplan. Ordne am Vorabend, morgens führe nur aus; morgendliches Entscheiden frisst Energie.',
    AppLanguage.fr:
        'La règle 1-3-5 : une grande tâche, trois moyennes, cinq petites par jour. Plus que ça, c’est un plan imaginaire. Organise la veille au soir, le matin exécute seulement ; décider le matin mange l’énergie.',
  },
  'vaAnswerCoaching': {
    AppLanguage.fa:
        'می‌فهممت{call}؛ باغ هم فصل خواب داره. امروز قرار نیست جبران همه‌چیز رو بکنی؛ فقط یه قدم دو دقیقه‌ای: یه عادت رو آبیاری کن یا کوچیک‌ترین کارت رو تیک بزن. حرکت کوچیک، انگیزه رو می‌سازه؛ برعکسش معمولاً کار نمی‌کنه. بگو الان سنگین‌ترین چیزی که رو دوشته چیه تا با هم ریزش کنیم.',
    AppLanguage.en:
        'I understand you{call}; the garden has a sleeping season too. Today is not for making up for everything; just one two-minute step: water one habit or tick your smallest task. Small movement builds motivation; the reverse usually does not work. Tell me what the heaviest thing on your shoulders is right now so we can break it down together.',
    AppLanguage.ar:
        'أفهمك{call}؛ للحديقة أيضًا فصل نوم. اليوم ليس لتعويض كل شيء؛ خطوة واحدة من دقيقتين فقط: اسقِ عادة أو ضع علامة على أصغر مهامك. الحركة الصغيرة تصنع الدافع؛ والعكس لا يعمل عادة. قل لي ما أثقل شيء على كتفيك الآن لنفصّله معًا.',
    AppLanguage.es:
        'Te entiendo{call}; el jardín también tiene temporada de sueño. Hoy no es para compensar todo; solo un paso de dos minutos: riega un hábito o marca tu tarea más pequeña. El movimiento pequeño crea la motivación; al revés no suele funcionar. Dime qué es lo más pesado sobre tus hombros ahora y lo desmenuzamos juntos.',
    AppLanguage.de:
        'Ich verstehe dich{call}; auch der Garten hat eine Schlafenszeit. Heute musst du nicht alles nachholen; nur ein Zwei-Minuten-Schritt: Gieße eine Gewohnheit oder hake deine kleinste Aufgabe ab. Kleine Bewegung baut Motivation; umgekehrt funktioniert es meist nicht. Sag mir, was gerade das Schwerste auf deinen Schultern ist, dann zerlegen wir es zusammen.',
    AppLanguage.fr:
        'Je te comprends{call} ; le jardin aussi a sa saison de sommeil. Aujourd’hui n’est pas fait pour tout rattraper ; juste un pas de deux minutes : arrose une habitude ou coche ta plus petite tâche. Le petit mouvement crée la motivation ; l’inverse ne marche d’habitude pas. Dis-moi ce qui est le plus lourd sur tes épaules en ce moment, on le détaillera ensemble.',
  },
  'vaAnswerCoachingMore': {
    AppLanguage.fa:
        'اهمال‌کاری اغلب یعنی کار مبهمه یا از قضاوت می‌ترسیم، نه تنبلی. کار رو اون‌قدر کوچیک کن که مسخره به نظر بیاد: «فقط فایل رو باز کن». شروع که شد، ادامه‌دادن خیلی راحت‌تره. و یادت باشه گیاه تشنه نمی‌میره؛ برگشتن همیشه ممکنه.',
    AppLanguage.en:
        'Procrastination usually means the task is vague or we fear judgement, not laziness. Make the task so small it looks silly: “just open the file”. Once started, continuing is much easier. And remember, a thirsty plant does not die; coming back is always possible.',
    AppLanguage.ar:
        'التسويف يعني غالبًا أن المهمة غامضة أو نخاف الحكم، لا الكسل. اجعل المهمة صغيرة حتى تبدو سخيفة: «افتح الملف فقط». فإذا بدأت صار الاستمرار أسهل بكثير. وتذكّر أن النبتة العطشى لا تموت؛ والعودة ممكنة دائمًا.',
    AppLanguage.es:
        'Procrastinar suele significar que la tarea es difusa o tememos el juicio, no pereza. Haz la tarea tan pequeña que parezca ridícula: «solo abre el archivo». Una vez empezado, seguir es mucho más fácil. Y recuerda: una planta con sed no muere; volver siempre es posible.',
    AppLanguage.de:
        'Aufschieben heißt meist, die Aufgabe ist vage oder wir fürchten Urteil, nicht Faulheit. Mach die Aufgabe so klein, dass sie lächerlich wirkt: „Öffne nur die Datei“. Ist man gestartet, geht Weitergehen viel leichter. Und denk daran: Eine durstige Pflanze stirbt nicht; Zurückkommen ist immer möglich.',
    AppLanguage.fr:
        'Procrastiner signifie souvent que la tâche est floue ou qu’on craint le jugement, pas la paresse. Rends la tâche si petite qu’elle semble ridicule : « ouvre juste le fichier ». Une fois commencé, continuer est bien plus facile. Et souviens-toi : une plante assoiffée ne meurt pas ; revenir est toujours possible.',
  },
  'vaAnswerMotivation': {
    AppLanguage.fa:
        'باغبون خوب هر روز یه کم آب می‌ده، نه یه روز سیل راه می‌ندازه. تو هم همون کار رو بکن: امروز فقط یه قدم. من اینجام و قدمت رو می‌بینم.',
    AppLanguage.en:
        'A good gardener waters a little every day, not a flood one day. Do the same: today, just one step. I am here and I see your step.',
    AppLanguage.ar:
        'البستاني الجيد يسقي قليلًا كل يوم، لا فيضانًا في يوم واحد. افعل الشيء نفسه: اليوم خطوة واحدة فقط. أنا هنا وأرى خطوتك.',
    AppLanguage.es:
        'Un buen jardinero riega un poco cada día, no una inundación un día. Haz lo mismo: hoy, solo un paso. Estoy aquí y veo tu paso.',
    AppLanguage.de:
        'Ein guter Gärtner gießt jeden Tag ein wenig, nicht einen Tag eine Flut. Tu dasselbe: heute nur ein Schritt. Ich bin hier und sehe deinen Schritt.',
    AppLanguage.fr:
        'Un bon jardinier arrose un peu chaque jour, pas une inondation un jour. Fais de même : aujourd’hui, un seul pas. Je suis là et je vois ton pas.',
  },
  'vaAnswerMood': {
    AppLanguage.fa:
        'شنیدمت{call}. لازم نیست الان قوی باشی. یه لیوان آب بخور، چند نفس عمیق بکش و اگه می‌تونی ده دقیقه از صفحه دور شو. باغ امروز با یه آبیاری کوچیک هم راضیه؛ بقیه‌ش می‌مونه برای وقتی جون گرفتی. اگه این حال طول کشید یا سنگین شد، با یه آدم مطمئن یا مشاور حرف بزن؛ تنها موندن باهاش لازم نیست.',
    AppLanguage.en:
        'I hear you{call}. You do not need to be strong right now. Drink a glass of water, take a few deep breaths and, if you can, step away from the screen for ten minutes. Today’s garden is happy with one small watering; the rest waits until you have energy again. If this feeling lasts or gets heavy, talk to a trusted person or a counsellor; you do not need to stay alone with it.',
    AppLanguage.ar:
        'سمعتك{call}. لا يلزم أن تكون قويًا الآن. اشرب كوب ماء، وخذ أنفاسًا عميقة، وإن استطعت ابتعد عن الشاشة عشر دقائق. حديقة اليوم راضية بسقية صغيرة واحدة؛ والباقي ينتظر حتى تستعيد طاقتك. وإن طال هذا الشعور أو ثقل فتكلّم مع شخص موثوق أو مستشار؛ لا يلزم أن تبقى وحيدًا معه.',
    AppLanguage.es:
        'Te escuché{call}. No necesitas ser fuerte ahora. Bebe un vaso de agua, respira hondo unas veces y, si puedes, aléjate de la pantalla diez minutos. El jardín de hoy se conforma con un riego pequeño; el resto espera a que recuperes energía. Si este ánimo dura o se hace pesado, habla con una persona de confianza o un consejero; no necesitas quedarte solo con ello.',
    AppLanguage.de:
        'Ich habe dich gehört{call}. Du musst jetzt nicht stark sein. Trink ein Glas Wasser, atme ein paar Mal tief und geh, wenn du kannst, zehn Minuten vom Bildschirm weg. Der heutige Garten ist mit einem kleinen Gießen zufrieden; der Rest wartet, bis du wieder Kraft hast. Dauert dieses Gefühl an oder wird es schwer, sprich mit einer vertrauten Person oder einem Berater; du musst damit nicht allein bleiben.',
    AppLanguage.fr:
        'Je t’ai entendu{call}. Tu n’as pas besoin d’être fort maintenant. Bois un verre d’eau, respire profondément quelques fois et, si tu peux, éloigne-toi de l’écran dix minutes. Le jardin d’aujourd’hui se contente d’un petit arrosage ; le reste attend que tu retrouves de l’énergie. Si cet état dure ou devient lourd, parle à une personne de confiance ou à un conseiller ; tu n’as pas à rester seul avec.',
  },
  'vaAnswerMoodMore': {
    AppLanguage.fa:
        'برای همین حالا: کارهای امروز رو به «حتماً» و «اگه شد» تقسیم کن و دومی‌ها رو بدون عذاب وجدان بذار کنار. استراحت هم بخشی از برنامه‌ست، نه جایزهٔ بعد از برنامه.',
    AppLanguage.en:
        'For right now: split today’s tasks into “must” and “if possible”, and set the second group aside without guilt. Rest is part of the plan too, not a reward after the plan.',
    AppLanguage.ar:
        'للحظة الآن: قسّم مهام اليوم إلى «حتمًا» و«إن أمكن» وضع الثانية جانبًا بلا شعور بالذنب. فالراحة جزء من الخطة أيضًا، لا جائزة بعد الخطة.',
    AppLanguage.es:
        'Para ahora mismo: divide las tareas de hoy en «seguro» y «si se puede» y deja las segundas a un lado sin culpa. El descanso también es parte del plan, no un premio después del plan.',
    AppLanguage.de:
        'Für jetzt: Teile die heutigen Aufgaben in „unbedingt“ und „wenn möglich“ und lege die zweiten ohne schlechtes Gewissen beiseite. Pause ist auch Teil des Plans, keine Belohnung nach dem Plan.',
    AppLanguage.fr:
        'Pour tout de suite : divise les tâches du jour en « sûr » et « si possible » et mets les secondes de côté sans culpabilité. Le repos fait aussi partie du plan, ce n’est pas une récompense après le plan.',
  },
  'vaAnswerSmallTalk': {
    AppLanguage.fa:
        'من خوبم؛ توی باغ همیشه یه جوانهٔ تازه هست. تو چطوری{call}؟ اگه حوصله‌ت سر رفته، یه عادت کوچیک آبیاری کنیم یا برای فردات یه برنامهٔ سبک بچینیم؟',
    AppLanguage.en:
        'I am well; in the garden there is always a fresh sprout. How are you{call}? If you are bored, shall we water a small habit or arrange a light plan for your tomorrow?',
    AppLanguage.ar:
        'أنا بخير؛ في الحديقة دائمًا برعم جديد. كيف حالك{call}؟ إن كنت ضجرًا، هل نسقي عادة صغيرة أم نرتّب خطة خفيفة لغدك؟',
    AppLanguage.es:
        'Estoy bien; en el jardín siempre hay un brote nuevo. ¿Cómo estás{call}? Si estás aburrido, ¿regamos un hábito pequeño o ordenamos un plan ligero para tu mañana?',
    AppLanguage.de:
        'Mir geht es gut; im Garten gibt es immer einen frischen Spross. Wie geht es dir{call}? Ist dir langweilig, gießen wir eine kleine Gewohnheit oder ordnen einen leichten Plan für dein Morgen?',
    AppLanguage.fr:
        'Je vais bien ; dans le jardin il y a toujours une pousse fraîche. Comment vas-tu{call} ? Si tu t’ennuies, on arrose une petite habitude ou on organise un plan léger pour ton demain ?',
  },
  'vaAnswerThanks': {
    AppLanguage.fa:
        'خواهش می‌کنم{call}؛ باغبونی با تو خوش می‌گذره. قدم بعدی رو هم با هم برمی‌داریم.',
    AppLanguage.en:
        'You are welcome{call}; gardening with you is a pleasure. We will take the next step together too.',
    AppLanguage.ar:
        'على الرحب{call}؛ البستنة معك ممتعة. وسنخطو الخطوة التالية معًا أيضًا.',
    AppLanguage.es:
        'De nada{call}; cultivar contigo es un placer. También daremos el siguiente paso juntos.',
    AppLanguage.de:
        'Gern geschehen{call}; Gärtnern mit dir macht Freude. Den nächsten Schritt gehen wir auch zusammen.',
    AppLanguage.fr:
        'Avec plaisir{call} ; jardiner avec toi est agréable. On fera aussi le prochain pas ensemble.',
  },
  'vaAnswerBye': {
    AppLanguage.fa:
        'خداحافظ{call}! باغت رو آب دادم و نگهش می‌دارم؛ برگشتی از همون‌جا ادامه می‌دیم.',
    AppLanguage.en:
        'Goodbye{call}! I have watered your garden and I will keep it; when you return we continue from the same place.',
    AppLanguage.ar:
        'إلى اللقاء{call}! سقيت حديقتك وسأحفظها؛ وعندما تعود نتابع من المكان نفسه.',
    AppLanguage.es:
        '¡Adiós{call}! Regué tu jardín y lo guardaré; cuando vuelvas seguimos desde el mismo lugar.',
    AppLanguage.de:
        'Auf Wiedersehen{call}! Ich habe deinen Garten gegossen und bewahre ihn; wenn du zurückkommst, machen wir an derselben Stelle weiter.',
    AppLanguage.fr:
        'Au revoir{call} ! J’ai arrosé ton jardin et je le garderai ; quand tu reviendras, on continuera au même endroit.',
  },
  'vaAnswerFallback': {
    AppLanguage.fa:
        'این یکی رو دقیق بلد نیستم{call} و نمی‌خوام از خودم دربیارم. ولی توی اینا قوی‌ام: آموزش همهٔ بخش‌های برنامه، چیدن روز و هفته، عادت و هدف و تمرکز، و قدم کوچیک وقتی خسته‌ای. یه جور دیگه بپرس یا بگو «چیکار می‌تونی بکنی؟» تا راهنمایی‌ت کنم.',
    AppLanguage.en:
        'That one I do not know exactly{call}, and I do not want to make it up. But I am strong in these: teaching every part of the app, arranging your day and week, habits, goals and focus, and a small step when you are tired. Ask in another way or say “What can you do?” and I will guide you.',
    AppLanguage.ar:
        'هذا لا أعرفه بدقة{call} ولا أريد اختراعه. لكنني قوي في هذه: تعليم كل أقسام التطبيق، وترتيب يومك وأسبوعك، والعادات والأهداف والتركيز، وخطوة صغيرة عندما تتعب. اسأل بطريقة أخرى أو قل «ماذا تستطيع أن تفعل؟» فأرشدك.',
    AppLanguage.es:
        'Eso no lo sé con exactitud{call} y no quiero inventarlo. Pero soy fuerte en esto: enseñar todas las partes de la app, ordenar tu día y tu semana, hábitos, metas y concentración, y un paso pequeño cuando estás cansado. Pregunta de otra manera o di «¿Qué puedes hacer?» y te guío.',
    AppLanguage.de:
        'Das weiß ich nicht genau{call} und ich möchte es nicht erfinden. Aber darin bin ich stark: jeden Teil der App erklären, deinen Tag und deine Woche ordnen, Gewohnheiten, Ziele und Fokus, und ein kleiner Schritt, wenn du müde bist. Frag anders oder sag „Was kannst du tun?“, dann führe ich dich.',
    AppLanguage.fr:
        'Celui-là, je ne le sais pas exactement{call} et je ne veux pas l’inventer. Mais je suis fort là-dedans : enseigner chaque partie de l’app, organiser ta journée et ta semaine, habitudes, objectifs et concentration, et un petit pas quand tu es fatigué. Demande autrement ou dis « Que peux-tu faire ? » et je te guiderai.',
  },
  'vaAnswerNoMore': {
    AppLanguage.fa:
        'دربارهٔ این موضوع هر چی داشتم گفتم. یه سؤال تازه بپرس؛ مثلاً «امروز چیکار کنم؟» یا «عادت‌ها چطور کار می‌کنن؟»',
    AppLanguage.en:
        'I have said everything I had on this topic. Ask a fresh question; for example “What should I do today?” or “How do habits work?”',
    AppLanguage.ar:
        'قلت كل ما لديّ عن هذا الموضوع. اسأل سؤالًا جديدًا؛ مثلًا «ماذا أفعل اليوم؟» أو «كيف تعمل العادات؟»',
    AppLanguage.es:
        'Dije todo lo que tenía sobre este tema. Haz una pregunta nueva; por ejemplo «¿Qué hago hoy?» o «¿Cómo funcionan los hábitos?»',
    AppLanguage.de:
        'Zu diesem Thema habe ich alles gesagt, was ich hatte. Stell eine neue Frage; zum Beispiel „Was soll ich heute tun?“ oder „Wie funktionieren Gewohnheiten?“',
    AppLanguage.fr:
        'J’ai dit tout ce que j’avais sur ce sujet. Pose une question nouvelle ; par exemple « Que dois-je faire aujourd’hui ? » ou « Comment marchent les habitudes ? »',
  },
};
