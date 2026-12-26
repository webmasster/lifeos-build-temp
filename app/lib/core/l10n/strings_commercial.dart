import 'app_locale.dart';

/// 1.5.0 commercial depth strings: money reports, category
/// budgets, debts/installments, notes search/tags/folders/pin.
/// Display copy only, all six languages.
extension CommercialStrings on AppStrings {
  String get cmCategoryReport => _cm(language, 'cmCategoryReport');
  String get cmDebts => _cm(language, 'cmDebts');
  String get cmAddDebt => _cm(language, 'cmAddDebt');
  String get cmDebtTitle => _cm(language, 'cmDebtTitle');
  String get cmDebtTotal => _cm(language, 'cmDebtTotal');
  String get cmDebtPaid => _cm(language, 'cmDebtPaid');
  String get cmDebtRemaining => _cm(language, 'cmDebtRemaining');
  String get cmPayInstallment => _cm(language, 'cmPayInstallment');
  String get cmNoDebts => _cm(language, 'cmNoDebts');
  String get cmCategoryBudgets => _cm(language, 'cmCategoryBudgets');
  String get cmSetCategoryBudget => _cm(language, 'cmSetCategoryBudget');
  String get cmSearchLedger => _cm(language, 'cmSearchLedger');
  String get cmSearchNotes => _cm(language, 'cmSearchNotes');
  String get cmTags => _cm(language, 'cmTags');
  String get cmFolder => _cm(language, 'cmFolder');
  String get cmPin => _cm(language, 'cmPin');
  String get cmUnpin => _cm(language, 'cmUnpin');
  String get cmAllNotes => _cm(language, 'cmAllNotes');
  String get cmNoResults => _cm(language, 'cmNoResults');
  String cmShareOfExpense(String percent) =>
      _cm(language, 'cmShareOfExpense').replaceAll('{0}', percent);
}

String _cm(AppLanguage l, String k) => _t[k]?[l] ?? _t[k]?[AppLanguage.en] ?? k;

const _t = <String, Map<AppLanguage, String>>{
  'cmCategoryReport': {
    AppLanguage.fa: 'گزارش دسته‌ها',
    AppLanguage.en: 'Category report',
    AppLanguage.ar: 'تقرير الفئات',
    AppLanguage.es: 'Informe por categoría',
    AppLanguage.de: 'Kategoriebericht',
    AppLanguage.fr: 'Rapport par catégorie',
  },
  'cmDebts': {
    AppLanguage.fa: 'بدهی و اقساط',
    AppLanguage.en: 'Debts & installments',
    AppLanguage.ar: 'الديون والأقساط',
    AppLanguage.es: 'Deudas y cuotas',
    AppLanguage.de: 'Schulden & Raten',
    AppLanguage.fr: 'Dettes et échéances',
  },
  'cmAddDebt': {
    AppLanguage.fa: 'افزودن بدهی',
    AppLanguage.en: 'Add debt',
    AppLanguage.ar: 'إضافة دين',
    AppLanguage.es: 'Añadir deuda',
    AppLanguage.de: 'Schuld hinzufügen',
    AppLanguage.fr: 'Ajouter une dette',
  },
  'cmDebtTitle': {
    AppLanguage.fa: 'عنوان بدهی',
    AppLanguage.en: 'Debt title',
    AppLanguage.ar: 'عنوان الدين',
    AppLanguage.es: 'Título de la deuda',
    AppLanguage.de: 'Titel der Schuld',
    AppLanguage.fr: 'Titre de la dette',
  },
  'cmDebtTotal': {
    AppLanguage.fa: 'مبلغ کل (تومان)',
    AppLanguage.en: 'Total amount (toman)',
    AppLanguage.ar: 'المبلغ الكلي (تومان)',
    AppLanguage.es: 'Importe total (tomán)',
    AppLanguage.de: 'Gesamtbetrag (Toman)',
    AppLanguage.fr: 'Montant total (toman)',
  },
  'cmDebtPaid': {
    AppLanguage.fa: 'پرداخت‌شده',
    AppLanguage.en: 'Paid',
    AppLanguage.ar: 'المدفوع',
    AppLanguage.es: 'Pagado',
    AppLanguage.de: 'Bezahlt',
    AppLanguage.fr: 'Payé',
  },
  'cmDebtRemaining': {
    AppLanguage.fa: 'مانده',
    AppLanguage.en: 'Remaining',
    AppLanguage.ar: 'المتبقي',
    AppLanguage.es: 'Restante',
    AppLanguage.de: 'Offen',
    AppLanguage.fr: 'Restant',
  },
  'cmPayInstallment': {
    AppLanguage.fa: 'ثبت پرداخت قسط',
    AppLanguage.en: 'Record installment payment',
    AppLanguage.ar: 'تسجيل دفع قسط',
    AppLanguage.es: 'Registrar pago de cuota',
    AppLanguage.de: 'Rate verbuchen',
    AppLanguage.fr: 'Enregistrer un paiement',
  },
  'cmNoDebts': {
    AppLanguage.fa: 'بدهی ثبت نشده است.',
    AppLanguage.en: 'No debts recorded.',
    AppLanguage.ar: 'لا ديون مسجلة.',
    AppLanguage.es: 'Sin deudas registradas.',
    AppLanguage.de: 'Keine Schulden erfasst.',
    AppLanguage.fr: 'Aucune dette enregistrée.',
  },
  'cmCategoryBudgets': {
    AppLanguage.fa: 'بودجهٔ دسته‌ها',
    AppLanguage.en: 'Category budgets',
    AppLanguage.ar: 'ميزانيات الفئات',
    AppLanguage.es: 'Presupuestos por categoría',
    AppLanguage.de: 'Kategoriebudgets',
    AppLanguage.fr: 'Budgets par catégorie',
  },
  'cmSetCategoryBudget': {
    AppLanguage.fa: 'تعیین بودجهٔ دسته',
    AppLanguage.en: 'Set category budget',
    AppLanguage.ar: 'تعيين ميزانية فئة',
    AppLanguage.es: 'Fijar presupuesto de categoría',
    AppLanguage.de: 'Kategoriebudget setzen',
    AppLanguage.fr: 'Définir le budget de catégorie',
  },
  'cmSearchLedger': {
    AppLanguage.fa: 'جستجو در دفتر…',
    AppLanguage.en: 'Search ledger…',
    AppLanguage.ar: 'ابحث في السجل…',
    AppLanguage.es: 'Buscar en el registro…',
    AppLanguage.de: 'Im Konto suchen…',
    AppLanguage.fr: 'Rechercher dans le registre…',
  },
  'cmSearchNotes': {
    AppLanguage.fa: 'جستجو در یادداشت‌ها…',
    AppLanguage.en: 'Search notes…',
    AppLanguage.ar: 'ابحث في الملاحظات…',
    AppLanguage.es: 'Buscar notas…',
    AppLanguage.de: 'Notizen suchen…',
    AppLanguage.fr: 'Rechercher des notes…',
  },
  'cmTags': {
    AppLanguage.fa: 'برچسب‌ها (با ویرگول)',
    AppLanguage.en: 'Tags (comma separated)',
    AppLanguage.ar: 'الوسوم (بفواصل)',
    AppLanguage.es: 'Etiquetas (separadas por comas)',
    AppLanguage.de: 'Tags (kommagetrennt)',
    AppLanguage.fr: 'Étiquettes (séparées par des virgules)',
  },
  'cmFolder': {
    AppLanguage.fa: 'پوشه',
    AppLanguage.en: 'Folder',
    AppLanguage.ar: 'المجلد',
    AppLanguage.es: 'Carpeta',
    AppLanguage.de: 'Ordner',
    AppLanguage.fr: 'Dossier',
  },
  'cmPin': {
    AppLanguage.fa: 'سنجاق',
    AppLanguage.en: 'Pin',
    AppLanguage.ar: 'تثبيت',
    AppLanguage.es: 'Fijar',
    AppLanguage.de: 'Anheften',
    AppLanguage.fr: 'Épingler',
  },
  'cmUnpin': {
    AppLanguage.fa: 'برداشتن سنجاق',
    AppLanguage.en: 'Unpin',
    AppLanguage.ar: 'إلغاء التثبيت',
    AppLanguage.es: 'Desfijar',
    AppLanguage.de: 'Lösen',
    AppLanguage.fr: 'Désépingler',
  },
  'cmAllNotes': {
    AppLanguage.fa: 'همه',
    AppLanguage.en: 'All',
    AppLanguage.ar: 'الكل',
    AppLanguage.es: 'Todas',
    AppLanguage.de: 'Alle',
    AppLanguage.fr: 'Toutes',
  },
  'cmNoResults': {
    AppLanguage.fa: 'نتیجه‌ای پیدا نشد.',
    AppLanguage.en: 'No results found.',
    AppLanguage.ar: 'لا نتائج.',
    AppLanguage.es: 'Sin resultados.',
    AppLanguage.de: 'Keine Ergebnisse.',
    AppLanguage.fr: 'Aucun résultat.',
  },
  'cmShareOfExpense': {
    AppLanguage.fa: '{0}٪ از هزینهٔ ماه',
    AppLanguage.en: '{0}% of monthly expense',
    AppLanguage.ar: '{0}٪ من مصروف الشهر',
    AppLanguage.es: '{0}% del gasto mensual',
    AppLanguage.de: '{0}% der Monatsausgaben',
    AppLanguage.fr: '{0} % des dépenses du mois',
  },
};
