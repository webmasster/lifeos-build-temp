import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/coach/coach_models.dart';
import '../../core/coach/specialists.dart';
import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_learning_coach.dart';
import '../../core/logic/task_logic.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/theme/garden_tokens.dart';
import '../tasks/tasks_controller.dart';
import 'coach_controller.dart';
import 'garden_presentation.dart';
import 'specialists_controller.dart';
import 'v6_lane_widgets.dart';

/// Specialist coaches section (inside the Coach tab): eight
/// rule-based («قانون‌محور») coaches. Each card lists its suggestions
/// with their evidence lines; a coach with no data says so honestly.
/// Living Garden presentation; logic unchanged.
class SpecialistsSection extends ConsumerWidget {
  const SpecialistsSection({super.key});

  static const Map<String, GardenIconData> _icons = {
    'time': GardenIcons.scheduleOutlined,
    'learning': GardenIcons.schoolOutlined,
    'fitness': GardenIcons.fitnessCenterOutlined,
    'calm': GardenIcons.selfImprovementOutlined,
    'business': GardenIcons.businessCenterOutlined,
    'technical': GardenIcons.codeOutlined,
    'language': GardenIcons.translateOutlined,
    'music': GardenIcons.musicNoteOutlined,
  };

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    CoachSuggestion suggestion,
  ) async {
    await ref
        .read(specialistsControllerProvider.notifier)
        .acceptSuggestion(suggestion);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ref.read(appStringsProvider).lcCoachAccepted)),
    );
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
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final async = ref.watch(specialistsControllerProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;

    return async.when(
      loading: () => const GardenSkeleton(rows: 3, hero: false),
      error: (e, _) => GardenEmptyState(
        title: s.lcLoadFailedTitle,
        message: s.loadError,
        actionLabel: s.lcRetry,
        onAction: () => ref.invalidate(specialistsControllerProvider),
      ),
      data: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: tokens.spacingSm,
              runSpacing: tokens.spacingSm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                GardenPillTag(
                  label: s.lcRuleBased,
                  icon: GardenIcons.ruleOutlined,
                ),
                Text(
                  s.lcCoachGeneralAdvice,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    height: 1.8,
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.cardGap),
            for (final result in state.results) ...[
              _CoachCard(
                result: result,
                onAccept: (s) => _accept(context, ref, s),
                onDismiss: (s) => ref
                    .read(specialistsControllerProvider.notifier)
                    .dismissSuggestion(s),
              ),
              SizedBox(height: tokens.cardGap),
            ],
          ],
        );
      },
    );
  }
}

class _CoachCard extends ConsumerWidget {
  const _CoachCard({
    required this.result,
    required this.onAccept,
    required this.onDismiss,
  });

  final SpecialistCoachResult result;
  final void Function(CoachSuggestion) onAccept;
  final void Function(CoachSuggestion) onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    final icon =
        SpecialistsSection._icons[result.coach.id] ?? GardenIcons.psychology;
    final count = result.suggestions.length;
    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: GardenSpace.s16,
          vertical: GardenSpace.s8,
        ),
        leading: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.successText.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: 48,
            height: 48,
            child: GardenIcon(icon, color: tokens.successText),
          ),
        ),
        title: Text(
          s.lcSpecialistTitle(result.coach.id),
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),
        ),
        subtitle: Text(
          s.lcSpecialistDescription(result.coach.id),
          style: textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.8,
          ),
        ),
        trailing: count > 0
            ? Semantics(
                label: s.lcSuggestionsValue(gardenFaNum(count, s)),
                child: ExcludeSemantics(
                  child: CircleAvatar(
                    radius: GardenSpace.s16,
                    backgroundColor: tokens.primary,
                    child: Text(
                      gardenFaNum(count, s),
                      style: tokens
                          .labelStyle(color: tokens.onPrimary)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              )
            : null,
        childrenPadding: EdgeInsets.fromLTRB(
          tokens.spacingLg,
          0,
          tokens.spacingLg,
          tokens.spacingLg,
        ),
        children: [
          if (!result.hasData)
            Text(
              s.lcSpecialistsNoData,
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            )
          else if (result.suggestions.isEmpty)
            Text(
              s.lcSpecialistsNoSuggestions,
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            )
          else
            for (final suggestion in result.suggestions)
              _SuggestionTile(
                suggestion: suggestion,
                onAccept: () => onAccept(suggestion),
                onDismiss: () => onDismiss(suggestion),
              ),
        ],
      ),
    );
  }
}

class _SuggestionTile extends ConsumerWidget {
  const _SuggestionTile({
    required this.suggestion,
    required this.onAccept,
    required this.onDismiss,
  });

  final CoachSuggestion suggestion;
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    return Padding(
      padding: const EdgeInsets.only(top: GardenSpace.s12),
      child: Container(
        padding: const EdgeInsets.all(GardenSpace.s16),
        decoration: BoxDecoration(
          // Sunken well nested in the glass card, concentric
          // radius (card radius − card padding).
          color: tokens.surfaceSunken,
          borderRadius: BorderRadius.circular(
            GardenRadius.concentric(tokens.radiusCard, tokens.spacingLg),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              suggestion.title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              suggestion.body,
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              '${s.coachEvidenceLabel}${suggestion.evidence}',
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Row(
              children: [
                Expanded(
                  child: V6QuietPillButton(
                    label: s.coachDismiss,
                    radius: GardenV6Tokens.radiusButton,
                    onPressed: onDismiss,
                  ),
                ),
                const SizedBox(width: GardenSpace.s16),
                Expanded(
                  child: BlackPillButton(
                    label: s.coachAccept,
                    radius: GardenV6Tokens.radiusButton,
                    onPressed: onAccept,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
