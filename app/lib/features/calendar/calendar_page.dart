import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/logic/calendar_logic.dart';
import '../../core/logic/dates.dart';
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../../data/database/app_database.dart';
import '../hubs/garden_v2_kit.dart';
import '../tasks/program_garden_widgets.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/task_models.dart';
import '../tasks/task_repository.dart';
import '../tasks/tasks_controller.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

List<String> _jalaliMonths(AppStrings s) => [
  s.smFarvardin,
  s.smOrdibehesht,
  s.smKhordad,
  s.smTir,
  s.smMordad,
  s.smShahrivar,
  s.smMehr,
  s.smAban,
  s.smAzar,
  s.smDey,
  s.smBahman,
  s.smEsfand,
];

/// One/two-letter weekday heads: full names clipped with
/// ellipses in the 7-column grid at 390dp (v8 screenshot).
/// Full names stay in semantics via [_jalaliWeekdaysFull].
List<String> _jalaliWeekdaysShort(AppStrings s) => [
  s.smS,
  s.smS2,
  s.smM,
  s.smT,
  s.smW,
  s.smT2,
  s.smF,
];
List<String> _jalaliWeekdaysFull(AppStrings s) => [
  s.weekdaySat,
  s.weekdaySun,
  s.weekdayMon,
  s.weekdayTue,
  s.weekdayWed,
  s.weekdayThu,
  s.weekdayFri,
];

/// Living Garden Jalali calendar, v6 «Iconly style»: mesh hero
/// with the selected Jalali day as the giant number, white
/// radius-32 month card (correct month lengths and leap years
/// via shamsi_date), today as the black disc, days with real
/// tasks dotted, tap a day to see and add its tasks. Day
/// selection, month navigation and the add-for-day flow behave
/// exactly as before; task rows toggle/edit/swipe like the
/// tasks page, and the page watches the tasks controller so
/// those actions repaint the day list immediately.
class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  AppStrings get s => ref.read(appStringsProvider);

  late int _year;
  late int _month;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final j = Jalali.fromDateTime(now);
    _year = j.year;
    _month = j.month;
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  void _previousMonth() {
    final prev = previousJalaliMonth(_year, _month);
    setState(() {
      _year = prev.year;
      _month = prev.month;
    });
  }

  void _nextMonth() {
    final next = nextJalaliMonth(_year, _month);
    setState(() {
      _year = next.year;
      _month = next.month;
    });
  }

  void _goToday() {
    final now = DateTime.now();
    final j = Jalali.fromDateTime(now);
    setState(() {
      _year = j.year;
      _month = j.month;
      _selectedDay = DateTime(now.year, now.month, now.day);
    });
  }

  Future<void> _addTaskForDay() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => TaskEditorSheet(presetDay: _selectedDay),
    );
    await ref.read(tasksControllerProvider.notifier).refresh();
  }

  Future<void> _editTask(TaskItem task) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => TaskEditorSheet(task: task),
    );
    await ref.read(tasksControllerProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    // Rebuild when tasks change anywhere (toggle/swipe/edit here or
    // on another page) so the grid dots and day list stay truthful.
    ref.watch(tasksControllerProvider);

    final grid = JalaliMonthGrid(_year, _month);
    final repo = TaskRepository(ref.watch(appDatabaseProvider));
    final monthStart = Jalali(_year, _month, 1).toDateTime();
    final monthEnd = Jalali(
      _year,
      _month,
      grid.cells.whereType<Jalali>().length,
    ).toDateTime().add(const Duration(days: 1));
    final now = DateTime.now();
    final todayJalali = Jalali.fromDateTime(now);
    final showingCurrentMonth =
        _year == todayJalali.year && _month == todayJalali.month;
    final selectedIsToday = isToday(_selectedDay);

    return GardenProgramBackground(
      child: ListView(
        padding: programPagePadding(context),
        children: [
          GardenV2Entrance(
            index: 0,
            child: GardenHeroHeader(
              assetPath: 'assets/images/garden/hero_calendar.webp',
              art: ProgramHeroArt.sundial,
              tag: s.navPlan,
              title: s.smNavCalendar,
              // Giant number = selected Jalali day (real date).
              value: s.digits(Jalali.fromDateTime(_selectedDay).day.toString()),
              subtitle: s.smWeekdayDateSuffix.smArgs([
                s.weekday(_selectedDay),
                s.smDate(_selectedDay),
                selectedIsToday ? s.smDotToday : '',
              ]),
            ),
          ),
          const SizedBox(height: GardenSpace.cardGap),
          BigCard(
            padding: const EdgeInsets.all(GardenSpace.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const GardenDirectionalIcon(
                        icon: GardenIcons.chevronRight,
                      ),
                      tooltip: s.smPreviousMonth,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: _previousMonth,
                    ),
                    Expanded(
                      child: Text(
                        '${_jalaliMonths(s)[_month - 1]} '
                        '${s.digits(_year.toString())}',
                        textAlign: TextAlign.center,
                        style: context.gardenV6
                            .bigValueStyle(tokens)
                            .copyWith(fontSize: 22),
                      ),
                    ),
                    IconButton(
                      icon: const GardenDirectionalIcon(
                        icon: GardenIcons.chevronLeft,
                      ),
                      tooltip: s.smNextMonth,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: _nextMonth,
                    ),
                  ],
                ),
                if (!showingCurrentMonth || !selectedIsToday)
                  Align(
                    alignment: AlignmentDirectional.center,
                    child: TextButton.icon(
                      onPressed: _goToday,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      icon: const GardenIcon(GardenIcons.todayOutlined),
                      label: Text(s.smBackToToday),
                    ),
                  ),
                const SizedBox(height: GardenSpace.s8),
                // Weekday labels share the grid's exact column
                // geometry (Expanded cells + 4dp gutters), so each
                // label centres over its day column.
                Row(
                  children: [
                    for (
                      var i = 0;
                      i < _jalaliWeekdaysShort(s).length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(width: GardenSpace.s4),
                      Expanded(
                        child: Center(
                          child: Semantics(
                            label: _jalaliWeekdaysFull(s)[i],
                            child: ExcludeSemantics(
                              child: Text(
                                _jalaliWeekdaysShort(s)[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens
                                    .labelStyle(
                                      // جمعه in berry, the rest muted —
                                      // both text-safe in either mode.
                                      color: i == 6
                                          ? tokens.berryText
                                          : tokens.mutedText,
                                    )
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: GardenSpace.s8),
                FutureBuilder<Set<DateTime>>(
                  future: repo.daysWithTasks(monthStart, monthEnd),
                  builder: (context, snapshot) {
                    final busyDays = snapshot.data ?? const <DateTime>{};
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                mainAxisSpacing: 4,
                                crossAxisSpacing: 4,
                                // >= 48dp tall cells even on narrow
                                // phones, where 1:1 would shrink
                                // below the touch floor.
                                mainAxisExtent: 52,
                              ),
                          itemCount: grid.cells.length,
                          itemBuilder: (context, index) {
                            final jalali = grid.cells[index];
                            if (jalali == null) {
                              return const SizedBox.shrink();
                            }
                            final gregorian = jalali.toDateTime();
                            final dayStart = DateTime(
                              gregorian.year,
                              gregorian.month,
                              gregorian.day,
                            );
                            return _DayCell(
                              jalali: jalali,
                              monthName: _jalaliMonths(s)[_month - 1],
                              isTodayCell: isToday(dayStart),
                              isSelected: isSameDay(dayStart, _selectedDay),
                              hasTasks: busyDays.contains(dayStart),
                              onTap: () =>
                                  setState(() => _selectedDay = dayStart),
                            );
                          },
                        ),
                        if (snapshot.hasError) ...[
                          const SizedBox(height: GardenSpace.s12),
                          GardenProgramError(onRetry: () => setState(() {})),
                        ],
                        // No busy-days caption (v8): the dots
                        // on the grid already say it.
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: GardenSpace.sectionGap),
          GardenV2SectionHeader(
            title: selectedIsToday
                ? s.todayTasksTitle
                : s.smPairComma.smArgs([
                    s.weekday(_selectedDay),
                    s.smDate(_selectedDay),
                  ]),
          ),
          const SizedBox(height: GardenSpace.sectionHeaderGap),
          FutureBuilder<List<TaskItem>>(
            future: repo.tasksDueOn(_selectedDay),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: GardenSpace.s16),
                  child: GardenV2Skeleton(rows: 3),
                );
              }
              if (snapshot.hasError) {
                return GardenV2Error(onRetry: () => setState(() {}));
              }
              final tasks = snapshot.data ?? const <TaskItem>[];
              if (tasks.isEmpty) {
                return BigCard(
                  child: GardenEmptyState(
                    illustration: programClayImage('calendar', size: 88),
                    title: s.smThisDayIsQuiet,
                    message: s.smNoTasksForDay,
                    actionLabel: s.smAddTaskForDay,
                    onAction: _addTaskForDay,
                  ),
                );
              }
              final done = tasks.where((t) => t.completed).length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    s.smTasksDone.smArgs([
                      s.number(tasks.length),
                      s.number(done),
                    ]),
                    style: tokens.bodySmallStyle(color: tokens.mutedText),
                  ),
                  const SizedBox(height: GardenSpace.s12),
                  for (final task in tasks) ...[
                    GardenProgramTaskRow(
                      task: task,
                      subtitle: task.dueAt == null
                          ? null
                          : formatTimeOfDay(
                              task.dueAt!.hour,
                              task.dueAt!.minute,
                            ),
                      onToggle: () => ref
                          .read(tasksControllerProvider.notifier)
                          .toggleComplete(task),
                      onDefer: () => deferTaskWithUndo(context, ref, task),
                      onDelete: () => deleteTaskWithUndo(context, ref, task),
                      actionIcon: GardenIcons.editOutlined,
                      actionLabel: '${s.edit} «${task.title}»',
                      onAction: () => _editTask(task),
                    ),
                    const SizedBox(height: GardenSpace.cardGap),
                  ],
                  BlackPillButton(
                    label: s.smAddTaskForDay,
                    icon: GardenIcons.addRounded,
                    onPressed: _addTaskForDay,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// One Jalali day cell: today = primary fill, selected = stronger
/// container tint + bold numeral, busy = dot. Announced as one
/// selected/unselected button with the full Jalali date.
class _DayCell extends ConsumerWidget {
  const _DayCell({
    required this.jalali,
    required this.monthName,
    required this.isTodayCell,
    required this.isSelected,
    required this.hasTasks,
    required this.onTap,
  });

  final Jalali jalali;
  final String monthName;
  final bool isTodayCell;
  final bool isSelected;
  final bool hasTasks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final label = s.smDayCellSemantic.smArgs([
      s.digits(jalali.day.toString()),
      monthName,
      isTodayCell ? s.smCommaToday : '',
      hasTasks ? s.smCommaHasTasks : '',
    ]);
    final foreground = isTodayCell ? v6.onCta : v6.onCard;
    // Concentric with the radius-32 month card inset by its 16
    // padding: the cell keeps a soft 16 corner.
    final radius = BorderRadius.circular(16);
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: tokens.primary.withValues(alpha: 0.12),
            focusColor: tokens.focusRing.withValues(alpha: 0.16),
            child: AnimatedContainer(
              duration: GardenEffects.of(context).duration(tokens.motionBase),
              curve: tokens.motionCurve,
              decoration: BoxDecoration(
                // v6: today = black fill, selected = clearly
                // deeper CTA wash + bold numeral, plain day =
                // whisper ground. Borderless (owner rule) —
                // selection reads by fill and weight, no ring.
                color: isTodayCell
                    ? v6.cta
                    : isSelected
                    ? v6.cta.withValues(alpha: v6.isDark ? 0.28 : 0.14)
                    : v6.tileGround.withValues(alpha: 0.45),
                borderRadius: radius,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    s.digits(jalali.day.toString()),
                    style: tokens
                        .bodyStyle(
                          color: foreground,
                          weight: isTodayCell || isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        )
                        .copyWith(
                          height: 1.3,
                          fontFeatures: GardenType.tabular,
                        ),
                  ),
                  const SizedBox(height: GardenSpace.s4),
                  // Fixed 8dp dot slot: day numbers share one
                  // baseline whether or not the day has tasks.
                  SizedBox(
                    height: GardenSpace.s8,
                    child: hasTasks
                        ? Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: isTodayCell ? v6.onCta : v6.badge,
                                shape: BoxShape.circle,
                              ),
                              child: const SizedBox(width: 6, height: 6),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
