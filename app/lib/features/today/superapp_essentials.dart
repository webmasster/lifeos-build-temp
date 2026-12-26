import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/navigation/nav_model.dart';
import '../../core/l10n/app_locale.dart';
import '../money/money_repository.dart';
import '../notes/notes_repository.dart';

/// Superapp home essentials: at most one real signal from each
/// internal app beyond the day plan itself — this Jalali month's
/// money balance and the latest note/journal — each one tap into
/// its app. Nothing invented: empty apps say so honestly and
/// still open in one tap. Home shows only what matters.
class SuperAppEssentials extends ConsumerWidget {
  const SuperAppEssentials({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final moneyAsync = ref.watch(moneyTransactionsProvider);
    final notesAsync = ref.watch(lifeNotesProvider);
    final jalali = Jalali.now();
    final monthStart = Jalali(jalali.year, jalali.month, 1).toDateTime();
    final nextMonth = jalali.month == 12
        ? Jalali(jalali.year + 1, 1, 1).toDateTime()
        : Jalali(jalali.year, jalali.month + 1, 1).toDateTime();

    final money = moneyAsync.valueOrNull;
    String moneyLine;
    if (moneyAsync.isLoading && money == null) {
      moneyLine = strings.loading;
    } else if (money == null) {
      moneyLine = strings.moneyOpenRetry;
    } else {
      final month = money.where(
        (tx) =>
            !tx.occurredAt.isBefore(monthStart) &&
            tx.occurredAt.isBefore(nextMonth),
      );
      if (month.isEmpty) {
        moneyLine = strings.noTransactionsMonth;
      } else {
        final balance = month.fold<int>(
          0,
          (sum, tx) => sum + tx.signedToman,
        );
        moneyLine = '${strings.moneyBalanceMonth}: ${strings.money(balance)}';
      }
    }

    final notes = notesAsync.valueOrNull;
    String notesLine;
    if (notesAsync.isLoading && notes == null) {
      notesLine = strings.loading;
    } else if (notes == null) {
      notesLine = strings.notesOpenRetry;
    } else if (notes.isEmpty) {
      notesLine = strings.noNotesYet;
    } else {
      final latest = notes.first;
      notesLine = strings.latestLine(latest.isJournal, latest.title);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _EssentialTile(
          title: strings.appMoney,
          line: moneyLine,
          onTap: () => goToPage(ref, NavPage.money),
        ),
        const SizedBox(height: 12),
        _EssentialTile(
          title: strings.notesJournal,
          line: notesLine,
          onTap: () => goToPage(ref, NavPage.notes),
        ),
      ],
    );
  }
}

class _EssentialTile extends StatelessWidget {
  const _EssentialTile({
    required this.title,
    required this.line,
    required this.onTap,
  });

  final String title;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        minTileHeight: 56,
        title: Text(title),
        subtitle: Text(line, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
