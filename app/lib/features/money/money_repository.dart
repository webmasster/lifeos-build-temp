import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';

/// Money module (superapp order 2026-12-24): a secure, transparent
/// personal ledger. No bank connection, no banking claims — the
/// user records income/expense themselves; rows live in the same
/// SQLCipher-encrypted database, inside the encrypted backup,
/// export and deletion flows like every other module.
enum MoneyKind { income, expense }

class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.kind,
    required this.amountToman,
    required this.category,
    required this.note,
    required this.occurredAt,
  });

  final int id;
  final MoneyKind kind;

  /// Always positive; direction is [kind]. Toman, integer.
  final int amountToman;
  final String category;
  final String note;
  final DateTime occurredAt;

  int get signedToman => kind == MoneyKind.income ? amountToman : -amountToman;
}

/// A debt / installment plan the user tracks themselves
/// (1.5.0): total, paid so far, optional due date. Recording a
/// payment also writes a real expense row, so the ledger and
/// the debt never disagree.
class MoneyDebt {
  const MoneyDebt({
    required this.id,
    required this.title,
    required this.totalToman,
    required this.paidToman,
    this.dueAt,
  });

  final int id;
  final String title;
  final int totalToman;
  final int paidToman;
  final DateTime? dueAt;

  int get remainingToman =>
      (totalToman - paidToman).clamp(0, totalToman).toInt();
  bool get settled => remainingToman == 0;
}

class MoneyMonthSummary {
  const MoneyMonthSummary({
    required this.incomeToman,
    required this.expenseToman,
    required this.byCategory,
  });

  final int incomeToman;
  final int expenseToman;
  final Map<String, int> byCategory;

  int get balanceToman => incomeToman - expenseToman;
}

/// Parses a Persian quick-capture money line such as
/// «۵۰ هزار ناهار», «2 میلیون حقوق» or «۱۲۰۰۰۰ تومان تاکسی».
/// Returns null when no positive amount is present — never
/// invents a number.
({int amountToman, String note})? parseMoneyQuickText(String raw) {
  var text = raw.trim();
  if (text.isEmpty) return null;
  const faDigits = '۰۱۲۳۴۵۶۷۸۹';
  const arDigits = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final ch in text.split('')) {
    final fa = faDigits.indexOf(ch);
    final ar = arDigits.indexOf(ch);
    if (fa >= 0) {
      buffer.write(fa);
    } else if (ar >= 0) {
      buffer.write(ar);
    } else if (ch != '٬' && ch != ',') {
      buffer.write(ch);
    }
  }
  text = buffer.toString();
  final match = RegExp(
    r'(\d+(?:\.\d+)?)\s*(میلیارد|میلیون|هزار)?',
  ).firstMatch(text);
  if (match == null) return null;
  final base = double.tryParse(match.group(1)!);
  if (base == null || base <= 0) return null;
  final multiplier = switch (match.group(2)) {
    'هزار' => 1000,
    'میلیون' => 1000000,
    'میلیارد' => 1000000000,
    _ => 1,
  };
  final amount = (base * multiplier).round();
  if (amount <= 0) return null;
  final note = text
      .replaceRange(match.start, match.end, ' ')
      .replaceAll('تومان', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return (amountToman: amount, note: note);
}

class MoneyRepository {
  MoneyRepository(this._db);

  final AppDatabase _db;

  Future<List<MoneyTransaction>> list({int limit = 200}) async {
    final rows = await _db
        .customSelect(
          'SELECT id, kind, amount_toman, category, note, '
          'occurred_at FROM money_transactions '
          'ORDER BY occurred_at DESC, id DESC LIMIT ?',
          variables: [Variable.withInt(limit)],
        )
        .get();
    return [
      for (final row in rows)
        MoneyTransaction(
          id: row.read<int>('id'),
          kind: row.read<String>('kind') == 'income'
              ? MoneyKind.income
              : MoneyKind.expense,
          amountToman: row.read<int>('amount_toman'),
          category: row.read<String>('category'),
          note: row.read<String>('note'),
          occurredAt: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('occurred_at'),
          ),
        ),
    ];
  }

  Future<int> add({
    required MoneyKind kind,
    required int amountToman,
    required String category,
    String note = '',
    DateTime? occurredAt,
  }) async {
    if (amountToman <= 0) {
      throw ArgumentError.value(amountToman, 'amountToman', 'must be > 0');
    }
    final at = occurredAt ?? DateTime.now();
    await _db.customStatement(
      'INSERT INTO money_transactions '
      '(kind, amount_toman, category, note, occurred_at, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [
        kind.name,
        amountToman,
        category.trim().isEmpty ? 'سایر' : category.trim(),
        note.trim(),
        at.millisecondsSinceEpoch,
        DateTime.now().millisecondsSinceEpoch,
      ],
    );
    final row = await _db
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    return row.read<int>('id');
  }

  Future<void> delete(int id) =>
      _db.customStatement('DELETE FROM money_transactions WHERE id = ?', [id]);

  /// Undo of [delete]: re-inserts the exact row (same id, kind,
  /// amount, category, note and timestamps), so a mistaken
  /// delete is fully reversible from the Undo SnackBar.
  Future<void> restore(MoneyTransaction tx) => _db.customStatement(
    'INSERT INTO money_transactions '
    '(id, kind, amount_toman, category, note, occurred_at, '
    'created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
    [
      tx.id,
      tx.kind.name,
      tx.amountToman,
      tx.category,
      tx.note,
      tx.occurredAt.millisecondsSinceEpoch,
      tx.occurredAt.millisecondsSinceEpoch,
    ],
  );

  /// Summary for the Jalali month containing [anchor] is computed
  /// by the caller passing Gregorian bounds; the repository stays
  /// calendar-agnostic and exact.
  Future<MoneyMonthSummary> summaryBetween(
    DateTime from,
    DateTime toExclusive,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT kind, category, SUM(amount_toman) AS total '
          'FROM money_transactions '
          'WHERE occurred_at >= ? AND occurred_at < ? '
          'GROUP BY kind, category',
          variables: [
            Variable.withInt(from.millisecondsSinceEpoch),
            Variable.withInt(toExclusive.millisecondsSinceEpoch),
          ],
        )
        .get();
    var income = 0;
    var expense = 0;
    final byCategory = <String, int>{};
    for (final row in rows) {
      final total = row.read<int>('total');
      if (row.read<String>('kind') == 'income') {
        income += total;
      } else {
        expense += total;
        byCategory[row.read<String>('category')] = total;
      }
    }
    return MoneyMonthSummary(
      incomeToman: income,
      expenseToman: expense,
      byCategory: byCategory,
    );
  }

  // --- 1.5.0: category budgets + debts/installments ---

  Future<Map<String, int>> categoryBudgets() async {
    final rows = await _db
        .customSelect(
          'SELECT category, monthly_limit_toman '
          'FROM money_category_budgets',
        )
        .get();
    return {
      for (final row in rows)
        row.read<String>('category'): row.read<int>('monthly_limit_toman'),
    };
  }

  Future<void> setCategoryBudget(String category, int? limitToman) async {
    if (limitToman == null || limitToman <= 0) {
      await _db.customStatement(
        'DELETE FROM money_category_budgets WHERE category = ?',
        [category],
      );
      return;
    }
    await _db.customStatement(
      'INSERT INTO money_category_budgets '
      '(category, monthly_limit_toman, updated_at) VALUES (?, ?, ?) '
      'ON CONFLICT(category) DO UPDATE SET '
      'monthly_limit_toman = excluded.monthly_limit_toman, '
      'updated_at = excluded.updated_at',
      [category, limitToman, DateTime.now().millisecondsSinceEpoch],
    );
  }

  Future<List<MoneyDebt>> debts() async {
    final rows = await _db
        .customSelect(
          'SELECT id, title, total_toman, paid_toman, due_at '
          'FROM money_debts ORDER BY due_at IS NULL, due_at, id',
        )
        .get();
    return [
      for (final row in rows)
        MoneyDebt(
          id: row.read<int>('id'),
          title: row.read<String>('title'),
          totalToman: row.read<int>('total_toman'),
          paidToman: row.read<int>('paid_toman'),
          dueAt: row.readNullable<int>('due_at') == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(
                  row.readNullable<int>('due_at')!,
                ),
        ),
    ];
  }

  Future<int> addDebt({
    required String title,
    required int totalToman,
    DateTime? dueAt,
  }) async {
    if (totalToman <= 0 || title.trim().isEmpty) {
      throw ArgumentError('debt needs a title and a positive total');
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customStatement(
      'INSERT INTO money_debts '
      '(title, total_toman, paid_toman, due_at, created_at, '
      'updated_at) VALUES (?, ?, 0, ?, ?, ?)',
      [
        title.trim(),
        totalToman,
        dueAt?.millisecondsSinceEpoch,
        now,
        now,
      ],
    );
    final row = await _db
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    return row.read<int>('id');
  }

  /// Records an installment payment: bumps paid_toman (never
  /// past the total) AND writes the matching expense row.
  Future<void> payInstallment(MoneyDebt debt, int amountToman) async {
    if (amountToman <= 0) {
      throw ArgumentError.value(amountToman, 'amountToman', 'must be > 0');
    }
    final applied = amountToman > debt.remainingToman
        ? debt.remainingToman
        : amountToman;
    if (applied <= 0) return;
    await _db.customStatement(
      'UPDATE money_debts SET paid_toman = paid_toman + ?, '
      'updated_at = ? WHERE id = ?',
      [applied, DateTime.now().millisecondsSinceEpoch, debt.id],
    );
    await add(
      kind: MoneyKind.expense,
      amountToman: applied,
      category: 'سایر',
      note: debt.title,
    );
  }

  Future<void> deleteDebt(int id) =>
      _db.customStatement('DELETE FROM money_debts WHERE id = ?', [id]);

  /// Plain CSV export of the whole ledger. The UI warns that the
  /// exported file is readable by whoever holds it.
  Future<String> exportCsv() async {
    final all = await list(limit: 100000);
    final buffer = StringBuffer('date,kind,amount_toman,category,note\n');
    for (final tx in all.reversed) {
      String cell(String value) => '"${value.replaceAll('"', '""')}"';
      buffer.writeln(
        '${tx.occurredAt.toIso8601String()},${tx.kind.name},'
        '${tx.amountToman},${cell(tx.category)},${cell(tx.note)}',
      );
    }
    return buffer.toString();
  }
}

final moneyRepositoryProvider = Provider<MoneyRepository>(
  (ref) => MoneyRepository(ref.watch(appDatabaseProvider)),
);

final moneyTransactionsProvider = FutureProvider<List<MoneyTransaction>>(
  (ref) => ref.watch(moneyRepositoryProvider).list(),
);

final moneyDebtsProvider = FutureProvider<List<MoneyDebt>>(
  (ref) => ref.watch(moneyRepositoryProvider).debts(),
);

final moneyCategoryBudgetsProvider = FutureProvider<Map<String, int>>(
  (ref) => ref.watch(moneyRepositoryProvider).categoryBudgets(),
);
