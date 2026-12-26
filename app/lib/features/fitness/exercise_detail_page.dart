import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_exercises_a.dart';
import '../../core/l10n/strings_exercises_b.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'fitness_controller.dart';
import 'fitness_repository.dart';

/// Detail page for one exercise: execution steps, form tips, common
/// mistakes, and the best estimated 1RM when one was ever logged.
/// No start button — there is nowhere for it to go yet.
/// Living Garden presentation; logic unchanged.
class ExerciseDetailPage extends ConsumerStatefulWidget {
  const ExerciseDetailPage({super.key, required this.exercise});

  final Exercise exercise;

  @override
  ConsumerState<ExerciseDetailPage> createState() => _ExerciseDetailPageState();
}

class _ExerciseDetailPageState extends ConsumerState<ExerciseDetailPage> {
  late final Future<double?> _bestOneRm;

  @override
  void initState() {
    super.initState();
    _bestOneRm = ref
        .read(fitnessControllerProvider.notifier)
        .bestOneRm(widget.exercise.id);
  }

  Widget _sectionTitle(
    BuildContext context,
    GardenIconData icon,
    String title,
  ) {
    return GardenSectionHeader(title: title, icon: icon);
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final tokens = context.garden;
    final exercise = widget.exercise;
    final language = str.language;
    // Arabic names for ex-051..ex-100 live in strings_exercises_b;
    // localizedExerciseName covers fa/ar (ex-001..ex-050)/nameEn.
    final displayName =
        (language == AppLanguage.ar ? exerciseNamesArB[exercise.id] : null) ??
        localizedExerciseName(
          language,
          exercise.nameFa,
          exercise.nameEn ?? exercise.nameFa,
          id: exercise.id,
        );
    // Localized coaching text; fa (and unknown ids) fall back to
    // the seed Persian lists on the exercise itself.
    final textA = exerciseTextA(exercise.id, language);
    final textB = exerciseTextB(exercise.id, language);
    final steps = textA?.steps ?? textB?.steps ?? exercise.steps;
    final formTips = textA?.formTips ?? textB?.formTips ?? exercise.formTips;
    final commonMistakes =
        textA?.commonMistakes ??
        textB?.commonMistakes ??
        exercise.commonMistakes;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(displayName),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: tokens.onBackground,
      ),
      body: GardenPageBackground(
        child: ListView(
          padding: tokens.pagePadding,
          children: [
            GardenGlassSection(
              elevation: GardenGlassElevation.raised,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: tokens.headlineStyle().copyWith(height: 1.75),
                  ),
                  if (exercise.nameEn != null &&
                      exercise.nameEn != displayName) ...[
                    SizedBox(height: tokens.spacingXs),
                    Text(
                      exercise.nameEn!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.mutedText,
                        height: 1.6,
                      ),
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                    ),
                  ],
                  SizedBox(height: tokens.spacingMd),
                  Wrap(
                    spacing: tokens.spacingSm,
                    runSpacing: tokens.spacingSm,
                    children: [
                      GardenPillTag(
                        label: localizedMuscle(language, exercise.muscle),
                        color: tokens.successText,
                      ),
                      GardenPillTag(
                        label: localizedEquipment(language, exercise.equipment),
                        color: tokens.infoText,
                      ),
                      GardenPillTag(
                        label: localizedLevel(language, exercise.level),
                        color: tokens.warningText,
                      ),
                      GardenPillTag(
                        label: localizedExerciseType(language, exercise.type),
                        color: tokens.successText,
                      ),
                    ],
                  ),
                  FutureBuilder<double?>(
                    future: _bestOneRm,
                    builder: (context, snapshot) {
                      final value = snapshot.data;
                      if (value == null) return const SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.only(top: tokens.spacingMd),
                        child: Row(
                          children: [
                            GardenIcon(
                              GardenIcons.emojiEventsOutlined,
                              color: tokens.warningText,
                            ),
                            SizedBox(width: tokens.spacingSm),
                            Expanded(
                              child: Text(
                                '${str.ffFitnessOneRm}: '
                                '${str.ffNum(value.round())} '
                                '${str.ffFitnessKg}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: tokens.warningText,
                                  fontWeight: FontWeight.w700,
                                  height: 1.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.cardGap),
            // Muscle diagram: honest placeholder, no asset, no image,
            // no video — the diagram itself is out of scope.
            GardenGlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    context,
                    GardenIcons.accessibilityNewOutlined,
                    str.ffMuscleDiagram(
                      localizedMuscle(language, exercise.muscle),
                    ),
                  ),
                  if (exercise.secondaryMuscles.isNotEmpty) ...[
                    SizedBox(height: tokens.spacingSm),
                    Text(
                      str.ffSecondaryMuscles(
                        exercise.secondaryMuscles
                            .map((m) => localizedMuscle(language, m))
                            .join(str.ffListJoin),
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: tokens.mutedText,
                        height: 1.8,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: tokens.cardGap),
            GardenGlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    context,
                    GardenIcons.formatListNumberedOutlined,
                    str.ffFitnessStepsTitle,
                  ),
                  SizedBox(height: tokens.spacingMd),
                  for (var i = 0; i < steps.length; i++)
                    Padding(
                      padding: EdgeInsets.only(bottom: tokens.spacingSm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: tokens.successText.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: SizedBox(
                              width: 32,
                              height: 32,
                              child: Center(
                                child: Text(
                                  str.ffNum(i + 1),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: tokens.successText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: GardenSpace.s12),
                          Expanded(
                            child: Text(
                              steps[i],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: tokens.cardGap),
            GardenGlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    context,
                    GardenIcons.tipsAndUpdatesOutlined,
                    str.ffFitnessFormTipsTitle,
                  ),
                  SizedBox(height: tokens.spacingMd),
                  for (final tip in formTips) _Bullet(text: tip),
                ],
              ),
            ),
            SizedBox(height: tokens.cardGap),
            GardenGlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    context,
                    GardenIcons.warningAmberOutlined,
                    str.ffFitnessMistakesTitle,
                  ),
                  SizedBox(height: tokens.spacingMd),
                  for (final mistake in commonMistakes) _Bullet(text: mistake),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacingSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: GardenSpace.s8),
            child: GardenIcon(
              GardenIcons.circle,
              size: GardenSpace.s8,
              color: tokens.successText,
            ),
          ),
          const SizedBox(width: GardenSpace.s12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
          ),
        ],
      ),
    );
  }
}
