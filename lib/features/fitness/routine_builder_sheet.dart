import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/fitness/fitness_logic.dart';
import '../../core/fitness/seed_exercises.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'fitness_controller.dart';
import 'fitness_repository.dart';

/// One exercise picked in the builder, with its set/rep/rest plan.
class _PickedItem {
  _PickedItem({required this.exercise, required this.restSeconds});

  final Exercise exercise;
  int sets = 3;
  int minReps = 8;
  int maxReps = 12;
  int restSeconds;

  SeedRoutineItem toSeedItem() =>
      SeedRoutineItem(exercise.id, sets, minReps, maxReps, restSeconds);
}

/// Bottom sheet for building a new user routine: name, level,
/// days/week, session A/B, exercise picker, per-item set/rep/rest.
class RoutineBuilderSheet extends ConsumerStatefulWidget {
  const RoutineBuilderSheet({super.key});

  @override
  ConsumerState<RoutineBuilderSheet> createState() =>
      _RoutineBuilderSheetState();
}

class _RoutineBuilderSheetState extends ConsumerState<RoutineBuilderSheet> {
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  String _level = fitnessLevels.first;
  int _daysPerWeek = 3;
  String _session = Fa.fitnessSessionA;
  String _query = '';
  final Map<String, List<_PickedItem>> _picked = {
    Fa.fitnessSessionA: [],
    Fa.fitnessSessionB: [],
  };
  bool _saving = false;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  int get _totalPicked =>
      _picked.values.fold(0, (sum, list) => sum + list.length);

  Future<void> _save() async {
    final name = _nameController.text.trim();
    setState(() => _nameError = name.isEmpty ? Fa.nameEmptyError : null);
    if (name.isEmpty || _totalPicked == 0) return;
    final sessions = <String, List<SeedRoutineItem>>{};
    for (final entry in _picked.entries) {
      if (entry.value.isEmpty) continue;
      sessions[entry.key] = entry.value
          .map((item) => item.toSeedItem())
          .toList();
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(fitnessControllerProvider.notifier)
          .createRoutine(
            name: name,
            level: _level,
            daysPerWeek: _daysPerWeek,
            sessions: sessions,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(Fa.fitnessRoutineSaved)));
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _stepper({
    required String label,
    required int value,
    required int min,
    required int max,
    required void Function(int value) onChanged,
  }) {
    final tokens = context.garden;
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        IconButton(
          icon: const GardenIcon(GardenIcons.removeCircleOutline),
          tooltip: 'کمتر',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: value > min
              ? () => setState(() => onChanged(value - 1))
              : null,
        ),
        SizedBox(
          width: GardenSpace.s48,
          child: Semantics(
            label: '$label: ${gardenFaNum(value)}',
            child: ExcludeSemantics(
              child: Text(
                gardenFaNum(value),
                textAlign: TextAlign.center,
                style: tokens.subtitleStyle(),
              ),
            ),
          ),
        ),
        IconButton(
          icon: const GardenIcon(GardenIcons.addCircleOutline),
          tooltip: 'بیشتر',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: value < max
              ? () => setState(() => onChanged(value + 1))
              : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => Padding(
        padding: EdgeInsets.only(
          left: tokens.pageMargin,
          right: tokens.pageMargin,
          top: tokens.spacingLg,
          bottom: MediaQuery.of(context).viewInsets.bottom + tokens.spacingLg,
        ),
        child: ListView(
          controller: scrollController,
          children: [
            const GardenPillTag(
              label: 'روتین تازه',
              icon: GardenIcons.calendarViewWeekOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(Fa.fitnessNewRoutine, style: tokens.titleStyle()),
            SizedBox(height: tokens.spacingLg),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: Fa.fitnessRoutineNameLabel,
                hintText: Fa.fitnessRoutineNameHint,
                errorText: _nameError,
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            SizedBox(height: tokens.spacingLg),
            DropdownButtonFormField<String>(
              initialValue: _level,
              decoration: const InputDecoration(
                labelText: Fa.fitnessLevelLabel,
              ),
              items: [
                for (final level in fitnessLevels)
                  DropdownMenuItem(value: level, child: Text(level)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _level = value);
              },
            ),
            SizedBox(height: tokens.spacingSm),
            _stepper(
              label: 'روز در هفته',
              value: _daysPerWeek,
              min: 1,
              max: 7,
              onChanged: (value) => _daysPerWeek = value,
            ),
            SizedBox(height: tokens.spacingSm),
            SegmentedPillToggle<String>(
              values: const [Fa.fitnessSessionA, Fa.fitnessSessionB],
              labels: const [Fa.fitnessSessionA, Fa.fitnessSessionB],
              selected: _session,
              onChanged: (value) {
                setState(() => _session = value);
              },
            ),
            SizedBox(height: tokens.spacingLg),
            Text(
              '${Fa.fitnessSessionA} / ${Fa.fitnessSessionB} — '
              '${gardenFaNum(_totalPicked)} '
              'حرکت انتخاب‌شده',
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.7,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            for (final sessionTitle in [Fa.fitnessSessionA, Fa.fitnessSessionB])
              for (final item in _picked[sessionTitle]!)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.cardGap),
                  child: GardenGlassSection(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '$sessionTitle • ${item.exercise.nameFa}',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            IconButton(
                              icon: const GardenIcon(
                                GardenIcons.deleteOutlined,
                              ),
                              tooltip: Fa.delete,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: () {
                                // Draft-only removal (nothing saved
                                // yet): Undo puts the exact item,
                                // with its set/rep plan, back at
                                // the same position.
                                final list = _picked[sessionTitle]!;
                                final index = list.indexOf(item);
                                setState(() => list.remove(item));
                                showGardenUndoSnackBar(
                                  context,
                                  message: '«${item.exercise.nameFa}» حذف شد.',
                                  onUndo: () async {
                                    if (!mounted) return;
                                    setState(() {
                                      final at = index.clamp(0, list.length);
                                      list.insert(at, item);
                                    });
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                        _stepper(
                          label: Fa.fitnessSetsLabel,
                          value: item.sets,
                          min: 1,
                          max: 6,
                          onChanged: (value) => item.sets = value,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _stepper(
                                label: 'حداقل ${Fa.fitnessRepsShort}',
                                value: item.minReps,
                                min: 1,
                                max: 30,
                                onChanged: (value) {
                                  item.minReps = value;
                                  if (item.maxReps < value) {
                                    item.maxReps = value;
                                  }
                                },
                              ),
                            ),
                            Expanded(
                              child: _stepper(
                                label: 'حداکثر ${Fa.fitnessRepsShort}',
                                value: item.maxReps,
                                min: 1,
                                max: 30,
                                onChanged: (value) {
                                  item.maxReps = value;
                                  if (item.minReps > value) {
                                    item.minReps = value;
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        _stepper(
                          label:
                              '${Fa.fitnessRestShort} (${Fa.fitnessSecondsShort})',
                          value: item.restSeconds,
                          min: 15,
                          max: 300,
                          onChanged: (value) => item.restSeconds = value,
                        ),
                      ],
                    ),
                  ),
                ),
            if (_totalPicked == 0)
              Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spacingLg),
                child: Text(
                  Fa.fitnessNoRoutineItems,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.mutedText,
                    height: 1.8,
                  ),
                ),
              ),
            SizedBox(height: tokens.sectionGap),
            const GardenSectionHeader(
              title: Fa.fitnessAddExercise,
              icon: GardenIcons.fitnessCenterOutlined,
            ),
            SizedBox(height: tokens.sectionHeaderGap),
            TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: Fa.fitnessSearchHint,
                prefixIcon: GardenIcon(GardenIcons.searchOutlined),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            SizedBox(height: tokens.spacingSm),
            FutureBuilder<List<Exercise>>(
              future: _query.trim().isEmpty
                  ? ref.read(fitnessControllerProvider.notifier).listExercises()
                  : ref
                        .read(fitnessControllerProvider.notifier)
                        .searchExercises(_query),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const GardenSkeleton(rows: 2, hero: false);
                }
                if (snapshot.hasError) {
                  return const Text(Fa.loadError);
                }
                final exercises = snapshot.data ?? const <Exercise>[];
                if (exercises.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: GardenSpace.s16),
                    child: Text(Fa.fitnessNoExercises),
                  );
                }
                return Column(
                  children: [
                    for (final exercise in exercises)
                      Padding(
                        padding: EdgeInsets.only(bottom: tokens.cardGap),
                        child: GardenGlassSection(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            minTileHeight: 56,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: GardenSpace.s16,
                              vertical: GardenSpace.s8,
                            ),
                            title: Text(exercise.nameFa),
                            subtitle: Text(
                              '${exercise.muscle} • ${exercise.equipment} • '
                              '${exercise.level}',
                            ),
                            trailing: IconButton(
                              icon: const GardenIcon(
                                GardenIcons.addCircleOutlined,
                              ),
                              tooltip: Fa.fitnessAddExercise,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: () {
                                setState(() {
                                  _picked[_session]!.add(
                                    _PickedItem(
                                      exercise: exercise,
                                      restSeconds: exercise.defaultRest,
                                    ),
                                  );
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: GardenSpace.s24),
            GardenButton(
              label: _saving ? 'در حال ذخیره…' : Fa.save,
              icon: GardenIcons.checkRounded,
              loading: _saving,
              expand: true,
              onPressed: (_saving || _totalPicked == 0) ? null : _save,
            ),
            SizedBox(height: tokens.spacingLg),
          ],
        ),
      ),
    );
  }
}
