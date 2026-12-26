import 'app_locale.dart';

/// UX round 1.4.0 strings: undo confirmations for money/notes
/// deletes, inline form validation, empty-state primary actions
/// and the overview one-tap quick actions. Display copy only;
/// `{0}` templates are filled by the getters below.
extension UxStrings on AppStrings {
  /// Money row deleted; the Undo action sits beside this.
  String get uxTransactionDeleted => _ux(language, 'uxTransactionDeleted');

  /// Note/journal row deleted; the Undo action sits beside this.
  String get uxNoteDeleted => _ux(language, 'uxNoteDeleted');

  /// Inline error under the money quick-capture field.
  String get uxAmountRequired => _ux(language, 'uxAmountRequired');

  /// Inline error under the note/journal composer.
  String get uxNoteRequired => _ux(language, 'uxNoteRequired');

  /// Empty-ledger primary action: focus the quick-capture field.
  String get uxAddFirstTransaction => _ux(language, 'uxAddFirstTransaction');

  /// Empty-notes primary action: focus the composer.
  String get uxWriteFirstNote => _ux(language, 'uxWriteFirstNote');

  /// Overview quick-actions section title.
  String get uxQuickActions => _ux(language, 'uxQuickActions');

  /// Overview: jump to plan quick-add.
  String get uxAddTask => _ux(language, 'uxAddTask');

  /// Overview: one-tap water log, e.g. «+۲۵۰ آب» (digits localized
  /// by the caller through [AppStrings.number]).
  String uxAddWater(String amount) =>
      _ux(language, 'uxAddWater').replaceAll('{0}', amount);

  /// Confirmation after the one-tap water log.
  String uxWaterAdded(String amount) =>
      _ux(language, 'uxWaterAdded').replaceAll('{0}', amount);

  /// Overview: start Pomodoro now with the last purpose.
  String get uxStartPomodoro => _ux(language, 'uxStartPomodoro');

  /// Overview: Pomodoro is already running; open it instead.
  String get uxOpenPomodoro => _ux(language, 'uxOpenPomodoro');

  /// Overview: jump to the journal composer.
  String get uxWriteJournal => _ux(language, 'uxWriteJournal');

  /// Overview: jump to money quick capture.
  String get uxAddExpense => _ux(language, 'uxAddExpense');

  /// Pomodoro next-phase preview, e.g. «بعدی: استراحت کوتاه · ۵ دقیقه».
  String uxNextPhase(String phase, String minutes) => _ux(
    language,
    'uxNextPhase',
  ).replaceAll('{0}', phase).replaceAll('{1}', minutes);
}

String _ux(AppLanguage l, String k) => _t[k]?[l] ?? _t[k]?[AppLanguage.en] ?? k;

const _t = <String, Map<AppLanguage, String>>{
  'uxTransactionDeleted': {
    AppLanguage.fa: 'تراکنش حذف شد',
    AppLanguage.en: 'Transaction deleted',
    AppLanguage.ar: 'حُذفت المعاملة',
    AppLanguage.es: 'Transacción eliminada',
    AppLanguage.de: 'Transaktion gelöscht',
    AppLanguage.fr: 'Transaction supprimée',
  },
  'uxNoteDeleted': {
    AppLanguage.fa: 'یادداشت حذف شد',
    AppLanguage.en: 'Note deleted',
    AppLanguage.ar: 'حُذفت الملاحظة',
    AppLanguage.es: 'Nota eliminada',
    AppLanguage.de: 'Notiz gelöscht',
    AppLanguage.fr: 'Note supprimée',
  },
  'uxAmountRequired': {
    AppLanguage.fa: 'مبلغ رو بنویس؛ مثلاً «۵۰ هزار ناهار»',
    AppLanguage.en: 'Enter an amount, e.g. “50 thousand lunch”',
    AppLanguage.ar: 'اكتب المبلغ، مثل «٥٠ ألف غداء»',
    AppLanguage.es: 'Escribe un importe, p. ej. «50 mil almuerzo»',
    AppLanguage.de: 'Betrag eingeben, z. B. „50 Tausend Mittagessen“',
    AppLanguage.fr: 'Saisis un montant, p. ex. « 50 mille déjeuner »',
  },
  'uxNoteRequired': {
    AppLanguage.fa: 'اول چیزی بنویس یا با صدا بگو',
    AppLanguage.en: 'Write or dictate something first',
    AppLanguage.ar: 'اكتب أو أمْلِ شيئًا أولًا',
    AppLanguage.es: 'Primero escribe o dicta algo',
    AppLanguage.de: 'Zuerst etwas schreiben oder diktieren',
    AppLanguage.fr: 'Écris ou dicte d’abord quelque chose',
  },
  'uxAddFirstTransaction': {
    AppLanguage.fa: 'ثبت اولین تراکنش',
    AppLanguage.en: 'Add your first transaction',
    AppLanguage.ar: 'أضف أول معاملة',
    AppLanguage.es: 'Añade tu primera transacción',
    AppLanguage.de: 'Erste Transaktion hinzufügen',
    AppLanguage.fr: 'Ajouter ta première transaction',
  },
  'uxWriteFirstNote': {
    AppLanguage.fa: 'نوشتن اولین یادداشت',
    AppLanguage.en: 'Write your first note',
    AppLanguage.ar: 'اكتب أول ملاحظة',
    AppLanguage.es: 'Escribe tu primera nota',
    AppLanguage.de: 'Erste Notiz schreiben',
    AppLanguage.fr: 'Écrire ta première note',
  },
  'uxQuickActions': {
    AppLanguage.fa: 'دسترسی سریع',
    AppLanguage.en: 'Quick actions',
    AppLanguage.ar: 'إجراءات سريعة',
    AppLanguage.es: 'Acciones rápidas',
    AppLanguage.de: 'Schnellaktionen',
    AppLanguage.fr: 'Actions rapides',
  },
  'uxAddTask': {
    AppLanguage.fa: 'کار جدید',
    AppLanguage.en: 'New task',
    AppLanguage.ar: 'مهمة جديدة',
    AppLanguage.es: 'Nueva tarea',
    AppLanguage.de: 'Neue Aufgabe',
    AppLanguage.fr: 'Nouvelle tâche',
  },
  'uxAddWater': {
    AppLanguage.fa: '+{0} آب',
    AppLanguage.en: '+{0} water',
    AppLanguage.ar: '+{0} ماء',
    AppLanguage.es: '+{0} agua',
    AppLanguage.de: '+{0} Wasser',
    AppLanguage.fr: '+{0} eau',
  },
  'uxWaterAdded': {
    AppLanguage.fa: '{0} میلی‌لیتر آب ثبت شد',
    AppLanguage.en: '{0} ml of water logged',
    AppLanguage.ar: 'سُجّل {0} مل من الماء',
    AppLanguage.es: 'Se registraron {0} ml de agua',
    AppLanguage.de: '{0} ml Wasser eingetragen',
    AppLanguage.fr: '{0} ml d’eau enregistrés',
  },
  'uxStartPomodoro': {
    AppLanguage.fa: 'شروع پومودورو',
    AppLanguage.en: 'Start Pomodoro',
    AppLanguage.ar: 'ابدأ بومودورو',
    AppLanguage.es: 'Iniciar Pomodoro',
    AppLanguage.de: 'Pomodoro starten',
    AppLanguage.fr: 'Démarrer le Pomodoro',
  },
  'uxOpenPomodoro': {
    AppLanguage.fa: 'پومودوروی در حال اجرا',
    AppLanguage.en: 'Pomodoro running',
    AppLanguage.ar: 'بومودورو قيد التشغيل',
    AppLanguage.es: 'Pomodoro en curso',
    AppLanguage.de: 'Pomodoro läuft',
    AppLanguage.fr: 'Pomodoro en cours',
  },
  'uxWriteJournal': {
    AppLanguage.fa: 'ژورنال امروز',
    AppLanguage.en: 'Today’s journal',
    AppLanguage.ar: 'يوميات اليوم',
    AppLanguage.es: 'Diario de hoy',
    AppLanguage.de: 'Tagebuch heute',
    AppLanguage.fr: 'Journal du jour',
  },
  'uxNextPhase': {
    AppLanguage.fa: 'بعدی: {0} · {1} دقیقه',
    AppLanguage.en: 'Next: {0} · {1} min',
    AppLanguage.ar: 'التالي: {0} · {1} دقيقة',
    AppLanguage.es: 'Siguiente: {0} · {1} min',
    AppLanguage.de: 'Als Nächstes: {0} · {1} Min.',
    AppLanguage.fr: 'Ensuite : {0} · {1} min',
  },
  'uxAddExpense': {
    AppLanguage.fa: 'ثبت هزینه',
    AppLanguage.en: 'Log expense',
    AppLanguage.ar: 'سجّل مصروفًا',
    AppLanguage.es: 'Registrar gasto',
    AppLanguage.de: 'Ausgabe eintragen',
    AppLanguage.fr: 'Noter une dépense',
  },
};
