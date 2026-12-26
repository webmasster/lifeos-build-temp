import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/design_system/garden_pressable.dart';
import '../../core/focus/focus_logic.dart' show formatTimerSeconds;
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_ux.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/theme/garden_tokens.dart';
import '../focus/focus_controller.dart';
import '../habits/habits_controller.dart';
import '../money/money_repository.dart';
import '../notes/notes_repository.dart';
import '../nutrition/nutrition_controller.dart';
import '../tasks/tasks_controller.dart';

/// Commercial-minimal overview (1.5.0 redesign): one calm home
/// surface. A date line, a single summary strip of real numbers,
/// one-tap quick actions, then every internal app as a clean row
/// in ONE grouped surface — no stack of competing cards, no chips.
/// Garden identity lives in the green accent and the growth row,
/// not in decoration. Every number is real provider data; empty
/// or loading states say so — nothing invented.
class OverviewPage extends ConsumerWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tasksAsync = ref.watch(tasksControllerProvider);
    final habitsAsync = ref.watch(habitsControllerProvider);
    final moneyAsync = ref.watch(moneyTransactionsProvider);
    final notesAsync = ref.watch(lifeNotesProvider);
    final nutritionAsync = ref.watch(nutritionControllerProvider);
    final focus = ref.watch(focusControllerProvider);
    final garden = context.garden;
    final text = Theme.of(context).textTheme;

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final tasks = tasksAsync.valueOrNull?.tasks;
    final openToday = tasks
        ?.where(
          (t) =>
              !t.completed &&
              t.dueAt != null &&
              !t.dueAt!.isBefore(todayStart) &&
              t.dueAt!.isBefore(todayStart.add(const Duration(days: 1))),
        )
        .length;
    final habits = habitsAsync.valueOrNull;
    final jalali = Jalali.now();
    final monthStart = Jalali(jalali.year, jalali.month, 1).toDateTime();
    final nextMonth = jalali.month == 12
        ? Jalali(jalali.year + 1, 1, 1).toDateTime()
        : Jalali(jalali.year, jalali.month + 1, 1).toDateTime();
    final money = moneyAsync.valueOrNull;
    final monthMoney = money?.where(
      (tx) =>
          !tx.occurredAt.isBefore(monthStart) &&
          tx.occurredAt.isBefore(nextMonth),
    );
    final notes = notesAsync.valueOrNull;
    final nutrition = nutritionAsync.valueOrNull;

    String line(String? value) => value ?? strings.loading;

    return Scaffold(
      appBar: AppBar(title: Text(strings.overview)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          garden.pageMargin,
          8,
          garden.pageMargin,
          40,
        ),
        children: [
          Text(strings.overviewSubtitle, style: text.bodyMedium),
          const SizedBox(height: 24),
          // Summary strip: the three numbers that matter today,
          // typographic only — no boxes inside boxes.
          Row(
            children: [
              _SummaryStat(
                value: openToday == null ? '…' : strings.number(openToday),
                label: strings.openTasksToday,
              ),
              _SummaryStat(
                value: habits == null ? '…' : strings.number(habits.length),
                label: strings.habitsToday,
              ),
              _SummaryStat(
                value: strings.number(focus.todayMinutes),
                label: strings.focusToday,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(strings.uxQuickActions, style: text.titleMedium),
          const SizedBox(height: 12),
          // One horizontal row: capture without opening each app.
          // Water logs immediately; Pomodoro starts with the
          // persisted last purpose; the rest land on the exact
          // composer surface.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _QuickAction(
                  icon: Icons.add_task_rounded,
                  label: strings.uxAddTask,
                  onPressed: () => goToPage(ref, NavPage.tasks),
                ),
                _QuickAction(
                  icon: Icons.water_drop_outlined,
                  label: strings.uxAddWater(strings.number(250)),
                  onPressed: () async {
                    await ref
                        .read(nutritionControllerProvider.notifier)
                        .addWater(250);
                    gardenSuccessHaptic();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            strings.uxWaterAdded(strings.number(250)),
                          ),
                        ),
                      );
                    }
                  },
                ),
                _QuickAction(
                  icon: Icons.timer_outlined,
                  label: focus.isIdle
                      ? strings.uxStartPomodoro
                      : '${strings.uxOpenPomodoro} · '
                            '${strings.digits(formatTimerSeconds(focus.remainingSecondsAt(DateTime.now())))}',
                  onPressed: () async {
                    if (focus.isIdle) {
                      await ref
                          .read(focusControllerProvider.notifier)
                          .startFocus();
                      gardenSuccessHaptic();
                    }
                    if (context.mounted) {
                      goToPage(ref, SuperApp.pomodoro.homePage);
                    }
                  },
                ),
                _QuickAction(
                  icon: Icons.menu_book_outlined,
                  label: strings.uxWriteJournal,
                  onPressed: () => goToPage(ref, NavPage.notes),
                ),
                _QuickAction(
                  icon: Icons.payments_outlined,
                  label: strings.uxAddExpense,
                  onPressed: () => goToPage(ref, NavPage.money),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          // Every internal app, one grouped surface, clean rows.
          // Each row is one tap to that app (≤2 taps to anything).
          DecoratedBox(
            decoration: BoxDecoration(
              color: garden.surfaceRaised,
              borderRadius: BorderRadius.circular(garden.radiusCard),
            ),
            child: Column(
              children: [
                _AppRow(
                  title: strings.appPlan,
                  line: line(
                    openToday == null
                        ? null
                        : '${strings.number(openToday)} '
                              '${strings.openTasksToday}',
                  ),
                  onTap: () => goToPage(ref, SuperApp.plan.homePage),
                ),
                _AppRow(
                  title: strings.appGrowth,
                  line: line(
                    habits == null
                        ? null
                        : '${strings.number(habits.length)} '
                              '${strings.habitsToday}',
                  ),
                  onTap: () => goToPage(ref, SuperApp.growth.homePage),
                ),
                _AppRow(
                  title: strings.appMoney,
                  line: line(
                    monthMoney == null
                        ? null
                        : monthMoney.isEmpty
                        ? strings.noTransactionsMonth
                        : '${strings.moneyBalanceMonth}: '
                              '${strings.money(monthMoney.fold<int>(0, (sum, tx) => sum + tx.signedToman))}',
                  ),
                  onTap: () => goToPage(ref, SuperApp.money.homePage),
                ),
                _AppRow(
                  title: strings.appBody,
                  line: line(
                    nutrition == null
                        ? null
                        : '${strings.waterToday}: '
                              '${strings.number(nutrition.waterMlToday)} ml',
                  ),
                  onTap: () => goToPage(ref, SuperApp.body.homePage),
                ),
                _AppRow(
                  title: strings.appPomodoro,
                  line:
                      '${strings.number(focus.todayMinutes)} '
                      '${strings.focusToday}',
                  onTap: () => goToPage(ref, SuperApp.pomodoro.homePage),
                ),
                _AppRow(
                  title: strings.appLearning,
                  line: strings.learningShort,
                  onTap: () => goToPage(ref, SuperApp.learning.homePage),
                ),
                _AppRow(
                  title: strings.latestNote,
                  line: line(
                    notes == null
                        ? null
                        : notes.isEmpty
                        ? strings.noNotesYet
                        : notes.first.title,
                  ),
                  onTap: () => goToPage(ref, NavPage.notes),
                  last: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One summary number: big value, quiet label, no container.
class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final garden = context.garden;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: text.headlineMedium?.copyWith(color: garden.primary),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: text.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Quick-action button with a guaranteed ≥48dp touch target and a
/// single semantics button node (icon + label together).
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Semantics(
        button: true,
        label: label,
        child: FilledButton.tonalIcon(
          onPressed: onPressed,
          icon: Icon(icon, size: 20),
          label: Text(label),
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
    );
  }
}

/// One internal-app row inside the grouped surface.
class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.title,
    required this.line,
    required this.onTap,
    this.last = false,
  });

  final String title;
  final String line;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final garden = context.garden;
    return Column(
      children: [
        ListTile(
          minTileHeight: 64,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          title: Text(title),
          subtitle: Text(line, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: garden.mutedText,
          ),
          onTap: onTap,
        ),
        // No hairline dividers (owner hard rule): rows separate
        // by rhythm and the grouped surface alone.
        if (!last) const SizedBox(height: 2),
      ],
    );
  }
}
