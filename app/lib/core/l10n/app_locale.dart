import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../time/jalali.dart';

/// Multilingual core (Mohammad's addition via Jarvis): Persian
/// and English complete for the superapp shell, overview,
/// switcher, money and notes, plus Arabic, Spanish, German and
/// French core translations. Switching is instant — no restart,
/// no data or state loss — direction follows the language, and
/// date/number/currency formatting is locale-correct (Jalali
/// calendar for Persian). Legacy feature pages still carry
/// Persian copy and migrate string-by-string into [AppStrings];
/// a language is only advertised complete for surfaces whose
/// strings live here, never claimed beyond that.
enum AppLanguage {
  fa('fa', 'IR', 'فارسی', true),
  en('en', 'US', 'English', false),
  ar('ar', 'EG', 'العربية', true),
  es('es', 'ES', 'Español', false),
  de('de', 'DE', 'Deutsch', false),
  fr('fr', 'FR', 'Français', false);

  const AppLanguage(this.code, this.country, this.nativeName, this.rtl);

  final String code;
  final String country;
  final String nativeName;
  final bool rtl;

  Locale get locale => Locale(code, country);
  TextDirection get direction =>
      rtl ? TextDirection.rtl : TextDirection.ltr;

  static AppLanguage byCode(String? code) => values.firstWhere(
    (language) => language.code == code,
    orElse: () => AppLanguage.fa,
  );
}

const appLanguagePrefsKey = 'app_language';

class AppLanguageController extends StateNotifier<AppLanguage> {
  AppLanguageController() : super(AppLanguage.fa) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppLanguage.byCode(prefs.getString(appLanguagePrefsKey));
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(appLanguagePrefsKey, language.code);
  }
}

final appLanguageProvider =
    StateNotifierProvider<AppLanguageController, AppLanguage>(
      (ref) => AppLanguageController(),
    );

/// Core strings for the superapp shell and new modules. Every
/// shipped language carries the full key set; the test suite
/// asserts no key falls back silently.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  static const _table = <String, Map<AppLanguage, String>>{
    'overview': {
      AppLanguage.fa: 'نمای کلی',
      AppLanguage.en: 'Overview',
      AppLanguage.ar: 'نظرة عامة',
      AppLanguage.es: 'Resumen',
      AppLanguage.de: 'Überblick',
      AppLanguage.fr: 'Aperçu',
    },
    'overviewSubtitle': {
      AppLanguage.fa: 'وضعیت و مهم‌ترین‌های همهٔ اپ‌های داخلی، یکجا',
      AppLanguage.en:
          'Status and essentials from every internal app, in one place',
      AppLanguage.ar: 'حالة وأهم ما في كل التطبيقات الداخلية في مكان واحد',
      AppLanguage.es:
          'Estado y lo esencial de cada app interna, en un solo lugar',
      AppLanguage.de:
          'Status und Wichtigstes aus jeder internen App an einem Ort',
      AppLanguage.fr:
          'État et essentiels de chaque app interne, en un seul endroit',
    },
    'appPlan': {
      AppLanguage.fa: 'برنامه و کار و زمان',
      AppLanguage.en: 'Plan, tasks & time',
      AppLanguage.ar: 'الخطة والمهام والوقت',
      AppLanguage.es: 'Plan, tareas y tiempo',
      AppLanguage.de: 'Plan, Aufgaben & Zeit',
      AppLanguage.fr: 'Plan, tâches et temps',
    },
    'appGrowth': {
      AppLanguage.fa: 'عادت و توسعهٔ فردی',
      AppLanguage.en: 'Habits & self-development',
      AppLanguage.ar: 'العادات وتطوير الذات',
      AppLanguage.es: 'Hábitos y desarrollo personal',
      AppLanguage.de: 'Gewohnheiten & Selbstentwicklung',
      AppLanguage.fr: 'Habitudes et développement personnel',
    },
    'appMoney': {
      AppLanguage.fa: 'پول',
      AppLanguage.en: 'Money',
      AppLanguage.ar: 'المال',
      AppLanguage.es: 'Dinero',
      AppLanguage.de: 'Geld',
      AppLanguage.fr: 'Argent',
    },
    'appBody': {
      AppLanguage.fa: 'غذا و بدن',
      AppLanguage.en: 'Food & body',
      AppLanguage.ar: 'الطعام والجسم',
      AppLanguage.es: 'Comida y cuerpo',
      AppLanguage.de: 'Essen & Körper',
      AppLanguage.fr: 'Nourriture et corps',
    },
    'appLearning': {
      AppLanguage.fa: 'یادگیری',
      AppLanguage.en: 'Learning',
      AppLanguage.ar: 'التعلم',
      AppLanguage.es: 'Aprendizaje y enfoque',
      AppLanguage.de: 'Lernen & Fokus',
      AppLanguage.fr: 'Apprentissage',
    },
    'appPomodoro': {
      AppLanguage.fa: 'پومودورو',
      AppLanguage.en: 'Pomodoro',
      AppLanguage.ar: 'بومودورو',
      AppLanguage.es: 'Pomodoro',
      AppLanguage.de: 'Pomodoro',
      AppLanguage.fr: 'Pomodoro',
    },
    'switchApps': {
      AppLanguage.fa: 'سوییچ بین اپ‌های داخلی',
      AppLanguage.en: 'Switch internal app',
      AppLanguage.ar: 'التبديل بين التطبيقات الداخلية',
      AppLanguage.es: 'Cambiar de app interna',
      AppLanguage.de: 'Interne App wechseln',
      AppLanguage.fr: "Changer d'app interne",
    },
    'language': {
      AppLanguage.fa: 'زبان برنامه',
      AppLanguage.en: 'App language',
      AppLanguage.ar: 'لغة التطبيق',
      AppLanguage.es: 'Idioma de la app',
      AppLanguage.de: 'App-Sprache',
      AppLanguage.fr: "Langue de l'app",
    },
    'languageHint': {
      AppLanguage.fa:
          'بدون راه‌اندازی دوباره عوض می‌شود و هیچ داده و وضعیتی از دست نمی‌رود.',
      AppLanguage.en:
          'Switches instantly with no restart and no data or state loss.',
      AppLanguage.ar: 'يتبدل فورًا دون إعادة تشغيل ودون فقدان البيانات أو الحالة.',
      AppLanguage.es:
          'Cambia al instante, sin reiniciar y sin perder datos ni estado.',
      AppLanguage.de:
          'Wechselt sofort, ohne Neustart und ohne Daten- oder Zustandsverlust.',
      AppLanguage.fr:
          "Change instantanément, sans redémarrage ni perte de données ou d'état.",
    },
    'moneyBalanceMonth': {
      AppLanguage.fa: 'ماندهٔ این ماه',
      AppLanguage.en: 'Balance this month',
      AppLanguage.ar: 'رصيد هذا الشهر',
      AppLanguage.es: 'Saldo de este mes',
      AppLanguage.de: 'Saldo dieses Monats',
      AppLanguage.fr: 'Solde de ce mois',
    },
    'noTransactionsMonth': {
      AppLanguage.fa: 'این ماه هنوز تراکنشی نیست',
      AppLanguage.en: 'No transactions yet this month',
      AppLanguage.ar: 'لا توجد معاملات بعد هذا الشهر',
      AppLanguage.es: 'Aún no hay movimientos este mes',
      AppLanguage.de: 'Noch keine Buchungen in diesem Monat',
      AppLanguage.fr: 'Aucune transaction ce mois-ci',
    },
    'latestNote': {
      AppLanguage.fa: 'آخرین یادداشت',
      AppLanguage.en: 'Latest note',
      AppLanguage.ar: 'أحدث ملاحظة',
      AppLanguage.es: 'Última nota',
      AppLanguage.de: 'Neueste Notiz',
      AppLanguage.fr: 'Dernière note',
    },
    'noNotesYet': {
      AppLanguage.fa: 'هنوز یادداشت یا ژورنالی نیست',
      AppLanguage.en: 'No notes or journal entries yet',
      AppLanguage.ar: 'لا توجد ملاحظات أو يوميات بعد',
      AppLanguage.es: 'Aún no hay notas ni diario',
      AppLanguage.de: 'Noch keine Notizen oder Tagebucheinträge',
      AppLanguage.fr: 'Aucune note ni journal pour le moment',
    },
    'openTasksToday': {
      AppLanguage.fa: 'کار باز امروز',
      AppLanguage.en: 'open tasks today',
      AppLanguage.ar: 'مهام مفتوحة اليوم',
      AppLanguage.es: 'tareas abiertas hoy',
      AppLanguage.de: 'offene Aufgaben heute',
      AppLanguage.fr: "tâches ouvertes aujourd'hui",
    },
    'habitsToday': {
      AppLanguage.fa: 'عادت امروز',
      AppLanguage.en: 'habits today',
      AppLanguage.ar: 'عادات اليوم',
      AppLanguage.es: 'hábitos de hoy',
      AppLanguage.de: 'Gewohnheiten heute',
      AppLanguage.fr: "habitudes d'aujourd'hui",
    },
    'waterToday': {
      AppLanguage.fa: 'آب امروز',
      AppLanguage.en: 'water today',
      AppLanguage.ar: 'ماء اليوم',
      AppLanguage.es: 'agua de hoy',
      AppLanguage.de: 'Wasser heute',
      AppLanguage.fr: "eau aujourd'hui",
    },
    'focusToday': {
      AppLanguage.fa: 'دقیقه پومودورو امروز',
      AppLanguage.en: 'Pomodoro minutes today',
      AppLanguage.ar: 'دقائق بومودورو اليوم',
      AppLanguage.es: 'minutos de enfoque hoy',
      AppLanguage.de: 'Fokusminuten heute',
      AppLanguage.fr: "minutes de Pomodoro aujourd'hui",
    },
    'loading': {
      AppLanguage.fa: 'در حال بارگذاری…',
      AppLanguage.en: 'Loading…',
      AppLanguage.ar: 'جارٍ التحميل…',
      AppLanguage.es: 'Cargando…',
      AppLanguage.de: 'Wird geladen…',
      AppLanguage.fr: 'Chargement…',
    },
    'save': {
      AppLanguage.fa: 'ثبت کن',
      AppLanguage.en: 'Save',
      AppLanguage.ar: 'حفظ',
      AppLanguage.es: 'Guardar',
      AppLanguage.de: 'Speichern',
      AppLanguage.fr: 'Enregistrer',
    },
    'cancel': {
      AppLanguage.fa: 'لغو',
      AppLanguage.en: 'Cancel',
      AppLanguage.ar: 'إلغاء',
      AppLanguage.es: 'Cancelar',
      AppLanguage.de: 'Abbrechen',
      AppLanguage.fr: 'Annuler',
    },
    'retry': {
      AppLanguage.fa: 'تلاش دوباره',
      AppLanguage.en: 'Try again',
      AppLanguage.ar: 'حاول مجددًا',
      AppLanguage.es: 'Reintentar',
      AppLanguage.de: 'Erneut versuchen',
      AppLanguage.fr: 'Réessayer',
    },
    'income': {
      AppLanguage.fa: 'درآمد',
      AppLanguage.en: 'Income',
      AppLanguage.ar: 'الدخل',
      AppLanguage.es: 'Ingresos',
      AppLanguage.de: 'Einkommen',
      AppLanguage.fr: 'Revenus',
    },
    'expense': {
      AppLanguage.fa: 'هزینه',
      AppLanguage.en: 'Expense',
      AppLanguage.ar: 'المصروف',
      AppLanguage.es: 'Gasto',
      AppLanguage.de: 'Ausgabe',
      AppLanguage.fr: 'Dépense',
    },
    'balance': {
      AppLanguage.fa: 'مانده',
      AppLanguage.en: 'Balance',
      AppLanguage.ar: 'الرصيد',
      AppLanguage.es: 'Saldo',
      AppLanguage.de: 'Saldo',
      AppLanguage.fr: 'Solde',
    },
    'thisMonth': {
      AppLanguage.fa: 'این ماه',
      AppLanguage.en: 'This month',
      AppLanguage.ar: 'هذا الشهر',
      AppLanguage.es: 'Este mes',
      AppLanguage.de: 'Dieser Monat',
      AppLanguage.fr: 'Ce mois',
    },
    'ledger': {
      AppLanguage.fa: 'دفتر',
      AppLanguage.en: 'Ledger',
      AppLanguage.ar: 'الدفتر',
      AppLanguage.es: 'Registro',
      AppLanguage.de: 'Buchungen',
      AppLanguage.fr: 'Registre',
    },
    'quickAdd': {
      AppLanguage.fa: 'ثبت سریع',
      AppLanguage.en: 'Quick add',
      AppLanguage.ar: 'إضافة سريعة',
      AppLanguage.es: 'Añadir rápido',
      AppLanguage.de: 'Schnell hinzufügen',
      AppLanguage.fr: 'Ajout rapide',
    },
    'monthlyBudget': {
      AppLanguage.fa: 'بودجهٔ ماهانه',
      AppLanguage.en: 'Monthly budget',
      AppLanguage.ar: 'الميزانية الشهرية',
      AppLanguage.es: 'Presupuesto mensual',
      AppLanguage.de: 'Monatsbudget',
      AppLanguage.fr: 'Budget mensuel',
    },
    'monthlyExpenseBudget': {
      AppLanguage.fa: 'بودجهٔ ماهانهٔ هزینه',
      AppLanguage.en: 'Monthly expense budget',
      AppLanguage.ar: 'ميزانية المصروفات الشهرية',
      AppLanguage.es: 'Presupuesto mensual de gastos',
      AppLanguage.de: 'Monatliches Ausgabenbudget',
      AppLanguage.fr: 'Budget mensuel de dépenses',
    },
    'amountToman': {
      AppLanguage.fa: 'مبلغ به تومان',
      AppLanguage.en: 'Amount in Toman',
      AppLanguage.ar: 'المبلغ بالتومان',
      AppLanguage.es: 'Importe en tomanes',
      AppLanguage.de: 'Betrag in Toman',
      AppLanguage.fr: 'Montant en tomans',
    },
    'csvExport': {
      AppLanguage.fa: 'خروجی CSV',
      AppLanguage.en: 'Export CSV',
      AppLanguage.ar: 'تصدير CSV',
      AppLanguage.es: 'Exportar CSV',
      AppLanguage.de: 'CSV exportieren',
      AppLanguage.fr: 'Exporter en CSV',
    },
    'deleteTransaction': {
      AppLanguage.fa: 'حذف تراکنش',
      AppLanguage.en: 'Delete transaction',
      AppLanguage.ar: 'حذف المعاملة',
      AppLanguage.es: 'Eliminar movimiento',
      AppLanguage.de: 'Buchung löschen',
      AppLanguage.fr: 'Supprimer la transaction',
    },
    'amountNotFound': {
      AppLanguage.fa: 'مبلغ رو پیدا نکردم؛ مثلاً بنویس «۵۰ هزار ناهار».',
      AppLanguage.en: 'I could not find an amount; try “50 thousand lunch”.',
      AppLanguage.ar: 'لم أجد مبلغًا؛ جرّب «٥٠ ألف غداء».',
      AppLanguage.es: 'No encontré un importe; prueba «50 mil almuerzo».',
      AppLanguage.de: 'Kein Betrag gefunden; versuch „50 Tausend Mittagessen“.',
      AppLanguage.fr: 'Montant introuvable ; essaie « 50 mille déjeuner ».',
    },
    'moneyExample': {
      AppLanguage.fa: 'مثلاً «۵۰ هزار ناهار»',
      AppLanguage.en: 'e.g. “50 thousand lunch”',
      AppLanguage.ar: 'مثال: «٥٠ ألف غداء»',
      AppLanguage.es: 'p. ej. «50 mil almuerzo»',
      AppLanguage.de: 'z. B. „50 Tausend Mittagessen“',
      AppLanguage.fr: 'p. ex. « 50 mille déjeuner »',
    },
    'csvCopied': {
      AppLanguage.fa: 'خروجی CSV کپی شد. این فایل متن ساده است و هرکس داشته باشدش می‌تواند بخواندش؛ جای امن نگهش دار.',
      AppLanguage.en: 'CSV export copied. It is plain text anyone holding it can read; keep it somewhere safe.',
      AppLanguage.ar: 'تم نسخ تصدير CSV. إنه نص عادي يستطيع أي حامل قراءته؛ احفظه في مكان آمن.',
      AppLanguage.es: 'Exportación CSV copiada. Es texto plano que cualquiera puede leer; guárdala en un lugar seguro.',
      AppLanguage.de: 'CSV-Export kopiert. Es ist Klartext, den jeder lesen kann; bewahre ihn sicher auf.',
      AppLanguage.fr: 'Export CSV copié. C\'est du texte brut lisible par quiconque le détient ; garde-le en lieu sûr.',
    },
    'moneyLoadError': {
      AppLanguage.fa: 'دفتر پول باز نشد؛ اطلاعاتت دست‌نخورده است.',
      AppLanguage.en: 'The money ledger could not open; your data is untouched.',
      AppLanguage.ar: 'تعذر فتح دفتر المال؛ بياناتك لم تُمس.',
      AppLanguage.es: 'No se pudo abrir el registro de dinero; tus datos están intactos.',
      AppLanguage.de: 'Das Geldbuch konnte nicht geöffnet werden; deine Daten sind unverändert.',
      AppLanguage.fr: 'Le registre d\'argent n\'a pas pu s\'ouvrir ; tes données sont intactes.',
    },
    'moneyEmpty': {
      AppLanguage.fa: 'هنوز تراکنشی نیست. اولین هزینه یا درآمدت را بالا با یک جمله ثبت کن؛ مثلاً «۵۰ هزار ناهار». داده فقط روی گوشی تو و در پشتیبان رمزدار حساب گوگلت می‌نشیند و به هیچ بانکی وصل نیست.',
      AppLanguage.en: 'No transactions yet. Add your first expense or income above in one sentence, e.g. “50 thousand lunch”. Data lives only on your phone and in your encrypted Google backup, connected to no bank.',
      AppLanguage.ar: 'لا توجد معاملات بعد. أضف أول مصروف أو دخل أعلاه بجملة واحدة، مثل «٥٠ ألف غداء». البيانات على هاتفك فقط وفي نسختك الاحتياطية المشفرة لدى Google، دون اتصال بأي بنك.',
      AppLanguage.es: 'Aún no hay movimientos. Añade tu primer gasto o ingreso arriba en una frase, p. ej. «50 mil almuerzo». Los datos viven solo en tu teléfono y en tu copia cifrada de Google, sin conexión bancaria.',
      AppLanguage.de: 'Noch keine Buchungen. Trag oben deine erste Ausgabe oder Einnahme in einem Satz ein, z. B. „50 Tausend Mittagessen“. Daten liegen nur auf deinem Handy und in deiner verschlüsselten Google-Sicherung, ohne Bankverbindung.',
      AppLanguage.fr: 'Aucune transaction. Ajoute ta première dépense ou ton premier revenu ci-dessus en une phrase, p. ex. « 50 mille déjeuner ». Les données vivent uniquement sur ton téléphone et dans ta sauvegarde Google chiffrée, sans lien bancaire.',
    },
    'notesJournal': {
      AppLanguage.fa: 'یادداشت و ژورنال',
      AppLanguage.en: 'Notes & journal',
      AppLanguage.ar: 'الملاحظات واليوميات',
      AppLanguage.es: 'Notas y diario',
      AppLanguage.de: 'Notizen & Tagebuch',
      AppLanguage.fr: 'Notes et journal',
    },
    'note': {
      AppLanguage.fa: 'یادداشت',
      AppLanguage.en: 'Note',
      AppLanguage.ar: 'ملاحظة',
      AppLanguage.es: 'Nota',
      AppLanguage.de: 'Notiz',
      AppLanguage.fr: 'Note',
    },
    'journal': {
      AppLanguage.fa: 'ژورنال',
      AppLanguage.en: 'Journal',
      AppLanguage.ar: 'يوميات',
      AppLanguage.es: 'Diario',
      AppLanguage.de: 'Tagebuch',
      AppLanguage.fr: 'Journal',
    },
    'todayJournal': {
      AppLanguage.fa: 'ژورنال امروز',
      AppLanguage.en: 'Today\'s journal',
      AppLanguage.ar: 'يوميات اليوم',
      AppLanguage.es: 'Diario de hoy',
      AppLanguage.de: 'Tagebuch heute',
      AppLanguage.fr: 'Journal du jour',
    },
    'textExport': {
      AppLanguage.fa: 'خروجی متن',
      AppLanguage.en: 'Export text',
      AppLanguage.ar: 'تصدير النص',
      AppLanguage.es: 'Exportar texto',
      AppLanguage.de: 'Text exportieren',
      AppLanguage.fr: 'Exporter le texte',
    },
    'writeHint': {
      AppLanguage.fa: 'بنویس؛ فکر، ایده یا ژورنال امروز',
      AppLanguage.en: 'Write a thought, idea, or today\'s journal',
      AppLanguage.ar: 'اكتب فكرة أو يوميات اليوم',
      AppLanguage.es: 'Escribe un pensamiento, una idea o el diario de hoy',
      AppLanguage.de: 'Schreib einen Gedanken, eine Idee oder das Tagebuch von heute',
      AppLanguage.fr: 'Écris une pensée, une idée ou le journal du jour',
    },
    'notesCopied': {
      AppLanguage.fa: 'خروجی یادداشت‌ها کپی شد. این متن ساده است و هرکس داشته باشدش می‌تواند بخواندش؛ جای امن نگهش دار.',
      AppLanguage.en: 'Notes export copied. It is plain text anyone holding it can read; keep it somewhere safe.',
      AppLanguage.ar: 'تم نسخ تصدير الملاحظات. إنه نص عادي يستطيع أي حامل قراءته؛ احفظه في مكان آمن.',
      AppLanguage.es: 'Exportación de notas copiada. Es texto plano que cualquiera puede leer; guárdala en un lugar seguro.',
      AppLanguage.de: 'Notizen-Export kopiert. Es ist Klartext, den jeder lesen kann; bewahre ihn sicher auf.',
      AppLanguage.fr: 'Export des notes copié. C\'est du texte brut lisible par quiconque le détient ; garde-le en lieu sûr.',
    },
    'notesLoadError': {
      AppLanguage.fa: 'یادداشت‌ها باز نشدند؛ نوشته‌هایت دست‌نخورده‌اند.',
      AppLanguage.en: 'Notes could not open; your writing is untouched.',
      AppLanguage.ar: 'تعذر فتح الملاحظات؛ كتاباتك لم تُمس.',
      AppLanguage.es: 'No se pudieron abrir las notas; tus textos están intactos.',
      AppLanguage.de: 'Notizen konnten nicht geöffnet werden; deine Texte sind unverändert.',
      AppLanguage.fr: 'Les notes n\'ont pas pu s\'ouvrir ; tes écrits sont intacts.',
    },
    'notesEmpty': {
      AppLanguage.fa: 'هنوز یادداشتی نیست. اولین فکر یا ژورنال امروزت را بالا بنویس؛ فقط روی گوشی تو و در پشتیبان رمزدار حساب گوگلت می‌نشیند و در جستجوی سراسری پیدا می‌شود.',
      AppLanguage.en: 'No notes yet. Write your first thought or today\'s journal above; it lives only on your phone and in your encrypted Google backup, and global search finds it.',
      AppLanguage.ar: 'لا توجد ملاحظات بعد. اكتب أول فكرة أو يوميات اليوم أعلاه؛ تعيش على هاتفك فقط وفي نسختك الاحتياطية المشفرة لدى Google، ويجدها البحث العام.',
      AppLanguage.es: 'Aún no hay notas. Escribe arriba tu primer pensamiento o el diario de hoy; vive solo en tu teléfono y en tu copia cifrada de Google, y la búsqueda global lo encuentra.',
      AppLanguage.de: 'Noch keine Notizen. Schreib oben deinen ersten Gedanken oder das Tagebuch von heute; es liegt nur auf deinem Handy und in deiner verschlüsselten Google-Sicherung und die globale Suche findet es.',
      AppLanguage.fr: 'Aucune note. Écris ci-dessus ta première pensée ou le journal du jour ; cela vit uniquement sur ton téléphone et dans ta sauvegarde Google chiffrée, et la recherche globale le trouve.',
    },
    'deleteNote': {
      AppLanguage.fa: 'حذف یادداشت',
      AppLanguage.en: 'Delete note',
      AppLanguage.ar: 'حذف الملاحظة',
      AppLanguage.es: 'Eliminar nota',
      AppLanguage.de: 'Notiz löschen',
      AppLanguage.fr: 'Supprimer la note',
    },
    'catFood': {
      AppLanguage.fa: 'خوراک',
      AppLanguage.en: 'Food',
      AppLanguage.ar: 'طعام',
      AppLanguage.es: 'Comida',
      AppLanguage.de: 'Essen',
      AppLanguage.fr: 'Nourriture',
    },
    'catTransport': {
      AppLanguage.fa: 'حمل‌ونقل',
      AppLanguage.en: 'Transport',
      AppLanguage.ar: 'نقل',
      AppLanguage.es: 'Transporte',
      AppLanguage.de: 'Transport',
      AppLanguage.fr: 'Transport',
    },
    'catHome': {
      AppLanguage.fa: 'خانه',
      AppLanguage.en: 'Home',
      AppLanguage.ar: 'منزل',
      AppLanguage.es: 'Hogar',
      AppLanguage.de: 'Zuhause',
      AppLanguage.fr: 'Maison',
    },
    'catHealth': {
      AppLanguage.fa: 'سلامت',
      AppLanguage.en: 'Health',
      AppLanguage.ar: 'صحة',
      AppLanguage.es: 'Salud',
      AppLanguage.de: 'Gesundheit',
      AppLanguage.fr: 'Santé',
    },
    'catEducation': {
      AppLanguage.fa: 'آموزش',
      AppLanguage.en: 'Education',
      AppLanguage.ar: 'تعليم',
      AppLanguage.es: 'Educación',
      AppLanguage.de: 'Bildung',
      AppLanguage.fr: 'Éducation',
    },
    'catFun': {
      AppLanguage.fa: 'تفریح',
      AppLanguage.en: 'Fun',
      AppLanguage.ar: 'ترفيه',
      AppLanguage.es: 'Ocio',
      AppLanguage.de: 'Freizeit',
      AppLanguage.fr: 'Loisirs',
    },
    'catSalary': {
      AppLanguage.fa: 'حقوق',
      AppLanguage.en: 'Salary',
      AppLanguage.ar: 'راتب',
      AppLanguage.es: 'Salario',
      AppLanguage.de: 'Gehalt',
      AppLanguage.fr: 'Salaire',
    },
    'catOther': {
      AppLanguage.fa: 'سایر',
      AppLanguage.en: 'Other',
      AppLanguage.ar: 'أخرى',
      AppLanguage.es: 'Otros',
      AppLanguage.de: 'Sonstiges',
      AppLanguage.fr: 'Autre',
    },
    'moneyOpenRetry': {
      AppLanguage.fa: 'دفتر پول باز نشد؛ برای تلاش دوباره وارد شو',
      AppLanguage.en: 'Money ledger could not open; open it to retry',
      AppLanguage.ar: 'تعذر فتح دفتر المال؛ افتحه للمحاولة مجددًا',
      AppLanguage.es: 'No se pudo abrir el registro; ábrelo para reintentar',
      AppLanguage.de: 'Geldbuch konnte nicht geöffnet werden; zum Wiederholen öffnen',
      AppLanguage.fr: 'Le registre n\'a pas pu s\'ouvrir ; ouvre-le pour réessayer',
    },
    'notesOpenRetry': {
      AppLanguage.fa: 'یادداشت‌ها باز نشدند؛ برای تلاش دوباره وارد شو',
      AppLanguage.en: 'Notes could not open; open them to retry',
      AppLanguage.ar: 'تعذر فتح الملاحظات؛ افتحها للمحاولة مجددًا',
      AppLanguage.es: 'No se pudieron abrir las notas; ábrelas para reintentar',
      AppLanguage.de: 'Notizen konnten nicht geöffnet werden; zum Wiederholen öffnen',
      AppLanguage.fr: 'Les notes n\'ont pas pu s\'ouvrir ; ouvre-les pour réessayer',
    },
    'planShort': {
      AppLanguage.fa: 'برنامه',
      AppLanguage.en: 'Plan',
      AppLanguage.ar: 'الخطة',
      AppLanguage.es: 'Plan',
      AppLanguage.de: 'Plan',
      AppLanguage.fr: 'Plan',
    },
    'growthShort': {
      AppLanguage.fa: 'رشد',
      AppLanguage.en: 'Growth',
      AppLanguage.ar: 'النمو',
      AppLanguage.es: 'Crecimiento',
      AppLanguage.de: 'Wachstum',
      AppLanguage.fr: 'Croissance',
    },
    'bodyShort': {
      AppLanguage.fa: 'بدن',
      AppLanguage.en: 'Body',
      AppLanguage.ar: 'الجسم',
      AppLanguage.es: 'Cuerpo',
      AppLanguage.de: 'Körper',
      AppLanguage.fr: 'Corps',
    },
    'learningShort': {
      AppLanguage.fa: 'یادگیری',
      AppLanguage.en: 'Learning',
      AppLanguage.ar: 'التعلم',
      AppLanguage.es: 'Aprendizaje',
      AppLanguage.de: 'Lernen',
      AppLanguage.fr: 'Apprentissage',
    },
    'today': {
      AppLanguage.fa: 'امروز',
      AppLanguage.en: 'Today',
      AppLanguage.ar: 'اليوم',
      AppLanguage.es: 'Hoy',
      AppLanguage.de: 'Heute',
      AppLanguage.fr: 'Aujourd\'hui',
    },
    'health': {
      AppLanguage.fa: 'سلامت',
      AppLanguage.en: 'Health',
      AppLanguage.ar: 'الصحة',
      AppLanguage.es: 'Salud',
      AppLanguage.de: 'Gesundheit',
      AppLanguage.fr: 'Santé',
    },
    'me': {
      AppLanguage.fa: 'من',
      AppLanguage.en: 'Me',
      AppLanguage.ar: 'أنا',
      AppLanguage.es: 'Yo',
      AppLanguage.de: 'Ich',
      AppLanguage.fr: 'Moi',
    },
    'settings': {
      AppLanguage.fa: 'تنظیمات',
      AppLanguage.en: 'Settings',
      AppLanguage.ar: 'الإعدادات',
      AppLanguage.es: 'Ajustes',
      AppLanguage.de: 'Einstellungen',
      AppLanguage.fr: 'Réglages',
    },
    'appearance': {
      AppLanguage.fa: 'ظاهر',
      AppLanguage.en: 'Appearance',
      AppLanguage.ar: 'المظهر',
      AppLanguage.es: 'Apariencia',
      AppLanguage.de: 'Aussehen',
      AppLanguage.fr: 'Apparence',
    },
    'textSize': {
      AppLanguage.fa: 'اندازهٔ متن',
      AppLanguage.en: 'Text size',
      AppLanguage.ar: 'حجم النص',
      AppLanguage.es: 'Tamaño del texto',
      AppLanguage.de: 'Textgröße',
      AppLanguage.fr: 'Taille du texte',
    },
    'small': {
      AppLanguage.fa: 'کوچک',
      AppLanguage.en: 'Small',
      AppLanguage.ar: 'صغير',
      AppLanguage.es: 'Pequeño',
      AppLanguage.de: 'Klein',
      AppLanguage.fr: 'Petit',
    },
    'normal': {
      AppLanguage.fa: 'معمولی',
      AppLanguage.en: 'Normal',
      AppLanguage.ar: 'عادي',
      AppLanguage.es: 'Normal',
      AppLanguage.de: 'Normal',
      AppLanguage.fr: 'Normal',
    },
    'large': {
      AppLanguage.fa: 'بزرگ',
      AppLanguage.en: 'Large',
      AppLanguage.ar: 'كبير',
      AppLanguage.es: 'Grande',
      AppLanguage.de: 'Groß',
      AppLanguage.fr: 'Grand',
    },
    'reminders': {
      AppLanguage.fa: 'یادآورها',
      AppLanguage.en: 'Reminders',
      AppLanguage.ar: 'التذكيرات',
      AppLanguage.es: 'Recordatorios',
      AppLanguage.de: 'Erinnerungen',
      AppLanguage.fr: 'Rappels',
    },
    'reminderReliability': {
      AppLanguage.fa: 'قابلیت اطمینان یادآورها',
      AppLanguage.en: 'Reminder reliability',
      AppLanguage.ar: 'موثوقية التذكيرات',
      AppLanguage.es: 'Fiabilidad de recordatorios',
      AppLanguage.de: 'Zuverlässigkeit der Erinnerungen',
      AppLanguage.fr: 'Fiabilité des rappels',
    },
    'reminderReliabilityHint': {
      AppLanguage.fa: 'اگه یادآوری دیر یا بی‌صدا می‌رسه.',
      AppLanguage.en: 'If reminders arrive late or silently.',
      AppLanguage.ar: 'إذا وصلت التذكيرات متأخرة أو بصمت.',
      AppLanguage.es: 'Si los recordatorios llegan tarde o en silencio.',
      AppLanguage.de: 'Wenn Erinnerungen spät oder lautlos ankommen.',
      AppLanguage.fr: 'Si les rappels arrivent en retard ou en silence.',
    },
    'myApp': {
      AppLanguage.fa: 'برنامهٔ من',
      AppLanguage.en: 'My app',
      AppLanguage.ar: 'تطبيقي',
      AppLanguage.es: 'Mi app',
      AppLanguage.de: 'Meine App',
      AppLanguage.fr: 'Mon app',
    },
    'coachAndQuit': {
      AppLanguage.fa: 'مربی و ترک عادت',
      AppLanguage.en: 'Coach & quit habits',
      AppLanguage.ar: 'المدرب وترك العادات',
      AppLanguage.es: 'Entrenador y dejar hábitos',
      AppLanguage.de: 'Coach & Gewohnheiten ablegen',
      AppLanguage.fr: 'Coach et abandon d\'habitudes',
    },
    'dataPrivacy': {
      AppLanguage.fa: 'داده و حریم خصوصی',
      AppLanguage.en: 'Data & privacy',
      AppLanguage.ar: 'البيانات والخصوصية',
      AppLanguage.es: 'Datos y privacidad',
      AppLanguage.de: 'Daten & Privatsphäre',
      AppLanguage.fr: 'Données et confidentialité',
    },
    'privacy': {
      AppLanguage.fa: 'حریم خصوصی',
      AppLanguage.en: 'Privacy',
      AppLanguage.ar: 'الخصوصية',
      AppLanguage.es: 'Privacidad',
      AppLanguage.de: 'Privatsphäre',
      AppLanguage.fr: 'Confidentialité',
    },
    'privacyHint': {
      AppLanguage.fa: 'داده‌ت روی گوشیته؛ گوگل فقط با انتخاب خودت.',
      AppLanguage.en: 'Your data stays on your phone; Google only by your choice.',
      AppLanguage.ar: 'بياناتك على هاتفك؛ Google باختيارك فقط.',
      AppLanguage.es: 'Tus datos están en tu teléfono; Google solo si tú eliges.',
      AppLanguage.de: 'Deine Daten bleiben auf deinem Handy; Google nur nach deiner Wahl.',
      AppLanguage.fr: 'Tes données restent sur ton téléphone ; Google seulement si tu le choisis.',
    },
    'advanced': {
      AppLanguage.fa: 'پیشرفته',
      AppLanguage.en: 'Advanced',
      AppLanguage.ar: 'متقدم',
      AppLanguage.es: 'Avanzado',
      AppLanguage.de: 'Erweitert',
      AppLanguage.fr: 'Avancé',
    },
    'backgroundParticles': {
      AppLanguage.fa: 'ذرات پس‌زمینه',
      AppLanguage.en: 'Background particles',
      AppLanguage.ar: 'جسيمات الخلفية',
      AppLanguage.es: 'Partículas de fondo',
      AppLanguage.de: 'Hintergrundpartikel',
      AppLanguage.fr: 'Particules d\'arrière-plan',
    },
    'backgroundParticlesHint': {
      AppLanguage.fa: 'گرده‌های نور پس‌زمینه.',
      AppLanguage.en: 'Soft light motes in the background.',
      AppLanguage.ar: 'حبيبات ضوء ناعمة في الخلفية.',
      AppLanguage.es: 'Motitas de luz suave en el fondo.',
      AppLanguage.de: 'Sanfte Lichtpartikel im Hintergrund.',
      AppLanguage.fr: 'Douces particules de lumière en arrière-plan.',
    },
    'performanceMode': {
      AppLanguage.fa: 'حالت کارایی',
      AppLanguage.en: 'Performance mode',
      AppLanguage.ar: 'وضع الأداء',
      AppLanguage.es: 'Modo de rendimiento',
      AppLanguage.de: 'Leistungsmodus',
      AppLanguage.fr: 'Mode performance',
    },
    'auto': {
      AppLanguage.fa: 'خودکار',
      AppLanguage.en: 'Auto',
      AppLanguage.ar: 'تلقائي',
      AppLanguage.es: 'Automático',
      AppLanguage.de: 'Automatisch',
      AppLanguage.fr: 'Automatique',
    },
    'on': {
      AppLanguage.fa: 'روشن',
      AppLanguage.en: 'On',
      AppLanguage.ar: 'تشغيل',
      AppLanguage.es: 'Activado',
      AppLanguage.de: 'Ein',
      AppLanguage.fr: 'Activé',
    },
    'off': {
      AppLanguage.fa: 'خاموش',
      AppLanguage.en: 'Off',
      AppLanguage.ar: 'إيقاف',
      AppLanguage.es: 'Desactivado',
      AppLanguage.de: 'Aus',
      AppLanguage.fr: 'Désactivé',
    },
    'componentGallery': {
      AppLanguage.fa: 'گالری کامپوننت‌ها (داخلی)',
      AppLanguage.en: 'Component gallery (internal)',
      AppLanguage.ar: 'معرض المكونات (داخلي)',
      AppLanguage.es: 'Galería de componentes (interna)',
      AppLanguage.de: 'Komponentengalerie (intern)',
      AppLanguage.fr: 'Galerie de composants (interne)',
    },
    'devOnly': {
      AppLanguage.fa: 'مخصوص توسعه‌ست.',
      AppLanguage.en: 'For development only.',
      AppLanguage.ar: 'للتطوير فقط.',
      AppLanguage.es: 'Solo para desarrollo.',
      AppLanguage.de: 'Nur für Entwicklung.',
      AppLanguage.fr: 'Réservé au développement.',
    },
    'quickCapture': {
      AppLanguage.fa: 'ثبت سریع',
      AppLanguage.en: 'Quick capture',
      AppLanguage.ar: 'التقاط سريع',
      AppLanguage.es: 'Captura rápida',
      AppLanguage.de: 'Schnellerfassung',
      AppLanguage.fr: 'Capture rapide',
    },
    'quickCaptureHint': {
      AppLanguage.fa: 'مثل حرف زدن بنویس؛ مثلاً «فردا ساعت ۹ جلسه با سارا» یا «هر شنبه ورزش». تاریخ و ساعت و تکرار خودش فهمیده و قابل ویرایش است.',
      AppLanguage.en: 'Write like you talk; e.g. “tomorrow 9 meeting with Sara” or “every Saturday workout”. Date, time and repeat are understood and editable.',
      AppLanguage.ar: 'اكتب كما تتحدث؛ مثل «غدًا ٩ اجتماع مع سارة» أو «كل سبت رياضة». التاريخ والوقت والتكرار مفهومة وقابلة للتحرير.',
      AppLanguage.es: 'Escribe como hablas; p. ej. «mañana 9 reunión con Sara» o «cada sábado ejercicio». Fecha, hora y repetición se entienden y se pueden editar.',
      AppLanguage.de: 'Schreib wie du sprichst; z. B. „morgen 9 Treffen mit Sara“ oder „jeden Samstag Sport“. Datum, Zeit und Wiederholung werden verstanden und sind bearbeitbar.',
      AppLanguage.fr: 'Écris comme tu parles ; p. ex. « demain 9 réunion avec Sara » ou « chaque samedi sport ». Date, heure et répétition sont comprises et modifiables.',
    },
    'webPreviewBanner': {
      AppLanguage.fa: 'نسخهٔ پیش‌نمایش وب است و داده‌هایش رمزنگاری نمی‌شود؛ برای اطلاعات واقعی از برنامهٔ اندروید استفاده کن.',
      AppLanguage.en: 'Web preview only; its data is not encrypted. Use the Android app for real information.',
      AppLanguage.ar: 'معاينة ويب فقط؛ بياناتها غير مشفرة. استخدم تطبيق Android للمعلومات الحقيقية.',
      AppLanguage.es: 'Solo vista previa web; sus datos no están cifrados. Usa la app Android para información real.',
      AppLanguage.de: 'Nur Web-Vorschau; ihre Daten sind nicht verschlüsselt. Nutze die Android-App für echte Informationen.',
      AppLanguage.fr: 'Aperçu web uniquement ; ses données ne sont pas chiffrées. Utilise l\'app Android pour les vraies informations.',
    },
    'lifeManagement': {
      AppLanguage.fa: 'مدیریت زندگی',
      AppLanguage.en: 'Life management',
      AppLanguage.ar: 'إدارة الحياة',
      AppLanguage.es: 'Gestión de vida',
      AppLanguage.de: 'Lebensverwaltung',
      AppLanguage.fr: 'Gestion de vie',
    },
    'thirstyPlants': {
      AppLanguage.fa: 'گیاه تشنه',
      AppLanguage.en: 'thirsty plants',
      AppLanguage.ar: 'نباتات عطشى',
      AppLanguage.es: 'plantas sedientas',
      AppLanguage.de: 'durstige Pflanzen',
      AppLanguage.fr: 'plantes assoiffées',
    },
    'todayTasks': {
      AppLanguage.fa: 'وظیفهٔ امروز',
      AppLanguage.en: 'tasks today',
      AppLanguage.ar: 'مهام اليوم',
      AppLanguage.es: 'tareas de hoy',
      AppLanguage.de: 'Aufgaben heute',
      AppLanguage.fr: 'tâches aujourd\'hui',
    },
    'quickAddAction': {
      AppLanguage.fa: 'افزودن سریع',
      AppLanguage.en: 'Quick add',
      AppLanguage.ar: 'إضافة سريعة',
      AppLanguage.es: 'Añadir rápido',
      AppLanguage.de: 'Schnell hinzufügen',
      AppLanguage.fr: 'Ajout rapide',
    },
    'deleteBackupFirst': {
      AppLanguage.fa: 'اول از داده‌هایت پشتیبان بگیر — بعد از حذف، بازگرداندن بدون پشتیبان ممکن نیست.',
      AppLanguage.en: 'Back up your data first — after deletion, restoring without a backup is impossible.',
      AppLanguage.ar: 'انسخ بياناتك احتياطيًا أولًا — بعد الحذف، الاستعادة دون نسخة احتياطية مستحيلة.',
      AppLanguage.es: 'Haz primero una copia de tus datos: tras borrar, restaurar sin copia es imposible.',
      AppLanguage.de: 'Sichere zuerst deine Daten — nach dem Löschen ist Wiederherstellen ohne Sicherung unmöglich.',
      AppLanguage.fr: 'Sauvegarde d\'abord tes données — après suppression, restaurer sans sauvegarde est impossible.',
    },
    'takeEncryptedBackup': {
      AppLanguage.fa: 'گرفتن پشتیبان رمزدار',
      AppLanguage.en: 'Take encrypted backup',
      AppLanguage.ar: 'أخذ نسخة احتياطية مشفرة',
      AppLanguage.es: 'Crear copia cifrada',
      AppLanguage.de: 'Verschlüsselte Sicherung erstellen',
      AppLanguage.fr: 'Créer une sauvegarde chiffrée',
    },
    'encryptedBackupReady': {
      AppLanguage.fa: 'پشتیبان رمزدار آماده شد. حالا اگه مطمئنی، می‌تونی حذف کنی.',
      AppLanguage.en: 'Encrypted backup is ready. Now, if you are sure, you can delete.',
      AppLanguage.ar: 'النسخة الاحتياطية المشفرة جاهزة. الآن، إن كنت متأكدًا، يمكنك الحذف.',
      AppLanguage.es: 'La copia cifrada está lista. Ahora, si estás seguro, puedes borrar.',
      AppLanguage.de: 'Verschlüsselte Sicherung ist bereit. Jetzt kannst du löschen, wenn du sicher bist.',
      AppLanguage.fr: 'La sauvegarde chiffrée est prête. Maintenant, si tu es sûr, tu peux supprimer.',
    },
    'noBackupYetDelete': {
      AppLanguage.fa: 'هنوز پشتیبانی نگرفتی. برای حذف، اول یه پشتیبان رمزدار بگیر.',
      AppLanguage.en: 'You have not taken a backup yet. To delete, first take an encrypted backup.',
      AppLanguage.ar: 'لم تأخذ نسخة احتياطية بعد. للحذف، خذ أولًا نسخة احتياطية مشفرة.',
      AppLanguage.es: 'Aún no has hecho una copia. Para borrar, crea primero una copia cifrada.',
      AppLanguage.de: 'Du hast noch keine Sicherung erstellt. Erstelle zum Löschen zuerst eine verschlüsselte Sicherung.',
      AppLanguage.fr: 'Tu n\'as pas encore de sauvegarde. Pour supprimer, crée d\'abord une sauvegarde chiffrée.',
    },
    'deleteDriveCopyTitle': {
      AppLanguage.fa: 'نسخهٔ پشتیبان گوگل درایو و کلید بازیابی هم حذف شود',
      AppLanguage.en: 'Also delete the Google Drive backup and recovery key',
      AppLanguage.ar: 'حذف نسخة Google Drive الاحتياطية ومفتاح الاسترداد أيضًا',
      AppLanguage.es: 'Eliminar también la copia de Google Drive y la clave de recuperación',
      AppLanguage.de: 'Google-Drive-Sicherung und Wiederherstellungsschlüssel auch löschen',
      AppLanguage.fr: 'Supprimer aussi la sauvegarde Google Drive et la clé de récupération',
    },
    'deleteDriveCopyHint': {
      AppLanguage.fa: 'اگه انتخابش نکنی، نسخهٔ درایو می‌مونه و با کلید بازیابی قابل برگرداندنه.',
      AppLanguage.en: 'If you do not choose this, the Drive copy stays and can be restored with the recovery key.',
      AppLanguage.ar: 'إن لم تختر هذا، تبقى نسخة Drive ويمكن استعادتها بمفتاح الاسترداد.',
      AppLanguage.es: 'Si no lo eliges, la copia de Drive permanece y puede restaurarse con la clave de recuperación.',
      AppLanguage.de: 'Wenn du das nicht wählst, bleibt die Drive-Kopie und kann mit dem Wiederherstellungsschlüssel wiederhergestellt werden.',
      AppLanguage.fr: 'Si tu ne le choisis pas, la copie Drive reste et peut être restaurée avec la clé de récupération.',
    },
    'driveUnreachableNothingDeleted': {
      AppLanguage.fa: 'به گوگل درایو نرسیدم، پس هیچ‌چیز حذف نشد. اتصالت رو بررسی کن و دوباره تلاش کن.',
      AppLanguage.en: 'I could not reach Google Drive, so nothing was deleted. Check your connection and try again.',
      AppLanguage.ar: 'لم أصل إلى Google Drive، فلم يُحذف شيء. تحقق من اتصالك وحاول مجددًا.',
      AppLanguage.es: 'No pude llegar a Google Drive, así que no se borró nada. Revisa tu conexión e inténtalo de nuevo.',
      AppLanguage.de: 'Google Drive war nicht erreichbar, also wurde nichts gelöscht. Prüfe deine Verbindung und versuch es erneut.',
      AppLanguage.fr: 'Google Drive est injoignable, donc rien n\'a été supprimé. Vérifie ta connexion et réessaie.',
    },
    'understood': {
      AppLanguage.fa: 'فهمیدم',
      AppLanguage.en: 'Got it',
      AppLanguage.ar: 'فهمت',
      AppLanguage.es: 'Entendido',
      AppLanguage.de: 'Verstanden',
      AppLanguage.fr: 'Compris',
    },
    'privacyIntro': {
      AppLanguage.fa: '«سیستم زندگی شخصی» آفلاین و لوکال‌اوله؛ دادهٔ شخصی‌ت بدون اقدام خودت از گوشی خارج نمی‌شه. اینترنت برای پرداخت پریمیوم، گزارش خطای اختیاری با اجازهٔ خودت و — فقط اگه خودت وارد حساب گوگل بشی — پشتیبان رمزدار در فضای گوگل استفاده می‌شه.',
      AppLanguage.en: 'This app is offline and local-first; your personal data does not leave your phone without your action. Internet is used for premium payment, optional crash reporting with your permission and — only if you sign in to Google — encrypted backup in Google space.',
      AppLanguage.ar: 'هذا التطبيق يعمل دون اتصال ومحلي أولًا؛ بياناتك الشخصية لا تغادر هاتفك دون إجراء منك. يُستخدم الإنترنت لدفع Premium وتقارير الأعطال الاختيارية بإذنك و — فقط إن سجلت الدخول إلى Google — النسخ الاحتياطي المشفر في مساحة Google.',
      AppLanguage.es: 'Esta app es sin conexión y local primero; tus datos personales no salen de tu teléfono sin tu acción. Internet se usa para pago premium, informes de fallos opcionales con tu permiso y, solo si inicias sesión en Google, copia cifrada en el espacio de Google.',
      AppLanguage.de: 'Diese App ist offline und local-first; deine persönlichen Daten verlassen dein Handy nicht ohne deine Aktion. Internet wird für Premium-Zahlung, optionale Absturzberichte mit deiner Erlaubnis und — nur bei Google-Anmeldung — verschlüsselte Sicherung im Google-Bereich genutzt.',
      AppLanguage.fr: 'Cette app est hors ligne et locale d\'abord ; tes données personnelles ne quittent pas ton téléphone sans ton action. Internet sert au paiement premium, aux rapports de plantage facultatifs avec ta permission et — seulement si tu te connectes à Google — à la sauvegarde chiffrée dans l\'espace Google.',
    },
    'privacyLocal': {
      AppLanguage.fa: '• همهٔ اطلاعاتت روی همین گوشی ذخیره می‌شه؛ ورود با گوگل کاملاً اختیاریه و برنامه به فایل‌های درایوت دسترسی نداره، فقط به فضای پشتیبان خودش. اگه وارد بشی، پشتیبان رمزدارت خودکار و بی‌صدا در همون فضا به‌روز می‌شه. کلید رمزگشایی فقط روی همین گوشی می‌مونه و هیچ‌وقت کنار پشتیبان آپلود نمی‌شه؛ برای برگرداندن در گوشی تازه، کلید بازیابی رو از تنظیمات حساب بردار و اونجا وارد کن. بدون اون کلید، پشتیبان درایو باز نمی‌شه.',
      AppLanguage.en: '• All your information is stored on this phone; Google sign-in is fully optional and the app cannot access your Drive files, only its own backup space. If you sign in, your encrypted backup updates automatically and silently there. The decryption key stays only on this phone and is never uploaded beside the backup; to restore on a new phone, take the recovery key from account settings and enter it there. Without that key, the Drive backup cannot open.',
      AppLanguage.ar: '• كل معلوماتك محفوظة على هذا الهاتف؛ تسجيل الدخول إلى Google اختياري تمامًا ولا يستطيع التطبيق الوصول إلى ملفات Drive لديك، فقط إلى مساحة نسخته الاحتياطية. إن سجلت الدخول، تُحدَّث نسختك المشفرة تلقائيًا وبصمت هناك. مفتاح فك التشفير يبقى على هذا الهاتف فقط ولا يُرفع أبدًا بجانب النسخة؛ للاستعادة على هاتف جديد، خذ مفتاح الاسترداد من إعدادات الحساب وأدخله هناك. دون ذلك المفتاح، لا تُفتح نسخة Drive.',
      AppLanguage.es: '• Toda tu información se guarda en este teléfono; iniciar sesión con Google es totalmente opcional y la app no puede acceder a tus archivos de Drive, solo a su propio espacio de copia. Si inicias sesión, tu copia cifrada se actualiza automática y silenciosamente allí. La clave de descifrado queda solo en este teléfono y nunca se sube junto a la copia; para restaurar en un teléfono nuevo, toma la clave de recuperación de los ajustes de cuenta e introdúcela allí. Sin esa clave, la copia de Drive no se abre.',
      AppLanguage.de: '• Alle deine Informationen liegen auf diesem Handy; Google-Anmeldung ist völlig optional und die App kann nicht auf deine Drive-Dateien zugreifen, nur auf ihren eigenen Sicherungsbereich. Bei Anmeldung aktualisiert sich deine verschlüsselte Sicherung dort automatisch und still. Der Entschlüsselungsschlüssel bleibt nur auf diesem Handy und wird nie neben der Sicherung hochgeladen; zur Wiederherstellung auf einem neuen Handy nimm den Wiederherstellungsschlüssel aus den Kontoeinstellungen und gib ihn dort ein. Ohne ihn öffnet sich die Drive-Sicherung nicht.',
      AppLanguage.fr: '• Toutes tes informations sont sur ce téléphone ; la connexion Google est entièrement facultative et l\'app ne peut pas accéder à tes fichiers Drive, seulement à son propre espace de sauvegarde. Si tu te connectes, ta sauvegarde chiffrée s\'y met à jour automatiquement et silencieusement. La clé de déchiffrement reste uniquement sur ce téléphone et n\'est jamais envoyée à côté de la sauvegarde ; pour restaurer sur un nouveau téléphone, prends la clé de récupération dans les réglages du compte et saisis-la là-bas. Sans elle, la sauvegarde Drive ne s\'ouvre pas.',
    },
    'privacyNoAds': {
      AppLanguage.fa: '• بدون تبلیغ، بدون تحلیل رفتار و بدون ردیابی.',
      AppLanguage.en: '• No ads, no behavior analytics and no tracking.',
      AppLanguage.ar: '• بلا إعلانات وبلا تحليل سلوك وبلا تتبع.',
      AppLanguage.es: '• Sin anuncios, sin análisis de comportamiento y sin rastreo.',
      AppLanguage.de: '• Keine Werbung, keine Verhaltensanalyse und kein Tracking.',
      AppLanguage.fr: '• Sans publicité, sans analyse de comportement et sans suivi.',
    },
    'privacyPayment': {
      AppLanguage.fa: '• پرداخت پریمیوم رو فروشگاه (کافه‌بازار یا مایکت) انجام می‌ده؛ برنامه اطلاعات کارتت رو نمی‌بینه. فقط وضعیت اشتراکت به‌صورت رمزدار روی همین گوشی نگه داشته می‌شه و با پایان اشتراک هیچ داده‌ای حذف یا قفل نمی‌شه.',
      AppLanguage.en: '• The store (Cafe Bazaar or Myket) handles premium payment; the app never sees your card details. Only your subscription status is kept encrypted on this phone, and when a subscription ends no data is deleted or locked.',
      AppLanguage.ar: '• المتجر (Cafe Bazaar أو Myket) يتولى دفع Premium؛ التطبيق لا يرى بيانات بطاقتك أبدًا. تُحفظ حالة اشتراكك فقط مشفرة على هذا الهاتف، وعند انتهاء الاشتراك لا تُحذف أي بيانات ولا تُقفل.',
      AppLanguage.es: '• La tienda (Cafe Bazaar o Myket) gestiona el pago premium; la app nunca ve los datos de tu tarjeta. Solo el estado de tu suscripción se guarda cifrado en este teléfono, y al terminar la suscripción ningún dato se borra ni se bloquea.',
      AppLanguage.de: '• Der Store (Cafe Bazaar oder Myket) wickelt die Premium-Zahlung ab; die App sieht deine Kartendaten nie. Nur dein Abo-Status wird verschlüsselt auf diesem Handy gehalten, und bei Abo-Ende werden keine Daten gelöscht oder gesperrt.',
      AppLanguage.fr: '• La boutique (Cafe Bazaar ou Myket) gère le paiement premium ; l\'app ne voit jamais les données de ta carte. Seul l\'état de ton abonnement est conservé chiffré sur ce téléphone, et à la fin de l\'abonnement aucune donnée n\'est supprimée ni verrouillée.',
    },
    'privacyCrash': {
      AppLanguage.fa: '• گزارش خطا فقط با اجازهٔ صریح خودت فعال می‌شود و پیش‌فرض خاموش است؛ فعلاً هم هیچ سرویس گیرنده‌ای وصل نیست، پس حتی با روشن‌کردنش هم چیزی از گوشی بیرون نمی‌رود.',
      AppLanguage.en: '• Crash reporting activates only with your explicit permission and is off by default; no receiving service is connected yet, so even turning it on sends nothing off the phone.',
      AppLanguage.ar: '• تقارير الأعطال تعمل فقط بإذنك الصريح وهي متوقفة افتراضيًا؛ لا خدمة استقبال متصلة بعد، فحتى تشغيلها لا يرسل شيئًا خارج الهاتف.',
      AppLanguage.es: '• Los informes de fallos se activan solo con tu permiso explícito y están desactivados por defecto; aún no hay servicio receptor conectado, así que ni activarlos envía nada fuera del teléfono.',
      AppLanguage.de: '• Absturzberichte aktivieren sich nur mit deiner ausdrücklichen Erlaubnis und sind standardmäßig aus; noch ist kein Empfangsdienst verbunden, also sendet selbst Einschalten nichts vom Handy.',
      AppLanguage.fr: '• Les rapports de plantage ne s\'activent qu\'avec ta permission explicite et sont désactivés par défaut ; aucun service récepteur n\'est encore connecté, donc même les activer n\'envoie rien hors du téléphone.',
    },
    'privacyReminders': {
      AppLanguage.fa: '• یادآوری‌ها و آلارم‌ها کاملاً محلی زمان‌بندی می‌شوند.',
      AppLanguage.en: '• Reminders and alarms are scheduled fully locally.',
      AppLanguage.ar: '• التذكيرات والمنبهات تُجدول محليًا بالكامل.',
      AppLanguage.es: '• Recordatorios y alarmas se programan totalmente en local.',
      AppLanguage.de: '• Erinnerungen und Alarme werden vollständig lokal geplant.',
      AppLanguage.fr: '• Rappels et alarmes sont programmés entièrement en local.',
    },
    'privacyBackupFile': {
      AppLanguage.fa: '• فایل پشتیبانی که خودت می‌سازی با رمزی که انتخاب می‌کنی قفل می‌شه؛ بدون رمز باز نمی‌شه و اگه رمز رو فراموش کنی، راهی برای بازکردنش نیست. نسخه‌های خودکار روزانه فقط روی همین گوشی و در فضای خصوصی برنامه نگه داشته می‌شن.',
      AppLanguage.en: '• A backup file you create is locked with a password you choose; without it, it cannot open, and if you forget it there is no way in. Daily automatic copies stay only on this phone in the app\'s private space.',
      AppLanguage.ar: '• ملف النسخة الاحتياطية الذي تنشئه مقفل بكلمة مرور تختارها؛ دونها لا يُفتح، وإن نسيتها فلا سبيل للدخول. النسخ التلقائية اليومية تبقى على هذا الهاتف فقط في مساحة التطبيق الخاصة.',
      AppLanguage.es: '• Un archivo de copia que creas se bloquea con una contraseña que eliges; sin ella no se abre, y si la olvidas no hay forma de entrar. Las copias automáticas diarias quedan solo en este teléfono, en el espacio privado de la app.',
      AppLanguage.de: '• Eine von dir erstellte Sicherungsdatei ist mit einem von dir gewählten Passwort gesperrt; ohne es öffnet sie sich nicht, und bei Vergessen gibt es keinen Weg hinein. Tägliche automatische Kopien bleiben nur auf diesem Handy im privaten Bereich der App.',
      AppLanguage.fr: '• Un fichier de sauvegarde que tu crées est verrouillé par un mot de passe que tu choisis ; sans lui, il ne s\'ouvre pas, et si tu l\'oublies il n\'y a aucun moyen d\'y entrer. Les copies automatiques quotidiennes restent uniquement sur ce téléphone, dans l\'espace privé de l\'app.',
    },
    'privacyPin': {
      AppLanguage.fa: '• PIN ماژول «ترک عادت» و قفل اختیاری کل برنامه («قفل برنامه»، پیش‌فرض خاموش) فقط درِ ورودن؛ رمز اصلی داده‌ها همون رمزگذاری روی گوشی است و برای هیچ‌کدوم راه بازیابی وجود نداره.',
      AppLanguage.en: '• The quit-habit PIN and optional whole-app lock (off by default) are only entry doors; the main data protection is on-device encryption, and neither has a recovery path.',
      AppLanguage.ar: '• رمز PIN لترك العادات وقفل التطبيق الاختياري (متوقف افتراضيًا) مجرد أبواب دخول؛ الحماية الأساسية للبيانات هي التشفير على الجهاز، ولا سبيل لاسترداد أي منهما.',
      AppLanguage.es: '• El PIN de dejar hábitos y el bloqueo opcional de toda la app (desactivado por defecto) son solo puertas de entrada; la protección principal es el cifrado en el dispositivo, y ninguno tiene recuperación.',
      AppLanguage.de: '• Die PIN zum Gewohnheiten-Ablegen und die optionale App-Sperre (standardmäßig aus) sind nur Eingangstüren; der Hauptschutz ist die Verschlüsselung auf dem Gerät, und keine hat einen Wiederherstellungsweg.',
      AppLanguage.fr: '• Le PIN d\'abandon d\'habitudes et le verrouillage facultatif de toute l\'app (désactivé par défaut) ne sont que des portes d\'entrée ; la protection principale est le chiffrement sur l\'appareil, et aucun n\'a de récupération.',
    },
    'privacyDelete': {
      AppLanguage.fa: '• حذف کامل داده‌ها از همین صفحهٔ تنظیمات ممکن است؛ حذف نسخهٔ درایو و کلید بازیابی انتخاب جداگانه و صریح خودته.',
      AppLanguage.en: '• Full data deletion is available from this settings page; deleting the Drive copy and recovery key is your separate explicit choice.',
      AppLanguage.ar: '• حذف البيانات الكامل متاح من صفحة الإعدادات هذه؛ حذف نسخة Drive ومفتاح الاسترداد اختيارك الصريح المنفصل.',
      AppLanguage.es: '• El borrado completo de datos está en esta página de ajustes; eliminar la copia de Drive y la clave de recuperación es tu elección explícita y separada.',
      AppLanguage.de: '• Vollständiges Löschen der Daten geht von dieser Einstellungsseite; Drive-Kopie und Wiederherstellungsschlüssel zu löschen ist deine separate ausdrückliche Wahl.',
      AppLanguage.fr: '• La suppression complète des données se fait depuis cette page de réglages ; supprimer la copie Drive et la clé de récupération est ton choix explicite et séparé.',
    },
    'privacyAssistant': {
      AppLanguage.fa: '• دستیار متنی آفلاین روی گوشی کار می‌کنه. پاسخ آنلاین فقط وقتی فعاله که پروکسی واسط تنظیم شده باشه؛ هیچ کلید API داخل برنامه نیست و بدون پروکسی چیزی برای پاسخ آنلاین از گوشی بیرون نمی‌ره.',
      AppLanguage.en: '• The text assistant works offline on the phone. Online replies activate only when a proxy is configured; there is no API key inside the app, and without a proxy nothing leaves the phone for online replies.',
      AppLanguage.ar: '• المساعد النصي يعمل دون اتصال على الهاتف. الردود عبر الإنترنت تعمل فقط عند إعداد وكيل؛ لا مفتاح API داخل التطبيق، ودون وكيل لا يغادر شيء الهاتف للردود عبر الإنترنت.',
      AppLanguage.es: '• El asistente de texto funciona sin conexión en el teléfono. Las respuestas en línea se activan solo con un proxy configurado; no hay clave API dentro de la app y sin proxy nada sale del teléfono para respuestas en línea.',
      AppLanguage.de: '• Der Textassistent arbeitet offline auf dem Handy. Online-Antworten aktivieren sich nur mit konfiguriertem Proxy; es gibt keinen API-Schlüssel in der App, und ohne Proxy verlässt nichts das Handy für Online-Antworten.',
      AppLanguage.fr: '• L\'assistant texte fonctionne hors ligne sur le téléphone. Les réponses en ligne ne s\'activent qu\'avec un proxy configuré ; il n\'y a aucune clé API dans l\'app, et sans proxy rien ne quitte le téléphone pour les réponses en ligne.',
    },
    'privacyWeb': {
      AppLanguage.fa: '• نسخهٔ وب فقط پیش‌نمایش است و داده‌هایش رمزنگاری نمی‌شود؛ برای اطلاعات واقعی از برنامهٔ اندروید استفاده کن.',
      AppLanguage.en: '• The web version is preview only and its data is not encrypted; use the Android app for real information.',
      AppLanguage.ar: '• نسخة الويب معاينة فقط وبياناتها غير مشفرة؛ استخدم تطبيق Android للمعلومات الحقيقية.',
      AppLanguage.es: '• La versión web es solo vista previa y sus datos no están cifrados; usa la app Android para información real.',
      AppLanguage.de: '• Die Web-Version ist nur Vorschau und ihre Daten sind nicht verschlüsselt; nutze die Android-App für echte Informationen.',
      AppLanguage.fr: '• La version web n\'est qu\'un aperçu et ses données ne sont pas chiffrées ; utilise l\'app Android pour les vraies informations.',
    },
    'privacyFullText': {
      AppLanguage.fa: 'متن کامل سیاست حریم خصوصی در صفحهٔ برنامه در فروشگاه (کافه‌بازار) منتشر می‌شود.',
      AppLanguage.en: 'The full privacy policy is published on the app\'s store page (Cafe Bazaar).',
      AppLanguage.ar: 'سياسة الخصوصية الكاملة منشورة في صفحة التطبيق بالمتجر (Cafe Bazaar).',
      AppLanguage.es: 'La política de privacidad completa se publica en la página de la app en la tienda (Cafe Bazaar).',
      AppLanguage.de: 'Die vollständige Datenschutzerklärung steht auf der Store-Seite der App (Cafe Bazaar).',
      AppLanguage.fr: 'La politique de confidentialité complète est publiée sur la page de l\'app dans la boutique (Cafe Bazaar).',
    },
    'yourAppSettings': {
      AppLanguage.fa: 'تنظیمات برنامهٔ تو',
      AppLanguage.en: 'Your app settings',
      AppLanguage.ar: 'إعدادات تطبيقك',
      AppLanguage.es: 'Ajustes de tu app',
      AppLanguage.de: 'Einstellungen deiner App',
      AppLanguage.fr: 'Réglages de ton app',
    },
    'pinSet': {
      AppLanguage.fa: 'PIN تنظیم شده است.',
      AppLanguage.en: 'PIN is set.',
      AppLanguage.ar: 'تم تعيين PIN.',
      AppLanguage.es: 'PIN configurado.',
      AppLanguage.de: 'PIN ist gesetzt.',
      AppLanguage.fr: 'PIN défini.',
    },
    'crashTitle': {
      AppLanguage.fa: 'گزارش خطا برای بهترشدن برنامه',
      AppLanguage.en: 'Crash reports to improve the app',
      AppLanguage.ar: 'تقارير الأعطال لتحسين التطبيق',
      AppLanguage.es: 'Informes de fallos para mejorar la app',
      AppLanguage.de: 'Absturzberichte zur Verbesserung der App',
      AppLanguage.fr: 'Rapports de plantage pour améliorer l\'app',
    },
    'crashHint': {
      AppLanguage.fa: 'پیش‌فرض خاموشه و فعلاً چیزی از گوشیت بیرون نمی‌ره.',
      AppLanguage.en: 'Off by default, and nothing leaves your phone yet.',
      AppLanguage.ar: 'متوقف افتراضيًا، ولا شيء يغادر هاتفك بعد.',
      AppLanguage.es: 'Desactivado por defecto y aún nada sale de tu teléfono.',
      AppLanguage.de: 'Standardmäßig aus, und noch verlässt nichts dein Handy.',
      AppLanguage.fr: 'Désactivé par défaut, et rien ne quitte encore ton téléphone.',
    },
    'saveFailedRetry': {
      AppLanguage.fa: 'ذخیره نشد. یه بار دیگه تلاش کن.',
      AppLanguage.en: 'Could not save. Try once more.',
      AppLanguage.ar: 'لم يُحفظ. حاول مرة أخرى.',
      AppLanguage.es: 'No se pudo guardar. Inténtalo otra vez.',
      AppLanguage.de: 'Speichern fehlgeschlagen. Versuch es noch einmal.',
      AppLanguage.fr: 'Enregistrement impossible. Réessaie une fois.',
    },
    'less': {
      AppLanguage.fa: 'کمتر',
      AppLanguage.en: 'Less',
      AppLanguage.ar: 'أقل',
      AppLanguage.es: 'Menos',
      AppLanguage.de: 'Weniger',
      AppLanguage.fr: 'Moins',
    },
    'more': {
      AppLanguage.fa: 'بیشتر',
      AppLanguage.en: 'More',
      AppLanguage.ar: 'أكثر',
      AppLanguage.es: 'Más',
      AppLanguage.de: 'Mehr',
      AppLanguage.fr: 'Plus',
    },
    'yourAccount': {
      AppLanguage.fa: 'حساب تو',
      AppLanguage.en: 'Your account',
      AppLanguage.ar: 'حسابك',
      AppLanguage.es: 'Tu cuenta',
      AppLanguage.de: 'Dein Konto',
      AppLanguage.fr: 'Ton compte',
    },
    'googleAccount': {
      AppLanguage.fa: 'حساب گوگل',
      AppLanguage.en: 'Google account',
      AppLanguage.ar: 'حساب Google',
      AppLanguage.es: 'Cuenta de Google',
      AppLanguage.de: 'Google-Konto',
      AppLanguage.fr: 'Compte Google',
    },
    'subscriptionStatus': {
      AppLanguage.fa: 'وضعیت اشتراک',
      AppLanguage.en: 'Subscription status',
      AppLanguage.ar: 'حالة الاشتراك',
      AppLanguage.es: 'Estado de suscripción',
      AppLanguage.de: 'Abo-Status',
      AppLanguage.fr: 'État de l\'abonnement',
    },
    'googleSignIn': {
      AppLanguage.fa: 'ورود با گوگل',
      AppLanguage.en: 'Sign in with Google',
      AppLanguage.ar: 'تسجيل الدخول بـ Google',
      AppLanguage.es: 'Iniciar sesión con Google',
      AppLanguage.de: 'Mit Google anmelden',
      AppLanguage.fr: 'Se connecter avec Google',
    },
    'googleNotConfigured': {
      AppLanguage.fa: 'ورود با گوگل برای این نسخه هنوز تنظیم نشده؛ به‌زودی فعال می‌شه.',
      AppLanguage.en: 'Google sign-in is not configured for this version yet; it will be enabled soon.',
      AppLanguage.ar: 'تسجيل الدخول بـ Google غير مُعد لهذا الإصدار بعد؛ سيُفعَّل قريبًا.',
      AppLanguage.es: 'El inicio con Google aún no está configurado para esta versión; se activará pronto.',
      AppLanguage.de: 'Google-Anmeldung ist für diese Version noch nicht eingerichtet; sie wird bald aktiviert.',
      AppLanguage.fr: 'La connexion Google n\'est pas encore configurée pour cette version ; elle sera bientôt activée.',
    },
    'googleSignInExplain': {
      AppLanguage.fa: 'با حساب گوگل وارد شو تا اطلاعاتت خودکار، بی‌صدا و رمزدار در پوشهٔ پنهانِ مخصوص همین برنامه در گوگل درایو تو نگه داشته بشه؛ برنامه فقط به همان پوشه دسترسی می‌خواهد و فایل‌های دیگر درایوت را نمی‌بیند. کلید بازیابی فقط روی همین گوشی می‌مونه؛ گوشی رو عوض کردی، اون کلید رو از تنظیمات حساب گوشی قبلی بردار و در گوشی تازه وارد کن.',
      AppLanguage.en: 'Sign in with Google so your data is kept automatically, silently and encrypted in this app\'s hidden folder in your Google Drive; the app asks access only to that folder and cannot see your other Drive files. The recovery key stays only on this phone; if you change phones, take it from the old phone\'s account settings and enter it on the new phone.',
      AppLanguage.ar: 'سجّل الدخول بـ Google ليُحفظ بياناتك تلقائيًا وبصمت ومشفرة في مجلد هذا التطبيق المخفي في Google Drive لديك؛ التطبيق يطلب الوصول إلى ذلك المجلد فقط ولا يرى ملفات Drive الأخرى. مفتاح الاسترداد يبقى على هذا الهاتف فقط؛ إن غيّرت الهاتف، خذه من إعدادات حساب الهاتف القديم وأدخله في الهاتف الجديد.',
      AppLanguage.es: 'Inicia sesión con Google para que tus datos se guarden automática, silenciosa y cifradamente en la carpeta oculta de esta app en tu Google Drive; la app pide acceso solo a esa carpeta y no ve tus demás archivos de Drive. La clave de recuperación queda solo en este teléfono; si cambias de teléfono, tómala de los ajustes de cuenta del anterior e introdúcela en el nuevo.',
      AppLanguage.de: 'Melde dich mit Google an, damit deine Daten automatisch, still und verschlüsselt im versteckten Ordner dieser App in deinem Google Drive liegen; die App verlangt nur Zugriff auf diesen Ordner und sieht deine anderen Drive-Dateien nicht. Der Wiederherstellungsschlüssel bleibt nur auf diesem Handy; bei Handywechsel nimm ihn aus den Kontoeinstellungen des alten Handys und gib ihn auf dem neuen ein.',
      AppLanguage.fr: 'Connecte-toi avec Google pour que tes données soient conservées automatiquement, silencieusement et chiffrées dans le dossier caché de cette app dans ton Google Drive ; l\'app ne demande l\'accès qu\'à ce dossier et ne voit pas tes autres fichiers Drive. La clé de récupération reste uniquement sur ce téléphone ; si tu changes de téléphone, prends-la dans les réglages du compte de l\'ancien et saisis-la sur le nouveau.',
    },
    'backupNoSyncYet': {
      AppLanguage.fa: 'پشتیبان رمزدار در گوگل درایو توست؛ هنوز همگام‌سازی موفقی روی این گوشی ثبت نشده.',
      AppLanguage.en: 'Your encrypted backup is in your Google Drive; no successful sync has been recorded on this phone yet.',
      AppLanguage.ar: 'نسختك الاحتياطية المشفرة في Google Drive لديك؛ لم تُسجَّل مزامنة ناجحة على هذا الهاتف بعد.',
      AppLanguage.es: 'Tu copia cifrada está en tu Google Drive; aún no se registró una sincronización exitosa en este teléfono.',
      AppLanguage.de: 'Deine verschlüsselte Sicherung liegt in deinem Google Drive; auf diesem Handy ist noch keine erfolgreiche Synchronisierung verzeichnet.',
      AppLanguage.fr: 'Ta sauvegarde chiffrée est dans ton Google Drive ; aucune synchronisation réussie n\'a encore été enregistrée sur ce téléphone.',
    },
    'lastBackupPrefix': {
      AppLanguage.fa: 'آخرین پشتیبان موفق در گوگل درایو',
      AppLanguage.en: 'Last successful backup in Google Drive',
      AppLanguage.ar: 'آخر نسخة احتياطية ناجحة في Google Drive',
      AppLanguage.es: 'Última copia exitosa en Google Drive',
      AppLanguage.de: 'Letzte erfolgreiche Sicherung in Google Drive',
      AppLanguage.fr: 'Dernière sauvegarde réussie dans Google Drive',
    },
    'backupEncryptedKeyHere': {
      AppLanguage.fa: 'رمزدار، و کلیدش فقط روی همین گوشی است.',
      AppLanguage.en: 'encrypted, and its key is only on this phone.',
      AppLanguage.ar: 'مشفرة، ومفتاحها على هذا الهاتف فقط.',
      AppLanguage.es: 'cifrada, y su clave está solo en este teléfono.',
      AppLanguage.de: 'verschlüsselt, und ihr Schlüssel ist nur auf diesem Handy.',
      AppLanguage.fr: 'chiffrée, et sa clé est uniquement sur ce téléphone.',
    },
    'accountSwitchWarning': {
      AppLanguage.fa: 'اطلاعات این گوشی مال یه حساب گوگل دیگه است. تا انتخاب نکنی هیچ اطلاعاتی جابه‌جا یا بازنویسی نمی‌شه و دادهٔ دو حساب قاطی نمی‌شن.',
      AppLanguage.en: 'This phone\'s data belongs to another Google account. Until you choose, nothing moves or is overwritten and the two accounts\' data never mix.',
      AppLanguage.ar: 'بيانات هذا الهاتف تخص حساب Google آخر. حتى تختار، لا شيء يتحرك أو يُكتب فوقه ولا تختلط بيانات الحسابين.',
      AppLanguage.es: 'Los datos de este teléfono pertenecen a otra cuenta de Google. Hasta que elijas, nada se mueve ni se sobrescribe y los datos de ambas cuentas no se mezclan.',
      AppLanguage.de: 'Die Daten dieses Handys gehören zu einem anderen Google-Konto. Bis du wählst, bewegt oder überschreibt sich nichts und die Daten beider Konten vermischen sich nicht.',
      AppLanguage.fr: 'Les données de ce téléphone appartiennent à un autre compte Google. Tant que tu ne choisis pas, rien ne bouge ni ne s\'écrase et les données des deux comptes ne se mélangent pas.',
    },
    'uploadLocalToAccount': {
      AppLanguage.fa: 'اطلاعات این گوشی به این حساب برود',
      AppLanguage.en: 'Send this phone\'s data to this account',
      AppLanguage.ar: 'إرسال بيانات هذا الهاتف إلى هذا الحساب',
      AppLanguage.es: 'Enviar los datos de este teléfono a esta cuenta',
      AppLanguage.de: 'Daten dieses Handys an dieses Konto senden',
      AppLanguage.fr: 'Envoyer les données de ce téléphone vers ce compte',
    },
    'restoreAccountBackup': {
      AppLanguage.fa: 'پشتیبان این حساب برگردد',
      AppLanguage.en: 'Restore this account\'s backup',
      AppLanguage.ar: 'استعادة نسخة هذا الحساب الاحتياطية',
      AppLanguage.es: 'Restaurar la copia de esta cuenta',
      AppLanguage.de: 'Sicherung dieses Kontos wiederherstellen',
      AppLanguage.fr: 'Restaurer la sauvegarde de ce compte',
    },
    'restoreAccountFailed': {
      AppLanguage.fa: 'برگرداندن پشتیبان این حساب نشد؛ اطلاعات این گوشی دست‌نخورده موند. شاید کلید بازیابی لازم باشد.',
      AppLanguage.en: 'Restoring this account\'s backup failed; this phone\'s data stayed untouched. A recovery key may be needed.',
      AppLanguage.ar: 'فشلت استعادة نسخة هذا الحساب؛ بيانات هذا الهاتف بقيت دون مساس. قد يلزم مفتاح استرداد.',
      AppLanguage.es: 'No se pudo restaurar la copia de esta cuenta; los datos de este teléfono quedaron intactos. Puede hacer falta la clave de recuperación.',
      AppLanguage.de: 'Wiederherstellen der Sicherung dieses Kontos fehlgeschlagen; die Daten dieses Handys blieben unverändert. Vielleicht ist ein Wiederherstellungsschlüssel nötig.',
      AppLanguage.fr: 'La restauration de la sauvegarde de ce compte a échoué ; les données de ce téléphone sont restées intactes. Une clé de récupération peut être nécessaire.',
    },
    'signOutBackPrevious': {
      AppLanguage.fa: 'خروج و برگشت به حساب قبلی',
      AppLanguage.en: 'Sign out and return to previous account',
      AppLanguage.ar: 'تسجيل الخروج والعودة إلى الحساب السابق',
      AppLanguage.es: 'Cerrar sesión y volver a la cuenta anterior',
      AppLanguage.de: 'Abmelden und zum vorherigen Konto zurück',
      AppLanguage.fr: 'Se déconnecter et revenir au compte précédent',
    },
    'syncConflictWarning': {
      AppLanguage.fa: 'نسخهٔ تازه‌تری از یه دستگاه دیگه در گوگل هست. کدوم نسخه بمونه؟ تا انتخاب نکنی هیچ‌کدوم بازنویسی نمی‌شن.',
      AppLanguage.en: 'A newer version from another device is in Google. Which version stays? Until you choose, neither is overwritten.',
      AppLanguage.ar: 'توجد نسخة أحدث من جهاز آخر في Google. أي نسخة تبقى؟ حتى تختار، لا تُكتب أي منهما فوق الأخرى.',
      AppLanguage.es: 'Hay una versión más nueva de otro dispositivo en Google. ¿Qué versión queda? Hasta que elijas, ninguna se sobrescribe.',
      AppLanguage.de: 'Eine neuere Version von einem anderen Gerät liegt in Google. Welche bleibt? Bis du wählst, wird keine überschrieben.',
      AppLanguage.fr: 'Une version plus récente d\'un autre appareil est dans Google. Quelle version reste ? Tant que tu ne choisis pas, aucune ne s\'écrase.',
    },
    'keepLocalData': {
      AppLanguage.fa: 'اطلاعات همین گوشی بماند',
      AppLanguage.en: 'Keep this phone\'s data',
      AppLanguage.ar: 'إبقاء بيانات هذا الهاتف',
      AppLanguage.es: 'Conservar los datos de este teléfono',
      AppLanguage.de: 'Daten dieses Handys behalten',
      AppLanguage.fr: 'Conserver les données de ce téléphone',
    },
    'restoreOtherDevice': {
      AppLanguage.fa: 'نسخهٔ دستگاه دیگه برگردد',
      AppLanguage.en: 'Restore the other device\'s version',
      AppLanguage.ar: 'استعادة نسخة الجهاز الآخر',
      AppLanguage.es: 'Restaurar la versión del otro dispositivo',
      AppLanguage.de: 'Version des anderen Geräts wiederherstellen',
      AppLanguage.fr: 'Restaurer la version de l\'autre appareil',
    },
    'restoreDriveFailed': {
      AppLanguage.fa: 'برگرداندن نسخهٔ درایو نشد؛ اطلاعات این گوشی دست‌نخورده موند.',
      AppLanguage.en: 'Restoring the Drive version failed; this phone\'s data stayed untouched.',
      AppLanguage.ar: 'فشلت استعادة نسخة Drive؛ بيانات هذا الهاتف بقيت دون مساس.',
      AppLanguage.es: 'No se pudo restaurar la versión de Drive; los datos de este teléfono quedaron intactos.',
      AppLanguage.de: 'Wiederherstellen der Drive-Version fehlgeschlagen; die Daten dieses Handys blieben unverändert.',
      AppLanguage.fr: 'La restauration de la version Drive a échoué ; les données de ce téléphone sont restées intactes.',
    },
    'recoveryKeyTitle': {
      AppLanguage.fa: 'کلید بازیابی پشتیبان',
      AppLanguage.en: 'Backup recovery key',
      AppLanguage.ar: 'مفتاح استرداد النسخة الاحتياطية',
      AppLanguage.es: 'Clave de recuperación de la copia',
      AppLanguage.de: 'Wiederherstellungsschlüssel der Sicherung',
      AppLanguage.fr: 'Clé de récupération de la sauvegarde',
    },
    'recoveryKeyHint': {
      AppLanguage.fa: 'برای برگرداندن اطلاعات در گوشی تازه لازمه؛ یه جای امن نگهش دار',
      AppLanguage.en: 'Needed to restore data on a new phone; keep it somewhere safe',
      AppLanguage.ar: 'يلزم لاستعادة البيانات على هاتف جديد؛ احفظه في مكان آمن',
      AppLanguage.es: 'Necesaria para restaurar datos en un teléfono nuevo; guárdala en un lugar seguro',
      AppLanguage.de: 'Nötig zur Wiederherstellung auf einem neuen Handy; bewahre ihn sicher auf',
      AppLanguage.fr: 'Nécessaire pour restaurer les données sur un nouveau téléphone ; garde-la en lieu sûr',
    },
    'importRecoveryKeyTitle': {
      AppLanguage.fa: 'وارد کردن کلید بازیابی',
      AppLanguage.en: 'Enter recovery key',
      AppLanguage.ar: 'إدخال مفتاح الاسترداد',
      AppLanguage.es: 'Introducir clave de recuperación',
      AppLanguage.de: 'Wiederherstellungsschlüssel eingeben',
      AppLanguage.fr: 'Saisir la clé de récupération',
    },
    'driveWaitingKey': {
      AppLanguage.fa: 'پشتیبان درایو منتظر کلید گوشی قبلیته',
      AppLanguage.en: 'Drive backup is waiting for your previous phone\'s key',
      AppLanguage.ar: 'نسخة Drive تنتظر مفتاح هاتفك السابق',
      AppLanguage.es: 'La copia de Drive espera la clave de tu teléfono anterior',
      AppLanguage.de: 'Drive-Sicherung wartet auf den Schlüssel deines vorherigen Handys',
      AppLanguage.fr: 'La sauvegarde Drive attend la clé de ton ancien téléphone',
    },
    'enterPreviousKeyHere': {
      AppLanguage.fa: 'کلید گوشی قبلی رو اینجا وارد کن',
      AppLanguage.en: 'Enter your previous phone\'s key here',
      AppLanguage.ar: 'أدخل مفتاح هاتفك السابق هنا',
      AppLanguage.es: 'Introduce aquí la clave de tu teléfono anterior',
      AppLanguage.de: 'Gib hier den Schlüssel deines vorherigen Handys ein',
      AppLanguage.fr: 'Saisis ici la clé de ton ancien téléphone',
    },
    'recoverWithPassphrase': {
      AppLanguage.fa: 'بازیابی با رمز بازیابی',
      AppLanguage.en: 'Recover with recovery passphrase',
      AppLanguage.ar: 'الاسترداد بعبارة الاسترداد',
      AppLanguage.es: 'Recuperar con frase de recuperación',
      AppLanguage.de: 'Mit Wiederherstellungs-Passphrase wiederherstellen',
      AppLanguage.fr: 'Récupérer avec la phrase de récupération',
    },
    'backupPassphraseTitle': {
      AppLanguage.fa: 'رمز بازیابی پشتیبان',
      AppLanguage.en: 'Backup recovery passphrase',
      AppLanguage.ar: 'عبارة استرداد النسخة الاحتياطية',
      AppLanguage.es: 'Frase de recuperación de la copia',
      AppLanguage.de: 'Wiederherstellungs-Passphrase der Sicherung',
      AppLanguage.fr: 'Phrase de récupération de la sauvegarde',
    },
    'enterPassphraseRestore': {
      AppLanguage.fa: 'رمز بازیابیت رو وارد کن تا اطلاعاتت از حساب گوگل برگرده',
      AppLanguage.en: 'Enter your recovery passphrase to restore your data from your Google account',
      AppLanguage.ar: 'أدخل عبارة الاسترداد لاستعادة بياناتك من حساب Google',
      AppLanguage.es: 'Introduce tu frase de recuperación para restaurar tus datos desde tu cuenta de Google',
      AppLanguage.de: 'Gib deine Wiederherstellungs-Passphrase ein, um deine Daten aus deinem Google-Konto wiederherzustellen',
      AppLanguage.fr: 'Saisis ta phrase de récupération pour restaurer tes données depuis ton compte Google',
    },
    'choosePassphraseHint': {
      AppLanguage.fa: 'یه رمز انتخاب کن؛ بعد از حذف برنامه یا در گوشی تازه، ورود با گوگل و همین رمز اطلاعاتت رو برمی‌گردونه',
      AppLanguage.en: 'Choose a passphrase; after deleting the app or on a new phone, Google sign-in plus this passphrase restores your data',
      AppLanguage.ar: 'اختر عبارة؛ بعد حذف التطبيق أو على هاتف جديد، تسجيل الدخول بـ Google مع هذه العبارة يستعيد بياناتك',
      AppLanguage.es: 'Elige una frase; tras borrar la app o en un teléfono nuevo, iniciar sesión con Google y esta frase restaura tus datos',
      AppLanguage.de: 'Wähle eine Passphrase; nach Löschen der App oder auf neuem Handy stellt Google-Anmeldung plus diese Passphrase deine Daten wieder her',
      AppLanguage.fr: 'Choisis une phrase ; après suppression de l\'app ou sur un nouveau téléphone, la connexion Google plus cette phrase restaure tes données',
    },
    'signOut': {
      AppLanguage.fa: 'خروج از حساب',
      AppLanguage.en: 'Sign out',
      AppLanguage.ar: 'تسجيل الخروج',
      AppLanguage.es: 'Cerrar sesión',
      AppLanguage.de: 'Abmelden',
      AppLanguage.fr: 'Se déconnecter',
    },
    'googleBackupHiddenHint': {
      AppLanguage.fa: 'پشتیبان رمزدار در پوشهٔ پنهان مخصوص برنامه در درایو تو؛ برنامه فایل‌های دیگرت را نمی‌بیند',
      AppLanguage.en: 'Encrypted backup in the app\'s hidden folder in your Drive; the app cannot see your other files',
      AppLanguage.ar: 'نسخة مشفرة في مجلد التطبيق المخفي في Drive لديك؛ التطبيق لا يرى ملفاتك الأخرى',
      AppLanguage.es: 'Copia cifrada en la carpeta oculta de la app en tu Drive; la app no ve tus demás archivos',
      AppLanguage.de: 'Verschlüsselte Sicherung im versteckten App-Ordner in deinem Drive; die App sieht deine anderen Dateien nicht',
      AppLanguage.fr: 'Sauvegarde chiffrée dans le dossier caché de l\'app dans ton Drive ; l\'app ne voit pas tes autres fichiers',
    },
    'notConfiguredSoon': {
      AppLanguage.fa: 'برای این نسخه هنوز تنظیم نشده؛ به‌زودی فعال می‌شه',
      AppLanguage.en: 'Not configured for this version yet; enabled soon',
      AppLanguage.ar: 'غير مُعد لهذا الإصدار بعد؛ يُفعَّل قريبًا',
      AppLanguage.es: 'Aún no configurado para esta versión; se activará pronto',
      AppLanguage.de: 'Für diese Version noch nicht eingerichtet; bald aktiviert',
      AppLanguage.fr: 'Pas encore configuré pour cette version ; bientôt activé',
    },
    'recoveryKeyExplain': {
      AppLanguage.fa: 'این کلید فقط روی همین گوشی هست و هیچ‌جا آپلود نمی‌شه. برای برگرداندن پشتیبان در گوشی تازه لازمه؛ هرکی این کلید و فایل پشتیبان رو داشته باشه می‌تونه اطلاعاتت رو باز کنه، پس یه جای امن نگهش دار.',
      AppLanguage.en: 'This key exists only on this phone and is uploaded nowhere. It is needed to restore the backup on a new phone; anyone holding this key and the backup file can open your data, so keep it somewhere safe.',
      AppLanguage.ar: 'هذا المفتاح موجود على هذا الهاتف فقط ولا يُرفع إلى أي مكان. يلزم لاستعادة النسخة على هاتف جديد؛ أي حامل لهذا المفتاح وملف النسخة يستطيع فتح بياناتك، فاحفظه في مكان آمن.',
      AppLanguage.es: 'Esta clave existe solo en este teléfono y no se sube a ningún sitio. Es necesaria para restaurar la copia en un teléfono nuevo; quien tenga esta clave y el archivo de copia puede abrir tus datos, así que guárdala en un lugar seguro.',
      AppLanguage.de: 'Dieser Schlüssel existiert nur auf diesem Handy und wird nirgendwo hochgeladen. Er ist zur Wiederherstellung auf neuem Handy nötig; wer diesen Schlüssel und die Sicherungsdatei hat, kann deine Daten öffnen, also bewahre ihn sicher auf.',
      AppLanguage.fr: 'Cette clé n\'existe que sur ce téléphone et n\'est envoyée nulle part. Elle est nécessaire pour restaurer la sauvegarde sur un nouveau téléphone ; quiconque détient cette clé et le fichier de sauvegarde peut ouvrir tes données, garde-la donc en lieu sûr.',
    },
    'recoveryKeyCopied': {
      AppLanguage.fa: 'کلید بازیابی کپی شد.',
      AppLanguage.en: 'Recovery key copied.',
      AppLanguage.ar: 'تم نسخ مفتاح الاسترداد.',
      AppLanguage.es: 'Clave de recuperación copiada.',
      AppLanguage.de: 'Wiederherstellungsschlüssel kopiert.',
      AppLanguage.fr: 'Clé de récupération copiée.',
    },
    'copy': {
      AppLanguage.fa: 'کپی کردن',
      AppLanguage.en: 'Copy',
      AppLanguage.ar: 'نسخ',
      AppLanguage.es: 'Copiar',
      AppLanguage.de: 'Kopieren',
      AppLanguage.fr: 'Copier',
    },
    'close': {
      AppLanguage.fa: 'بستن',
      AppLanguage.en: 'Close',
      AppLanguage.ar: 'إغلاق',
      AppLanguage.es: 'Cerrar',
      AppLanguage.de: 'Schließen',
      AppLanguage.fr: 'Fermer',
    },
    'importKeyExplain': {
      AppLanguage.fa: 'کلید بازیابی گوشی قبلیت رو وارد کن تا پشتیبان رمزدار درایو روی این گوشی برگرده.',
      AppLanguage.en: 'Enter your previous phone\'s recovery key to restore the encrypted Drive backup on this phone.',
      AppLanguage.ar: 'أدخل مفتاح استرداد هاتفك السابق لاستعادة نسخة Drive المشفرة على هذا الهاتف.',
      AppLanguage.es: 'Introduce la clave de recuperación de tu teléfono anterior para restaurar la copia cifrada de Drive en este teléfono.',
      AppLanguage.de: 'Gib den Wiederherstellungsschlüssel deines vorherigen Handys ein, um die verschlüsselte Drive-Sicherung auf diesem Handy wiederherzustellen.',
      AppLanguage.fr: 'Saisis la clé de récupération de ton ancien téléphone pour restaurer la sauvegarde Drive chiffrée sur ce téléphone.',
    },
    'recoveryKey': {
      AppLanguage.fa: 'کلید بازیابی',
      AppLanguage.en: 'Recovery key',
      AppLanguage.ar: 'مفتاح الاسترداد',
      AppLanguage.es: 'Clave de recuperación',
      AppLanguage.de: 'Wiederherstellungsschlüssel',
      AppLanguage.fr: 'Clé de récupération',
    },
    'enter': {
      AppLanguage.fa: 'وارد کن',
      AppLanguage.en: 'Enter',
      AppLanguage.ar: 'إدخال',
      AppLanguage.es: 'Introducir',
      AppLanguage.de: 'Eingeben',
      AppLanguage.fr: 'Saisir',
    },
    'keyRegisteredRestoring': {
      AppLanguage.fa: 'کلید بازیابی ثبت شد و بازیابی پشتیبان شروع شد.',
      AppLanguage.en: 'Recovery key registered and backup restore started.',
      AppLanguage.ar: 'تم تسجيل مفتاح الاسترداد وبدأت استعادة النسخة.',
      AppLanguage.es: 'Clave registrada y restauración de la copia iniciada.',
      AppLanguage.de: 'Schlüssel registriert und Wiederherstellung gestartet.',
      AppLanguage.fr: 'Clé enregistrée et restauration de la sauvegarde commencée.',
    },
    'keyWrong': {
      AppLanguage.fa: 'این کلید درست نیست؛ دوباره بررسیش کن.',
      AppLanguage.en: 'This key is not correct; check it again.',
      AppLanguage.ar: 'هذا المفتاح غير صحيح؛ تحقق منه مجددًا.',
      AppLanguage.es: 'Esta clave no es correcta; revísala de nuevo.',
      AppLanguage.de: 'Dieser Schlüssel ist nicht korrekt; prüfe ihn erneut.',
      AppLanguage.fr: 'Cette clé n\'est pas correcte ; vérifie-la à nouveau.',
    },
    'unlockPassphraseExplain': {
      AppLanguage.fa: 'رمز بازیابی‌ای رو که قبلاً انتخاب کردی وارد کن تا پشتیبان رمزدار حساب گوگلت روی این گوشی برگرده.',
      AppLanguage.en: 'Enter the recovery passphrase you chose before to restore your Google account\'s encrypted backup on this phone.',
      AppLanguage.ar: 'أدخل عبارة الاسترداد التي اخترتها سابقًا لاستعادة نسخة حساب Google المشفرة على هذا الهاتف.',
      AppLanguage.es: 'Introduce la frase de recuperación que elegiste antes para restaurar la copia cifrada de tu cuenta de Google en este teléfono.',
      AppLanguage.de: 'Gib die zuvor gewählte Wiederherstellungs-Passphrase ein, um die verschlüsselte Sicherung deines Google-Kontos auf diesem Handy wiederherzustellen.',
      AppLanguage.fr: 'Saisis la phrase de récupération choisie auparavant pour restaurer la sauvegarde chiffrée de ton compte Google sur ce téléphone.',
    },
    'setPassphraseExplain': {
      AppLanguage.fa: 'یه رمز دست‌کم ۸ نویسه‌ای انتخاب کن که یادت بمونه. کلید پشتیبان با همین رمز رمزنگاری و در پوشهٔ پنهان برنامه در درایوت نگه داشته می‌شه؛ خود رمز هیچ‌جا ذخیره نمی‌شه و اگر فراموشش کنی، از این راه بازیابی ممکن نیست و کلید بازیابی راه دوم توست.',
      AppLanguage.en: 'Choose a passphrase of at least 8 characters that you will remember. The backup key is encrypted with it and kept in the app\'s hidden folder in your Drive; the passphrase itself is stored nowhere, and if you forget it recovery this way is impossible and the recovery key is your second path.',
      AppLanguage.ar: 'اختر عبارة من ٨ أحرف على الأقل تتذكرها. مفتاح النسخة يُشفَّر بها ويُحفظ في مجلد التطبيق المخفي في Drive لديك؛ العبارة نفسها لا تُحفظ في أي مكان، وإن نسيتها فالاسترداد بهذا الطريق مستحيل ومفتاح الاسترداد طريقك الثاني.',
      AppLanguage.es: 'Elige una frase de al menos 8 caracteres que recuerdes. La clave de la copia se cifra con ella y se guarda en la carpeta oculta de la app en tu Drive; la frase no se guarda en ningún sitio, y si la olvidas la recuperación por esta vía es imposible y la clave de recuperación es tu segunda vía.',
      AppLanguage.de: 'Wähle eine Passphrase mit mindestens 8 Zeichen, die du dir merkst. Der Sicherungsschlüssel wird damit verschlüsselt und im versteckten App-Ordner in deinem Drive gehalten; die Passphrase selbst wird nirgendwo gespeichert, und bei Vergessen ist Wiederherstellung auf diesem Weg unmöglich und der Wiederherstellungsschlüssel dein zweiter Weg.',
      AppLanguage.fr: 'Choisis une phrase d\'au moins 8 caractères dont tu te souviendras. La clé de sauvegarde est chiffrée avec elle et conservée dans le dossier caché de l\'app dans ton Drive ; la phrase elle-même n\'est stockée nulle part, et si tu l\'oublies la récupération par cette voie est impossible et la clé de récupération est ta seconde voie.',
    },
    'recoveryPassphrase': {
      AppLanguage.fa: 'رمز بازیابی',
      AppLanguage.en: 'Recovery passphrase',
      AppLanguage.ar: 'عبارة الاسترداد',
      AppLanguage.es: 'Frase de recuperación',
      AppLanguage.de: 'Wiederherstellungs-Passphrase',
      AppLanguage.fr: 'Phrase de récupération',
    },
    'recover': {
      AppLanguage.fa: 'بازیابی کن',
      AppLanguage.en: 'Recover',
      AppLanguage.ar: 'استرداد',
      AppLanguage.es: 'Recuperar',
      AppLanguage.de: 'Wiederherstellen',
      AppLanguage.fr: 'Récupérer',
    },
    'passphraseCorrectRestoring': {
      AppLanguage.fa: 'رمز درست بود؛ بازیابی اطلاعات از حساب گوگل شروع شد.',
      AppLanguage.en: 'Passphrase correct; restoring data from your Google account started.',
      AppLanguage.ar: 'العبارة صحيحة؛ بدأت استعادة البيانات من حساب Google.',
      AppLanguage.es: 'Frase correcta; restauración de datos desde tu cuenta de Google iniciada.',
      AppLanguage.de: 'Passphrase korrekt; Wiederherstellung aus deinem Google-Konto gestartet.',
      AppLanguage.fr: 'Phrase correcte ; restauration des données depuis ton compte Google commencée.',
    },
    'passphraseRegistered': {
      AppLanguage.fa: 'رمز بازیابی ثبت شد؛ در گوشی تازه با ورود گوگل و همین رمز اطلاعاتت برمی‌گرده.',
      AppLanguage.en: 'Recovery passphrase registered; on a new phone, Google sign-in plus this passphrase restores your data.',
      AppLanguage.ar: 'تم تسجيل عبارة الاسترداد؛ على هاتف جديد، تسجيل الدخول بـ Google مع هذه العبارة يستعيد بياناتك.',
      AppLanguage.es: 'Frase registrada; en un teléfono nuevo, iniciar sesión con Google y esta frase restaura tus datos.',
      AppLanguage.de: 'Passphrase registriert; auf neuem Handy stellt Google-Anmeldung plus diese Passphrase deine Daten wieder her.',
      AppLanguage.fr: 'Phrase enregistrée ; sur un nouveau téléphone, la connexion Google plus cette phrase restaure tes données.',
    },
    'passphraseWrongNoBackup': {
      AppLanguage.fa: 'این رمز درست نیست یا پشتیبانی پیدا نشد؛ اطلاعاتت دست‌نخورده موند.',
      AppLanguage.en: 'This passphrase is not correct or no backup was found; your data stayed untouched.',
      AppLanguage.ar: 'هذه العبارة غير صحيحة أو لم توجد نسخة؛ بياناتك بقيت دون مساس.',
      AppLanguage.es: 'Esta frase no es correcta o no se encontró copia; tus datos quedaron intactos.',
      AppLanguage.de: 'Diese Passphrase ist nicht korrekt oder keine Sicherung gefunden; deine Daten blieben unverändert.',
      AppLanguage.fr: 'Cette phrase n\'est pas correcte ou aucune sauvegarde trouvée ; tes données sont restées intactes.',
    },
    'passphraseSetFailed': {
      AppLanguage.fa: 'ثبت رمز نشد؛ رمز باید دست‌کم ۸ نویسه باشد و اینترنت لازم است.',
      AppLanguage.en: 'Could not register the passphrase; it must be at least 8 characters and internet is required.',
      AppLanguage.ar: 'تعذر تسجيل العبارة؛ يجب أن تكون ٨ أحرف على الأقل ويلزم الإنترنت.',
      AppLanguage.es: 'No se pudo registrar la frase; debe tener al menos 8 caracteres y se requiere internet.',
      AppLanguage.de: 'Passphrase konnte nicht registriert werden; mindestens 8 Zeichen und Internet sind nötig.',
      AppLanguage.fr: 'Enregistrement de la phrase impossible ; au moins 8 caractères et internet sont requis.',
    },
    'googleUnavailable': {
      AppLanguage.fa: 'الان به گوگل نمی‌رسم. ممکنه شبکه‌ت یا دسترسی گوگل از ایران موقتاً قطع باشه. اطلاعاتت روی گوشی سالمه.',
      AppLanguage.en: 'I cannot reach Google right now. Your network or Google access from Iran may be temporarily cut. Your data on the phone is safe.',
      AppLanguage.ar: 'لا أصل إلى Google الآن. قد تكون شبكتك أو وصول Google من إيران مقطوعًا مؤقتًا. بياناتك على الهاتف آمنة.',
      AppLanguage.es: 'No puedo llegar a Google ahora. Tu red o el acceso a Google desde Irán puede estar cortado temporalmente. Tus datos en el teléfono están seguros.',
      AppLanguage.de: 'Ich erreiche Google gerade nicht. Dein Netz oder Google-Zugang aus dem Iran kann vorübergehend getrennt sein. Deine Daten auf dem Handy sind sicher.',
      AppLanguage.fr: 'Je ne peux pas joindre Google maintenant. Ton réseau ou l\'accès Google depuis l\'Iran peut être temporairement coupé. Tes données sur le téléphone sont en sécurité.',
    },
    'googleNotConfiguredYet': {
      AppLanguage.fa: 'ورود با گوگل هنوز برای این نسخه تنظیم نشده.',
      AppLanguage.en: 'Google sign-in is not configured for this version yet.',
      AppLanguage.ar: 'تسجيل الدخول بـ Google غير مُعد لهذا الإصدار بعد.',
      AppLanguage.es: 'El inicio con Google aún no está configurado para esta versión.',
      AppLanguage.de: 'Google-Anmeldung ist für diese Version noch nicht eingerichtet.',
      AppLanguage.fr: 'La connexion Google n\'est pas encore configurée pour cette version.',
    },
    'googleWebUnsupported': {
      AppLanguage.fa: 'ورود با گوگل در نسخهٔ وب پیش‌نمایش فعال نیست؛ روی گوشی اندرویدی کار می‌کند.',
      AppLanguage.en: 'Google sign-in is not active in the web preview; it works on an Android phone.',
      AppLanguage.ar: 'تسجيل الدخول بـ Google غير فعال في معاينة الويب؛ يعمل على هاتف Android.',
      AppLanguage.es: 'El inicio con Google no está activo en la vista previa web; funciona en un teléfono Android.',
      AppLanguage.de: 'Google-Anmeldung ist in der Web-Vorschau nicht aktiv; sie funktioniert auf einem Android-Handy.',
      AppLanguage.fr: 'La connexion Google n\'est pas active dans l\'aperçu web ; elle fonctionne sur un téléphone Android.',
    },
    'googleCancelled': {
      AppLanguage.fa: 'ورود با گوگل لغو شد.',
      AppLanguage.en: 'Google sign-in was cancelled.',
      AppLanguage.ar: 'تم إلغاء تسجيل الدخول بـ Google.',
      AppLanguage.es: 'Inicio con Google cancelado.',
      AppLanguage.de: 'Google-Anmeldung wurde abgebrochen.',
      AppLanguage.fr: 'Connexion Google annulée.',
    },
    'googleConfigIncomplete': {
      AppLanguage.fa: 'تنظیم ورود با گوگل کامل نیست.',
      AppLanguage.en: 'Google sign-in configuration is incomplete.',
      AppLanguage.ar: 'إعداد تسجيل الدخول بـ Google غير مكتمل.',
      AppLanguage.es: 'La configuración de inicio con Google está incompleta.',
      AppLanguage.de: 'Google-Anmeldung ist nicht vollständig eingerichtet.',
      AppLanguage.fr: 'La configuration de connexion Google est incomplète.',
    },
    'googleDeviceUnsupported': {
      AppLanguage.fa: 'ورود با گوگل روی این دستگاه در دسترس نیست.',
      AppLanguage.en: 'Google sign-in is not available on this device.',
      AppLanguage.ar: 'تسجيل الدخول بـ Google غير متاح على هذا الجهاز.',
      AppLanguage.es: 'El inicio con Google no está disponible en este dispositivo.',
      AppLanguage.de: 'Google-Anmeldung ist auf diesem Gerät nicht verfügbar.',
      AppLanguage.fr: 'La connexion Google n\'est pas disponible sur cet appareil.',
    },
    'googleSignInFirst': {
      AppLanguage.fa: 'اول با حساب گوگل وارد شو.',
      AppLanguage.en: 'Sign in with your Google account first.',
      AppLanguage.ar: 'سجّل الدخول بحساب Google أولًا.',
      AppLanguage.es: 'Inicia sesión primero con tu cuenta de Google.',
      AppLanguage.de: 'Melde dich zuerst mit deinem Google-Konto an.',
      AppLanguage.fr: 'Connecte-toi d\'abord avec ton compte Google.',
    },
    'googleBackupPermissionMissing': {
      AppLanguage.fa: 'اجازهٔ دسترسی به فضای پشتیبان گوگل داده نشده.',
      AppLanguage.en: 'Access to the Google backup space was not granted.',
      AppLanguage.ar: 'لم يُمنح الوصول إلى مساحة نسخ Google الاحتياطية.',
      AppLanguage.es: 'No se concedió acceso al espacio de copia de Google.',
      AppLanguage.de: 'Zugriff auf den Google-Sicherungsbereich wurde nicht erteilt.',
      AppLanguage.fr: 'L\'accès à l\'espace de sauvegarde Google n\'a pas été accordé.',
    },
    'googleQuotaFull': {
      AppLanguage.fa: 'فضای حساب گوگل پر شده است.',
      AppLanguage.en: 'Your Google account storage is full.',
      AppLanguage.ar: 'مساحة حساب Google ممتلئة.',
      AppLanguage.es: 'El almacenamiento de tu cuenta de Google está lleno.',
      AppLanguage.de: 'Der Speicher deines Google-Kontos ist voll.',
      AppLanguage.fr: 'Le stockage de ton compte Google est plein.',
    },
    'googleBackupPermissionDenied': {
      AppLanguage.fa: 'گوگل اجازهٔ دسترسی به فضای پشتیبان را نداد.',
      AppLanguage.en: 'Google did not grant access to the backup space.',
      AppLanguage.ar: 'لم يمنح Google الوصول إلى مساحة النسخة الاحتياطية.',
      AppLanguage.es: 'Google no concedió acceso al espacio de copia.',
      AppLanguage.de: 'Google hat keinen Zugriff auf den Sicherungsbereich erteilt.',
      AppLanguage.fr: 'Google n\'a pas accordé l\'accès à l\'espace de sauvegarde.',
    },
    'accountSwitchMessage': {
      AppLanguage.fa: 'اطلاعات این گوشی مال یه حساب گوگل دیگه است و الان با حساب دیگه‌ای وارد شدی. در تنظیمات حساب انتخاب کن چه اتفاقی بیفته؛ تا انتخاب نکنی هیچ اطلاعاتی جابه‌جا یا بازنویسی نمی‌شه.',
      AppLanguage.en: 'This phone\'s data belongs to another Google account and you are now signed in with a different account. Choose in account settings what happens; until you choose, nothing moves or is overwritten.',
      AppLanguage.ar: 'بيانات هذا الهاتف تخص حساب Google آخر وأنت الآن مسجل بحساب مختلف. اختر في إعدادات الحساب ما يحدث؛ حتى تختار، لا شيء يتحرك أو يُكتب فوقه.',
      AppLanguage.es: 'Los datos de este teléfono pertenecen a otra cuenta de Google y ahora iniciaste sesión con otra cuenta. Elige en los ajustes de cuenta qué pasa; hasta que elijas, nada se mueve ni se sobrescribe.',
      AppLanguage.de: 'Die Daten dieses Handys gehören zu einem anderen Google-Konto und du bist jetzt mit einem anderen Konto angemeldet. Wähle in den Kontoeinstellungen, was geschieht; bis du wählst, bewegt oder überschreibt sich nichts.',
      AppLanguage.fr: 'Les données de ce téléphone appartiennent à un autre compte Google et tu es maintenant connecté avec un autre compte. Choisis dans les réglages du compte ce qui se passe ; tant que tu ne choisis pas, rien ne bouge ni ne s\'écrase.',
    },
    'recoveryKeyMissingMessage': {
      AppLanguage.fa: 'یه پشتیبان رمزدار از این حساب در گوگل هست، ولی کلید بازیابیش روی این گوشی نیست. کلید بازیابی گوشی قبلیت رو در تنظیمات حساب وارد کن تا اطلاعاتت برگرده؛ تا اون موقع پشتیبانت دست‌نخورده می‌مونه.',
      AppLanguage.en: 'An encrypted backup of this account is in Google, but its recovery key is not on this phone. Enter your previous phone\'s recovery key in account settings to restore your data; until then your backup stays untouched.',
      AppLanguage.ar: 'توجد نسخة مشفرة من هذا الحساب في Google، لكن مفتاح استردادها ليس على هذا الهاتف. أدخل مفتاح استرداد هاتفك السابق في إعدادات الحساب لاستعادة بياناتك؛ حتى ذلك الحين تبقى نسختك دون مساس.',
      AppLanguage.es: 'Hay una copia cifrada de esta cuenta en Google, pero su clave de recuperación no está en este teléfono. Introduce la clave de tu teléfono anterior en los ajustes de cuenta para restaurar tus datos; hasta entonces tu copia queda intacta.',
      AppLanguage.de: 'Eine verschlüsselte Sicherung dieses Kontos liegt in Google, aber ihr Wiederherstellungsschlüssel ist nicht auf diesem Handy. Gib den Schlüssel deines vorherigen Handys in den Kontoeinstellungen ein, um deine Daten wiederherzustellen; bis dahin bleibt deine Sicherung unverändert.',
      AppLanguage.fr: 'Une sauvegarde chiffrée de ce compte est dans Google, mais sa clé de récupération n\'est pas sur ce téléphone. Saisis la clé de ton ancien téléphone dans les réglages du compte pour restaurer tes données ; jusque-là ta sauvegarde reste intacte.',
    },
    'syncConflictMessage': {
      AppLanguage.fa: 'نسخهٔ تازه‌تری از اطلاعاتت از یه دستگاه دیگه در گوگل هست و این گوشی هم اطلاعات داره. در تنظیمات حساب انتخاب کن کدوم نسخه بمونه؛ تا انتخاب نکنی هیچ‌کدوم بازنویسی نمی‌شن.',
      AppLanguage.en: 'A newer version of your data from another device is in Google and this phone has data too. Choose in account settings which version stays; until you choose, neither is overwritten.',
      AppLanguage.ar: 'توجد نسخة أحدث من بياناتك من جهاز آخر في Google وهذا الهاتف لديه بيانات أيضًا. اختر في إعدادات الحساب أي نسخة تبقى؛ حتى تختار، لا تُكتب أي منهما فوق الأخرى.',
      AppLanguage.es: 'Hay una versión más nueva de tus datos de otro dispositivo en Google y este teléfono también tiene datos. Elige en los ajustes de cuenta qué versión queda; hasta que elijas, ninguna se sobrescribe.',
      AppLanguage.de: 'Eine neuere Version deiner Daten von einem anderen Gerät liegt in Google und dieses Handy hat auch Daten. Wähle in den Kontoeinstellungen, welche Version bleibt; bis du wählst, wird keine überschrieben.',
      AppLanguage.fr: 'Une version plus récente de tes données d\'un autre appareil est dans Google et ce téléphone a aussi des données. Choisis dans les réglages du compte quelle version reste ; tant que tu ne choisis pas, aucune ne s\'écrase.',
    },
    'alarmSoundChime': {
      AppLanguage.fa: 'زنگ آرام',
      AppLanguage.en: 'Calm chime',
      AppLanguage.ar: 'رنين هادئ',
      AppLanguage.es: 'Timbre tranquilo',
      AppLanguage.de: 'Ruhiges Läuten',
      AppLanguage.fr: 'Carillon calme',
    },
    'alarmSoundRinging': {
      AppLanguage.fa: 'آلارم زنگ‌دار',
      AppLanguage.en: 'Ringing alarm',
      AppLanguage.ar: 'منبه رنان',
      AppLanguage.es: 'Alarma sonora',
      AppLanguage.de: 'Klingelnder Alarm',
      AppLanguage.fr: 'Alarme sonore',
    },
    'alarmSoundSubtitle': {
      AppLanguage.fa: 'هر دو روی گوشی ساکت هم زنگ می‌زنن.',
      AppLanguage.en: 'Both ring even when the phone is silent.',
      AppLanguage.ar: 'كلاهما يرن حتى عندما يكون الهاتف صامتًا.',
      AppLanguage.es: 'Ambos suenan incluso con el teléfono en silencio.',
      AppLanguage.de: 'Beide klingeln auch bei stummem Handy.',
      AppLanguage.fr: 'Les deux sonnent même quand le téléphone est silencieux.',
    },
    'alarmSoundTitle': {
      AppLanguage.fa: 'صدای زنگ پومودورو',
      AppLanguage.en: 'Focus bell sound',
      AppLanguage.ar: 'صوت جرس البومودورو',
      AppLanguage.es: 'Sonido de campana de enfoque',
      AppLanguage.de: 'Fokus-Glockenton',
      AppLanguage.fr: 'Son de cloche Pomodoro',
    },
    'coachBufferLabel': {
      AppLanguage.fa: 'حاشیه اطمینان روزانه',
      AppLanguage.en: 'Daily safety buffer',
      AppLanguage.ar: 'هامش الأمان اليومي',
      AppLanguage.es: 'Margen de seguridad diario',
      AppLanguage.de: 'Täglicher Sicherheitspuffer',
      AppLanguage.fr: 'Marge de sécurité quotidienne',
    },
    'coachCommuteLabel': {
      AppLanguage.fa: 'زمان رفت‌وآمد در روز',
      AppLanguage.en: 'Daily commute time',
      AppLanguage.ar: 'وقت التنقل اليومي',
      AppLanguage.es: 'Tiempo de desplazamiento diario',
      AppLanguage.de: 'Tägliche Pendelzeit',
      AppLanguage.fr: 'Temps de trajet quotidien',
    },
    'coachHabitRiskDaysLabel': {
      AppLanguage.fa: 'روزهای سکوت عادت تا هشدار',
      AppLanguage.en: 'Habit silent days before warning',
      AppLanguage.ar: 'أيام صمت العادة قبل التحذير',
      AppLanguage.es: 'Días de silencio del hábito antes del aviso',
      AppLanguage.de: 'Stille Gewohnheitstage bis zur Warnung',
      AppLanguage.fr: 'Jours de silence de l\'habitude avant alerte',
    },
    'coachMealsLabel': {
      AppLanguage.fa: 'زمان غذا در روز',
      AppLanguage.en: 'Daily meal time',
      AppLanguage.ar: 'وقت الطعام اليومي',
      AppLanguage.es: 'Tiempo de comidas diario',
      AppLanguage.de: 'Tägliche Essenszeit',
      AppLanguage.fr: 'Temps de repas quotidien',
    },
    'coachOverdueDaysLabel': {
      AppLanguage.fa: 'روزهای پیاپی عقب‌افتادگی',
      AppLanguage.en: 'Consecutive overdue days',
      AppLanguage.ar: 'أيام التأخر المتتالية',
      AppLanguage.es: 'Días seguidos de atraso',
      AppLanguage.de: 'Aufeinanderfolgende Verzugstage',
      AppLanguage.fr: 'Jours de retard consécutifs',
    },
    'coachThresholdsSubtitle': {
      AppLanguage.fa: 'پیشنهادهای مربی با این‌ها تنظیم می‌شن.',
      AppLanguage.en: 'Coach suggestions are tuned with these.',
      AppLanguage.ar: 'اقتراحات المدرب تُضبط بهذه.',
      AppLanguage.es: 'Las sugerencias del coach se ajustan con esto.',
      AppLanguage.de: 'Coach-Vorschläge werden damit eingestellt.',
      AppLanguage.fr: 'Les suggestions du coach se règlent avec ceci.',
    },
    'coachThresholdsTitle': {
      AppLanguage.fa: 'آستانه‌های مربی',
      AppLanguage.en: 'Coach thresholds',
      AppLanguage.ar: 'عتبات المدرب',
      AppLanguage.es: 'Umbrales del coach',
      AppLanguage.de: 'Coach-Schwellen',
      AppLanguage.fr: 'Seuils du coach',
    },
    'dataStateValue': {
      AppLanguage.fa: 'محلی، روی همین گوشی',
      AppLanguage.en: 'Local, on this phone',
      AppLanguage.ar: 'محلي، على هذا الهاتف',
      AppLanguage.es: 'Local, en este teléfono',
      AppLanguage.de: 'Lokal, auf diesem Handy',
      AppLanguage.fr: 'Local, sur ce téléphone',
    },
    'daysUnit': {
      AppLanguage.fa: 'روز',
      AppLanguage.en: 'days',
      AppLanguage.ar: 'أيام',
      AppLanguage.es: 'días',
      AppLanguage.de: 'Tage',
      AppLanguage.fr: 'jours',
    },
    'delete': {
      AppLanguage.fa: 'حذف',
      AppLanguage.en: 'Delete',
      AppLanguage.ar: 'حذف',
      AppLanguage.es: 'Eliminar',
      AppLanguage.de: 'Löschen',
      AppLanguage.fr: 'Supprimer',
    },
    'deleteConfirmBody': {
      AppLanguage.fa: 'این کار برگشت‌پذیر نیست. نمایه و تنظیماتت از روی این دستگاه حذف می‌شن.',
      AppLanguage.en: 'This cannot be undone. Your profile and settings will be deleted from this device.',
      AppLanguage.ar: 'لا يمكن التراجع عن هذا. سيُحذف ملفك وإعداداتك من هذا الجهاز.',
      AppLanguage.es: 'Esto no se puede deshacer. Tu perfil y ajustes se eliminarán de este dispositivo.',
      AppLanguage.de: 'Das kann nicht rückgängig gemacht werden. Profil und Einstellungen werden von diesem Gerät gelöscht.',
      AppLanguage.fr: 'Ceci est irréversible. Ton profil et tes réglages seront supprimés de cet appareil.',
    },
    'deleteConfirmTitle': {
      AppLanguage.fa: 'داده‌های محلی پاک شوند؟',
      AppLanguage.en: 'Delete local data?',
      AppLanguage.ar: 'حذف البيانات المحلية؟',
      AppLanguage.es: '¿Eliminar datos locales?',
      AppLanguage.de: 'Lokale Daten löschen?',
      AppLanguage.fr: 'Supprimer les données locales ?',
    },
    'deleteLocalData': {
      AppLanguage.fa: 'حذف داده‌های محلی',
      AppLanguage.en: 'Delete local data',
      AppLanguage.ar: 'حذف البيانات المحلية',
      AppLanguage.es: 'Eliminar datos locales',
      AppLanguage.de: 'Lokale Daten löschen',
      AppLanguage.fr: 'Supprimer les données locales',
    },
    'deleteLocalDataSubtitle': {
      AppLanguage.fa: 'همه‌چیز از این گوشی پاک می‌شه.',
      AppLanguage.en: 'Everything will be erased from this phone.',
      AppLanguage.ar: 'سيُمسح كل شيء من هذا الهاتف.',
      AppLanguage.es: 'Todo se borrará de este teléfono.',
      AppLanguage.de: 'Alles wird von diesem Handy gelöscht.',
      AppLanguage.fr: 'Tout sera effacé de ce téléphone.',
    },
    'deletedMessage': {
      AppLanguage.fa: 'داده‌های محلی پاک شدند.',
      AppLanguage.en: 'Local data deleted.',
      AppLanguage.ar: 'تم حذف البيانات المحلية.',
      AppLanguage.es: 'Datos locales eliminados.',
      AppLanguage.de: 'Lokale Daten gelöscht.',
      AppLanguage.fr: 'Données locales supprimées.',
    },
    'minutesUnit': {
      AppLanguage.fa: 'دقیقه',
      AppLanguage.en: 'minutes',
      AppLanguage.ar: 'دقائق',
      AppLanguage.es: 'minutos',
      AppLanguage.de: 'Minuten',
      AppLanguage.fr: 'minutes',
    },
    'navQuit': {
      AppLanguage.fa: 'ترک عادت',
      AppLanguage.en: 'Quit habit',
      AppLanguage.ar: 'ترك العادة',
      AppLanguage.es: 'Dejar hábito',
      AppLanguage.de: 'Gewohnheit aufgeben',
      AppLanguage.fr: 'Abandonner l\'habitude',
    },
    'notifications': {
      AppLanguage.fa: 'اعلان‌ها',
      AppLanguage.en: 'Notifications',
      AppLanguage.ar: 'الإشعارات',
      AppLanguage.es: 'Notificaciones',
      AppLanguage.de: 'Benachrichtigungen',
      AppLanguage.fr: 'Notifications',
    },
    'notificationsSubtitle': {
      AppLanguage.fa: 'روزی حداکثر ۲ تا؛ هیچ‌وقت توی ساعت خوابت.',
      AppLanguage.en: 'At most 2 a day; never during your sleep hours.',
      AppLanguage.ar: '٢ كحد أقصى يوميًا؛ أبدًا في ساعات نومك.',
      AppLanguage.es: 'Máximo 2 al día; nunca en tus horas de sueño.',
      AppLanguage.de: 'Höchstens 2 pro Tag; nie in deiner Schlafzeit.',
      AppLanguage.fr: '2 au maximum par jour ; jamais pendant tes heures de sommeil.',
    },
    'notificationsSubtitleWeb': {
      AppLanguage.fa: 'روی وب اعلان واقعی ارسال نمی‌شه؛ یادآوری فقط ذخیره می‌شه.',
      AppLanguage.en: 'On web no real notification is sent; the reminder is only saved.',
      AppLanguage.ar: 'على الويب لا يُرسل إشعار حقيقي؛ يُحفظ التذكير فقط.',
      AppLanguage.es: 'En web no se envía notificación real; el recordatorio solo se guarda.',
      AppLanguage.de: 'Im Web wird keine echte Benachrichtigung gesendet; die Erinnerung wird nur gespeichert.',
      AppLanguage.fr: 'Sur le web aucune vraie notification n\'est envoyée ; le rappel est seulement enregistré.',
    },
    'percentUnit': {
      AppLanguage.fa: '٪',
      AppLanguage.en: '%',
      AppLanguage.ar: '٪',
      AppLanguage.es: '%',
      AppLanguage.de: '%',
      AppLanguage.fr: '%',
    },
    'quitDeleteAllConfirmBody': {
      AppLanguage.fa: 'این کار برگشت‌پذیر نیست. همه داده ماژول ترک عادت (شامل PIN) حذف می‌شود.',
      AppLanguage.en: 'This cannot be undone. All quit-module data (including PIN) will be deleted.',
      AppLanguage.ar: 'لا يمكن التراجع عن هذا. ستُحذف كل بيانات وحدة الترك (بما فيها PIN).',
      AppLanguage.es: 'Esto no se puede deshacer. Se eliminarán todos los datos del módulo de dejar (incluido PIN).',
      AppLanguage.de: 'Das kann nicht rückgängig gemacht werden. Alle Daten des Aufgeben-Moduls (einschließlich PIN) werden gelöscht.',
      AppLanguage.fr: 'Ceci est irréversible. Toutes les données du module d\'abandon (PIN inclus) seront supprimées.',
    },
    'quitDeleteAllConfirmTitle': {
      AppLanguage.fa: 'همه داده ترک پاک شود؟',
      AppLanguage.en: 'Delete all quit data?',
      AppLanguage.ar: 'حذف كل بيانات الترك؟',
      AppLanguage.es: '¿Eliminar todos los datos de dejar?',
      AppLanguage.de: 'Alle Aufgeben-Daten löschen?',
      AppLanguage.fr: 'Supprimer toutes les données d\'abandon ?',
    },
    'quitDeleteAllDone': {
      AppLanguage.fa: 'همه داده ترک پاک شد.',
      AppLanguage.en: 'All quit data deleted.',
      AppLanguage.ar: 'تم حذف كل بيانات الترك.',
      AppLanguage.es: 'Todos los datos de dejar eliminados.',
      AppLanguage.de: 'Alle Aufgeben-Daten gelöscht.',
      AppLanguage.fr: 'Toutes les données d\'abandon supprimées.',
    },
    'quitDeleteAllSubtitle': {
      AppLanguage.fa: 'برای همیشه؛ بقیهٔ اپ دست نمی‌خوره.',
      AppLanguage.en: 'Forever; the rest of the app is untouched.',
      AppLanguage.ar: 'للأبد؛ بقية التطبيق لا تُمس.',
      AppLanguage.es: 'Para siempre; el resto de la app no se toca.',
      AppLanguage.de: 'Für immer; der Rest der App bleibt unberührt.',
      AppLanguage.fr: 'Pour toujours ; le reste de l\'app n\'est pas touché.',
    },
    'quitDeleteAllTitle': {
      AppLanguage.fa: 'حذف همه داده ترک',
      AppLanguage.en: 'Delete all quit data',
      AppLanguage.ar: 'حذف كل بيانات الترك',
      AppLanguage.es: 'Eliminar todos los datos de dejar',
      AppLanguage.de: 'Alle Aufgeben-Daten löschen',
      AppLanguage.fr: 'Supprimer toutes les données d\'abandon',
    },
    'quitDiscreetSubtitle': {
      AppLanguage.fa: 'اسم ترک‌ها پنهان می‌مونه.',
      AppLanguage.en: 'Quit names stay hidden.',
      AppLanguage.ar: 'أسماء الترك تبقى مخفية.',
      AppLanguage.es: 'Los nombres de dejar quedan ocultos.',
      AppLanguage.de: 'Namen des Aufgebens bleiben verborgen.',
      AppLanguage.fr: 'Les noms d\'abandon restent cachés.',
    },
    'quitDiscreetTitle': {
      AppLanguage.fa: 'حالت محتاطانه',
      AppLanguage.en: 'Discreet mode',
      AppLanguage.ar: 'الوضع المتحفظ',
      AppLanguage.es: 'Modo discreto',
      AppLanguage.de: 'Diskreter Modus',
      AppLanguage.fr: 'Mode discret',
    },
    'quitPinChange': {
      AppLanguage.fa: 'تغییر PIN',
      AppLanguage.en: 'Change PIN',
      AppLanguage.ar: 'تغيير PIN',
      AppLanguage.es: 'Cambiar PIN',
      AppLanguage.de: 'PIN ändern',
      AppLanguage.fr: 'Changer le PIN',
    },
    'quitPinRemove': {
      AppLanguage.fa: 'حذف PIN',
      AppLanguage.en: 'Remove PIN',
      AppLanguage.ar: 'إزالة PIN',
      AppLanguage.es: 'Quitar PIN',
      AppLanguage.de: 'PIN entfernen',
      AppLanguage.fr: 'Retirer le PIN',
    },
    'quitPinSet': {
      AppLanguage.fa: 'تنظیم PIN',
      AppLanguage.en: 'Set PIN',
      AppLanguage.ar: 'تعيين PIN',
      AppLanguage.es: 'Configurar PIN',
      AppLanguage.de: 'PIN setzen',
      AppLanguage.fr: 'Définir le PIN',
    },
    'quitPinSubtitle': {
      AppLanguage.fa: 'قفل فقط ماژول ترک عادت را می‌بندد، نه کل اپ را. PIN فقط به‌صورت هش ذخیره می‌شود؛ بعد از ۵ تلاش اشتباه، ۵ دقیقه قفل می‌ماند.',
      AppLanguage.en: 'The lock closes only the quit module, not the whole app. The PIN is stored only as a hash; after 5 wrong tries it stays locked for 5 minutes.',
      AppLanguage.ar: 'القفل يغلق وحدة الترك فقط، لا التطبيق كله. PIN يُحفظ كتجزئة فقط؛ بعد ٥ محاولات خاطئة يبقى مقفلًا ٥ دقائق.',
      AppLanguage.es: 'El bloqueo cierra solo el módulo de dejar, no toda la app. El PIN se guarda solo como hash; tras 5 intentos fallidos queda bloqueado 5 minutos.',
      AppLanguage.de: 'Die Sperre schließt nur das Aufgeben-Modul, nicht die ganze App. Die PIN wird nur als Hash gespeichert; nach 5 Fehlversuchen bleibt sie 5 Minuten gesperrt.',
      AppLanguage.fr: 'Le verrou ferme seulement le module d\'abandon, pas toute l\'app. Le PIN n\'est stocké qu\'en hachage ; après 5 essais erronés il reste verrouillé 5 minutes.',
    },
    'quitPinTitle': {
      AppLanguage.fa: 'قفل PIN ماژول ترک عادت',
      AppLanguage.en: 'Quit module PIN lock',
      AppLanguage.ar: 'قفل PIN وحدة الترك',
      AppLanguage.es: 'Bloqueo PIN del módulo de dejar',
      AppLanguage.de: 'PIN-Sperre des Aufgeben-Moduls',
      AppLanguage.fr: 'Verrou PIN du module d\'abandon',
    },
    'reduceMotionSubtitle': {
      AppLanguage.fa: 'انیمیشن‌ها کمتر می‌شن.',
      AppLanguage.en: 'Animations are reduced.',
      AppLanguage.ar: 'الرسوم المتحركة تقل.',
      AppLanguage.es: 'Las animaciones se reducen.',
      AppLanguage.de: 'Animationen werden reduziert.',
      AppLanguage.fr: 'Les animations sont réduites.',
    },
    'reduceMotionTitle': {
      AppLanguage.fa: 'کاهش حرکت',
      AppLanguage.en: 'Reduce motion',
      AppLanguage.ar: 'تقليل الحركة',
      AppLanguage.es: 'Reducir movimiento',
      AppLanguage.de: 'Bewegung reduzieren',
      AppLanguage.fr: 'Réduire les mouvements',
    },
    'reduceTransparencySubtitle': {
      AppLanguage.fa: 'سطح‌ها مات‌تر و خواناتر می‌شن.',
      AppLanguage.en: 'Surfaces become more opaque and readable.',
      AppLanguage.ar: 'الأسطح تصبح أكثر عتمة وقراءة.',
      AppLanguage.es: 'Las superficies se vuelven más opacas y legibles.',
      AppLanguage.de: 'Oberflächen werden matter und lesbarer.',
      AppLanguage.fr: 'Les surfaces deviennent plus opaques et lisibles.',
    },
    'reduceTransparencyTitle': {
      AppLanguage.fa: 'کاهش شفافیت شیشه',
      AppLanguage.en: 'Reduce glass transparency',
      AppLanguage.ar: 'تقليل شفافية الزجاج',
      AppLanguage.es: 'Reducir transparencia del cristal',
      AppLanguage.de: 'Glastransparenz reduzieren',
      AppLanguage.fr: 'Réduire la transparence du verre',
    },
    'remindersInexactBody': {
      AppLanguage.fa: 'اجازهٔ زنگ دقیق داده نشده؛ یادآوری‌هات ممکنه یه کم دیرتر برسن. برای سرِ وقت رسیدن، «زنگ دقیق» رو توی تنظیمات گوشی‌ات روشن کن.',
      AppLanguage.en: 'Exact-alarm permission is not granted; your reminders may arrive a little late. For on-time arrival, turn on exact alarms in your phone settings.',
      AppLanguage.ar: 'لم يُمنح إذن المنبه الدقيق؛ قد تصل تذكيراتك متأخرة قليلًا. للوصول في الوقت، فعّل المنبهات الدقيقة في إعدادات هاتفك.',
      AppLanguage.es: 'No se concedió permiso de alarma exacta; tus recordatorios pueden llegar un poco tarde. Para que lleguen a tiempo, activa las alarmas exactas en los ajustes de tu teléfono.',
      AppLanguage.de: 'Erlaubnis für exakte Alarme nicht erteilt; deine Erinnerungen können etwas spät kommen. Für pünktliche Ankunft schalte exakte Alarme in den Handy-Einstellungen ein.',
      AppLanguage.fr: 'L\'autorisation d\'alarme exacte n\'est pas accordée ; tes rappels peuvent arriver un peu en retard. Pour une arrivée à l\'heure, active les alarmes exactes dans les réglages de ton téléphone.',
    },
    'remindersOffBody': {
      AppLanguage.fa: 'اجازهٔ اعلان داده نشده، برای همین باغت نمی‌تونه صدات کنه. هر وقت خواستی از «قابلیت اطمینان یادآورها» فعالش کن؛ روزی حداکثر ۲ تا و هیچ‌وقت توی ساعت خوابت.',
      AppLanguage.en: 'Notification permission is not granted, so your garden cannot call you. Enable it anytime from reminder reliability; at most 2 a day and never during your sleep hours.',
      AppLanguage.ar: 'لم يُمنح إذن الإشعارات، لذلك حديقتك لا تستطيع مناداتك. فعّله متى شئت من موثوقية التذكيرات؛ ٢ كحد أقصى يوميًا وأبدًا في ساعات نومك.',
      AppLanguage.es: 'No se concedió permiso de notificaciones, así que tu jardín no puede llamarte. Actívalo cuando quieras desde fiabilidad de recordatorios; máximo 2 al día y nunca en tus horas de sueño.',
      AppLanguage.de: 'Benachrichtigungserlaubnis nicht erteilt, daher kann dein Garten dich nicht rufen. Aktiviere sie jederzeit über Erinnerungs-Zuverlässigkeit; höchstens 2 pro Tag und nie in deiner Schlafzeit.',
      AppLanguage.fr: 'L\'autorisation de notifications n\'est pas accordée, ton jardin ne peut donc pas t\'appeler. Active-la quand tu veux depuis la fiabilité des rappels ; 2 au maximum par jour et jamais pendant tes heures de sommeil.',
    },
    'remindersOffTitle': {
      AppLanguage.fa: 'باغت فعلاً ساکته',
      AppLanguage.en: 'Your garden is quiet for now',
      AppLanguage.ar: 'حديقتك هادئة حاليًا',
      AppLanguage.es: 'Tu jardín está en silencio por ahora',
      AppLanguage.de: 'Dein Garten ist gerade still',
      AppLanguage.fr: 'Ton jardin est silencieux pour l\'instant',
    },
    'themeModeChoose': {
      AppLanguage.fa: 'حالت نمایش',
      AppLanguage.en: 'Display mode',
      AppLanguage.ar: 'وضع العرض',
      AppLanguage.es: 'Modo de visualización',
      AppLanguage.de: 'Anzeigemodus',
      AppLanguage.fr: 'Mode d\'affichage',
    },
    'version': {
      AppLanguage.fa: 'نسخه',
      AppLanguage.en: 'Version',
      AppLanguage.ar: 'الإصدار',
      AppLanguage.es: 'Versión',
      AppLanguage.de: 'Version',
      AppLanguage.fr: 'Version',
    },
    'versionTagline': {
      AppLanguage.fa: 'ترک عادت + عادت خوب جایگزین',
      AppLanguage.en: 'Quit habit + replacement good habit',
      AppLanguage.ar: 'ترك العادة + عادة جيدة بديلة',
      AppLanguage.es: 'Dejar hábito + buen hábito sustituto',
      AppLanguage.de: 'Gewohnheit aufgeben + gute Ersatzgewohnheit',
      AppLanguage.fr: 'Abandonner l\'habitude + bonne habitude de remplacement',
    },
    'coachAccept': {
      AppLanguage.fa: 'پذیرفتن',
      AppLanguage.en: 'Accept',
      AppLanguage.ar: 'قبول',
      AppLanguage.es: 'Aceptar',
      AppLanguage.de: 'Annehmen',
      AppLanguage.fr: 'Accepter',
    },
    'coachDismiss': {
      AppLanguage.fa: 'رد کردن',
      AppLanguage.en: 'Dismiss',
      AppLanguage.ar: 'رفض',
      AppLanguage.es: 'Descartar',
      AppLanguage.de: 'Ablehnen',
      AppLanguage.fr: 'Rejeter',
    },
    'coachEvidenceLabel': {
      AppLanguage.fa: 'بر اساس داده: ',
      AppLanguage.en: 'Based on data: ',
      AppLanguage.ar: 'بناءً على البيانات: ',
      AppLanguage.es: 'Según los datos: ',
      AppLanguage.de: 'Basierend auf Daten: ',
      AppLanguage.fr: 'Selon les données : ',
    },
    'focusMinutesShort': {
      AppLanguage.fa: 'دقیقه',
      AppLanguage.en: 'minutes',
      AppLanguage.ar: 'دقائق',
      AppLanguage.es: 'minutos',
      AppLanguage.de: 'Minuten',
      AppLanguage.fr: 'minutes',
    },
    'focusSessionsUnit': {
      AppLanguage.fa: 'جلسه',
      AppLanguage.en: 'sessions',
      AppLanguage.ar: 'جلسات',
      AppLanguage.es: 'sesiones',
      AppLanguage.de: 'Sitzungen',
      AppLanguage.fr: 'séances',
    },
    'focusStartBreak': {
      AppLanguage.fa: 'شروع استراحت',
      AppLanguage.en: 'Start break',
      AppLanguage.ar: 'بدء الاستراحة',
      AppLanguage.es: 'Iniciar descanso',
      AppLanguage.de: 'Pause starten',
      AppLanguage.fr: 'Commencer la pause',
    },
    'hubLoading': {
      AppLanguage.fa: 'در حال خواندن…',
      AppLanguage.en: 'Loading…',
      AppLanguage.ar: 'جارٍ التحميل…',
      AppLanguage.es: 'Cargando…',
      AppLanguage.de: 'Lädt…',
      AppLanguage.fr: 'Chargement…',
    },
    'loadError': {
      AppLanguage.fa: 'خطا در خواندن داده‌های محلی.',
      AppLanguage.en: 'Error reading local data.',
      AppLanguage.ar: 'خطأ في قراءة البيانات المحلية.',
      AppLanguage.es: 'Error al leer datos locales.',
      AppLanguage.de: 'Fehler beim Lesen lokaler Daten.',
      AppLanguage.fr: 'Erreur de lecture des données locales.',
    },
    'ofLabel': {
      AppLanguage.fa: 'از',
      AppLanguage.en: 'of',
      AppLanguage.ar: 'من',
      AppLanguage.es: 'de',
      AppLanguage.de: 'von',
      AppLanguage.fr: 'sur',
    },
    'overdueLabel': {
      AppLanguage.fa: 'عقب‌افتاده',
      AppLanguage.en: 'Overdue',
      AppLanguage.ar: 'متأخر',
      AppLanguage.es: 'Atrasado',
      AppLanguage.de: 'Überfällig',
      AppLanguage.fr: 'En retard',
    },
    'priorityHigh': {
      AppLanguage.fa: 'زیاد',
      AppLanguage.en: 'High',
      AppLanguage.ar: 'عالية',
      AppLanguage.es: 'Alta',
      AppLanguage.de: 'Hoch',
      AppLanguage.fr: 'Élevée',
    },
    'todayBestHabitStreak': {
      AppLanguage.fa: 'بهترین زنجیرهٔ عادت',
      AppLanguage.en: 'Best habit streak',
      AppLanguage.ar: 'أفضل سلسلة عادة',
      AppLanguage.es: 'Mejor racha de hábito',
      AppLanguage.de: 'Beste Gewohnheitsserie',
      AppLanguage.fr: 'Meilleure série d\'habitude',
    },
    'todayCoachEmpty': {
      AppLanguage.fa: 'پیشنهاد تازه‌ای نیست؛ همه‌چیز مرتبه.',
      AppLanguage.en: 'No new suggestion; everything is in order.',
      AppLanguage.ar: 'لا اقتراح جديد؛ كل شيء مرتب.',
      AppLanguage.es: 'Sin sugerencia nueva; todo está en orden.',
      AppLanguage.de: 'Kein neuer Vorschlag; alles ist in Ordnung.',
      AppLanguage.fr: 'Pas de nouvelle suggestion ; tout est en ordre.',
    },
    'todayCoachOpen': {
      AppLanguage.fa: 'رفتن به مربی',
      AppLanguage.en: 'Go to coach',
      AppLanguage.ar: 'الذهاب إلى المدرب',
      AppLanguage.es: 'Ir al coach',
      AppLanguage.de: 'Zum Coach',
      AppLanguage.fr: 'Aller au coach',
    },
    'todayCoachTitle': {
      AppLanguage.fa: 'پیشنهاد مربی',
      AppLanguage.en: 'Coach suggestion',
      AppLanguage.ar: 'اقتراح المدرب',
      AppLanguage.es: 'Sugerencia del coach',
      AppLanguage.de: 'Coach-Vorschlag',
      AppLanguage.fr: 'Suggestion du coach',
    },
    'todayDayScore': {
      AppLanguage.fa: 'امتیاز روز',
      AppLanguage.en: 'Day score',
      AppLanguage.ar: 'نتيجة اليوم',
      AppLanguage.es: 'Puntuación del día',
      AppLanguage.de: 'Tagespunktzahl',
      AppLanguage.fr: 'Score du jour',
    },
    'todayDayScoreEmpty': {
      AppLanguage.fa: 'چیزی برنامه‌ریزی نشده',
      AppLanguage.en: 'Nothing planned',
      AppLanguage.ar: 'لا شيء مخطط',
      AppLanguage.es: 'Nada planeado',
      AppLanguage.de: 'Nichts geplant',
      AppLanguage.fr: 'Rien de planifié',
    },
    'todayFocusBreakReady': {
      AppLanguage.fa: 'وقت استراحت است',
      AppLanguage.en: 'Time for a break',
      AppLanguage.ar: 'وقت الاستراحة',
      AppLanguage.es: 'Hora de descansar',
      AppLanguage.de: 'Zeit für eine Pause',
      AppLanguage.fr: 'C\'est l\'heure de la pause',
    },
    'todayFocusElapsed': {
      AppLanguage.fa: 'گذشته',
      AppLanguage.en: 'elapsed',
      AppLanguage.ar: 'مضى',
      AppLanguage.es: 'transcurrido',
      AppLanguage.de: 'vergangen',
      AppLanguage.fr: 'écoulé',
    },
    'todayFocusIdleCaption': {
      AppLanguage.fa: 'یک لمس تا شروع جریان رودخانه',
      AppLanguage.en: 'One tap to start the river flow',
      AppLanguage.ar: 'لمسة واحدة لبدء تدفق النهر',
      AppLanguage.es: 'Un toque para iniciar el flujo del río',
      AppLanguage.de: 'Ein Tipp, um den Fluss zu starten',
      AppLanguage.fr: 'Un toucher pour lancer le flux de la rivière',
    },
    'todayFocusOpen': {
      AppLanguage.fa: 'باز کردن پومودورو',
      AppLanguage.en: 'Open focus',
      AppLanguage.ar: 'فتح البومودورو',
      AppLanguage.es: 'Abrir enfoque',
      AppLanguage.de: 'Fokus öffnen',
      AppLanguage.fr: 'Ouvrir le Pomodoro',
    },
    'todayFocusPaused': {
      AppLanguage.fa: 'جلسهٔ پومودورو مکث کرده است',
      AppLanguage.en: 'Pomodoro session is paused',
      AppLanguage.ar: 'جلسة البومودورو متوقفة مؤقتًا',
      AppLanguage.es: 'La sesión de enfoque está en pausa',
      AppLanguage.de: 'Pomodorositzung ist pausiert',
      AppLanguage.fr: 'La séance Pomodoro est en pause',
    },
    'todayFocusRemaining': {
      AppLanguage.fa: 'مانده',
      AppLanguage.en: 'remaining',
      AppLanguage.ar: 'متبقٍ',
      AppLanguage.es: 'restante',
      AppLanguage.de: 'übrig',
      AppLanguage.fr: 'restant',
    },
    'todayFocusResume': {
      AppLanguage.fa: 'ادامهٔ جلسه',
      AppLanguage.en: 'Resume session',
      AppLanguage.ar: 'استئناف الجلسة',
      AppLanguage.es: 'Reanudar sesión',
      AppLanguage.de: 'Sitzung fortsetzen',
      AppLanguage.fr: 'Reprendre la séance',
    },
    'todayFocusRunning': {
      AppLanguage.fa: 'جلسهٔ پومودورو در حال اجراست',
      AppLanguage.en: 'Pomodoro session is running',
      AppLanguage.ar: 'جلسة البومودورو جارية',
      AppLanguage.es: 'La sesión de enfoque está en curso',
      AppLanguage.de: 'Pomodorositzung läuft',
      AppLanguage.fr: 'La séance Pomodoro est en cours',
    },
    'todayFocusStart': {
      AppLanguage.fa: 'شروع پومودورو',
      AppLanguage.en: 'Start Pomodoro',
      AppLanguage.ar: 'بدء البومودورو',
      AppLanguage.es: 'Iniciar Pomodoro',
      AppLanguage.de: 'Pomodoro starten',
      AppLanguage.fr: 'Lancer le Pomodoro',
    },
    'todayFocusTitle': {
      AppLanguage.fa: 'پومودورو امروز',
      AppLanguage.en: 'Today\'s focus',
      AppLanguage.ar: 'بومودورو اليوم',
      AppLanguage.es: 'Enfoque de hoy',
      AppLanguage.de: 'Heutiger Fokus',
      AppLanguage.fr: 'Concentration du jour',
    },
    'todayMoodHint': {
      AppLanguage.fa: 'فقط روی همین دستگاه می‌مونه.',
      AppLanguage.en: 'Stays only on this device.',
      AppLanguage.ar: 'يبقى على هذا الجهاز فقط.',
      AppLanguage.es: 'Queda solo en este dispositivo.',
      AppLanguage.de: 'Bleibt nur auf diesem Gerät.',
      AppLanguage.fr: 'Reste uniquement sur cet appareil.',
    },
    'todayMoodSaved': {
      AppLanguage.fa: 'ثبت شد؛ هر وقت خواستی عوضش کن.',
      AppLanguage.en: 'Saved; change it anytime.',
      AppLanguage.ar: 'تم الحفظ؛ غيّره متى شئت.',
      AppLanguage.es: 'Guardado; cámbialo cuando quieras.',
      AppLanguage.de: 'Gespeichert; ändere es jederzeit.',
      AppLanguage.fr: 'Enregistré ; change-le quand tu veux.',
    },
    'todayMoodTitle': {
      AppLanguage.fa: 'حال امروزت چطوره؟',
      AppLanguage.en: 'How are you today?',
      AppLanguage.ar: 'كيف حالك اليوم؟',
      AppLanguage.es: '¿Cómo estás hoy?',
      AppLanguage.de: 'Wie geht es dir heute?',
      AppLanguage.fr: 'Comment vas-tu aujourd\'hui ?',
    },
    'todayMoreTasks': {
      AppLanguage.fa: 'کار دیگر',
      AppLanguage.en: 'more tasks',
      AppLanguage.ar: 'مهام أخرى',
      AppLanguage.es: 'tareas más',
      AppLanguage.de: 'weitere Aufgaben',
      AppLanguage.fr: 'tâches de plus',
    },
    'todayNoHabitStreak': {
      AppLanguage.fa: 'هنوز عادتی نیست',
      AppLanguage.en: 'No habit yet',
      AppLanguage.ar: 'لا عادة بعد',
      AppLanguage.es: 'Aún no hay hábito',
      AppLanguage.de: 'Noch keine Gewohnheit',
      AppLanguage.fr: 'Pas encore d\'habitude',
    },
    'todayRetry': {
      AppLanguage.fa: 'تلاش دوباره',
      AppLanguage.en: 'Try again',
      AppLanguage.ar: 'حاول مجددًا',
      AppLanguage.es: 'Intentar de nuevo',
      AppLanguage.de: 'Erneut versuchen',
      AppLanguage.fr: 'Réessayer',
    },
    'todayScoreCaptionSuffix': {
      AppLanguage.fa: 'کار و عادت امروز',
      AppLanguage.en: 'of today\'s tasks and habits',
      AppLanguage.ar: 'من مهام وعادات اليوم',
      AppLanguage.es: 'de tareas y hábitos de hoy',
      AppLanguage.de: 'der heutigen Aufgaben und Gewohnheiten',
      AppLanguage.fr: 'des tâches et habitudes du jour',
    },
    'todayTasksEmpty': {
      AppLanguage.fa: 'برای امروز کاری نیست؛ روزت خلوت است.',
      AppLanguage.en: 'No tasks for today; your day is clear.',
      AppLanguage.ar: 'لا مهام اليوم؛ يومك خالٍ.',
      AppLanguage.es: 'Sin tareas hoy; tu día está libre.',
      AppLanguage.de: 'Keine Aufgaben heute; dein Tag ist frei.',
      AppLanguage.fr: 'Aucune tâche aujourd\'hui ; ta journée est libre.',
    },
    'todayTasksTitle': {
      AppLanguage.fa: 'کارهای امروز',
      AppLanguage.en: 'Today\'s tasks',
      AppLanguage.ar: 'مهام اليوم',
      AppLanguage.es: 'Tareas de hoy',
      AppLanguage.de: 'Heutige Aufgaben',
      AppLanguage.fr: 'Tâches du jour',
    },
    'viewAll': {
      AppLanguage.fa: 'مشاهده همه',
      AppLanguage.en: 'View all',
      AppLanguage.ar: 'عرض الكل',
      AppLanguage.es: 'Ver todo',
      AppLanguage.de: 'Alle ansehen',
      AppLanguage.fr: 'Tout voir',
    },
    'allTodayTasksDone': {
      AppLanguage.fa: 'همهٔ کارهای امروزت انجام شده',
      AppLanguage.en: 'All your tasks today are done',
      AppLanguage.ar: 'كل مهامك اليوم منجزة',
      AppLanguage.es: 'Todas tus tareas de hoy están hechas',
      AppLanguage.de: 'Alle deine heutigen Aufgaben sind erledigt',
      AppLanguage.fr: 'Toutes tes tâches du jour sont faites',
    },
    'nextTaskPrefix': {
      AppLanguage.fa: 'کار بعدی',
      AppLanguage.en: 'Next task',
      AppLanguage.ar: 'المهمة التالية',
      AppLanguage.es: 'Siguiente tarea',
      AppLanguage.de: 'Nächste Aufgabe',
      AppLanguage.fr: 'Tâche suivante',
    },
    'allPlantsWatered': {
      AppLanguage.fa: 'همهٔ گیاه‌هات امروز آب خوردن',
      AppLanguage.en: 'All your plants got water today',
      AppLanguage.ar: 'كل نباتاتك شربت الماء اليوم',
      AppLanguage.es: 'Todas tus plantas recibieron agua hoy',
      AppLanguage.de: 'Alle deine Pflanzen haben heute Wasser bekommen',
      AppLanguage.fr: 'Toutes tes plantes ont eu de l\'eau aujourd\'hui',
    },
    'plantsWaitingWater': {
      AppLanguage.fa: 'گیاه منتظر آبه',
      AppLanguage.en: 'plants waiting for water',
      AppLanguage.ar: 'نباتات تنتظر الماء',
      AppLanguage.es: 'plantas esperando agua',
      AppLanguage.de: 'Pflanzen warten auf Wasser',
      AppLanguage.fr: 'plantes en attente d\'eau',
    },
    'tasksSegment': {
      AppLanguage.fa: 'کارها',
      AppLanguage.en: 'Tasks',
      AppLanguage.ar: 'المهام',
      AppLanguage.es: 'Tareas',
      AppLanguage.de: 'Aufgaben',
      AppLanguage.fr: 'Tâches',
    },
    'habitsSegment': {
      AppLanguage.fa: 'عادت‌ها',
      AppLanguage.en: 'Habits',
      AppLanguage.ar: 'العادات',
      AppLanguage.es: 'Hábitos',
      AppLanguage.de: 'Gewohnheiten',
      AppLanguage.fr: 'Habitudes',
    },
    'todayTasksProgress': {
      AppLanguage.fa: 'پیشرفت کارهای امروز',
      AppLanguage.en: 'Today\'s task progress',
      AppLanguage.ar: 'تقدم مهام اليوم',
      AppLanguage.es: 'Progreso de tareas de hoy',
      AppLanguage.de: 'Fortschritt der heutigen Aufgaben',
      AppLanguage.fr: 'Progrès des tâches du jour',
    },
    'todayWateringProgress': {
      AppLanguage.fa: 'پیشرفت آبیاری امروز',
      AppLanguage.en: 'Today\'s watering progress',
      AppLanguage.ar: 'تقدم سقي اليوم',
      AppLanguage.es: 'Progreso de riego de hoy',
      AppLanguage.de: 'Fortschritt des heutigen Gießens',
      AppLanguage.fr: 'Progrès de l\'arrosage du jour',
    },
    'hoursUnit': {
      AppLanguage.fa: 'ساعت',
      AppLanguage.en: 'hours',
      AppLanguage.ar: 'ساعات',
      AppLanguage.es: 'horas',
      AppLanguage.de: 'Stunden',
      AppLanguage.fr: 'heures',
    },
    'andWord': {
      AppLanguage.fa: 'و',
      AppLanguage.en: 'and',
      AppLanguage.ar: 'و',
      AppLanguage.es: 'y',
      AppLanguage.de: 'und',
      AppLanguage.fr: 'et',
    },
    'remainingEstimatePrefix': {
      AppLanguage.fa: 'برآورد کارهای باقی‌ماندهٔ امروز',
      AppLanguage.en: 'Estimated remaining work today',
      AppLanguage.ar: 'تقدير العمل المتبقي اليوم',
      AppLanguage.es: 'Trabajo restante estimado hoy',
      AppLanguage.de: 'Geschätzte verbleibende Arbeit heute',
      AppLanguage.fr: 'Travail restant estimé aujourd\'hui',
    },
    'remainingOverloadedSuffix': {
      AppLanguage.fa: 'از یک روز کاری معمول بیشتر است؛ چند کار را به فردا بسپار.',
      AppLanguage.en: 'more than a normal working day; leave a few tasks for tomorrow.',
      AppLanguage.ar: 'أكثر من يوم عمل عادي؛ اترك بعض المهام لغدًا.',
      AppLanguage.es: 'más que un día laboral normal; deja algunas tareas para mañana.',
      AppLanguage.de: 'mehr als ein normaler Arbeitstag; lass ein paar Aufgaben für morgen.',
      AppLanguage.fr: 'plus qu\'une journée de travail normale ; laisse quelques tâches à demain.',
    },
    'noTaskTodayTap': {
      AppLanguage.fa: 'امروز کاری نداری؛ برای ساختن وظیفه لمس کن',
      AppLanguage.en: 'No tasks today; tap to create a task',
      AppLanguage.ar: 'لا مهام اليوم؛ المس لإنشاء مهمة',
      AppLanguage.es: 'Sin tareas hoy; toca para crear una tarea',
      AppLanguage.de: 'Keine Aufgaben heute; tippe, um eine Aufgabe zu erstellen',
      AppLanguage.fr: 'Aucune tâche aujourd\'hui ; touche pour créer une tâche',
    },
    'noTaskTodayQuiet': {
      AppLanguage.fa: 'امروز کاری نداری؛ روزت خلوته.',
      AppLanguage.en: 'No tasks today; your day is clear.',
      AppLanguage.ar: 'لا مهام اليوم؛ يومك خالٍ.',
      AppLanguage.es: 'Sin tareas hoy; tu día está libre.',
      AppLanguage.de: 'Keine Aufgaben heute; dein Tag ist frei.',
      AppLanguage.fr: 'Aucune tâche aujourd\'hui ; ta journée est libre.',
    },
    'moodSemanticsPrefix': {
      AppLanguage.fa: 'حال',
      AppLanguage.en: 'Mood',
      AppLanguage.ar: 'الحالة',
      AppLanguage.es: 'Estado',
      AppLanguage.de: 'Stimmung',
      AppLanguage.fr: 'Humeur',
    },
    'moodSun': {
      AppLanguage.fa: 'آفتابی',
      AppLanguage.en: 'Sunny',
      AppLanguage.ar: 'مشمس',
      AppLanguage.es: 'Soleado',
      AppLanguage.de: 'Sonnig',
      AppLanguage.fr: 'Ensoleillé',
    },
    'moodLeaf': {
      AppLanguage.fa: 'آرام',
      AppLanguage.en: 'Calm',
      AppLanguage.ar: 'هادئ',
      AppLanguage.es: 'Tranquilo',
      AppLanguage.de: 'Ruhig',
      AppLanguage.fr: 'Calme',
    },
    'moodCloud': {
      AppLanguage.fa: 'ابری',
      AppLanguage.en: 'Cloudy',
      AppLanguage.ar: 'غائم',
      AppLanguage.es: 'Nublado',
      AppLanguage.de: 'Bewölkt',
      AppLanguage.fr: 'Nuageux',
    },
    'moodRain': {
      AppLanguage.fa: 'بارانی',
      AppLanguage.en: 'Rainy',
      AppLanguage.ar: 'ممطر',
      AppLanguage.es: 'Lluvioso',
      AppLanguage.de: 'Regnerisch',
      AppLanguage.fr: 'Pluvieux',
    },
    'moodStorm': {
      AppLanguage.fa: 'طوفانی',
      AppLanguage.en: 'Stormy',
      AppLanguage.ar: 'عاصف',
      AppLanguage.es: 'Tormentoso',
      AppLanguage.de: 'Stürmisch',
      AppLanguage.fr: 'Orageux',
    },
    'quickAddAdded': {
      AppLanguage.fa: 'به مسیرت اضافه شد.',
      AppLanguage.en: 'Added to your path.',
      AppLanguage.ar: 'أُضيف إلى مسارك.',
      AppLanguage.es: 'Añadido a tu camino.',
      AppLanguage.de: 'Zu deinem Weg hinzugefügt.',
      AppLanguage.fr: 'Ajouté à ton chemin.',
    },
    'quickAddError': {
      AppLanguage.fa: 'نشد اضافه‌ش کنم؛ یک بار دیگه امتحان کن.',
      AppLanguage.en: 'Could not add it; try once more.',
      AppLanguage.ar: 'تعذرت الإضافة؛ حاول مرة أخرى.',
      AppLanguage.es: 'No se pudo añadir; inténtalo otra vez.',
      AppLanguage.de: 'Hinzufügen fehlgeschlagen; versuch es noch einmal.',
      AppLanguage.fr: 'Ajout impossible ; réessaie une fois.',
    },
    'quickAddHint': {
      AppLanguage.fa: 'مثلاً: فردا ساعت ۵ جلسه',
      AppLanguage.en: 'e.g. tomorrow at 5 meeting',
      AppLanguage.ar: 'مثلًا: غدًا الساعة ٥ اجتماع',
      AppLanguage.es: 'ej.: mañana a las 5 reunión',
      AppLanguage.de: 'z. B. morgen um 5 Besprechung',
      AppLanguage.fr: 'ex. : demain à 5 réunion',
    },
    'quickAddLabel': {
      AppLanguage.fa: 'افزودن سریع کار',
      AppLanguage.en: 'Quick add task',
      AppLanguage.ar: 'إضافة مهمة سريعة',
      AppLanguage.es: 'Añadir tarea rápida',
      AppLanguage.de: 'Aufgabe schnell hinzufügen',
      AppLanguage.fr: 'Ajout rapide de tâche',
    },
    'quickAddPriorityHigh': {
      AppLanguage.fa: 'اولویت زیاد',
      AppLanguage.en: 'High priority',
      AppLanguage.ar: 'أولوية عالية',
      AppLanguage.es: 'Prioridad alta',
      AppLanguage.de: 'Hohe Priorität',
      AppLanguage.fr: 'Priorité élevée',
    },
    'quickAddPriorityLow': {
      AppLanguage.fa: 'اولویت کم',
      AppLanguage.en: 'Low priority',
      AppLanguage.ar: 'أولوية منخفضة',
      AppLanguage.es: 'Prioridad baja',
      AppLanguage.de: 'Niedrige Priorität',
      AppLanguage.fr: 'Priorité basse',
    },
    'quickAddPriorityMedium': {
      AppLanguage.fa: 'اولویت متوسط',
      AppLanguage.en: 'Medium priority',
      AppLanguage.ar: 'أولوية متوسطة',
      AppLanguage.es: 'Prioridad media',
      AppLanguage.de: 'Mittlere Priorität',
      AppLanguage.fr: 'Priorité moyenne',
    },
    'quickAddRecurrenceNote': {
      AppLanguage.fa: 'تکرار فعلاً خودکار ذخیره نمی‌شه؛ فقط اولین نوبت ساخته می‌شه و متن تکرار توی یادداشت کار می‌مونه.',
      AppLanguage.en: 'Recurrence is not saved automatically yet; only the first occurrence is created and the recurrence text stays in the task note.',
      AppLanguage.ar: 'التكرار لا يُحفظ تلقائيًا بعد؛ يُنشأ الموعد الأول فقط ويبقى نص التكرار في ملاحظة المهمة.',
      AppLanguage.es: 'La recurrencia aún no se guarda automáticamente; solo se crea la primera vez y el texto queda en la nota de la tarea.',
      AppLanguage.de: 'Wiederholung wird noch nicht automatisch gespeichert; nur der erste Termin wird erstellt und der Wiederholungstext bleibt in der Aufgabennotiz.',
      AppLanguage.fr: 'La récurrence n\'est pas encore enregistrée automatiquement ; seule la première occurrence est créée et le texte reste dans la note de la tâche.',
    },
    'quickAddRemoveChip': {
      AppLanguage.fa: 'حذف',
      AppLanguage.en: 'Remove',
      AppLanguage.ar: 'إزالة',
      AppLanguage.es: 'Quitar',
      AppLanguage.de: 'Entfernen',
      AppLanguage.fr: 'Retirer',
    },
    'quickAddSubmit': {
      AppLanguage.fa: 'افزودن',
      AppLanguage.en: 'Add',
      AppLanguage.ar: 'إضافة',
      AppLanguage.es: 'Añadir',
      AppLanguage.de: 'Hinzufügen',
      AppLanguage.fr: 'Ajouter',
    },
    'quickAddTagNote': {
      AppLanguage.fa: 'برچسب فعلاً جدا ذخیره نمی‌شه؛ توی یادداشت کار می‌مونه.',
      AppLanguage.en: 'Tags are not saved separately yet; they stay in the task note.',
      AppLanguage.ar: 'الوسوم لا تُحفظ منفصلة بعد؛ تبقى في ملاحظة المهمة.',
      AppLanguage.es: 'Las etiquetas aún no se guardan por separado; quedan en la nota de la tarea.',
      AppLanguage.de: 'Tags werden noch nicht getrennt gespeichert; sie bleiben in der Aufgabennotiz.',
      AppLanguage.fr: 'Les étiquettes ne sont pas encore enregistrées séparément ; elles restent dans la note de la tâche.',
    },
    'quickAddTitlePreview': {
      AppLanguage.fa: 'کار',
      AppLanguage.en: 'Task',
      AppLanguage.ar: 'مهمة',
      AppLanguage.es: 'Tarea',
      AppLanguage.de: 'Aufgabe',
      AppLanguage.fr: 'Tâche',
    },
    'todayPhaseDawn': {
      AppLanguage.fa: 'سپیده‌دم',
      AppLanguage.en: 'Dawn',
      AppLanguage.ar: 'الفجر',
      AppLanguage.es: 'Amanecer',
      AppLanguage.de: 'Morgengrauen',
      AppLanguage.fr: 'Aube',
    },
    'todayPhaseDay': {
      AppLanguage.fa: 'روز',
      AppLanguage.en: 'Day',
      AppLanguage.ar: 'النهار',
      AppLanguage.es: 'Día',
      AppLanguage.de: 'Tag',
      AppLanguage.fr: 'Jour',
    },
    'todayPhaseDusk': {
      AppLanguage.fa: 'غروب',
      AppLanguage.en: 'Dusk',
      AppLanguage.ar: 'الغسق',
      AppLanguage.es: 'Atardecer',
      AppLanguage.de: 'Dämmerung',
      AppLanguage.fr: 'Crépuscule',
    },
    'todayPhaseNight': {
      AppLanguage.fa: 'شب',
      AppLanguage.en: 'Night',
      AppLanguage.ar: 'الليل',
      AppLanguage.es: 'Noche',
      AppLanguage.de: 'Nacht',
      AppLanguage.fr: 'Nuit',
    },
    'addProject': {
      AppLanguage.fa: 'پروژه جدید',
      AppLanguage.en: 'New project',
      AppLanguage.ar: 'مشروع جديد',
      AppLanguage.es: 'Nuevo proyecto',
      AppLanguage.de: 'Neues Projekt',
      AppLanguage.fr: 'Nouveau projet',
    },
    'addTask': {
      AppLanguage.fa: 'وظیفه جدید',
      AppLanguage.en: 'New task',
      AppLanguage.ar: 'مهمة جديدة',
      AppLanguage.es: 'Nueva tarea',
      AppLanguage.de: 'Neue Aufgabe',
      AppLanguage.fr: 'Nouvelle tâche',
    },
    'edit': {
      AppLanguage.fa: 'ویرایش',
      AppLanguage.en: 'Edit',
      AppLanguage.ar: 'تحرير',
      AppLanguage.es: 'Editar',
      AppLanguage.de: 'Bearbeiten',
      AppLanguage.fr: 'Modifier',
    },
    'filterAll': {
      AppLanguage.fa: 'همه',
      AppLanguage.en: 'All',
      AppLanguage.ar: 'الكل',
      AppLanguage.es: 'Todo',
      AppLanguage.de: 'Alle',
      AppLanguage.fr: 'Tout',
    },
    'navPlan': {
      AppLanguage.fa: 'برنامه',
      AppLanguage.en: 'Plan',
      AppLanguage.ar: 'الخطة',
      AppLanguage.es: 'Plan',
      AppLanguage.de: 'Plan',
      AppLanguage.fr: 'Plan',
    },
    'navTasks': {
      AppLanguage.fa: 'وظایف',
      AppLanguage.en: 'Tasks',
      AppLanguage.ar: 'المهام',
      AppLanguage.es: 'Tareas',
      AppLanguage.de: 'Aufgaben',
      AppLanguage.fr: 'Tâches',
    },
    'projectColor': {
      AppLanguage.fa: 'رنگ پروژه',
      AppLanguage.en: 'Project color',
      AppLanguage.ar: 'لون المشروع',
      AppLanguage.es: 'Color del proyecto',
      AppLanguage.de: 'Projektfarbe',
      AppLanguage.fr: 'Couleur du projet',
    },
    'projectDeletedMessage': {
      AppLanguage.fa: 'پروژه حذف شد.',
      AppLanguage.en: 'Project deleted.',
      AppLanguage.ar: 'تم حذف المشروع.',
      AppLanguage.es: 'Proyecto eliminado.',
      AppLanguage.de: 'Projekt gelöscht.',
      AppLanguage.fr: 'Projet supprimé.',
    },
    'projectName': {
      AppLanguage.fa: 'نام پروژه',
      AppLanguage.en: 'Project name',
      AppLanguage.ar: 'اسم المشروع',
      AppLanguage.es: 'Nombre del proyecto',
      AppLanguage.de: 'Projektname',
      AppLanguage.fr: 'Nom du projet',
    },
    'projectNone': {
      AppLanguage.fa: 'بدون پروژه',
      AppLanguage.en: 'No project',
      AppLanguage.ar: 'بدون مشروع',
      AppLanguage.es: 'Sin proyecto',
      AppLanguage.de: 'Kein Projekt',
      AppLanguage.fr: 'Sans projet',
    },
    'projects': {
      AppLanguage.fa: 'پروژه‌ها',
      AppLanguage.en: 'Projects',
      AppLanguage.ar: 'المشاريع',
      AppLanguage.es: 'Proyectos',
      AppLanguage.de: 'Projekte',
      AppLanguage.fr: 'Projets',
    },
    'greetingMorning': {
      AppLanguage.fa: 'صبح بخیر',
      AppLanguage.en: 'Good morning',
      AppLanguage.ar: 'صباح الخير',
      AppLanguage.es: 'Buenos días',
      AppLanguage.de: 'Guten Morgen',
      AppLanguage.fr: 'Bonjour',
    },
    'greetingNoon': {
      AppLanguage.fa: 'ظهر بخیر',
      AppLanguage.en: 'Good midday',
      AppLanguage.ar: 'نهارك سعيد',
      AppLanguage.es: 'Buen mediodía',
      AppLanguage.de: 'Guten Mittag',
      AppLanguage.fr: 'Bon midi',
    },
    'greetingAfternoon': {
      AppLanguage.fa: 'عصر بخیر',
      AppLanguage.en: 'Good afternoon',
      AppLanguage.ar: 'مساء الخير',
      AppLanguage.es: 'Buenas tardes',
      AppLanguage.de: 'Guten Nachmittag',
      AppLanguage.fr: 'Bon après-midi',
    },
    'greetingNight': {
      AppLanguage.fa: 'شب بخیر',
      AppLanguage.en: 'Good night',
      AppLanguage.ar: 'مساء الخير',
      AppLanguage.es: 'Buenas noches',
      AppLanguage.de: 'Guten Abend',
      AppLanguage.fr: 'Bonsoir',
    },
    'gardenerOf': {
      AppLanguage.fa: 'باغبانِ',
      AppLanguage.en: 'gardener of',
      AppLanguage.ar: 'بستاني',
      AppLanguage.es: 'jardinero de',
      AppLanguage.de: 'Gärtner von',
      AppLanguage.fr: 'jardinier de',
    },
    'weekdayMon': {
      AppLanguage.fa: 'دوشنبه',
      AppLanguage.en: 'Monday',
      AppLanguage.ar: 'الاثنين',
      AppLanguage.es: 'lunes',
      AppLanguage.de: 'Montag',
      AppLanguage.fr: 'lundi',
    },
    'weekdayTue': {
      AppLanguage.fa: 'سه‌شنبه',
      AppLanguage.en: 'Tuesday',
      AppLanguage.ar: 'الثلاثاء',
      AppLanguage.es: 'martes',
      AppLanguage.de: 'Dienstag',
      AppLanguage.fr: 'mardi',
    },
    'weekdayWed': {
      AppLanguage.fa: 'چهارشنبه',
      AppLanguage.en: 'Wednesday',
      AppLanguage.ar: 'الأربعاء',
      AppLanguage.es: 'miércoles',
      AppLanguage.de: 'Mittwoch',
      AppLanguage.fr: 'mercredi',
    },
    'weekdayThu': {
      AppLanguage.fa: 'پنجشنبه',
      AppLanguage.en: 'Thursday',
      AppLanguage.ar: 'الخميس',
      AppLanguage.es: 'jueves',
      AppLanguage.de: 'Donnerstag',
      AppLanguage.fr: 'jeudi',
    },
    'weekdayFri': {
      AppLanguage.fa: 'جمعه',
      AppLanguage.en: 'Friday',
      AppLanguage.ar: 'الجمعة',
      AppLanguage.es: 'viernes',
      AppLanguage.de: 'Freitag',
      AppLanguage.fr: 'vendredi',
    },
    'weekdaySat': {
      AppLanguage.fa: 'شنبه',
      AppLanguage.en: 'Saturday',
      AppLanguage.ar: 'السبت',
      AppLanguage.es: 'sábado',
      AppLanguage.de: 'Samstag',
      AppLanguage.fr: 'samedi',
    },
    'weekdaySun': {
      AppLanguage.fa: 'یکشنبه',
      AppLanguage.en: 'Sunday',
      AppLanguage.ar: 'الأحد',
      AppLanguage.es: 'domingo',
      AppLanguage.de: 'Sonntag',
      AppLanguage.fr: 'dimanche',
    },
    'wateringToday': {
      AppLanguage.fa: 'آبیاری امروز',
      AppLanguage.en: 'Today\'s watering',
      AppLanguage.ar: 'سقي اليوم',
      AppLanguage.es: 'Riego de hoy',
      AppLanguage.de: 'Heutiges Gießen',
      AppLanguage.fr: 'Arrosage du jour',
    },
    'wateredDone': {
      AppLanguage.fa: 'آبیاری شد',
      AppLanguage.en: 'Watered',
      AppLanguage.ar: 'تم السقي',
      AppLanguage.es: 'Regado',
      AppLanguage.de: 'Gegossen',
      AppLanguage.fr: 'Arrosé',
    },
    'plantThirstyShort': {
      AppLanguage.fa: 'تشنه‌ست',
      AppLanguage.en: 'Thirsty',
      AppLanguage.ar: 'عطشان',
      AppLanguage.es: 'Sediento',
      AppLanguage.de: 'Durstig',
      AppLanguage.fr: 'Assoiffé',
    },
    'plantWaitingWaterShort': {
      AppLanguage.fa: 'منتظر آبه',
      AppLanguage.en: 'Waiting for water',
      AppLanguage.ar: 'ينتظر الماء',
      AppLanguage.es: 'Esperando agua',
      AppLanguage.de: 'Wartet auf Wasser',
      AppLanguage.fr: 'En attente d\'eau',
    },
    'wateredTodaySemantics': {
      AppLanguage.fa: 'امروز آبیاری شده',
      AppLanguage.en: 'Watered today',
      AppLanguage.ar: 'سُقي اليوم',
      AppLanguage.es: 'Regado hoy',
      AppLanguage.de: 'Heute gegossen',
      AppLanguage.fr: 'Arrosé aujourd\'hui',
    },
    'plantThirstySemantics': {
      AppLanguage.fa: 'تشنه است و منتظر یک جرعه آب',
      AppLanguage.en: 'Thirsty and waiting for a sip of water',
      AppLanguage.ar: 'عطشان وينتظر جرعة ماء',
      AppLanguage.es: 'Sediento y esperando un sorbo de agua',
      AppLanguage.de: 'Durstig und wartet auf einen Schluck Wasser',
      AppLanguage.fr: 'Assoiffé et en attente d\'une gorgée d\'eau',
    },
    'notWateredTodaySemantics': {
      AppLanguage.fa: 'امروز آبیاری نشده',
      AppLanguage.en: 'Not watered today',
      AppLanguage.ar: 'لم يُسقَ اليوم',
      AppLanguage.es: 'No regado hoy',
      AppLanguage.de: 'Heute nicht gegossen',
      AppLanguage.fr: 'Pas arrosé aujourd\'hui',
    },
    'plantStageSeed': {
      AppLanguage.fa: 'دانه',
      AppLanguage.en: 'Seed',
      AppLanguage.ar: 'بذرة',
      AppLanguage.es: 'Semilla',
      AppLanguage.de: 'Samen',
      AppLanguage.fr: 'Graine',
    },
    'plantStageSprout': {
      AppLanguage.fa: 'جوانه',
      AppLanguage.en: 'Sprout',
      AppLanguage.ar: 'برعم',
      AppLanguage.es: 'Brote',
      AppLanguage.de: 'Keimling',
      AppLanguage.fr: 'Pousse',
    },
    'plantStageSapling': {
      AppLanguage.fa: 'نهال',
      AppLanguage.en: 'Sapling',
      AppLanguage.ar: 'شتلة',
      AppLanguage.es: 'Plantón',
      AppLanguage.de: 'Setzling',
      AppLanguage.fr: 'Jeune plant',
    },
    'plantStageGrowing': {
      AppLanguage.fa: 'گیاه در حال رشد',
      AppLanguage.en: 'Growing plant',
      AppLanguage.ar: 'نبات نامٍ',
      AppLanguage.es: 'Planta en crecimiento',
      AppLanguage.de: 'Wachsende Pflanze',
      AppLanguage.fr: 'Plante en croissance',
    },
    'plantStageBlooming': {
      AppLanguage.fa: 'گل‌داده',
      AppLanguage.en: 'Blooming',
      AppLanguage.ar: 'مزهر',
      AppLanguage.es: 'Floreciendo',
      AppLanguage.de: 'Blühend',
      AppLanguage.fr: 'En fleurs',
    },
    'tasksDayClear': {
      AppLanguage.fa: 'امروزت خلوته.',
      AppLanguage.en: 'Your today is clear.',
      AppLanguage.ar: 'يومك خالٍ.',
      AppLanguage.es: 'Tu hoy está libre.',
      AppLanguage.de: 'Dein Heute ist frei.',
      AppLanguage.fr: 'Ta journée est libre.',
    },
    'tasksOverdueFromYesterday': {
      AppLanguage.fa: 'تاش از دیروز مونده.',
      AppLanguage.en: 'of them left from yesterday.',
      AppLanguage.ar: 'منها باقية من الأمس.',
      AppLanguage.es: 'de ellas quedan de ayer.',
      AppLanguage.de: 'davon von gestern übrig.',
      AppLanguage.fr: 'd\'entre elles restent d\'hier.',
    },
    'tasksStepByStep': {
      AppLanguage.fa: 'قدم‌به‌قدم جلو برو.',
      AppLanguage.en: 'Move step by step.',
      AppLanguage.ar: 'تقدّم خطوة بخطوة.',
      AppLanguage.es: 'Avanza paso a paso.',
      AppLanguage.de: 'Geh Schritt für Schritt.',
      AppLanguage.fr: 'Avance pas à pas.',
    },
    'segmentToday': {
      AppLanguage.fa: 'امروز',
      AppLanguage.en: 'Today',
      AppLanguage.ar: 'اليوم',
      AppLanguage.es: 'Hoy',
      AppLanguage.de: 'Heute',
      AppLanguage.fr: 'Aujourd\'hui',
    },
    'segmentUpcoming': {
      AppLanguage.fa: 'پیش رو',
      AppLanguage.en: 'Upcoming',
      AppLanguage.ar: 'القادم',
      AppLanguage.es: 'Próximo',
      AppLanguage.de: 'Bevorstehend',
      AppLanguage.fr: 'À venir',
    },
    'segmentDone': {
      AppLanguage.fa: 'انجام‌شده',
      AppLanguage.en: 'Done',
      AppLanguage.ar: 'منجز',
      AppLanguage.es: 'Hecho',
      AppLanguage.de: 'Erledigt',
      AppLanguage.fr: 'Fait',
    },
    'onlyOverdue': {
      AppLanguage.fa: 'فقط عقب‌افتاده‌ها',
      AppLanguage.en: 'Only overdue',
      AppLanguage.ar: 'المتأخرة فقط',
      AppLanguage.es: 'Solo atrasadas',
      AppLanguage.de: 'Nur überfällige',
      AppLanguage.fr: 'Seulement les en retard',
    },
    'showAllToday': {
      AppLanguage.fa: 'نمایش همهٔ امروز',
      AppLanguage.en: 'Show all of today',
      AppLanguage.ar: 'عرض كل اليوم',
      AppLanguage.es: 'Mostrar todo hoy',
      AppLanguage.de: 'Ganzes Heute zeigen',
      AppLanguage.fr: 'Tout afficher aujourd\'hui',
    },
    'emptyTodayTitle': {
      AppLanguage.fa: 'امروز مسیرت خلوته',
      AppLanguage.en: 'Your path today is clear',
      AppLanguage.ar: 'مسارك اليوم خالٍ',
      AppLanguage.es: 'Tu camino hoy está libre',
      AppLanguage.de: 'Dein Weg heute ist frei',
      AppLanguage.fr: 'Ton chemin aujourd\'hui est libre',
    },
    'emptyUpcomingTitle': {
      AppLanguage.fa: 'جلوتر چیزی نیست',
      AppLanguage.en: 'Nothing ahead',
      AppLanguage.ar: 'لا شيء أمامك',
      AppLanguage.es: 'Nada por delante',
      AppLanguage.de: 'Nichts voraus',
      AppLanguage.fr: 'Rien devant',
    },
    'emptyDoneTitle': {
      AppLanguage.fa: 'هنوز گلی باز نشده',
      AppLanguage.en: 'No flower has opened yet',
      AppLanguage.ar: 'لم تتفتح زهرة بعد',
      AppLanguage.es: 'Aún no se abrió ninguna flor',
      AppLanguage.de: 'Noch keine Blume geöffnet',
      AppLanguage.fr: 'Aucune fleur ne s\'est encore ouverte',
    },
    'emptyTodayMessage': {
      AppLanguage.fa: 'برای امروز کاری نداری. اگه چیزی تو ذهنته، همین حالا یک سنگ روی مسیر بذار.',
      AppLanguage.en: 'You have no tasks today. If something is on your mind, put a stone on the path right now.',
      AppLanguage.ar: 'لا مهام لديك اليوم. إن كان شيء في ذهنك، ضع حجرًا على المسار الآن.',
      AppLanguage.es: 'No tienes tareas hoy. Si algo te ronda, pon una piedra en el camino ahora.',
      AppLanguage.de: 'Du hast heute keine Aufgaben. Wenn dir etwas im Kopf ist, leg jetzt einen Stein auf den Weg.',
      AppLanguage.fr: 'Tu n\'as aucune tâche aujourd\'hui. Si quelque chose te trotte en tête, pose une pierre sur le chemin maintenant.',
    },
    'emptyUpcomingMessage': {
      AppLanguage.fa: 'کار بازی برای روزهای بعد نداری. برنامهٔ بعدی رو از همین‌جا بچین.',
      AppLanguage.en: 'You have no open tasks for later days. Plan the next one from here.',
      AppLanguage.ar: 'لا مهام مفتوحة لأيام لاحقة. خطط التالية من هنا.',
      AppLanguage.es: 'No tienes tareas abiertas para días posteriores. Planea la siguiente desde aquí.',
      AppLanguage.de: 'Du hast keine offenen Aufgaben für spätere Tage. Plane die nächste von hier.',
      AppLanguage.fr: 'Tu n\'as aucune tâche ouverte pour les jours suivants. Planifie la prochaine d\'ici.',
    },
    'emptyDoneMessage': {
      AppLanguage.fa: 'وقتی کاری رو تموم کنی، اینجا مثل گل‌های باغت جمع می‌شه.',
      AppLanguage.en: 'When you finish a task, it gathers here like your garden\'s flowers.',
      AppLanguage.ar: 'عندما تنهي مهمة، تتجمع هنا كزهور حديقتك.',
      AppLanguage.es: 'Cuando termines una tarea, se reúne aquí como las flores de tu jardín.',
      AppLanguage.de: 'Wenn du eine Aufgabe beendest, sammelt sie sich hier wie die Blumen deines Gartens.',
      AppLanguage.fr: 'Quand tu termines une tâche, elle se rassemble ici comme les fleurs de ton jardin.',
    },
    'dueDate': {
      AppLanguage.fa: 'تاریخ سررسید ',
      AppLanguage.en: 'Due date',
      AppLanguage.ar: 'تاريخ الاستحقاق',
      AppLanguage.es: 'Fecha de vencimiento',
      AppLanguage.de: 'Fälligkeitsdatum',
      AppLanguage.fr: 'Date d\'échéance',
    },
    'dueTime': {
      AppLanguage.fa: 'ساعت ',
      AppLanguage.en: 'Time',
      AppLanguage.ar: 'الوقت',
      AppLanguage.es: 'Hora',
      AppLanguage.de: 'Uhrzeit',
      AppLanguage.fr: 'Heure',
    },
    'editTask': {
      AppLanguage.fa: 'ویرایش وظیفه ',
      AppLanguage.en: 'Edit task',
      AppLanguage.ar: 'تحرير المهمة',
      AppLanguage.es: 'Editar tarea',
      AppLanguage.de: 'Aufgabe bearbeiten',
      AppLanguage.fr: 'Modifier la tâche',
    },
    'estimatedMinutesDefault': {
      AppLanguage.fa: 'پیش‌فرض (۳۰ دقیقه) ',
      AppLanguage.en: 'Default (30 minutes)',
      AppLanguage.ar: 'افتراضي (٣٠ دقيقة)',
      AppLanguage.es: 'Predeterminado (30 minutos)',
      AppLanguage.de: 'Standard (30 Minuten)',
      AppLanguage.fr: 'Par défaut (30 minutes)',
    },
    'estimatedMinutesLabel': {
      AppLanguage.fa: 'زمان تخمینی ',
      AppLanguage.en: 'Estimated time',
      AppLanguage.ar: 'الوقت التقديري',
      AppLanguage.es: 'Tiempo estimado',
      AppLanguage.de: 'Geschätzte Zeit',
      AppLanguage.fr: 'Temps estimé',
    },
    'noDueDate': {
      AppLanguage.fa: 'بدون تاریخ ',
      AppLanguage.en: 'No date',
      AppLanguage.ar: 'بدون تاريخ',
      AppLanguage.es: 'Sin fecha',
      AppLanguage.de: 'Kein Datum',
      AppLanguage.fr: 'Sans date',
    },
    'notesLabel': {
      AppLanguage.fa: 'یادداشت (اختیاری) ',
      AppLanguage.en: 'Note (optional)',
      AppLanguage.ar: 'ملاحظة (اختياري)',
      AppLanguage.es: 'Nota (opcional)',
      AppLanguage.de: 'Notiz (optional)',
      AppLanguage.fr: 'Note (optionnel)',
    },
    'priority': {
      AppLanguage.fa: 'اولویت ',
      AppLanguage.en: 'Priority',
      AppLanguage.ar: 'الأولوية',
      AppLanguage.es: 'Prioridad',
      AppLanguage.de: 'Priorität',
      AppLanguage.fr: 'Priorité',
    },
    'priorityLow': {
      AppLanguage.fa: 'کم ',
      AppLanguage.en: 'Low',
      AppLanguage.ar: 'منخفضة',
      AppLanguage.es: 'Baja',
      AppLanguage.de: 'Niedrig',
      AppLanguage.fr: 'Basse',
    },
    'priorityMedium': {
      AppLanguage.fa: 'متوسط ',
      AppLanguage.en: 'Medium',
      AppLanguage.ar: 'متوسطة',
      AppLanguage.es: 'Media',
      AppLanguage.de: 'Mittel',
      AppLanguage.fr: 'Moyenne',
    },
    'reminder': {
      AppLanguage.fa: 'یادآوری ',
      AppLanguage.en: 'Reminder',
      AppLanguage.ar: 'تذكير',
      AppLanguage.es: 'Recordatorio',
      AppLanguage.de: 'Erinnerung',
      AppLanguage.fr: 'Rappel',
    },
    'taskGoalLabel': {
      AppLanguage.fa: 'هدف ',
      AppLanguage.en: 'Goal',
      AppLanguage.ar: 'الهدف',
      AppLanguage.es: 'Objetivo',
      AppLanguage.de: 'Ziel',
      AppLanguage.fr: 'Objectif',
    },
    'taskGoalNone': {
      AppLanguage.fa: 'بدون هدف ',
      AppLanguage.en: 'No goal',
      AppLanguage.ar: 'بدون هدف',
      AppLanguage.es: 'Sin objetivo',
      AppLanguage.de: 'Kein Ziel',
      AppLanguage.fr: 'Sans objectif',
    },
    'taskTitleHint': {
      AppLanguage.fa: 'مثلاً خواندن ۲۰ صفحه ',
      AppLanguage.en: 'e.g. read 20 pages',
      AppLanguage.ar: 'مثلًا قراءة ٢٠ صفحة',
      AppLanguage.es: 'ej.: leer 20 páginas',
      AppLanguage.de: 'z. B. 20 Seiten lesen',
      AppLanguage.fr: 'ex. : lire 20 pages',
    },
    'taskTitleLabel': {
      AppLanguage.fa: 'عنوان وظیفه ',
      AppLanguage.en: 'Task title',
      AppLanguage.ar: 'عنوان المهمة',
      AppLanguage.es: 'Título de la tarea',
      AppLanguage.de: 'Aufgabentitel',
      AppLanguage.fr: 'Titre de la tâche',
    },
    'todayTaskDeleted': {
      AppLanguage.fa: 'وظیفه حذف شد. ',
      AppLanguage.en: 'Task deleted.',
      AppLanguage.ar: 'تم حذف المهمة.',
      AppLanguage.es: 'Tarea eliminada.',
      AppLanguage.de: 'Aufgabe gelöscht.',
      AppLanguage.fr: 'Tâche supprimée.',
    },
    'todayTaskDeferred': {
      AppLanguage.fa: 'به فردا موکول شد. ',
      AppLanguage.en: 'Deferred to tomorrow.',
      AppLanguage.ar: 'أُجّلت إلى غدًا.',
      AppLanguage.es: 'Aplazada a mañana.',
      AppLanguage.de: 'Auf morgen verschoben.',
      AppLanguage.fr: 'Reportée à demain.',
    },
    'taskEditorNewSubtitle': {
      AppLanguage.fa: 'یک سنگ تازه روی مسیرت بذار؛ بقیه‌اش با خودته.',
      AppLanguage.en: 'Put a fresh stone on your path; the rest is yours.',
      AppLanguage.ar: 'ضع حجرًا جديدًا على مسارك؛ الباقي عليك.',
      AppLanguage.es: 'Pon una piedra nueva en tu camino; el resto es tuyo.',
      AppLanguage.de: 'Leg einen frischen Stein auf deinen Weg; der Rest gehört dir.',
      AppLanguage.fr: 'Pose une pierre fraîche sur ton chemin ; le reste t\'appartient.',
    },
    'taskEditorEditSubtitle': {
      AppLanguage.fa: 'هر تغییری بدی، همون لحظه روی مسیرت می‌شینه.',
      AppLanguage.en: 'Every change you make lands on your path at once.',
      AppLanguage.ar: 'كل تغيير تجريه يقع على مسارك فورًا.',
      AppLanguage.es: 'Cada cambio que hagas cae en tu camino al instante.',
      AppLanguage.de: 'Jede Änderung landet sofort auf deinem Weg.',
      AppLanguage.fr: 'Chaque changement se pose aussitôt sur ton chemin.',
    },
    'pickDateFirst': {
      AppLanguage.fa: 'اول تاریخ رو انتخاب کن',
      AppLanguage.en: 'Pick a date first',
      AppLanguage.ar: 'اختر التاريخ أولًا',
      AppLanguage.es: 'Elige primero una fecha',
      AppLanguage.de: 'Wähle zuerst ein Datum',
      AppLanguage.fr: 'Choisis d\'abord une date',
    },
    'taskDoneSemantics': {
      AppLanguage.fa: 'انجام شده',
      AppLanguage.en: 'Done',
      AppLanguage.ar: 'منجز',
      AppLanguage.es: 'Hecho',
      AppLanguage.de: 'Erledigt',
      AppLanguage.fr: 'Fait',
    },
    'taskNotDoneSemantics': {
      AppLanguage.fa: 'انجام نشده',
      AppLanguage.en: 'Not done',
      AppLanguage.ar: 'غير منجز',
      AppLanguage.es: 'No hecho',
      AppLanguage.de: 'Nicht erledigt',
      AppLanguage.fr: 'Non fait',
    },
    'defer': {
      AppLanguage.fa: 'تعویق',
      AppLanguage.en: 'Defer',
      AppLanguage.ar: 'تأجيل',
      AppLanguage.es: 'Aplazar',
      AppLanguage.de: 'Verschieben',
      AppLanguage.fr: 'Reporter',
    },
    'untilWord': {
      AppLanguage.fa: 'تا',
      AppLanguage.en: 'to',
      AppLanguage.ar: 'إلى',
      AppLanguage.es: 'a',
      AppLanguage.de: 'bis',
      AppLanguage.fr: 'à',
    },
    'defaultEstimateSuffix': {
      AppLanguage.fa: 'برآورد پیش‌فرض',
      AppLanguage.en: 'default estimate',
      AppLanguage.ar: 'تقدير افتراضي',
      AppLanguage.es: 'estimación predeterminada',
      AppLanguage.de: 'Standardschätzung',
      AppLanguage.fr: 'estimation par défaut',
    },
    'completedSuffix': {
      AppLanguage.fa: 'انجام‌شده',
      AppLanguage.en: 'completed',
      AppLanguage.ar: 'منجز',
      AppLanguage.es: 'completado',
      AppLanguage.de: 'abgeschlossen',
      AppLanguage.fr: 'terminé',
    },
    'freeFocus': {
      AppLanguage.fa: 'تمرکز آزاد',
      AppLanguage.en: 'Free focus',
      AppLanguage.ar: 'تركيز حر',
      AppLanguage.es: 'Enfoque libre',
      AppLanguage.de: 'Freier Fokus',
      AppLanguage.fr: 'Concentration libre',
    },
    'focusWord': {
      AppLanguage.fa: 'تمرکز',
      AppLanguage.en: 'Focus',
      AppLanguage.ar: 'تركيز',
      AppLanguage.es: 'Enfoque',
      AppLanguage.de: 'Fokus',
      AppLanguage.fr: 'Concentration',
    },
    'focusingNow': {
      AppLanguage.fa: 'در حال تمرکز',
      AppLanguage.en: 'Focusing now',
      AppLanguage.ar: 'جارٍ التركيز',
      AppLanguage.es: 'Enfocando ahora',
      AppLanguage.de: 'Fokussiert gerade',
      AppLanguage.fr: 'Concentration en cours',
    },
    'focusSessionWord': {
      AppLanguage.fa: 'جلسهٔ پومودورو',
      AppLanguage.en: 'Pomodoro session',
      AppLanguage.ar: 'جلسة بومودورو',
      AppLanguage.es: 'Sesión de enfoque',
      AppLanguage.de: 'Pomodorositzung',
      AppLanguage.fr: 'Séance Pomodoro',
    },
    'habitReminderWord': {
      AppLanguage.fa: 'یادآور عادت',
      AppLanguage.en: 'Habit reminder',
      AppLanguage.ar: 'تذكير عادة',
      AppLanguage.es: 'Recordatorio de hábito',
      AppLanguage.de: 'Gewohnheitserinnerung',
      AppLanguage.fr: 'Rappel d\'habitude',
    },
    'wateredTodaySuffix': {
      AppLanguage.fa: 'امروز آب خورده',
      AppLanguage.en: 'watered today',
      AppLanguage.ar: 'سُقي اليوم',
      AppLanguage.es: 'regado hoy',
      AppLanguage.de: 'heute gegossen',
      AppLanguage.fr: 'arrosé aujourd\'hui',
    },
    'notWateredYetSuffix': {
      AppLanguage.fa: 'هنوز آب نخورده',
      AppLanguage.en: 'not watered yet',
      AppLanguage.ar: 'لم يُسقَ بعد',
      AppLanguage.es: 'aún no regado',
      AppLanguage.de: 'noch nicht gegossen',
      AppLanguage.fr: 'pas encore arrosé',
    },
    'untimedTitle': {
      AppLanguage.fa: 'بدون ساعت',
      AppLanguage.en: 'Without a time',
      AppLanguage.ar: 'بدون وقت',
      AppLanguage.es: 'Sin hora',
      AppLanguage.de: 'Ohne Uhrzeit',
      AppLanguage.fr: 'Sans heure',
    },
    'untimedHint': {
      AppLanguage.fa: 'این کارها ساعت مشخصی برای امروز ندارن؛ روی هر کدوم بزن تا براش ساعت بذاری.',
      AppLanguage.en: 'These tasks have no set time today; tap any of them to give it a time.',
      AppLanguage.ar: 'هذه المهام بلا وقت محدد اليوم؛ المس أيًا منها لتعيين وقت.',
      AppLanguage.es: 'Estas tareas no tienen hora fija hoy; toca cualquiera para darle una hora.',
      AppLanguage.de: 'Diese Aufgaben haben heute keine feste Zeit; tippe eine an, um ihr eine Zeit zu geben.',
      AppLanguage.fr: 'Ces tâches n\'ont pas d\'heure fixe aujourd\'hui ; touche-en une pour lui donner une heure.',
    },
    'moreUntimedSuffix': {
      AppLanguage.fa: 'کار بدون ساعت دیگه',
      AppLanguage.en: 'more untimed tasks',
      AppLanguage.ar: 'مهام أخرى بلا وقت',
      AppLanguage.es: 'tareas más sin hora',
      AppLanguage.de: 'weitere Aufgaben ohne Uhrzeit',
      AppLanguage.fr: 'tâches sans heure de plus',
    },
    'timelineEmptyClear': {
      AppLanguage.fa: 'امروزت خلوته؛ باغ آرومه. یه ساعت انتخاب کن و یه کار تازه بکار.',
      AppLanguage.en: 'Your today is clear; the garden is calm. Pick an hour and plant a fresh task.',
      AppLanguage.ar: 'يومك خالٍ؛ الحديقة هادئة. اختر ساعة وازرع مهمة جديدة.',
      AppLanguage.es: 'Tu hoy está libre; el jardín está tranquilo. Elige una hora y planta una tarea nueva.',
      AppLanguage.de: 'Dein Heute ist frei; der Garten ist ruhig. Wähle eine Stunde und pflanze eine frische Aufgabe.',
      AppLanguage.fr: 'Ta journée est libre ; le jardin est calme. Choisis une heure et plante une tâche fraîche.',
    },
    'timelineEmptyBlocks': {
      AppLanguage.fa: 'برای امروز بلوک ساعت‌داری نداری؛ فضای خالی روز مال خودته.',
      AppLanguage.en: 'You have no timed blocks today; the day\'s free space is yours.',
      AppLanguage.ar: 'لا كتل مؤقتة لديك اليوم؛ مساحة اليوم الخالية لك.',
      AppLanguage.es: 'No tienes bloques con hora hoy; el espacio libre del día es tuyo.',
      AppLanguage.de: 'Du hast heute keine Zeitblöcke; der freie Raum des Tages gehört dir.',
      AppLanguage.fr: 'Tu n\'as aucun bloc horaire aujourd\'hui ; l\'espace libre du jour t\'appartient.',
    },
    'untimedTaskSemantics': {
      AppLanguage.fa: 'کار بدون ساعت',
      AppLanguage.en: 'Untimed task',
      AppLanguage.ar: 'مهمة بلا وقت',
      AppLanguage.es: 'Tarea sin hora',
      AppLanguage.de: 'Aufgabe ohne Uhrzeit',
      AppLanguage.fr: 'Tâche sans heure',
    },
    'leftFromBefore': {
      AppLanguage.fa: 'از روزهای قبل مونده',
      AppLanguage.en: 'left from previous days',
      AppLanguage.ar: 'باقية من أيام سابقة',
      AppLanguage.es: 'quedan de días anteriores',
      AppLanguage.de: 'von früheren Tagen übrig',
      AppLanguage.fr: 'restent des jours précédents',
    },
    'tapToSetTime': {
      AppLanguage.fa: 'برای گذاشتن ساعت بزن.',
      AppLanguage.en: 'Tap to set a time.',
      AppLanguage.ar: 'المس لتعيين وقت.',
      AppLanguage.es: 'Toca para poner una hora.',
      AppLanguage.de: 'Tippe, um eine Zeit zu setzen.',
      AppLanguage.fr: 'Touche pour mettre une heure.',
    },
    'leftFromBeforeTag': {
      AppLanguage.fa: 'از قبل مونده',
      AppLanguage.en: 'Left from before',
      AppLanguage.ar: 'باقية من قبل',
      AppLanguage.es: 'Queda de antes',
      AppLanguage.de: 'Von früher übrig',
      AppLanguage.fr: 'Reste d\'avant',
    },
    'nowTimeSemantics': {
      AppLanguage.fa: 'الان ساعت',
      AppLanguage.en: 'Now it is',
      AppLanguage.ar: 'الآن الساعة',
      AppLanguage.es: 'Ahora son las',
      AppLanguage.de: 'Jetzt ist es',
      AppLanguage.fr: 'Il est maintenant',
    },
    'nowWord': {
      AppLanguage.fa: 'الان',
      AppLanguage.en: 'Now',
      AppLanguage.ar: 'الآن',
      AppLanguage.es: 'Ahora',
      AppLanguage.de: 'Jetzt',
      AppLanguage.fr: 'Maintenant',
    },
    'freeSpaceFrom': {
      AppLanguage.fa: 'فضای خالی از',
      AppLanguage.en: 'Free space from',
      AppLanguage.ar: 'مساحة خالية من',
      AppLanguage.es: 'Espacio libre de',
      AppLanguage.de: 'Freier Raum von',
      AppLanguage.fr: 'Espace libre de',
    },
    'tapCreateTaskAt': {
      AppLanguage.fa: 'برای ساختن کار ساعت',
      AppLanguage.en: 'Tap to create a task at',
      AppLanguage.ar: 'المس لإنشاء مهمة الساعة',
      AppLanguage.es: 'Toca para crear una tarea a las',
      AppLanguage.de: 'Tippe, um eine Aufgabe zu erstellen um',
      AppLanguage.fr: 'Touche pour créer une tâche à',
    },
    'tapWord': {
      AppLanguage.fa: 'بزن.',
      AppLanguage.en: 'Tap.',
      AppLanguage.ar: 'المس.',
      AppLanguage.es: 'Toca.',
      AppLanguage.de: 'Tippe.',
      AppLanguage.fr: 'Touche.',
    },
    'calmGardenNewTaskAt': {
      AppLanguage.fa: 'فضای آروم باغ • کار تازه ساعت',
      AppLanguage.en: 'Calm garden space • new task at',
      AppLanguage.ar: 'مساحة حديقة هادئة • مهمة جديدة الساعة',
      AppLanguage.es: 'Espacio tranquilo del jardín • tarea nueva a las',
      AppLanguage.de: 'Ruhiger Gartenraum • neue Aufgabe um',
      AppLanguage.fr: 'Espace calme du jardin • nouvelle tâche à',
    },
    'taskWord': {
      AppLanguage.fa: 'کار',
      AppLanguage.en: 'Task',
      AppLanguage.ar: 'مهمة',
      AppLanguage.es: 'Tarea',
      AppLanguage.de: 'Aufgabe',
      AppLanguage.fr: 'Tâche',
    },
    'tapToOpen': {
      AppLanguage.fa: 'برای باز کردن بزن.',
      AppLanguage.en: 'Tap to open.',
      AppLanguage.ar: 'المس للفتح.',
      AppLanguage.es: 'Toca para abrir.',
      AppLanguage.de: 'Tippe zum Öffnen.',
      AppLanguage.fr: 'Touche pour ouvrir.',
    },
    'reminderNone': {
      AppLanguage.fa: 'بدون یادآوری',
      AppLanguage.en: 'No reminder',
      AppLanguage.ar: 'بدون تذكير',
      AppLanguage.es: 'Sin recordatorio',
      AppLanguage.de: 'Keine Erinnerung',
      AppLanguage.fr: 'Sans rappel',
    },
    'minutesBeforeSuffix': {
      AppLanguage.fa: 'دقیقه قبل',
      AppLanguage.en: 'minutes before',
      AppLanguage.ar: 'دقائق قبل',
      AppLanguage.es: 'minutos antes',
      AppLanguage.de: 'Minuten vorher',
      AppLanguage.fr: 'minutes avant',
    },
    'hourBefore': {
      AppLanguage.fa: '۱ ساعت قبل',
      AppLanguage.en: '1 hour before',
      AppLanguage.ar: 'قبل ساعة',
      AppLanguage.es: '1 hora antes',
      AppLanguage.de: '1 Stunde vorher',
      AppLanguage.fr: '1 heure avant',
    },
    'addHabit': {
      AppLanguage.fa: 'عادت جدید ',
      AppLanguage.en: 'New habit',
      AppLanguage.ar: 'عادة جديدة',
      AppLanguage.es: 'Nuevo hábito',
      AppLanguage.de: 'Neue Gewohnheit',
      AppLanguage.fr: 'Nouvelle habitude',
    },
    'navGarden': {
      AppLanguage.fa: 'رشد ',
      AppLanguage.en: 'Growth',
      AppLanguage.ar: 'النمو',
      AppLanguage.es: 'Crecimiento',
      AppLanguage.de: 'Wachstum',
      AppLanguage.fr: 'Croissance',
    },
    'streakSuffix': {
      AppLanguage.fa: 'روز پیاپی ',
      AppLanguage.en: 'days in a row',
      AppLanguage.ar: 'أيام متتالية',
      AppLanguage.es: 'días seguidos',
      AppLanguage.de: 'Tage in Folge',
      AppLanguage.fr: 'jours d\'affilée',
    },
    'todayUndo': {
      AppLanguage.fa: 'بازگردانی ',
      AppLanguage.en: 'Undo',
      AppLanguage.ar: 'تراجع',
      AppLanguage.es: 'Deshacer',
      AppLanguage.de: 'Rückgängig',
      AppLanguage.fr: 'Annuler',
    },
    'daysPerWeekSuffix': {
      AppLanguage.fa: 'روز در هفته ',
      AppLanguage.en: 'days per week',
      AppLanguage.ar: 'أيام في الأسبوع',
      AppLanguage.es: 'días por semana',
      AppLanguage.de: 'Tage pro Woche',
      AppLanguage.fr: 'jours par semaine',
    },
    'doneToday': {
      AppLanguage.fa: 'انجام شد ',
      AppLanguage.en: 'Done',
      AppLanguage.ar: 'تم',
      AppLanguage.es: 'Hecho',
      AppLanguage.de: 'Erledigt',
      AppLanguage.fr: 'Fait',
    },
    'editHabit': {
      AppLanguage.fa: 'ویرایش عادت ',
      AppLanguage.en: 'Edit habit',
      AppLanguage.ar: 'تحرير العادة',
      AppLanguage.es: 'Editar hábito',
      AppLanguage.de: 'Gewohnheit bearbeiten',
      AppLanguage.fr: 'Modifier l\'habitude',
    },
    'habitDeletedMessage': {
      AppLanguage.fa: 'عادت حذف شد. ',
      AppLanguage.en: 'Habit deleted.',
      AppLanguage.ar: 'تم حذف العادة.',
      AppLanguage.es: 'Hábito eliminado.',
      AppLanguage.de: 'Gewohnheit gelöscht.',
      AppLanguage.fr: 'Habitude supprimée.',
    },
    'habitName': {
      AppLanguage.fa: 'نام عادت ',
      AppLanguage.en: 'Habit name',
      AppLanguage.ar: 'اسم العادة',
      AppLanguage.es: 'Nombre del hábito',
      AppLanguage.de: 'Name der Gewohnheit',
      AppLanguage.fr: 'Nom de l\'habitude',
    },
    'habitNameHint': {
      AppLanguage.fa: 'مثلاً ورزش صبحگاهی ',
      AppLanguage.en: 'e.g. morning exercise',
      AppLanguage.ar: 'مثلًا رياضة صباحية',
      AppLanguage.es: 'ej.: ejercicio matutino',
      AppLanguage.de: 'z. B. Morgensport',
      AppLanguage.fr: 'ex. : sport du matin',
    },
    'habits': {
      AppLanguage.fa: 'عادت‌ها ',
      AppLanguage.en: 'Habits',
      AppLanguage.ar: 'العادات',
      AppLanguage.es: 'Hábitos',
      AppLanguage.de: 'Gewohnheiten',
      AppLanguage.fr: 'Habitudes',
    },
    'markDone': {
      AppLanguage.fa: 'ثبت انجام ',
      AppLanguage.en: 'Mark done',
      AppLanguage.ar: 'تسجيل الإنجاز',
      AppLanguage.es: 'Marcar hecho',
      AppLanguage.de: 'Als erledigt markieren',
      AppLanguage.fr: 'Marquer comme fait',
    },
    'noHabitsYet': {
      AppLanguage.fa: 'هنوز عادتی ثبت نشده است. ',
      AppLanguage.en: 'No habit recorded yet.',
      AppLanguage.ar: 'لا عادة مسجلة بعد.',
      AppLanguage.es: 'Aún no hay hábitos registrados.',
      AppLanguage.de: 'Noch keine Gewohnheit erfasst.',
      AppLanguage.fr: 'Aucune habitude enregistrée pour l\'instant.',
    },
    'targetPerWeek': {
      AppLanguage.fa: 'هدف در هفته ',
      AppLanguage.en: 'Weekly target',
      AppLanguage.ar: 'الهدف الأسبوعي',
      AppLanguage.es: 'Objetivo semanal',
      AppLanguage.de: 'Wochenziel',
      AppLanguage.fr: 'Objectif hebdomadaire',
    },
    'undoFailedRetry': {
      AppLanguage.fa: 'برگرداندن انجام نشد؛ دوباره تلاش کن.',
      AppLanguage.en: 'Undo did not work; try again.',
      AppLanguage.ar: 'لم ينجح التراجع؛ حاول مرة أخرى.',
      AppLanguage.es: 'Deshacer no funcionó; inténtalo otra vez.',
      AppLanguage.de: 'Rückgängig fehlgeschlagen; versuch es erneut.',
      AppLanguage.fr: 'Annulation échouée ; réessaie.',
    },
    'plantWateredSatedSuffix': {
      AppLanguage.fa: 'امروز آبیاری شده و سیرابه.',
      AppLanguage.en: 'was watered today and is sated.',
      AppLanguage.ar: 'سُقي اليوم وهو مرتوٍ.',
      AppLanguage.es: 'fue regada hoy y está saciada.',
      AppLanguage.de: 'wurde heute gegossen und ist satt.',
      AppLanguage.fr: 'a été arrosée aujourd\'hui et est rassasiée.',
    },
    'wellDonePrefix': {
      AppLanguage.fa: 'آفرین!',
      AppLanguage.en: 'Well done!',
      AppLanguage.ar: 'أحسنت!',
      AppLanguage.es: '¡Bien hecho!',
      AppLanguage.de: 'Gut gemacht!',
      AppLanguage.fr: 'Bravo !',
    },
    'plantWateredReserveSuffix': {
      AppLanguage.fa: 'آبیاری شد و یک قطره ذخیره گرفتی؛ برای یک روز سخت نگهش می‌داریم.',
      AppLanguage.en: 'was watered and you earned a reserve drop; we keep it for a hard day.',
      AppLanguage.ar: 'سُقي وحصلت على قطرة احتياط؛ نحتفظ بها ليوم صعب.',
      AppLanguage.es: 'fue regada y ganaste una gota de reserva; la guardamos para un día difícil.',
      AppLanguage.de: 'wurde gegossen und du hast einen Reservetropfen erhalten; wir bewahren ihn für einen harten Tag.',
      AppLanguage.fr: 'a été arrosée et tu as gagné une goutte de réserve ; on la garde pour un jour difficile.',
    },
    'plantWateredSuffix': {
      AppLanguage.fa: 'آبیاری شد.',
      AppLanguage.en: 'was watered.',
      AppLanguage.ar: 'سُقي.',
      AppLanguage.es: 'fue regada.',
      AppLanguage.de: 'wurde gegossen.',
      AppLanguage.fr: 'a été arrosée.',
    },
    'wateringSaveFailedRetry': {
      AppLanguage.fa: 'آبیاری ثبت نشد؛ دوباره تلاش کن.',
      AppLanguage.en: 'Watering was not saved; try again.',
      AppLanguage.ar: 'لم يُحفظ السقي؛ حاول مرة أخرى.',
      AppLanguage.es: 'El riego no se guardó; inténtalo otra vez.',
      AppLanguage.de: 'Gießen wurde nicht gespeichert; versuch es erneut.',
      AppLanguage.fr: 'L\'arrosage n\'a pas été enregistré ; réessaie.',
    },
    'plantFreshHabit': {
      AppLanguage.fa: 'کاشتن عادت تازه',
      AppLanguage.en: 'Plant a fresh habit',
      AppLanguage.ar: 'ازرع عادة جديدة',
      AppLanguage.es: 'Planta un hábito nuevo',
      AppLanguage.de: 'Pflanze eine frische Gewohnheit',
      AppLanguage.fr: 'Planter une nouvelle habitude',
    },
    'gardenWaitingFirstSeed': {
      AppLanguage.fa: 'باغت منتظر اولین دانه‌ست',
      AppLanguage.en: 'Your garden waits for its first seed',
      AppLanguage.ar: 'حديقتك تنتظر بذرتها الأولى',
      AppLanguage.es: 'Tu jardín espera su primera semilla',
      AppLanguage.de: 'Dein Garten wartet auf seinen ersten Samen',
      AppLanguage.fr: 'Ton jardin attend sa première graine',
    },
    'pickSmallHabitHint': {
      AppLanguage.fa: 'یک عادت کوچک انتخاب کن؛ یک روز جا بمونی، هیچی نمی‌میره.',
      AppLanguage.en: 'Pick a small habit; miss a day and nothing dies.',
      AppLanguage.ar: 'اختر عادة صغيرة؛ إن فاتك يوم فلن يموت شيء.',
      AppLanguage.es: 'Elige un hábito pequeño; si fallas un día, nada muere.',
      AppLanguage.de: 'Wähle eine kleine Gewohnheit; verpasst du einen Tag, stirbt nichts.',
      AppLanguage.fr: 'Choisis une petite habitude ; manque un jour et rien ne meurt.',
    },
    'plantFirstHabit': {
      AppLanguage.fa: 'کاشتن اولین عادت',
      AppLanguage.en: 'Plant the first habit',
      AppLanguage.ar: 'ازرع العادة الأولى',
      AppLanguage.es: 'Planta el primer hábito',
      AppLanguage.de: 'Pflanze die erste Gewohnheit',
      AppLanguage.fr: 'Planter la première habitude',
    },
    'allSatedGardenCalm': {
      AppLanguage.fa: 'همه سیرابن؛ باغت آرومه',
      AppLanguage.en: 'All are sated; your garden is calm',
      AppLanguage.ar: 'الكل مرتوٍ؛ حديقتك هادئة',
      AppLanguage.es: 'Todas saciadas; tu jardín está tranquilo',
      AppLanguage.de: 'Alle sind satt; dein Garten ist ruhig',
      AppLanguage.fr: 'Toutes rassasiées ; ton jardin est calme',
    },
    'plantsThirstyWaitingSuffix': {
      AppLanguage.fa: 'گیاه تشنه‌ست؛ فقط منتظر توئه و هیچ‌وقت نمی‌میره',
      AppLanguage.en: 'plants are thirsty; only waiting for you and never dying',
      AppLanguage.ar: 'نباتات عطشى؛ تنتظرك فقط ولا تموت أبدًا',
      AppLanguage.es: 'plantas sedientas; solo te esperan y nunca mueren',
      AppLanguage.de: 'Pflanzen sind durstig; warten nur auf dich und sterben nie',
      AppLanguage.fr: 'plantes assoiffées ; elles t\'attendent seulement et ne meurent jamais',
    },
    'plantsWaitingWaterSuffix': {
      AppLanguage.fa: 'گیاه منتظر آبیاری امروزه؛ با یک لمس سیرابش کن',
      AppLanguage.en: 'plants wait for today\'s watering; sate them with one tap',
      AppLanguage.ar: 'نباتات تنتظر سقي اليوم؛ أروِها بلمسة',
      AppLanguage.es: 'plantas esperan el riego de hoy; sacialas con un toque',
      AppLanguage.de: 'Pflanzen warten auf das heutige Gießen; sättige sie mit einem Tippen',
      AppLanguage.fr: 'plantes attendent l\'arrosage du jour ; rassasie-les d\'un toucher',
    },
    'allPlantsSated': {
      AppLanguage.fa: 'همه گیاه‌ها سیرابن',
      AppLanguage.en: 'All plants are sated',
      AppLanguage.ar: 'كل النباتات مرتوية',
      AppLanguage.es: 'Todas las plantas están saciadas',
      AppLanguage.de: 'Alle Pflanzen sind satt',
      AppLanguage.fr: 'Toutes les plantes sont rassasiées',
    },
    'plantsThirstySemanticSuffix': {
      AppLanguage.fa: 'گیاه تشنه‌ست و منتظر توست؛ هیچ‌وقت نمی‌میرد',
      AppLanguage.en: 'plants are thirsty and waiting for you; they never die',
      AppLanguage.ar: 'نباتات عطشى وتنتظرك؛ لا تموت أبدًا',
      AppLanguage.es: 'plantas sedientas y esperándote; nunca mueren',
      AppLanguage.de: 'Pflanzen sind durstig und warten auf dich; sie sterben nie',
      AppLanguage.fr: 'plantes assoiffées et t\'attendant ; elles ne meurent jamais',
    },
    'plantsWaitingSemanticSuffix': {
      AppLanguage.fa: 'گیاه منتظر آبیاری امروز است',
      AppLanguage.en: 'plants wait for today\'s watering',
      AppLanguage.ar: 'نباتات تنتظر سقي اليوم',
      AppLanguage.es: 'plantas esperan el riego de hoy',
      AppLanguage.de: 'Pflanzen warten auf das heutige Gießen',
      AppLanguage.fr: 'plantes attendent l\'arrosage du jour',
    },
    'todayWateredPlantsPrefix': {
      AppLanguage.fa: 'امروز',
      AppLanguage.en: 'Today',
      AppLanguage.ar: 'اليوم',
      AppLanguage.es: 'Hoy',
      AppLanguage.de: 'Heute',
      AppLanguage.fr: 'Aujourd\'hui',
    },
    'plantsWateredSuffix': {
      AppLanguage.fa: 'گیاه آبیاری شده',
      AppLanguage.en: 'plants watered',
      AppLanguage.ar: 'نباتات سُقيت',
      AppLanguage.es: 'plantas regadas',
      AppLanguage.de: 'Pflanzen gegossen',
      AppLanguage.fr: 'plantes arrosées',
    },
    'reserveDropsYouHaveSuffix': {
      AppLanguage.fa: 'قطره ذخیره داری',
      AppLanguage.en: 'reserve drops you have',
      AppLanguage.ar: 'قطرات احتياط لديك',
      AppLanguage.es: 'gotas de reserva tienes',
      AppLanguage.de: 'Reservetropfen hast du',
      AppLanguage.fr: 'gouttes de réserve tu as',
    },
    'gardenWateringProgress': {
      AppLanguage.fa: 'پیشرفت آبیاری امروز باغ',
      AppLanguage.en: 'Garden watering progress today',
      AppLanguage.ar: 'تقدم سقي الحديقة اليوم',
      AppLanguage.es: 'Progreso de riego del jardín hoy',
      AppLanguage.de: 'Gießfortschritt des Gartens heute',
      AppLanguage.fr: 'Progression de l\'arrosage du jardin aujourd\'hui',
    },
    'plantWord': {
      AppLanguage.fa: 'گیاه',
      AppLanguage.en: 'Plant',
      AppLanguage.ar: 'نبات',
      AppLanguage.es: 'Planta',
      AppLanguage.de: 'Pflanze',
      AppLanguage.fr: 'Plante',
    },
    'stageWord': {
      AppLanguage.fa: 'مرحله',
      AppLanguage.en: 'stage',
      AppLanguage.ar: 'مرحلة',
      AppLanguage.es: 'etapa',
      AppLanguage.de: 'Stufe',
      AppLanguage.fr: 'stade',
    },
    'leadingPlant': {
      AppLanguage.fa: 'گیاه پیشتاز تو',
      AppLanguage.en: 'Your leading plant',
      AppLanguage.ar: 'نباتك الرائد',
      AppLanguage.es: 'Tu planta líder',
      AppLanguage.de: 'Deine führende Pflanze',
      AppLanguage.fr: 'Ta plante de tête',
    },
    'yourPlants': {
      AppLanguage.fa: 'گیاه‌های تو',
      AppLanguage.en: 'Your plants',
      AppLanguage.ar: 'نباتاتك',
      AppLanguage.es: 'Tus plantas',
      AppLanguage.de: 'Deine Pflanzen',
      AppLanguage.fr: 'Tes plantes',
    },
    'manageHabits': {
      AppLanguage.fa: 'مدیریت عادت‌ها',
      AppLanguage.en: 'Manage habits',
      AppLanguage.ar: 'إدارة العادات',
      AppLanguage.es: 'Gestionar hábitos',
      AppLanguage.de: 'Gewohnheiten verwalten',
      AppLanguage.fr: 'Gérer les habitudes',
    },
    'wateredTodayShort': {
      AppLanguage.fa: 'امروز آبیاری شد',
      AppLanguage.en: 'Watered today',
      AppLanguage.ar: 'سُقي اليوم',
      AppLanguage.es: 'Regado hoy',
      AppLanguage.de: 'Heute gegossen',
      AppLanguage.fr: 'Arrosé aujourd\'hui',
    },
    'reserveDropKeepingSated': {
      AppLanguage.fa: 'قطره ذخیره سیرابش نگه داشته',
      AppLanguage.en: 'A reserve drop keeps it sated',
      AppLanguage.ar: 'قطرة احتياط تبقيه مرتويًا',
      AppLanguage.es: 'Una gota de reserva lo mantiene saciado',
      AppLanguage.de: 'Ein Reservetropfen hält sie satt',
      AppLanguage.fr: 'Une goutte de réserve la garde rassasiée',
    },
    'thirstyWantsSip': {
      AppLanguage.fa: 'تشنه‌ست؛ یک جرعه می‌خواهد',
      AppLanguage.en: 'Thirsty; wants a sip',
      AppLanguage.ar: 'عطشان؛ يريد جرعة',
      AppLanguage.es: 'Sediento; quiere un sorbo',
      AppLanguage.de: 'Durstig; will einen Schluck',
      AppLanguage.fr: 'Assoiffé ; veut une gorgée',
    },
    'tapToWater': {
      AppLanguage.fa: 'برای آبیاری لمسش کن',
      AppLanguage.en: 'Tap to water',
      AppLanguage.ar: 'المس للسقي',
      AppLanguage.es: 'Toca para regar',
      AppLanguage.de: 'Tippe zum Gießen',
      AppLanguage.fr: 'Touche pour arroser',
    },
    'wateringDaysSuffix': {
      AppLanguage.fa: 'روز آبیاری',
      AppLanguage.en: 'watering days',
      AppLanguage.ar: 'أيام سقي',
      AppLanguage.es: 'días de riego',
      AppLanguage.de: 'Gießtage',
      AppLanguage.fr: 'jours d\'arrosage',
    },
    'reserveDropsSuffix': {
      AppLanguage.fa: 'قطره ذخیره',
      AppLanguage.en: 'reserve drops',
      AppLanguage.ar: 'قطرات احتياط',
      AppLanguage.es: 'gotas de reserva',
      AppLanguage.de: 'Reservetropfen',
      AppLanguage.fr: 'gouttes de réserve',
    },
    'wateredTodayTapUndo': {
      AppLanguage.fa: 'امروز آبیاری شده است؛ برای برگرداندن لمس کن',
      AppLanguage.en: 'Watered today; tap to undo',
      AppLanguage.ar: 'سُقي اليوم؛ المس للتراجع',
      AppLanguage.es: 'Regado hoy; toca para deshacer',
      AppLanguage.de: 'Heute gegossen; tippe zum Rückgängigmachen',
      AppLanguage.fr: 'Arrosé aujourd\'hui ; touche pour annuler',
    },
    'reserveProtectedTapWater': {
      AppLanguage.fa: 'امروز یک قطره ذخیره سیرابش نگه داشته است؛ با آبیاری امروز قطره‌ات سر جایش می‌ماند',
      AppLanguage.en: 'A reserve drop keeps it sated today; watering today keeps your drop in place',
      AppLanguage.ar: 'قطرة احتياط تبقيه مرتويًا اليوم؛ السقي اليوم يبقي قطرتك مكانها',
      AppLanguage.es: 'Una gota de reserva lo mantiene saciado hoy; regar hoy mantiene tu gota en su sitio',
      AppLanguage.de: 'Ein Reservetropfen hält sie heute satt; Gießen heute lässt deinen Tropfen an seinem Platz',
      AppLanguage.fr: 'Une goutte de réserve la garde rassasiée aujourd\'hui ; arroser aujourd\'hui garde ta goutte en place',
    },
    'thirstyNeverDiesTapWater': {
      AppLanguage.fa: 'تشنه است و منتظر توست؛ هیچ‌وقت نمی‌میرد؛ برای آبیاری امروز لمس کن',
      AppLanguage.en: 'Thirsty and waiting for you; it never dies; tap to water today',
      AppLanguage.ar: 'عطشان وينتظرك؛ لا يموت أبدًا؛ المس لسقي اليوم',
      AppLanguage.es: 'Sediento y esperándote; nunca muere; toca para regar hoy',
      AppLanguage.de: 'Durstig und wartet auf dich; sie stirbt nie; tippe für das heutige Gießen',
      AppLanguage.fr: 'Assoiffé et t\'attendant ; elle ne meurt jamais ; touche pour arroser aujourd\'hui',
    },
    'tapWaterToday': {
      AppLanguage.fa: 'برای آبیاری امروز لمس کن',
      AppLanguage.en: 'Tap to water today',
      AppLanguage.ar: 'المس لسقي اليوم',
      AppLanguage.es: 'Toca para regar hoy',
      AppLanguage.de: 'Tippe für das heutige Gießen',
      AppLanguage.fr: 'Touche pour arroser aujourd\'hui',
    },
    'wellDoneWatered': {
      AppLanguage.fa: 'آفرین، آبیاری شد',
      AppLanguage.en: 'Well done, watered',
      AppLanguage.ar: 'أحسنت، تم السقي',
      AppLanguage.es: 'Bien hecho, regado',
      AppLanguage.de: 'Gut gemacht, gegossen',
      AppLanguage.fr: 'Bravo, arrosé',
    },
    'thirstyWord': {
      AppLanguage.fa: 'تشنه',
      AppLanguage.en: 'Thirsty',
      AppLanguage.ar: 'عطشان',
      AppLanguage.es: 'Sediento',
      AppLanguage.de: 'Durstig',
      AppLanguage.fr: 'Assoiffé',
    },
    'wateringDayWord': {
      AppLanguage.fa: 'روز آبیاری',
      AppLanguage.en: 'Watering day',
      AppLanguage.ar: 'يوم سقي',
      AppLanguage.es: 'Día de riego',
      AppLanguage.de: 'Gießtag',
      AppLanguage.fr: 'Jour d\'arrosage',
    },
    'growthCompleteBloomed': {
      AppLanguage.fa: 'رشد کامل؛ گیاه به گل رسیده',
      AppLanguage.en: 'Growth complete; the plant has bloomed',
      AppLanguage.ar: 'اكتمل النمو؛ أزهر النبات',
      AppLanguage.es: 'Crecimiento completo; la planta floreció',
      AppLanguage.de: 'Wachstum abgeschlossen; die Pflanze blüht',
      AppLanguage.fr: 'Croissance terminée ; la plante a fleuri',
    },
    'growthProgressTo': {
      AppLanguage.fa: 'پیشرفت رشد تا',
      AppLanguage.en: 'Growth progress to',
      AppLanguage.ar: 'تقدم النمو إلى',
      AppLanguage.es: 'Progreso de crecimiento hasta',
      AppLanguage.de: 'Wachstumsfortschritt bis',
      AppLanguage.fr: 'Progression de croissance vers',
    },
    'stepsRemainingSuffix': {
      AppLanguage.fa: 'قدم مانده',
      AppLanguage.en: 'steps remaining',
      AppLanguage.ar: 'خطوات متبقية',
      AppLanguage.es: 'pasos restantes',
      AppLanguage.de: 'Schritte übrig',
      AppLanguage.fr: 'pas restants',
    },
    'lessWord': {
      AppLanguage.fa: 'کمتر',
      AppLanguage.en: 'Less',
      AppLanguage.ar: 'أقل',
      AppLanguage.es: 'Menos',
      AppLanguage.de: 'Weniger',
      AppLanguage.fr: 'Moins',
    },
    'moreWord': {
      AppLanguage.fa: 'بیشتر',
      AppLanguage.en: 'More',
      AppLanguage.ar: 'أكثر',
      AppLanguage.es: 'Más',
      AppLanguage.de: 'Mehr',
      AppLanguage.fr: 'Plus',
    },
    'activeHabitFirstSeed': {
      AppLanguage.fa: 'عادت فعال؛ اولین دانه منتظر توئه',
      AppLanguage.en: 'active habits; the first seed waits for you',
      AppLanguage.ar: 'عادات نشطة؛ البذرة الأولى تنتظرك',
      AppLanguage.es: 'hábitos activos; la primera semilla te espera',
      AppLanguage.de: 'aktive Gewohnheiten; der erste Samen wartet auf dich',
      AppLanguage.fr: 'habitudes actives ; la première graine t\'attend',
    },
    'noHabitFirstSeedSemantic': {
      AppLanguage.fa: 'هنوز عادتی نداری؛ اولین دانه منتظر توست',
      AppLanguage.en: 'You have no habit yet; the first seed waits for you',
      AppLanguage.ar: 'لا عادة لديك بعد؛ البذرة الأولى تنتظرك',
      AppLanguage.es: 'Aún no tienes hábitos; la primera semilla te espera',
      AppLanguage.de: 'Du hast noch keine Gewohnheit; der erste Samen wartet auf dich',
      AppLanguage.fr: 'Tu n\'as pas encore d\'habitude ; la première graine t\'attend',
    },
    'plantFirstSeedHint': {
      AppLanguage.fa: 'اولین دانه را بکار تا باغت شروع به رشد کند؛ یک روز جا بمونی، هیچی نمی‌میره.',
      AppLanguage.en: 'Plant the first seed so your garden starts growing; miss a day and nothing dies.',
      AppLanguage.ar: 'ازرع البذرة الأولى لتبدأ حديقتك بالنمو؛ إن فاتك يوم فلن يموت شيء.',
      AppLanguage.es: 'Planta la primera semilla para que tu jardín empiece a crecer; si fallas un día, nada muere.',
      AppLanguage.de: 'Pflanze den ersten Samen, damit dein Garten zu wachsen beginnt; verpasst du einen Tag, stirbt nichts.',
      AppLanguage.fr: 'Plante la première graine pour que ton jardin commence à pousser ; manque un jour et rien ne meurt.',
    },
    'todayHabitsEyebrow': {
      AppLanguage.fa: 'عادت‌های امروز',
      AppLanguage.en: 'Today\'s habits',
      AppLanguage.ar: 'عادات اليوم',
      AppLanguage.es: 'Hábitos de hoy',
      AppLanguage.de: 'Heutige Gewohnheiten',
      AppLanguage.fr: 'Habitudes du jour',
    },
    'allDoneWellDone': {
      AppLanguage.fa: 'همه انجام شدن؛ آفرین به تو',
      AppLanguage.en: 'All done; well done to you',
      AppLanguage.ar: 'الكل منجز؛ أحسنت',
      AppLanguage.es: 'Todo hecho; bien por ti',
      AppLanguage.de: 'Alles erledigt; gut gemacht',
      AppLanguage.fr: 'Tout est fait ; bravo à toi',
    },
    'restWaitingNoRush': {
      AppLanguage.fa: 'بقیه منتظرن؛ عجله‌ای نیست',
      AppLanguage.en: 'The rest are waiting; no rush',
      AppLanguage.ar: 'الباقي ينتظر؛ لا عجلة',
      AppLanguage.es: 'El resto espera; sin prisa',
      AppLanguage.de: 'Der Rest wartet; keine Eile',
      AppLanguage.fr: 'Le reste attend ; pas de hâte',
    },
    'habitsDoneTodaySuffix': {
      AppLanguage.fa: 'عادت انجام شده',
      AppLanguage.en: 'habits done',
      AppLanguage.ar: 'عادات منجزة',
      AppLanguage.es: 'hábitos hechos',
      AppLanguage.de: 'Gewohnheiten erledigt',
      AppLanguage.fr: 'habitudes faites',
    },
    'todayHabitsProgress': {
      AppLanguage.fa: 'پیشرفت عادت‌های امروز',
      AppLanguage.en: 'Today\'s habit progress',
      AppLanguage.ar: 'تقدم عادات اليوم',
      AppLanguage.es: 'Progreso de hábitos de hoy',
      AppLanguage.de: 'Heutiger Gewohnheitsfortschritt',
      AppLanguage.fr: 'Progression des habitudes du jour',
    },
    'thirstyWaitingSuffix': {
      AppLanguage.fa: 'تشنه‌ست و منتظر توئه',
      AppLanguage.en: 'thirsty and waiting for you',
      AppLanguage.ar: 'عطشان وينتظرك',
      AppLanguage.es: 'sediento y esperándote',
      AppLanguage.de: 'durstig und wartet auf dich',
      AppLanguage.fr: 'assoiffé et t\'attendant',
    },
    'weekProgressOf': {
      AppLanguage.fa: 'پیشرفت هفتهٔ',
      AppLanguage.en: 'Week progress of',
      AppLanguage.ar: 'تقدم أسبوع',
      AppLanguage.es: 'Progreso semanal de',
      AppLanguage.de: 'Wochenfortschritt von',
      AppLanguage.fr: 'Progression hebdomadaire de',
    },
    'gardenLevel1': {
      AppLanguage.fa: 'دانه',
      AppLanguage.en: 'Seed',
      AppLanguage.ar: 'بذرة',
      AppLanguage.es: 'Semilla',
      AppLanguage.de: 'Samen',
      AppLanguage.fr: 'Graine',
    },
    'gardenLevel2': {
      AppLanguage.fa: 'جوانه',
      AppLanguage.en: 'Sprout',
      AppLanguage.ar: 'برعم',
      AppLanguage.es: 'Brote',
      AppLanguage.de: 'Keimling',
      AppLanguage.fr: 'Pousse',
    },
    'gardenLevel3': {
      AppLanguage.fa: 'نهال',
      AppLanguage.en: 'Sapling',
      AppLanguage.ar: 'شتلة',
      AppLanguage.es: 'Plantón',
      AppLanguage.de: 'Setzling',
      AppLanguage.fr: 'Jeune plant',
    },
    'gardenLevel4': {
      AppLanguage.fa: 'درختچه',
      AppLanguage.en: 'Shrub',
      AppLanguage.ar: 'شجيرة',
      AppLanguage.es: 'Arbusto',
      AppLanguage.de: 'Strauch',
      AppLanguage.fr: 'Arbuste',
    },
    'gardenLevel5': {
      AppLanguage.fa: 'باغچه',
      AppLanguage.en: 'Small garden',
      AppLanguage.ar: 'حديقة صغيرة',
      AppLanguage.es: 'Jardincito',
      AppLanguage.de: 'Gärtchen',
      AppLanguage.fr: 'Petit jardin',
    },
    'gardenLevel6': {
      AppLanguage.fa: 'باغ',
      AppLanguage.en: 'Garden',
      AppLanguage.ar: 'حديقة',
      AppLanguage.es: 'Jardín',
      AppLanguage.de: 'Garten',
      AppLanguage.fr: 'Jardin',
    },
    'gardenLevel7': {
      AppLanguage.fa: 'باغ پرگل',
      AppLanguage.en: 'Flower garden',
      AppLanguage.ar: 'حديقة مزهرة',
      AppLanguage.es: 'Jardín florido',
      AppLanguage.de: 'Blumengarten',
      AppLanguage.fr: 'Jardin fleuri',
    },
    'gardenLevel8': {
      AppLanguage.fa: 'جنگل',
      AppLanguage.en: 'Forest',
      AppLanguage.ar: 'غابة',
      AppLanguage.es: 'Bosque',
      AppLanguage.de: 'Wald',
      AppLanguage.fr: 'Forêt',
    },
    'gardenLevel9': {
      AppLanguage.fa: 'جنگل کهن',
      AppLanguage.en: 'Ancient forest',
      AppLanguage.ar: 'غابة عتيقة',
      AppLanguage.es: 'Bosque antiguo',
      AppLanguage.de: 'Alter Wald',
      AppLanguage.fr: 'Forêt ancienne',
    },
    'badgeFirstSeedTitle': {
      AppLanguage.fa: 'اولین دانه',
      AppLanguage.en: 'First seed',
      AppLanguage.ar: 'البذرة الأولى',
      AppLanguage.es: 'Primera semilla',
      AppLanguage.de: 'Erster Samen',
      AppLanguage.fr: 'Première graine',
    },
    'badgeFirstSeedDesc': {
      AppLanguage.fa: 'اولین عادتت را در باغ کاشتی؛ همه‌چیز از همین دانه شروع شد.',
      AppLanguage.en: 'You planted your first habit in the garden; everything started from this seed.',
      AppLanguage.ar: 'زرعت عادتك الأولى في الحديقة؛ كل شيء بدأ من هذه البذرة.',
      AppLanguage.es: 'Plantaste tu primer hábito en el jardín; todo empezó con esta semilla.',
      AppLanguage.de: 'Du hast deine erste Gewohnheit im Garten gepflanzt; alles begann mit diesem Samen.',
      AppLanguage.fr: 'Tu as planté ta première habitude dans le jardin ; tout a commencé par cette graine.',
    },
    'badgeFirstSeedUnit': {
      AppLanguage.fa: 'دانه',
      AppLanguage.en: 'seed',
      AppLanguage.ar: 'بذرة',
      AppLanguage.es: 'semilla',
      AppLanguage.de: 'Samen',
      AppLanguage.fr: 'graine',
    },
    'badgeWatering7Title': {
      AppLanguage.fa: 'هفتهٔ سبز',
      AppLanguage.en: 'Green week',
      AppLanguage.ar: 'أسبوع أخضر',
      AppLanguage.es: 'Semana verde',
      AppLanguage.de: 'Grüne Woche',
      AppLanguage.fr: 'Semaine verte',
    },
    'badgeWatering7Desc': {
      AppLanguage.fa: 'هفت روز آبیاری در باغت جمع شد.',
      AppLanguage.en: 'Seven watering days gathered in your garden.',
      AppLanguage.ar: 'تجمعت سبعة أيام سقي في حديقتك.',
      AppLanguage.es: 'Se reunieron siete días de riego en tu jardín.',
      AppLanguage.de: 'Sieben Gießtage haben sich in deinem Garten gesammelt.',
      AppLanguage.fr: 'Sept jours d\'arrosage se sont rassemblés dans ton jardin.',
    },
    'badgeWatering30Title': {
      AppLanguage.fa: 'ماه باغبانی',
      AppLanguage.en: 'Gardening month',
      AppLanguage.ar: 'شهر البستنة',
      AppLanguage.es: 'Mes de jardinería',
      AppLanguage.de: 'Gärtnermonat',
      AppLanguage.fr: 'Mois de jardinage',
    },
    'badgeWatering30Desc': {
      AppLanguage.fa: 'سی روز آبیاری؛ باغت دیگر تو را می‌شناسد.',
      AppLanguage.en: 'Thirty watering days; your garden knows you now.',
      AppLanguage.ar: 'ثلاثون يوم سقي؛ حديقتك تعرفك الآن.',
      AppLanguage.es: 'Treinta días de riego; tu jardín ya te conoce.',
      AppLanguage.de: 'Dreißig Gießtage; dein Garten kennt dich jetzt.',
      AppLanguage.fr: 'Trente jours d\'arrosage ; ton jardin te connaît maintenant.',
    },
    'badgeWatering100Title': {
      AppLanguage.fa: 'باغبان صبور',
      AppLanguage.en: 'Patient gardener',
      AppLanguage.ar: 'بستاني صبور',
      AppLanguage.es: 'Jardinero paciente',
      AppLanguage.de: 'Geduldiger Gärtner',
      AppLanguage.fr: 'Jardinier patient',
    },
    'badgeWatering100Desc': {
      AppLanguage.fa: 'صد روز آبیاری؛ این باغ با صبر تو ساخته شده.',
      AppLanguage.en: 'A hundred watering days; this garden was built with your patience.',
      AppLanguage.ar: 'مئة يوم سقي؛ بُنيت هذه الحديقة بصبرك.',
      AppLanguage.es: 'Cien días de riego; este jardín se hizo con tu paciencia.',
      AppLanguage.de: 'Hundert Gießtage; dieser Garten wurde mit deiner Geduld gebaut.',
      AppLanguage.fr: 'Cent jours d\'arrosage ; ce jardin s\'est construit avec ta patience.',
    },
    'badgeFocusFirstTitle': {
      AppLanguage.fa: 'اولین رود تمرکز',
      AppLanguage.en: 'First focus river',
      AppLanguage.ar: 'أول نهر تركيز',
      AppLanguage.es: 'Primer río de enfoque',
      AppLanguage.de: 'Erster Fokusfluss',
      AppLanguage.fr: 'Première rivière de concentration',
    },
    'badgeFocusFirstDesc': {
      AppLanguage.fa: 'اولین جلسهٔ پومودوروت را به پایان رساندی.',
      AppLanguage.en: 'You finished your first Pomodoro session.',
      AppLanguage.ar: 'أنهيت جلسة بومودوروك الأولى.',
      AppLanguage.es: 'Terminaste tu primera sesión de enfoque.',
      AppLanguage.de: 'Du hast deine erste Pomodorositzung beendet.',
      AppLanguage.fr: 'Tu as terminé ta première séance Pomodoro.',
    },
    'badgeFocusFirstUnit': {
      AppLanguage.fa: 'جلسهٔ پومودورو',
      AppLanguage.en: 'Pomodoro session',
      AppLanguage.ar: 'جلسة بومودورو',
      AppLanguage.es: 'sesión de enfoque',
      AppLanguage.de: 'Pomodorositzung',
      AppLanguage.fr: 'séance Pomodoro',
    },
    'badgeFocus10hTitle': {
      AppLanguage.fa: 'رود آرام',
      AppLanguage.en: 'Calm river',
      AppLanguage.ar: 'نهر هادئ',
      AppLanguage.es: 'Río tranquilo',
      AppLanguage.de: 'Ruhiger Fluss',
      AppLanguage.fr: 'Rivière calme',
    },
    'badgeFocus10hDesc': {
      AppLanguage.fa: 'ده ساعت تمرکز واقعی؛ رودی آرام در باغت جاری است.',
      AppLanguage.en: 'Ten hours of real focus; a calm river flows in your garden.',
      AppLanguage.ar: 'عشر ساعات تركيز حقيقي؛ نهر هادئ يجري في حديقتك.',
      AppLanguage.es: 'Diez horas de enfoque real; un río tranquilo fluye en tu jardín.',
      AppLanguage.de: 'Zehn Stunden echter Fokus; ein ruhiger Fluss fließt in deinem Garten.',
      AppLanguage.fr: 'Dix heures de vraie concentration ; une rivière calme coule dans ton jardin.',
    },
    'badgeFocus10hUnit': {
      AppLanguage.fa: 'دقیقهٔ پومودورو',
      AppLanguage.en: 'Pomodoro minutes',
      AppLanguage.ar: 'دقائق تركيز',
      AppLanguage.es: 'minutos de enfoque',
      AppLanguage.de: 'Fokusminuten',
      AppLanguage.fr: 'minutes de Pomodoro',
    },
    'badgeQuit7Title': {
      AppLanguage.fa: 'هفت روز روشن',
      AppLanguage.en: 'Seven bright days',
      AppLanguage.ar: 'سبعة أيام مشرقة',
      AppLanguage.es: 'Siete días luminosos',
      AppLanguage.de: 'Sieben helle Tage',
      AppLanguage.fr: 'Sept jours lumineux',
    },
    'badgeQuit7Desc': {
      AppLanguage.fa: 'هفت روز پاک در مسیر ترک؛ علف‌های هرز عقب نشستند.',
      AppLanguage.en: 'Seven clean days on the quit path; the weeds stepped back.',
      AppLanguage.ar: 'سبعة أيام نظيفة في مسار الترك؛ تراجعت الأعشاب.',
      AppLanguage.es: 'Siete días limpios en el camino de dejarlo; las malas hierbas retrocedieron.',
      AppLanguage.de: 'Sieben saubere Tage auf dem Aufhörweg; das Unkraut wich zurück.',
      AppLanguage.fr: 'Sept jours propres sur le chemin d\'arrêt ; les mauvaises herbes ont reculé.',
    },
    'badgeQuit30Title': {
      AppLanguage.fa: 'ماه روشن',
      AppLanguage.en: 'Bright month',
      AppLanguage.ar: 'شهر مشرق',
      AppLanguage.es: 'Mes luminoso',
      AppLanguage.de: 'Heller Monat',
      AppLanguage.fr: 'Mois lumineux',
    },
    'badgeQuit30Desc': {
      AppLanguage.fa: 'سی روز پاک؛ یک ماه کامل، روشن و آرام.',
      AppLanguage.en: 'Thirty clean days; a full month, bright and calm.',
      AppLanguage.ar: 'ثلاثون يومًا نظيفًا؛ شهر كامل، مشرق وهادئ.',
      AppLanguage.es: 'Treinta días limpios; un mes entero, luminoso y tranquilo.',
      AppLanguage.de: 'Dreißig saubere Tage; ein ganzer Monat, hell und ruhig.',
      AppLanguage.fr: 'Trente jours propres ; un mois entier, lumineux et calme.',
    },
    'cleanDaysUnit': {
      AppLanguage.fa: 'روز پاک',
      AppLanguage.en: 'clean days',
      AppLanguage.ar: 'أيام نظيفة',
      AppLanguage.es: 'días limpios',
      AppLanguage.de: 'saubere Tage',
      AppLanguage.fr: 'jours propres',
    },
    'badgeLearning7Title': {
      AppLanguage.fa: 'برگ دانایی',
      AppLanguage.en: 'Leaf of wisdom',
      AppLanguage.ar: 'ورقة الحكمة',
      AppLanguage.es: 'Hoja de sabiduría',
      AppLanguage.de: 'Blatt der Weisheit',
      AppLanguage.fr: 'Feuille de sagesse',
    },
    'badgeLearning7Desc': {
      AppLanguage.fa: 'هفت روز پیاپی یادگیری؛ برگ تازه‌ای روی درختت باز شد.',
      AppLanguage.en: 'Seven learning days in a row; a fresh leaf opened on your tree.',
      AppLanguage.ar: 'سبعة أيام تعلم متتالية؛ تفتحت ورقة جديدة على شجرتك.',
      AppLanguage.es: 'Siete días seguidos de aprendizaje; una hoja nueva se abrió en tu árbol.',
      AppLanguage.de: 'Sieben Lerntage in Folge; ein frisches Blatt öffnete sich an deinem Baum.',
      AppLanguage.fr: 'Sept jours d\'apprentissage d\'affilée ; une feuille fraîche s\'est ouverte sur ton arbre.',
    },
    'badgeLearning7Unit': {
      AppLanguage.fa: 'روز یادگیری پیاپی',
      AppLanguage.en: 'learning days in a row',
      AppLanguage.ar: 'أيام تعلم متتالية',
      AppLanguage.es: 'días seguidos de aprendizaje',
      AppLanguage.de: 'Lerntage in Folge',
      AppLanguage.fr: 'jours d\'apprentissage d\'affilée',
    },
    'levelWord': {
      AppLanguage.fa: 'سطح',
      AppLanguage.en: 'Level',
      AppLanguage.ar: 'المستوى',
      AppLanguage.es: 'Nivel',
      AppLanguage.de: 'Stufe',
      AppLanguage.fr: 'Niveau',
    },
    'highestGardenStageSuffix': {
      AppLanguage.fa: 'بالاترین مرحلهٔ باغ',
      AppLanguage.en: 'the garden\'s highest stage',
      AppLanguage.ar: 'أعلى مرحلة في الحديقة',
      AppLanguage.es: 'la etapa más alta del jardín',
      AppLanguage.de: 'die höchste Gartenstufe',
      AppLanguage.fr: 'le stade le plus haut du jardin',
    },
    'growthPointsSuffix': {
      AppLanguage.fa: 'امتیاز رشد',
      AppLanguage.en: 'growth points',
      AppLanguage.ar: 'نقاط نمو',
      AppLanguage.es: 'puntos de crecimiento',
      AppLanguage.de: 'Wachstumspunkte',
      AppLanguage.fr: 'points de croissance',
    },
    'progressToWord': {
      AppLanguage.fa: 'پیشرفت تا',
      AppLanguage.en: 'Progress to',
      AppLanguage.ar: 'التقدم إلى',
      AppLanguage.es: 'Progreso hasta',
      AppLanguage.de: 'Fortschritt bis',
      AppLanguage.fr: 'Progression vers',
    },
    'morePointsSuffix': {
      AppLanguage.fa: 'امتیاز دیگر',
      AppLanguage.en: 'more points',
      AppLanguage.ar: 'نقاط أخرى',
      AppLanguage.es: 'puntos más',
      AppLanguage.de: 'weitere Punkte',
      AppLanguage.fr: 'points de plus',
    },
    'reachedHighestGarden': {
      AppLanguage.fa: 'به بالاترین مرحلهٔ باغ رسیدی؛ امتیاز رشدت همچنان جمع می‌شه.',
      AppLanguage.en: 'You reached the garden\'s highest stage; your growth points keep gathering.',
      AppLanguage.ar: 'بلغت أعلى مرحلة في الحديقة؛ نقاط نموك ما تزال تتجمع.',
      AppLanguage.es: 'Llegaste a la etapa más alta del jardín; tus puntos siguen sumándose.',
      AppLanguage.de: 'Du hast die höchste Gartenstufe erreicht; deine Wachstumspunkte sammeln sich weiter.',
      AppLanguage.fr: 'Tu as atteint le stade le plus haut du jardin ; tes points continuent de s\'accumuler.',
    },
    'pointsToSuffix': {
      AppLanguage.fa: 'امتیاز تا',
      AppLanguage.en: 'points to',
      AppLanguage.ar: 'نقاط إلى',
      AppLanguage.es: 'puntos hasta',
      AppLanguage.de: 'Punkte bis',
      AppLanguage.fr: 'points jusqu\'à',
    },
    'yourGardenLevelPrefix': {
      AppLanguage.fa: 'سطح باغ تو',
      AppLanguage.en: 'Your garden level',
      AppLanguage.ar: 'مستوى حديقتك',
      AppLanguage.es: 'Nivel de tu jardín',
      AppLanguage.de: 'Deine Gartenstufe',
      AppLanguage.fr: 'Niveau de ton jardin',
    },
    'tapSeeBadges': {
      AppLanguage.fa: 'برای دیدن نشان‌ها لمس کن.',
      AppLanguage.en: 'Tap to see the badges.',
      AppLanguage.ar: 'المس لرؤية الشارات.',
      AppLanguage.es: 'Toca para ver las insignias.',
      AppLanguage.de: 'Tippe, um die Abzeichen zu sehen.',
      AppLanguage.fr: 'Touche pour voir les badges.',
    },
    'yourGardenPrefix': {
      AppLanguage.fa: 'باغ تو',
      AppLanguage.en: 'Your garden',
      AppLanguage.ar: 'حديقتك',
      AppLanguage.es: 'Tu jardín',
      AppLanguage.de: 'Dein Garten',
      AppLanguage.fr: 'Ton jardin',
    },
    'wellDoneBadgePrefix': {
      AppLanguage.fa: 'آفرین به تو! نشان',
      AppLanguage.en: 'Well done! You earned the badge',
      AppLanguage.ar: 'أحسنت! حصلت على شارة',
      AppLanguage.es: '¡Bien hecho! Ganaste la insignia',
      AppLanguage.de: 'Gut gemacht! Du hast das Abzeichen',
      AppLanguage.fr: 'Bravo ! Tu as gagné le badge',
    },
    'badgeEarnedSuffix': {
      AppLanguage.fa: 'رو گرفتی.',
      AppLanguage.en: '.',
      AppLanguage.ar: '.',
      AppLanguage.es: '.',
      AppLanguage.de: 'erhalten.',
      AppLanguage.fr: '.',
    },
    'newBadgeEarnedPrefix': {
      AppLanguage.fa: 'نشان تازه گرفتی',
      AppLanguage.en: 'New badge earned',
      AppLanguage.ar: 'شارة جديدة حصلت عليها',
      AppLanguage.es: 'Nueva insignia ganada',
      AppLanguage.de: 'Neues Abzeichen erhalten',
      AppLanguage.fr: 'Nouveau badge gagné',
    },
    'newBadgeCelebration': {
      AppLanguage.fa: 'جشن نشان تازه',
      AppLanguage.en: 'New badge celebration',
      AppLanguage.ar: 'احتفال الشارة الجديدة',
      AppLanguage.es: 'Celebración de nueva insignia',
      AppLanguage.de: 'Feier des neuen Abzeichens',
      AppLanguage.fr: 'Célébration du nouveau badge',
    },
    'newBadgeEarnedExclaim': {
      AppLanguage.fa: 'نشان تازه گرفتی!',
      AppLanguage.en: 'You earned a new badge!',
      AppLanguage.ar: 'حصلت على شارة جديدة!',
      AppLanguage.es: '¡Ganaste una insignia nueva!',
      AppLanguage.de: 'Du hast ein neues Abzeichen!',
      AppLanguage.fr: 'Tu as gagné un nouveau badge !',
    },
    'howNice': {
      AppLanguage.fa: 'چه خوب!',
      AppLanguage.en: 'How nice!',
      AppLanguage.ar: 'ما أجمل!',
      AppLanguage.es: '¡Qué bien!',
      AppLanguage.de: 'Wie schön!',
      AppLanguage.fr: 'Comme c\'est bien !',
    },
    'badgeProgressPrefix': {
      AppLanguage.fa: 'پیشرفت نشان',
      AppLanguage.en: 'Badge progress',
      AppLanguage.ar: 'تقدم الشارة',
      AppLanguage.es: 'Progreso de la insignia',
      AppLanguage.de: 'Abzeichenfortschritt',
      AppLanguage.fr: 'Progression du badge',
    },
    'badgeEarnedWellDone': {
      AppLanguage.fa: 'این نشان را گرفته‌ای؛ آفرین به تو و باغت.',
      AppLanguage.en: 'You have earned this badge; well done to you and your garden.',
      AppLanguage.ar: 'حصلت على هذه الشارة؛ أحسنت لك ولحديقتك.',
      AppLanguage.es: 'Ya ganaste esta insignia; bien por ti y tu jardín.',
      AppLanguage.de: 'Du hast dieses Abzeichen; gut gemacht für dich und deinen Garten.',
      AppLanguage.fr: 'Tu as ce badge ; bravo à toi et à ton jardin.',
    },
    'soFarPrefix': {
      AppLanguage.fa: 'تا اینجا',
      AppLanguage.en: 'So far',
      AppLanguage.ar: 'حتى الآن',
      AppLanguage.es: 'Hasta aquí',
      AppLanguage.de: 'Bisher',
      AppLanguage.fr: 'Jusqu\'ici',
    },
    'smallStepsReach': {
      AppLanguage.fa: 'با قدم‌های کوچک خودت می‌رسی.',
      AppLanguage.en: 'You will get there with your small steps.',
      AppLanguage.ar: 'ستصل بخطواتك الصغيرة.',
      AppLanguage.es: 'Llegarás con tus pasos pequeños.',
      AppLanguage.de: 'Mit deinen kleinen Schritten kommst du an.',
      AppLanguage.fr: 'Tu y arriveras par tes petits pas.',
    },
    'closeWord': {
      AppLanguage.fa: 'بستن',
      AppLanguage.en: 'Close',
      AppLanguage.ar: 'إغلاق',
      AppLanguage.es: 'Cerrar',
      AppLanguage.de: 'Schließen',
      AppLanguage.fr: 'Fermer',
    },
    'gardenLevelLoadFailed': {
      AppLanguage.fa: 'سطح باغت خوانده نشد؛ باغت سر جایش است، دوباره تلاش کن.',
      AppLanguage.en: 'Your garden level could not be read; your garden is in place, try again.',
      AppLanguage.ar: 'تعذرت قراءة مستوى حديقتك؛ حديقتك مكانها، حاول مرة أخرى.',
      AppLanguage.es: 'No se pudo leer el nivel de tu jardín; tu jardín sigue ahí, inténtalo otra vez.',
      AppLanguage.de: 'Deine Gartenstufe konnte nicht gelesen werden; dein Garten ist da, versuch es erneut.',
      AppLanguage.fr: 'Le niveau de ton jardin n\'a pas pu être lu ; ton jardin est là, réessaie.',
    },
    'tryAgainWord': {
      AppLanguage.fa: 'دوباره تلاش کن',
      AppLanguage.en: 'Try again',
      AppLanguage.ar: 'حاول مرة أخرى',
      AppLanguage.es: 'Inténtalo otra vez',
      AppLanguage.de: 'Versuch es erneut',
      AppLanguage.fr: 'Réessaie',
    },
    'growthPointsFromReal': {
      AppLanguage.fa: 'امتیاز رشد از کارهای واقعی خودت ساخته می‌شه و هیچ‌وقت به‌خاطر یک روز جاافتاده کم نمی‌شه:',
      AppLanguage.en: 'Growth points are built from your real actions and never decrease for a missed day:',
      AppLanguage.ar: 'نقاط النمو تُبنى من أعمالك الحقيقية ولا تنقص أبدًا بسبب يوم فائت:',
      AppLanguage.es: 'Los puntos de crecimiento nacen de tus acciones reales y nunca bajan por un día perdido:',
      AppLanguage.de: 'Wachstumspunkte entstehen aus deinen echten Taten und sinken nie wegen eines verpassten Tages:',
      AppLanguage.fr: 'Les points de croissance naissent de tes vraies actions et ne baissent jamais pour un jour manqué :',
    },
    'habitWateringRow': {
      AppLanguage.fa: 'آبیاری عادت‌ها',
      AppLanguage.en: 'Habit watering',
      AppLanguage.ar: 'سقي العادات',
      AppLanguage.es: 'Riego de hábitos',
      AppLanguage.de: 'Gewohnheiten gießen',
      AppLanguage.fr: 'Arrosage des habitudes',
    },
    'doneTasksRow': {
      AppLanguage.fa: 'کارهای انجام‌شده',
      AppLanguage.en: 'Completed tasks',
      AppLanguage.ar: 'مهام منجزة',
      AppLanguage.es: 'Tareas completadas',
      AppLanguage.de: 'Erledigte Aufgaben',
      AppLanguage.fr: 'Tâches terminées',
    },
    'focusMinutesRow': {
      AppLanguage.fa: 'دقیقه‌های تمرکز',
      AppLanguage.en: 'Focus minutes',
      AppLanguage.ar: 'دقائق التركيز',
      AppLanguage.es: 'Minutos de enfoque',
      AppLanguage.de: 'Fokusminuten',
      AppLanguage.fr: 'Minutes de concentration',
    },
    'learningReviewsRow': {
      AppLanguage.fa: 'مرورهای یادگیری',
      AppLanguage.en: 'Learning reviews',
      AppLanguage.ar: 'مراجعات التعلم',
      AppLanguage.es: 'Repasos de aprendizaje',
      AppLanguage.de: 'Lernwiederholungen',
      AppLanguage.fr: 'Révisions d\'apprentissage',
    },
    'achievementStageBonusRow': {
      AppLanguage.fa: 'جایزهٔ مرحله‌های دستاورد',
      AppLanguage.en: 'Achievement stage bonus',
      AppLanguage.ar: 'مكافأة مراحل الإنجاز',
      AppLanguage.es: 'Bonificación de etapas de logros',
      AppLanguage.de: 'Bonus der Erfolgsstufen',
      AppLanguage.fr: 'Bonus des étapes de réussite',
    },
    'pointsSuffix': {
      AppLanguage.fa: 'امتیاز',
      AppLanguage.en: 'points',
      AppLanguage.ar: 'نقاط',
      AppLanguage.es: 'puntos',
      AppLanguage.de: 'Punkte',
      AppLanguage.fr: 'points',
    },
    'gardenBadgesTitle': {
      AppLanguage.fa: 'نشان‌های باغ',
      AppLanguage.en: 'Garden badges',
      AppLanguage.ar: 'شارات الحديقة',
      AppLanguage.es: 'Insignias del jardín',
      AppLanguage.de: 'Gartenabzeichen',
      AppLanguage.fr: 'Badges du jardin',
    },
    'badgesEarnedFreeSuffix': {
      AppLanguage.fa: 'نشان را گرفته‌ای؛ برای همه رایگان‌اند و هیچ‌وقت گرفته نمی‌شن.',
      AppLanguage.en: 'badges earned; they are free for everyone and never taken away.',
      AppLanguage.ar: 'شارات حصلت عليها؛ مجانية للجميع ولا تُسحب أبدًا.',
      AppLanguage.es: 'insignias ganadas; son gratis para todos y nunca se quitan.',
      AppLanguage.de: 'Abzeichen erhalten; sie sind für alle kostenlos und werden nie weggenommen.',
      AppLanguage.fr: 'badges gagnés ; ils sont gratuits pour tous et jamais retirés.',
    },
    'earnedShort': {
      AppLanguage.fa: 'گرفته شد',
      AppLanguage.en: 'Earned',
      AppLanguage.ar: 'تم الحصول',
      AppLanguage.es: 'Ganada',
      AppLanguage.de: 'Erhalten',
      AppLanguage.fr: 'Gagné',
    },
    'badgeWord': {
      AppLanguage.fa: 'نشان',
      AppLanguage.en: 'Badge',
      AppLanguage.ar: 'شارة',
      AppLanguage.es: 'Insignia',
      AppLanguage.de: 'Abzeichen',
      AppLanguage.fr: 'Badge',
    },
    'earnedSemantic': {
      AppLanguage.fa: 'گرفته شده',
      AppLanguage.en: 'earned',
      AppLanguage.ar: 'تم الحصول عليها',
      AppLanguage.es: 'ganada',
      AppLanguage.de: 'erhalten',
      AppLanguage.fr: 'gagné',
    },
    'notEarnedYetProgress': {
      AppLanguage.fa: 'هنوز گرفته نشده؛ پیشرفت',
      AppLanguage.en: 'not earned yet; progress',
      AppLanguage.ar: 'لم تُحصل بعد؛ التقدم',
      AppLanguage.es: 'aún no ganada; progreso',
      AppLanguage.de: 'noch nicht erhalten; Fortschritt',
      AppLanguage.fr: 'pas encore gagné ; progression',
    },
    'addQuit': {
      AppLanguage.fa: 'ترک جدید',
      AppLanguage.en: 'New quit',
      AppLanguage.ar: 'ترك جديد',
      AppLanguage.es: 'Dejar algo nuevo',
      AppLanguage.de: 'Neues Aufhören',
      AppLanguage.fr: 'Nouvel arrêt',
    },
    'editQuit': {
      AppLanguage.fa: 'ویرایش ترک',
      AppLanguage.en: 'Edit quit',
      AppLanguage.ar: 'تحرير الترك',
      AppLanguage.es: 'Editar abandono',
      AppLanguage.de: 'Aufhören bearbeiten',
      AppLanguage.fr: 'Modifier l\'arrêt',
    },
    'noQuits': {
      AppLanguage.fa: 'هنوز ترکی ثبت نشده است.',
      AppLanguage.en: 'No quit recorded yet.',
      AppLanguage.ar: 'لا ترك مسجل بعد.',
      AppLanguage.es: 'Aún no hay abandonos registrados.',
      AppLanguage.de: 'Noch kein Aufhören erfasst.',
      AppLanguage.fr: 'Aucun arrêt enregistré pour l\'instant.',
    },
    'noQuitsHint': {
      AppLanguage.fa: 'از قالب‌های آماده شروع کن یا خودت بساز.',
      AppLanguage.en: 'Start from a ready template or make your own.',
      AppLanguage.ar: 'ابدأ من قالب جاهز أو اصنع قالبك.',
      AppLanguage.es: 'Empieza con una plantilla o crea la tuya.',
      AppLanguage.de: 'Starte mit einer Vorlage oder erstelle deine eigene.',
      AppLanguage.fr: 'Commence par un modèle prêt ou crée le tien.',
    },
    'quitAllMilestones': {
      AppLanguage.fa: 'به همه مایل‌استون‌ها رسیده‌ای.',
      AppLanguage.en: 'You have reached all milestones.',
      AppLanguage.ar: 'بلغت كل المعالم.',
      AppLanguage.es: 'Alcanzaste todos los hitos.',
      AppLanguage.de: 'Du hast alle Meilensteine erreicht.',
      AppLanguage.fr: 'Tu as atteint tous les jalons.',
    },
    'quitAverageMood': {
      AppLanguage.fa: 'میانگین حال قبل از لغزش',
      AppLanguage.en: 'Average mood before slips',
      AppLanguage.ar: 'متوسط المزاج قبل الزلات',
      AppLanguage.es: 'Ánimo medio antes de recaídas',
      AppLanguage.de: 'Durchschnittliche Stimmung vor Ausrutschern',
      AppLanguage.fr: 'Humeur moyenne avant les écarts',
    },
    'quitBestStreak': {
      AppLanguage.fa: 'طولانی‌ترین رکورد',
      AppLanguage.en: 'Longest streak',
      AppLanguage.ar: 'أطول سلسلة',
      AppLanguage.es: 'Racha más larga',
      AppLanguage.de: 'Längste Serie',
      AppLanguage.fr: 'Plus longue série',
    },
    'quitCurrentStreak': {
      AppLanguage.fa: 'رکورد فعلی',
      AppLanguage.en: 'Current streak',
      AppLanguage.ar: 'السلسلة الحالية',
      AppLanguage.es: 'Racha actual',
      AppLanguage.de: 'Aktuelle Serie',
      AppLanguage.fr: 'Série actuelle',
    },
    'quitMoneySaved': {
      AppLanguage.fa: 'پول ذخیره‌شده',
      AppLanguage.en: 'Money saved',
      AppLanguage.ar: 'المال المدخر',
      AppLanguage.es: 'Dinero ahorrado',
      AppLanguage.de: 'Gespartes Geld',
      AppLanguage.fr: 'Argent économisé',
    },
    'quitNextMilestone': {
      AppLanguage.fa: 'مایل‌استون بعدی',
      AppLanguage.en: 'Next milestone',
      AppLanguage.ar: 'المعلم التالي',
      AppLanguage.es: 'Siguiente hito',
      AppLanguage.de: 'Nächster Meilenstein',
      AppLanguage.fr: 'Prochain jalon',
    },
    'quitNightSlips': {
      AppLanguage.fa: 'لغزش‌های شبانه (۲۲ تا ۶ صبح)',
      AppLanguage.en: 'Night slips (10pm to 6am)',
      AppLanguage.ar: 'زلات ليلية (١٠ مساءً إلى ٦ صباحًا)',
      AppLanguage.es: 'Recaídas nocturnas (22 a 6)',
      AppLanguage.de: 'Nächtliche Ausrutscher (22 bis 6 Uhr)',
      AppLanguage.fr: 'Écarts nocturnes (22 h à 6 h)',
    },
    'quitPinEnter': {
      AppLanguage.fa: 'PIN چهاررقمی را وارد کن',
      AppLanguage.en: 'Enter the 4-digit PIN',
      AppLanguage.ar: 'أدخل PIN من ٤ أرقام',
      AppLanguage.es: 'Introduce el PIN de 4 dígitos',
      AppLanguage.de: 'Gib die 4-stellige PIN ein',
      AppLanguage.fr: 'Entre le PIN à 4 chiffres',
    },
    'quitPinLocked': {
      AppLanguage.fa: 'قفل موقت — بعداً دوباره تلاش کن.',
      AppLanguage.en: 'Temporarily locked — try again later.',
      AppLanguage.ar: 'مقفل مؤقتًا — حاول لاحقًا.',
      AppLanguage.es: 'Bloqueado temporalmente; inténtalo luego.',
      AppLanguage.de: 'Vorübergehend gesperrt — versuch es später.',
      AppLanguage.fr: 'Verrouillé temporairement — réessaie plus tard.',
    },
    'quitPinWrong': {
      AppLanguage.fa: 'PIN اشتباه است.',
      AppLanguage.en: 'Wrong PIN.',
      AppLanguage.ar: 'PIN خاطئ.',
      AppLanguage.es: 'PIN incorrecto.',
      AppLanguage.de: 'Falsche PIN.',
      AppLanguage.fr: 'PIN incorrect.',
    },
    'quitScreenLast7': {
      AppLanguage.fa: '۷ روز گذشته',
      AppLanguage.en: 'Last 7 days',
      AppLanguage.ar: 'آخر ٧ أيام',
      AppLanguage.es: 'Últimos 7 días',
      AppLanguage.de: 'Letzte 7 Tage',
      AppLanguage.fr: '7 derniers jours',
    },
    'quitScreenNoLogs': {
      AppLanguage.fa: 'هنوز مصرفی ثبت نشده است.',
      AppLanguage.en: 'No usage recorded yet.',
      AppLanguage.ar: 'لا استخدام مسجل بعد.',
      AppLanguage.es: 'Aún no hay uso registrado.',
      AppLanguage.de: 'Noch keine Nutzung erfasst.',
      AppLanguage.fr: 'Aucune utilisation enregistrée pour l\'instant.',
    },
    'quitScreenNote': {
      AppLanguage.fa: 'ردیابی خودکار در این نسخه نیست؛ هر روز مصرفت را خودت ثبت کن. ردیابی خودکار فقط با اجازه صریح تو در نسخه بعد می‌آید.',
      AppLanguage.en: 'Automatic tracking is not in this version; record your usage yourself each day. Automatic tracking comes only with your explicit permission in a later version.',
      AppLanguage.ar: 'لا تتبع تلقائي في هذه النسخة؛ سجل استخدامك بنفسك كل يوم. التتبع التلقائي يأتي فقط بإذنك الصريح في نسخة لاحقة.',
      AppLanguage.es: 'El seguimiento automático no está en esta versión; registra tu uso cada día. Solo llegará con tu permiso explícito en una versión posterior.',
      AppLanguage.de: 'Automatisches Tracking ist in dieser Version nicht enthalten; erfasse deine Nutzung täglich selbst. Es kommt nur mit deiner ausdrücklichen Erlaubnis in einer späteren Version.',
      AppLanguage.fr: 'Le suivi automatique n\'est pas dans cette version ; enregistre ton utilisation chaque jour. Il ne viendra qu\'avec ta permission explicite dans une version ultérieure.',
    },
    'quitScreenOpensLabel': {
      AppLanguage.fa: 'دفعات باز کردن گوشی',
      AppLanguage.en: 'Phone opens',
      AppLanguage.ar: 'مرات فتح الهاتف',
      AppLanguage.es: 'Aperturas del teléfono',
      AppLanguage.de: 'Handyöffnungen',
      AppLanguage.fr: 'Ouvertures du téléphone',
    },
    'quitScreenPhoneLabel': {
      AppLanguage.fa: 'دقیقه موبایل امروز',
      AppLanguage.en: 'Phone minutes today',
      AppLanguage.ar: 'دقائق الهاتف اليوم',
      AppLanguage.es: 'Minutos de móvil hoy',
      AppLanguage.de: 'Handyminuten heute',
      AppLanguage.fr: 'Minutes de téléphone aujourd\'hui',
    },
    'quitScreenSaved': {
      AppLanguage.fa: 'مصرف امروز ثبت شد.',
      AppLanguage.en: 'Today\'s usage recorded.',
      AppLanguage.ar: 'تم تسجيل استخدام اليوم.',
      AppLanguage.es: 'Uso de hoy registrado.',
      AppLanguage.de: 'Heutige Nutzung erfasst.',
      AppLanguage.fr: 'Utilisation du jour enregistrée.',
    },
    'quitScreenSocialLabel': {
      AppLanguage.fa: 'دقیقه سوشیال‌مدیا امروز',
      AppLanguage.en: 'Social media minutes today',
      AppLanguage.ar: 'دقائق التواصل اليوم',
      AppLanguage.es: 'Minutos de redes hoy',
      AppLanguage.de: 'Social-Media-Minuten heute',
      AppLanguage.fr: 'Minutes de réseaux sociaux aujourd\'hui',
    },
    'quitSectionQuits': {
      AppLanguage.fa: 'ترک‌ها',
      AppLanguage.en: 'Quits',
      AppLanguage.ar: 'الترك',
      AppLanguage.es: 'Abandonos',
      AppLanguage.de: 'Aufhören',
      AppLanguage.fr: 'Arrêts',
    },
    'quitSectionScreen': {
      AppLanguage.fa: 'مصرف صفحه',
      AppLanguage.en: 'Screen use',
      AppLanguage.ar: 'استخدام الشاشة',
      AppLanguage.es: 'Uso de pantalla',
      AppLanguage.de: 'Bildschirmnutzung',
      AppLanguage.fr: 'Utilisation d\'écran',
    },
    'quitSectionStats': {
      AppLanguage.fa: 'آمار',
      AppLanguage.en: 'Stats',
      AppLanguage.ar: 'الإحصاء',
      AppLanguage.es: 'Estadísticas',
      AppLanguage.de: 'Statistik',
      AppLanguage.fr: 'Statistiques',
    },
    'quitSlipsCount': {
      AppLanguage.fa: 'تعداد لغزش‌ها',
      AppLanguage.en: 'Slips count',
      AppLanguage.ar: 'عدد الزلات',
      AppLanguage.es: 'Número de recaídas',
      AppLanguage.de: 'Anzahl der Ausrutscher',
      AppLanguage.fr: 'Nombre d\'écarts',
    },
    'quitStatsEmpty': {
      AppLanguage.fa: 'هنوز داده‌ای برای آمار نیست.',
      AppLanguage.en: 'No data for stats yet.',
      AppLanguage.ar: 'لا بيانات للإحصاء بعد.',
      AppLanguage.es: 'Aún no hay datos para estadísticas.',
      AppLanguage.de: 'Noch keine Daten für Statistik.',
      AppLanguage.fr: 'Pas encore de données pour les statistiques.',
    },
    'quitTimeSaved': {
      AppLanguage.fa: 'زمان ذخیره‌شده',
      AppLanguage.en: 'Time saved',
      AppLanguage.ar: 'الوقت المدخر',
      AppLanguage.es: 'Tiempo ahorrado',
      AppLanguage.de: 'Gesparte Zeit',
      AppLanguage.fr: 'Temps économisé',
    },
    'quitTopTrigger': {
      AppLanguage.fa: 'رایج‌ترین ماشه',
      AppLanguage.en: 'Most common trigger',
      AppLanguage.ar: 'المحفز الأكثر شيوعًا',
      AppLanguage.es: 'Desencadenante más común',
      AppLanguage.de: 'Häufigster Auslöser',
      AppLanguage.fr: 'Déclencheur le plus fréquent',
    },
    'quitTriggerNotEnough': {
      AppLanguage.fa: 'برای تحلیل ماشه حداقل ۳ لغزش ثبت‌شده لازم است. تا اینجا داده کافی نیست.',
      AppLanguage.en: 'Trigger analysis needs at least 3 recorded slips. Not enough data so far.',
      AppLanguage.ar: 'تحليل المحفزات يحتاج ٣ زلات مسجلة على الأقل. البيانات غير كافية حتى الآن.',
      AppLanguage.es: 'El análisis de desencadenantes necesita al menos 3 recaídas registradas. Aún no hay datos suficientes.',
      AppLanguage.de: 'Die Auslöseranalyse braucht mindestens 3 erfasste Ausrutscher. Bisher nicht genug Daten.',
      AppLanguage.fr: 'L\'analyse des déclencheurs demande au moins 3 écarts enregistrés. Pas assez de données pour l\'instant.',
    },
    'quitTriggerSummaryTitle': {
      AppLanguage.fa: 'تحلیل ماشه‌ها',
      AppLanguage.en: 'Trigger analysis',
      AppLanguage.ar: 'تحليل المحفزات',
      AppLanguage.es: 'Análisis de desencadenantes',
      AppLanguage.de: 'Auslöseranalyse',
      AppLanguage.fr: 'Analyse des déclencheurs',
    },
    'quitUrgesCount': {
      AppLanguage.fa: 'وسوسه‌های ردشده',
      AppLanguage.en: 'Urges resisted',
      AppLanguage.ar: 'رغبات تم تجاوزها',
      AppLanguage.es: 'Impulsos resistidos',
      AppLanguage.de: 'Widerstandene Gelüste',
      AppLanguage.fr: 'Envies repoussées',
    },
    'quitAddReward': {
      AppLanguage.fa: 'پاداش جدید',
      AppLanguage.en: 'New reward',
      AppLanguage.ar: 'مكافأة جديدة',
      AppLanguage.es: 'Nueva recompensa',
      AppLanguage.de: 'Neue Belohnung',
      AppLanguage.fr: 'Nouvelle récompense',
    },
    'quitDeletedMessage': {
      AppLanguage.fa: 'ترک حذف شد.',
      AppLanguage.en: 'Quit deleted.',
      AppLanguage.ar: 'تم حذف الترك.',
      AppLanguage.es: 'Abandono eliminado.',
      AppLanguage.de: 'Aufhören gelöscht.',
      AppLanguage.fr: 'Arrêt supprimé.',
    },
    'quitEventsTitle': {
      AppLanguage.fa: 'رویدادها',
      AppLanguage.en: 'Events',
      AppLanguage.ar: 'الأحداث',
      AppLanguage.es: 'Eventos',
      AppLanguage.de: 'Ereignisse',
      AppLanguage.fr: 'Événements',
    },
    'quitMilestones': {
      AppLanguage.fa: 'مایل‌استون‌ها',
      AppLanguage.en: 'Milestones',
      AppLanguage.ar: 'المعالم',
      AppLanguage.es: 'Hitos',
      AppLanguage.de: 'Meilensteine',
      AppLanguage.fr: 'Jalons',
    },
    'quitNoEvents': {
      AppLanguage.fa: 'هنوز رویدادی ثبت نشده است.',
      AppLanguage.en: 'No event recorded yet.',
      AppLanguage.ar: 'لا حدث مسجل بعد.',
      AppLanguage.es: 'Aún no hay eventos registrados.',
      AppLanguage.de: 'Noch kein Ereignis erfasst.',
      AppLanguage.fr: 'Aucun événement enregistré pour l\'instant.',
    },
    'quitNoRewards': {
      AppLanguage.fa: 'هنوز پاداشی تعریف نشده است.',
      AppLanguage.en: 'No reward defined yet.',
      AppLanguage.ar: 'لا مكافأة معرفة بعد.',
      AppLanguage.es: 'Aún no hay recompensas definidas.',
      AppLanguage.de: 'Noch keine Belohnung festgelegt.',
      AppLanguage.fr: 'Aucune récompense définie pour l\'instant.',
    },
    'quitReasonsLabel': {
      AppLanguage.fa: 'دلایل ترک',
      AppLanguage.en: 'Reasons to quit',
      AppLanguage.ar: 'أسباب الترك',
      AppLanguage.es: 'Motivos para dejarlo',
      AppLanguage.de: 'Gründe aufzuhören',
      AppLanguage.fr: 'Raisons d\'arrêter',
    },
    'quitRecordSlip': {
      AppLanguage.fa: 'لغزش را ثبت کن',
      AppLanguage.en: 'Record the slip',
      AppLanguage.ar: 'سجل الزلة',
      AppLanguage.es: 'Registrar la recaída',
      AppLanguage.de: 'Ausrutscher erfassen',
      AppLanguage.fr: 'Enregistrer l\'écart',
    },
    'quitRecordUrge': {
      AppLanguage.fa: 'وسوسه را ثبت کن (پیروزی)',
      AppLanguage.en: 'Record the urge (a win)',
      AppLanguage.ar: 'سجل الرغبة (انتصار)',
      AppLanguage.es: 'Registrar el impulso (una victoria)',
      AppLanguage.de: 'Gelüst erfassen (ein Sieg)',
      AppLanguage.fr: 'Enregistrer l\'envie (une victoire)',
    },
    'quitReplacementChange': {
      AppLanguage.fa: 'تغییر',
      AppLanguage.en: 'Change',
      AppLanguage.ar: 'تغيير',
      AppLanguage.es: 'Cambiar',
      AppLanguage.de: 'Ändern',
      AppLanguage.fr: 'Changer',
    },
    'quitReplacementCheckedIn': {
      AppLanguage.fa: 'ثبت شد — عادت خوب را انجام دادی.',
      AppLanguage.en: 'Recorded — you did the good habit.',
      AppLanguage.ar: 'تم التسجيل — فعلت العادة الجيدة.',
      AppLanguage.es: 'Registrado: hiciste el buen hábito.',
      AppLanguage.de: 'Erfasst — du hast die gute Gewohnheit getan.',
      AppLanguage.fr: 'Enregistré — tu as fait la bonne habitude.',
    },
    'quitReplacementDoIt': {
      AppLanguage.fa: 'انجامش دادم',
      AppLanguage.en: 'I did it',
      AppLanguage.ar: 'فعلتها',
      AppLanguage.es: 'Lo hice',
      AppLanguage.de: 'Ich habe es getan',
      AppLanguage.fr: 'Je l\'ai fait',
    },
    'quitReplacementDoneToday': {
      AppLanguage.fa: 'امروز انجام شد',
      AppLanguage.en: 'Done today',
      AppLanguage.ar: 'تم اليوم',
      AppLanguage.es: 'Hecho hoy',
      AppLanguage.de: 'Heute erledigt',
      AppLanguage.fr: 'Fait aujourd\'hui',
    },
    'quitReplacementLinked': {
      AppLanguage.fa: 'عادت خوب جایگزین شد.',
      AppLanguage.en: 'Replacement good habit linked.',
      AppLanguage.ar: 'تم ربط العادة الجيدة البديلة.',
      AppLanguage.es: 'Buen hábito sustituto vinculado.',
      AppLanguage.de: 'Gute Ersatzgewohnheit verknüpft.',
      AppLanguage.fr: 'Bonne habitude de remplacement liée.',
    },
    'quitReplacementMissing': {
      AppLanguage.fa: 'عادت جایگزین حذف شده است — یکی دیگر انتخاب کن.',
      AppLanguage.en: 'The replacement habit was deleted — pick another.',
      AppLanguage.ar: 'حُذفت العادة البديلة — اختر أخرى.',
      AppLanguage.es: 'El hábito sustituto fue eliminado; elige otro.',
      AppLanguage.de: 'Die Ersatzgewohnheit wurde gelöscht — wähle eine andere.',
      AppLanguage.fr: 'L\'habitude de remplacement a été supprimée — choisis-en une autre.',
    },
    'quitReplacementPick': {
      AppLanguage.fa: 'انتخاب عادت خوب جایگزین',
      AppLanguage.en: 'Pick a replacement good habit',
      AppLanguage.ar: 'اختر عادة جيدة بديلة',
      AppLanguage.es: 'Elegir un buen hábito sustituto',
      AppLanguage.de: 'Gute Ersatzgewohnheit wählen',
      AppLanguage.fr: 'Choisir une bonne habitude de remplacement',
    },
    'quitReplacementStreak': {
      AppLanguage.fa: 'زنجیره',
      AppLanguage.en: 'Streak',
      AppLanguage.ar: 'السلسلة',
      AppLanguage.es: 'Racha',
      AppLanguage.de: 'Serie',
      AppLanguage.fr: 'Série',
    },
    'quitReplacementTitle': {
      AppLanguage.fa: 'عادت خوب جایگزین',
      AppLanguage.en: 'Replacement good habit',
      AppLanguage.ar: 'عادة جيدة بديلة',
      AppLanguage.es: 'Buen hábito sustituto',
      AppLanguage.de: 'Gute Ersatzgewohnheit',
      AppLanguage.fr: 'Bonne habitude de remplacement',
    },
    'quitReplacementUnlink': {
      AppLanguage.fa: 'حذف پیوند',
      AppLanguage.en: 'Remove link',
      AppLanguage.ar: 'إزالة الرابط',
      AppLanguage.es: 'Quitar vínculo',
      AppLanguage.de: 'Verknüpfung entfernen',
      AppLanguage.fr: 'Retirer le lien',
    },
    'quitReplacementUnlinked': {
      AppLanguage.fa: 'پیوند عادت جایگزین حذف شد.',
      AppLanguage.en: 'Replacement habit link removed.',
      AppLanguage.ar: 'أُزيل رابط العادة البديلة.',
      AppLanguage.es: 'Vínculo del hábito sustituto eliminado.',
      AppLanguage.de: 'Verknüpfung der Ersatzgewohnheit entfernt.',
      AppLanguage.fr: 'Lien de l\'habitude de remplacement retiré.',
    },
    'quitReplacementWeek': {
      AppLanguage.fa: 'این هفته',
      AppLanguage.en: 'This week',
      AppLanguage.ar: 'هذا الأسبوع',
      AppLanguage.es: 'Esta semana',
      AppLanguage.de: 'Diese Woche',
      AppLanguage.fr: 'Cette semaine',
    },
    'quitRewardBought': {
      AppLanguage.fa: 'پاداش خریداری شد.',
      AppLanguage.en: 'Reward bought.',
      AppLanguage.ar: 'تم شراء المكافأة.',
      AppLanguage.es: 'Recompensa comprada.',
      AppLanguage.de: 'Belohnung gekauft.',
      AppLanguage.fr: 'Récompense achetée.',
    },
    'quitRewardBuy': {
      AppLanguage.fa: 'خریدم',
      AppLanguage.en: 'I bought it',
      AppLanguage.ar: 'اشتريتها',
      AppLanguage.es: 'La compré',
      AppLanguage.de: 'Ich habe sie gekauft',
      AppLanguage.fr: 'Je l\'ai achetée',
    },
    'quitRewardCostLabel': {
      AppLanguage.fa: 'هزینه (تومان)',
      AppLanguage.en: 'Cost (Toman)',
      AppLanguage.ar: 'التكلفة (تومان)',
      AppLanguage.es: 'Coste (tomanes)',
      AppLanguage.de: 'Kosten (Toman)',
      AppLanguage.fr: 'Coût (tomans)',
    },
    'quitRewardPurchased': {
      AppLanguage.fa: 'خریداری‌شده',
      AppLanguage.en: 'Purchased',
      AppLanguage.ar: 'تم شراؤها',
      AppLanguage.es: 'Comprada',
      AppLanguage.de: 'Gekauft',
      AppLanguage.fr: 'Achetée',
    },
    'quitRewardTitleLabel': {
      AppLanguage.fa: 'عنوان پاداش',
      AppLanguage.en: 'Reward title',
      AppLanguage.ar: 'عنوان المكافأة',
      AppLanguage.es: 'Título de la recompensa',
      AppLanguage.de: 'Titel der Belohnung',
      AppLanguage.fr: 'Titre de la récompense',
    },
    'quitRewardsTitle': {
      AppLanguage.fa: 'پاداش‌ها',
      AppLanguage.en: 'Rewards',
      AppLanguage.ar: 'المكافآت',
      AppLanguage.es: 'Recompensas',
      AppLanguage.de: 'Belohnungen',
      AppLanguage.fr: 'Récompenses',
    },
    'quitSlipEvent': {
      AppLanguage.fa: 'لغزش',
      AppLanguage.en: 'Slip',
      AppLanguage.ar: 'زلة',
      AppLanguage.es: 'Recaída',
      AppLanguage.de: 'Ausrutscher',
      AppLanguage.fr: 'Écart',
    },
    'quitSlipRecorded': {
      AppLanguage.fa: 'لغزش ثبت شد. تاریخچه و رکوردت حفظ شده است.',
      AppLanguage.en: 'Slip recorded. Your history and streak are preserved.',
      AppLanguage.ar: 'تم تسجيل الزلة. تاريخك وسلسلتك محفوظان.',
      AppLanguage.es: 'Recaída registrada. Tu historial y racha se conservan.',
      AppLanguage.de: 'Ausrutscher erfasst. Verlauf und Serie bleiben erhalten.',
      AppLanguage.fr: 'Écart enregistré. Ton historique et ta série sont préservés.',
    },
    'quitTemplateNote': {
      AppLanguage.fa: 'این یک قالب آماده است؛ می‌توانی عنوان، تاریخ شروع و بقیه را ویرایش یا آن را حذف کنی.',
      AppLanguage.en: 'This is a ready template; you can edit the title, start date and the rest, or delete it.',
      AppLanguage.ar: 'هذا قالب جاهز؛ يمكنك تحرير العنوان وتاريخ البدء والباقي أو حذفه.',
      AppLanguage.es: 'Es una plantilla lista; puedes editar el título, la fecha de inicio y el resto, o eliminarla.',
      AppLanguage.de: 'Das ist eine fertige Vorlage; du kannst Titel, Startdatum und Rest bearbeiten oder sie löschen.',
      AppLanguage.fr: 'Ceci est un modèle prêt ; tu peux modifier le titre, la date de début et le reste, ou le supprimer.',
    },
    'quitUrgeButton': {
      AppLanguage.fa: 'وسوسه دارم',
      AppLanguage.en: 'I have an urge',
      AppLanguage.ar: 'لدي رغبة',
      AppLanguage.es: 'Tengo un impulso',
      AppLanguage.de: 'Ich habe ein Gelüst',
      AppLanguage.fr: 'J\'ai une envie',
    },
    'quitUrgeEvent': {
      AppLanguage.fa: 'وسوسه ردشده',
      AppLanguage.en: 'Urge resisted',
      AppLanguage.ar: 'رغبة تم تجاوزها',
      AppLanguage.es: 'Impulso resistido',
      AppLanguage.de: 'Widerstandenes Gelüst',
      AppLanguage.fr: 'Envie repoussée',
    },
    'quitUrgeRecorded': {
      AppLanguage.fa: 'پیروزی ثبت شد — وسوسه را رد کردی.',
      AppLanguage.en: 'Win recorded — you resisted the urge.',
      AppLanguage.ar: 'تم تسجيل الانتصار — تجاوزت الرغبة.',
      AppLanguage.es: 'Victoria registrada: resististe el impulso.',
      AppLanguage.de: 'Sieg erfasst — du hast dem Gelüst widerstanden.',
      AppLanguage.fr: 'Victoire enregistrée — tu as repoussé l\'envie.',
    },
    'openWord': {
      AppLanguage.fa: 'باز کردن',
      AppLanguage.en: 'Open',
      AppLanguage.ar: 'فتح',
      AppLanguage.es: 'Abrir',
      AppLanguage.de: 'Öffnen',
      AppLanguage.fr: 'Ouvrir',
    },
    'longestCurrentStreakEyebrow': {
      AppLanguage.fa: 'طولانی‌ترین رکورد فعلی تو',
      AppLanguage.en: 'Your longest current streak',
      AppLanguage.ar: 'أطول سلسلة حالية لديك',
      AppLanguage.es: 'Tu racha actual más larga',
      AppLanguage.de: 'Deine längste aktuelle Serie',
      AppLanguage.fr: 'Ta plus longue série actuelle',
    },
    'dayUnit': {
      AppLanguage.fa: 'روز',
      AppLanguage.en: 'days',
      AppLanguage.ar: 'أيام',
      AppLanguage.es: 'días',
      AppLanguage.de: 'Tage',
      AppLanguage.fr: 'jours',
    },
    'hourUnit': {
      AppLanguage.fa: 'ساعت',
      AppLanguage.en: 'hours',
      AppLanguage.ar: 'ساعات',
      AppLanguage.es: 'horas',
      AppLanguage.de: 'Stunden',
      AppLanguage.fr: 'heures',
    },
    'minuteUnit': {
      AppLanguage.fa: 'دقیقه',
      AppLanguage.en: 'minutes',
      AppLanguage.ar: 'دقائق',
      AppLanguage.es: 'minutos',
      AppLanguage.de: 'Minuten',
      AppLanguage.fr: 'minutes',
    },
    'secondUnit': {
      AppLanguage.fa: 'ثانیه',
      AppLanguage.en: 'seconds',
      AppLanguage.ar: 'ثوانٍ',
      AppLanguage.es: 'segundos',
      AppLanguage.de: 'Sekunden',
      AppLanguage.fr: 'secondes',
    },
    'cleanGrowingSlipKeepsHistory': {
      AppLanguage.fa: 'پاک و در حال رشد؛ لغزش هم تاریخچه‌ات رو پاک نمی‌کنه',
      AppLanguage.en: 'Clean and growing; even a slip does not erase your history',
      AppLanguage.ar: 'نظيف وينمو؛ حتى الزلة لا تمحو تاريخك',
      AppLanguage.es: 'Limpio y creciendo; ni una recaída borra tu historial',
      AppLanguage.de: 'Sauber und wachsend; selbst ein Ausrutscher löscht deinen Verlauf nicht',
      AppLanguage.fr: 'Propre et en croissance ; même un écart n\'efface pas ton historique',
    },
    'longestStreakIsPrefix': {
      AppLanguage.fa: 'طولانی‌ترین رکورد فعلی تو',
      AppLanguage.en: 'Your longest current streak is',
      AppLanguage.ar: 'أطول سلسلة حالية لديك هي',
      AppLanguage.es: 'Tu racha actual más larga es',
      AppLanguage.de: 'Deine längste aktuelle Serie ist',
      AppLanguage.fr: 'Ta plus longue série actuelle est',
    },
    'isWord': {
      AppLanguage.fa: 'است',
      AppLanguage.en: '',
      AppLanguage.ar: 'هي',
      AppLanguage.es: '',
      AppLanguage.de: 'ist',
      AppLanguage.fr: '',
    },
    'activeQuitsSuffix': {
      AppLanguage.fa: 'ترک فعال',
      AppLanguage.en: 'active quits',
      AppLanguage.ar: 'ترك نشط',
      AppLanguage.es: 'abandonos activos',
      AppLanguage.de: 'aktive Aufhörziele',
      AppLanguage.fr: 'arrêts actifs',
    },
    'cleanDayWord': {
      AppLanguage.fa: 'روز پاک',
      AppLanguage.en: 'clean days',
      AppLanguage.ar: 'أيام نظيفة',
      AppLanguage.es: 'días limpios',
      AppLanguage.de: 'saubere Tage',
      AppLanguage.fr: 'jours propres',
    },
    'readyTemplateTag': {
      AppLanguage.fa: 'قالب آماده',
      AppLanguage.en: 'Ready template',
      AppLanguage.ar: 'قالب جاهز',
      AppLanguage.es: 'Plantilla lista',
      AppLanguage.de: 'Fertige Vorlage',
      AppLanguage.fr: 'Modèle prêt',
    },
    'makeScreenQuitFirst': {
      AppLanguage.fa: 'اول یک ترک از نوع «صفحه» بساز.',
      AppLanguage.en: 'First make a screen-type quit.',
      AppLanguage.ar: 'اصنع أولًا تركًا من نوع الشاشة.',
      AppLanguage.es: 'Primero crea un abandono de tipo pantalla.',
      AppLanguage.de: 'Erstelle zuerst ein Bildschirm-Aufhörziel.',
      AppLanguage.fr: 'Crée d\'abord un arrêt de type écran.',
    },
    'phoneMinutesSummary': {
      AppLanguage.fa: 'دقیقه موبایل',
      AppLanguage.en: 'phone minutes',
      AppLanguage.ar: 'دقائق هاتف',
      AppLanguage.es: 'minutos de móvil',
      AppLanguage.de: 'Handyminuten',
      AppLanguage.fr: 'minutes de téléphone',
    },
    'socialMinutesSummary': {
      AppLanguage.fa: 'دقیقه سوشیال‌مدیا',
      AppLanguage.en: 'social media minutes',
      AppLanguage.ar: 'دقائق تواصل',
      AppLanguage.es: 'minutos de redes',
      AppLanguage.de: 'Social-Media-Minuten',
      AppLanguage.fr: 'minutes de réseaux sociaux',
    },
    'opensSummarySuffix': {
      AppLanguage.fa: 'بار باز کردن',
      AppLanguage.en: 'opens',
      AppLanguage.ar: 'مرات فتح',
      AppLanguage.es: 'aperturas',
      AppLanguage.de: 'Öffnungen',
      AppLanguage.fr: 'ouvertures',
    },
    'recordedDaysSuffix': {
      AppLanguage.fa: 'روز ثبت‌شده',
      AppLanguage.en: 'recorded days',
      AppLanguage.ar: 'أيام مسجلة',
      AppLanguage.es: 'días registrados',
      AppLanguage.de: 'erfasste Tage',
      AppLanguage.fr: 'jours enregistrés',
    },
    'bestStreakNeverTaken': {
      AppLanguage.fa: 'بهترین رکوردت؛ این عدد هیچ‌وقت ازت گرفته نمی‌شه',
      AppLanguage.en: 'Your best streak; this number is never taken from you',
      AppLanguage.ar: 'أفضل سلسلة لديك؛ هذا الرقم لا يُؤخذ منك أبدًا',
      AppLanguage.es: 'Tu mejor racha; este número nunca te lo quitan',
      AppLanguage.de: 'Deine beste Serie; diese Zahl wird dir nie genommen',
      AppLanguage.fr: 'Ta meilleure série ; ce nombre ne t\'est jamais retiré',
    },
    'timesSuffix': {
      AppLanguage.fa: 'بار',
      AppLanguage.en: 'times',
      AppLanguage.ar: 'مرات',
      AppLanguage.es: 'veces',
      AppLanguage.de: 'Mal',
      AppLanguage.fr: 'fois',
    },
    'quitNotFound': {
      AppLanguage.fa: 'این ترک پیدا نشد.',
      AppLanguage.en: 'This quit was not found.',
      AppLanguage.ar: 'لم يُعثر على هذا الترك.',
      AppLanguage.es: 'No se encontró este abandono.',
      AppLanguage.de: 'Dieses Aufhörziel wurde nicht gefunden.',
      AppLanguage.fr: 'Cet arrêt est introuvable.',
    },
    'cleanGrowingStepsCounted': {
      AppLanguage.fa: 'پاک و در حال رشد؛ قدم‌هات این‌جا شمرده می‌شن و از بین نمی‌رن',
      AppLanguage.en: 'Clean and growing; your steps are counted here and never lost',
      AppLanguage.ar: 'نظيف وينمو؛ خطواتك تُعد هنا ولا تضيع أبدًا',
      AppLanguage.es: 'Limpio y creciendo; tus pasos cuentan aquí y nunca se pierden',
      AppLanguage.de: 'Sauber und wachsend; deine Schritte zählen hier und gehen nie verloren',
      AppLanguage.fr: 'Propre et en croissance ; tes pas comptent ici et ne se perdent jamais',
    },
    'triggerWord': {
      AppLanguage.fa: 'ماشه',
      AppLanguage.en: 'Trigger',
      AppLanguage.ar: 'المحفز',
      AppLanguage.es: 'Desencadenante',
      AppLanguage.de: 'Auslöser',
      AppLanguage.fr: 'Déclencheur',
    },
    'lessonWord': {
      AppLanguage.fa: 'درس',
      AppLanguage.en: 'Lesson',
      AppLanguage.ar: 'الدرس',
      AppLanguage.es: 'Lección',
      AppLanguage.de: 'Lektion',
      AppLanguage.fr: 'Leçon',
    },
    'reachedSuffix': {
      AppLanguage.fa: 'رسیده',
      AppLanguage.en: 'reached',
      AppLanguage.ar: 'تم بلوغه',
      AppLanguage.es: 'alcanzado',
      AppLanguage.de: 'erreicht',
      AppLanguage.fr: 'atteint',
    },
    'rewardProgressPrefix': {
      AppLanguage.fa: 'پیشرفت پاداش',
      AppLanguage.en: 'Reward progress',
      AppLanguage.ar: 'تقدم المكافأة',
      AppLanguage.es: 'Progreso de la recompensa',
      AppLanguage.de: 'Belohnungsfortschritt',
      AppLanguage.fr: 'Progression de la récompense',
    },
    'quitCapLabel': {
      AppLanguage.fa: 'سقف روزانه سوشیال‌مدیا (دقیقه)',
      AppLanguage.en: 'Daily social media cap (minutes)',
      AppLanguage.ar: 'الحد اليومي للتواصل (دقائق)',
      AppLanguage.es: 'Límite diario de redes (minutos)',
      AppLanguage.de: 'Tägliches Social-Media-Limit (Minuten)',
      AppLanguage.fr: 'Plafond quotidien des réseaux (minutes)',
    },
    'quitCostHint': {
      AppLanguage.fa: '۰ یعنی بخش پول پنهان می‌ماند',
      AppLanguage.en: '0 hides the money section',
      AppLanguage.ar: '٠ يخفي قسم المال',
      AppLanguage.es: '0 oculta la sección de dinero',
      AppLanguage.de: '0 blendet den Geldbereich aus',
      AppLanguage.fr: '0 masque la section argent',
    },
    'quitCostLabel': {
      AppLanguage.fa: 'هزینه روزانه (تومان)',
      AppLanguage.en: 'Daily cost (Toman)',
      AppLanguage.ar: 'التكلفة اليومية (تومان)',
      AppLanguage.es: 'Coste diario (tomanes)',
      AppLanguage.de: 'Tägliche Kosten (Toman)',
      AppLanguage.fr: 'Coût quotidien (tomans)',
    },
    'quitMinutesHint': {
      AppLanguage.fa: '۰ یعنی بخش زمان پنهان می‌ماند',
      AppLanguage.en: '0 hides the time section',
      AppLanguage.ar: '٠ يخفي قسم الوقت',
      AppLanguage.es: '0 oculta la sección de tiempo',
      AppLanguage.de: '0 blendet den Zeitbereich aus',
      AppLanguage.fr: '0 masque la section temps',
    },
    'quitMinutesLabel': {
      AppLanguage.fa: 'دقیقه روزانه صرف‌شده',
      AppLanguage.en: 'Minutes spent daily',
      AppLanguage.ar: 'الدقائق المستهلكة يوميًا',
      AppLanguage.es: 'Minutos diarios empleados',
      AppLanguage.de: 'Täglich verbrachte Minuten',
      AppLanguage.fr: 'Minutes passées par jour',
    },
    'quitReasonsHint': {
      AppLanguage.fa: 'چرا می‌خواهی ترک کنی؟ (اختیاری)',
      AppLanguage.en: 'Why do you want to quit? (optional)',
      AppLanguage.ar: 'لماذا تريد الترك؟ (اختياري)',
      AppLanguage.es: '¿Por qué quieres dejarlo? (opcional)',
      AppLanguage.de: 'Warum willst du aufhören? (optional)',
      AppLanguage.fr: 'Pourquoi veux-tu arrêter ? (optionnel)',
    },
    'quitReplacementHabitLabel': {
      AppLanguage.fa: 'عادت جایگزین (اختیاری)',
      AppLanguage.en: 'Replacement habit (optional)',
      AppLanguage.ar: 'العادة البديلة (اختياري)',
      AppLanguage.es: 'Hábito sustituto (opcional)',
      AppLanguage.de: 'Ersatzgewohnheit (optional)',
      AppLanguage.fr: 'Habitude de remplacement (optionnel)',
    },
    'quitReplacementNone': {
      AppLanguage.fa: 'بدون جایگزین',
      AppLanguage.en: 'No replacement',
      AppLanguage.ar: 'بدون بديل',
      AppLanguage.es: 'Sin sustituto',
      AppLanguage.de: 'Kein Ersatz',
      AppLanguage.fr: 'Sans remplacement',
    },
    'quitReplacementPathLabel': {
      AppLanguage.fa: 'مسیر یادگیری جایگزین (اختیاری)',
      AppLanguage.en: 'Replacement learning path (optional)',
      AppLanguage.ar: 'مسار التعلم البديل (اختياري)',
      AppLanguage.es: 'Ruta de aprendizaje sustituta (opcional)',
      AppLanguage.de: 'Ersatz-Lernpfad (optional)',
      AppLanguage.fr: 'Parcours d\'apprentissage de remplacement (optionnel)',
    },
    'quitStartLabel': {
      AppLanguage.fa: 'تاریخ شروع پاکی',
      AppLanguage.en: 'Clean start date',
      AppLanguage.ar: 'تاريخ بدء النظافة',
      AppLanguage.es: 'Fecha de inicio limpio',
      AppLanguage.de: 'Startdatum der Sauberkeit',
      AppLanguage.fr: 'Date de début propre',
    },
    'quitTitleHint': {
      AppLanguage.fa: 'مثلاً سیگار',
      AppLanguage.en: 'e.g. cigarettes',
      AppLanguage.ar: 'مثلًا السجائر',
      AppLanguage.es: 'ej.: cigarrillos',
      AppLanguage.de: 'z. B. Zigaretten',
      AppLanguage.fr: 'ex. : cigarettes',
    },
    'quitTitleLabel': {
      AppLanguage.fa: 'نام ترک',
      AppLanguage.en: 'Quit name',
      AppLanguage.ar: 'اسم الترك',
      AppLanguage.es: 'Nombre del abandono',
      AppLanguage.de: 'Name des Aufhörziels',
      AppLanguage.fr: 'Nom de l\'arrêt',
    },
    'quitTypeBehavioral': {
      AppLanguage.fa: 'رفتاری (پورن، قمار، …)',
      AppLanguage.en: 'Behavioral (porn, gambling, …)',
      AppLanguage.ar: 'سلوكي (إباحية، قمار، …)',
      AppLanguage.es: 'Conductual (porno, juego, …)',
      AppLanguage.de: 'Verhalten (Porno, Glücksspiel, …)',
      AppLanguage.fr: 'Comportemental (porno, jeu, …)',
    },
    'quitTypeLabel': {
      AppLanguage.fa: 'نوع ترک',
      AppLanguage.en: 'Quit type',
      AppLanguage.ar: 'نوع الترك',
      AppLanguage.es: 'Tipo de abandono',
      AppLanguage.de: 'Art des Aufhörens',
      AppLanguage.fr: 'Type d\'arrêt',
    },
    'quitTypeScreen': {
      AppLanguage.fa: 'صفحه (موبایل، سوشیال‌مدیا)',
      AppLanguage.en: 'Screen (phone, social media)',
      AppLanguage.ar: 'شاشة (هاتف، تواصل)',
      AppLanguage.es: 'Pantalla (móvil, redes)',
      AppLanguage.de: 'Bildschirm (Handy, Social Media)',
      AppLanguage.fr: 'Écran (téléphone, réseaux)',
    },
    'quitTypeSubstance': {
      AppLanguage.fa: 'ماده (سیگار، الکل، …)',
      AppLanguage.en: 'Substance (cigarettes, alcohol, …)',
      AppLanguage.ar: 'مادة (سجائر، كحول، …)',
      AppLanguage.es: 'Sustancia (cigarrillos, alcohol, …)',
      AppLanguage.de: 'Substanz (Zigaretten, Alkohol, …)',
      AppLanguage.fr: 'Substance (cigarettes, alcool, …)',
    },
    'quitTypeSubstanceShort': {
      AppLanguage.fa: 'ماده',
      AppLanguage.en: 'Substance',
      AppLanguage.ar: 'مادة',
      AppLanguage.es: 'Sustancia',
      AppLanguage.de: 'Substanz',
      AppLanguage.fr: 'Substance',
    },
    'quitTypeBehavioralShort': {
      AppLanguage.fa: 'رفتاری',
      AppLanguage.en: 'Behavioral',
      AppLanguage.ar: 'سلوكي',
      AppLanguage.es: 'Conductual',
      AppLanguage.de: 'Verhalten',
      AppLanguage.fr: 'Comportemental',
    },
    'quitTypeScreenShort': {
      AppLanguage.fa: 'صفحه',
      AppLanguage.en: 'Screen',
      AppLanguage.ar: 'شاشة',
      AppLanguage.es: 'Pantalla',
      AppLanguage.de: 'Bildschirm',
      AppLanguage.fr: 'Écran',
    },
    'quitLessonHint': {
      AppLanguage.fa: 'درس این لغزش را بنویس تا دفعه بعد یادت بماند.',
      AppLanguage.en: 'Write this slip\'s lesson so you remember next time.',
      AppLanguage.ar: 'اكتب درس هذه الزلة لتتذكره المرة القادمة.',
      AppLanguage.es: 'Escribe la lección de esta recaída para recordarla la próxima vez.',
      AppLanguage.de: 'Schreib die Lektion dieses Ausrutschers auf, damit du dich nächstes Mal erinnerst.',
      AppLanguage.fr: 'Écris la leçon de cet écart pour t\'en souvenir la prochaine fois.',
    },
    'quitLessonLabel': {
      AppLanguage.fa: 'این بار چه یاد گرفتم؟',
      AppLanguage.en: 'What did I learn this time?',
      AppLanguage.ar: 'ماذا تعلمت هذه المرة؟',
      AppLanguage.es: '¿Qué aprendí esta vez?',
      AppLanguage.de: 'Was habe ich diesmal gelernt?',
      AppLanguage.fr: 'Qu\'ai-je appris cette fois ?',
    },
    'quitMinutesSpentLabel': {
      AppLanguage.fa: 'دقیقه صرف‌شده (اختیاری)',
      AppLanguage.en: 'Minutes spent (optional)',
      AppLanguage.ar: 'الدقائق المستهلكة (اختياري)',
      AppLanguage.es: 'Minutos empleados (opcional)',
      AppLanguage.de: 'Verbrachte Minuten (optional)',
      AppLanguage.fr: 'Minutes passées (optionnel)',
    },
    'quitMoneySpentLabel': {
      AppLanguage.fa: 'پول صرف‌شده (تومان، اختیاری)',
      AppLanguage.en: 'Money spent (Toman, optional)',
      AppLanguage.ar: 'المال المستهلك (تومان، اختياري)',
      AppLanguage.es: 'Dinero gastado (tomanes, opcional)',
      AppLanguage.de: 'Ausgegebenes Geld (Toman, optional)',
      AppLanguage.fr: 'Argent dépensé (tomans, optionnel)',
    },
    'quitMoodLabel': {
      AppLanguage.fa: 'حالت قبل از لغزش (۱ تا ۵)',
      AppLanguage.en: 'Mood before the slip (1 to 5)',
      AppLanguage.ar: 'المزاج قبل الزلة (١ إلى ٥)',
      AppLanguage.es: 'Ánimo antes de la recaída (1 a 5)',
      AppLanguage.de: 'Stimmung vor dem Ausrutscher (1 bis 5)',
      AppLanguage.fr: 'Humeur avant l\'écart (1 à 5)',
    },
    'quitSlipNote': {
      AppLanguage.fa: 'لغزش بخشی از مسیر است. ثبتش کن، درسش را بگیر، ادامه بده.',
      AppLanguage.en: 'A slip is part of the path. Record it, take its lesson, keep going.',
      AppLanguage.ar: 'الزلة جزء من المسار. سجلها، خذ درسها، تابع.',
      AppLanguage.es: 'Una recaída es parte del camino. Regístrala, toma su lección, sigue.',
      AppLanguage.de: 'Ein Ausrutscher ist Teil des Weges. Erfasse ihn, nimm seine Lektion, mach weiter.',
      AppLanguage.fr: 'Un écart fait partie du chemin. Enregistre-le, prends sa leçon, continue.',
    },
    'quitSlipTitle': {
      AppLanguage.fa: 'ثبت لغزش',
      AppLanguage.en: 'Record slip',
      AppLanguage.ar: 'تسجيل الزلة',
      AppLanguage.es: 'Registrar recaída',
      AppLanguage.de: 'Ausrutscher erfassen',
      AppLanguage.fr: 'Enregistrer l\'écart',
    },
    'quitSlipWhen': {
      AppLanguage.fa: 'زمان لغزش',
      AppLanguage.en: 'Slip time',
      AppLanguage.ar: 'وقت الزلة',
      AppLanguage.es: 'Hora de la recaída',
      AppLanguage.de: 'Zeit des Ausrutschers',
      AppLanguage.fr: 'Heure de l\'écart',
    },
    'quitTriggerLabel': {
      AppLanguage.fa: 'ماشه چه بود؟',
      AppLanguage.en: 'What was the trigger?',
      AppLanguage.ar: 'ما كان المحفز؟',
      AppLanguage.es: '¿Cuál fue el desencadenante?',
      AppLanguage.de: 'Was war der Auslöser?',
      AppLanguage.fr: 'Quel était le déclencheur ?',
    },
    'quitTriggerNoteLabel': {
      AppLanguage.fa: 'توضیح ماشه (اختیاری)',
      AppLanguage.en: 'Trigger note (optional)',
      AppLanguage.ar: 'ملاحظة المحفز (اختياري)',
      AppLanguage.es: 'Nota del desencadenante (opcional)',
      AppLanguage.de: 'Auslösernotiz (optional)',
      AppLanguage.fr: 'Note du déclencheur (optionnel)',
    },
    'notRecorded': {
      AppLanguage.fa: 'ثبت نشده',
      AppLanguage.en: 'Not recorded',
      AppLanguage.ar: 'غير مسجل',
      AppLanguage.es: 'No registrado',
      AppLanguage.de: 'Nicht erfasst',
      AppLanguage.fr: 'Non enregistré',
    },
    'quitUrgeBreathNote': {
      AppLanguage.fa: '۶۰ ثانیه نفس بکش. وسوسه موج است؛ می‌آید و می‌گذرد.',
      AppLanguage.en: 'Breathe for 60 seconds. An urge is a wave; it comes and passes.',
      AppLanguage.ar: 'تنفس ٦٠ ثانية. الرغبة موجة؛ تأتي وتمضي.',
      AppLanguage.es: 'Respira 60 segundos. Un impulso es una ola; viene y pasa.',
      AppLanguage.de: 'Atme 60 Sekunden. Ein Gelüst ist eine Welle; es kommt und geht.',
      AppLanguage.fr: 'Respire 60 secondes. Une envie est une vague ; elle vient et passe.',
    },
    'quitUrgeBreatheIn': {
      AppLanguage.fa: 'دم',
      AppLanguage.en: 'Breathe in',
      AppLanguage.ar: 'شهيق',
      AppLanguage.es: 'Inhala',
      AppLanguage.de: 'Einatmen',
      AppLanguage.fr: 'Inspire',
    },
    'quitUrgeBreatheOut': {
      AppLanguage.fa: 'بازدم',
      AppLanguage.en: 'Breathe out',
      AppLanguage.ar: 'زفير',
      AppLanguage.es: 'Exhala',
      AppLanguage.de: 'Ausatmen',
      AppLanguage.fr: 'Expire',
    },
    'quitUrgeDoInstead': {
      AppLanguage.fa: 'به‌جاش این را انجام بده',
      AppLanguage.en: 'Do this instead',
      AppLanguage.ar: 'افعل هذا بدلًا',
      AppLanguage.es: 'Haz esto en su lugar',
      AppLanguage.de: 'Tu stattdessen das',
      AppLanguage.fr: 'Fais ceci à la place',
    },
    'quitUrgeHold': {
      AppLanguage.fa: 'نگه دار',
      AppLanguage.en: 'Hold',
      AppLanguage.ar: 'احبس',
      AppLanguage.es: 'Mantén',
      AppLanguage.de: 'Halten',
      AppLanguage.fr: 'Retiens',
    },
    'quitUrgePageTitle': {
      AppLanguage.fa: 'وسوسه دارم',
      AppLanguage.en: 'I have an urge',
      AppLanguage.ar: 'لدي رغبة',
      AppLanguage.es: 'Tengo un impulso',
      AppLanguage.de: 'Ich habe ein Gelüst',
      AppLanguage.fr: 'J\'ai une envie',
    },
    'quitUrgePassed': {
      AppLanguage.fa: 'وسوسه گذشت — ثبت پیروزی',
      AppLanguage.en: 'Urge passed — record the win',
      AppLanguage.ar: 'مضت الرغبة — سجل الانتصار',
      AppLanguage.es: 'El impulso pasó: registrar la victoria',
      AppLanguage.de: 'Gelüst vorbei — Sieg erfassen',
      AppLanguage.fr: 'L\'envie est passée — enregistrer la victoire',
    },
    'quitUrgeStillHere': {
      AppLanguage.fa: 'هنوز وسوسه دارم',
      AppLanguage.en: 'I still have an urge',
      AppLanguage.ar: 'ما تزال لدي رغبة',
      AppLanguage.es: 'Aún tengo un impulso',
      AppLanguage.de: 'Ich habe noch ein Gelüst',
      AppLanguage.fr: 'J\'ai encore une envie',
    },
    'sixtySecondsPassed': {
      AppLanguage.fa: 'شصت ثانیه گذشت',
      AppLanguage.en: 'Sixty seconds passed',
      AppLanguage.ar: 'مضت ستون ثانية',
      AppLanguage.es: 'Pasaron sesenta segundos',
      AppLanguage.de: 'Sechzig Sekunden vorbei',
      AppLanguage.fr: 'Soixante secondes passées',
    },
    'secondsLeftBreathe': {
      AppLanguage.fa: 'ثانیه مانده؛ با گیاهت نفس بکش، وسوسه موج است و می‌گذرد',
      AppLanguage.en: 'seconds left; breathe with your plant, an urge is a wave and passes',
      AppLanguage.ar: 'ثوانٍ متبقية؛ تنفس مع نباتك، الرغبة موجة وتمضي',
      AppLanguage.es: 'segundos restantes; respira con tu planta, un impulso es una ola y pasa',
      AppLanguage.de: 'Sekunden übrig; atme mit deiner Pflanze, ein Gelüst ist eine Welle und geht vorbei',
      AppLanguage.fr: 'secondes restantes ; respire avec ta plante, une envie est une vague et passe',
    },
    'secondsLeftSuffix': {
      AppLanguage.fa: 'ثانیه مانده',
      AppLanguage.en: 'seconds left',
      AppLanguage.ar: 'ثوانٍ متبقية',
      AppLanguage.es: 'segundos restantes',
      AppLanguage.de: 'Sekunden übrig',
      AppLanguage.fr: 'secondes restantes',
    },
    'breathingExerciseProgress': {
      AppLanguage.fa: 'پیشرفت تمرین تنفس',
      AppLanguage.en: 'Breathing exercise progress',
      AppLanguage.ar: 'تقدم تمرين التنفس',
      AppLanguage.es: 'Progreso del ejercicio de respiración',
      AppLanguage.de: 'Fortschritt der Atemübung',
      AppLanguage.fr: 'Progression de l\'exercice de respiration',
    },
    'doInsteadPrefix': {
      AppLanguage.fa: 'به‌جاش',
      AppLanguage.en: 'Instead do',
      AppLanguage.ar: 'بدلًا افعل',
      AppLanguage.es: 'En su lugar haz',
      AppLanguage.de: 'Tu stattdessen',
      AppLanguage.fr: 'À la place, fais',
    },
    'doInsteadSuffix': {
      AppLanguage.fa: 'را انجام بده',
      AppLanguage.en: '',
      AppLanguage.ar: '',
      AppLanguage.es: '',
      AppLanguage.de: '',
      AppLanguage.fr: '',
    },
    'quitPinConfirm': {
      AppLanguage.fa: 'تکرار PIN جدید',
      AppLanguage.en: 'Repeat the new PIN',
      AppLanguage.ar: 'كرر PIN الجديد',
      AppLanguage.es: 'Repite el PIN nuevo',
      AppLanguage.de: 'Neue PIN wiederholen',
      AppLanguage.fr: 'Répète le nouveau PIN',
    },
    'quitPinMismatch': {
      AppLanguage.fa: 'دو PIN یکی نیستند.',
      AppLanguage.en: 'The two PINs do not match.',
      AppLanguage.ar: 'رقما PIN غير متطابقين.',
      AppLanguage.es: 'Los dos PIN no coinciden.',
      AppLanguage.de: 'Die beiden PINs stimmen nicht überein.',
      AppLanguage.fr: 'Les deux PIN ne correspondent pas.',
    },
    'quitPinNew': {
      AppLanguage.fa: 'PIN جدید (۴ رقم)',
      AppLanguage.en: 'New PIN (4 digits)',
      AppLanguage.ar: 'PIN جديد (٤ أرقام)',
      AppLanguage.es: 'PIN nuevo (4 dígitos)',
      AppLanguage.de: 'Neue PIN (4 Ziffern)',
      AppLanguage.fr: 'Nouveau PIN (4 chiffres)',
    },
    'quitPinRemoved': {
      AppLanguage.fa: 'PIN حذف شد.',
      AppLanguage.en: 'PIN removed.',
      AppLanguage.ar: 'تم حذف PIN.',
      AppLanguage.es: 'PIN eliminado.',
      AppLanguage.de: 'PIN entfernt.',
      AppLanguage.fr: 'PIN supprimé.',
    },
    'quitPinSetDone': {
      AppLanguage.fa: 'PIN تنظیم شد.',
      AppLanguage.en: 'PIN set.',
      AppLanguage.ar: 'تم تعيين PIN.',
      AppLanguage.es: 'PIN establecido.',
      AppLanguage.de: 'PIN gesetzt.',
      AppLanguage.fr: 'PIN défini.',
    },
    'quitReplacementCatalogTitle': {
      AppLanguage.fa: 'از کاتالوگ عادت‌های خوب',
      AppLanguage.en: 'From the good-habits catalog',
      AppLanguage.ar: 'من كتالوج العادات الجيدة',
      AppLanguage.es: 'Del catálogo de buenos hábitos',
      AppLanguage.de: 'Aus dem Katalog guter Gewohnheiten',
      AppLanguage.fr: 'Du catalogue des bonnes habitudes',
    },
    'quitReplacementCustomHint': {
      AppLanguage.fa: 'مثلاً: شنا کردن',
      AppLanguage.en: 'e.g. swimming',
      AppLanguage.ar: 'مثلًا: السباحة',
      AppLanguage.es: 'ej.: nadar',
      AppLanguage.de: 'z. B. Schwimmen',
      AppLanguage.fr: 'ex. : nager',
    },
    'quitReplacementCustomTitle': {
      AppLanguage.fa: 'عادت خوب خودم',
      AppLanguage.en: 'My own good habit',
      AppLanguage.ar: 'عادتي الجيدة',
      AppLanguage.es: 'Mi propio buen hábito',
      AppLanguage.de: 'Meine eigene gute Gewohnheit',
      AppLanguage.fr: 'Ma propre bonne habitude',
    },
    'quitReplacementMyHabitsTitle': {
      AppLanguage.fa: 'عادت‌های من',
      AppLanguage.en: 'My habits',
      AppLanguage.ar: 'عاداتي',
      AppLanguage.es: 'Mis hábitos',
      AppLanguage.de: 'Meine Gewohnheiten',
      AppLanguage.fr: 'Mes habitudes',
    },
    'quitReplacementNoHabits': {
      AppLanguage.fa: 'هنوز عادت مثبتی نداری — از کاتالوگ انتخاب کن یا خودت بساز.',
      AppLanguage.en: 'You have no positive habit yet — pick from the catalog or make your own.',
      AppLanguage.ar: 'لا عادة إيجابية لديك بعد — اختر من الكتالوج أو اصنع عادتك.',
      AppLanguage.es: 'Aún no tienes un hábito positivo: elige del catálogo o crea el tuyo.',
      AppLanguage.de: 'Du hast noch keine positive Gewohnheit — wähle aus dem Katalog oder erstelle deine eigene.',
      AppLanguage.fr: 'Tu n\'as pas encore d\'habitude positive — choisis dans le catalogue ou crée la tienne.',
    },
    'quitReplacementTargetLabel': {
      AppLanguage.fa: 'هدف در هفته (روز)',
      AppLanguage.en: 'Weekly target (days)',
      AppLanguage.ar: 'الهدف الأسبوعي (أيام)',
      AppLanguage.es: 'Objetivo semanal (días)',
      AppLanguage.de: 'Wochenziel (Tage)',
      AppLanguage.fr: 'Objectif hebdomadaire (jours)',
    },
    'selectedSuffix': {
      AppLanguage.fa: 'انتخاب‌شده',
      AppLanguage.en: 'selected',
      AppLanguage.ar: 'مختار',
      AppLanguage.es: 'seleccionado',
      AppLanguage.de: 'ausgewählt',
      AppLanguage.fr: 'sélectionné',
    },
    'triggerStress': {
      AppLanguage.fa: 'استرس',
      AppLanguage.en: 'Stress',
      AppLanguage.ar: 'توتر',
      AppLanguage.es: 'Estrés',
      AppLanguage.de: 'Stress',
      AppLanguage.fr: 'Stress',
    },
    'triggerLoneliness': {
      AppLanguage.fa: 'تنهایی',
      AppLanguage.en: 'Loneliness',
      AppLanguage.ar: 'وحدة',
      AppLanguage.es: 'Soledad',
      AppLanguage.de: 'Einsamkeit',
      AppLanguage.fr: 'Solitude',
    },
    'triggerBoredom': {
      AppLanguage.fa: 'بی‌حوصلگی',
      AppLanguage.en: 'Boredom',
      AppLanguage.ar: 'ملل',
      AppLanguage.es: 'Aburrimiento',
      AppLanguage.de: 'Langeweile',
      AppLanguage.fr: 'Ennui',
    },
    'triggerTiredness': {
      AppLanguage.fa: 'خستگی',
      AppLanguage.en: 'Tiredness',
      AppLanguage.ar: 'تعب',
      AppLanguage.es: 'Cansancio',
      AppLanguage.de: 'Müdigkeit',
      AppLanguage.fr: 'Fatigue',
    },
    'triggerNightInsomnia': {
      AppLanguage.fa: 'شب/بی‌خوابی',
      AppLanguage.en: 'Night/insomnia',
      AppLanguage.ar: 'ليل/أرق',
      AppLanguage.es: 'Noche/insomnio',
      AppLanguage.de: 'Nacht/Schlaflosigkeit',
      AppLanguage.fr: 'Nuit/insomnie',
    },
    'triggerSeeingCue': {
      AppLanguage.fa: 'دیدن محرک',
      AppLanguage.en: 'Seeing a cue',
      AppLanguage.ar: 'رؤية محفز',
      AppLanguage.es: 'Ver un estímulo',
      AppLanguage.de: 'Einen Reiz sehen',
      AppLanguage.fr: 'Voir un stimulus',
    },
    'triggerFriendsGathering': {
      AppLanguage.fa: 'جمع دوستان',
      AppLanguage.en: 'Friends gathering',
      AppLanguage.ar: 'تجمع الأصدقاء',
      AppLanguage.es: 'Reunión de amigos',
      AppLanguage.de: 'Freundeskreis',
      AppLanguage.fr: 'Réunion d\'amis',
    },
    'triggerOther': {
      AppLanguage.fa: 'دیگر',
      AppLanguage.en: 'Other',
      AppLanguage.ar: 'أخرى',
      AppLanguage.es: 'Otro',
      AppLanguage.de: 'Anderes',
      AppLanguage.fr: 'Autre',
    },
    'monthUnit': {
      AppLanguage.fa: 'ماه',
      AppLanguage.en: 'months',
      AppLanguage.ar: 'أشهر',
      AppLanguage.es: 'meses',
      AppLanguage.de: 'Monate',
      AppLanguage.fr: 'mois',
    },
    'yearUnit': {
      AppLanguage.fa: 'سال',
      AppLanguage.en: 'years',
      AppLanguage.ar: 'سنوات',
      AppLanguage.es: 'años',
      AppLanguage.de: 'Jahre',
      AppLanguage.fr: 'ans',
    },
    'unlockThemeGardenTitle': {
      AppLanguage.fa: 'جشن باغ',
      AppLanguage.en: 'Garden celebration',
      AppLanguage.ar: 'احتفال الحديقة',
      AppLanguage.es: 'Celebración del jardín',
      AppLanguage.de: 'Gartenfeier',
      AppLanguage.fr: 'Célébration du jardin',
    },
    'unlockThemeGardenDesc': {
      AppLanguage.fa: 'تم همیشگی جشن نشانت؛ از اول مال توئه.',
      AppLanguage.en: 'Your badge celebration\'s classic theme; yours from the start.',
      AppLanguage.ar: 'سمة احتفال شاراتك الدائمة؛ لك من البداية.',
      AppLanguage.es: 'El tema clásico de tu celebración; tuyo desde el inicio.',
      AppLanguage.de: 'Das klassische Thema deiner Abzeichenfeier; von Anfang an deins.',
      AppLanguage.fr: 'Le thème classique de ta célébration ; à toi dès le début.',
    },
    'unlockThemeSunriseTitle': {
      AppLanguage.fa: 'جشن طلوع',
      AppLanguage.en: 'Sunrise celebration',
      AppLanguage.ar: 'احتفال الشروق',
      AppLanguage.es: 'Celebración del amanecer',
      AppLanguage.de: 'Sonnenaufgangsfeier',
      AppLanguage.fr: 'Célébration du lever du soleil',
    },
    'unlockThemeSunriseDesc': {
      AppLanguage.fa: 'با تموم کردن ۱۰ کار باز می‌شه؛ جشنت رنگ طلوع می‌گیره.',
      AppLanguage.en: 'Unlocks by finishing 10 tasks; your celebration takes sunrise colors.',
      AppLanguage.ar: 'يُفتح بإنهاء ١٠ مهام؛ احتفالك يأخذ ألوان الشروق.',
      AppLanguage.es: 'Se desbloquea al terminar 10 tareas; tu celebración toma colores del amanecer.',
      AppLanguage.de: 'Wird durch 10 erledigte Aufgaben frei; deine Feier bekommt Sonnenaufgangsfarben.',
      AppLanguage.fr: 'Se débloque en terminant 10 tâches ; ta célébration prend les couleurs du lever du soleil.',
    },
    'unlockThemeNightTitle': {
      AppLanguage.fa: 'جشن شب باغ',
      AppLanguage.en: 'Garden night celebration',
      AppLanguage.ar: 'احتفال ليل الحديقة',
      AppLanguage.es: 'Celebración nocturna del jardín',
      AppLanguage.de: 'Gartennachtfeier',
      AppLanguage.fr: 'Célébration de nuit au jardin',
    },
    'unlockThemeNightDesc': {
      AppLanguage.fa: 'با ۵ ساعت تمرکز باز می‌شه؛ جشن زیر نور ماه.',
      AppLanguage.en: 'Unlocks with 5 focus hours; a celebration under moonlight.',
      AppLanguage.ar: 'يُفتح بخمس ساعات تركيز؛ احتفال تحت ضوء القمر.',
      AppLanguage.es: 'Se desbloquea con 5 horas de enfoque; celebración bajo la luna.',
      AppLanguage.de: 'Wird mit 5 Fokusstunden frei; Feier im Mondlicht.',
      AppLanguage.fr: 'Se débloque avec 5 heures de concentration ; célébration au clair de lune.',
    },
    'unlockThemeBloomTitle': {
      AppLanguage.fa: 'جشن شکوفه',
      AppLanguage.en: 'Bloom celebration',
      AppLanguage.ar: 'احتفال التفتح',
      AppLanguage.es: 'Celebración de la floración',
      AppLanguage.de: 'Blütenfeier',
      AppLanguage.fr: 'Célébration de la floraison',
    },
    'unlockThemeBloomDesc': {
      AppLanguage.fa: 'با تموم کردن اولین چالش باغ باز می‌شه.',
      AppLanguage.en: 'Unlocks by finishing your first garden challenge.',
      AppLanguage.ar: 'يُفتح بإنهاء أول تحدي حديقة.',
      AppLanguage.es: 'Se desbloquea al terminar tu primer reto del jardín.',
      AppLanguage.de: 'Wird durch deine erste Gartenherausforderung frei.',
      AppLanguage.fr: 'Se débloque en terminant ton premier défi du jardin.',
    },
    'unlockFrameLeafTitle': {
      AppLanguage.fa: 'قاب برگی',
      AppLanguage.en: 'Leaf frame',
      AppLanguage.ar: 'إطار ورقي',
      AppLanguage.es: 'Marco de hoja',
      AppLanguage.de: 'Blattrahmen',
      AppLanguage.fr: 'Cadre feuille',
    },
    'unlockFrameLeafDesc': {
      AppLanguage.fa: 'قاب همیشگی نشان‌هات؛ از اول مال توئه.',
      AppLanguage.en: 'Your badges\' classic frame; yours from the start.',
      AppLanguage.ar: 'إطار شاراتك الدائم؛ لك من البداية.',
      AppLanguage.es: 'El marco clásico de tus insignias; tuyo desde el inicio.',
      AppLanguage.de: 'Der klassische Rahmen deiner Abzeichen; von Anfang an deiner.',
      AppLanguage.fr: 'Le cadre classique de tes badges ; à toi dès le début.',
    },
    'unlockFrameGoldTitle': {
      AppLanguage.fa: 'قاب طلایی',
      AppLanguage.en: 'Gold frame',
      AppLanguage.ar: 'إطار ذهبي',
      AppLanguage.es: 'Marco dorado',
      AppLanguage.de: 'Goldrahmen',
      AppLanguage.fr: 'Cadre doré',
    },
    'unlockFrameGoldDesc': {
      AppLanguage.fa: 'با رگهٔ ۷ روزهٔ آبیاری باز می‌شه؛ نشان‌هات طلایی می‌شن.',
      AppLanguage.en: 'Unlocks with a 7-day watering streak; your badges turn gold.',
      AppLanguage.ar: 'يُفتح بسلسلة سقي ٧ أيام؛ شاراتك تصبح ذهبية.',
      AppLanguage.es: 'Se desbloquea con una racha de riego de 7 días; tus insignias se vuelven doradas.',
      AppLanguage.de: 'Wird mit einer 7-tägigen Gießserie frei; deine Abzeichen werden golden.',
      AppLanguage.fr: 'Se débloque avec une série d\'arrosage de 7 jours ; tes badges deviennent dorés.',
    },
    'unlockFrameStarTitle': {
      AppLanguage.fa: 'قاب ستاره‌ای',
      AppLanguage.en: 'Star frame',
      AppLanguage.ar: 'إطار نجمي',
      AppLanguage.es: 'Marco de estrella',
      AppLanguage.de: 'Sternrahmen',
      AppLanguage.fr: 'Cadre étoile',
    },
    'unlockFrameStarDesc': {
      AppLanguage.fa: 'با ۵۰ مرور یادگیری باز می‌شه.',
      AppLanguage.en: 'Unlocks with 50 learning reviews.',
      AppLanguage.ar: 'يُفتح بخمسين مراجعة تعلم.',
      AppLanguage.es: 'Se desbloquea con 50 repasos de aprendizaje.',
      AppLanguage.de: 'Wird mit 50 Lernwiederholungen frei.',
      AppLanguage.fr: 'Se débloque avec 50 révisions d\'apprentissage.',
    },
    'trackTasksTitle': {
      AppLanguage.fa: 'مسیر کارها',
      AppLanguage.en: 'Tasks path',
      AppLanguage.ar: 'مسار المهام',
      AppLanguage.es: 'Ruta de tareas',
      AppLanguage.de: 'Aufgabenweg',
      AppLanguage.fr: 'Chemin des tâches',
    },
    'trackTasksSubtitle': {
      AppLanguage.fa: 'هر کاری که تموم می‌کنی، یه قدم روی این مسیره.',
      AppLanguage.en: 'Every task you finish is a step on this path.',
      AppLanguage.ar: 'كل مهمة تنهيها خطوة على هذا المسار.',
      AppLanguage.es: 'Cada tarea que terminas es un paso en esta ruta.',
      AppLanguage.de: 'Jede erledigte Aufgabe ist ein Schritt auf diesem Weg.',
      AppLanguage.fr: 'Chaque tâche terminée est un pas sur ce chemin.',
    },
    'trackTasksUnit': {
      AppLanguage.fa: 'کار انجام‌شده',
      AppLanguage.en: 'completed tasks',
      AppLanguage.ar: 'مهام منجزة',
      AppLanguage.es: 'tareas completadas',
      AppLanguage.de: 'erledigte Aufgaben',
      AppLanguage.fr: 'tâches terminées',
    },
    'trackWateringTitle': {
      AppLanguage.fa: 'مسیر آبیاری',
      AppLanguage.en: 'Watering path',
      AppLanguage.ar: 'مسار السقي',
      AppLanguage.es: 'Ruta de riego',
      AppLanguage.de: 'Gießweg',
      AppLanguage.fr: 'Chemin d\'arrosage',
    },
    'trackWateringSubtitle': {
      AppLanguage.fa: 'روزهای آبیاری عادت‌هات؛ باغت با همین‌ها بزرگ می‌شه.',
      AppLanguage.en: 'Your habit watering days; your garden grows with them.',
      AppLanguage.ar: 'أيام سقي عاداتك؛ حديقتك تكبر بها.',
      AppLanguage.es: 'Tus días de riego de hábitos; tu jardín crece con ellos.',
      AppLanguage.de: 'Deine Gewohnheits-Gießtage; dein Garten wächst damit.',
      AppLanguage.fr: 'Tes jours d\'arrosage d\'habitudes ; ton jardin grandit avec eux.',
    },
    'trackWateringUnit': {
      AppLanguage.fa: 'روز آبیاری',
      AppLanguage.en: 'watering days',
      AppLanguage.ar: 'أيام سقي',
      AppLanguage.es: 'días de riego',
      AppLanguage.de: 'Gießtage',
      AppLanguage.fr: 'jours d\'arrosage',
    },
    'trackStreakTitle': {
      AppLanguage.fa: 'مسیر رگه',
      AppLanguage.en: 'Streak path',
      AppLanguage.ar: 'مسار السلسلة',
      AppLanguage.es: 'Ruta de racha',
      AppLanguage.de: 'Serienweg',
      AppLanguage.fr: 'Chemin de série',
    },
    'trackStreakSubtitle': {
      AppLanguage.fa: 'بهترین رگهٔ پیاپی آبیاریت؛ یه روز جاافتاده چیزی رو نمی‌گیره.',
      AppLanguage.en: 'Your best watering streak; a missed day takes nothing away.',
      AppLanguage.ar: 'أفضل سلسلة سقي لديك؛ يوم فائت لا يأخذ شيئًا.',
      AppLanguage.es: 'Tu mejor racha de riego; un día perdido no quita nada.',
      AppLanguage.de: 'Deine beste Gießserie; ein verpasster Tag nimmt nichts weg.',
      AppLanguage.fr: 'Ta meilleure série d\'arrosage ; un jour manqué ne retire rien.',
    },
    'trackStreakUnit': {
      AppLanguage.fa: 'روز پیاپی',
      AppLanguage.en: 'days in a row',
      AppLanguage.ar: 'أيام متتالية',
      AppLanguage.es: 'días seguidos',
      AppLanguage.de: 'Tage in Folge',
      AppLanguage.fr: 'jours d\'affilée',
    },
    'trackFocusTitle': {
      AppLanguage.fa: 'مسیر پومودورو',
      AppLanguage.en: 'Focus path',
      AppLanguage.ar: 'مسار التركيز',
      AppLanguage.es: 'Ruta de enfoque',
      AppLanguage.de: 'Fokusweg',
      AppLanguage.fr: 'Chemin de concentration',
    },
    'trackFocusSubtitle': {
      AppLanguage.fa: 'دقیقه‌های تمرکز واقعی؛ رود آروم باغت.',
      AppLanguage.en: 'Real Pomodoro minutes; your garden\'s calm river.',
      AppLanguage.ar: 'دقائق تركيز حقيقية؛ نهر حديقتك الهادئ.',
      AppLanguage.es: 'Minutos reales de enfoque; el río tranquilo de tu jardín.',
      AppLanguage.de: 'Echte Fokusminuten; der ruhige Fluss deines Gartens.',
      AppLanguage.fr: 'Minutes réelles de concentration ; la rivière calme de ton jardin.',
    },
    'trackFocusUnit': {
      AppLanguage.fa: 'دقیقهٔ پومودورو',
      AppLanguage.en: 'Pomodoro minutes',
      AppLanguage.ar: 'دقائق تركيز',
      AppLanguage.es: 'minutos de enfoque',
      AppLanguage.de: 'Fokusminuten',
      AppLanguage.fr: 'minutes de Pomodoro',
    },
    'trackLearningTitle': {
      AppLanguage.fa: 'مسیر یادگیری',
      AppLanguage.en: 'Learning path',
      AppLanguage.ar: 'مسار التعلم',
      AppLanguage.es: 'Ruta de aprendizaje',
      AppLanguage.de: 'Lernweg',
      AppLanguage.fr: 'Chemin d\'apprentissage',
    },
    'trackLearningSubtitle': {
      AppLanguage.fa: 'مرورهایی که انجام دادی؛ برگ‌های تازهٔ درخت دانایی‌ت.',
      AppLanguage.en: 'Reviews you did; fresh leaves on your wisdom tree.',
      AppLanguage.ar: 'المراجعات التي فعلتها؛ أوراق جديدة على شجرة حكمتك.',
      AppLanguage.es: 'Repasos que hiciste; hojas nuevas en tu árbol de sabiduría.',
      AppLanguage.de: 'Wiederholungen, die du gemacht hast; frische Blätter an deinem Weisheitsbaum.',
      AppLanguage.fr: 'Révisions faites ; feuilles fraîches sur ton arbre de sagesse.',
    },
    'trackLearningUnit': {
      AppLanguage.fa: 'مرور یادگیری',
      AppLanguage.en: 'learning reviews',
      AppLanguage.ar: 'مراجعات تعلم',
      AppLanguage.es: 'repasos de aprendizaje',
      AppLanguage.de: 'Lernwiederholungen',
      AppLanguage.fr: 'révisions d\'apprentissage',
    },
    'trackChallengesTitle': {
      AppLanguage.fa: 'مسیر چالش‌ها',
      AppLanguage.en: 'Challenges path',
      AppLanguage.ar: 'مسار التحديات',
      AppLanguage.es: 'Ruta de retos',
      AppLanguage.de: 'Herausforderungsweg',
      AppLanguage.fr: 'Chemin des défis',
    },
    'trackChallengesSubtitle': {
      AppLanguage.fa: 'چالش‌های باغی که به گل رسوندی.',
      AppLanguage.en: 'Garden challenges you brought to bloom.',
      AppLanguage.ar: 'تحديات الحديقة التي أوصلتها إلى التفتح.',
      AppLanguage.es: 'Retos del jardín que llevaste a florecer.',
      AppLanguage.de: 'Gartenherausforderungen, die du zum Blühen brachtest.',
      AppLanguage.fr: 'Défis du jardin que tu as fait fleurir.',
    },
    'trackChallengesUnit': {
      AppLanguage.fa: 'چالش تموم‌شده',
      AppLanguage.en: 'completed challenges',
      AppLanguage.ar: 'تحديات منجزة',
      AppLanguage.es: 'retos completados',
      AppLanguage.de: 'abgeschlossene Herausforderungen',
      AppLanguage.fr: 'défis terminés',
    },
    'trackGardenDaysTitle': {
      AppLanguage.fa: 'مسیر روزهای باغ',
      AppLanguage.en: 'Garden days path',
      AppLanguage.ar: 'مسار أيام الحديقة',
      AppLanguage.es: 'Ruta de días del jardín',
      AppLanguage.de: 'Gartentageweg',
      AppLanguage.fr: 'Chemin des jours de jardin',
    },
    'trackGardenDaysSubtitle': {
      AppLanguage.fa: 'روزهایی که اومدی و یه قدم برداشتی؛ همین اومدن مهمه.',
      AppLanguage.en: 'Days you came and took a step; showing up matters.',
      AppLanguage.ar: 'الأيام التي جئت وخطوت خطوة؛ الحضور نفسه مهم.',
      AppLanguage.es: 'Días en que viniste y diste un paso; presentarse importa.',
      AppLanguage.de: 'Tage, an denen du kamst und einen Schritt machtest; Dasein zählt.',
      AppLanguage.fr: 'Jours où tu es venu faire un pas ; être là compte.',
    },
    'trackGardenDaysUnit': {
      AppLanguage.fa: 'روز باغ',
      AppLanguage.en: 'garden days',
      AppLanguage.ar: 'أيام حديقة',
      AppLanguage.es: 'días de jardín',
      AppLanguage.de: 'Gartentage',
      AppLanguage.fr: 'jours de jardin',
    },
    'stageTasks1': {
      AppLanguage.fa: 'اولین قدم',
      AppLanguage.en: 'First step',
      AppLanguage.ar: 'الخطوة الأولى',
      AppLanguage.es: 'Primer paso',
      AppLanguage.de: 'Erster Schritt',
      AppLanguage.fr: 'Premier pas',
    },
    'stageTasks10': {
      AppLanguage.fa: 'ده کار تمیز',
      AppLanguage.en: 'Ten clean tasks',
      AppLanguage.ar: 'عشر مهام نظيفة',
      AppLanguage.es: 'Diez tareas limpias',
      AppLanguage.de: 'Zehn saubere Aufgaben',
      AppLanguage.fr: 'Dix tâches propres',
    },
    'stageTasks30': {
      AppLanguage.fa: 'دستِ کاربلد',
      AppLanguage.en: 'Capable hand',
      AppLanguage.ar: 'يد ماهرة',
      AppLanguage.es: 'Mano capaz',
      AppLanguage.de: 'Fähige Hand',
      AppLanguage.fr: 'Main capable',
    },
    'stageTasks75': {
      AppLanguage.fa: 'کوه کارها',
      AppLanguage.en: 'Mountain of tasks',
      AppLanguage.ar: 'جبل المهام',
      AppLanguage.es: 'Montaña de tareas',
      AppLanguage.de: 'Aufgabenberg',
      AppLanguage.fr: 'Montagne de tâches',
    },
    'stageTasks150': {
      AppLanguage.fa: 'افسانهٔ برنامه',
      AppLanguage.en: 'Planning legend',
      AppLanguage.ar: 'أسطورة التخطيط',
      AppLanguage.es: 'Leyenda de la planificación',
      AppLanguage.de: 'Planungslegende',
      AppLanguage.fr: 'Légende de la planification',
    },
    'stageWatering7': {
      AppLanguage.fa: 'هفتهٔ سبز',
      AppLanguage.en: 'Green week',
      AppLanguage.ar: 'أسبوع أخضر',
      AppLanguage.es: 'Semana verde',
      AppLanguage.de: 'Grüne Woche',
      AppLanguage.fr: 'Semaine verte',
    },
    'stageWatering30': {
      AppLanguage.fa: 'ماه باغبانی',
      AppLanguage.en: 'Gardening month',
      AppLanguage.ar: 'شهر البستنة',
      AppLanguage.es: 'Mes de jardinería',
      AppLanguage.de: 'Gärtnermonat',
      AppLanguage.fr: 'Mois de jardinage',
    },
    'stageWatering100': {
      AppLanguage.fa: 'باغبان صبور',
      AppLanguage.en: 'Patient gardener',
      AppLanguage.ar: 'بستاني صبور',
      AppLanguage.es: 'Jardinero paciente',
      AppLanguage.de: 'Geduldiger Gärtner',
      AppLanguage.fr: 'Jardinier patient',
    },
    'stageWatering250': {
      AppLanguage.fa: 'نگهبان باغ',
      AppLanguage.en: 'Garden keeper',
      AppLanguage.ar: 'حارس الحديقة',
      AppLanguage.es: 'Guardián del jardín',
      AppLanguage.de: 'Gartenhüter',
      AppLanguage.fr: 'Gardien du jardin',
    },
    'stageStreak3': {
      AppLanguage.fa: 'سه روز پیاپی',
      AppLanguage.en: 'Three days in a row',
      AppLanguage.ar: 'ثلاثة أيام متتالية',
      AppLanguage.es: 'Tres días seguidos',
      AppLanguage.de: 'Drei Tage in Folge',
      AppLanguage.fr: 'Trois jours d\'affilée',
    },
    'stageStreak7': {
      AppLanguage.fa: 'یه هفتهٔ کامل',
      AppLanguage.en: 'A full week',
      AppLanguage.ar: 'أسبوع كامل',
      AppLanguage.es: 'Una semana completa',
      AppLanguage.de: 'Eine volle Woche',
      AppLanguage.fr: 'Une semaine complète',
    },
    'stageStreak14': {
      AppLanguage.fa: 'دو هفتهٔ سبز',
      AppLanguage.en: 'Two green weeks',
      AppLanguage.ar: 'أسبوعان أخضران',
      AppLanguage.es: 'Dos semanas verdes',
      AppLanguage.de: 'Zwei grüne Wochen',
      AppLanguage.fr: 'Deux semaines vertes',
    },
    'stageStreak21': {
      AppLanguage.fa: 'عادت جاافتاده',
      AppLanguage.en: 'Settled habit',
      AppLanguage.ar: 'عادة مستقرة',
      AppLanguage.es: 'Hábito asentado',
      AppLanguage.de: 'Eingespielte Gewohnheit',
      AppLanguage.fr: 'Habitude installée',
    },
    'stageStreak45': {
      AppLanguage.fa: 'رگهٔ طلایی',
      AppLanguage.en: 'Golden streak',
      AppLanguage.ar: 'سلسلة ذهبية',
      AppLanguage.es: 'Racha dorada',
      AppLanguage.de: 'Goldene Serie',
      AppLanguage.fr: 'Série dorée',
    },
    'stageFocus25': {
      AppLanguage.fa: 'اولین رود',
      AppLanguage.en: 'First river',
      AppLanguage.ar: 'النهر الأول',
      AppLanguage.es: 'Primer río',
      AppLanguage.de: 'Erster Fluss',
      AppLanguage.fr: 'Première rivière',
    },
    'stageFocus150': {
      AppLanguage.fa: 'جریان آروم',
      AppLanguage.en: 'Calm flow',
      AppLanguage.ar: 'تدفق هادئ',
      AppLanguage.es: 'Flujo tranquilo',
      AppLanguage.de: 'Ruhiger Flusslauf',
      AppLanguage.fr: 'Flux calme',
    },
    'stageFocus300': {
      AppLanguage.fa: 'پنج ساعت حضور',
      AppLanguage.en: 'Five hours of presence',
      AppLanguage.ar: 'خمس ساعات حضور',
      AppLanguage.es: 'Cinco horas de presencia',
      AppLanguage.de: 'Fünf Stunden Anwesenheit',
      AppLanguage.fr: 'Cinq heures de présence',
    },
    'stageFocus600': {
      AppLanguage.fa: 'رود آرام',
      AppLanguage.en: 'Calm river',
      AppLanguage.ar: 'نهر هادئ',
      AppLanguage.es: 'Río tranquilo',
      AppLanguage.de: 'Ruhiger Fluss',
      AppLanguage.fr: 'Rivière calme',
    },
    'stageFocus1500': {
      AppLanguage.fa: 'دریای باغ',
      AppLanguage.en: 'Sea of focus',
      AppLanguage.ar: 'بحر التركيز',
      AppLanguage.es: 'Mar de enfoque',
      AppLanguage.de: 'Fokusmeer',
      AppLanguage.fr: 'Mer de concentration',
    },
    'stageLearning5': {
      AppLanguage.fa: 'اولین برگ',
      AppLanguage.en: 'First leaf',
      AppLanguage.ar: 'الورقة الأولى',
      AppLanguage.es: 'Primera hoja',
      AppLanguage.de: 'Erstes Blatt',
      AppLanguage.fr: 'Première feuille',
    },
    'stageLearning20': {
      AppLanguage.fa: 'شاخهٔ تازه',
      AppLanguage.en: 'Fresh branch',
      AppLanguage.ar: 'غصن جديد',
      AppLanguage.es: 'Rama nueva',
      AppLanguage.de: 'Frischer Zweig',
      AppLanguage.fr: 'Branche fraîche',
    },
    'stageLearning50': {
      AppLanguage.fa: 'درخت دانایی',
      AppLanguage.en: 'Wisdom tree',
      AppLanguage.ar: 'شجرة الحكمة',
      AppLanguage.es: 'Árbol de sabiduría',
      AppLanguage.de: 'Weisheitsbaum',
      AppLanguage.fr: 'Arbre de sagesse',
    },
    'stageLearning120': {
      AppLanguage.fa: 'کتابخونهٔ باغ',
      AppLanguage.en: 'Garden library',
      AppLanguage.ar: 'مكتبة الحديقة',
      AppLanguage.es: 'Biblioteca del jardín',
      AppLanguage.de: 'Gartenbibliothek',
      AppLanguage.fr: 'Bibliothèque du jardin',
    },
    'stageChallenges1': {
      AppLanguage.fa: 'اولین گل چالش',
      AppLanguage.en: 'First challenge flower',
      AppLanguage.ar: 'أول زهرة تحدي',
      AppLanguage.es: 'Primera flor de reto',
      AppLanguage.de: 'Erste Herausforderungsblume',
      AppLanguage.fr: 'Première fleur de défi',
    },
    'stageChallenges3': {
      AppLanguage.fa: 'سه مسیر سبز',
      AppLanguage.en: 'Three green paths',
      AppLanguage.ar: 'ثلاثة مسارات خضراء',
      AppLanguage.es: 'Tres rutas verdes',
      AppLanguage.de: 'Drei grüne Wege',
      AppLanguage.fr: 'Trois chemins verts',
    },
    'stageChallenges6': {
      AppLanguage.fa: 'همهٔ مسیرها',
      AppLanguage.en: 'All the paths',
      AppLanguage.ar: 'كل المسارات',
      AppLanguage.es: 'Todas las rutas',
      AppLanguage.de: 'Alle Wege',
      AppLanguage.fr: 'Tous les chemins',
    },
    'stageGardenDays3': {
      AppLanguage.fa: 'سه روز اومدی',
      AppLanguage.en: 'You came three days',
      AppLanguage.ar: 'جئت ثلاثة أيام',
      AppLanguage.es: 'Viniste tres días',
      AppLanguage.de: 'Du kamst drei Tage',
      AppLanguage.fr: 'Tu es venu trois jours',
    },
    'stageGardenDays14': {
      AppLanguage.fa: 'دو هفته همراهی',
      AppLanguage.en: 'Two weeks together',
      AppLanguage.ar: 'أسبوعان معًا',
      AppLanguage.es: 'Dos semanas juntos',
      AppLanguage.de: 'Zwei Wochen zusammen',
      AppLanguage.fr: 'Deux semaines ensemble',
    },
    'stageGardenDays30': {
      AppLanguage.fa: 'یه ماه با باغت',
      AppLanguage.en: 'A month with your garden',
      AppLanguage.ar: 'شهر مع حديقتك',
      AppLanguage.es: 'Un mes con tu jardín',
      AppLanguage.de: 'Ein Monat mit deinem Garten',
      AppLanguage.fr: 'Un mois avec ton jardin',
    },
    'stageGardenDays90': {
      AppLanguage.fa: 'فصل باغبانی',
      AppLanguage.en: 'Gardening season',
      AppLanguage.ar: 'موسم البستنة',
      AppLanguage.es: 'Temporada de jardinería',
      AppLanguage.de: 'Gärtnersaison',
      AppLanguage.fr: 'Saison de jardinage',
    },
    'newStageDonePrefix': {
      AppLanguage.fa: 'مرحلهٔ تازه تموم شد',
      AppLanguage.en: 'New stage finished',
      AppLanguage.ar: 'انتهت مرحلة جديدة',
      AppLanguage.es: 'Nueva etapa terminada',
      AppLanguage.de: 'Neue Stufe geschafft',
      AppLanguage.fr: 'Nouvelle étape terminée',
    },
    'fromWord': {
      AppLanguage.fa: 'از',
      AppLanguage.en: 'from',
      AppLanguage.ar: 'من',
      AppLanguage.es: 'de',
      AppLanguage.de: 'von',
      AppLanguage.fr: 'de',
    },
    'newStageCelebration': {
      AppLanguage.fa: 'جشن مرحلهٔ تازه',
      AppLanguage.en: 'New stage celebration',
      AppLanguage.ar: 'احتفال المرحلة الجديدة',
      AppLanguage.es: 'Celebración de nueva etapa',
      AppLanguage.de: 'Feier der neuen Stufe',
      AppLanguage.fr: 'Célébration de la nouvelle étape',
    },
    'stageFinishedSuffix': {
      AppLanguage.fa: 'تموم شد!',
      AppLanguage.en: 'finished!',
      AppLanguage.ar: 'انتهت!',
      AppLanguage.es: '¡terminada!',
      AppLanguage.de: 'geschafft!',
      AppLanguage.fr: 'terminée !',
    },
    'badgeChipPrefix': {
      AppLanguage.fa: 'نشان',
      AppLanguage.en: 'Badge',
      AppLanguage.ar: 'شارة',
      AppLanguage.es: 'Insignia',
      AppLanguage.de: 'Abzeichen',
      AppLanguage.fr: 'Badge',
    },
    'unlockedSuffix': {
      AppLanguage.fa: 'باز شد',
      AppLanguage.en: 'unlocked',
      AppLanguage.ar: 'تم فتحه',
      AppLanguage.es: 'desbloqueado',
      AppLanguage.de: 'freigeschaltet',
      AppLanguage.fr: 'débloqué',
    },
    'greatWord': {
      AppLanguage.fa: 'عالیه',
      AppLanguage.en: 'Great',
      AppLanguage.ar: 'رائع',
      AppLanguage.es: 'Genial',
      AppLanguage.de: 'Großartig',
      AppLanguage.fr: 'Super',
    },
    'achievementsLoadFailed': {
      AppLanguage.fa: 'دستاوردهات خوانده نشد؛ باغت سر جاشه، دوباره تلاش کن.',
      AppLanguage.en: 'Your achievements could not be read; your garden is in place, try again.',
      AppLanguage.ar: 'تعذرت قراءة إنجازاتك؛ حديقتك مكانها، حاول مرة أخرى.',
      AppLanguage.es: 'No se pudieron leer tus logros; tu jardín sigue ahí, inténtalo otra vez.',
      AppLanguage.de: 'Deine Erfolge konnten nicht gelesen werden; dein Garten ist da, versuch es erneut.',
      AppLanguage.fr: 'Tes réussites n\'ont pas pu être lues ; ton jardin est là, réessaie.',
    },
    'yourAchievementsEyebrow': {
      AppLanguage.fa: 'دستاوردهای تو',
      AppLanguage.en: 'Your achievements',
      AppLanguage.ar: 'إنجازاتك',
      AppLanguage.es: 'Tus logros',
      AppLanguage.de: 'Deine Erfolge',
      AppLanguage.fr: 'Tes réussites',
    },
    'stagesDoneGardenPrefix': {
      AppLanguage.fa: 'مرحله تموم کردی • باغت',
      AppLanguage.en: 'stages finished • your garden is',
      AppLanguage.ar: 'مراحل منجزة • حديقتك',
      AppLanguage.es: 'etapas terminadas • tu jardín es',
      AppLanguage.de: 'Stufen geschafft • dein Garten ist',
      AppLanguage.fr: 'étapes terminées • ton jardin est',
    },
    'bonusPointsEarnedSuffix': {
      AppLanguage.fa: 'امتیاز جایزه گرفتی',
      AppLanguage.en: 'bonus points earned',
      AppLanguage.ar: 'نقاط مكافأة حصلت عليها',
      AppLanguage.es: 'puntos extra ganados',
      AppLanguage.de: 'Bonuspunkte erhalten',
      AppLanguage.fr: 'points bonus gagnés',
    },
    'stagesDoneSuffix': {
      AppLanguage.fa: 'مرحله تموم شده',
      AppLanguage.en: 'stages finished',
      AppLanguage.ar: 'مراحل منجزة',
      AppLanguage.es: 'etapas terminadas',
      AppLanguage.de: 'Stufen geschafft',
      AppLanguage.fr: 'étapes terminées',
    },
    'gardenLevelPrefix': {
      AppLanguage.fa: 'سطح باغ',
      AppLanguage.en: 'garden level',
      AppLanguage.ar: 'مستوى الحديقة',
      AppLanguage.es: 'nivel del jardín',
      AppLanguage.de: 'Gartenstufe',
      AppLanguage.fr: 'niveau du jardin',
    },
    'progressNextGardenLevel': {
      AppLanguage.fa: 'پیشرفت تا سطح بعدی باغ',
      AppLanguage.en: 'Progress to the next garden level',
      AppLanguage.ar: 'التقدم إلى مستوى الحديقة التالي',
      AppLanguage.es: 'Progreso al siguiente nivel del jardín',
      AppLanguage.de: 'Fortschritt zur nächsten Gartenstufe',
      AppLanguage.fr: 'Progression vers le niveau suivant du jardin',
    },
    'challengePathsTitle': {
      AppLanguage.fa: 'مسیرهای چالش',
      AppLanguage.en: 'Challenge paths',
      AppLanguage.ar: 'مسارات التحدي',
      AppLanguage.es: 'Rutas de retos',
      AppLanguage.de: 'Herausforderungswege',
      AppLanguage.fr: 'Chemins de défis',
    },
    'celebrationFrameTitle': {
      AppLanguage.fa: 'جشن و قاب تو',
      AppLanguage.en: 'Your celebration and frame',
      AppLanguage.ar: 'احتفالك وإطارك',
      AppLanguage.es: 'Tu celebración y marco',
      AppLanguage.de: 'Deine Feier und dein Rahmen',
      AppLanguage.fr: 'Ta célébration et ton cadre',
    },
    'backWord': {
      AppLanguage.fa: 'برگشت',
      AppLanguage.en: 'Back',
      AppLanguage.ar: 'رجوع',
      AppLanguage.es: 'Volver',
      AppLanguage.de: 'Zurück',
      AppLanguage.fr: 'Retour',
    },
    'gardenAchievementsTitle': {
      AppLanguage.fa: 'دستاوردهای باغ',
      AppLanguage.en: 'Garden achievements',
      AppLanguage.ar: 'إنجازات الحديقة',
      AppLanguage.es: 'Logros del jardín',
      AppLanguage.de: 'Gartenerfolge',
      AppLanguage.fr: 'Réussites du jardin',
    },
    'pathsRealStepsHint': {
      AppLanguage.fa: 'مسیرها رو با قدم‌های واقعی خودت جلو ببر؛ جایزه‌ها مال تو می‌مونن.',
      AppLanguage.en: 'Move the paths forward with your real steps; the rewards stay yours.',
      AppLanguage.ar: 'قدّم المسارات بخطواتك الحقيقية؛ المكافآت تبقى لك.',
      AppLanguage.es: 'Avanza las rutas con tus pasos reales; las recompensas quedan tuyas.',
      AppLanguage.de: 'Bring die Wege mit deinen echten Schritten voran; die Belohnungen bleiben deine.',
      AppLanguage.fr: 'Fais avancer les chemins par tes vrais pas ; les récompenses restent à toi.',
    },
    'yourNextStep': {
      AppLanguage.fa: 'قدم بعدی تو',
      AppLanguage.en: 'Your next step',
      AppLanguage.ar: 'خطوتك التالية',
      AppLanguage.es: 'Tu siguiente paso',
      AppLanguage.de: 'Dein nächster Schritt',
      AppLanguage.fr: 'Ton prochain pas',
    },
    'toStageWord': {
      AppLanguage.fa: 'تا مرحلهٔ',
      AppLanguage.en: 'to the stage',
      AppLanguage.ar: 'إلى مرحلة',
      AppLanguage.es: 'hasta la etapa',
      AppLanguage.de: 'bis zur Stufe',
      AppLanguage.fr: 'jusqu\'à l\'étape',
    },
    'toWord': {
      AppLanguage.fa: 'تا',
      AppLanguage.en: 'to',
      AppLanguage.ar: 'إلى',
      AppLanguage.es: 'hasta',
      AppLanguage.de: 'bis',
      AppLanguage.fr: 'jusqu\'à',
    },
    'rewardWord': {
      AppLanguage.fa: 'جایزه',
      AppLanguage.en: 'Reward',
      AppLanguage.ar: 'المكافأة',
      AppLanguage.es: 'Recompensa',
      AppLanguage.de: 'Belohnung',
      AppLanguage.fr: 'Récompense',
    },
    'stageWordPlural': {
      AppLanguage.fa: 'مرحله',
      AppLanguage.en: 'stages',
      AppLanguage.ar: 'مراحل',
      AppLanguage.es: 'etapas',
      AppLanguage.de: 'Stufen',
      AppLanguage.fr: 'étapes',
    },
    'pathCompleteWellDone': {
      AppLanguage.fa: 'این مسیر رو کامل رفتی؛ آفرین به تو!',
      AppLanguage.en: 'You completed this path; well done!',
      AppLanguage.ar: 'أكملت هذا المسار؛ أحسنت!',
      AppLanguage.es: 'Completaste esta ruta; ¡bien hecho!',
      AppLanguage.de: 'Du hast diesen Weg abgeschlossen; gut gemacht!',
      AppLanguage.fr: 'Tu as terminé ce chemin ; bravo !',
    },
    'bonusFromPathSuffix': {
      AppLanguage.fa: 'امتیاز جایزه از این مسیر گرفتی.',
      AppLanguage.en: 'bonus points from this path.',
      AppLanguage.ar: 'نقاط مكافأة من هذا المسار.',
      AppLanguage.es: 'puntos extra de esta ruta.',
      AppLanguage.de: 'Bonuspunkte von diesem Weg.',
      AppLanguage.fr: 'points bonus de ce chemin.',
    },
    'progressWord': {
      AppLanguage.fa: 'پیشرفت',
      AppLanguage.en: 'Progress',
      AppLanguage.ar: 'التقدم',
      AppLanguage.es: 'Progreso',
      AppLanguage.de: 'Fortschritt',
      AppLanguage.fr: 'Progression',
    },
    'soFarWord': {
      AppLanguage.fa: 'تا اینجا',
      AppLanguage.en: 'So far',
      AppLanguage.ar: 'حتى الآن',
      AppLanguage.es: 'Hasta aquí',
      AppLanguage.de: 'Bisher',
      AppLanguage.fr: 'Jusqu\'ici',
    },
    'moreToSuffix': {
      AppLanguage.fa: 'تا دیگه تا',
      AppLanguage.en: 'more to',
      AppLanguage.ar: 'أخرى إلى',
      AppLanguage.es: 'más hasta',
      AppLanguage.de: 'weitere bis',
      AppLanguage.fr: 'de plus jusqu\'à',
    },
    'andWord2': {
      AppLanguage.fa: 'و',
      AppLanguage.en: 'and',
      AppLanguage.ar: 'و',
      AppLanguage.es: 'y',
      AppLanguage.de: 'und',
      AppLanguage.fr: 'et',
    },
    'bonusPointsWord': {
      AppLanguage.fa: 'امتیاز جایزه',
      AppLanguage.en: 'bonus points',
      AppLanguage.ar: 'نقاط مكافأة',
      AppLanguage.es: 'puntos extra',
      AppLanguage.de: 'Bonuspunkte',
      AppLanguage.fr: 'points bonus',
    },
    'andUnlockingSuffix': {
      AppLanguage.fa: 'و باز شدن',
      AppLanguage.en: 'and unlocking',
      AppLanguage.ar: 'وفتح',
      AppLanguage.es: 'y desbloqueo de',
      AppLanguage.de: 'und Freischaltung von',
      AppLanguage.fr: 'et déblocage de',
    },
    'stagesOfPrefix': {
      AppLanguage.fa: 'مرحله‌های',
      AppLanguage.en: 'Stages of',
      AppLanguage.ar: 'مراحل',
      AppLanguage.es: 'Etapas de',
      AppLanguage.de: 'Stufen von',
      AppLanguage.fr: 'Étapes de',
    },
    'finishedSuffix': {
      AppLanguage.fa: 'تموم شده',
      AppLanguage.en: 'finished',
      AppLanguage.ar: 'منجزة',
      AppLanguage.es: 'terminadas',
      AppLanguage.de: 'geschafft',
      AppLanguage.fr: 'terminées',
    },
    'badgesEarnedFrameSuffix': {
      AppLanguage.fa: 'نشان رو گرفتی؛ قاب انتخابی‌ت دور نشان‌های گرفته‌شده‌ست.',
      AppLanguage.en: 'badges earned; your chosen frame is around earned badges.',
      AppLanguage.ar: 'شارات حصلت عليها؛ إطارك المختار حول الشارات المحصلة.',
      AppLanguage.es: 'insignias ganadas; tu marco elegido rodea las ganadas.',
      AppLanguage.de: 'Abzeichen erhalten; dein gewählter Rahmen ist um erhaltene Abzeichen.',
      AppLanguage.fr: 'badges gagnés ; ton cadre choisi entoure les badges gagnés.',
    },
    'celebrationFrameHint': {
      AppLanguage.fa: 'تم جشن و قاب نشان‌هات رو از اینجا انتخاب کن. قفل‌ها با مرحله‌های مسیرها باز می‌شن و برای همیشه مال تو می‌مونن.',
      AppLanguage.en: 'Choose your celebration theme and badge frame here. Locks open with path stages and stay yours forever.',
      AppLanguage.ar: 'اختر سمة الاحتفال وإطار الشارات من هنا. الأقفال تُفتح بمراحل المسارات وتبقى لك للأبد.',
      AppLanguage.es: 'Elige aquí tu tema de celebración y marco. Los bloqueos se abren con etapas y quedan tuyos para siempre.',
      AppLanguage.de: 'Wähle hier Feierthema und Abzeichenrahmen. Schlösser öffnen sich mit Wegstufen und bleiben für immer deine.',
      AppLanguage.fr: 'Choisis ici ton thème de célébration et cadre de badges. Les verrous s\'ouvrent avec les étapes et restent à toi pour toujours.',
    },
    'celebrationThemeTitle': {
      AppLanguage.fa: 'تم جشن',
      AppLanguage.en: 'Celebration theme',
      AppLanguage.ar: 'سمة الاحتفال',
      AppLanguage.es: 'Tema de celebración',
      AppLanguage.de: 'Feierthema',
      AppLanguage.fr: 'Thème de célébration',
    },
    'badgeFrameTitle': {
      AppLanguage.fa: 'قاب نشان',
      AppLanguage.en: 'Badge frame',
      AppLanguage.ar: 'إطار الشارة',
      AppLanguage.es: 'Marco de insignia',
      AppLanguage.de: 'Abzeichenrahmen',
      AppLanguage.fr: 'Cadre de badge',
    },
    'selectedWord': {
      AppLanguage.fa: 'انتخاب شده',
      AppLanguage.en: 'selected',
      AppLanguage.ar: 'مختار',
      AppLanguage.es: 'seleccionado',
      AppLanguage.de: 'ausgewählt',
      AppLanguage.fr: 'sélectionné',
    },
    'unlockedWord': {
      AppLanguage.fa: 'باز شده',
      AppLanguage.en: 'unlocked',
      AppLanguage.ar: 'مفتوح',
      AppLanguage.es: 'desbloqueado',
      AppLanguage.de: 'freigeschaltet',
      AppLanguage.fr: 'débloqué',
    },
    'lockedWord': {
      AppLanguage.fa: 'قفل',
      AppLanguage.en: 'locked',
      AppLanguage.ar: 'مقفل',
      AppLanguage.es: 'bloqueado',
      AppLanguage.de: 'gesperrt',
      AppLanguage.fr: 'verrouillé',
    },
    'selectWord': {
      AppLanguage.fa: 'انتخاب کن',
      AppLanguage.en: 'Select',
      AppLanguage.ar: 'اختر',
      AppLanguage.es: 'Seleccionar',
      AppLanguage.de: 'Auswählen',
      AppLanguage.fr: 'Choisir',
    },
    'stillLockedSuffix': {
      AppLanguage.fa: 'هنوز قفله',
      AppLanguage.en: 'is still locked',
      AppLanguage.ar: 'ما يزال مقفلًا',
      AppLanguage.es: 'sigue bloqueado',
      AppLanguage.de: 'ist noch gesperrt',
      AppLanguage.fr: 'est encore verrouillé',
    },
    'selectedSuffix2': {
      AppLanguage.fa: 'انتخاب شد.',
      AppLanguage.en: 'selected.',
      AppLanguage.ar: 'تم اختياره.',
      AppLanguage.es: 'seleccionado.',
      AppLanguage.de: 'ausgewählt.',
      AppLanguage.fr: 'sélectionné.',
    },
    'notUnlockedYetSuffix': {
      AppLanguage.fa: 'هنوز باز نشده.',
      AppLanguage.en: 'not unlocked yet.',
      AppLanguage.ar: 'لم يُفتح بعد.',
      AppLanguage.es: 'aún no desbloqueado.',
      AppLanguage.de: 'noch nicht freigeschaltet.',
      AppLanguage.fr: 'pas encore débloqué.',
    },
    'nothingTakenTitle': {
      AppLanguage.fa: 'اینجا چیزی ازت گرفته نمی‌شه',
      AppLanguage.en: 'Nothing is taken from you here',
      AppLanguage.ar: 'لا شيء يُؤخذ منك هنا',
      AppLanguage.es: 'Aquí no te quitan nada',
      AppLanguage.de: 'Hier wird dir nichts genommen',
      AppLanguage.fr: 'Ici, rien ne t\'est retiré',
    },
    'nothingTakenBody': {
      AppLanguage.fa: 'پیشرفتت از کارهای واقعی خودت میاد: کارها، آبیاری، تمرکز، یادگیری، رگه‌ها و چالش‌های باغ. یه روز جاافتاده هیچ مرحله، نشان یا جایزه‌ای رو پس نمی‌گیره؛ مسیر منتظر تو می‌مونه.',
      AppLanguage.en: 'Your progress comes from your real actions: tasks, watering, focus, learning, streaks and garden challenges. A missed day takes back no stage, badge or reward; the path waits for you.',
      AppLanguage.ar: 'تقدمك يأتي من أعمالك الحقيقية: المهام والسقي والتركيز والتعلم والسلاسل وتحديات الحديقة. يوم فائت لا يستعيد أي مرحلة أو شارة أو مكافأة؛ المسار ينتظرك.',
      AppLanguage.es: 'Tu progreso viene de tus acciones reales: tareas, riego, enfoque, aprendizaje, rachas y retos. Un día perdido no retira ninguna etapa, insignia ni recompensa; la ruta te espera.',
      AppLanguage.de: 'Dein Fortschritt kommt aus echten Taten: Aufgaben, Gießen, Fokus, Lernen, Serien und Gartenherausforderungen. Ein verpasster Tag nimmt keine Stufe, kein Abzeichen und keine Belohnung zurück; der Weg wartet auf dich.',
      AppLanguage.fr: 'Ta progression vient de tes vraies actions : tâches, arrosage, concentration, apprentissage, séries et défis. Un jour manqué ne retire aucune étape, badge ou récompense ; le chemin t\'attend.',
    },
    'achievementsEntrySubtitle': {
      AppLanguage.fa: 'مسیرها، مرحله‌ها و جایزه‌های باغت اینجان.',
      AppLanguage.en: 'Your garden paths, stages and rewards are here.',
      AppLanguage.ar: 'مسارات حديقتك ومراحلها ومكافآتها هنا.',
      AppLanguage.es: 'Tus rutas, etapas y recompensas del jardín están aquí.',
      AppLanguage.de: 'Deine Gartenwege, Stufen und Belohnungen sind hier.',
      AppLanguage.fr: 'Tes chemins, étapes et récompenses du jardin sont ici.',
    },
    'allStagesDoneWellDone': {
      AppLanguage.fa: 'همهٔ مرحله‌ها رو تموم کردی؛ آفرین به تو!',
      AppLanguage.en: 'You finished all stages; well done!',
      AppLanguage.ar: 'أنهيت كل المراحل؛ أحسنت!',
      AppLanguage.es: 'Terminaste todas las etapas; ¡bien hecho!',
      AppLanguage.de: 'Du hast alle Stufen geschafft; gut gemacht!',
      AppLanguage.fr: 'Tu as terminé toutes les étapes ; bravo !',
    },
    'nextStepColon': {
      AppLanguage.fa: 'قدم بعدی:',
      AppLanguage.en: 'Next step:',
      AppLanguage.ar: 'الخطوة التالية:',
      AppLanguage.es: 'Siguiente paso:',
      AppLanguage.de: 'Nächster Schritt:',
      AppLanguage.fr: 'Prochain pas :',
    },
    'programEarlyMorningTitle': {
      AppLanguage.fa: 'صبح زود',
      AppLanguage.en: 'Early morning',
      AppLanguage.ar: 'صباح باكر',
      AppLanguage.es: 'Mañana temprano',
      AppLanguage.de: 'Früher Morgen',
      AppLanguage.fr: 'Matin tôt',
    },
    'programEarlyMorningSubtitle': {
      AppLanguage.fa: 'یه هفته، هر روز یه کم زودتر بیدار شو و صبحت رو آروم شروع کن.',
      AppLanguage.en: 'One week, wake a little earlier each day and start your morning calmly.',
      AppLanguage.ar: 'أسبوع، استيقظ أبكر قليلًا كل يوم وابدأ صباحك بهدوء.',
      AppLanguage.es: 'Una semana, despierta un poco antes cada día y empieza tu mañana con calma.',
      AppLanguage.de: 'Eine Woche, wach jeden Tag etwas früher auf und starte ruhig in den Morgen.',
      AppLanguage.fr: 'Une semaine, lève-toi un peu plus tôt chaque jour et commence ta matinée calmement.',
    },
    'programEarlyMorningHabit': {
      AppLanguage.fa: 'بیدار شدن سر وقت صبح',
      AppLanguage.en: 'Waking up on time in the morning',
      AppLanguage.ar: 'الاستيقاظ في وقته صباحًا',
      AppLanguage.es: 'Despertar a tiempo por la mañana',
      AppLanguage.de: 'Morgens pünktlich aufwachen',
      AppLanguage.fr: 'Se lever à l\'heure le matin',
    },
    'programDailyReadingTitle': {
      AppLanguage.fa: 'مطالعه روزانه',
      AppLanguage.en: 'Daily reading',
      AppLanguage.ar: 'قراءة يومية',
      AppLanguage.es: 'Lectura diaria',
      AppLanguage.de: 'Tägliches Lesen',
      AppLanguage.fr: 'Lecture quotidienne',
    },
    'programDailyReadingSubtitle': {
      AppLanguage.fa: 'بیست‌ویک روز، هر روز چند صفحه؛ کتاب رو مثل آبیاری روزانه ببین.',
      AppLanguage.en: 'Twenty-one days, a few pages each day; see the book like daily watering.',
      AppLanguage.ar: 'واحد وعشرون يومًا، صفحات كل يوم؛ انظر للكتاب كسقي يومي.',
      AppLanguage.es: 'Veintiún días, unas páginas cada día; mira el libro como riego diario.',
      AppLanguage.de: 'Einundzwanzig Tage, jeden Tag ein paar Seiten; sieh das Buch wie tägliches Gießen.',
      AppLanguage.fr: 'Vingt et un jours, quelques pages chaque jour ; vois le livre comme un arrosage quotidien.',
    },
    'programDailyReadingHabit': {
      AppLanguage.fa: 'مطالعه روزانه',
      AppLanguage.en: 'Daily reading',
      AppLanguage.ar: 'قراءة يومية',
      AppLanguage.es: 'Lectura diaria',
      AppLanguage.de: 'Tägliches Lesen',
      AppLanguage.fr: 'Lecture quotidienne',
    },
    'programNoAddedSugarTitle': {
      AppLanguage.fa: 'بدون قند افزوده',
      AppLanguage.en: 'No added sugar',
      AppLanguage.ar: 'بدون سكر مضاف',
      AppLanguage.es: 'Sin azúcar añadido',
      AppLanguage.de: 'Ohne zugesetzten Zucker',
      AppLanguage.fr: 'Sans sucre ajouté',
    },
    'programNoAddedSugarSubtitle': {
      AppLanguage.fa: 'یه هفته شیرینی رو کنار بذار و ببین ذائقه‌ت چطور عوض می‌شه.',
      AppLanguage.en: 'One week, set sweets aside and see how your taste changes.',
      AppLanguage.ar: 'أسبوع، اترك الحلويات ولاحظ تغير ذوقك.',
      AppLanguage.es: 'Una semana, deja los dulces y mira cómo cambia tu gusto.',
      AppLanguage.de: 'Eine Woche, leg Süßes beiseite und sieh, wie sich dein Geschmack ändert.',
      AppLanguage.fr: 'Une semaine, mets les douceurs de côté et vois comment ton goût change.',
    },
    'programNoAddedSugarHabit': {
      AppLanguage.fa: 'بدون قند افزوده',
      AppLanguage.en: 'No added sugar',
      AppLanguage.ar: 'بدون سكر مضاف',
      AppLanguage.es: 'Sin azúcar añadido',
      AppLanguage.de: 'Ohne zugesetzten Zucker',
      AppLanguage.fr: 'Sans sucre ajouté',
    },
    'programDailyWalkTitle': {
      AppLanguage.fa: 'پیاده‌روی روزانه',
      AppLanguage.en: 'Daily walk',
      AppLanguage.ar: 'مشي يومي',
      AppLanguage.es: 'Caminata diaria',
      AppLanguage.de: 'Täglicher Spaziergang',
      AppLanguage.fr: 'Marche quotidienne',
    },
    'programDailyWalkSubtitle': {
      AppLanguage.fa: 'یه هفته، هر روز یه پیاده‌روی کوتاه؛ حتی دور خونه هم حسابه.',
      AppLanguage.en: 'One week, a short walk each day; even around home counts.',
      AppLanguage.ar: 'أسبوع، مشي قصير كل يوم؛ حتى حول البيت يُحسب.',
      AppLanguage.es: 'Una semana, una caminata corta cada día; incluso cerca de casa cuenta.',
      AppLanguage.de: 'Eine Woche, jeden Tag ein kurzer Spaziergang; sogar ums Haus zählt.',
      AppLanguage.fr: 'Une semaine, une courte marche chaque jour ; même autour de la maison compte.',
    },
    'programDailyWalkHabit': {
      AppLanguage.fa: 'پیاده‌روی روزانه',
      AppLanguage.en: 'Daily walk',
      AppLanguage.ar: 'مشي يومي',
      AppLanguage.es: 'Caminata diaria',
      AppLanguage.de: 'Täglicher Spaziergang',
      AppLanguage.fr: 'Marche quotidienne',
    },
    'programEnoughWaterTitle': {
      AppLanguage.fa: 'آب کافی',
      AppLanguage.en: 'Enough water',
      AppLanguage.ar: 'ماء كافٍ',
      AppLanguage.es: 'Agua suficiente',
      AppLanguage.de: 'Genug Wasser',
      AppLanguage.fr: 'Assez d\'eau',
    },
    'programEnoughWaterSubtitle': {
      AppLanguage.fa: 'یه هفته به خودت هم مثل گیاه‌هات آب بده؛ منظم و بی‌عجله.',
      AppLanguage.en: 'One week, water yourself like your plants; regular and unhurried.',
      AppLanguage.ar: 'أسبوع، اسقِ نفسك مثل نباتاتك؛ بانتظام وبلا عجلة.',
      AppLanguage.es: 'Una semana, riégate como a tus plantas; regular y sin prisa.',
      AppLanguage.de: 'Eine Woche, gieß dich wie deine Pflanzen; regelmäßig und ohne Eile.',
      AppLanguage.fr: 'Une semaine, arrose-toi comme tes plantes ; régulier et sans hâte.',
    },
    'programEnoughWaterHabit': {
      AppLanguage.fa: 'آب کافی خوردن',
      AppLanguage.en: 'Drinking enough water',
      AppLanguage.ar: 'شرب ماء كافٍ',
      AppLanguage.es: 'Beber agua suficiente',
      AppLanguage.de: 'Genug Wasser trinken',
      AppLanguage.fr: 'Boire assez d\'eau',
    },
    'programCalmBreathingTitle': {
      AppLanguage.fa: 'تنفس آرام',
      AppLanguage.en: 'Calm breathing',
      AppLanguage.ar: 'تنفس هادئ',
      AppLanguage.es: 'Respiración tranquila',
      AppLanguage.de: 'Ruhiges Atmen',
      AppLanguage.fr: 'Respiration calme',
    },
    'programCalmBreathingSubtitle': {
      AppLanguage.fa: 'بیست‌ویک روز، هر روز چند دقیقه تنفس آروم و بی‌حواس‌پرتی.',
      AppLanguage.en: 'Twenty-one days, a few minutes of calm breathing each day without distraction.',
      AppLanguage.ar: 'واحد وعشرون يومًا، دقائق تنفس هادئ كل يوم بلا تشتت.',
      AppLanguage.es: 'Veintiún días, unos minutos de respiración tranquila cada día sin distracción.',
      AppLanguage.de: 'Einundzwanzig Tage, jeden Tag ein paar Minuten ruhiges Atmen ohne Ablenkung.',
      AppLanguage.fr: 'Vingt et un jours, quelques minutes de respiration calme chaque jour sans distraction.',
    },
    'programCalmBreathingHabit': {
      AppLanguage.fa: 'تنفس آرام روزانه',
      AppLanguage.en: 'Daily calm breathing',
      AppLanguage.ar: 'تنفس هادئ يومي',
      AppLanguage.es: 'Respiración tranquila diaria',
      AppLanguage.de: 'Tägliches ruhiges Atmen',
      AppLanguage.fr: 'Respiration calme quotidienne',
    },
    'pathStartedPlantPrefix': {
      AppLanguage.fa: 'مسیر',
      AppLanguage.en: 'Path',
      AppLanguage.ar: 'مسار',
      AppLanguage.es: 'Ruta',
      AppLanguage.de: 'Weg',
      AppLanguage.fr: 'Chemin',
    },
    'pathStartedSuffix': {
      AppLanguage.fa: 'شروع شد؛ گیاه',
      AppLanguage.en: 'started; the plant',
      AppLanguage.ar: 'بدأ؛ نبات',
      AppLanguage.es: 'empezó; la planta',
      AppLanguage.de: 'gestartet; die Pflanze',
      AppLanguage.fr: 'commencé ; la plante',
    },
    'plantedInGardenSuffix': {
      AppLanguage.fa: 'توی باغت کاشته شد.',
      AppLanguage.en: 'was planted in your garden.',
      AppLanguage.ar: 'زُرع في حديقتك.',
      AppLanguage.es: 'se plantó en tu jardín.',
      AppLanguage.de: 'wurde in deinen Garten gepflanzt.',
      AppLanguage.fr: 'a été plantée dans ton jardin.',
    },
    'alreadyOnPath': {
      AppLanguage.fa: 'همین حالا روی این مسیری.',
      AppLanguage.en: 'You are already on this path.',
      AppLanguage.ar: 'أنت على هذا المسار الآن.',
      AppLanguage.es: 'Ya estás en esta ruta.',
      AppLanguage.de: 'Du bist schon auf diesem Weg.',
      AppLanguage.fr: 'Tu es déjà sur ce chemin.',
    },
    'pathPremiumFirstFree': {
      AppLanguage.fa: 'این مسیر پریمیومه؛ اولین چالشت رایگانه.',
      AppLanguage.en: 'This path is premium; your first challenge is free.',
      AppLanguage.ar: 'هذا المسار بريميوم؛ تحديك الأول مجاني.',
      AppLanguage.es: 'Esta ruta es premium; tu primer reto es gratis.',
      AppLanguage.de: 'Dieser Weg ist Premium; deine erste Herausforderung ist kostenlos.',
      AppLanguage.fr: 'Ce chemin est premium ; ton premier défi est gratuit.',
    },
    'freeGardenCapPremium': {
      AppLanguage.fa: 'باغ رایگان تا ۵ گیاه فعال داره؛ برای گیاه تازه پریمیوم لازمه.',
      AppLanguage.en: 'The free garden holds up to 5 active plants; a new plant needs premium.',
      AppLanguage.ar: 'الحديقة المجانية حتى ٥ نباتات نشطة؛ نبات جديد يحتاج بريميوم.',
      AppLanguage.es: 'El jardín gratis admite hasta 5 plantas activas; una nueva necesita premium.',
      AppLanguage.de: 'Der kostenlose Garten hat bis zu 5 aktive Pflanzen; eine neue braucht Premium.',
      AppLanguage.fr: 'Le jardin gratuit compte jusqu\'à 5 plantes actives ; une nouvelle demande le premium.',
    },
    'leftPathPrefix': {
      AppLanguage.fa: 'از مسیر',
      AppLanguage.en: 'You left the path',
      AppLanguage.ar: 'خرجت من مسار',
      AppLanguage.es: 'Saliste de la ruta',
      AppLanguage.de: 'Du hast den Weg verlassen',
      AppLanguage.fr: 'Tu as quitté le chemin',
    },
    'leftPathPlantSuffix': {
      AppLanguage.fa: 'اومدی بیرون؛ گیاه',
      AppLanguage.en: '; the plant',
      AppLanguage.ar: '؛ نبات',
      AppLanguage.es: '; la planta',
      AppLanguage.de: '; die Pflanze',
      AppLanguage.fr: '; la plante',
    },
    'plantStaysDeleteSuffix': {
      AppLanguage.fa: 'توی باغت می‌مونه و هر وقت خواستی می‌تونی حذفش کنی.',
      AppLanguage.en: 'stays in your garden and you can delete it whenever you want.',
      AppLanguage.ar: 'يبقى في حديقتك ويمكنك حذفه متى شئت.',
      AppLanguage.es: 'queda en tu jardín y puedes borrarla cuando quieras.',
      AppLanguage.de: 'bleibt in deinem Garten und du kannst sie jederzeit löschen.',
      AppLanguage.fr: 'reste dans ton jardin et tu peux la supprimer quand tu veux.',
    },
    'todayCheckinFailed': {
      AppLanguage.fa: 'ثبت امروز انجام نشد؛ دوباره تلاش کن.',
      AppLanguage.en: 'Today\'s check-in did not go through; try again.',
      AppLanguage.ar: 'لم يتم تسجيل اليوم؛ حاول مرة أخرى.',
      AppLanguage.es: 'El registro de hoy no se hizo; inténtalo otra vez.',
      AppLanguage.de: 'Das heutige Abhaken ging nicht durch; versuch es erneut.',
      AppLanguage.fr: 'L\'enregistrement d\'aujourd\'hui a échoué ; réessaie.',
    },
    'wellDoneTodayPathPrefix': {
      AppLanguage.fa: 'آفرین! امروزِ مسیر',
      AppLanguage.en: 'Well done! Today on the path',
      AppLanguage.ar: 'أحسنت! اليوم في مسار',
      AppLanguage.es: '¡Bien hecho! Hoy en la ruta',
      AppLanguage.de: 'Gut gemacht! Heute auf dem Weg',
      AppLanguage.fr: 'Bravo ! Aujourd\'hui sur le chemin',
    },
    'recordedSuffix': {
      AppLanguage.fa: 'ثبت شد.',
      AppLanguage.en: 'was recorded.',
      AppLanguage.ar: 'تم تسجيله.',
      AppLanguage.es: 'se registró.',
      AppLanguage.de: 'wurde erfasst.',
      AppLanguage.fr: 'a été enregistré.',
    },
    'pathFinishedSuffix': {
      AppLanguage.fa: 'تموم شد',
      AppLanguage.en: 'finished',
      AppLanguage.ar: 'انتهى',
      AppLanguage.es: 'terminó',
      AppLanguage.de: 'geschafft',
      AppLanguage.fr: 'terminé',
    },
    'daysWithPlantSuffix': {
      AppLanguage.fa: 'روز رو با گیاه',
      AppLanguage.en: 'days with the plant',
      AppLanguage.ar: 'أيام مع نبات',
      AppLanguage.es: 'días con la planta',
      AppLanguage.de: 'Tage mit der Pflanze',
      AppLanguage.fr: 'jours avec la plante',
    },
    'bloomedPlantStaysSuffix': {
      AppLanguage.fa: 'رفتی و به گل رسیدی. گیاهت توی باغ می‌مونه؛ اگه دوست داشتی، آبیاریش رو ادامه بده.',
      AppLanguage.en: 'and reached bloom. Your plant stays in the garden; keep watering it if you like.',
      AppLanguage.ar: 'ووصلت إلى التفتح. نباتك يبقى في الحديقة؛ تابع سقيه إن أحببت.',
      AppLanguage.es: 'y llegaste a florecer. Tu planta queda en el jardín; sigue regándola si quieres.',
      AppLanguage.de: 'und kamst zur Blüte. Deine Pflanze bleibt im Garten; gieß sie weiter, wenn du magst.',
      AppLanguage.fr: 'et tu as atteint la floraison. Ta plante reste au jardin ; continue de l\'arroser si tu veux.',
    },
    'heroDaysDonePathSuffix': {
      AppLanguage.fa: 'روزِ مسیر',
      AppLanguage.en: 'days of the path',
      AppLanguage.ar: 'أيام مسار',
      AppLanguage.es: 'días de la ruta',
      AppLanguage.de: 'Tage des Weges',
      AppLanguage.fr: 'jours du chemin',
    },
    'heroDonePathWaitsSuffix': {
      AppLanguage.fa: 'انجام شده؛ مسیر منتظر توئه',
      AppLanguage.en: 'done; the path waits for you',
      AppLanguage.ar: 'منجزة؛ المسار ينتظرك',
      AppLanguage.es: 'hechos; la ruta te espera',
      AppLanguage.de: 'geschafft; der Weg wartet auf dich',
      AppLanguage.fr: 'faits ; le chemin t\'attend',
    },
    'heroActivePath': {
      AppLanguage.fa: 'مسیر فعال داری',
      AppLanguage.en: 'You have an active path',
      AppLanguage.ar: 'لديك مسار نشط',
      AppLanguage.es: 'Tienes una ruta activa',
      AppLanguage.de: 'Du hast einen aktiven Weg',
      AppLanguage.fr: 'Tu as un chemin actif',
    },
    'heroBloomedWellDone': {
      AppLanguage.fa: 'مسیر رو به گل رسوندی؛ آفرین به تو',
      AppLanguage.en: 'You brought a path to bloom; well done',
      AppLanguage.ar: 'أوصلت مسارًا إلى التفتح؛ أحسنت',
      AppLanguage.es: 'Llevaste una ruta a florecer; bien hecho',
      AppLanguage.de: 'Du hast einen Weg zur Blüte gebracht; gut gemacht',
      AppLanguage.fr: 'Tu as fait fleurir un chemin ; bravo',
    },
    'heroGrowthFirstFree': {
      AppLanguage.fa: 'مسیر رشد؛ اولین چالشت رایگانه',
      AppLanguage.en: 'Growth paths; your first challenge is free',
      AppLanguage.ar: 'مسارات نمو؛ تحديك الأول مجاني',
      AppLanguage.es: 'Rutas de crecimiento; tu primer reto es gratis',
      AppLanguage.de: 'Wachstumswege; deine erste Herausforderung ist kostenlos',
      AppLanguage.fr: 'Chemins de croissance ; ton premier défi est gratuit',
    },
    'gardenChallengesTitle': {
      AppLanguage.fa: 'چالش‌های باغ',
      AppLanguage.en: 'Garden challenges',
      AppLanguage.ar: 'تحديات الحديقة',
      AppLanguage.es: 'Retos del jardín',
      AppLanguage.de: 'Gartenherausforderungen',
      AppLanguage.fr: 'Défis du jardin',
    },
    'pickPathStepHint': {
      AppLanguage.fa: 'یه مسیر انتخاب کن؛ هر روز یه قدم.',
      AppLanguage.en: 'Pick a path; one step each day.',
      AppLanguage.ar: 'اختر مسارًا؛ خطوة كل يوم.',
      AppLanguage.es: 'Elige una ruta; un paso cada día.',
      AppLanguage.de: 'Wähle einen Weg; jeden Tag ein Schritt.',
      AppLanguage.fr: 'Choisis un chemin ; un pas chaque jour.',
    },
    'yourGrowthPathsEyebrow': {
      AppLanguage.fa: 'مسیرهای رشد تو',
      AppLanguage.en: 'Your growth paths',
      AppLanguage.ar: 'مسارات نموك',
      AppLanguage.es: 'Tus rutas de crecimiento',
      AppLanguage.de: 'Deine Wachstumswege',
      AppLanguage.fr: 'Tes chemins de croissance',
    },
    'activePathProgress': {
      AppLanguage.fa: 'پیشرفت مسیر فعال',
      AppLanguage.en: 'Active path progress',
      AppLanguage.ar: 'تقدم المسار النشط',
      AppLanguage.es: 'Progreso de la ruta activa',
      AppLanguage.de: 'Fortschritt des aktiven Weges',
      AppLanguage.fr: 'Progression du chemin actif',
    },
    'firstChallengeFreeRestPremium': {
      AppLanguage.fa: 'اولین چالشت رایگانه؛ بقیهٔ مسیرها با پریمیوم باز می‌شن.',
      AppLanguage.en: 'Your first challenge is free; the rest open with premium.',
      AppLanguage.ar: 'تحديك الأول مجاني؛ بقية المسارات تُفتح بالبريميوم.',
      AppLanguage.es: 'Tu primer reto es gratis; el resto se abre con premium.',
      AppLanguage.de: 'Deine erste Herausforderung ist kostenlos; der Rest öffnet sich mit Premium.',
      AppLanguage.fr: 'Ton premier défi est gratuit ; les autres s\'ouvrent avec le premium.',
    },
    'firstPathFreeReturnPremium': {
      AppLanguage.fa: 'مسیر اولت رایگانه و همیشه می‌تونی برگردی بهش؛ بقیهٔ مسیرها با پریمیوم باز می‌شن.',
      AppLanguage.en: 'Your first path is free and you can always return to it; the rest open with premium.',
      AppLanguage.ar: 'مسارك الأول مجاني ويمكنك العودة إليه دائمًا؛ البقية تُفتح بالبريميوم.',
      AppLanguage.es: 'Tu primera ruta es gratis y siempre puedes volver; el resto se abre con premium.',
      AppLanguage.de: 'Dein erster Weg ist kostenlos und du kannst immer zurück; der Rest öffnet sich mit Premium.',
      AppLanguage.fr: 'Ton premier chemin est gratuit et tu peux toujours y revenir ; les autres s\'ouvrent avec le premium.',
    },
    'pathPlantPrefix': {
      AppLanguage.fa: 'گیاه مسیر',
      AppLanguage.en: 'Path plant',
      AppLanguage.ar: 'نبات مسار',
      AppLanguage.es: 'Planta de la ruta',
      AppLanguage.de: 'Wegpflanze',
      AppLanguage.fr: 'Plante du chemin',
    },
    'stageCommaWord': {
      AppLanguage.fa: 'مرحله',
      AppLanguage.en: 'stage',
      AppLanguage.ar: 'مرحلة',
      AppLanguage.es: 'etapa',
      AppLanguage.de: 'Stufe',
      AppLanguage.fr: 'étape',
    },
    'daySuffixWord': {
      AppLanguage.fa: 'روزه',
      AppLanguage.en: 'days',
      AppLanguage.ar: 'أيام',
      AppLanguage.es: 'días',
      AppLanguage.de: 'Tage',
      AppLanguage.fr: 'jours',
    },
    'premiumWord': {
      AppLanguage.fa: 'پریمیوم',
      AppLanguage.en: 'Premium',
      AppLanguage.ar: 'بريميوم',
      AppLanguage.es: 'Premium',
      AppLanguage.de: 'Premium',
      AppLanguage.fr: 'Premium',
    },
    'inProgressWord': {
      AppLanguage.fa: 'در حال انجام',
      AppLanguage.en: 'In progress',
      AppLanguage.ar: 'قيد التنفيذ',
      AppLanguage.es: 'En curso',
      AppLanguage.de: 'Läuft',
      AppLanguage.fr: 'En cours',
    },
    'bloomedWord': {
      AppLanguage.fa: 'به گل رسیده',
      AppLanguage.en: 'Bloomed',
      AppLanguage.ar: 'تفتح',
      AppLanguage.es: 'Floreció',
      AppLanguage.de: 'Geblüht',
      AppLanguage.fr: 'Fleuri',
    },
    'thisPathPlantPrefix': {
      AppLanguage.fa: 'گیاه این مسیر:',
      AppLanguage.en: 'This path\'s plant:',
      AppLanguage.ar: 'نبات هذا المسار:',
      AppLanguage.es: 'Planta de esta ruta:',
      AppLanguage.de: 'Pflanze dieses Weges:',
      AppLanguage.fr: 'Plante de ce chemin :',
    },
    'completedBloomedPath': {
      AppLanguage.fa: 'این مسیر رو تموم کردی و به گل رسوندی.',
      AppLanguage.en: 'You finished this path and brought it to bloom.',
      AppLanguage.ar: 'أنهيت هذا المسار وأوصلته إلى التفتح.',
      AppLanguage.es: 'Terminaste esta ruta y la llevaste a florecer.',
      AppLanguage.de: 'Du hast diesen Weg beendet und zur Blüte gebracht.',
      AppLanguage.fr: 'Tu as terminé ce chemin et l\'as fait fleurir.',
    },
    'pathPlantDeletedHint': {
      AppLanguage.fa: 'گیاه این مسیر از باغ حذف شده. می‌تونی از مسیر بیای بیرون و هر وقت خواستی دوباره شروعش کنی.',
      AppLanguage.en: 'This path\'s plant was deleted from the garden. You can leave the path and restart whenever you want.',
      AppLanguage.ar: 'حُذف نبات هذا المسار من الحديقة. يمكنك الخروج والبدء مجددًا متى شئت.',
      AppLanguage.es: 'La planta de esta ruta se borró del jardín. Puedes salir y reiniciar cuando quieras.',
      AppLanguage.de: 'Die Pflanze dieses Weges wurde aus dem Garten gelöscht. Du kannst den Weg verlassen und jederzeit neu starten.',
      AppLanguage.fr: 'La plante de ce chemin a été supprimée du jardin. Tu peux quitter et recommencer quand tu veux.',
    },
    'pathProgressPrefix': {
      AppLanguage.fa: 'پیشرفت مسیر',
      AppLanguage.en: 'Path progress',
      AppLanguage.ar: 'تقدم مسار',
      AppLanguage.es: 'Progreso de la ruta',
      AppLanguage.de: 'Wegfortschritt',
      AppLanguage.fr: 'Progression du chemin',
    },
    'daysDoneSuffix': {
      AppLanguage.fa: 'روز انجام شده',
      AppLanguage.en: 'days done',
      AppLanguage.ar: 'أيام منجزة',
      AppLanguage.es: 'días hechos',
      AppLanguage.de: 'Tage geschafft',
      AppLanguage.fr: 'jours faits',
    },
    'todayRecordedWellDoneSuffix': {
      AppLanguage.fa: '؛ امروز هم ثبت شده، آفرین!',
      AppLanguage.en: '; today is recorded too, well done!',
      AppLanguage.ar: '؛ اليوم مسجل أيضًا، أحسنت!',
      AppLanguage.es: '; hoy también está registrado, ¡bien hecho!',
      AppLanguage.de: '; heute ist auch erfasst, gut gemacht!',
      AppLanguage.fr: '; aujourd\'hui aussi est enregistré, bravo !',
    },
    'didItTodayLabel': {
      AppLanguage.fa: 'امروز انجامش دادم',
      AppLanguage.en: 'I did it today',
      AppLanguage.ar: 'فعلته اليوم',
      AppLanguage.es: 'Lo hice hoy',
      AppLanguage.de: 'Ich habe es heute gemacht',
      AppLanguage.fr: 'Je l\'ai fait aujourd\'hui',
    },
    'leavePathLabel': {
      AppLanguage.fa: 'از مسیر بیام بیرون',
      AppLanguage.en: 'Leave the path',
      AppLanguage.ar: 'أخرج من المسار',
      AppLanguage.es: 'Salir de la ruta',
      AppLanguage.de: 'Weg verlassen',
      AppLanguage.fr: 'Quitter le chemin',
    },
    'startWithPremiumLabel': {
      AppLanguage.fa: 'با پریمیوم شروعش کن',
      AppLanguage.en: 'Start it with premium',
      AppLanguage.ar: 'ابدأه بالبريميوم',
      AppLanguage.es: 'Empieza con premium',
      AppLanguage.de: 'Mit Premium starten',
      AppLanguage.fr: 'Commencer avec le premium',
    },
    'startThisPathLabel': {
      AppLanguage.fa: 'شروع این مسیر',
      AppLanguage.en: 'Start this path',
      AppLanguage.ar: 'ابدأ هذا المسار',
      AppLanguage.es: 'Empezar esta ruta',
      AppLanguage.de: 'Diesen Weg starten',
      AppLanguage.fr: 'Commencer ce chemin',
    },
    'restartItLabel': {
      AppLanguage.fa: 'دوباره شروعش کن',
      AppLanguage.en: 'Start it again',
      AppLanguage.ar: 'ابدأه مجددًا',
      AppLanguage.es: 'Empezar otra vez',
      AppLanguage.de: 'Erneut starten',
      AppLanguage.fr: 'Recommencer',
    },
    'onPathPrefix': {
      AppLanguage.fa: 'روی مسیر',
      AppLanguage.en: 'You are on the path',
      AppLanguage.ar: 'أنت على مسار',
      AppLanguage.es: 'Estás en la ruta',
      AppLanguage.de: 'Du bist auf dem Weg',
      AppLanguage.fr: 'Tu es sur le chemin',
    },
    'continueItSuffix': {
      AppLanguage.fa: 'ی؛ ادامه‌ش بده.',
      AppLanguage.en: '; keep going.',
      AppLanguage.ar: '؛ تابع.',
      AppLanguage.es: '; sigue.',
      AppLanguage.de: '; mach weiter.',
      AppLanguage.fr: '; continue.',
    },
    'pathsBloomedPickNewSuffix': {
      AppLanguage.fa: 'مسیر رو به گل رسوندی؛ یه مسیر تازه انتخاب کن.',
      AppLanguage.en: 'paths brought to bloom; pick a fresh path.',
      AppLanguage.ar: 'مسارات أوصلتها للتفتح؛ اختر مسارًا جديدًا.',
      AppLanguage.es: 'rutas llevadas a florecer; elige una nueva.',
      AppLanguage.de: 'Wege zur Blüte gebracht; wähle einen neuen.',
      AppLanguage.fr: 'chemins menés à la floraison ; choisis-en un nouveau.',
    },
    'paths721FirstFree': {
      AppLanguage.fa: 'مسیرهای ۷ و ۲۱ روزه؛ اولین چالشت رایگانه.',
      AppLanguage.en: '7 and 21 day paths; your first challenge is free.',
      AppLanguage.ar: 'مسارات ٧ و٢١ يومًا؛ تحديك الأول مجاني.',
      AppLanguage.es: 'Rutas de 7 y 21 días; tu primer reto es gratis.',
      AppLanguage.de: '7- und 21-Tage-Wege; deine erste Herausforderung ist kostenlos.',
      AppLanguage.fr: 'Chemins de 7 et 21 jours ; ton premier défi est gratuit.',
    },
    'foodLogDeletedMessage': {
      AppLanguage.fa: 'ثبت غذا حذف شد.',
      AppLanguage.en: 'Food log deleted.',
      AppLanguage.ar: 'حُذف تسجيل الطعام.',
      AppLanguage.es: 'Registro de comida eliminado.',
      AppLanguage.de: 'Essenseintrag gelöscht.',
      AppLanguage.fr: 'Enregistrement supprimé.',
    },
    'nutritionAddFood': {
      AppLanguage.fa: 'ثبت غذا',
      AppLanguage.en: 'Log food',
      AppLanguage.ar: 'تسجيل طعام',
      AppLanguage.es: 'Registrar comida',
      AppLanguage.de: 'Essen erfassen',
      AppLanguage.fr: 'Enregistrer un aliment',
    },
    'nutritionCustomLabel': {
      AppLanguage.fa: 'سفارشی',
      AppLanguage.en: 'Custom',
      AppLanguage.ar: 'مخصص',
      AppLanguage.es: 'Personalizado',
      AppLanguage.de: 'Benutzerdefiniert',
      AppLanguage.fr: 'Personnalisé',
    },
    'nutritionEstimatedLabel': {
      AppLanguage.fa: 'تخمینی',
      AppLanguage.en: 'Estimated',
      AppLanguage.ar: 'تقديري',
      AppLanguage.es: 'Estimado',
      AppLanguage.de: 'Geschätzt',
      AppLanguage.fr: 'Estimé',
    },
    'nutritionFoodCount': {
      AppLanguage.fa: 'غذا در پایگاه',
      AppLanguage.en: 'foods in the database',
      AppLanguage.ar: 'أطعمة في القاعدة',
      AppLanguage.es: 'alimentos en la base',
      AppLanguage.de: 'Lebensmittel in der Datenbank',
      AppLanguage.fr: 'aliments dans la base',
    },
    'nutritionNoLogs': {
      AppLanguage.fa: 'امروز هنوز غذایی ثبت نشده است.',
      AppLanguage.en: 'No food logged today yet.',
      AppLanguage.ar: 'لم يُسجل طعام اليوم بعد.',
      AppLanguage.es: 'Aún no hay comida registrada hoy.',
      AppLanguage.de: 'Heute noch kein Essen erfasst.',
      AppLanguage.fr: 'Aucun aliment enregistré aujourd\'hui.',
    },
    'nutritionNoLogsHint': {
      AppLanguage.fa: 'با دکمه «ثبت غذا» اولین وعده امروز را ثبت کن.',
      AppLanguage.en: 'Use the Log food button to record today\'s first meal.',
      AppLanguage.ar: 'استخدم زر تسجيل الطعام لتسجيل أول وجبة اليوم.',
      AppLanguage.es: 'Usa el botón Registrar comida para la primera comida de hoy.',
      AppLanguage.de: 'Nutze die Schaltfläche Essen erfassen für die erste Mahlzeit heute.',
      AppLanguage.fr: 'Utilise le bouton Enregistrer pour le premier repas du jour.',
    },
    'nutritionNoTarget': {
      AppLanguage.fa: 'هدف کالری تعیین نشده است؛ در تنظیمات تغذیه هدف دستی بگذار.',
      AppLanguage.en: 'No calorie target is set; set a manual target in nutrition settings.',
      AppLanguage.ar: 'لا هدف سعرات؛ ضع هدفًا يدويًا في إعدادات التغذية.',
      AppLanguage.es: 'No hay objetivo de calorías; pon uno manual en ajustes de nutrición.',
      AppLanguage.de: 'Kein Kalorienziel gesetzt; setze ein manuelles Ziel in den Ernährungseinstellungen.',
      AppLanguage.fr: 'Aucun objectif calorique ; définis-en un manuel dans les réglages nutrition.',
    },
    'nutritionNoWeight': {
      AppLanguage.fa: 'هنوز وزنی ثبت نشده است.',
      AppLanguage.en: 'No weight recorded yet.',
      AppLanguage.ar: 'لم يُسجل وزن بعد.',
      AppLanguage.es: 'Aún no hay peso registrado.',
      AppLanguage.de: 'Noch kein Gewicht erfasst.',
      AppLanguage.fr: 'Aucun poids enregistré.',
    },
    'nutritionSafetyNote': {
      AppLanguage.fa: 'این برنامه جایگزین پزشک یا متخصص تغذیه نیست. اگه دیابت، بیماری کلیوی، بیماری قلبی، اختلال خوردن، بارداری یا شیردهی، یا هر بیماری دیگه‌ای داری، پیش از شروع هر رژیم با پزشک/متخصص تغذیه مشورت کن.',
      AppLanguage.en: 'This app does not replace a doctor or dietitian. If you have diabetes, kidney or heart disease, an eating disorder, are pregnant or breastfeeding, or have any other condition, consult a doctor or dietitian before starting any diet.',
      AppLanguage.ar: 'هذا التطبيق لا يحل محل طبيب أو أخصائي تغذية. إن كان لديك سكري أو مرض كلى أو قلب أو اضطراب أكل أو حمل أو رضاعة أو أي حالة أخرى، استشر طبيبًا أو أخصائي تغذية قبل أي حمية.',
      AppLanguage.es: 'Esta app no sustituye a un médico o dietista. Si tienes diabetes, enfermedad renal o cardíaca, un trastorno alimentario, embarazo o lactancia, o cualquier otra condición, consulta a un médico o dietista antes de cualquier dieta.',
      AppLanguage.de: 'Diese App ersetzt keinen Arzt oder Ernährungsberater. Bei Diabetes, Nieren- oder Herzerkrankung, Essstörung, Schwangerschaft oder Stillzeit oder jeder anderen Erkrankung konsultiere vor jeder Diät einen Arzt oder Ernährungsberater.',
      AppLanguage.fr: 'Cette app ne remplace pas un médecin ou un diététicien. En cas de diabète, maladie rénale ou cardiaque, trouble alimentaire, grossesse ou allaitement, ou toute autre condition, consulte un médecin ou un diététicien avant tout régime.',
    },
    'nutritionSectionToday': {
      AppLanguage.fa: 'امروز',
      AppLanguage.en: 'Today',
      AppLanguage.ar: 'اليوم',
      AppLanguage.es: 'Hoy',
      AppLanguage.de: 'Heute',
      AppLanguage.fr: 'Aujourd\'hui',
    },
    'nutritionSectionWeightWater': {
      AppLanguage.fa: 'وزن و آب',
      AppLanguage.en: 'Weight and water',
      AppLanguage.ar: 'الوزن والماء',
      AppLanguage.es: 'Peso y agua',
      AppLanguage.de: 'Gewicht und Wasser',
      AppLanguage.fr: 'Poids et eau',
    },
    'nutritionTargetCarbsLabel': {
      AppLanguage.fa: 'هدف کربوهیدرات روزانه (گرم)',
      AppLanguage.en: 'Daily carbohydrate target (grams)',
      AppLanguage.ar: 'هدف الكربوهيدرات اليومي (غرام)',
      AppLanguage.es: 'Objetivo diario de carbohidratos (gramos)',
      AppLanguage.de: 'Tägliches Kohlenhydratziel (Gramm)',
      AppLanguage.fr: 'Objectif quotidien de glucides (grammes)',
    },
    'nutritionTargetFatLabel': {
      AppLanguage.fa: 'هدف چربی روزانه (گرم)',
      AppLanguage.en: 'Daily fat target (grams)',
      AppLanguage.ar: 'هدف الدهون اليومي (غرام)',
      AppLanguage.es: 'Objetivo diario de grasa (gramos)',
      AppLanguage.de: 'Tägliches Fettziel (Gramm)',
      AppLanguage.fr: 'Objectif quotidien de lipides (grammes)',
    },
    'nutritionTargetKcalLabel': {
      AppLanguage.fa: 'هدف کالری روزانه',
      AppLanguage.en: 'Daily calorie target',
      AppLanguage.ar: 'هدف السعرات اليومي',
      AppLanguage.es: 'Objetivo diario de calorías',
      AppLanguage.de: 'Tägliches Kalorienziel',
      AppLanguage.fr: 'Objectif calorique quotidien',
    },
    'nutritionTargetProteinLabel': {
      AppLanguage.fa: 'هدف پروتئین روزانه (گرم)',
      AppLanguage.en: 'Daily protein target (grams)',
      AppLanguage.ar: 'هدف البروتين اليومي (غرام)',
      AppLanguage.es: 'Objetivo diario de proteína (gramos)',
      AppLanguage.de: 'Tägliches Proteinziel (Gramm)',
      AppLanguage.fr: 'Objectif quotidien de protéines (grammes)',
    },
    'nutritionTargetWaterLabel': {
      AppLanguage.fa: 'هدف آب روزانه (میلی‌لیتر)',
      AppLanguage.en: 'Daily water target (milliliters)',
      AppLanguage.ar: 'هدف الماء اليومي (مليلتر)',
      AppLanguage.es: 'Objetivo diario de agua (mililitros)',
      AppLanguage.de: 'Tägliches Wasserziel (Milliliter)',
      AppLanguage.fr: 'Objectif quotidien d\'eau (millilitres)',
    },
    'nutritionTargetsSaved': {
      AppLanguage.fa: 'هدف‌ها ذخیره شد.',
      AppLanguage.en: 'Targets saved.',
      AppLanguage.ar: 'حُفظت الأهداف.',
      AppLanguage.es: 'Objetivos guardados.',
      AppLanguage.de: 'Ziele gespeichert.',
      AppLanguage.fr: 'Objectifs enregistrés.',
    },
    'nutritionTargetsSubtitle': {
      AppLanguage.fa: 'هدف کالری و ماکرو را خودت تعیین می‌کنی؛ برنامه‌ریز هوشمند در زیرفاز بعد می‌آید.',
      AppLanguage.en: 'You set calorie and macro targets yourself; the smart planner comes in a later phase.',
      AppLanguage.ar: 'أنت تحدد أهداف السعرات والماكرو؛ المخطط الذكي يأتي في مرحلة لاحقة.',
      AppLanguage.es: 'Tú defines los objetivos de calorías y macros; el planificador inteligente llega en una fase posterior.',
      AppLanguage.de: 'Du setzt Kalorien- und Makroziele selbst; der smarte Planer kommt in einer späteren Phase.',
      AppLanguage.fr: 'Tu définis toi-même les objectifs caloriques et macros ; le planificateur intelligent viendra plus tard.',
    },
    'nutritionTargetsTitle': {
      AppLanguage.fa: 'هدف‌های دستی تغذیه',
      AppLanguage.en: 'Manual nutrition targets',
      AppLanguage.ar: 'أهداف التغذية اليدوية',
      AppLanguage.es: 'Objetivos manuales de nutrición',
      AppLanguage.de: 'Manuelle Ernährungsziele',
      AppLanguage.fr: 'Objectifs nutritionnels manuels',
    },
    'nutritionTrend7': {
      AppLanguage.fa: 'روند ۷ روزه',
      AppLanguage.en: '7-day trend',
      AppLanguage.ar: 'اتجاه ٧ أيام',
      AppLanguage.es: 'Tendencia de 7 días',
      AppLanguage.de: '7-Tage-Trend',
      AppLanguage.fr: 'Tendance sur 7 jours',
    },
    'nutritionWaterAdd': {
      AppLanguage.fa: 'افزودن آب',
      AppLanguage.en: 'Add water',
      AppLanguage.ar: 'إضافة ماء',
      AppLanguage.es: 'Añadir agua',
      AppLanguage.de: 'Wasser hinzufügen',
      AppLanguage.fr: 'Ajouter de l\'eau',
    },
    'nutritionWaterCustomLabel': {
      AppLanguage.fa: 'مقدار (میلی‌لیتر)',
      AppLanguage.en: 'Amount (milliliters)',
      AppLanguage.ar: 'الكمية (مليلتر)',
      AppLanguage.es: 'Cantidad (mililitros)',
      AppLanguage.de: 'Menge (Milliliter)',
      AppLanguage.fr: 'Quantité (millilitres)',
    },
    'nutritionWaterGlass': {
      AppLanguage.fa: '+۱ لیوان (۲۵۰ میلی‌لیتر)',
      AppLanguage.en: '+1 glass (250 milliliters)',
      AppLanguage.ar: '+١ كوب (٢٥٠ مليلتر)',
      AppLanguage.es: '+1 vaso (250 mililitros)',
      AppLanguage.de: '+1 Glas (250 Milliliter)',
      AppLanguage.fr: '+1 verre (250 millilitres)',
    },
    'nutritionWaterLogged': {
      AppLanguage.fa: 'آب ثبت شد.',
      AppLanguage.en: 'Water recorded.',
      AppLanguage.ar: 'سُجل الماء.',
      AppLanguage.es: 'Agua registrada.',
      AppLanguage.de: 'Wasser erfasst.',
      AppLanguage.fr: 'Eau enregistrée.',
    },
    'nutritionWaterTargetNote': {
      AppLanguage.fa: 'هدف پیش‌فرض ۲٬۰۰۰ میلی‌لیتر است؛ می‌توانی آن را تغییر دهی.',
      AppLanguage.en: 'The default target is 2,000 milliliters; you can change it.',
      AppLanguage.ar: 'الهدف الافتراضي ٢٠٠٠ مليلتر؛ يمكنك تغييره.',
      AppLanguage.es: 'El objetivo predeterminado es 2.000 mililitros; puedes cambiarlo.',
      AppLanguage.de: 'Das Standardziel ist 2.000 Milliliter; du kannst es ändern.',
      AppLanguage.fr: 'L\'objectif par défaut est de 2 000 millilitres ; tu peux le changer.',
    },
    'nutritionWaterTitle': {
      AppLanguage.fa: 'آب',
      AppLanguage.en: 'Water',
      AppLanguage.ar: 'الماء',
      AppLanguage.es: 'Agua',
      AppLanguage.de: 'Wasser',
      AppLanguage.fr: 'Eau',
    },
    'nutritionWeightChangeWeek': {
      AppLanguage.fa: 'تغییر نسبت به هفته قبل',
      AppLanguage.en: 'Change vs last week',
      AppLanguage.ar: 'التغير عن الأسبوع الماضي',
      AppLanguage.es: 'Cambio vs semana pasada',
      AppLanguage.de: 'Änderung zur Vorwoche',
      AppLanguage.fr: 'Changement vs semaine dernière',
    },
    'nutritionWeightHint': {
      AppLanguage.fa: 'مثلاً ۷۸٫۵',
      AppLanguage.en: 'e.g. 78.5',
      AppLanguage.ar: 'مثلًا ٧٨٫٥',
      AppLanguage.es: 'ej.: 78,5',
      AppLanguage.de: 'z. B. 78,5',
      AppLanguage.fr: 'ex. : 78,5',
    },
    'nutritionWeightLabel': {
      AppLanguage.fa: 'وزن (کیلوگرم)',
      AppLanguage.en: 'Weight (kilograms)',
      AppLanguage.ar: 'الوزن (كيلوغرام)',
      AppLanguage.es: 'Peso (kilogramos)',
      AppLanguage.de: 'Gewicht (Kilogramm)',
      AppLanguage.fr: 'Poids (kilogrammes)',
    },
    'nutritionWeightLog': {
      AppLanguage.fa: 'ثبت وزن',
      AppLanguage.en: 'Log weight',
      AppLanguage.ar: 'تسجيل الوزن',
      AppLanguage.es: 'Registrar peso',
      AppLanguage.de: 'Gewicht erfassen',
      AppLanguage.fr: 'Enregistrer le poids',
    },
    'nutritionWeightLogged': {
      AppLanguage.fa: 'وزن ثبت شد.',
      AppLanguage.en: 'Weight recorded.',
      AppLanguage.ar: 'سُجل الوزن.',
      AppLanguage.es: 'Peso registrado.',
      AppLanguage.de: 'Gewicht erfasst.',
      AppLanguage.fr: 'Poids enregistré.',
    },
    'nutritionWeightTitle': {
      AppLanguage.fa: 'وزن',
      AppLanguage.en: 'Weight',
      AppLanguage.ar: 'الوزن',
      AppLanguage.es: 'Peso',
      AppLanguage.de: 'Gewicht',
      AppLanguage.fr: 'Poids',
    },
    'nutritionAddCustomFood': {
      AppLanguage.fa: 'غذای سفارشی',
      AppLanguage.en: 'Custom food',
      AppLanguage.ar: 'طعام مخصص',
      AppLanguage.es: 'Alimento personalizado',
      AppLanguage.de: 'Eigenes Lebensmittel',
      AppLanguage.fr: 'Aliment personnalisé',
    },
    'nutritionAmountHint': {
      AppLanguage.fa: 'مثلاً ۱۵۰',
      AppLanguage.en: 'e.g. 150',
      AppLanguage.ar: 'مثلًا ١٥٠',
      AppLanguage.es: 'ej.: 150',
      AppLanguage.de: 'z. B. 150',
      AppLanguage.fr: 'ex. : 150',
    },
    'nutritionAmountLabel': {
      AppLanguage.fa: 'مقدار (گرم)',
      AppLanguage.en: 'Amount (grams)',
      AppLanguage.ar: 'الكمية (غرام)',
      AppLanguage.es: 'Cantidad (gramos)',
      AppLanguage.de: 'Menge (Gramm)',
      AppLanguage.fr: 'Quantité (grammes)',
    },
    'nutritionFoodLogged': {
      AppLanguage.fa: 'غذا ثبت شد.',
      AppLanguage.en: 'Food recorded.',
      AppLanguage.ar: 'سُجل الطعام.',
      AppLanguage.es: 'Comida registrada.',
      AppLanguage.de: 'Essen erfasst.',
      AppLanguage.fr: 'Aliment enregistré.',
    },
    'nutritionMealLabel': {
      AppLanguage.fa: 'وعده',
      AppLanguage.en: 'Meal',
      AppLanguage.ar: 'الوجبة',
      AppLanguage.es: 'Comida',
      AppLanguage.de: 'Mahlzeit',
      AppLanguage.fr: 'Repas',
    },
    'nutritionNoFoodFound': {
      AppLanguage.fa: 'غذایی با این نام پیدا نشد.',
      AppLanguage.en: 'No food with this name was found.',
      AppLanguage.ar: 'لم يُعثر على طعام بهذا الاسم.',
      AppLanguage.es: 'No se encontró alimento con este nombre.',
      AppLanguage.de: 'Kein Lebensmittel mit diesem Namen gefunden.',
      AppLanguage.fr: 'Aucun aliment avec ce nom.',
    },
    'nutritionSearchHint': {
      AppLanguage.fa: 'نام غذا را جست‌وجو کن…',
      AppLanguage.en: 'Search food name…',
      AppLanguage.ar: 'ابحث عن اسم الطعام…',
      AppLanguage.es: 'Busca el nombre del alimento…',
      AppLanguage.de: 'Lebensmittelname suchen…',
      AppLanguage.fr: 'Rechercher un aliment…',
    },
    'nutritionUnitApproximate': {
      AppLanguage.fa: 'تقریبی',
      AppLanguage.en: 'Approximate',
      AppLanguage.ar: 'تقريبي',
      AppLanguage.es: 'Aproximado',
      AppLanguage.de: 'Ungefähr',
      AppLanguage.fr: 'Approximatif',
    },
    'infoLoadFailedTitle': {
      AppLanguage.fa: 'خواندن اطلاعات نشد',
      AppLanguage.en: 'Could not read the information',
      AppLanguage.ar: 'تعذرت قراءة المعلومات',
      AppLanguage.es: 'No se pudo leer la información',
      AppLanguage.de: 'Informationen konnten nicht gelesen werden',
      AppLanguage.fr: 'Impossible de lire les informations',
    },
    'nutritionEyebrow': {
      AppLanguage.fa: 'تغذیه',
      AppLanguage.en: 'Nutrition',
      AppLanguage.ar: 'التغذية',
      AppLanguage.es: 'Nutrición',
      AppLanguage.de: 'Ernährung',
      AppLanguage.fr: 'Nutrition',
    },
    'kilocalorieUnit': {
      AppLanguage.fa: 'کیلوکالری',
      AppLanguage.en: 'kilocalories',
      AppLanguage.ar: 'كيلوكالوري',
      AppLanguage.es: 'kilocalorías',
      AppLanguage.de: 'Kilokalorien',
      AppLanguage.fr: 'kilocalories',
    },
    'todayEnergyLabel': {
      AppLanguage.fa: 'انرژی امروز',
      AppLanguage.en: 'Today\'s energy',
      AppLanguage.ar: 'طاقة اليوم',
      AppLanguage.es: 'Energía de hoy',
      AppLanguage.de: 'Energie heute',
      AppLanguage.fr: 'Énergie du jour',
    },
    'waterMlTodayLabel': {
      AppLanguage.fa: 'میلی‌لیتر آب امروز',
      AppLanguage.en: 'milliliters of water today',
      AppLanguage.ar: 'مليلتر ماء اليوم',
      AppLanguage.es: 'mililitros de agua hoy',
      AppLanguage.de: 'Milliliter Wasser heute',
      AppLanguage.fr: 'millilitres d\'eau aujourd\'hui',
    },
    'kilocaloriesTodaySuffix': {
      AppLanguage.fa: 'کیلوکالری امروز',
      AppLanguage.en: 'kilocalories today',
      AppLanguage.ar: 'كيلوكالوري اليوم',
      AppLanguage.es: 'kilocalorías hoy',
      AppLanguage.de: 'Kilokalorien heute',
      AppLanguage.fr: 'kilocalories aujourd\'hui',
    },
    'percentOfYourGoalSuffix': {
      AppLanguage.fa: 'درصد از هدفت',
      AppLanguage.en: 'percent of your goal',
      AppLanguage.ar: 'بالمئة من هدفك',
      AppLanguage.es: 'por ciento de tu objetivo',
      AppLanguage.de: 'Prozent deines Ziels',
      AppLanguage.fr: 'pour cent de ton objectif',
    },
    'percentOfGoalPrefix': {
      AppLanguage.fa: 'درصد از هدف',
      AppLanguage.en: 'percent of the goal',
      AppLanguage.ar: 'بالمئة من الهدف',
      AppLanguage.es: 'por ciento del objetivo',
      AppLanguage.de: 'Prozent des Ziels',
      AppLanguage.fr: 'pour cent de l\'objectif',
    },
    'ofYourKcalGoalSuffix': {
      AppLanguage.fa: 'کیلوکالری هدفت',
      AppLanguage.en: 'kilocalories of your goal',
      AppLanguage.ar: 'كيلوكالوري من هدفك',
      AppLanguage.es: 'kilocalorías de tu objetivo',
      AppLanguage.de: 'Kilokalorien deines Ziels',
      AppLanguage.fr: 'kilocalories de ton objectif',
    },
    'todayFoodCategoriesTitle': {
      AppLanguage.fa: 'دسته‌های غذای امروز',
      AppLanguage.en: 'Today\'s food categories',
      AppLanguage.ar: 'فئات طعام اليوم',
      AppLanguage.es: 'Categorías de comida de hoy',
      AppLanguage.de: 'Essenskategorien heute',
      AppLanguage.fr: 'Catégories d\'aliments du jour',
    },
    'vegetablesLabel': {
      AppLanguage.fa: 'سبزیجات',
      AppLanguage.en: 'Vegetables',
      AppLanguage.ar: 'خضروات',
      AppLanguage.es: 'Verduras',
      AppLanguage.de: 'Gemüse',
      AppLanguage.fr: 'Légumes',
    },
    'carrotsRootsLabel': {
      AppLanguage.fa: 'هویج و ریشه‌ها',
      AppLanguage.en: 'Carrots and roots',
      AppLanguage.ar: 'جزر وجذور',
      AppLanguage.es: 'Zanahorias y raíces',
      AppLanguage.de: 'Karotten und Wurzeln',
      AppLanguage.fr: 'Carottes et racines',
    },
    'fruitLabel': {
      AppLanguage.fa: 'میوه',
      AppLanguage.en: 'Fruit',
      AppLanguage.ar: 'فاكهة',
      AppLanguage.es: 'Fruta',
      AppLanguage.de: 'Obst',
      AppLanguage.fr: 'Fruit',
    },
    'foodsLoggedTodaySuffix': {
      AppLanguage.fa: 'غذای ثبت‌شده امروز',
      AppLanguage.en: 'foods logged today',
      AppLanguage.ar: 'أطعمة مسجلة اليوم',
      AppLanguage.es: 'alimentos registrados hoy',
      AppLanguage.de: 'heute erfasste Lebensmittel',
      AppLanguage.fr: 'aliments enregistrés aujourd\'hui',
    },
    'waterTodayPrefix': {
      AppLanguage.fa: 'آب امروز',
      AppLanguage.en: 'water today',
      AppLanguage.ar: 'ماء اليوم',
      AppLanguage.es: 'agua hoy',
      AppLanguage.de: 'Wasser heute',
      AppLanguage.fr: 'eau aujourd\'hui',
    },
    'milliliterUnit': {
      AppLanguage.fa: 'میلی‌لیتر',
      AppLanguage.en: 'milliliters',
      AppLanguage.ar: 'مليلتر',
      AppLanguage.es: 'mililitros',
      AppLanguage.de: 'Milliliter',
      AppLanguage.fr: 'millilitres',
    },
    'todayFoodCompositionTitle': {
      AppLanguage.fa: 'ترکیب غذای امروز',
      AppLanguage.en: 'Today\'s food composition',
      AppLanguage.ar: 'تركيب طعام اليوم',
      AppLanguage.es: 'Composición de la comida de hoy',
      AppLanguage.de: 'Essenszusammensetzung heute',
      AppLanguage.fr: 'Composition des aliments du jour',
    },
    'proteinLabel': {
      AppLanguage.fa: 'پروتئین',
      AppLanguage.en: 'Protein',
      AppLanguage.ar: 'بروتين',
      AppLanguage.es: 'Proteína',
      AppLanguage.de: 'Protein',
      AppLanguage.fr: 'Protéines',
    },
    'carbsLabel': {
      AppLanguage.fa: 'کربوهیدرات',
      AppLanguage.en: 'Carbohydrates',
      AppLanguage.ar: 'كربوهيدرات',
      AppLanguage.es: 'Carbohidratos',
      AppLanguage.de: 'Kohlenhydrate',
      AppLanguage.fr: 'Glucides',
    },
    'fatLabel': {
      AppLanguage.fa: 'چربی',
      AppLanguage.en: 'Fat',
      AppLanguage.ar: 'دهون',
      AppLanguage.es: 'Grasa',
      AppLanguage.de: 'Fett',
      AppLanguage.fr: 'Lipides',
    },
    'todaySoilEmptyTitle': {
      AppLanguage.fa: 'خاک امروز هنوز خالیه',
      AppLanguage.en: 'Today\'s soil is still empty',
      AppLanguage.ar: 'تربة اليوم ما تزال فارغة',
      AppLanguage.es: 'La tierra de hoy aún está vacía',
      AppLanguage.de: 'Die Erde heute ist noch leer',
      AppLanguage.fr: 'La terre d\'aujourd\'hui est encore vide',
    },
    'gramUnit': {
      AppLanguage.fa: 'گرم',
      AppLanguage.en: 'grams',
      AppLanguage.ar: 'غرام',
      AppLanguage.es: 'gramos',
      AppLanguage.de: 'Gramm',
      AppLanguage.fr: 'grammes',
    },
    'weightTrendNeedTwoHint': {
      AppLanguage.fa: 'برای دیدن روند وزن، دست‌کم دو ثبت لازم داری؛ هر ثبت تازه، خاک باغت رو بهتر نشون می‌ده.',
      AppLanguage.en: 'To see the weight trend you need at least two records; each new record shows your garden soil better.',
      AppLanguage.ar: 'لرؤية اتجاه الوزن تحتاج تسجيلين على الأقل؛ كل تسجيل جديد يُظهر تربة حديقتك أفضل.',
      AppLanguage.es: 'Para ver la tendencia de peso necesitas al menos dos registros; cada registro nuevo muestra mejor la tierra de tu jardín.',
      AppLanguage.de: 'Für den Gewichtstrend brauchst du mindestens zwei Einträge; jeder neue zeigt deine Gartenerde besser.',
      AppLanguage.fr: 'Pour voir la tendance du poids, il faut au moins deux enregistrements ; chacun montre mieux la terre de ton jardin.',
    },
    'averageWeightTrendTitle': {
      AppLanguage.fa: 'روند میانگین وزن (کیلوگرم)',
      AppLanguage.en: 'Average weight trend (kilograms)',
      AppLanguage.ar: 'اتجاه متوسط الوزن (كيلوغرام)',
      AppLanguage.es: 'Tendencia del peso medio (kilogramos)',
      AppLanguage.de: 'Trend des Durchschnittsgewichts (Kilogramm)',
      AppLanguage.fr: 'Tendance du poids moyen (kilogrammes)',
    },
    'weightTrendFromPrefix': {
      AppLanguage.fa: 'روند وزن: از',
      AppLanguage.en: 'Weight trend: from',
      AppLanguage.ar: 'اتجاه الوزن: من',
      AppLanguage.es: 'Tendencia de peso: de',
      AppLanguage.de: 'Gewichtstrend: von',
      AppLanguage.fr: 'Tendance du poids : de',
    },
    'toWordWeight': {
      AppLanguage.fa: 'تا',
      AppLanguage.en: 'to',
      AppLanguage.ar: 'إلى',
      AppLanguage.es: 'a',
      AppLanguage.de: 'bis',
      AppLanguage.fr: 'à',
    },
    'kilogramUnit': {
      AppLanguage.fa: 'کیلوگرم',
      AppLanguage.en: 'kilograms',
      AppLanguage.ar: 'كيلوغرام',
      AppLanguage.es: 'kilogramos',
      AppLanguage.de: 'Kilogramm',
      AppLanguage.fr: 'kilogrammes',
    },
    'recordsSuffix': {
      AppLanguage.fa: 'ثبت',
      AppLanguage.en: 'records',
      AppLanguage.ar: 'تسجيلات',
      AppLanguage.es: 'registros',
      AppLanguage.de: 'Einträge',
      AppLanguage.fr: 'enregistrements',
    },
    'noWeightYetTitle': {
      AppLanguage.fa: 'هنوز وزنی ثبت نکردی',
      AppLanguage.en: 'You have not recorded weight yet',
      AppLanguage.ar: 'لم تسجل وزنًا بعد',
      AppLanguage.es: 'Aún no registraste peso',
      AppLanguage.de: 'Du hast noch kein Gewicht erfasst',
      AppLanguage.fr: 'Tu n\'as pas encore enregistré de poids',
    },
    'yourGardenSoilLabel': {
      AppLanguage.fa: 'خاک باغت',
      AppLanguage.en: 'Your garden soil',
      AppLanguage.ar: 'تربة حديقتك',
      AppLanguage.es: 'La tierra de tu jardín',
      AppLanguage.de: 'Deine Gartenerde',
      AppLanguage.fr: 'La terre de ton jardin',
    },
    'clearSelectionTooltip': {
      AppLanguage.fa: 'پاک‌کردن انتخاب',
      AppLanguage.en: 'Clear selection',
      AppLanguage.ar: 'مسح الاختيار',
      AppLanguage.es: 'Borrar selección',
      AppLanguage.de: 'Auswahl löschen',
      AppLanguage.fr: 'Effacer la sélection',
    },
    'kcalPer100gSuffix': {
      AppLanguage.fa: 'کیلوکالری / ۱۰۰ گرم',
      AppLanguage.en: 'kilocalories / 100 grams',
      AppLanguage.ar: 'كيلوكالوري / ١٠٠ غرام',
      AppLanguage.es: 'kilocalorías / 100 gramos',
      AppLanguage.de: 'Kilokalorien / 100 Gramm',
      AppLanguage.fr: 'kilocalories / 100 grammes',
    },
    'pieceUnitLabel': {
      AppLanguage.fa: 'عدد',
      AppLanguage.en: 'pieces',
      AppLanguage.ar: 'قطع',
      AppLanguage.es: 'piezas',
      AppLanguage.de: 'Stück',
      AppLanguage.fr: 'pièces',
    },
    'decreaseCountTooltip': {
      AppLanguage.fa: 'کم کردن تعداد',
      AppLanguage.en: 'Decrease count',
      AppLanguage.ar: 'إنقاص العدد',
      AppLanguage.es: 'Disminuir cantidad',
      AppLanguage.de: 'Anzahl verringern',
      AppLanguage.fr: 'Diminuer le nombre',
    },
    'countLabelPrefix': {
      AppLanguage.fa: 'تعداد:',
      AppLanguage.en: 'Count:',
      AppLanguage.ar: 'العدد:',
      AppLanguage.es: 'Cantidad:',
      AppLanguage.de: 'Anzahl:',
      AppLanguage.fr: 'Nombre :',
    },
    'increaseCountTooltip': {
      AppLanguage.fa: 'زیاد کردن تعداد',
      AppLanguage.en: 'Increase count',
      AppLanguage.ar: 'زيادة العدد',
      AppLanguage.es: 'Aumentar cantidad',
      AppLanguage.de: 'Anzahl erhöhen',
      AppLanguage.fr: 'Augmenter le nombre',
    },
    'per100gSuffix': {
      AppLanguage.fa: '(به‌ازای ۱۰۰ گرم)',
      AppLanguage.en: '(per 100 grams)',
      AppLanguage.ar: '(لكل ١٠٠ غرام)',
      AppLanguage.es: '(por 100 gramos)',
      AppLanguage.de: '(pro 100 Gramm)',
      AppLanguage.fr: '(pour 100 grammes)',
    },
    'sourcePrefix': {
      AppLanguage.fa: 'منبع:',
      AppLanguage.en: 'Source:',
      AppLanguage.ar: 'المصدر:',
      AppLanguage.es: 'Fuente:',
      AppLanguage.de: 'Quelle:',
      AppLanguage.fr: 'Source :',
    },
    'mealBreakfast': {
      AppLanguage.fa: 'صبحانه',
      AppLanguage.en: 'Breakfast',
      AppLanguage.ar: 'فطور',
      AppLanguage.es: 'Desayuno',
      AppLanguage.de: 'Frühstück',
      AppLanguage.fr: 'Petit-déjeuner',
    },
    'mealLunch': {
      AppLanguage.fa: 'ناهار',
      AppLanguage.en: 'Lunch',
      AppLanguage.ar: 'غداء',
      AppLanguage.es: 'Almuerzo',
      AppLanguage.de: 'Mittagessen',
      AppLanguage.fr: 'Déjeuner',
    },
    'mealDinner': {
      AppLanguage.fa: 'شام',
      AppLanguage.en: 'Dinner',
      AppLanguage.ar: 'عشاء',
      AppLanguage.es: 'Cena',
      AppLanguage.de: 'Abendessen',
      AppLanguage.fr: 'Dîner',
    },
    'mealSnack': {
      AppLanguage.fa: 'میان‌وعده',
      AppLanguage.en: 'Snack',
      AppLanguage.ar: 'وجبة خفيفة',
      AppLanguage.es: 'Tentempié',
      AppLanguage.de: 'Snack',
      AppLanguage.fr: 'Collation',
    },
    'mealDrink': {
      AppLanguage.fa: 'نوشیدنی',
      AppLanguage.en: 'Drink',
      AppLanguage.ar: 'مشروب',
      AppLanguage.es: 'Bebida',
      AppLanguage.de: 'Getränk',
      AppLanguage.fr: 'Boisson',
    },
    'inWord': {
      AppLanguage.fa: 'در',
      AppLanguage.en: 'in',
      AppLanguage.ar: 'في',
      AppLanguage.es: 'en',
      AppLanguage.de: 'in',
      AppLanguage.fr: 'en',
    },
  };

  static Iterable<String> get keys => _table.keys;

  /// Resolves a message key from a controller; unknown text
  /// (already-displayable) passes through unchanged.
  String text(String key) =>
      _table.containsKey(key) ? _get(key) : key;

  String _get(String key) =>
      _table[key]?[language] ?? _table[key]?[AppLanguage.en] ?? key;

  /// True when [key] has a real translation in [language] —
  /// used by tests so no shipped language silently falls back.
  static bool hasTranslation(String key, AppLanguage language) =>
      _table[key]?.containsKey(language) ?? false;

  String get overview => _get('overview');
  String get overviewSubtitle => _get('overviewSubtitle');
  String get appPlan => _get('appPlan');
  String get appGrowth => _get('appGrowth');
  String get appMoney => _get('appMoney');
  String get appBody => _get('appBody');
  String get appLearning => _get('appLearning');
  String get appPomodoro => _get('appPomodoro');
  String get switchApps => _get('switchApps');
  String get languageLabel => _get('language');
  String get languageHint => _get('languageHint');
  String get moneyBalanceMonth => _get('moneyBalanceMonth');
  String get noTransactionsMonth => _get('noTransactionsMonth');
  String get latestNote => _get('latestNote');
  String get noNotesYet => _get('noNotesYet');
  String get openTasksToday => _get('openTasksToday');
  String get habitsToday => _get('habitsToday');
  String get waterToday => _get('waterToday');
  String get focusToday => _get('focusToday');
  String get loading => _get('loading');
  String get save => _get('save');
  String get cancel => _get('cancel');
  String get retry => _get('retry');
  String get income => _get('income');
  String get expense => _get('expense');
  String get balance => _get('balance');
  String get thisMonth => _get('thisMonth');
  String get ledger => _get('ledger');
  String get quickAdd => _get('quickAdd');
  String get monthlyBudget => _get('monthlyBudget');
  String get monthlyExpenseBudget => _get('monthlyExpenseBudget');
  String get amountToman => _get('amountToman');
  String get csvExport => _get('csvExport');
  String get deleteTransaction => _get('deleteTransaction');
  String get amountNotFound => _get('amountNotFound');
  String get moneyExample => _get('moneyExample');
  String get csvCopied => _get('csvCopied');
  String get moneyLoadError => _get('moneyLoadError');
  String get moneyEmpty => _get('moneyEmpty');
  String get notesJournal => _get('notesJournal');
  String get note => _get('note');
  String get journal => _get('journal');
  String get todayJournal => _get('todayJournal');
  String get textExport => _get('textExport');
  String get writeHint => _get('writeHint');
  String get notesCopied => _get('notesCopied');
  String get notesLoadError => _get('notesLoadError');
  String get notesEmpty => _get('notesEmpty');
  String get deleteNote => _get('deleteNote');
  String get catFood => _get('catFood');
  String get catTransport => _get('catTransport');
  String get catHome => _get('catHome');
  String get catHealth => _get('catHealth');
  String get catEducation => _get('catEducation');
  String get catFun => _get('catFun');
  String get catSalary => _get('catSalary');
  String get catOther => _get('catOther');
  String get moneyOpenRetry => _get('moneyOpenRetry');
  String get notesOpenRetry => _get('notesOpenRetry');
  String get planShort => _get('planShort');
  String get growthShort => _get('growthShort');
  String get bodyShort => _get('bodyShort');
  String get learningShort => _get('learningShort');
  String get today => _get('today');
  String get health => _get('health');
  String get me => _get('me');
  String get settings => _get('settings');
  String get appearance => _get('appearance');
  String get textSize => _get('textSize');
  String get small => _get('small');
  String get normal => _get('normal');
  String get large => _get('large');
  String get reminders => _get('reminders');
  String get reminderReliability => _get('reminderReliability');
  String get reminderReliabilityHint => _get('reminderReliabilityHint');
  String get myApp => _get('myApp');
  String get coachAndQuit => _get('coachAndQuit');
  String get dataPrivacy => _get('dataPrivacy');
  String get privacy => _get('privacy');
  String get privacyHint => _get('privacyHint');
  String get advanced => _get('advanced');
  String get backgroundParticles => _get('backgroundParticles');
  String get backgroundParticlesHint => _get('backgroundParticlesHint');
  String get performanceMode => _get('performanceMode');
  String get auto => _get('auto');
  String get on => _get('on');
  String get off => _get('off');
  String get componentGallery => _get('componentGallery');
  String get devOnly => _get('devOnly');
  String get quickCapture => _get('quickCapture');
  String get quickCaptureHint => _get('quickCaptureHint');
  String get webPreviewBanner => _get('webPreviewBanner');
  String get lifeManagement => _get('lifeManagement');
  String get thirstyPlants => _get('thirstyPlants');
  String get todayTasks => _get('todayTasks');
  String get quickAddAction => _get('quickAddAction');
  String get deleteBackupFirst => _get('deleteBackupFirst');
  String get takeEncryptedBackup => _get('takeEncryptedBackup');
  String get encryptedBackupReady => _get('encryptedBackupReady');
  String get noBackupYetDelete => _get('noBackupYetDelete');
  String get deleteDriveCopyTitle => _get('deleteDriveCopyTitle');
  String get deleteDriveCopyHint => _get('deleteDriveCopyHint');
  String get driveUnreachableNothingDeleted => _get('driveUnreachableNothingDeleted');
  String get understood => _get('understood');
  String get privacyIntro => _get('privacyIntro');
  String get privacyLocal => _get('privacyLocal');
  String get privacyNoAds => _get('privacyNoAds');
  String get privacyPayment => _get('privacyPayment');
  String get privacyCrash => _get('privacyCrash');
  String get privacyReminders => _get('privacyReminders');
  String get privacyBackupFile => _get('privacyBackupFile');
  String get privacyPin => _get('privacyPin');
  String get privacyDelete => _get('privacyDelete');
  String get privacyAssistant => _get('privacyAssistant');
  String get privacyWeb => _get('privacyWeb');
  String get privacyFullText => _get('privacyFullText');
  String get yourAppSettings => _get('yourAppSettings');
  String get pinSet => _get('pinSet');
  String get crashTitle => _get('crashTitle');
  String get crashHint => _get('crashHint');
  String get saveFailedRetry => _get('saveFailedRetry');
  String get less => _get('less');
  String get more => _get('more');
  String get alarmSoundChime => _get('alarmSoundChime');
  String get alarmSoundRinging => _get('alarmSoundRinging');
  String get alarmSoundSubtitle => _get('alarmSoundSubtitle');
  String get alarmSoundTitle => _get('alarmSoundTitle');
  String get coachBufferLabel => _get('coachBufferLabel');
  String get coachCommuteLabel => _get('coachCommuteLabel');
  String get coachHabitRiskDaysLabel => _get('coachHabitRiskDaysLabel');
  String get coachMealsLabel => _get('coachMealsLabel');
  String get coachOverdueDaysLabel => _get('coachOverdueDaysLabel');
  String get coachThresholdsSubtitle => _get('coachThresholdsSubtitle');
  String get coachThresholdsTitle => _get('coachThresholdsTitle');
  String get dataStateValue => _get('dataStateValue');
  String get daysUnit => _get('daysUnit');
  String get delete => _get('delete');
  String get deleteConfirmBody => _get('deleteConfirmBody');
  String get deleteConfirmTitle => _get('deleteConfirmTitle');
  String get deleteLocalData => _get('deleteLocalData');
  String get deleteLocalDataSubtitle => _get('deleteLocalDataSubtitle');
  String get deletedMessage => _get('deletedMessage');
  String get minutesUnit => _get('minutesUnit');
  String get navQuit => _get('navQuit');
  String get notifications => _get('notifications');
  String get notificationsSubtitle => _get('notificationsSubtitle');
  String get notificationsSubtitleWeb => _get('notificationsSubtitleWeb');
  String get percentUnit => _get('percentUnit');
  String get quitDeleteAllConfirmBody => _get('quitDeleteAllConfirmBody');
  String get quitDeleteAllConfirmTitle => _get('quitDeleteAllConfirmTitle');
  String get quitDeleteAllDone => _get('quitDeleteAllDone');
  String get quitDeleteAllSubtitle => _get('quitDeleteAllSubtitle');
  String get quitDeleteAllTitle => _get('quitDeleteAllTitle');
  String get quitDiscreetSubtitle => _get('quitDiscreetSubtitle');
  String get quitDiscreetTitle => _get('quitDiscreetTitle');
  String get quitPinChange => _get('quitPinChange');
  String get quitPinRemove => _get('quitPinRemove');
  String get quitPinSet => _get('quitPinSet');
  String get quitPinSubtitle => _get('quitPinSubtitle');
  String get quitPinTitle => _get('quitPinTitle');
  String get reduceMotionSubtitle => _get('reduceMotionSubtitle');
  String get reduceMotionTitle => _get('reduceMotionTitle');
  String get reduceTransparencySubtitle => _get('reduceTransparencySubtitle');
  String get reduceTransparencyTitle => _get('reduceTransparencyTitle');
  String get remindersInexactBody => _get('remindersInexactBody');
  String get remindersOffBody => _get('remindersOffBody');
  String get remindersOffTitle => _get('remindersOffTitle');
  String get themeModeChoose => _get('themeModeChoose');
  String get version => _get('version');
  String get versionTagline => _get('versionTagline');
  String get coachAccept => _get('coachAccept');
  String get coachDismiss => _get('coachDismiss');
  String get coachEvidenceLabel => _get('coachEvidenceLabel');
  String get focusMinutesShort => _get('focusMinutesShort');
  String get focusSessionsUnit => _get('focusSessionsUnit');
  String get focusStartBreak => _get('focusStartBreak');
  String get hubLoading => _get('hubLoading');
  String get loadError => _get('loadError');
  String get ofLabel => _get('ofLabel');
  String get overdueLabel => _get('overdueLabel');
  String get priorityHigh => _get('priorityHigh');
  String get todayBestHabitStreak => _get('todayBestHabitStreak');
  String get todayCoachEmpty => _get('todayCoachEmpty');
  String get todayCoachOpen => _get('todayCoachOpen');
  String get todayCoachTitle => _get('todayCoachTitle');
  String get todayDayScore => _get('todayDayScore');
  String get todayDayScoreEmpty => _get('todayDayScoreEmpty');
  String get todayFocusBreakReady => _get('todayFocusBreakReady');
  String get todayFocusElapsed => _get('todayFocusElapsed');
  String get todayFocusIdleCaption => _get('todayFocusIdleCaption');
  String get todayFocusOpen => _get('todayFocusOpen');
  String get todayFocusPaused => _get('todayFocusPaused');
  String get todayFocusRemaining => _get('todayFocusRemaining');
  String get todayFocusResume => _get('todayFocusResume');
  String get todayFocusRunning => _get('todayFocusRunning');
  String get todayFocusStart => _get('todayFocusStart');
  String get todayFocusTitle => _get('todayFocusTitle');
  String get todayMoodHint => _get('todayMoodHint');
  String get todayMoodSaved => _get('todayMoodSaved');
  String get todayMoodTitle => _get('todayMoodTitle');
  String get todayMoreTasks => _get('todayMoreTasks');
  String get todayNoHabitStreak => _get('todayNoHabitStreak');
  String get todayRetry => _get('todayRetry');
  String get todayScoreCaptionSuffix => _get('todayScoreCaptionSuffix');
  String get todayTasksEmpty => _get('todayTasksEmpty');
  String get todayTasksTitle => _get('todayTasksTitle');
  String get viewAll => _get('viewAll');
  String get allTodayTasksDone => _get('allTodayTasksDone');
  String get nextTaskPrefix => _get('nextTaskPrefix');
  String get allPlantsWatered => _get('allPlantsWatered');
  String get plantsWaitingWater => _get('plantsWaitingWater');
  String get tasksSegment => _get('tasksSegment');
  String get habitsSegment => _get('habitsSegment');
  String get todayTasksProgress => _get('todayTasksProgress');
  String get todayWateringProgress => _get('todayWateringProgress');
  String get hoursUnit => _get('hoursUnit');
  String get andWord => _get('andWord');
  String get remainingEstimatePrefix => _get('remainingEstimatePrefix');
  String get remainingOverloadedSuffix => _get('remainingOverloadedSuffix');
  String get noTaskTodayTap => _get('noTaskTodayTap');
  String get noTaskTodayQuiet => _get('noTaskTodayQuiet');
  String get moodSemanticsPrefix => _get('moodSemanticsPrefix');
  String get moodSun => _get('moodSun');
  String get moodLeaf => _get('moodLeaf');
  String get moodCloud => _get('moodCloud');
  String get moodRain => _get('moodRain');
  String get moodStorm => _get('moodStorm');
  String get quickAddAdded => _get('quickAddAdded');
  String get quickAddError => _get('quickAddError');
  String get quickAddHint => _get('quickAddHint');
  String get quickAddLabel => _get('quickAddLabel');
  String get quickAddPriorityHigh => _get('quickAddPriorityHigh');
  String get quickAddPriorityLow => _get('quickAddPriorityLow');
  String get quickAddPriorityMedium => _get('quickAddPriorityMedium');
  String get quickAddRecurrenceNote => _get('quickAddRecurrenceNote');
  String get quickAddRemoveChip => _get('quickAddRemoveChip');
  String get quickAddSubmit => _get('quickAddSubmit');
  String get quickAddTagNote => _get('quickAddTagNote');
  String get quickAddTitlePreview => _get('quickAddTitlePreview');
  String get todayPhaseDawn => _get('todayPhaseDawn');
  String get todayPhaseDay => _get('todayPhaseDay');
  String get todayPhaseDusk => _get('todayPhaseDusk');
  String get todayPhaseNight => _get('todayPhaseNight');
  String get addProject => _get('addProject');
  String get addTask => _get('addTask');
  String get edit => _get('edit');
  String get filterAll => _get('filterAll');
  String get navPlan => _get('navPlan');
  String get navTasks => _get('navTasks');
  String get projectColor => _get('projectColor');
  String get projectDeletedMessage => _get('projectDeletedMessage');
  String get projectName => _get('projectName');
  String get projectNone => _get('projectNone');
  String get projects => _get('projects');
  String get greetingMorning => _get('greetingMorning');
  String get greetingNoon => _get('greetingNoon');
  String get greetingAfternoon => _get('greetingAfternoon');
  String get greetingNight => _get('greetingNight');
  String get gardenerOf => _get('gardenerOf');
  String get weekdayMon => _get('weekdayMon');
  String get weekdayTue => _get('weekdayTue');
  String get weekdayWed => _get('weekdayWed');
  String get weekdayThu => _get('weekdayThu');
  String get weekdayFri => _get('weekdayFri');
  String get weekdaySat => _get('weekdaySat');
  String get weekdaySun => _get('weekdaySun');
  String get wateringToday => _get('wateringToday');
  String get wateredDone => _get('wateredDone');
  String get plantThirstyShort => _get('plantThirstyShort');
  String get plantWaitingWaterShort => _get('plantWaitingWaterShort');
  String get wateredTodaySemantics => _get('wateredTodaySemantics');
  String get plantThirstySemantics => _get('plantThirstySemantics');
  String get notWateredTodaySemantics => _get('notWateredTodaySemantics');
  String get plantStageSeed => _get('plantStageSeed');
  String get plantStageSprout => _get('plantStageSprout');
  String get plantStageSapling => _get('plantStageSapling');
  String get plantStageGrowing => _get('plantStageGrowing');
  String get plantStageBlooming => _get('plantStageBlooming');
  String get tasksDayClear => _get('tasksDayClear');
  String get tasksOverdueFromYesterday => _get('tasksOverdueFromYesterday');
  String get tasksStepByStep => _get('tasksStepByStep');
  String get segmentToday => _get('segmentToday');
  String get segmentUpcoming => _get('segmentUpcoming');
  String get segmentDone => _get('segmentDone');
  String get onlyOverdue => _get('onlyOverdue');
  String get showAllToday => _get('showAllToday');
  String get emptyTodayTitle => _get('emptyTodayTitle');
  String get emptyUpcomingTitle => _get('emptyUpcomingTitle');
  String get emptyDoneTitle => _get('emptyDoneTitle');
  String get emptyTodayMessage => _get('emptyTodayMessage');
  String get emptyUpcomingMessage => _get('emptyUpcomingMessage');
  String get emptyDoneMessage => _get('emptyDoneMessage');
  String get dueDate => _get('dueDate');
  String get dueTime => _get('dueTime');
  String get editTask => _get('editTask');
  String get estimatedMinutesDefault => _get('estimatedMinutesDefault');
  String get estimatedMinutesLabel => _get('estimatedMinutesLabel');
  String get noDueDate => _get('noDueDate');
  String get notesLabel => _get('notesLabel');
  String get priority => _get('priority');
  String get priorityLow => _get('priorityLow');
  String get priorityMedium => _get('priorityMedium');
  String get reminder => _get('reminder');
  String get taskGoalLabel => _get('taskGoalLabel');
  String get taskGoalNone => _get('taskGoalNone');
  String get taskTitleHint => _get('taskTitleHint');
  String get taskTitleLabel => _get('taskTitleLabel');
  String get todayTaskDeleted => _get('todayTaskDeleted');
  String get todayTaskDeferred => _get('todayTaskDeferred');
  String get taskEditorNewSubtitle => _get('taskEditorNewSubtitle');
  String get taskEditorEditSubtitle => _get('taskEditorEditSubtitle');
  String get pickDateFirst => _get('pickDateFirst');
  String get taskDoneSemantics => _get('taskDoneSemantics');
  String get taskNotDoneSemantics => _get('taskNotDoneSemantics');
  String get defer => _get('defer');
  String get untilWord => _get('untilWord');
  String get defaultEstimateSuffix => _get('defaultEstimateSuffix');
  String get completedSuffix => _get('completedSuffix');
  String get freeFocus => _get('freeFocus');
  String get focusWord => _get('focusWord');
  String get focusingNow => _get('focusingNow');
  String get focusSessionWord => _get('focusSessionWord');
  String get habitReminderWord => _get('habitReminderWord');
  String get wateredTodaySuffix => _get('wateredTodaySuffix');
  String get notWateredYetSuffix => _get('notWateredYetSuffix');
  String get untimedTitle => _get('untimedTitle');
  String get untimedHint => _get('untimedHint');
  String get moreUntimedSuffix => _get('moreUntimedSuffix');
  String get timelineEmptyClear => _get('timelineEmptyClear');
  String get timelineEmptyBlocks => _get('timelineEmptyBlocks');
  String get untimedTaskSemantics => _get('untimedTaskSemantics');
  String get leftFromBefore => _get('leftFromBefore');
  String get tapToSetTime => _get('tapToSetTime');
  String get leftFromBeforeTag => _get('leftFromBeforeTag');
  String get nowTimeSemantics => _get('nowTimeSemantics');
  String get nowWord => _get('nowWord');
  String get freeSpaceFrom => _get('freeSpaceFrom');
  String get tapCreateTaskAt => _get('tapCreateTaskAt');
  String get tapWord => _get('tapWord');
  String get calmGardenNewTaskAt => _get('calmGardenNewTaskAt');
  String get taskWord => _get('taskWord');
  String get tapToOpen => _get('tapToOpen');
  String get reminderNone => _get('reminderNone');
  String get minutesBeforeSuffix => _get('minutesBeforeSuffix');
  String get hourBefore => _get('hourBefore');
  String get addHabit => _get('addHabit');
  String get navGarden => _get('navGarden');
  String get streakSuffix => _get('streakSuffix');
  String get todayUndo => _get('todayUndo');
  String get daysPerWeekSuffix => _get('daysPerWeekSuffix');
  String get doneToday => _get('doneToday');
  String get editHabit => _get('editHabit');
  String get habitDeletedMessage => _get('habitDeletedMessage');
  String get habitName => _get('habitName');
  String get habitNameHint => _get('habitNameHint');
  String get habits => _get('habits');
  String get markDone => _get('markDone');
  String get noHabitsYet => _get('noHabitsYet');
  String get targetPerWeek => _get('targetPerWeek');
  String get undoFailedRetry => _get('undoFailedRetry');
  String get plantWateredSatedSuffix => _get('plantWateredSatedSuffix');
  String get wellDonePrefix => _get('wellDonePrefix');
  String get plantWateredReserveSuffix => _get('plantWateredReserveSuffix');
  String get plantWateredSuffix => _get('plantWateredSuffix');
  String get wateringSaveFailedRetry => _get('wateringSaveFailedRetry');
  String get plantFreshHabit => _get('plantFreshHabit');
  String get gardenWaitingFirstSeed => _get('gardenWaitingFirstSeed');
  String get pickSmallHabitHint => _get('pickSmallHabitHint');
  String get plantFirstHabit => _get('plantFirstHabit');
  String get allSatedGardenCalm => _get('allSatedGardenCalm');
  String get plantsThirstyWaitingSuffix => _get('plantsThirstyWaitingSuffix');
  String get plantsWaitingWaterSuffix => _get('plantsWaitingWaterSuffix');
  String get allPlantsSated => _get('allPlantsSated');
  String get plantsThirstySemanticSuffix => _get('plantsThirstySemanticSuffix');
  String get plantsWaitingSemanticSuffix => _get('plantsWaitingSemanticSuffix');
  String get todayWateredPlantsPrefix => _get('todayWateredPlantsPrefix');
  String get plantsWateredSuffix => _get('plantsWateredSuffix');
  String get reserveDropsYouHaveSuffix => _get('reserveDropsYouHaveSuffix');
  String get gardenWateringProgress => _get('gardenWateringProgress');
  String get plantWord => _get('plantWord');
  String get stageWord => _get('stageWord');
  String get leadingPlant => _get('leadingPlant');
  String get yourPlants => _get('yourPlants');
  String get manageHabits => _get('manageHabits');
  String get wateredTodayShort => _get('wateredTodayShort');
  String get reserveDropKeepingSated => _get('reserveDropKeepingSated');
  String get thirstyWantsSip => _get('thirstyWantsSip');
  String get tapToWater => _get('tapToWater');
  String get wateringDaysSuffix => _get('wateringDaysSuffix');
  String get reserveDropsSuffix => _get('reserveDropsSuffix');
  String get wateredTodayTapUndo => _get('wateredTodayTapUndo');
  String get reserveProtectedTapWater => _get('reserveProtectedTapWater');
  String get thirstyNeverDiesTapWater => _get('thirstyNeverDiesTapWater');
  String get tapWaterToday => _get('tapWaterToday');
  String get wellDoneWatered => _get('wellDoneWatered');
  String get thirstyWord => _get('thirstyWord');
  String get wateringDayWord => _get('wateringDayWord');
  String get growthCompleteBloomed => _get('growthCompleteBloomed');
  String get growthProgressTo => _get('growthProgressTo');
  String get stepsRemainingSuffix => _get('stepsRemainingSuffix');
  String get lessWord => _get('lessWord');
  String get moreWord => _get('moreWord');
  String get activeHabitFirstSeed => _get('activeHabitFirstSeed');
  String get noHabitFirstSeedSemantic => _get('noHabitFirstSeedSemantic');
  String get plantFirstSeedHint => _get('plantFirstSeedHint');
  String get todayHabitsEyebrow => _get('todayHabitsEyebrow');
  String get allDoneWellDone => _get('allDoneWellDone');
  String get restWaitingNoRush => _get('restWaitingNoRush');
  String get habitsDoneTodaySuffix => _get('habitsDoneTodaySuffix');
  String get todayHabitsProgress => _get('todayHabitsProgress');
  String get thirstyWaitingSuffix => _get('thirstyWaitingSuffix');
  String get weekProgressOf => _get('weekProgressOf');
  String get gardenLevel1 => _get('gardenLevel1');
  String get gardenLevel2 => _get('gardenLevel2');
  String get gardenLevel3 => _get('gardenLevel3');
  String get gardenLevel4 => _get('gardenLevel4');
  String get gardenLevel5 => _get('gardenLevel5');
  String get gardenLevel6 => _get('gardenLevel6');
  String get gardenLevel7 => _get('gardenLevel7');
  String get gardenLevel8 => _get('gardenLevel8');
  String get gardenLevel9 => _get('gardenLevel9');
  String get badgeFirstSeedTitle => _get('badgeFirstSeedTitle');
  String get badgeFirstSeedDesc => _get('badgeFirstSeedDesc');
  String get badgeFirstSeedUnit => _get('badgeFirstSeedUnit');
  String get badgeWatering7Title => _get('badgeWatering7Title');
  String get badgeWatering7Desc => _get('badgeWatering7Desc');
  String get badgeWatering30Title => _get('badgeWatering30Title');
  String get badgeWatering30Desc => _get('badgeWatering30Desc');
  String get badgeWatering100Title => _get('badgeWatering100Title');
  String get badgeWatering100Desc => _get('badgeWatering100Desc');
  String get badgeFocusFirstTitle => _get('badgeFocusFirstTitle');
  String get badgeFocusFirstDesc => _get('badgeFocusFirstDesc');
  String get badgeFocusFirstUnit => _get('badgeFocusFirstUnit');
  String get badgeFocus10hTitle => _get('badgeFocus10hTitle');
  String get badgeFocus10hDesc => _get('badgeFocus10hDesc');
  String get badgeFocus10hUnit => _get('badgeFocus10hUnit');
  String get badgeQuit7Title => _get('badgeQuit7Title');
  String get badgeQuit7Desc => _get('badgeQuit7Desc');
  String get badgeQuit30Title => _get('badgeQuit30Title');
  String get badgeQuit30Desc => _get('badgeQuit30Desc');
  String get cleanDaysUnit => _get('cleanDaysUnit');
  String get badgeLearning7Title => _get('badgeLearning7Title');
  String get badgeLearning7Desc => _get('badgeLearning7Desc');
  String get badgeLearning7Unit => _get('badgeLearning7Unit');
  String get levelWord => _get('levelWord');
  String get highestGardenStageSuffix => _get('highestGardenStageSuffix');
  String get growthPointsSuffix => _get('growthPointsSuffix');
  String get progressToWord => _get('progressToWord');
  String get morePointsSuffix => _get('morePointsSuffix');
  String get reachedHighestGarden => _get('reachedHighestGarden');
  String get pointsToSuffix => _get('pointsToSuffix');
  String get yourGardenLevelPrefix => _get('yourGardenLevelPrefix');
  String get tapSeeBadges => _get('tapSeeBadges');
  String get yourGardenPrefix => _get('yourGardenPrefix');
  String get wellDoneBadgePrefix => _get('wellDoneBadgePrefix');
  String get badgeEarnedSuffix => _get('badgeEarnedSuffix');
  String get newBadgeEarnedPrefix => _get('newBadgeEarnedPrefix');
  String get newBadgeCelebration => _get('newBadgeCelebration');
  String get newBadgeEarnedExclaim => _get('newBadgeEarnedExclaim');
  String get howNice => _get('howNice');
  String get badgeProgressPrefix => _get('badgeProgressPrefix');
  String get badgeEarnedWellDone => _get('badgeEarnedWellDone');
  String get soFarPrefix => _get('soFarPrefix');
  String get smallStepsReach => _get('smallStepsReach');
  String get closeWord => _get('closeWord');
  String get gardenLevelLoadFailed => _get('gardenLevelLoadFailed');
  String get tryAgainWord => _get('tryAgainWord');
  String get growthPointsFromReal => _get('growthPointsFromReal');
  String get habitWateringRow => _get('habitWateringRow');
  String get doneTasksRow => _get('doneTasksRow');
  String get focusMinutesRow => _get('focusMinutesRow');
  String get learningReviewsRow => _get('learningReviewsRow');
  String get achievementStageBonusRow => _get('achievementStageBonusRow');
  String get pointsSuffix => _get('pointsSuffix');
  String get gardenBadgesTitle => _get('gardenBadgesTitle');
  String get badgesEarnedFreeSuffix => _get('badgesEarnedFreeSuffix');
  String get earnedShort => _get('earnedShort');
  String get badgeWord => _get('badgeWord');
  String get earnedSemantic => _get('earnedSemantic');
  String get notEarnedYetProgress => _get('notEarnedYetProgress');
  String get addQuit => _get('addQuit');
  String get editQuit => _get('editQuit');
  String get noQuits => _get('noQuits');
  String get noQuitsHint => _get('noQuitsHint');
  String get quitAllMilestones => _get('quitAllMilestones');
  String get quitAverageMood => _get('quitAverageMood');
  String get quitBestStreak => _get('quitBestStreak');
  String get quitCurrentStreak => _get('quitCurrentStreak');
  String get quitMoneySaved => _get('quitMoneySaved');
  String get quitNextMilestone => _get('quitNextMilestone');
  String get quitNightSlips => _get('quitNightSlips');
  String get quitPinEnter => _get('quitPinEnter');
  String get quitPinLocked => _get('quitPinLocked');
  String get quitPinWrong => _get('quitPinWrong');
  String get quitScreenLast7 => _get('quitScreenLast7');
  String get quitScreenNoLogs => _get('quitScreenNoLogs');
  String get quitScreenNote => _get('quitScreenNote');
  String get quitScreenOpensLabel => _get('quitScreenOpensLabel');
  String get quitScreenPhoneLabel => _get('quitScreenPhoneLabel');
  String get quitScreenSaved => _get('quitScreenSaved');
  String get quitScreenSocialLabel => _get('quitScreenSocialLabel');
  String get quitSectionQuits => _get('quitSectionQuits');
  String get quitSectionScreen => _get('quitSectionScreen');
  String get quitSectionStats => _get('quitSectionStats');
  String get quitSlipsCount => _get('quitSlipsCount');
  String get quitStatsEmpty => _get('quitStatsEmpty');
  String get quitTimeSaved => _get('quitTimeSaved');
  String get quitTopTrigger => _get('quitTopTrigger');
  String get quitTriggerNotEnough => _get('quitTriggerNotEnough');
  String get quitTriggerSummaryTitle => _get('quitTriggerSummaryTitle');
  String get quitUrgesCount => _get('quitUrgesCount');
  String get quitAddReward => _get('quitAddReward');
  String get quitDeletedMessage => _get('quitDeletedMessage');
  String get quitEventsTitle => _get('quitEventsTitle');
  String get quitMilestones => _get('quitMilestones');
  String get quitNoEvents => _get('quitNoEvents');
  String get quitNoRewards => _get('quitNoRewards');
  String get quitReasonsLabel => _get('quitReasonsLabel');
  String get quitRecordSlip => _get('quitRecordSlip');
  String get quitRecordUrge => _get('quitRecordUrge');
  String get quitReplacementChange => _get('quitReplacementChange');
  String get quitReplacementCheckedIn => _get('quitReplacementCheckedIn');
  String get quitReplacementDoIt => _get('quitReplacementDoIt');
  String get quitReplacementDoneToday => _get('quitReplacementDoneToday');
  String get quitReplacementLinked => _get('quitReplacementLinked');
  String get quitReplacementMissing => _get('quitReplacementMissing');
  String get quitReplacementPick => _get('quitReplacementPick');
  String get quitReplacementStreak => _get('quitReplacementStreak');
  String get quitReplacementTitle => _get('quitReplacementTitle');
  String get quitReplacementUnlink => _get('quitReplacementUnlink');
  String get quitReplacementUnlinked => _get('quitReplacementUnlinked');
  String get quitReplacementWeek => _get('quitReplacementWeek');
  String get quitRewardBought => _get('quitRewardBought');
  String get quitRewardBuy => _get('quitRewardBuy');
  String get quitRewardCostLabel => _get('quitRewardCostLabel');
  String get quitRewardPurchased => _get('quitRewardPurchased');
  String get quitRewardTitleLabel => _get('quitRewardTitleLabel');
  String get quitRewardsTitle => _get('quitRewardsTitle');
  String get quitSlipEvent => _get('quitSlipEvent');
  String get quitSlipRecorded => _get('quitSlipRecorded');
  String get quitTemplateNote => _get('quitTemplateNote');
  String get quitUrgeButton => _get('quitUrgeButton');
  String get quitUrgeEvent => _get('quitUrgeEvent');
  String get quitUrgeRecorded => _get('quitUrgeRecorded');
  String get openWord => _get('openWord');
  String get longestCurrentStreakEyebrow => _get('longestCurrentStreakEyebrow');
  String get dayUnit => _get('dayUnit');
  String get hourUnit => _get('hourUnit');
  String get minuteUnit => _get('minuteUnit');
  String get secondUnit => _get('secondUnit');
  String get cleanGrowingSlipKeepsHistory => _get('cleanGrowingSlipKeepsHistory');
  String get longestStreakIsPrefix => _get('longestStreakIsPrefix');
  String get isWord => _get('isWord');
  String get activeQuitsSuffix => _get('activeQuitsSuffix');
  String get cleanDayWord => _get('cleanDayWord');
  String get readyTemplateTag => _get('readyTemplateTag');
  String get makeScreenQuitFirst => _get('makeScreenQuitFirst');
  String get phoneMinutesSummary => _get('phoneMinutesSummary');
  String get socialMinutesSummary => _get('socialMinutesSummary');
  String get opensSummarySuffix => _get('opensSummarySuffix');
  String get recordedDaysSuffix => _get('recordedDaysSuffix');
  String get bestStreakNeverTaken => _get('bestStreakNeverTaken');
  String get timesSuffix => _get('timesSuffix');
  String get quitNotFound => _get('quitNotFound');
  String get cleanGrowingStepsCounted => _get('cleanGrowingStepsCounted');
  String get triggerWord => _get('triggerWord');
  String get lessonWord => _get('lessonWord');
  String get reachedSuffix => _get('reachedSuffix');
  String get rewardProgressPrefix => _get('rewardProgressPrefix');
  String get quitCapLabel => _get('quitCapLabel');
  String get quitCostHint => _get('quitCostHint');
  String get quitCostLabel => _get('quitCostLabel');
  String get quitMinutesHint => _get('quitMinutesHint');
  String get quitMinutesLabel => _get('quitMinutesLabel');
  String get quitReasonsHint => _get('quitReasonsHint');
  String get quitReplacementHabitLabel => _get('quitReplacementHabitLabel');
  String get quitReplacementNone => _get('quitReplacementNone');
  String get quitReplacementPathLabel => _get('quitReplacementPathLabel');
  String get quitStartLabel => _get('quitStartLabel');
  String get quitTitleHint => _get('quitTitleHint');
  String get quitTitleLabel => _get('quitTitleLabel');
  String get quitTypeBehavioral => _get('quitTypeBehavioral');
  String get quitTypeLabel => _get('quitTypeLabel');
  String get quitTypeScreen => _get('quitTypeScreen');
  String get quitTypeSubstance => _get('quitTypeSubstance');
  String get quitTypeSubstanceShort => _get('quitTypeSubstanceShort');
  String get quitTypeBehavioralShort => _get('quitTypeBehavioralShort');
  String get quitTypeScreenShort => _get('quitTypeScreenShort');
  String get quitLessonHint => _get('quitLessonHint');
  String get quitLessonLabel => _get('quitLessonLabel');
  String get quitMinutesSpentLabel => _get('quitMinutesSpentLabel');
  String get quitMoneySpentLabel => _get('quitMoneySpentLabel');
  String get quitMoodLabel => _get('quitMoodLabel');
  String get quitSlipNote => _get('quitSlipNote');
  String get quitSlipTitle => _get('quitSlipTitle');
  String get quitSlipWhen => _get('quitSlipWhen');
  String get quitTriggerLabel => _get('quitTriggerLabel');
  String get quitTriggerNoteLabel => _get('quitTriggerNoteLabel');
  String get notRecorded => _get('notRecorded');
  String get quitUrgeBreathNote => _get('quitUrgeBreathNote');
  String get quitUrgeBreatheIn => _get('quitUrgeBreatheIn');
  String get quitUrgeBreatheOut => _get('quitUrgeBreatheOut');
  String get quitUrgeDoInstead => _get('quitUrgeDoInstead');
  String get quitUrgeHold => _get('quitUrgeHold');
  String get quitUrgePageTitle => _get('quitUrgePageTitle');
  String get quitUrgePassed => _get('quitUrgePassed');
  String get quitUrgeStillHere => _get('quitUrgeStillHere');
  String get sixtySecondsPassed => _get('sixtySecondsPassed');
  String get secondsLeftBreathe => _get('secondsLeftBreathe');
  String get secondsLeftSuffix => _get('secondsLeftSuffix');
  String get breathingExerciseProgress => _get('breathingExerciseProgress');
  String get doInsteadPrefix => _get('doInsteadPrefix');
  String get doInsteadSuffix => _get('doInsteadSuffix');
  String get quitPinConfirm => _get('quitPinConfirm');
  String get quitPinMismatch => _get('quitPinMismatch');
  String get quitPinNew => _get('quitPinNew');
  String get quitPinRemoved => _get('quitPinRemoved');
  String get quitPinSetDone => _get('quitPinSetDone');
  String get quitReplacementCatalogTitle => _get('quitReplacementCatalogTitle');
  String get quitReplacementCustomHint => _get('quitReplacementCustomHint');
  String get quitReplacementCustomTitle => _get('quitReplacementCustomTitle');
  String get quitReplacementMyHabitsTitle => _get('quitReplacementMyHabitsTitle');
  String get quitReplacementNoHabits => _get('quitReplacementNoHabits');
  String get quitReplacementTargetLabel => _get('quitReplacementTargetLabel');
  String get selectedSuffix => _get('selectedSuffix');
  String get triggerStress => _get('triggerStress');
  String get triggerLoneliness => _get('triggerLoneliness');
  String get triggerBoredom => _get('triggerBoredom');
  String get triggerTiredness => _get('triggerTiredness');
  String get triggerNightInsomnia => _get('triggerNightInsomnia');
  String get triggerSeeingCue => _get('triggerSeeingCue');
  String get triggerFriendsGathering => _get('triggerFriendsGathering');
  String get triggerOther => _get('triggerOther');
  String get monthUnit => _get('monthUnit');
  String get yearUnit => _get('yearUnit');
  String get unlockThemeGardenTitle => _get('unlockThemeGardenTitle');
  String get unlockThemeGardenDesc => _get('unlockThemeGardenDesc');
  String get unlockThemeSunriseTitle => _get('unlockThemeSunriseTitle');
  String get unlockThemeSunriseDesc => _get('unlockThemeSunriseDesc');
  String get unlockThemeNightTitle => _get('unlockThemeNightTitle');
  String get unlockThemeNightDesc => _get('unlockThemeNightDesc');
  String get unlockThemeBloomTitle => _get('unlockThemeBloomTitle');
  String get unlockThemeBloomDesc => _get('unlockThemeBloomDesc');
  String get unlockFrameLeafTitle => _get('unlockFrameLeafTitle');
  String get unlockFrameLeafDesc => _get('unlockFrameLeafDesc');
  String get unlockFrameGoldTitle => _get('unlockFrameGoldTitle');
  String get unlockFrameGoldDesc => _get('unlockFrameGoldDesc');
  String get unlockFrameStarTitle => _get('unlockFrameStarTitle');
  String get unlockFrameStarDesc => _get('unlockFrameStarDesc');
  String get trackTasksTitle => _get('trackTasksTitle');
  String get trackTasksSubtitle => _get('trackTasksSubtitle');
  String get trackTasksUnit => _get('trackTasksUnit');
  String get trackWateringTitle => _get('trackWateringTitle');
  String get trackWateringSubtitle => _get('trackWateringSubtitle');
  String get trackWateringUnit => _get('trackWateringUnit');
  String get trackStreakTitle => _get('trackStreakTitle');
  String get trackStreakSubtitle => _get('trackStreakSubtitle');
  String get trackStreakUnit => _get('trackStreakUnit');
  String get trackFocusTitle => _get('trackFocusTitle');
  String get trackFocusSubtitle => _get('trackFocusSubtitle');
  String get trackFocusUnit => _get('trackFocusUnit');
  String get trackLearningTitle => _get('trackLearningTitle');
  String get trackLearningSubtitle => _get('trackLearningSubtitle');
  String get trackLearningUnit => _get('trackLearningUnit');
  String get trackChallengesTitle => _get('trackChallengesTitle');
  String get trackChallengesSubtitle => _get('trackChallengesSubtitle');
  String get trackChallengesUnit => _get('trackChallengesUnit');
  String get trackGardenDaysTitle => _get('trackGardenDaysTitle');
  String get trackGardenDaysSubtitle => _get('trackGardenDaysSubtitle');
  String get trackGardenDaysUnit => _get('trackGardenDaysUnit');
  String get stageTasks1 => _get('stageTasks1');
  String get stageTasks10 => _get('stageTasks10');
  String get stageTasks30 => _get('stageTasks30');
  String get stageTasks75 => _get('stageTasks75');
  String get stageTasks150 => _get('stageTasks150');
  String get stageWatering7 => _get('stageWatering7');
  String get stageWatering30 => _get('stageWatering30');
  String get stageWatering100 => _get('stageWatering100');
  String get stageWatering250 => _get('stageWatering250');
  String get stageStreak3 => _get('stageStreak3');
  String get stageStreak7 => _get('stageStreak7');
  String get stageStreak14 => _get('stageStreak14');
  String get stageStreak21 => _get('stageStreak21');
  String get stageStreak45 => _get('stageStreak45');
  String get stageFocus25 => _get('stageFocus25');
  String get stageFocus150 => _get('stageFocus150');
  String get stageFocus300 => _get('stageFocus300');
  String get stageFocus600 => _get('stageFocus600');
  String get stageFocus1500 => _get('stageFocus1500');
  String get stageLearning5 => _get('stageLearning5');
  String get stageLearning20 => _get('stageLearning20');
  String get stageLearning50 => _get('stageLearning50');
  String get stageLearning120 => _get('stageLearning120');
  String get stageChallenges1 => _get('stageChallenges1');
  String get stageChallenges3 => _get('stageChallenges3');
  String get stageChallenges6 => _get('stageChallenges6');
  String get stageGardenDays3 => _get('stageGardenDays3');
  String get stageGardenDays14 => _get('stageGardenDays14');
  String get stageGardenDays30 => _get('stageGardenDays30');
  String get stageGardenDays90 => _get('stageGardenDays90');
  String get newStageDonePrefix => _get('newStageDonePrefix');
  String get fromWord => _get('fromWord');
  String get newStageCelebration => _get('newStageCelebration');
  String get stageFinishedSuffix => _get('stageFinishedSuffix');
  String get badgeChipPrefix => _get('badgeChipPrefix');
  String get unlockedSuffix => _get('unlockedSuffix');
  String get greatWord => _get('greatWord');
  String get achievementsLoadFailed => _get('achievementsLoadFailed');
  String get yourAchievementsEyebrow => _get('yourAchievementsEyebrow');
  String get stagesDoneGardenPrefix => _get('stagesDoneGardenPrefix');
  String get bonusPointsEarnedSuffix => _get('bonusPointsEarnedSuffix');
  String get stagesDoneSuffix => _get('stagesDoneSuffix');
  String get gardenLevelPrefix => _get('gardenLevelPrefix');
  String get progressNextGardenLevel => _get('progressNextGardenLevel');
  String get challengePathsTitle => _get('challengePathsTitle');
  String get celebrationFrameTitle => _get('celebrationFrameTitle');
  String get backWord => _get('backWord');
  String get gardenAchievementsTitle => _get('gardenAchievementsTitle');
  String get pathsRealStepsHint => _get('pathsRealStepsHint');
  String get yourNextStep => _get('yourNextStep');
  String get toStageWord => _get('toStageWord');
  String get toWord => _get('toWord');
  String get rewardWord => _get('rewardWord');
  String get stageWordPlural => _get('stageWordPlural');
  String get pathCompleteWellDone => _get('pathCompleteWellDone');
  String get bonusFromPathSuffix => _get('bonusFromPathSuffix');
  String get progressWord => _get('progressWord');
  String get soFarWord => _get('soFarWord');
  String get moreToSuffix => _get('moreToSuffix');
  String get andWord2 => _get('andWord2');
  String get bonusPointsWord => _get('bonusPointsWord');
  String get andUnlockingSuffix => _get('andUnlockingSuffix');
  String get stagesOfPrefix => _get('stagesOfPrefix');
  String get finishedSuffix => _get('finishedSuffix');
  String get badgesEarnedFrameSuffix => _get('badgesEarnedFrameSuffix');
  String get celebrationFrameHint => _get('celebrationFrameHint');
  String get celebrationThemeTitle => _get('celebrationThemeTitle');
  String get badgeFrameTitle => _get('badgeFrameTitle');
  String get selectedWord => _get('selectedWord');
  String get unlockedWord => _get('unlockedWord');
  String get lockedWord => _get('lockedWord');
  String get selectWord => _get('selectWord');
  String get stillLockedSuffix => _get('stillLockedSuffix');
  String get selectedSuffix2 => _get('selectedSuffix2');
  String get notUnlockedYetSuffix => _get('notUnlockedYetSuffix');
  String get nothingTakenTitle => _get('nothingTakenTitle');
  String get nothingTakenBody => _get('nothingTakenBody');
  String get achievementsEntrySubtitle => _get('achievementsEntrySubtitle');
  String get allStagesDoneWellDone => _get('allStagesDoneWellDone');
  String get nextStepColon => _get('nextStepColon');
  String get programEarlyMorningTitle => _get('programEarlyMorningTitle');
  String get programEarlyMorningSubtitle => _get('programEarlyMorningSubtitle');
  String get programEarlyMorningHabit => _get('programEarlyMorningHabit');
  String get programDailyReadingTitle => _get('programDailyReadingTitle');
  String get programDailyReadingSubtitle => _get('programDailyReadingSubtitle');
  String get programDailyReadingHabit => _get('programDailyReadingHabit');
  String get programNoAddedSugarTitle => _get('programNoAddedSugarTitle');
  String get programNoAddedSugarSubtitle => _get('programNoAddedSugarSubtitle');
  String get programNoAddedSugarHabit => _get('programNoAddedSugarHabit');
  String get programDailyWalkTitle => _get('programDailyWalkTitle');
  String get programDailyWalkSubtitle => _get('programDailyWalkSubtitle');
  String get programDailyWalkHabit => _get('programDailyWalkHabit');
  String get programEnoughWaterTitle => _get('programEnoughWaterTitle');
  String get programEnoughWaterSubtitle => _get('programEnoughWaterSubtitle');
  String get programEnoughWaterHabit => _get('programEnoughWaterHabit');
  String get programCalmBreathingTitle => _get('programCalmBreathingTitle');
  String get programCalmBreathingSubtitle => _get('programCalmBreathingSubtitle');
  String get programCalmBreathingHabit => _get('programCalmBreathingHabit');
  String get pathStartedPlantPrefix => _get('pathStartedPlantPrefix');
  String get pathStartedSuffix => _get('pathStartedSuffix');
  String get plantedInGardenSuffix => _get('plantedInGardenSuffix');
  String get alreadyOnPath => _get('alreadyOnPath');
  String get pathPremiumFirstFree => _get('pathPremiumFirstFree');
  String get freeGardenCapPremium => _get('freeGardenCapPremium');
  String get leftPathPrefix => _get('leftPathPrefix');
  String get leftPathPlantSuffix => _get('leftPathPlantSuffix');
  String get plantStaysDeleteSuffix => _get('plantStaysDeleteSuffix');
  String get todayCheckinFailed => _get('todayCheckinFailed');
  String get wellDoneTodayPathPrefix => _get('wellDoneTodayPathPrefix');
  String get recordedSuffix => _get('recordedSuffix');
  String get pathFinishedSuffix => _get('pathFinishedSuffix');
  String get daysWithPlantSuffix => _get('daysWithPlantSuffix');
  String get bloomedPlantStaysSuffix => _get('bloomedPlantStaysSuffix');
  String get heroDaysDonePathSuffix => _get('heroDaysDonePathSuffix');
  String get heroDonePathWaitsSuffix => _get('heroDonePathWaitsSuffix');
  String get heroActivePath => _get('heroActivePath');
  String get heroBloomedWellDone => _get('heroBloomedWellDone');
  String get heroGrowthFirstFree => _get('heroGrowthFirstFree');
  String get gardenChallengesTitle => _get('gardenChallengesTitle');
  String get pickPathStepHint => _get('pickPathStepHint');
  String get yourGrowthPathsEyebrow => _get('yourGrowthPathsEyebrow');
  String get activePathProgress => _get('activePathProgress');
  String get firstChallengeFreeRestPremium => _get('firstChallengeFreeRestPremium');
  String get firstPathFreeReturnPremium => _get('firstPathFreeReturnPremium');
  String get pathPlantPrefix => _get('pathPlantPrefix');
  String get stageCommaWord => _get('stageCommaWord');
  String get daySuffixWord => _get('daySuffixWord');
  String get premiumWord => _get('premiumWord');
  String get inProgressWord => _get('inProgressWord');
  String get bloomedWord => _get('bloomedWord');
  String get thisPathPlantPrefix => _get('thisPathPlantPrefix');
  String get completedBloomedPath => _get('completedBloomedPath');
  String get pathPlantDeletedHint => _get('pathPlantDeletedHint');
  String get pathProgressPrefix => _get('pathProgressPrefix');
  String get daysDoneSuffix => _get('daysDoneSuffix');
  String get todayRecordedWellDoneSuffix => _get('todayRecordedWellDoneSuffix');
  String get didItTodayLabel => _get('didItTodayLabel');
  String get leavePathLabel => _get('leavePathLabel');
  String get startWithPremiumLabel => _get('startWithPremiumLabel');
  String get startThisPathLabel => _get('startThisPathLabel');
  String get restartItLabel => _get('restartItLabel');
  String get onPathPrefix => _get('onPathPrefix');
  String get continueItSuffix => _get('continueItSuffix');
  String get pathsBloomedPickNewSuffix => _get('pathsBloomedPickNewSuffix');
  String get paths721FirstFree => _get('paths721FirstFree');
  String get foodLogDeletedMessage => _get('foodLogDeletedMessage');
  String get nutritionAddFood => _get('nutritionAddFood');
  String get nutritionCustomLabel => _get('nutritionCustomLabel');
  String get nutritionEstimatedLabel => _get('nutritionEstimatedLabel');
  String get nutritionFoodCount => _get('nutritionFoodCount');
  String get nutritionNoLogs => _get('nutritionNoLogs');
  String get nutritionNoLogsHint => _get('nutritionNoLogsHint');
  String get nutritionNoTarget => _get('nutritionNoTarget');
  String get nutritionNoWeight => _get('nutritionNoWeight');
  String get nutritionSafetyNote => _get('nutritionSafetyNote');
  String get nutritionSectionToday => _get('nutritionSectionToday');
  String get nutritionSectionWeightWater => _get('nutritionSectionWeightWater');
  String get nutritionTargetCarbsLabel => _get('nutritionTargetCarbsLabel');
  String get nutritionTargetFatLabel => _get('nutritionTargetFatLabel');
  String get nutritionTargetKcalLabel => _get('nutritionTargetKcalLabel');
  String get nutritionTargetProteinLabel => _get('nutritionTargetProteinLabel');
  String get nutritionTargetWaterLabel => _get('nutritionTargetWaterLabel');
  String get nutritionTargetsSaved => _get('nutritionTargetsSaved');
  String get nutritionTargetsSubtitle => _get('nutritionTargetsSubtitle');
  String get nutritionTargetsTitle => _get('nutritionTargetsTitle');
  String get nutritionTrend7 => _get('nutritionTrend7');
  String get nutritionWaterAdd => _get('nutritionWaterAdd');
  String get nutritionWaterCustomLabel => _get('nutritionWaterCustomLabel');
  String get nutritionWaterGlass => _get('nutritionWaterGlass');
  String get nutritionWaterLogged => _get('nutritionWaterLogged');
  String get nutritionWaterTargetNote => _get('nutritionWaterTargetNote');
  String get nutritionWaterTitle => _get('nutritionWaterTitle');
  String get nutritionWeightChangeWeek => _get('nutritionWeightChangeWeek');
  String get nutritionWeightHint => _get('nutritionWeightHint');
  String get nutritionWeightLabel => _get('nutritionWeightLabel');
  String get nutritionWeightLog => _get('nutritionWeightLog');
  String get nutritionWeightLogged => _get('nutritionWeightLogged');
  String get nutritionWeightTitle => _get('nutritionWeightTitle');
  String get nutritionAddCustomFood => _get('nutritionAddCustomFood');
  String get nutritionAmountHint => _get('nutritionAmountHint');
  String get nutritionAmountLabel => _get('nutritionAmountLabel');
  String get nutritionFoodLogged => _get('nutritionFoodLogged');
  String get nutritionMealLabel => _get('nutritionMealLabel');
  String get nutritionNoFoodFound => _get('nutritionNoFoodFound');
  String get nutritionSearchHint => _get('nutritionSearchHint');
  String get nutritionUnitApproximate => _get('nutritionUnitApproximate');
  String get infoLoadFailedTitle => _get('infoLoadFailedTitle');
  String get nutritionEyebrow => _get('nutritionEyebrow');
  String get kilocalorieUnit => _get('kilocalorieUnit');
  String get todayEnergyLabel => _get('todayEnergyLabel');
  String get waterMlTodayLabel => _get('waterMlTodayLabel');
  String get kilocaloriesTodaySuffix => _get('kilocaloriesTodaySuffix');
  String get percentOfYourGoalSuffix => _get('percentOfYourGoalSuffix');
  String get percentOfGoalPrefix => _get('percentOfGoalPrefix');
  String get ofYourKcalGoalSuffix => _get('ofYourKcalGoalSuffix');
  String get todayFoodCategoriesTitle => _get('todayFoodCategoriesTitle');
  String get vegetablesLabel => _get('vegetablesLabel');
  String get carrotsRootsLabel => _get('carrotsRootsLabel');
  String get fruitLabel => _get('fruitLabel');
  String get foodsLoggedTodaySuffix => _get('foodsLoggedTodaySuffix');
  String get waterTodayPrefix => _get('waterTodayPrefix');
  String get milliliterUnit => _get('milliliterUnit');
  String get todayFoodCompositionTitle => _get('todayFoodCompositionTitle');
  String get proteinLabel => _get('proteinLabel');
  String get carbsLabel => _get('carbsLabel');
  String get fatLabel => _get('fatLabel');
  String get todaySoilEmptyTitle => _get('todaySoilEmptyTitle');
  String get gramUnit => _get('gramUnit');
  String get weightTrendNeedTwoHint => _get('weightTrendNeedTwoHint');
  String get averageWeightTrendTitle => _get('averageWeightTrendTitle');
  String get weightTrendFromPrefix => _get('weightTrendFromPrefix');
  String get toWordWeight => _get('toWordWeight');
  String get kilogramUnit => _get('kilogramUnit');
  String get recordsSuffix => _get('recordsSuffix');
  String get noWeightYetTitle => _get('noWeightYetTitle');
  String get yourGardenSoilLabel => _get('yourGardenSoilLabel');
  String get clearSelectionTooltip => _get('clearSelectionTooltip');
  String get kcalPer100gSuffix => _get('kcalPer100gSuffix');
  String get pieceUnitLabel => _get('pieceUnitLabel');
  String get decreaseCountTooltip => _get('decreaseCountTooltip');
  String get countLabelPrefix => _get('countLabelPrefix');
  String get increaseCountTooltip => _get('increaseCountTooltip');
  String get per100gSuffix => _get('per100gSuffix');
  String get sourcePrefix => _get('sourcePrefix');
  String get mealBreakfast => _get('mealBreakfast');
  String get mealLunch => _get('mealLunch');
  String get mealDinner => _get('mealDinner');
  String get mealSnack => _get('mealSnack');
  String get mealDrink => _get('mealDrink');
  String get inWord => _get('inWord');
  String get yourAccount => _get('yourAccount');
  String get googleAccount => _get('googleAccount');
  String get subscriptionStatus => _get('subscriptionStatus');
  String get googleSignIn => _get('googleSignIn');
  String get googleNotConfigured => _get('googleNotConfigured');
  String get googleSignInExplain => _get('googleSignInExplain');
  String get backupNoSyncYet => _get('backupNoSyncYet');
  String get lastBackupPrefix => _get('lastBackupPrefix');
  String get backupEncryptedKeyHere => _get('backupEncryptedKeyHere');
  String get accountSwitchWarning => _get('accountSwitchWarning');
  String get uploadLocalToAccount => _get('uploadLocalToAccount');
  String get restoreAccountBackup => _get('restoreAccountBackup');
  String get restoreAccountFailed => _get('restoreAccountFailed');
  String get signOutBackPrevious => _get('signOutBackPrevious');
  String get syncConflictWarning => _get('syncConflictWarning');
  String get keepLocalData => _get('keepLocalData');
  String get restoreOtherDevice => _get('restoreOtherDevice');
  String get restoreDriveFailed => _get('restoreDriveFailed');
  String get recoveryKeyTitle => _get('recoveryKeyTitle');
  String get recoveryKeyHint => _get('recoveryKeyHint');
  String get importRecoveryKeyTitle => _get('importRecoveryKeyTitle');
  String get driveWaitingKey => _get('driveWaitingKey');
  String get enterPreviousKeyHere => _get('enterPreviousKeyHere');
  String get recoverWithPassphrase => _get('recoverWithPassphrase');
  String get backupPassphraseTitle => _get('backupPassphraseTitle');
  String get enterPassphraseRestore => _get('enterPassphraseRestore');
  String get choosePassphraseHint => _get('choosePassphraseHint');
  String get signOut => _get('signOut');
  String get googleBackupHiddenHint => _get('googleBackupHiddenHint');
  String get notConfiguredSoon => _get('notConfiguredSoon');
  String get recoveryKeyExplain => _get('recoveryKeyExplain');
  String get recoveryKeyCopied => _get('recoveryKeyCopied');
  String get copy => _get('copy');
  String get close => _get('close');
  String get importKeyExplain => _get('importKeyExplain');
  String get recoveryKey => _get('recoveryKey');
  String get enter => _get('enter');
  String get keyRegisteredRestoring => _get('keyRegisteredRestoring');
  String get keyWrong => _get('keyWrong');
  String get unlockPassphraseExplain => _get('unlockPassphraseExplain');
  String get setPassphraseExplain => _get('setPassphraseExplain');
  String get recoveryPassphrase => _get('recoveryPassphrase');
  String get recover => _get('recover');
  String get passphraseCorrectRestoring => _get('passphraseCorrectRestoring');
  String get passphraseRegistered => _get('passphraseRegistered');
  String get passphraseWrongNoBackup => _get('passphraseWrongNoBackup');
  String get passphraseSetFailed => _get('passphraseSetFailed');

  String superAppShort(String appName) => switch (appName) {
    'plan' => planShort,
    'growth' => growthShort,
    'money' => appMoney,
    'body' => bodyShort,
    'learning' => learningShort,
    'pomodoro' => appPomodoro,
    _ => appName,
  };

  String superAppFull(String appName) => switch (appName) {
    'plan' => appPlan,
    'growth' => appGrowth,
    'money' => appMoney,
    'body' => appBody,
    'learning' => appLearning,
    'pomodoro' => appPomodoro,
    _ => appName,
  };

  String navGroupLabel(String groupName) => switch (groupName) {
    'today' => today,
    'work' => planShort,
    'growth' => growthShort,
    'health' => health,
    'settings' => me,
    _ => groupName,
  };

  String latestLine(bool isJournal, String title) => switch (language) {
    AppLanguage.fa => '${isJournal ? 'ژورنال' : 'یادداشت'} آخر: $title',
    AppLanguage.ar => '${isJournal ? 'أحدث يوميات' : 'أحدث ملاحظة'}: $title',
    AppLanguage.es => '${isJournal ? 'Último diario' : 'Última nota'}: $title',
    AppLanguage.de => '${isJournal ? 'Neuestes Tagebuch' : 'Neueste Notiz'}: $title',
    AppLanguage.fr => '${isJournal ? 'Dernier journal' : 'Dernière note'} : $title',
    AppLanguage.en => 'Latest ${isJournal ? 'journal' : 'note'}: $title',
  };

  /// Stored category keys stay stable in the database; only
  /// their display label follows the language.
  String categoryLabel(String stored) => switch (stored) {
    'خوراک' => catFood,
    'حمل‌ونقل' => catTransport,
    'خانه' => catHome,
    'سلامت' => catHealth,
    'آموزش' => catEducation,
    'تفریح' => catFun,
    'حقوق' => catSalary,
    'سایر' => catOther,
    _ => stored,
  };

  String overBudget(String budget, String over) => switch (language) {
    AppLanguage.fa => 'از بودجهٔ $budget، $over بیشتر خرج شده است.',
    AppLanguage.ar => 'تم إنفاق $over أكثر من ميزانية $budget.',
    AppLanguage.es => 'Se gastaron $over más que el presupuesto de $budget.',
    AppLanguage.de => '$over mehr ausgegeben als das Budget von $budget.',
    AppLanguage.fr => '$over dépensés de plus que le budget de $budget.',
    AppLanguage.en => '$over spent over the $budget budget.',
  };

  String budgetLeft(String budget, String left) => switch (language) {
    AppLanguage.fa => 'از بودجهٔ $budget، $left مانده است.',
    AppLanguage.ar => 'تبقى $left من ميزانية $budget.',
    AppLanguage.es => 'Quedan $left del presupuesto de $budget.',
    AppLanguage.de => '$left vom Budget von $budget übrig.',
    AppLanguage.fr => 'Il reste $left du budget de $budget.',
    AppLanguage.en => '$left left of the $budget budget.',
  };

  /// Locale-correct integer: Persian/Arabic digits for fa/ar,
  /// grouped Latin digits otherwise.


  String programTitle(String id) => switch (id) {
        'early-morning' => programEarlyMorningTitle,
        'daily-reading' => programDailyReadingTitle,
        'no-added-sugar' => programNoAddedSugarTitle,
        'daily-walk' => programDailyWalkTitle,
        'enough-water' => programEnoughWaterTitle,
        'calm-breathing' => programCalmBreathingTitle,
        _ => id,
      };

  String programSubtitle(String id) => switch (id) {
        'early-morning' => programEarlyMorningSubtitle,
        'daily-reading' => programDailyReadingSubtitle,
        'no-added-sugar' => programNoAddedSugarSubtitle,
        'daily-walk' => programDailyWalkSubtitle,
        'enough-water' => programEnoughWaterSubtitle,
        'calm-breathing' => programCalmBreathingSubtitle,
        _ => id,
      };

  String programHabit(String id) => switch (id) {
        'early-morning' => programEarlyMorningHabit,
        'daily-reading' => programDailyReadingHabit,
        'no-added-sugar' => programNoAddedSugarHabit,
        'daily-walk' => programDailyWalkHabit,
        'enough-water' => programEnoughWaterHabit,
        'calm-breathing' => programCalmBreathingHabit,
        _ => id,
      };

  String trackTitle(String id) => switch (id) {
        'tasks' => trackTasksTitle,
        'watering' => trackWateringTitle,
        'streak' => trackStreakTitle,
        'focus' => trackFocusTitle,
        'learning' => trackLearningTitle,
        'challenges' => trackChallengesTitle,
        'garden-days' => trackGardenDaysTitle,
        _ => id,
      };

  String trackSubtitle(String id) => switch (id) {
        'tasks' => trackTasksSubtitle,
        'watering' => trackWateringSubtitle,
        'streak' => trackStreakSubtitle,
        'focus' => trackFocusSubtitle,
        'learning' => trackLearningSubtitle,
        'challenges' => trackChallengesSubtitle,
        'garden-days' => trackGardenDaysSubtitle,
        _ => '',
      };

  String trackUnit(String id) => switch (id) {
        'tasks' => trackTasksUnit,
        'watering' => trackWateringUnit,
        'streak' => trackStreakUnit,
        'focus' => trackFocusUnit,
        'learning' => trackLearningUnit,
        'challenges' => trackChallengesUnit,
        'garden-days' => trackGardenDaysUnit,
        _ => '',
      };

  String stageTitle(String trackId, int target) => switch ('$trackId:$target') {
        'tasks:1' => stageTasks1,
        'tasks:10' => stageTasks10,
        'tasks:30' => stageTasks30,
        'tasks:75' => stageTasks75,
        'tasks:150' => stageTasks150,
        'watering:7' => stageWatering7,
        'watering:30' => stageWatering30,
        'watering:100' => stageWatering100,
        'watering:250' => stageWatering250,
        'streak:3' => stageStreak3,
        'streak:7' => stageStreak7,
        'streak:14' => stageStreak14,
        'streak:21' => stageStreak21,
        'streak:45' => stageStreak45,
        'focus:25' => stageFocus25,
        'focus:150' => stageFocus150,
        'focus:300' => stageFocus300,
        'focus:600' => stageFocus600,
        'focus:1500' => stageFocus1500,
        'learning:5' => stageLearning5,
        'learning:20' => stageLearning20,
        'learning:50' => stageLearning50,
        'learning:120' => stageLearning120,
        'challenges:1' => stageChallenges1,
        'challenges:3' => stageChallenges3,
        'challenges:6' => stageChallenges6,
        'garden-days:3' => stageGardenDays3,
        'garden-days:14' => stageGardenDays14,
        'garden-days:30' => stageGardenDays30,
        'garden-days:90' => stageGardenDays90,
        _ => '',
      };

  String unlockTitle(String id) => switch (id) {
        'theme_garden' => unlockThemeGardenTitle,
        'theme_sunrise' => unlockThemeSunriseTitle,
        'theme_night' => unlockThemeNightTitle,
        'theme_bloom' => unlockThemeBloomTitle,
        'frame_leaf' => unlockFrameLeafTitle,
        'frame_gold' => unlockFrameGoldTitle,
        'frame_star' => unlockFrameStarTitle,
        _ => id,
      };

  String unlockDescription(String id) => switch (id) {
        'theme_garden' => unlockThemeGardenDesc,
        'theme_sunrise' => unlockThemeSunriseDesc,
        'theme_night' => unlockThemeNightDesc,
        'theme_bloom' => unlockThemeBloomDesc,
        'frame_leaf' => unlockFrameLeafDesc,
        'frame_gold' => unlockFrameGoldDesc,
        'frame_star' => unlockFrameStarDesc,
        _ => '',
      };

  String decimalNumber(num value) {
    final text = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(1);
    final separated = (language == AppLanguage.fa ||
            language == AppLanguage.ar)
        ? text.replaceAll('.', '\u066b')
        : text;
    return digits(separated);
  }

  String mealLabel(String stored) => switch (stored) {
        'صبحانه' => mealBreakfast,
        'ناهار' => mealLunch,
        'شام' => mealDinner,
        'میان‌وعده' => mealSnack,
        'نوشیدنی' => mealDrink,
        _ => stored,
      };

  String triggerLabel(String stored) => switch (stored) {
        'استرس' => triggerStress,
        'تنهایی' => triggerLoneliness,
        'بی‌حوصلگی' => triggerBoredom,
        'خستگی' => triggerTiredness,
        'شب/بی‌خوابی' => triggerNightInsomnia,
        'دیدن محرک' => triggerSeeingCue,
        'جمع دوستان' => triggerFriendsGathering,
        'دیگر' => triggerOther,
        _ => stored,
      };

  String milestoneLabel(int hours) => switch (hours) {
        1 || 6 || 12 => '${number(hours)} $hourUnit',
        24 => '${number(1)} $dayUnit',
        72 => '${number(3)} $dayUnit',
        168 => '${number(7)} $dayUnit',
        336 => '${number(14)} $dayUnit',
        720 => '${number(30)} $dayUnit',
        1440 => '${number(60)} $dayUnit',
        2160 => '${number(90)} $dayUnit',
        4320 => '${number(6)} $monthUnit',
        8760 => '${number(1)} $yearUnit',
        17520 => '${number(2)} $yearUnit',
        _ => '${number(hours)} $hourUnit',
      };

  String streakShort(Duration streak) {
    final days = streak.inDays;
    final hours = streak.inHours % 24;
    final minutes = streak.inMinutes % 60;
    if (days > 0) return '${number(days)} $dayUnit';
    if (hours > 0) return '${number(hours)} $hourUnit';
    return '${number(minutes)} $minuteUnit';
  }

  String streakFull(Duration streak) {
    final days = streak.inDays;
    final hours = streak.inHours % 24;
    final minutes = streak.inMinutes % 60;
    final seconds = streak.inSeconds % 60;
    final parts = <String>[];
    if (days > 0) parts.add('${number(days)} $dayUnit');
    if (hours > 0 || days > 0) parts.add('${number(hours)} $hourUnit');
    if (minutes > 0 || hours > 0 || days > 0) {
      parts.add('${number(minutes)} $minuteUnit');
    }
    parts.add('${number(seconds)} $secondUnit');
    return parts.join(', ');
  }

  String savedTime(double minutes) {
    final total = minutes.round();
    final hours = total ~/ 60;
    final mins = total % 60;
    if (hours == 0) return '${number(mins)} $minuteUnit';
    if (mins == 0) return '${number(hours)} $hourUnit';
    return '${number(hours)} $hourUnit, ${number(mins)} $minuteUnit';
  }

  String gardenLevelName(int level) => switch (level) {
        1 => gardenLevel1,
        2 => gardenLevel2,
        3 => gardenLevel3,
        4 => gardenLevel4,
        5 => gardenLevel5,
        6 => gardenLevel6,
        7 => gardenLevel7,
        8 => gardenLevel8,
        _ => gardenLevel9,
      };

  String badgeTitle(String id) => switch (id) {
        'first_seed' => badgeFirstSeedTitle,
        'watering_7' => badgeWatering7Title,
        'watering_30' => badgeWatering30Title,
        'watering_100' => badgeWatering100Title,
        'focus_first' => badgeFocusFirstTitle,
        'focus_10h' => badgeFocus10hTitle,
        'quit_7' => badgeQuit7Title,
        'quit_30' => badgeQuit30Title,
        'learning_7' => badgeLearning7Title,
        _ => id,
      };

  String badgeDescription(String id) => switch (id) {
        'first_seed' => badgeFirstSeedDesc,
        'watering_7' => badgeWatering7Desc,
        'watering_30' => badgeWatering30Desc,
        'watering_100' => badgeWatering100Desc,
        'focus_first' => badgeFocusFirstDesc,
        'focus_10h' => badgeFocus10hDesc,
        'quit_7' => badgeQuit7Desc,
        'quit_30' => badgeQuit30Desc,
        'learning_7' => badgeLearning7Desc,
        _ => '',
      };

  String badgeUnit(String id) => switch (id) {
        'first_seed' => badgeFirstSeedUnit,
        'watering7' || 'watering30' || 'watering_100' => wateringDaysSuffix,
        'focus_first' => badgeFocusFirstUnit,
        'focus_10h' => badgeFocus10hUnit,
        'quit7' || 'quit_30' => cleanDaysUnit,
        'learning_7' => badgeLearning7Unit,
        _ => '',
      };

  String plantStageLabel(int stageIndex) => switch (stageIndex) {
        0 => plantStageSeed,
        1 => plantStageSprout,
        2 => plantStageSapling,
        3 => plantStageGrowing,
        _ => plantStageBlooming,
      };

  String reminderLabel(int minutesBefore) => switch (minutesBefore) {
        0 => reminderNone,
        60 => hourBefore,
        _ => '${number(minutesBefore)} $minutesBeforeSuffix',
      };

  String weekday(DateTime date) => switch (date.weekday) {
        DateTime.monday => weekdayMon,
        DateTime.tuesday => weekdayTue,
        DateTime.wednesday => weekdayWed,
        DateTime.thursday => weekdayThu,
        DateTime.friday => weekdayFri,
        DateTime.saturday => weekdaySat,
        _ => weekdaySun,
      };

  String greeting(DateTime now) {
    final h = now.hour;
    if (h >= 5 && h < 12) return greetingMorning;
    if (h >= 12 && h < 15) return greetingNoon;
    if (h >= 15 && h < 19) return greetingAfternoon;
    return greetingNight;
  }

  /// Converts ASCII digits inside [text] to this language's
  /// digits (clock faces, version strings).
  String digits(String text) => switch (language) {
        AppLanguage.fa => toPersianDigits(text),
        AppLanguage.ar => text.replaceAllMapped(
            RegExp(r'[0-9]'),
            (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m.group(0)!)],
          ),
        _ => text,
      };

  String number(int value) {
    final grouped = value.abs().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}${language == AppLanguage.fa ? '٬' : ','}',
    );
    final signed = '${value < 0 ? '−' : ''}$grouped';
    return switch (language) {
      AppLanguage.fa => toPersianDigits(signed),
      AppLanguage.ar => signed.replaceAllMapped(
        RegExp(r'[0-9]'),
        (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
      ),
      _ => signed,
    };
  }

  /// Money amounts are stored in Toman; the label stays honest
  /// in every language — never a fake converted currency.
  String money(int toman) => switch (language) {
    AppLanguage.fa => '${number(toman)} تومان',
    AppLanguage.ar => '${number(toman)} تومان',
    _ => '${number(toman)} Toman',
  };

  /// Jalali for Persian, Gregorian ISO-style otherwise.
  String date(DateTime at) {
    if (language == AppLanguage.fa) {
      final j = Jalali.fromDateTime(at);
      return toPersianDigits('${j.year}/${j.month}/${j.day}');
    }
    final month = at.month.toString().padLeft(2, '0');
    final day = at.day.toString().padLeft(2, '0');
    return '${at.year}-$month-$day';
  }
}

final appStringsProvider = Provider<AppStrings>(
  (ref) => AppStrings(ref.watch(appLanguageProvider)),
);
