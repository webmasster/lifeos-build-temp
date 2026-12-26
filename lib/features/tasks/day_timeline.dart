import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/logic/dates.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../focus/focus_repository.dart';
import '../habits/habit_repository.dart';
import 'task_models.dart';

/// Visual day timeline (Structured pattern) for the برنامه tab.
///
/// Data honesty contract — every block comes from a real stored
/// time, never an invented one:
///
/// * Tasks: [TaskItem.dueAt] carries a time of day and the rest of
///   the app already presents it as the task's time (calendar rows,
///   task subtitles, reminders). The block length is
///   [TaskItem.estimatedMinutes]; when that is null the coach's
///   documented 30-minute default is used and the block says so.
///   Model limit: there is no "has explicit time" flag, and the
///   editor defaults a date-only task to 09:00, so such a task
///   appears at 09:00 — exactly as the calendar already shows it.
///   Tasks with no due date, and open overdue tasks, have no time
///   today and are listed in the «بدون ساعت» section instead.
/// * Focus: real [FocusSession] rows that started today
///   (focus/flow only; breaks are not day blocks). A running
///   session ends at its stored [FocusSession.endsAt], or at "now"
///   for count-up flow.
/// * Habit reminders: [HabitItem.reminderMinutes] when set. The
///   model has no weekday schedule, so a reminder is shown every
///   day; it is a point in time, drawn as a short marker block.
///
/// No database change is involved. The widget is animation-free by
/// construction (reduce-motion / performance-mode safe) and uses
/// fake glass only — no live blur.

enum TimelineBlockKind { task, focus, habitReminder }

/// One timed block on today's timeline. Times are minutes after
/// local midnight, clamped to the day.
class DayTimelineBlock {
  const DayTimelineBlock({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.startMinutes,
    required this.endMinutes,
    required this.completed,
    this.task,
  });

  /// Stable id: `task:<id>`, `focus:<id>` or `habit:<id>`.
  final String id;
  final TimelineBlockKind kind;
  final String title;
  final String subtitle;
  final int startMinutes;
  final int endMinutes;
  final bool completed;

  /// The source task for [TimelineBlockKind.task] blocks, so the
  /// caller can open the editor without a second lookup.
  final TaskItem? task;

  int get durationMinutes => math.max(0, endMinutes - startMinutes);
}

/// A free stretch of the day with no block in it.
class TimelineGap {
  const TimelineGap({required this.startMinutes, required this.endMinutes});

  final int startMinutes;
  final int endMinutes;

  int get durationMinutes => endMinutes - startMinutes;

  /// Quick-add prefill time: the gap start rounded up to the next
  /// half hour, or null when that would leave no room for a task.
  int? get quickAddMinutes {
    final rounded = ((startMinutes + 29) ~/ 30) * 30;
    return rounded + 15 <= endMinutes ? rounded : null;
  }
}

/// Everything the timeline renders for one day.
class DayTimelineData {
  const DayTimelineData({
    required this.blocks,
    required this.untimedTasks,
    required this.rangeStartMinutes,
    required this.rangeEndMinutes,
    required this.gaps,
  });

  final List<DayTimelineBlock> blocks;

  /// Open tasks with no time today (no due date, or overdue).
  final List<TaskItem> untimedTasks;

  /// Visible window, whole hours, always covering "now".
  final int rangeStartMinutes;
  final int rangeEndMinutes;

  /// Free stretches of at least [timelineMinGapMinutes].
  final List<TimelineGap> gaps;

  bool get isEmptyDay => blocks.isEmpty && untimedTasks.isEmpty;
}

/// Shortest free stretch that gets a calm-space quick-add chip.
const timelineMinGapMinutes = 60;

/// Default task block length when no estimate is stored — the same
/// default the coach capacity math already uses.
const timelineDefaultTaskMinutes = 30;

/// Marker length for a habit reminder (a point in time, drawn tall
/// enough to stay a >= 48dp touch target).
const timelineReminderMarkerMinutes = 15;

int _minutesOfDay(DateTime time) => time.hour * 60 + time.minute;

String _timeLabel(int minutes) => formatTimeOfDay(minutes ~/ 60, minutes % 60);

/// Builds today's timeline from real tasks, focus sessions and
/// habit reminders. [wakeMinutes]/[sleepMinutes] are the profile's
/// personalization times and only seed the visible window; blocks
/// and "now" always expand it. A sleep time at/before wake means
/// "after midnight", so the window then runs to 24:00.
DayTimelineData buildDayTimeline({
  required List<TaskItem> tasks,
  required List<FocusSession> focusSessions,
  required List<HabitProgress> habits,
  required DateTime now,
  int wakeMinutes = 7 * 60,
  int sleepMinutes = 23 * 60,
}) {
  final today = dayEpoch(now);
  final blocks = <DayTimelineBlock>[];
  final untimed = <TaskItem>[];

  for (final task in tasks) {
    final due = task.dueAt;
    if (due != null && dayEpoch(due) == today) {
      final start = _minutesOfDay(due);
      final estimate = task.estimatedMinutes;
      final length = (estimate ?? timelineDefaultTaskMinutes).clamp(5, 720);
      final end = math.min(1440, start + length);
      blocks.add(
        DayTimelineBlock(
          id: 'task:${task.id}',
          kind: TimelineBlockKind.task,
          title: task.title,
          subtitle:
              '${_timeLabel(start)} تا ${_timeLabel(end)}'
              '${estimate == null ? ' • برآورد پیش‌فرض' : ''}'
              '${task.completed ? ' • انجام‌شده' : ''}',
          startMinutes: start,
          endMinutes: math.max(end, start + 5),
          completed: task.completed,
          task: task,
        ),
      );
    } else if (!task.completed && (due == null || dayEpoch(due) < today)) {
      // No time today: undated work and yesterday's leftovers.
      untimed.add(task);
    }
  }
  untimed.sort((a, b) {
    final byPriority = b.priority.compareTo(a.priority);
    return byPriority != 0 ? byPriority : a.createdAt.compareTo(b.createdAt);
  });

  for (final session in focusSessions) {
    if (session.type != 'focus' && session.type != 'flow') continue;
    if (session.status == 'skipped') continue;
    if (dayEpoch(session.startedAt) != today) continue;
    final start = _minutesOfDay(session.startedAt);
    final endTime =
        session.endedAt ??
        session.endsAt ??
        (session.isRunning
            ? now
            : session.startedAt.add(
                Duration(
                  minutes: session.realMinutes ?? session.plannedMinutes,
                ),
              ));
    var end = dayEpoch(endTime) == today ? _minutesOfDay(endTime) : 1440;
    if (end <= start) end = math.min(1440, start + 5);
    final title =
        session.taskTitleSnapshot ??
        (session.type == 'flow' ? 'تمرکز آزاد' : 'تمرکز');
    blocks.add(
      DayTimelineBlock(
        id: 'focus:${session.id}',
        kind: TimelineBlockKind.focus,
        title: title,
        subtitle:
            '${_timeLabel(start)} تا ${_timeLabel(end)} • '
            '${session.isRunning ? 'در حال تمرکز' : 'جلسهٔ تمرکز'}',
        startMinutes: start,
        endMinutes: end,
        completed: session.countsAsFocus,
      ),
    );
  }

  for (final progress in habits) {
    final reminder = progress.habit.reminderMinutes;
    if (reminder == null || reminder < 0 || reminder >= 1440) continue;
    blocks.add(
      DayTimelineBlock(
        id: 'habit:${progress.habit.id}',
        kind: TimelineBlockKind.habitReminder,
        title: progress.habit.title,
        subtitle:
            'یادآور عادت • ${_timeLabel(reminder)}'
            '${progress.todayDone ? ' • امروز آب خورده' : ' • هنوز آب نخورده'}',
        startMinutes: reminder,
        endMinutes: math.min(1440, reminder + timelineReminderMarkerMinutes),
        completed: progress.todayDone,
      ),
    );
  }

  blocks.sort((a, b) {
    final byStart = a.startMinutes.compareTo(b.startMinutes);
    return byStart != 0 ? byStart : a.endMinutes.compareTo(b.endMinutes);
  });

  // Visible window: wake..sleep, expanded to cover every block
  // and the current time, snapped to whole hours.
  final nowMinutes = _minutesOfDay(now);
  var start = math.min(wakeMinutes, nowMinutes);
  var end = math.max(
    sleepMinutes <= wakeMinutes ? 1440 : sleepMinutes,
    nowMinutes + 1,
  );
  for (final block in blocks) {
    start = math.min(start, block.startMinutes);
    end = math.max(end, block.endMinutes);
  }
  start = (start ~/ 60) * 60;
  end = ((end + 59) ~/ 60) * 60;
  if (end - start < 240) {
    end = math.min(1440, start + 240);
    start = math.max(0, end - 240);
  }
  start = start.clamp(0, 1439);
  end = end.clamp(start + 60, 1440);

  // Free stretches between merged busy intervals.
  final gaps = <TimelineGap>[];
  var cursor = start;
  for (final block in blocks) {
    if (block.startMinutes - cursor >= timelineMinGapMinutes) {
      gaps.add(
        TimelineGap(startMinutes: cursor, endMinutes: block.startMinutes),
      );
    }
    cursor = math.max(cursor, block.endMinutes);
  }
  if (end - cursor >= timelineMinGapMinutes) {
    gaps.add(TimelineGap(startMinutes: cursor, endMinutes: end));
  }

  return DayTimelineData(
    blocks: blocks,
    untimedTasks: untimed,
    rangeStartMinutes: start,
    rangeEndMinutes: end,
    gaps: gaps,
  );
}

/// A block placed into a lane so overlapping blocks sit side by
/// side instead of covering each other.
class TimelineBlockPlacement {
  const TimelineBlockPlacement({
    required this.block,
    required this.lane,
    required this.lanes,
  });

  final DayTimelineBlock block;
  final int lane;
  final int lanes;
}

/// Greedy lane assignment per overlap cluster. Pure and testable.
List<TimelineBlockPlacement> layoutTimelineBlocks(
  List<DayTimelineBlock> blocks,
) {
  final sorted = [...blocks]
    ..sort((a, b) {
      final byStart = a.startMinutes.compareTo(b.startMinutes);
      return byStart != 0 ? byStart : b.endMinutes.compareTo(a.endMinutes);
    });
  final placements = <TimelineBlockPlacement>[];
  var cluster = <({DayTimelineBlock block, int lane})>[];
  var laneEnds = <int>[];
  var clusterEnd = -1;

  void flush() {
    final lanes = math.max(1, laneEnds.length);
    for (final entry in cluster) {
      placements.add(
        TimelineBlockPlacement(
          block: entry.block,
          lane: entry.lane,
          lanes: lanes,
        ),
      );
    }
    cluster = [];
    laneEnds = [];
    clusterEnd = -1;
  }

  for (final block in sorted) {
    if (cluster.isNotEmpty && block.startMinutes >= clusterEnd) flush();
    var lane = laneEnds.indexWhere((end) => end <= block.startMinutes);
    if (lane < 0) {
      lane = laneEnds.length;
      laneEnds.add(block.endMinutes);
    } else {
      laneEnds[lane] = block.endMinutes;
    }
    cluster.add((block: block, lane: lane));
    clusterEnd = math.max(clusterEnd, block.endMinutes);
  }
  flush();
  return placements;
}

/// The timeline itself: «بدون ساعت» tasks above, then the vertical
/// hour axis (RTL: axis at the start edge, Persian numerals), timed
/// blocks at their real positions, calm quick-add chips in free
/// gaps, and the now-line. Height grows with the text scale so
/// 200% text keeps every block readable instead of clipped.
/// Next three whole hours inside the visible window (quick-add
/// chips for the compact empty state); wraps to the window start
/// late at night so chips always exist.
List<int> _quickAddHours(DayTimelineData data, DateTime now) {
  final nowMinutes = _minutesOfDay(now);
  var start = ((nowMinutes ~/ 60) + 1) * 60;
  if (start < data.rangeStartMinutes) start = data.rangeStartMinutes;
  if (start > data.rangeEndMinutes - 60) start = data.rangeStartMinutes;
  return [
    for (var i = 0; i < 3; i++)
      if (start + i * 60 <= data.rangeEndMinutes) start + i * 60,
  ];
}

String _hourLabel(int minutes) =>
    '${toPersianDigits((minutes ~/ 60).toString().padLeft(2, '0'))}:'
    '${toPersianDigits((minutes % 60).toString().padLeft(2, '0'))}';

class DayTimelineView extends StatelessWidget {
  const DayTimelineView({
    super.key,
    required this.data,
    required this.now,
    required this.onBlockTap,
    required this.onUntimedTap,
    required this.onQuickAdd,
    this.onShowAllUntimed,
    this.untimedLimit = 5,
  });

  final DayTimelineData data;
  final DateTime now;
  final ValueChanged<DayTimelineBlock> onBlockTap;
  final ValueChanged<TaskItem> onUntimedTap;

  /// Quick-add in a free gap, prefilled with that gap's time
  /// (minutes after midnight).
  final ValueChanged<int> onQuickAdd;
  final VoidCallback? onShowAllUntimed;
  final int untimedLimit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.untimedTasks.isNotEmpty) ...[
          Text('بدون ساعت', style: tokens.subtitleStyle()),
          const SizedBox(height: GardenSpace.s4),
          Text(
            'این کارها ساعت مشخصی برای امروز ندارن؛ روی هر کدوم بزن '
            'تا براش ساعت بذاری.',
            style: tokens.bodySmallStyle(color: tokens.mutedText),
          ),
          const SizedBox(height: GardenSpace.sectionHeaderGap),
          for (final task in data.untimedTasks.take(untimedLimit)) ...[
            _UntimedTaskRow(task: task, onTap: () => onUntimedTap(task)),
            const SizedBox(height: GardenSpace.cardGap),
          ],
          if (data.untimedTasks.length > untimedLimit &&
              onShowAllUntimed != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: onShowAllUntimed,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(
                  'و ${toPersianDigits((data.untimedTasks.length - untimedLimit).toString())} '
                  'کار بدون ساعت دیگه',
                ),
              ),
            ),
          const SizedBox(height: GardenSpace.s16),
        ],
        if (data.blocks.isEmpty) ...[
          // v5 compact empty state: no ruled-notebook canvas of
          // empty hours. One calm line + quick-add hour chips
          // (same onQuickAdd contract, prefilled hour).
          Text(
            data.untimedTasks.isEmpty
                ? 'امروزت خلوته؛ باغ آرومه. یه ساعت انتخاب کن و '
                      'یه کار تازه بکار.'
                : 'برای امروز بلوک ساعت‌داری نداری؛ فضای خالی روز '
                      'مال خودته.',
            style: tokens.bodySmallStyle(color: tokens.mutedText),
          ),
          const SizedBox(height: GardenSpace.s12),
          Wrap(
            spacing: GardenSpace.s12,
            runSpacing: GardenSpace.s4,
            children: [
              for (final minutes in _quickAddHours(data, now))
                GardenChip(
                  label: _hourLabel(minutes),
                  icon: GardenIcons.addRounded,
                  selected: false,
                  onSelected: (_) => onQuickAdd(minutes),
                ),
            ],
          ),
        ] else
          _TimelineCanvas(
            data: data,
            now: now,
            onBlockTap: onBlockTap,
            onQuickAdd: onQuickAdd,
          ),
      ],
    );
  }
}

class _UntimedTaskRow extends StatelessWidget {
  const _UntimedTaskRow({required this.task, required this.onTap});

  final TaskItem task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final overdue =
        task.dueAt != null && dayEpoch(task.dueAt!) < dayEpoch(DateTime.now());
    return Semantics(
      container: true,
      button: true,
      label:
          'کار بدون ساعت: ${task.title}'
          '${overdue ? '، از روزهای قبل مونده' : ''}. '
          'برای گذاشتن ساعت بزن.',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Container(
          decoration: BoxDecoration(
            color: context.gardenV6.tileGround,
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
              splashColor: tokens.primary.withValues(alpha: 0.08),
              focusColor: tokens.focusRing.withValues(alpha: 0.12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s16,
                    vertical: GardenSpace.s12,
                  ),
                  child: Row(
                    children: [
                      GardenIcon(
                        GardenIcons.scheduleOutlined,
                        color: tokens.mutedText,
                        size: GardenIcon.small,
                      ),
                      const SizedBox(width: GardenSpace.s12),
                      Expanded(
                        child: Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.bodyStyle(weight: FontWeight.w600),
                        ),
                      ),
                      if (overdue) ...[
                        const SizedBox(width: GardenSpace.s12),
                        Flexible(
                          child: GardenPillTag(
                            label: 'از قبل مونده',
                            color: tokens.berryText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineCanvas extends StatelessWidget {
  const _TimelineCanvas({
    required this.data,
    required this.now,
    required this.onBlockTap,
    required this.onQuickAdd,
  });

  final DayTimelineData data;
  final DateTime now;
  final ValueChanged<DayTimelineBlock> onBlockTap;
  final ValueChanged<int> onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    // 200% text: taller hours + wider axis, never clipped blocks.
    // Both stay on the spacing grid at normal text (56 = 7x8).
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final factor = scale.clamp(1.0, 1.8);
    final hourHeight = 56.0 * factor;
    final axisWidth = 56.0 * factor;
    final rangeMinutes = data.rangeEndMinutes - data.rangeStartMinutes;
    final height = rangeMinutes / 60 * hourHeight;
    double y(int minutes) =>
        (minutes - data.rangeStartMinutes) / 60 * hourHeight;

    final nowMinutes = _minutesOfDay(now);
    final showNow =
        nowMinutes >= data.rangeStartMinutes &&
        nowMinutes <= data.rangeEndMinutes;
    final placements = layoutTimelineBlocks(data.blocks);

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final blocksWidth = math.max(0.0, constraints.maxWidth - axisWidth);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Hour labels only (Persian numerals, axis at the
              // RTL start edge) — no grid hairlines (owner rule);
              // the label rhythm alone carries the hour rows.
              for (
                var hour = data.rangeStartMinutes;
                hour <= data.rangeEndMinutes;
                hour += 60
              ) ...[
                // Label box is centred on its hour mark, so the
                // text baseline rhythm matches the rows exactly.
                PositionedDirectional(
                  start: 0,
                  top: y(hour) - 12 * factor,
                  width: axisWidth - GardenSpace.s8,
                  height: 24 * factor,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      _timeLabel(hour % 1440),
                      maxLines: 1,
                      style: tokens
                          .labelStyle(color: tokens.mutedText)
                          .copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: GardenType.tabular,
                          ),
                    ),
                  ),
                ),
              ],
              // Calm garden space: quick-add in free gaps. Its
              // start edge aligns with the block column edge.
              for (final gap in data.gaps)
                if (gap.quickAddMinutes != null &&
                    y(gap.endMinutes) - y(gap.startMinutes) >= 64)
                  PositionedDirectional(
                    start: axisWidth,
                    top:
                        y(gap.startMinutes) +
                        (y(gap.endMinutes) - y(gap.startMinutes) - 48) / 2,
                    width: blocksWidth,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _GapQuickAdd(
                        gap: gap,
                        onTap: () => onQuickAdd(gap.quickAddMinutes!),
                      ),
                    ),
                  ),
              // Timed blocks at their real positions. Lanes share
              // one 8dp gutter: every lane is the same width, the
              // first lane starts flush with the axis and the last
              // lane ends flush with the canvas edge.
              for (final placement in placements)
                PositionedDirectional(
                  start:
                      axisWidth +
                      placement.lane *
                          ((blocksWidth -
                                      (placement.lanes - 1) * GardenSpace.s8) /
                                  placement.lanes +
                              GardenSpace.s8),
                  width:
                      (blocksWidth - (placement.lanes - 1) * GardenSpace.s8) /
                      placement.lanes,
                  top: y(placement.block.startMinutes),
                  height: math.max(
                    52.0 * factor,
                    y(placement.block.endMinutes) -
                        y(placement.block.startMinutes),
                  ),
                  child: _TimelineBlockCard(
                    block: placement.block,
                    onTap: () => onBlockTap(placement.block),
                  ),
                ),
              // Now-line: the 24dp row is centred on the exact
              // minute (top = y - 12), and the 12dp dot is centred
              // on the axis edge (start = axis - 6).
              if (showNow)
                PositionedDirectional(
                  key: const ValueKey('timeline-now-line'),
                  start: axisWidth - GardenSpace.s12 / 2,
                  end: 0,
                  top: y(nowMinutes) - 12 * factor,
                  height: 24 * factor,
                  child: Semantics(
                    container: true,
                    label: 'الان ساعت ${_timeLabel(nowMinutes)}ه',
                    child: ExcludeSemantics(
                      child: Row(
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: tokens.berryText,
                              shape: BoxShape.circle,
                            ),
                            child: const SizedBox(
                              width: GardenSpace.s12,
                              height: GardenSpace.s12,
                            ),
                          ),
                          Expanded(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: tokens.berryText,
                                borderRadius: BorderRadius.circular(
                                  tokens.radiusCapsule,
                                ),
                              ),
                              child: const SizedBox(height: 2),
                            ),
                          ),
                          const SizedBox(width: GardenSpace.s8),
                          // Card-colour pill behind the label:
                          // bare text over a task block was
                          // unreadable (v8 screenshot).
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.gardenV6.card,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'الان ${_timeLabel(nowMinutes)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens
                                    .labelStyle(color: tokens.berryText)
                                    .copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: GardenType.tabular,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _GapQuickAdd extends StatelessWidget {
  const _GapQuickAdd({required this.gap, required this.onTap});

  final TimelineGap gap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final at = gap.quickAddMinutes!;
    return Semantics(
      container: true,
      button: true,
      label:
          'فضای خالی از ${_timeLabel(gap.startMinutes)} تا '
          '${_timeLabel(gap.endMinutes)}. '
          'برای ساختن کار ساعت ${_timeLabel(at)} بزن.',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Container(
          decoration: BoxDecoration(
            color: context.gardenV6.tileGround,
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: ValueKey('timeline-gap-${gap.startMinutes}'),
              onTap: onTap,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
              splashColor: tokens.primary.withValues(alpha: 0.08),
              focusColor: tokens.focusRing.withValues(alpha: 0.12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s16,
                    vertical: GardenSpace.s8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GardenIcon(
                        GardenIcons.addRounded,
                        size: GardenIcon.small,
                        color: tokens.primary,
                      ),
                      const SizedBox(width: GardenSpace.s8),
                      Flexible(
                        child: Text(
                          'فضای آروم باغ • کار تازه ساعت '
                          '${_timeLabel(at)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens
                              .labelStyle(color: tokens.mutedText)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineBlockCard extends StatelessWidget {
  const _TimelineBlockCard({required this.block, required this.onTap});

  final DayTimelineBlock block;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final (background, border, icon, kindLabel) = switch (block.kind) {
      TimelineBlockKind.task => (
        tokens.primaryContainer,
        tokens.primary,
        GardenIcons.ecoOutlined,
        'کار',
      ),
      TimelineBlockKind.focus => (
        tokens.tertiary.withValues(alpha: 0.16),
        tokens.tertiary,
        GardenIcons.wavesOutlined,
        'تمرکز',
      ),
      TimelineBlockKind.habitReminder => (
        tokens.amber.withValues(alpha: 0.18),
        tokens.warningText,
        GardenIcons.waterDropOutlined,
        'یادآور عادت',
      ),
    };
    final foreground = block.kind == TimelineBlockKind.task
        ? tokens.onPrimaryContainer
        : tokens.onSurface;
    return Semantics(
      container: true,
      button: true,
      label:
          '$kindLabel: ${block.title}، ${block.subtitle}. برای باز کردن بزن.',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: ValueKey('timeline-block-${block.id}'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            splashColor: tokens.primary.withValues(alpha: 0.10),
            focusColor: tokens.primary.withValues(alpha: 0.14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                // v6: borderless soft block inside the
                // radius-32 timeline card.
                borderRadius: BorderRadius.circular(20),
              ),
              child: LayoutBuilder(
                builder: (context, cardConstraints) {
                  // Short slots (30–60 min) shrink padding and drop
                  // the subtitle line so text never overflows its
                  // real slot; full text stays in the semantic label.
                  final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                  final factor = scale.clamp(1.0, 1.8);
                  final showSubtitle = cardConstraints.maxHeight >= 64 * factor;
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: GardenSpace.s12,
                      vertical: showSubtitle ? GardenSpace.s8 : GardenSpace.s4,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GardenIcon(
                          block.completed
                              ? GardenIcons.checkCircleOutline
                              : icon,
                          size: GardenIcon.small,
                          color: border,
                        ),
                        const SizedBox(width: GardenSpace.s8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                block.title,
                                maxLines: showSubtitle ? 2 : 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens
                                    .bodyStyle(
                                      color: foreground,
                                      weight: FontWeight.w700,
                                    )
                                    .copyWith(
                                      height: showSubtitle ? 1.5 : 1.2,
                                      decoration: block.completed
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                              ),
                              if (showSubtitle)
                                Text(
                                  block.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: tokens
                                      .bodySmallStyle(color: foreground)
                                      .copyWith(
                                        height: 1.5,
                                        fontFeatures: GardenType.tabular,
                                      ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
