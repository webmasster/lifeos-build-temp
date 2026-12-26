import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/coach/coach_commands.dart';
import '../../core/coach/coach_models.dart';
import '../../core/design_system/garden_components.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/logic/dates.dart';
import '../../core/logic/task_logic.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../character/assistant_avatar.dart';
import '../character/character_model.dart';
import '../character/character_stage.dart';
import '../focus/focus_controller.dart';
import '../../core/billing/entitlement.dart';
import '../goals/goal_detail_page.dart';
import '../goals/goal_editor_sheet.dart';
import '../goals/goals_controller.dart';
import '../premium/premium_gate.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/tasks_controller.dart';
import 'coach_controller.dart';
import 'garden_presentation.dart';
import 'v6_lane_widgets.dart';
import 'mood_insights.dart';
import 'specialists_section.dart';

/// Coach tab — Living Garden «من» (Step 4b): dark landscape header,
/// sessions (morning/midday/evening), goals, specialists and the
/// weekly report (trend, mood distribution, one highlighted insight,
/// saveable/shareable as an image). Everything shown comes from the
/// real local database; the coach is rule-based («قانون‌محور») and
/// never invents data. Suggestions always show their evidence line.
class CoachPage extends ConsumerStatefulWidget {
  const CoachPage({super.key, this.now});

  /// Injectable clock (golden determinism, like TodayPage/GardenPage):
  /// the greeting and session type derive from it when provided.
  final DateTime? now;

  @override
  ConsumerState<CoachPage> createState() => _CoachPageState();
}

class _CoachPageState extends ConsumerState<CoachPage> {
  late String _sessionType;
  bool _sessionRecorded = false;

  @override
  void initState() {
    super.initState();
    final h = (widget.now ?? DateTime.now()).hour;
    _sessionType = h < 12 ? 'morning' : (h < 17 ? 'midday' : 'evening');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordSession();
    });
  }

  void _recordSession() {
    if (_sessionRecorded) return;
    _sessionRecorded = true;
    ref.read(coachControllerProvider.notifier).recordSession(_sessionType);
  }

  void _selectSession(String type) {
    setState(() {
      _sessionType = type;
      _sessionRecorded = false;
    });
    _recordSession();
  }

  void _openTaskEditor() {
    // The editor is chrome glass itself (GardenProgramSheet):
    // present it bare, no wrapping chrome sheet / double handle.
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => const TaskEditorSheet(),
    );
  }

  Future<void> _acceptSuggestion(
    BuildContext context,
    WidgetRef ref,
    CoachSuggestion suggestion,
  ) async {
    await ref
        .read(coachControllerProvider.notifier)
        .acceptSuggestion(suggestion);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(Fa.coachAcceptedMessage)));
    switch (suggestion.action) {
      case CoachAction.openOverdueTasks:
        ref.read(taskFilterProvider.notifier).state = TaskFilter.overdue;
        goToPage(ref, NavPage.tasks);
      case CoachAction.openTasks:
        goToPage(ref, NavPage.tasks);
      case CoachAction.openHabits:
        goToPage(ref, NavPage.habits);
      case CoachAction.openGoals:
        ref.read(selectedCoachSectionProvider.notifier).state = 1;
      case CoachAction.openLearning:
        goToPage(ref, NavPage.learning);
      case CoachAction.openQuit:
        goToPage(ref, NavPage.quit);
      case CoachAction.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final section = ref.watch(selectedCoachSectionProvider);
    final coachAsync = ref.watch(coachControllerProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;

    return GardenPageBackground(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          tokens.pageMargin,
          tokens.spacingLg,
          tokens.pageMargin,
          // + floating-dock clearance (see app_shell).
          tokens.spacingXxl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          GardenEntrance(child: _HeadCoachHeader(now: widget.now)),
          SizedBox(height: tokens.spacingLg),
          const GardenEntrance(index: 1, child: AssistantPresenceCard()),
          SizedBox(height: tokens.spacingLg),
          // Capsule pills: sliding primary pill, labels ellipsize
          // instead of wrapping at 390dp / 200% text.
          GardenEntrance(
            index: 1,
            child: SegmentedPillToggle<int>(
              values: const [0, 1, 2, 3],
              labels: const [
                Fa.coachSectionSession,
                Fa.coachSectionGoals,
                Fa.coachSectionReport,
                Fa.coachSectionSpecialists,
              ],
              selected: section,
              onChanged: (value) =>
                  ref.read(selectedCoachSectionProvider.notifier).state = value,
            ),
          ),
          SizedBox(height: tokens.spacingLg),
          coachAsync.when(
            loading: () => const GardenSkeleton(),
            error: (e, _) => GardenEmptyState(
              title: 'خواندن اطلاعات نشد',
              message: Fa.loadError,
              actionLabel: 'تلاش دوباره',
              onAction: () =>
                  ref.read(coachControllerProvider.notifier).refresh(),
            ),
            data: (state) {
              if (section == 1) return _GoalsSection(textTheme: textTheme);
              // Phase 2: full weekly report + advanced coach
              // (specialists) are premium; the daily rule-based
              // suggestion/session sections stay free.
              if (section == 2) {
                return PremiumGate(
                  feature: PremiumFeature.weeklyReport,
                  trigger: PaywallTrigger.weeklyReport,
                  icon: GardenIcons.insightsOutlined,
                  child: _ReportSection(
                    state: state,
                    onAddTask: _openTaskEditor,
                  ),
                );
              }
              if (section == 3) {
                return const PremiumGate(
                  feature: PremiumFeature.advancedCoach,
                  trigger: PaywallTrigger.advancedCoach,
                  icon: GardenIcons.psychologyOutlined,
                  child: SpecialistsSection(),
                );
              }
              return _SessionSection(
                state: state,
                sessionType: _sessionType,
                onSelectSession: _selectSession,
                onAccept: (s) => _acceptSuggestion(context, ref, s),
                onAddTask: _openTaskEditor,
                onDismiss: (s) async {
                  final messenger = ScaffoldMessenger.of(context);
                  final controller = ref.read(coachControllerProvider.notifier);
                  final previous = await controller.dismissSuggestion(s);
                  showGardenUndoSnackBarOnMessenger(
                    messenger,
                    message: Fa.suggestionDismissedMessage,
                    onUndo: () => controller.undoDismissSuggestion(
                      s,
                      previousAction: previous,
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SessionSection extends StatelessWidget {
  const _SessionSection({
    required this.state,
    required this.sessionType,
    required this.onSelectSession,
    required this.onAccept,
    required this.onAddTask,
    required this.onDismiss,
  });

  final CoachState state;
  final String sessionType;
  final ValueChanged<String> onSelectSession;
  final ValueChanged<CoachSuggestion> onAccept;
  final VoidCallback onAddTask;
  final ValueChanged<CoachSuggestion> onDismiss;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    final draft = switch (sessionType) {
      'morning' => state.morning,
      'midday' => state.midday,
      _ => state.evening,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SegmentedPillToggle<String>(
          values: const ['morning', 'midday', 'evening'],
          labels: const [
            Fa.sessionMorning,
            Fa.sessionMidday,
            Fa.sessionEvening,
          ],
          selected: sessionType,
          onChanged: onSelectSession,
        ),
        SizedBox(height: tokens.cardGap),
        GardenGlassSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                draft.title,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.6,
                ),
              ),
              SizedBox(height: tokens.spacingSm),
              for (final line in draft.lines)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: tokens.spacingXs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          line.label,
                          style: textTheme.bodyMedium?.copyWith(
                            color: tokens.mutedText,
                            height: 1.7,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          line.value,
                          style: textTheme.bodyMedium?.copyWith(height: 1.7),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: GardenSpace.s24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GardenIcon(
                    GardenIcons.psychologyOutlined,
                    size: 20,
                    color: tokens.successText,
                  ),
                  SizedBox(width: tokens.spacingSm),
                  Expanded(
                    child: Text(
                      '${Fa.coachSessionNoteLabel}: ${draft.note}',
                      style: textTheme.bodyMedium?.copyWith(height: 1.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.sectionGap),
        const GardenSectionHeader(
          title: Fa.coachSuggestions,
          icon: GardenIcons.lightbulbOutlined,
        ),
        SizedBox(height: tokens.sectionHeaderGap),
        if (state.suggestions.isEmpty)
          GardenEmptyState(
            title: 'هنوز پیشنهادی نیست',
            message: Fa.coachNoSuggestions,
            actionLabel: Fa.addTask,
            onAction: onAddTask,
            illustration: Consumer(
              builder: (context, ref, _) => CharacterStage(
                config: ref.watch(characterProvider),
                state: CharacterAnimState.thinking,
                size: 140,
                ambientCycles: 6,
                onTap: () => showAssistantSheet(context),
              ),
            ),
          )
        else
          for (final suggestion in state.suggestions) ...[
            _SuggestionCard(
              suggestion: suggestion,
              onAccept: () => onAccept(suggestion),
              onDismiss: () => onDismiss(suggestion),
            ),
            SizedBox(height: tokens.cardGap),
          ],
        Text(
          Fa.coachGeneralAdviceNote,
          style: textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.8,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: tokens.spacingSm),
        Text(
          Fa.coachNoDataNote,
          style: textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.8,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: tokens.cardGap),
        // Mood history is free; the comparison depth inside is
        // premium (advancedCoach) — see mood_insights.dart.
        const MoodInsightsSection(),
      ],
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.suggestion,
    required this.onAccept,
    required this.onDismiss,
  });

  final CoachSuggestion suggestion;
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GardenIcon(
                GardenIcons.lightbulbOutlined,
                color: tokens.warningText,
              ),
              SizedBox(width: tokens.spacingSm),
              Expanded(
                child: Text(
                  suggestion.title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spacingSm),
          Text(
            suggestion.body,
            style: textTheme.bodyMedium?.copyWith(height: 1.8),
          ),
          SizedBox(height: tokens.spacingSm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GardenIcon(
                GardenIcons.factCheckOutlined,
                size: GardenIcon.small,
                color: tokens.mutedText,
              ),
              const SizedBox(width: GardenSpace.s8),
              Expanded(
                child: Text(
                  '${Fa.coachEvidenceLabel}${suggestion.evidence}',
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    height: 1.8,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spacingSm),
          Row(
            children: [
              Expanded(
                child: BlackPillButton(
                  label: Fa.coachAccept,
                  radius: GardenV6Tokens.radiusButton,
                  onPressed: onAccept,
                ),
              ),
              const SizedBox(width: GardenSpace.s16),
              Expanded(
                child: V6QuietPillButton(
                  label: Fa.coachDismiss,
                  radius: GardenV6Tokens.radiusButton,
                  onPressed: onDismiss,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalsSection extends ConsumerWidget {
  const _GoalsSection({required this.textTheme});

  final TextTheme textTheme;

  Future<void> _openEditor(BuildContext context) async {
    // The editor is chrome glass itself (GardenProgramSheet):
    // present it bare, no wrapping chrome sheet / double handle.
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => const GoalEditorSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final goalsAsync = ref.watch(goalsControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlackPillButton(
          label: Fa.addGoal,
          icon: GardenIcons.addRounded,
          onPressed: () => _openEditor(context),
        ),
        SizedBox(height: tokens.cardGap),
        goalsAsync.when(
          loading: () => const GardenSkeleton(rows: 2, hero: false),
          error: (e, _) => GardenEmptyState(
            title: 'خواندن اطلاعات نشد',
            message: Fa.loadError,
            actionLabel: 'تلاش دوباره',
            onAction: () =>
                ref.read(goalsControllerProvider.notifier).refresh(),
          ),
          data: (goals) {
            if (goals.isEmpty) {
              return GardenEmptyState(
                title: 'هنوز کوهی انتخاب نکردی',
                message: Fa.noGoals,
                actionLabel: Fa.addGoal,
                onAction: () => _openEditor(context),
              );
            }
            return Column(
              children: [
                for (final progress in goals) ...[
                  GardenGlassSection(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      minTileHeight: 56,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                        vertical: GardenSpace.s8,
                      ),
                      leading: GardenRowLeading(
                        icon: GardenIcons.flagOutlined,
                        color: tokens.warningText,
                      ),
                      title: Text(progress.goal.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (progress.goal.targetDate != null)
                            Text(
                              '${Fa.goalTargetDate}: '
                              '${formatJalali(progress.goal.targetDate!)}',
                            ),
                          SizedBox(height: tokens.spacingXs),
                          // No linked tasks yet: show no bar at all. A 0/0
                          // goal must not render a full bar (Phase 3 note).
                          if (progress.totalTasks > 0)
                            GardenProgressLine(
                              fraction: progress.fraction,
                              semanticLabel:
                                  'پیشرفت ${progress.goal.title}: '
                                  '${gardenFaNum(progress.completedTasks)} '
                                  'از ${gardenFaNum(progress.totalTasks)} وظیفه',
                            ),
                          SizedBox(height: tokens.spacingXs),
                          Text(
                            '${gardenFaNum(progress.completedTasks)} '
                            'از ${gardenFaNum(progress.totalTasks)} وظیفه',
                          ),
                        ],
                      ),
                      trailing: progress.isComplete
                          ? GardenIcon(
                              GardenIcons.checkCircle,
                              color: tokens.successText,
                            )
                          : const GardenDirectionalIcon(
                              icon: GardenIcons.chevronRight,
                            ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => GoalDetailPage(progress: progress),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: tokens.cardGap),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Weekly report — dark landscape card (DESIGN_SYSTEM.md 8-ه):
/// soft-area activity trend, mood distribution from real check-ins,
/// one highlighted rule-based insight, the honest numbers table, and
/// save/share of the card itself as a PNG image.
class _ReportSection extends StatefulWidget {
  const _ReportSection({required this.state, required this.onAddTask});

  final CoachState state;
  final VoidCallback onAddTask;

  @override
  State<_ReportSection> createState() => _ReportSectionState();
}

class _ReportSectionState extends State<_ReportSection> {
  final GlobalKey _reportBoundaryKey = GlobalKey();
  late final Future<GardenMoodHistory> _moodHistory;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    // Step 3 mood check-ins: garden_mood_YYYY-MM-DD -> GardenMood.name
    // in SharedPreferences (features/today/mood_store.dart).
    _moodHistory = loadGardenMoodHistory(days: 28);
  }

  /// Real activity per day of the current Saturday-first week:
  /// habit check-ins + tasks completed that day, from [CoachData].
  List<int> get _weekActivity {
    final data = widget.state.data;
    final start = gardenWeekStartSaturday(data.now);
    final counts = List<int>.filled(7, 0);
    for (var i = 0; i < 7; i++) {
      final epoch = dayEpoch(start.add(Duration(days: i)));
      var count = 0;
      for (final habit in data.habits) {
        if (habit.checkedDays.contains(epoch)) count++;
      }
      for (final task in data.allTasks) {
        if (task.completedDayEpoch == epoch) count++;
      }
      counts[i] = count;
    }
    return counts;
  }

  /// One highlighted insight, derived only from real numbers: the
  /// top live suggestion when there is one, otherwise the strongest
  /// honest fact of the week. Always labelled قانون‌محور in the UI.
  ({String title, String body}) get _insight {
    final report = widget.state.report;
    if (widget.state.suggestions.isNotEmpty) {
      final top = widget.state.suggestions.first;
      return (title: top.title, body: top.body);
    }
    if (report.tasksCompleted > 0) {
      return (
        title:
            'این هفته ${gardenFaNum(report.tasksCompleted)} '
            'وظیفه رو تموم کردی',
        body:
            'همین قدم‌های کوچیک باغت رو جلو می‌برن؛ '
            'یه وظیفهٔ کوچیک برای فردا انتخاب کن تا ریتمت حفظ بشه.',
      );
    }
    if (report.habitCheckIns > 0) {
      return (
        title:
            '${gardenFaNum(report.habitCheckIns)} ثبت عادت '
            'در این هفته',
        body:
            'گیاه‌هات دارن آب می‌خورن. امروز هم یه ثبت کوچیک '
            'بهشون اضافه کن.',
      );
    }
    if (report.tasksOverdueNow > 0) {
      return (
        title:
            '${gardenFaNum(report.tasksOverdueNow)} وظیفه '
            'عقب افتاده',
        body:
            'بدون سرزنش؛ فقط کوچیک‌ترینش رو بردار و '
            'امروز تمومش کن.',
      );
    }
    return (
      title: 'از یه قدم کوچیک شروع کن',
      body:
          'یه وظیفهٔ پنج‌دقیقه‌ای برای امروز بنویس؛ '
          'گزارش هفتهٔ بعد از همین‌جا ساخته می‌شه.',
    );
  }

  Future<Uint8List?> _captureReportPng() async {
    final boundary =
        _reportBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _shareReportImage() async {
    if (_capturing) return;
    setState(() => _capturing = true);
    try {
      final bytes = await _captureReportPng();
      if (bytes == null) {
        _showMessage('تصویر گزارش ساخته نشد. یه بار دیگه تلاش کن.');
        return;
      }
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              name: 'garden-weekly-report.png',
              mimeType: 'image/png',
            ),
          ],
          subject: 'گزارش هفتگی باغ زنده',
          text: 'گزارش هفتگی من از «سیستم زندگی شخصی»',
        ),
      );
      if (result.status == ShareResultStatus.dismissed) {
        _showMessage('اشتراک‌گذاری لغو شد؛ گزارشت همین‌جا می‌مونه.');
      }
    } catch (_) {
      _showMessage('اشتراک‌گذاری نشد. یه بار دیگه تلاش کن.');
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _saveReportImage() async {
    if (_capturing) return;
    setState(() => _capturing = true);
    try {
      final bytes = await _captureReportPng();
      if (bytes == null) {
        _showMessage('تصویر گزارش ساخته نشد. یه بار دیگه تلاش کن.');
        return;
      }
      final savedPath = await FilePicker.saveFile(
        dialogTitle: 'ذخیرهٔ گزارش هفتگی',
        fileName: 'garden-weekly-report.png',
        bytes: bytes,
      );
      if (savedPath != null) {
        _showMessage('تصویر گزارش هفتگی ذخیره شد.');
      }
    } catch (_) {
      _showMessage('ذخیره نشد. یه بار دیگه تلاش کن.');
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  String _sessionName(String type) {
    return switch (type) {
      'morning' => Fa.sessionMorning,
      'midday' => Fa.sessionMidday,
      _ => Fa.sessionEvening,
    };
  }

  Widget _moodDistribution(BuildContext context) {
    final dark = GardenTokens.dark();
    final textTheme = Theme.of(context).textTheme;
    return FutureBuilder<GardenMoodHistory>(
      future: _moodHistory,
      builder: (context, snapshot) {
        final history = snapshot.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'حال‌وهوای ۲۸ روز گذشته',
              style: textTheme.titleMedium?.copyWith(
                color: dark.cream,
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            SizedBox(height: dark.spacingSm),
            if (history == null)
              Text(
                'در حال خواندن چک‌این‌های حال…',
                style: textTheme.bodyMedium?.copyWith(
                  color: dark.sage200,
                  height: 1.8,
                ),
              )
            else if (!history.hasEnoughData)
              Text(
                history.total == 0
                    ? 'هنوز چک‌این حالی ثبت نکردی. از صفحهٔ «امروز» '
                          'هر روز حالت رو ثبت کن تا اینجا تصویرش رو ببینی؛ '
                          'بدون داده، چیزی حدس نمی‌زنیم.'
                    : 'تا حالا ${gardenFaNum(history.total)} چک‌این حال '
                          'ثبت کردی؛ برای یه توزیع قابل اعتماد دست‌کم '
                          '۳ ثبت لازم داریم. ادامه بده، نزدیکه.',
                style: textTheme.bodyMedium?.copyWith(
                  color: dark.sage200,
                  height: 1.8,
                ),
              )
            else
              for (final mood in GardenMood.values)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: dark.spacingXs),
                  child: Row(
                    children: [
                      GardenMoodIcon(
                        mood: mood,
                        color: mood.discColor(dark),
                        semanticLabel: mood.label,
                      ),
                      const SizedBox(width: GardenSpace.s8),
                      SizedBox(
                        width: GardenSpace.s40 + GardenSpace.s24,
                        child: Text(
                          mood.label,
                          style: textTheme.bodyMedium?.copyWith(
                            color: dark.cream,
                            height: 1.6,
                          ),
                        ),
                      ),
                      Expanded(
                        child: GardenProgressLine(
                          fraction: history.total == 0
                              ? 0
                              : history.counts[mood]! / history.total,
                          color: mood.discColor(dark),
                          semanticLabel:
                              '${mood.label}: '
                              '${gardenFaNum(history.counts[mood]!)} روز',
                        ),
                      ),
                      const SizedBox(width: GardenSpace.s8),
                      // Fixed count column: mood bars align.
                      SizedBox(
                        width: GardenSpace.s48,
                        child: Text(
                          '${gardenFaNum(history.counts[mood]!)} روز',
                          textAlign: TextAlign.end,
                          style: textTheme.bodyMedium?.copyWith(
                            color: dark.sage200,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.state.report;
    final tokens = context.garden;
    if (report.isEmpty) {
      // The weekly report is built from real activity; the CTA
      // starts the first task so there is something to report.
      // Mood insights still show: check-ins are real data even in
      // a week with no tasks or habit check-ins.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GardenEmptyState(
            title: 'گزارش این هفته هنوز خالیه',
            message: Fa.reportEmpty,
            actionLabel: Fa.addTask,
            onAction: widget.onAddTask,
          ),
          SizedBox(height: tokens.cardGap),
          const MoodInsightsSection(depthGated: false),
        ],
      );
    }
    final rows = <(String, String)>[
      (Fa.reportTasksCreated, gardenFaNum(report.tasksCreated)),
      (Fa.reportTasksCompleted, gardenFaNum(report.tasksCompleted)),
      (Fa.reportTasksOverdue, gardenFaNum(report.tasksOverdueNow)),
      (Fa.reportHabitCheckIns, gardenFaNum(report.habitCheckIns)),
      (Fa.reportStreaks, gardenFaNum(report.habitsWithStreak)),
      (Fa.reportSessions, gardenFaNum(report.totalSessions)),
      (Fa.reportSuggestionsAccepted, gardenFaNum(report.suggestionsAccepted)),
      (Fa.reportSuggestionsDismissed, gardenFaNum(report.suggestionsDismissed)),
      if (report.quitSlipsLast7 > 0 ||
          report.quitUrgesLast7 > 0 ||
          report.quitMilestonesLast7 > 0) ...[
        (Fa.reportQuitSlips, gardenFaNum(report.quitSlipsLast7)),
        (Fa.reportQuitUrges, gardenFaNum(report.quitUrgesLast7)),
        (Fa.reportQuitMilestones, gardenFaNum(report.quitMilestonesLast7)),
      ],
    ];
    final activity = _weekActivity;
    final todayIndex = gardenWeekIndex(widget.state.data.now);
    final shownDays = todayIndex + 1;
    final insight = _insight;

    // The report card is a dark landscape in both brightness modes;
    // swapping in the dark token extension keeps chart/mood colours
    // contrast-safe on forest 800.
    final darkCard = Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.dark,
        extensions: [GardenTokens.dark()],
      ),
      child: Builder(
        builder: (context) {
          final dark = context.garden;
          final textTheme = Theme.of(context).textTheme;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: context.gardenV6.card,
              borderRadius: BorderRadius.circular(32),
              boxShadow: context.gardenV6.softShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    dark.spacingLg,
                    dark.spacingLg,
                    dark.spacingLg,
                    0,
                  ),
                  child: MeshHero(
                    eyebrow: 'گزارش هفتگی',
                    trailing: const ClayImage(
                      ClayAssets.trophy,
                      size: 56,
                      semanticLabel: 'جام سه‌بعدی گزارش هفتگی',
                    ),
                    value: '${gardenFaNum(report.tasksCompleted)} کار تموم‌شده',
                    label:
                        '${formatJalali(report.weekStart)} تا '
                        '${formatJalali(report.weekEnd)}',
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(dark.spacingLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'گزارش هفتگی باغ تو',
                              style: dark
                                  .headlineStyle(color: dark.cream)
                                  .copyWith(height: 1.8),
                            ),
                          ),
                          GardenPillTag(
                            label: 'قانون‌محور',
                            icon: GardenIcons.ruleOutlined,
                            color: dark.sage200,
                            onDark: true,
                          ),
                        ],
                      ),
                      SizedBox(height: dark.spacingXs),
                      Text(
                        '${formatJalali(report.weekStart)} تا '
                        '${formatJalali(report.weekEnd)}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: dark.sage200,
                          height: 1.7,
                        ),
                      ),
                      SizedBox(height: dark.spacingLg),
                      Text(
                        'روند فعالیت این هفته',
                        style: textTheme.titleMedium?.copyWith(
                          color: dark.cream,
                          fontWeight: FontWeight.w700,
                          height: 1.6,
                        ),
                      ),
                      SizedBox(height: dark.spacingXs),
                      Text(
                        'ثبت عادت‌ها و وظایف تموم‌شدهٔ هر روز، از شنبه تا امروز.',
                        style: textTheme.bodySmall?.copyWith(
                          color: dark.sage200,
                          height: 1.8,
                        ),
                      ),
                      SizedBox(height: dark.spacingSm),
                      if (shownDays < 2)
                        Text(
                          'هفته تازه شروع شده؛ از فردا روند فعالیتت '
                          'اینجا کشیده می‌شه.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: dark.sage200,
                            height: 1.8,
                          ),
                        )
                      else
                        GardenSoftAreaChart(
                          values: gardenRelativeFractions(
                            activity.sublist(0, shownDays),
                          ),
                          labels: gardenWeekLabels.sublist(0, shownDays),
                          highlightedIndex: todayIndex,
                          semanticLabel:
                              'روند فعالیت هفته: '
                              '${[for (var i = 0; i < shownDays; i++) '${gardenWeekLabels[i]} '
                                    '${gardenFaNum(activity[i])} فعالیت'
                                    '${i == todayIndex ? ' (امروز)' : ''}'].join('، ')}',
                        ),
                      SizedBox(height: dark.spacingLg),
                      _moodDistribution(context),
                      SizedBox(height: dark.spacingLg),
                      // Mood comparison depth lives inside the
                      // weekly report's existing premium gate and
                      // joins the shareable report image.
                      const MoodInsightsSection(
                        onDarkLandscape: true,
                        depthGated: false,
                        showBasicHistory: false,
                      ),
                      SizedBox(height: dark.spacingLg),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          // 0.10, not 0.16: amber title text on
                          // this tint over forest 800 measured
                          // 4.4:1 at 0.16, 4.9:1 at 0.10.
                          color: dark.amber.withValues(alpha: 0.10),
                          // Concentric with the report card: inner
                          // radius = card radius − card padding.
                          borderRadius: BorderRadius.circular(
                            GardenRadius.concentric(
                              dark.radiusCard,
                              dark.spacingLg,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(dark.spacingMd),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  GardenIcon(
                                    GardenIcons.lightbulbOutlined,
                                    color: dark.amber,
                                  ),
                                  SizedBox(width: dark.spacingSm),
                                  Text(
                                    'بینش این هفته',
                                    style: textTheme.titleSmall?.copyWith(
                                      color: dark.amber,
                                      fontWeight: FontWeight.w700,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: dark.spacingSm),
                              Text(
                                insight.title,
                                style: textTheme.titleMedium?.copyWith(
                                  color: dark.cream,
                                  fontWeight: FontWeight.w700,
                                  height: 1.6,
                                ),
                              ),
                              SizedBox(height: dark.spacingXs),
                              Text(
                                insight.body,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: dark.sage200,
                                  height: 1.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: dark.spacingLg),
                      for (final (label, value) in rows)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: dark.spacingXs,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: dark.sage200,
                                    height: 1.7,
                                  ),
                                ),
                              ),
                              // Fixed value column: the numbers
                              // table aligns in the share image too.
                              SizedBox(
                                width: GardenSpace.s48,
                                child: Text(
                                  value,
                                  textAlign: TextAlign.end,
                                  style: dark.subtitleStyle(color: dark.cream),
                                ),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: dark.spacingSm),
                      for (final entry in report.sessionsHeld.entries)
                        Text(
                          'جلسه ${_sessionName(entry.key)}: '
                          '${gardenFaNum(entry.value)} بار',
                          style: textTheme.bodyMedium?.copyWith(
                            color: dark.sage200,
                            height: 1.8,
                          ),
                        ),
                      SizedBox(height: dark.spacingMd),
                      Text(
                        'این گزارش قانون‌محوره و فقط از داده‌های روی '
                        'همین گوشی ساخته شده؛ هیچ حدس و هوش مصنوعی‌ای '
                        'در کار نیست.',
                        style: textTheme.bodySmall?.copyWith(
                          color: dark.sage200,
                          height: 1.8,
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
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(key: _reportBoundaryKey, child: darkCard),
        SizedBox(height: tokens.cardGap),
        // Outside the RepaintBoundary: restyling these never
        // changes the shareable report image itself.
        GardenPrimaryAction(
          icon: GardenIcons.shareOutlined,
          label: _capturing
              ? 'در حال آماده‌کردن تصویر…'
              : 'اشتراک‌گذاری تصویر گزارش',
          onPressed: _capturing ? null : _shareReportImage,
        ),
        SizedBox(height: tokens.spacingSm),
        GardenQuietAction(
          icon: GardenIcons.downloadOutlined,
          label: 'ذخیرهٔ تصویر گزارش',
          onPressed: _capturing ? null : _saveReportImage,
        ),
      ],
    );
  }
}

/// Head Coach header: dark landscape artwork over a forest card —
/// the orb, a personal greeting, 4 suggestion actions that each
/// start a REAL action, and a command input wired to REAL commands
/// (see [parseCoachCommand]). No fake chat: there is no bot persona
/// and no invented reply. The coach says plainly that it is
/// rule-based («قانون‌محور») and local.
class _HeadCoachHeader extends ConsumerStatefulWidget {
  const _HeadCoachHeader({this.now});

  final DateTime? now;

  @override
  ConsumerState<_HeadCoachHeader> createState() => _HeadCoachHeaderState();
}

class _HeadCoachHeaderState extends ConsumerState<_HeadCoachHeader> {
  final _commandController = TextEditingController();
  final _commandFocus = FocusNode();
  _OrbState _orbState = _OrbState.idle;
  String? _status;
  bool _executing = false;
  Timer? _poseResetTimer;

  @override
  void initState() {
    super.initState();
    _commandFocus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (!mounted) return;
    // Listening pose only while the field has focus — and only
    // when the orb is idle/listening, never over thinking /
    // celebrating / error (a pose change mid-command would lie).
    if (_orbState == _OrbState.idle || _orbState == _OrbState.listening) {
      setState(
        () => _orbState = _commandFocus.hasFocus
            ? _OrbState.listening
            : _OrbState.idle,
      );
    }
  }

  @override
  void dispose() {
    _poseResetTimer?.cancel();
    _commandFocus.removeListener(_onFocusChange);
    _commandFocus.dispose();
    _commandController.dispose();
    super.dispose();
  }

  Future<void> _startFocus() async {
    final wasIdle = ref.read(focusControllerProvider).isIdle;
    await ref.read(focusControllerProvider.notifier).startFocus();
    if (!mounted) return;
    if (wasIdle) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Fa.coachFocusStarted),
          action: SnackBarAction(
            label: Fa.coachUndo,
            onPressed: () async {
              await ref.read(focusControllerProvider.notifier).finishEarly();
              if (!mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(Fa.coachFocusEndedEarly)));
            },
          ),
        ),
      );
    }
    goToPage(ref, NavPage.focus);
  }

  void _openTaskEditor() {
    // The editor is chrome glass itself (GardenProgramSheet):
    // present it bare, no wrapping chrome sheet / double handle.
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => const TaskEditorSheet(),
    );
  }

  Future<void> _runCommand(String raw) async {
    final command = parseCoachCommand(raw);
    _commandController.clear();
    setState(() {
      _orbState = _OrbState.thinking;
      _executing = true;
      _status = null;
    });
    var ok = true;
    switch (command) {
      case CoachCommand.startFocus:
        await _startFocus();
      case CoachCommand.newTask:
        _openTaskEditor();
      case CoachCommand.openTasks:
        goToPage(ref, NavPage.tasks);
      case CoachCommand.openHabits:
        goToPage(ref, NavPage.habits);
      case CoachCommand.openFitness:
        goToPage(ref, NavPage.fitness);
      case CoachCommand.openNutrition:
        goToPage(ref, NavPage.nutrition);
      case CoachCommand.openHome:
        goToPage(ref, NavPage.home);
      case CoachCommand.openCalendar:
        goToPage(ref, NavPage.calendar);
      case CoachCommand.openSettings:
        goToPage(ref, NavPage.settings);
      case CoachCommand.openQuit:
        goToPage(ref, NavPage.quit);
      case CoachCommand.openLearning:
        goToPage(ref, NavPage.learning);
      case CoachCommand.unknown:
        ok = false;
    }
    if (!mounted) return;
    setState(() {
      _orbState = ok ? _OrbState.celebrating : _OrbState.error;
      _executing = false;
      _status = ok ? null : Fa.coachCommandUnknown;
    });
    // A cancellable Timer, not a Future.delayed: the timer is
    // cancelled in dispose, so no timer is left pending when the
    // page (or the test tree) goes away.
    _poseResetTimer?.cancel();
    _poseResetTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(
        () => _orbState = _commandFocus.hasFocus
            ? _OrbState.listening
            : _OrbState.idle,
      );
    });
  }

  Widget _actionChip({
    required String label,
    required GardenIconData icon,
    required VoidCallback onTap,
    required GardenTokens dark,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: GardenIcon(icon, size: 20, color: dark.sage200),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: dark.cream,
        side: BorderSide.none,
        backgroundColor: dark.glassFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dark.radiusCapsule),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now ?? DateTime.now();
    // v6 mesh header, forced dark in both brightness modes (the
    // coach's dark-landscape law): charcoal mesh with peach/teal
    // glows, the real count of today's suggestions as the giant
    // number, clay chat bubble at the corner. No semanticLabel —
    // the chips and command field inside stay accessible.
    final suggestions = ref
        .watch(coachControllerProvider)
        .valueOrNull
        ?.suggestions
        .length;
    return Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.dark,
        extensions: [GardenTokens.dark()],
      ),
      child: Builder(
        builder: (context) {
          final dark = context.garden;
          final textTheme = Theme.of(context).textTheme;
          return MeshHero(
            eyebrow: 'مربی',
            trailing: const ClayImage(
              ClayAssets.chatBubble,
              size: 56,
              semanticLabel: 'حباب گفت‌وگوی سه‌بعدی مربی',
            ),
            value: suggestions == null
                ? '—'
                : '${gardenFaNum(suggestions)} پیشنهاد',
            label: 'پیشنهاد امروز',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _CoachOrb(
                      state: _orbState,
                      listening: _commandFocus.hasFocus,
                      active: ref.watch(selectedPageProvider) == NavPage.coach,
                    ),
                    SizedBox(width: dark.spacingSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${greetingFor(now)}، ${Fa.userName}',
                            style: textTheme.titleMedium?.copyWith(
                              color: dark.cream,
                              fontWeight: FontWeight.w700,
                              height: 1.6,
                            ),
                          ),
                          SizedBox(height: dark.spacingXs),
                          Text(
                            Fa.coachHelloQuestion,
                            style: textTheme.bodyMedium?.copyWith(
                              color: dark.sage200,
                              height: 1.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: dark.spacingMd),
                Wrap(
                  spacing: dark.spacingSm,
                  runSpacing: dark.spacingSm,
                  children: [
                    _actionChip(
                      label: Fa.coachChipFocus,
                      icon: GardenIcons.timerOutlined,
                      onTap: _startFocus,
                      dark: dark,
                    ),
                    _actionChip(
                      label: Fa.coachChipToday,
                      icon: GardenIcons.todayOutlined,
                      onTap: () => goToPage(ref, NavPage.home),
                      dark: dark,
                    ),
                    _actionChip(
                      label: Fa.coachChipHabits,
                      icon: GardenIcons.loop,
                      onTap: () => goToPage(ref, NavPage.habits),
                      dark: dark,
                    ),
                    _actionChip(
                      label: Fa.coachChipFitness,
                      icon: GardenIcons.fitnessCenter,
                      onTap: () => goToPage(ref, NavPage.fitness),
                      dark: dark,
                    ),
                  ],
                ),
                SizedBox(height: dark.spacingMd),
                TextField(
                  controller: _commandController,
                  focusNode: _commandFocus,
                  onSubmitted: _runCommand,
                  textInputAction: TextInputAction.send,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: dark.cream,
                  ),
                  decoration: InputDecoration(
                    hintText: Fa.coachCommandHint,
                    hintStyle: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      color: dark.sage200,
                    ),
                    prefixIcon: GardenIcon(
                      GardenIcons.psychologyOutlined,
                      color: dark.sage200,
                    ),
                    suffixIcon: _executing
                        ? Padding(
                            padding: EdgeInsets.all(dark.spacingMd),
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: dark.sage200,
                              ),
                            ),
                          )
                        : IconButton(
                            icon: GardenIcon(
                              GardenIcons.send,
                              color: dark.sage200,
                            ),
                            tooltip: Fa.coachCommandHint,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: () =>
                                _runCommand(_commandController.text),
                          ),
                    filled: true,
                    fillColor: dark.forest950,
                    // Borderless sunken fill at rest (owner
                    // rule); the 2dp amber focus ring below is
                    // the only outline.
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(dark.radiusCapsule),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(dark.radiusCapsule),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(dark.radiusCapsule),
                      borderSide: BorderSide(color: dark.amber, width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: dark.spacingLg,
                      vertical: dark.spacingMd,
                    ),
                    isDense: true,
                  ),
                ),
                if (_status != null) ...[
                  SizedBox(height: dark.spacingSm),
                  Row(
                    children: [
                      GardenIcon(
                        GardenIcons.errorOutline,
                        size: GardenIcon.small,
                        color: dark.berryText,
                      ),
                      const SizedBox(width: GardenSpace.s8),
                      Expanded(
                        child: Text(
                          _status!,
                          style: textTheme.bodyMedium?.copyWith(
                            color: dark.berryText,
                            height: 1.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: dark.spacingMd),
                Wrap(
                  spacing: dark.spacingSm,
                  runSpacing: dark.spacingSm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    GardenPillTag(
                      label: 'قانون‌محور',
                      icon: GardenIcons.ruleOutlined,
                      color: dark.sage200,
                      onDark: true,
                    ),
                    Text(
                      Fa.coachStatusSource,
                      style: textTheme.bodySmall?.copyWith(
                        color: dark.sage200,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The coach orb's poses (glass-blob persona).
enum _OrbState { idle, listening, thinking, celebrating, error }

/// The live coach orb: a 56px garden blob that breathes while idle,
/// pulses a ring while the command field has focus, shows a spinner
/// while thinking, squashes once on success and shakes once on an
/// unknown command. Breathing only runs while `active` (the coach
/// page is the current page) and never under reduce motion.
/// NOTE: because idle breathing never stops while active,
/// `pumpAndSettle` can never settle there — tests must use explicit
/// `pump()` on this page.
class _CoachOrb extends ConsumerStatefulWidget {
  const _CoachOrb({
    required this.state,
    required this.listening,
    required this.active,
  });

  final _OrbState state;
  final bool listening;
  final bool active;

  @override
  ConsumerState<_CoachOrb> createState() => _CoachOrbState();
}

class _CoachOrbState extends ConsumerState<_CoachOrb>
    with TickerProviderStateMixin {
  late final AnimationController _breathe = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final AnimationController _oneshot = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  bool get _reduceMotion =>
      ref.read(settingsControllerProvider).reduceMotion ||
      MediaQuery.of(context).accessibleNavigation;

  @override
  void initState() {
    super.initState();
    _syncBreathing();
  }

  @override
  void didUpdateWidget(covariant _CoachOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) _syncBreathing();
    if (widget.listening &&
        widget.state == _OrbState.listening &&
        !_reduceMotion) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
    if (!_reduceMotion &&
        (widget.state == _OrbState.celebrating ||
            widget.state == _OrbState.error)) {
      _oneshot.forward(from: 0);
    }
  }

  void _syncBreathing() {
    if (widget.active && !_reduceMotion) {
      if (!_breathe.isAnimating) _breathe.repeat(reverse: true);
    } else {
      _breathe.stop();
      _breathe.value = 0;
    }
  }

  @override
  void dispose() {
    _breathe.dispose();
    _pulse.dispose();
    _oneshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Semantics(
      image: true,
      label: switch (widget.state) {
        _OrbState.thinking => 'مربی در حال فکر کردن است',
        _OrbState.listening => 'مربی گوش می‌دهد',
        _OrbState.celebrating => 'انجام شد',
        _OrbState.error => 'دستور شناخته نشد',
        _OrbState.idle => 'مربی باغ',
      },
      child: ExcludeSemantics(
        child: SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.listening && widget.state == _OrbState.listening)
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, _) => Container(
                    width: 44 + _pulse.value * 12,
                    height: 44 + _pulse.value * 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      // Listening pulse as a soft expanding
                      // wash, not a ring hairline (owner rule).
                      color: tokens.river.withValues(
                        alpha: 0.22 * (1 - _pulse.value),
                      ),
                    ),
                  ),
                ),
              AnimatedBuilder(
                animation: Listenable.merge([_breathe, _oneshot]),
                builder: (context, _) {
                  var scaleX = 1.0 + _breathe.value * 0.04;
                  var scaleY = 1.0 + _breathe.value * 0.04;
                  var dx = 0.0;
                  if (widget.state == _OrbState.celebrating) {
                    final t = _oneshot.value;
                    final u = t < 0.35 ? t / 0.35 : 1 - (t - 0.35) / 0.65;
                    scaleX = 1 + 0.22 * u;
                    scaleY = 1 - 0.10 * u;
                  } else if (widget.state == _OrbState.error) {
                    dx = 4 * (1 - _oneshot.value) * _shakeAt(_oneshot.value);
                  }
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: Transform.scale(
                      scaleX: scaleX,
                      scaleY: scaleY,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [tokens.pine600, tokens.moss400],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: tokens.pine600.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: widget.state == _OrbState.thinking
                            ? Padding(
                                padding: EdgeInsets.all(tokens.spacingLg),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: tokens.cream,
                                ),
                              )
                            : GardenIcon(
                                GardenIcons.autoAwesome,
                                color: tokens.cream,
                                size: GardenIcon.medium,
                              ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A 3-oscillation shake that decays to zero (error pose).
  double _shakeAt(double t) {
    final cycles = 3 * t;
    final phase = cycles - cycles.floor();
    final sign = phase < 0.5 ? 1.0 : -1.0;
    return sign * (1 - t);
  }
}
