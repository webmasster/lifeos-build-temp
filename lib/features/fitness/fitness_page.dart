import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/fitness/fitness_logic.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart';
import 'exercise_detail_page.dart';
import 'fitness_controller.dart';
import 'fitness_repository.dart';
import 'parq_sheet.dart';
import 'routine_builder_sheet.dart';
import 'session_runner_page.dart';

/// Fitness tab — Living Garden «سلامت», v6 «Iconly style»: a mesh
/// hero carrying the real count of this week's sessions as the
/// giant number (frosted segmented pill for the four sections),
/// today's workout as a white radius-32 BigCard with clay category
/// tiles, StatFact facts, a Saturday-first capsule chart of this
/// week's real sessions, then library / routines / history (with
/// personal records). All data comes from [fitnessControllerProvider];
/// no mock data, no dead controls. Presentation only — session,
/// routine, PAR-Q and record flows are unchanged.

/// Real sessions per day of the current Saturday-first week.
List<int> _weekSessionCounts(FitnessState fitness) {
  final start = gardenWeekStartSaturday(DateTime.now());
  final counts = List<int>.filled(7, 0);
  for (final session in fitness.sessions) {
    final day = DateTime(
      session.startedAt.year,
      session.startedAt.month,
      session.startedAt.day,
    );
    final index = day.difference(start).inDays;
    if (index >= 0 && index < 7) counts[index]++;
  }
  return counts;
}

class FitnessPage extends ConsumerWidget {
  const FitnessPage({super.key});

  Future<void> _startSession(
    BuildContext context,
    WidgetRef ref, {
    required String? routineId,
    required String routineName,
    required String sessionTitle,
    required Routine? routine,
  }) async {
    final sessionId = await ref
        .read(fitnessControllerProvider.notifier)
        .startSession(routineId: routineId, routineName: routineName);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SessionRunnerPage(
          routine: routine,
          sessionTitle: sessionTitle,
          sessionId: sessionId,
          routineName: routineName,
        ),
      ),
    );
  }

  Future<void> _openSessionDetail(
    BuildContext context,
    WidgetRef ref,
    WorkoutSession session,
  ) async {
    await showGardenChromeSheet<void>(
      context,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (context, scrollController) => _SessionDetailSheet(
          session: session,
          scrollController: scrollController,
          onDelete: () async {
            final messenger = ScaffoldMessenger.of(context);
            final controller = ref.read(fitnessControllerProvider.notifier);
            await controller.deleteSession(session.id);
            if (context.mounted) Navigator.of(context).pop();
            showGardenUndoSnackBarOnMessenger(
              messenger,
              message: Fa.workoutSessionDeletedMessage,
              onUndo: () => controller.restoreSession(session.id),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(selectedFitnessSectionProvider);
    final state = ref.watch(fitnessControllerProvider);
    final tokens = context.garden;

    return GardenPageBackground(
      child: state.when(
        loading: () => ListView(
          padding: EdgeInsets.fromLTRB(
            tokens.pageMargin,
            tokens.spacingLg,
            tokens.pageMargin,
            tokens.spacingXxl + MediaQuery.paddingOf(context).bottom,
          ),
          children: const [GardenSkeleton()],
        ),
        error: (error, stackTrace) => Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              tokens.pageMargin,
              tokens.pageMargin,
              tokens.pageMargin,
              // + floating-dock clearance (see app_shell).
              tokens.pageMargin + MediaQuery.paddingOf(context).bottom,
            ),
            child: GardenEmptyState(
              title: 'خواندن اطلاعات نشد',
              message: Fa.loadError,
              actionLabel: Fa.todayRetry,
              onAction: () =>
                  ref.read(fitnessControllerProvider.notifier).refresh(),
            ),
          ),
        ),
        data: (fitness) {
          return ListView(
            padding: EdgeInsets.fromLTRB(
              tokens.pageMargin,
              tokens.spacingLg,
              tokens.pageMargin,
              // + floating-dock clearance (see app_shell).
              tokens.spacingXxl + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              // v6 mesh hero: the giant number is this week's real
              // session count; the frosted segmented pill switches
              // sections. No semanticLabel on the hero — it would
              // exclude the interactive segments from semantics.
              GardenEntrance(
                child: MeshHero(
                  eyebrow: 'ورزش',
                  segments: const [
                    Fa.fitnessToday,
                    Fa.fitnessLibrary,
                    Fa.fitnessRoutines,
                    Fa.fitnessHistory,
                  ],
                  selectedSegment: section,
                  onSegmentChanged: (value) =>
                      ref.read(selectedFitnessSectionProvider.notifier).state =
                          value,
                  value: gardenFaNum(
                    _weekSessionCounts(fitness).fold(0, (sum, n) => sum + n),
                  ),
                  label: 'جلسهٔ ورزش در این هفته',
                ),
              ),
              SizedBox(height: tokens.spacingLg),
              GardenEntrance(
                index: 2,
                child: switch (section) {
                  0 => _TodaySection(
                    fitness: fitness,
                    onStartSession:
                        (routineId, routineName, sessionTitle, routine) =>
                            _startSession(
                              context,
                              ref,
                              routineId: routineId,
                              routineName: routineName,
                              sessionTitle: sessionTitle,
                              routine: routine,
                            ),
                  ),
                  1 => const _LibrarySection(),
                  2 => const _RoutinesSection(),
                  _ => _HistorySection(
                    fitness: fitness,
                    onOpenSession: (session) =>
                        _openSessionDetail(context, ref, session),
                  ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------- Today ----------

class _TodaySection extends StatelessWidget {
  const _TodaySection({required this.fitness, required this.onStartSession});

  final FitnessState fitness;
  final void Function(
    String? routineId,
    String routineName,
    String sessionTitle,
    Routine? routine,
  )
  onStartSession;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    final active = fitness.activeRoutine;
    final counts = _weekSessionCounts(fitness);
    final weekSessions = counts.fold(0, (sum, n) => sum + n);
    final weekStart = gardenWeekStartSaturday(DateTime.now());
    final weekVolume = fitness.sessions
        .where((s) => !s.startedAt.isBefore(weekStart))
        .fold<double>(0, (sum, s) => sum + s.volume);

    final streakTile = StatFact(
      label: Fa.fitnessStreakLabel,
      value: '${gardenFaNum(fitness.streak)} روز',
      caption: fitness.streak > 0
          ? 'آفرین، همین‌طور ادامه بده'
          : 'از امروز شروعش کن',
      trailing: const ClayImage(ClayAssets.flame, size: 44),
    );
    final weekTile = StatFact(
      label: 'جلسهٔ این هفته',
      value: gardenFaNum(weekSessions),
      caption: weekVolume > 0
          ? 'حجم هفته: ${gardenFaNum(weekVolume.round())} ${Fa.fitnessKg}'
          : 'هنوز جلسه‌ای ثبت نشده',
      trailing: const ClayImage(ClayAssets.calendar, size: 44),
    );
    final bentoRow = GardenBentoRow(first: streakTile, second: weekTile);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TodayWorkoutCard(fitness: fitness, onStartSession: onStartSession),
        SizedBox(height: tokens.cardGap),
        // v8 declutter: the «دسته‌های تمرین» clay grid is gone —
        // all four tiles opened the same library the hero
        // segment already reaches, so they only crowded today.
        bentoRow,
        SizedBox(height: tokens.cardGap),
        GardenGlassSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GardenSectionHeader(
                title: 'جلسه‌های این هفته',
                icon: GardenIcons.barChartOutlined,
                iconColor: tokens.successText,
                caption: weekSessions == 0
                    ? 'اولین جلسه‌ت رو از کارت بالا شروع کن.'
                    : null,
              ),
              SizedBox(height: tokens.spacingMd),
              GardenCapsuleBarChart(
                values: gardenRelativeFractions(counts),
                labels: gardenWeekLabels,
                highlightedIndex: gardenWeekIndex(DateTime.now()),
                semanticLabel:
                    'جلسه‌های این هفته: '
                    '${[for (var i = 0; i < 7; i++) '${gardenWeekLabels[i]} ${gardenFaNum(counts[i])} جلسه'
                          '${i == gardenWeekIndex(DateTime.now()) ? ' (امروز)' : ''}'].join('، ')}',
              ),
              SizedBox(height: tokens.spacingMd),
              // Count already in hero + week tile; bar keeps it
              // only as its semantic label (v8).
              GradientProgressBar(
                value: weekSessions / 7,
                semanticLabel:
                    '${gardenFaNum(weekSessions)} جلسه از ۷ روز هفته',
              ),
            ],
          ),
        ),
        if (!fitness.mayStartProgram) ...[
          SizedBox(height: tokens.cardGap),
          GardenGlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const GardenPillTag(
                  label: 'قبل از شروع',
                  icon: GardenIcons.healthAndSafetyOutlined,
                ),
                SizedBox(height: tokens.spacingSm),
                Text(
                  Fa.fitnessParqTitle,
                  style: theme.textTheme.titleMedium?.copyWith(height: 1.6),
                ),
                SizedBox(height: tokens.spacingSm),
                Text(
                  Fa.fitnessParqSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                ),
                SizedBox(height: tokens.spacingMd),
                // Secondary: the hero card above owns the screen's
                // one glassProminent action.
                GardenButton(
                  label: Fa.fitnessParqTitle,
                  kind: GardenButtonKind.secondary,
                  onPressed: () {
                    showGardenChromeSheet<void>(
                      context,
                      builder: (context) => const ParqSheet(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: tokens.cardGap),
        Text(
          Fa.fitnessMedicalNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.7,
          ),
        ),
        SizedBox(height: tokens.spacingSm),
        Text(
          Fa.fitnessStartLight,
          style: theme.textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.7,
          ),
        ),
        SizedBox(height: tokens.cardGap),
        if (active != null)
          _ActiveRoutineCard(routine: active, onStartSession: onStartSession)
        else
          GardenGlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Fa.fitnessNoRoutine,
                  style: theme.textTheme.titleMedium?.copyWith(height: 1.6),
                ),
                SizedBox(height: tokens.spacingMd),
                GardenButton(
                  label: Fa.fitnessNewRoutine,
                  kind: GardenButtonKind.secondary,
                  onPressed: () {
                    showGardenChromeSheet<void>(
                      context,
                      builder: (context) => const RoutineBuilderSheet(),
                    );
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Today's workout hero: river landscape artwork (fallback-safe),
/// the active routine's first session (or quick start) and one real
/// play action. Disabled honestly until PAR-Q allows starting.
class _TodayWorkoutCard extends StatelessWidget {
  const _TodayWorkoutCard({
    required this.fitness,
    required this.onStartSession,
  });

  final FitnessState fitness;
  final void Function(
    String? routineId,
    String routineName,
    String sessionTitle,
    Routine? routine,
  )
  onStartSession;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    final active = fitness.activeRoutine;
    final firstTitle = (active != null && active.sessionTitles.isNotEmpty)
        ? active.sessionTitles.first
        : null;
    final title = firstTitle ?? Fa.fitnessQuickStart;
    final subtitle = active == null
        ? 'یه جلسهٔ آزاد، با ریتم خودت؛ مثل رودخونه که راهش رو پیدا می‌کنه.'
        : '${active.name} • ${active.level} • '
              '${gardenFaNum(active.daysPerWeek)} روز در هفته';

    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ClayImage(
                ClayAssets.dumbbell,
                size: 72,
                semanticLabel: 'دمبل سه‌بعدی تمرین امروز',
              ),
              const SizedBox(width: 12),
              const ClayImage(ClayAssets.runningShoe, size: 72),
              // Expanded+Align (not Spacer+bare pill): the pill is
              // bounded by the remaining width and ellipsizes its
              // label instead of overflowing the row at large text
              // scales / wider font metrics.
              const Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: GardenPillTag(
                    label: 'تمرین امروز',
                    icon: GardenIcons.wavesOutlined,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: tokens.spacingSm),
              Text(title, style: tokens.headlineStyle().copyWith(height: 1.75)),
              SizedBox(height: tokens.spacingXs),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tokens.mutedText,
                  height: 1.7,
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              GardenPrimaryAction(
                icon: GardenIcons.playArrowRounded,
                label: fitness.mayStartProgram
                    ? Fa.fitnessStartSession
                    : 'اول پرسشنامهٔ سلامت رو کامل کن',
                onPressed: fitness.mayStartProgram
                    ? () => onStartSession(
                        firstTitle == null ? null : active!.id,
                        active?.name ?? Fa.fitnessQuickStart,
                        title,
                        active,
                      )
                    : null,
              ),
              if (active != null && fitness.mayStartProgram) ...[
                const SizedBox(height: GardenSpace.s8),
                V6QuietPillButton(
                  label: Fa.fitnessQuickStart,
                  icon: GardenIcons.boltOutlined,
                  onPressed: () => onStartSession(
                    null,
                    Fa.fitnessQuickStart,
                    Fa.fitnessQuickStart,
                    active,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveRoutineCard extends StatelessWidget {
  const _ActiveRoutineCard({
    required this.routine,
    required this.onStartSession,
  });

  final Routine routine;
  final void Function(
    String? routineId,
    String routineName,
    String sessionTitle,
    Routine? routine,
  )
  onStartSession;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  routine.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
              ),
              GardenPillTag(
                label: Fa.fitnessActiveRoutine,
                color: tokens.warningText,
              ),
            ],
          ),
          SizedBox(height: tokens.spacingSm),
          Text(
            '${routine.level} • '
            '${gardenFaNum(routine.daysPerWeek)} روز در هفته',
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              height: 1.7,
            ),
          ),
          SizedBox(height: tokens.spacingMd),
          for (final title in routine.sessionTitles)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.spacingSm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                    ),
                  ),
                  GardenButton(
                    label: Fa.fitnessStartSession,
                    kind: GardenButtonKind.secondary,
                    onPressed: () => onStartSession(
                      routine.id,
                      routine.name,
                      title,
                      routine,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ---------- Exercise library ----------

class _LibrarySection extends ConsumerStatefulWidget {
  const _LibrarySection();

  @override
  ConsumerState<_LibrarySection> createState() => _LibrarySectionState();
}

class _LibrarySectionState extends ConsumerState<_LibrarySection> {
  String _query = '';
  String? _muscle;
  String? _equipment;
  String? _level;
  String? _type;

  /// Cached load future, keyed by the filter tuple. The old
  /// code created the future in build, so every rebuild (each
  /// keystroke, each chip tap) re-queried the database and the
  /// FutureBuilder flickered back to its progress indicator.
  Future<List<Exercise>>? _loadFuture;
  (String, String?, String?, String?, String?)? _loadKey;

  /// Rows actually built. The library seeds ~101 exercises and
  /// this section lives inside the page ListView, where a nested
  /// shrinkWrap builder would still build every row; rendering
  /// in pages of 30 keeps first paint cheap without changing
  /// the scroll model.
  static const _pageSize = 30;
  int _visibleCount = _pageSize;

  Future<List<Exercise>> _load() {
    final key = (_query, _muscle, _equipment, _level, _type);
    if (_loadFuture == null || _loadKey != key) {
      _loadKey = key;
      _visibleCount = _pageSize;
      final controller = ref.read(fitnessControllerProvider.notifier);
      _loadFuture = _query.trim().isNotEmpty
          ? controller.searchExercises(_query)
          : controller.listExercises(
              muscle: _muscle,
              equipment: _equipment,
              level: _level,
              type: _type,
            );
    }
    return _loadFuture!;
  }

  Widget _filterRow({
    required String label,
    required List<String> options,
    required String? selected,
    required void Function(String?) onSelected,
  }) {
    final tokens = context.garden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: tokens.labelStyle(color: tokens.mutedText)),
        const SizedBox(height: GardenSpace.s8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: GardenSpace.s8),
                child: GardenChip(
                  label: 'همه',
                  selected: selected == null,
                  onSelected: (_) => setState(() => onSelected(null)),
                ),
              ),
              for (final option in options)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: GardenSpace.s8,
                  ),
                  child: GardenChip(
                    label: option,
                    selected: selected == option,
                    onSelected: (_) => setState(() => onSelected(option)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.s8),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          decoration: const InputDecoration(
            hintText: Fa.fitnessSearchHint,
            prefixIcon: GardenIcon(GardenIcons.searchOutlined),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        SizedBox(height: tokens.spacingMd),
        // Clay type picker: tapping a tile sets the real type
        // filter below (same state as the chips).
        BigCard(
          child: V6ClayGrid(
            tiles: [
              V6ClayTileData(
                label: 'مرکب',
                asset: ClayAssets.dumbbell,
                selected: _type == 'مرکب',
                onTap: () => setState(() => _type = 'مرکب'),
              ),
              V6ClayTileData(
                label: 'کاردیو',
                asset: ClayAssets.runningShoe,
                selected: _type == 'کاردیو',
                onTap: () => setState(() => _type = 'کاردیو'),
              ),
              V6ClayTileData(
                label: 'گرم‌کردن',
                asset: ClayAssets.heart,
                selected: _type == 'گرم‌کردن',
                onTap: () => setState(() => _type = 'گرم‌کردن'),
              ),
              V6ClayTileData(
                label: 'سردکردن',
                asset: ClayAssets.sleepMoon,
                selected: _type == 'سردکردن',
                onTap: () => setState(() => _type = 'سردکردن'),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spacingMd),
        _filterRow(
          label: Fa.fitnessMuscleLabel,
          options: fitnessMuscles,
          selected: _muscle,
          onSelected: (value) => _muscle = value,
        ),
        _filterRow(
          label: Fa.fitnessEquipmentLabel,
          options: fitnessEquipments,
          selected: _equipment,
          onSelected: (value) => _equipment = value,
        ),
        _filterRow(
          label: Fa.fitnessLevelLabel,
          options: fitnessLevels,
          selected: _level,
          onSelected: (value) => _level = value,
        ),
        _filterRow(
          label: Fa.fitnessTypeLabel,
          options: fitnessTypes,
          selected: _type,
          onSelected: (value) => _type = value,
        ),
        FutureBuilder<List<Exercise>>(
          future: _load(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const GardenSkeleton(rows: 2, hero: false);
            }
            if (snapshot.hasError) {
              return GardenEmptyState(
                title: 'خواندن اطلاعات نشد',
                message: Fa.loadError,
                actionLabel: Fa.todayRetry,
                onAction: () => setState(() => _loadFuture = null),
              );
            }
            final exercises = snapshot.data ?? const <Exercise>[];
            if (exercises.isEmpty) {
              return const GardenEmptyState(
                title: 'حرکتی پیدا نشد',
                message: Fa.fitnessNoExercises,
              );
            }
            final visible = exercises.take(_visibleCount).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${gardenFaNum(exercises.length)} '
                  '${Fa.fitnessExerciseCount}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    height: 1.6,
                  ),
                ),
                SizedBox(height: tokens.spacingSm),
                for (final exercise in visible) ...[
                  GardenGlassSection(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      minTileHeight: 56,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                        vertical: GardenSpace.s8,
                      ),
                      title: Text(exercise.nameFa),
                      subtitle: Text(
                        [
                          if (exercise.nameEn != null) exercise.nameEn!,
                          '${exercise.muscle} • ${exercise.equipment} • '
                              '${exercise.level}',
                        ].join('\n'),
                      ),
                      trailing: const GardenDirectionalIcon(
                        icon: GardenIcons.chevronRight,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                ExerciseDetailPage(exercise: exercise),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: tokens.cardGap),
                ],
                if (visible.length < exercises.length)
                  Center(
                    child: GardenButton(
                      label:
                          'نمایش بیشتر '
                          '(${gardenFaNum(exercises.length - visible.length)} '
                          'حرکت دیگه)',
                      kind: GardenButtonKind.secondary,
                      onPressed: () =>
                          setState(() => _visibleCount += _pageSize),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ---------- Routines ----------

class _RoutinesSection extends ConsumerWidget {
  const _RoutinesSection();

  Future<void> _deleteRoutine(
    BuildContext context,
    WidgetRef ref,
    Routine routine,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(fitnessControllerProvider.notifier);
    await controller.deleteRoutine(routine.id);
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: Fa.routineDeletedMessage,
      onUndo: () => controller.restoreRoutine(routine.id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(fitnessControllerProvider);
    final tokens = context.garden;
    return state.when(
      loading: () => const GardenSkeleton(rows: 2, hero: false),
      error: (error, stackTrace) => GardenEmptyState(
        title: 'خواندن اطلاعات نشد',
        message: Fa.loadError,
        actionLabel: Fa.todayRetry,
        onAction: () => ref.read(fitnessControllerProvider.notifier).refresh(),
      ),
      data: (fitness) {
        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BlackPillButton(
              label: Fa.fitnessNewRoutine,
              icon: GardenIcons.addOutlined,
              onPressed: () {
                showGardenChromeSheet<void>(
                  context,
                  builder: (context) => const RoutineBuilderSheet(),
                );
              },
            ),
            SizedBox(height: tokens.cardGap),
            if (fitness.routines.isEmpty)
              GardenEmptyState(
                title: 'هنوز روتینی نداری',
                message: Fa.fitnessNoRoutine,
                actionLabel: Fa.fitnessNewRoutine,
                onAction: () {
                  showGardenChromeSheet<void>(
                    context,
                    builder: (context) => const RoutineBuilderSheet(),
                  );
                },
              ),
            for (final routine in fitness.routines) ...[
              GardenGlassSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            routine.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.6,
                            ),
                          ),
                        ),
                        GardenPillTag(
                          label: routine.isTemplate
                              ? Fa.fitnessTemplateLabel
                              : Fa.fitnessCustomRoutineLabel,
                          color: tokens.successText,
                        ),
                        if (routine.isActive) ...[
                          SizedBox(width: tokens.spacingSm),
                          GardenPillTag(
                            label: Fa.fitnessActiveRoutine,
                            color: tokens.warningText,
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: tokens.spacingSm),
                    if (routine.description.isNotEmpty)
                      Text(
                        routine.description,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.7),
                      ),
                    SizedBox(height: tokens.spacingSm),
                    Text(
                      '${routine.level} • '
                      '${gardenFaNum(routine.daysPerWeek)} '
                      'روز در هفته • '
                      '${routine.sessionTitles.join('، ')}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tokens.mutedText,
                        height: 1.7,
                      ),
                    ),
                    SizedBox(height: tokens.spacingSm),
                    for (final title in routine.sessionTitles)
                      Text(
                        '$title: ${routine.itemsForSession(title).map((i) => i.exercise?.nameFa ?? i.exerciseId).join('، ')}',
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.7),
                      ),
                    SizedBox(height: tokens.spacingMd),
                    Row(
                      children: [
                        if (!routine.isActive)
                          GardenButton(
                            label: Fa.fitnessSetActive,
                            kind: GardenButtonKind.secondary,
                            onPressed: () async {
                              await ref
                                  .read(fitnessControllerProvider.notifier)
                                  .setActiveRoutine(routine.id);
                            },
                          ),
                        const Spacer(),
                        if (!routine.isTemplate)
                          IconButton(
                            icon: const GardenIcon(GardenIcons.deleteOutlined),
                            tooltip: Fa.delete,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: () =>
                                _deleteRoutine(context, ref, routine),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: tokens.cardGap),
            ],
          ],
        );
      },
    );
  }
}

// ---------- History + records ----------

class _HistorySection extends StatelessWidget {
  const _HistorySection({required this.fitness, required this.onOpenSession});

  final FitnessState fitness;
  final void Function(WorkoutSession session) onOpenSession;

  String _recordKindLabel(String kind) => switch (kind) {
    'one_rm' => Fa.fitnessOneRm,
    'best_weight' => 'بهترین وزن',
    'best_reps' => 'بهترین تکرار',
    _ => kind,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GardenGlassSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GardenIcon(
                    GardenIcons.emojiEventsOutlined,
                    color: tokens.warningText,
                  ),
                  SizedBox(width: tokens.spacingSm),
                  Text(
                    Fa.fitnessPrTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacingSm),
              if (fitness.records.isEmpty)
                Text(
                  Fa.fitnessNoPr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.mutedText,
                    height: 1.7,
                  ),
                )
              else
                for (final record in fitness.records)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: tokens.spacingXs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${record.exerciseName ?? record.exerciseId} • '
                            '${_recordKindLabel(record.kind)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                            ),
                          ),
                        ),
                        // Fixed value/date columns so records align
                        // as a table, not a ragged list.
                        SizedBox(
                          width: GardenSpace.s40 + GardenSpace.s40,
                          child: Text(
                            record.kind == 'best_reps'
                                ? gardenFaNum(record.value.round())
                                : '${gardenFaNum(record.value)} ${Fa.fitnessKg}',
                            textAlign: TextAlign.end,
                            style: tokens.subtitleStyle(),
                          ),
                        ),
                        const SizedBox(width: GardenSpace.s12),
                        SizedBox(
                          width: GardenSpace.s40 + GardenSpace.s40,
                          child: Text(
                            formatJalali(record.achievedAt),
                            textAlign: TextAlign.end,
                            style: tokens.bodySmallStyle(),
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        SizedBox(height: tokens.cardGap),
        if (fitness.sessions.isEmpty)
          const GardenEmptyState(
            title: 'هنوز جلسه‌ای نداری',
            message: Fa.fitnessNoSessions,
          )
        else
          for (final session in fitness.sessions) ...[
            GardenGlassSection(
              padding: EdgeInsets.zero,
              child: ListTile(
                minTileHeight: 56,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: GardenSpace.s16,
                  vertical: GardenSpace.s8,
                ),
                title: Text(session.routineNameSnapshot),
                subtitle: Text(
                  '${formatJalali(session.startedAt)} • '
                  '${Fa.fitnessDuration}: '
                  '${formatRestSeconds(session.durationSeconds ?? 0)} • '
                  '${Fa.fitnessVolume}: '
                  '${gardenFaNum(session.volume.round())} '
                  '${Fa.fitnessKg} • '
                  '${gardenFaNum(session.workingSetCount)} '
                  '${Fa.fitnessSetsLabel}',
                ),
                trailing: const GardenDirectionalIcon(
                  icon: GardenIcons.chevronRight,
                ),
                onTap: () => onOpenSession(session),
              ),
            ),
            SizedBox(height: tokens.cardGap),
          ],
      ],
    );
  }
}

class _SessionDetailSheet extends StatelessWidget {
  const _SessionDetailSheet({
    required this.session,
    required this.scrollController,
    required this.onDelete,
  });

  final WorkoutSession session;
  final ScrollController scrollController;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    final grouped = <String, List<SessionSet>>{};
    for (final set in session.sets) {
      grouped.putIfAbsent(set.exerciseNameSnapshot, () => []).add(set);
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.pageMargin,
        GardenSpace.s12,
        tokens.pageMargin,
        GardenSpace.s20,
      ),
      child: ListView(
        controller: scrollController,
        children: [
          Text(session.routineNameSnapshot, style: tokens.titleStyle()),
          SizedBox(height: tokens.spacingSm),
          Text(
            '${formatJalali(session.startedAt)} • '
            '${Fa.fitnessDuration}: '
            '${formatRestSeconds(session.durationSeconds ?? 0)} • '
            '${Fa.fitnessVolume}: '
            '${gardenFaNum(session.volume.round())} '
            '${Fa.fitnessKg}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              height: 1.7,
            ),
          ),
          if (session.feedback != null) ...[
            SizedBox(height: tokens.spacingSm),
            Text(
              '${Fa.fitnessFeedbackQuestion} ${session.feedback!}',
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
            ),
          ],
          if (session.note != null && session.note!.isNotEmpty) ...[
            SizedBox(height: tokens.spacingSm),
            Text(
              session.note!,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
            ),
          ],
          SizedBox(height: tokens.spacingMd),
          if (grouped.isEmpty)
            const Text(Fa.fitnessNoSessions)
          else
            for (final entry in grouped.entries) ...[
              Text(
                entry.key,
                style: theme.textTheme.titleMedium?.copyWith(height: 1.6),
              ),
              SizedBox(height: tokens.spacingSm),
              for (final set in entry.value)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.spacingSm),
                  child: Text(
                    '${Fa.fitnessSetsLabel} '
                    '${gardenFaNum(set.setNumber)}: '
                    '${gardenFaNum(set.weightKg.round())} '
                    '${Fa.fitnessKg} × '
                    '${gardenFaNum(set.reps)} '
                    '${Fa.fitnessRepsShort}'
                    '${set.isWarmup ? ' (${Fa.fitnessWarmupSet})' : ''}',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.7),
                  ),
                ),
              SizedBox(height: tokens.spacingMd),
            ],
          GardenButton(
            label: Fa.fitnessDeleteSessionTitle,
            icon: GardenIcons.deleteOutlined,
            kind: GardenButtonKind.danger,
            expand: true,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
