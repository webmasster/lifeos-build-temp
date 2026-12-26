import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/design_system/garden_hero.dart';
import '../../core/design_system/garden_pressable.dart';
import '../../core/design_system/garden_skeleton.dart';
import '../../core/design_system/garden_undo_snackbar.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_commercial.dart';
import '../../core/l10n/strings_ux.dart';
import 'money_repository.dart';

/// Money page: this Jalali month at a glance (income, expense,
/// balance, budget), Persian quick capture, the ledger, CSV
/// export with a plaintext warning. Commercial, minimal, calm —
/// no banking claims, no bank connection.
class MoneyPage extends ConsumerStatefulWidget {
  const MoneyPage({super.key});

  @override
  ConsumerState<MoneyPage> createState() => _MoneyPageState();
}

class _MoneyPageState extends ConsumerState<MoneyPage> {
  final _quickController = TextEditingController();
  final _quickFocus = FocusNode();
  String? _quickError;
  MoneyKind _kind = MoneyKind.expense;
  String _category = 'خوراک';
  int? _budgetToman;
  String _query = '';

  static const _categories = [
    'خوراک',
    'حمل‌ونقل',
    'خانه',
    'سلامت',
    'آموزش',
    'تفریح',
    'حقوق',
    'سایر',
  ];
  static const _budgetKey = 'money_monthly_budget_toman';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(() => _budgetToman = prefs.getInt(_budgetKey));
      }
    });
  }

  @override
  void dispose() {
    _quickController.dispose();
    _quickFocus.dispose();
    super.dispose();
  }

  String _fa(int value) => ref.read(appStringsProvider).money(value);

  Future<void> _addQuick() async {
    final parsed = parseMoneyQuickText(_quickController.text);
    if (parsed == null) {
      // Inline validation beside the field (not a transient
      // SnackBar the user can miss), focus stays for correction.
      setState(
        () => _quickError = ref.read(appStringsProvider).uxAmountRequired,
      );
      _quickFocus.requestFocus();
      return;
    }
    await ref
        .read(moneyRepositoryProvider)
        .add(
          kind: _kind,
          amountToman: parsed.amountToman,
          category: _category,
          note: parsed.note,
        );
    gardenSuccessHaptic();
    _quickController.clear();
    if (mounted) setState(() => _quickError = null);
    ref.invalidate(moneyTransactionsProvider);
    // Keep-open capture: focus returns to the field so several
    // entries can be logged back-to-back without re-tapping.
    _quickFocus.requestFocus();
  }

  Future<void> _deleteWithUndo(MoneyTransaction tx) async {
    final strings = ref.read(appStringsProvider);
    await ref.read(moneyRepositoryProvider).delete(tx.id);
    ref.invalidate(moneyTransactionsProvider);
    if (!mounted) return;
    showGardenUndoSnackBar(
      context,
      message: strings.uxTransactionDeleted,
      strings: strings,
      onUndo: () async {
        await ref.read(moneyRepositoryProvider).restore(tx);
        ref.invalidate(moneyTransactionsProvider);
      },
    );
  }

  Future<void> _setBudget() async {
    final controller = TextEditingController(
      text: _budgetToman?.toString() ?? '',
    );
    final entered = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(ref.read(appStringsProvider).monthlyExpenseBudget),
        content: TextField(
          controller: controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: ref.read(appStringsProvider).amountToman,
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(ref.read(appStringsProvider).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(ref.read(appStringsProvider).save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (entered == null) return;
    final value = int.tryParse(entered.replaceAll(RegExp(r'[^0-9]'), ''));
    final prefs = await SharedPreferences.getInstance();
    if (value == null || value <= 0) {
      await prefs.remove(_budgetKey);
      if (mounted) setState(() => _budgetToman = null);
    } else {
      await prefs.setInt(_budgetKey, value);
      if (mounted) setState(() => _budgetToman = value);
    }
  }

  Future<void> _exportCsv() async {
    final csv = await ref.read(moneyRepositoryProvider).exportCsv();
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ref.read(appStringsProvider).csvCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(moneyTransactionsProvider);
    final debts = ref.watch(moneyDebtsProvider).valueOrNull ?? const [];
    final categoryBudgets =
        ref.watch(moneyCategoryBudgetsProvider).valueOrNull ?? const {};
    final strings = ref.watch(appStringsProvider);
    final jalali = Jalali.now();
    final monthStart = Jalali(jalali.year, jalali.month, 1).toDateTime();
    final nextMonth = jalali.month == 12
        ? Jalali(jalali.year + 1, 1, 1).toDateTime()
        : Jalali(jalali.year, jalali.month + 1, 1).toDateTime();
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appMoney),
        actions: [
          IconButton(
            tooltip: strings.monthlyBudget,
            onPressed: _setBudget,
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: strings.csvExport,
            onPressed: _exportCsv,
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: transactionsAsync.when(
        loading: () => const SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: GardenSkeletonPage(),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(strings.moneyLoadError),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(moneyTransactionsProvider),
                child: Text(strings.retry),
              ),
            ],
          ),
        ),
        data: (transactions) {
          final month = transactions
              .where(
                (tx) =>
                    !tx.occurredAt.isBefore(monthStart) &&
                    tx.occurredAt.isBefore(nextMonth),
              )
              .toList();
          final income = month
              .where((tx) => tx.kind == MoneyKind.income)
              .fold<int>(0, (sum, tx) => sum + tx.amountToman);
          final expense = month
              .where((tx) => tx.kind == MoneyKind.expense)
              .fold<int>(0, (sum, tx) => sum + tx.amountToman);
          final budget = _budgetToman;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Text(
                strings.thisMonth,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _row(strings.income, _fa(income)),
                      _row(strings.expense, _fa(expense)),
                      const Divider(height: 24),
                      _row(strings.balance, _fa(income - expense), bold: true),
                      if (budget != null && budget > 0) ...[
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: (expense / budget).clamp(0, 1),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          expense > budget
                              ? strings.overBudget(
                                  _fa(budget),
                                  _fa(expense - budget),
                                )
                              : strings.budgetLeft(
                                  _fa(budget),
                                  _fa(budget - expense),
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                strings.cmCategoryReport,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final entry in _categoryTotals(month).entries) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(strings.categoryLabel(entry.key)),
                            Text(_fa(entry.value)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: expense == 0
                              ? 0
                              : (entry.value / expense).clamp(0, 1),
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            if (expense > 0)
                              strings.cmShareOfExpense(
                                strings.number(
                                  (entry.value * 100 / expense).round(),
                                ),
                              ),
                            if (categoryBudgets[entry.key] != null)
                              '${strings.cmCategoryBudgets}: '
                                  '${_fa(categoryBudgets[entry.key]!)}',
                          ].join(' • '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                      ],
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final category in _categories)
                            ActionChip(
                              label: Text(
                                '${strings.cmSetCategoryBudget}: '
                                '${strings.categoryLabel(category)}',
                              ),
                              onPressed: () => _setCategoryBudget(category),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.cmDebts,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: _addDebt,
                    child: Text(strings.cmAddDebt),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (debts.isEmpty)
                Text(strings.cmNoDebts)
              else
                for (final debt in debts)
                  Card(
                    child: ListTile(
                      minTileHeight: 64,
                      title: Text(debt.title),
                      subtitle: Text(
                        '${strings.cmDebtPaid}: ${_fa(debt.paidToman)} • '
                        '${strings.cmDebtRemaining}: '
                        '${_fa(debt.remainingToman)}',
                      ),
                      trailing: debt.settled
                          ? const Icon(Icons.check_circle_rounded)
                          : IconButton(
                              tooltip: strings.cmPayInstallment,
                              icon: const Icon(Icons.payments_rounded),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: () => _payInstallment(debt),
                            ),
                    ),
                  ),
              const SizedBox(height: 24),
              Text(
                strings.quickAdd,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              SegmentedButton<MoneyKind>(
                segments: [
                  ButtonSegment(
                    value: MoneyKind.expense,
                    label: Text(strings.expense),
                  ),
                  ButtonSegment(
                    value: MoneyKind.income,
                    label: Text(strings.income),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (selected) =>
                    setState(() => _kind = selected.first),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in _categories)
                    ChoiceChip(
                      label: Text(strings.categoryLabel(category)),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: VoiceOrTypeField(
                      controller: _quickController,
                      focusNode: _quickFocus,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: strings.moneyExample,
                        errorText: _quickError,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) {
                        if (_quickError != null) {
                          setState(() => _quickError = null);
                        }
                      },
                      onSubmitted: (_) => _addQuick(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(onPressed: _addQuick, child: Text(strings.save)),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                strings.ledger,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: strings.cmSearchLedger,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 12),
              if (transactions.isEmpty)
                GardenEmptyState(
                  title: strings.quickAdd,
                  message: strings.moneyEmpty,
                  actionLabel: strings.uxAddFirstTransaction,
                  onAction: () => _quickFocus.requestFocus(),
                )
              else
                for (final tx in transactions.where(
                  (tx) =>
                      _query.trim().isEmpty ||
                      tx.note.contains(_query.trim()) ||
                      tx.category.contains(_query.trim()),
                ))
                  Card(
                    child: ListTile(
                      minTileHeight: 56,
                      title: Text(
                        tx.note.isEmpty
                            ? strings.categoryLabel(tx.category)
                            : tx.note,
                      ),
                      subtitle: Text(
                        '${strings.categoryLabel(tx.category)} • '
                        '${strings.date(tx.occurredAt)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _fa(tx.signedToman),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: tx.kind == MoneyKind.income
                                  ? Colors.green.shade700
                                  : null,
                            ),
                          ),
                          IconButton(
                            tooltip: strings.deleteTransaction,
                            icon: const Icon(Icons.delete_outline_rounded),
                            // ≥48dp touch target (WCAG / agency std).
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: () => _deleteWithUndo(tx),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }


  Map<String, int> _categoryTotals(List<MoneyTransaction> month) {
    final totals = <String, int>{};
    for (final tx in month.where((tx) => tx.kind == MoneyKind.expense)) {
      totals[tx.category] = (totals[tx.category] ?? 0) + tx.amountToman;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  Future<int?> _amountDialog(String title) async {
    final strings = ref.read(appStringsProvider);
    final controller = TextEditingController();
    final entered = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: strings.amountToman),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(strings.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (entered == null) return null;
    return int.tryParse(entered.replaceAll(RegExp(r'[^0-9]'), ''));
  }

  Future<void> _setCategoryBudget(String category) async {
    final strings = ref.read(appStringsProvider);
    final value = await _amountDialog(
      '${strings.cmSetCategoryBudget}: ${strings.categoryLabel(category)}',
    );
    if (value == null) return;
    await ref.read(moneyRepositoryProvider).setCategoryBudget(category, value);
    ref.invalidate(moneyCategoryBudgetsProvider);
  }

  Future<void> _addDebt() async {
    final strings = ref.read(appStringsProvider);
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.cmAddDebt),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: InputDecoration(labelText: strings.cmDebtTitle),
            ),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: strings.cmDebtTotal),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.save),
          ),
        ],
      ),
    );
    final total = int.tryParse(
      amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final title = titleController.text.trim();
    titleController.dispose();
    amountController.dispose();
    if (saved != true || total == null || total <= 0 || title.isEmpty) return;
    await ref
        .read(moneyRepositoryProvider)
        .addDebt(title: title, totalToman: total);
    ref.invalidate(moneyDebtsProvider);
  }

  Future<void> _payInstallment(MoneyDebt debt) async {
    final strings = ref.read(appStringsProvider);
    final value = await _amountDialog(strings.cmPayInstallment);
    if (value == null || value <= 0) return;
    await ref.read(moneyRepositoryProvider).payInstallment(debt, value);
    ref.invalidate(moneyDebtsProvider);
    ref.invalidate(moneyTransactionsProvider);
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = bold
        ? const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
