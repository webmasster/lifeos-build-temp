import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../../data/database/app_database.dart';
import '../focus/focus_controller.dart';
import '../habits/habits_controller.dart';
import '../profile/profile_repository.dart';
import '../tasks/day_timeline.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/task_models.dart';
import '../tasks/tasks_controller.dart';
import 'garden_v2_kit.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// «روز تو» — the برنامه tab day view (Structured pattern): today's
/// real timed blocks (tasks, focus sessions, habit reminders) on a
/// vertical Jalali timeline with a now-line, «بدون ساعت» tasks
/// above it, and quick-add in the calm free gaps.
///
/// Personalization is respected per module: a deselected tasks or
/// focus module contributes no blocks (habits are the garden
/// itself and never hideable). The visible window
/// is seeded by the profile wake/sleep times. The now-line is
/// placed at build time and moves on every rebuild (data changes,
/// tab returns) — deliberately no ticker, so the hub stays
/// animation-free and performance-mode safe.
class DayTimelineSection extends ConsumerStatefulWidget {
  const DayTimelineSection({super.key});

  @override
  ConsumerState<DayTimelineSection> createState() => _DayTimelineSectionState();
}

class _DayTimelineSectionState extends ConsumerState<DayTimelineSection> {
  AppStrings get s => ref.read(appStringsProvider);

  late final Future<LocalProfile> _profile;

  @override
  void initState() {
    super.initState();
    _profile = ProfileRepository(
      ref.read(appDatabaseProvider),
    ).load().catchError((_) => LocalProfile.empty());
  }

  Future<void> _openEditor({TaskItem? task, int? atMinutes}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // The editor is chrome glass itself (GardenProgramSheet).
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => TaskEditorSheet(
        task: task,
        presetDay: task == null ? DateTime.now() : null,
        presetTime: atMinutes == null
            ? null
            : TimeOfDay(hour: atMinutes ~/ 60, minute: atMinutes % 60),
      ),
    );
  }

  void _onBlockTap(DayTimelineBlock block) {
    switch (block.kind) {
      case TimelineBlockKind.task:
        final task = block.task;
        if (task != null) _openEditor(task: task);
      case TimelineBlockKind.focus:
        goToPage(ref, NavPage.focus);
      case TimelineBlockKind.habitReminder:
        goToPage(ref, NavPage.habits);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    final personalization = ref.watch(personalizationProvider);
    final tasksAsync = ref.watch(tasksControllerProvider);
    final focus = ref.watch(focusControllerProvider);
    final habitsAsync = ref.watch(habitsControllerProvider);

    final now = DateTime.now();
    final showTasks = personalization.isEnabled(GardenModule.tasks);
    final showFocus = personalization.isEnabled(GardenModule.focus);
    // Habits are the garden itself — never a hideable module
    // (see personalization), so reminders always show.

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GardenV2SectionHeader(
          title: s.smYourDay,
          // The برنامه hub's big black «+» (v6): add a task at a
          // chosen time. 56dp black disc, white glyph; disabled
          // state stays honest when tasks are deselected.
          trailing: Container(
            decoration: BoxDecoration(
              color: showTasks
                  ? context.gardenV6.cta
                  : context.gardenV6.tileGround,
              shape: BoxShape.circle,
              boxShadow: showTasks ? context.gardenV6.softShadow : null,
            ),
            child: IconButton(
              icon: const GardenIcon(
                GardenIcons.addRounded,
                size: GardenIcon.medium,
              ),
              tooltip: s.addTask,
              style: IconButton.styleFrom(
                foregroundColor: context.gardenV6.onCta,
                disabledForegroundColor: context.gardenV6.faintText,
                minimumSize: const Size(56, 56),
              ),
              onPressed: showTasks ? () => _openEditor() : null,
            ),
          ),
        ),
        const SizedBox(height: GardenSpace.sectionHeaderGap),
        BigCard(
          child: FutureBuilder<LocalProfile>(
            future: _profile,
            builder: (context, profileSnapshot) {
              final profile = profileSnapshot.data ?? LocalProfile.empty();
              if (showTasks && tasksAsync.isLoading && !tasksAsync.hasValue) {
                return const GardenV2Skeleton(rows: 4);
              }
              if (showTasks && tasksAsync.hasError && !tasksAsync.hasValue) {
                return GardenV2Error(
                  onRetry: () =>
                      ref.read(tasksControllerProvider.notifier).refresh(),
                );
              }
              final partialError =
                  (showFocus && focus.error != null) || habitsAsync.hasError;
              final data = buildDayTimeline(
                tasks: showTasks
                    ? (tasksAsync.valueOrNull?.tasks ?? const [])
                    : const [],
                focusSessions: showFocus ? focus.sessions : const [],
                habits: habitsAsync.valueOrNull ?? const [],
                now: now,
                strings: ref.watch(appStringsProvider),
                wakeMinutes:
                    profile.wakeTime.hour * 60 + profile.wakeTime.minute,
                sleepMinutes:
                    profile.sleepTime.hour * 60 + profile.sleepTime.minute,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (partialError) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GardenIcon(
                          GardenIcons.infoOutlineRounded,
                          size: GardenIcon.small,
                          color: tokens.berryText,
                        ),
                        const SizedBox(width: GardenSpace.s8),
                        Expanded(
                          child: Text(
                            s.smPartOfTodaySDataCouldNot,
                            style: tokens
                                .bodySmallStyle(color: tokens.berryText)
                                .copyWith(height: 1.7),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: GardenSpace.s12),
                  ],
                  DayTimelineView(
                    data: data,
                    now: now,
                    onBlockTap: _onBlockTap,
                    onUntimedTap: (task) => _openEditor(task: task),
                    onQuickAdd: (minutes) => _openEditor(atMinutes: minutes),
                    onShowAllUntimed: () => goToPage(ref, NavPage.tasks),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
