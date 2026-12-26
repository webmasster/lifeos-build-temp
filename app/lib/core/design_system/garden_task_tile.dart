import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings_remnants.dart';
import '../theme/garden_tokens.dart';
import 'garden_glass.dart';
import 'garden_internal.dart';
import 'garden_pressable.dart';
import 'garden_icons.dart';

/// Task row on glass with a circular check and leaf-growth feedback
/// (DESIGN_SYSTEM.md 7).
///
/// Swipe behaviour: dragging toward the inline end (start-to-end)
/// defers, dragging back (end-to-start) deletes. The tile itself
/// NEVER removes itself — [confirmDismiss] always returns false and
/// only invokes [onDefer]/[onDelete]; the caller owns list state and
/// the Undo affordance. A null callback disables that swipe
/// direction entirely, so an item can never be lost by swiping.
class GardenTaskTile extends StatelessWidget {
  const GardenTaskTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.completed,
    this.onToggle,
    this.onDefer,
    this.onDelete,
    this.semanticLabel,
    this.dismissibleKey,
  });

  final String title;
  final String? subtitle;
  final bool completed;

  /// Tapping the tile (or its check) toggles completion.
  final VoidCallback? onToggle;

  /// Swipe-to-defer intent. Caller shows Undo and updates the list.
  final VoidCallback? onDefer;

  /// Swipe-to-delete intent. Caller shows Undo and updates the list.
  final VoidCallback? onDelete;

  final String? semanticLabel;

  /// Stable key for the inner [Dismissible]. Pass the task id in
  /// lists; defaults to a title/subtitle-derived key.
  final Key? dismissibleKey;

  DismissDirection get _direction {
    if (onDefer != null && onDelete != null) {
      return DismissDirection.horizontal;
    }
    if (onDefer != null) return DismissDirection.startToEnd;
    if (onDelete != null) return DismissDirection.endToStart;
    return DismissDirection.none;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final duration = gardenMotion(context, tokens.motionBase);

    final tile = GardenGlassCard(
      onTap: onToggle == null
          ? null
          : () {
              gardenSuccessHaptic();
              onToggle!();
            },
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacingLg,
        vertical: tokens.spacingSm,
      ),
      child: Row(
        children: [
          GardenSuccessMark(completed: completed),
          SizedBox(width: tokens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedDefaultTextStyle(
                  duration: duration,
                  style: gardenBodyStyle(context, textTheme.bodyLarge).copyWith(
                    color: completed ? tokens.mutedText : tokens.onSurface,
                    fontWeight: FontWeight.w500,
                    height: 1.6,
                    decoration: completed
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: tokens.mutedText,
                  ),
                  child: Text(title),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: tokens.spacingXs),
                  Text(
                    subtitle!,
                    style: gardenBodyStyle(
                      context,
                      textTheme.bodySmall,
                    ).copyWith(color: tokens.mutedText, height: 1.6),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    final labelled = Semantics(
      container: true,
      button: onToggle != null,
      checked: completed,
      label:
          semanticLabel ??
          [
            title,
            if (subtitle != null) subtitle,
            completed
                ? gardenStringsOf(context).rmDone
                : gardenStringsOf(context).rmNotDone,
          ].join(gardenStringsOf(context).rmListJoiner),
      onTap: onToggle,
      child: ExcludeSemantics(child: tile),
    );

    if (_direction == DismissDirection.none) return labelled;

    return Dismissible(
      key: dismissibleKey ?? ValueKey('garden-task-$title-${subtitle ?? ''}'),
      direction: _direction,
      // The caller owns removal + Undo; the tile only reports intent
      // and always springs back, so nothing is ever lost here.
      confirmDismiss: (direction) async {
        HapticFeedback.mediumImpact();
        if (direction == DismissDirection.startToEnd) {
          onDefer?.call();
        } else {
          onDelete?.call();
        }
        return false;
      },
      background: _SwipeBackground(
        alignment: AlignmentDirectional.centerStart,
        color: tokens.info,
        foreground: tokens.forest950,
        icon: GardenIcons.scheduleRounded,
        label: gardenStringsOf(context).defer,
      ),
      secondaryBackground: _SwipeBackground(
        alignment: AlignmentDirectional.centerEnd,
        // v2 measured pair (cream on berry was under AA).
        color: tokens.errorContainer,
        foreground: tokens.onErrorContainer,
        icon: GardenIcons.deleteOutlineRounded,
        label: gardenStringsOf(context).delete,
      ),
      child: labelled,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.color,
    required this.foreground,
    required this.icon,
    required this.label,
  });

  final AlignmentDirectional alignment;
  final Color color;
  final Color foreground;
  final GardenIconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
      ),
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacingXl),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: GardenSpace.s40,
                  height: GardenSpace.s40,
                  child: GardenIcon(
                    icon,
                    size: GardenIcon.medium,
                    color: foreground,
                  ),
                ),
              ),
              SizedBox(width: tokens.spacingSm),
              Text(
                label,
                style: gardenBodyStyle(context, textTheme.labelLarge).copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
