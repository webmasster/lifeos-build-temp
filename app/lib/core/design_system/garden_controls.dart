import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings_remnants.dart';
import '../theme/garden_tokens.dart';
import 'garden_dock.dart';
import 'garden_internal.dart';
import 'garden_v6_tokens.dart';
import 'garden_liquid_glass.dart';
import 'garden_pressable.dart';
import 'garden_icons.dart';

/// v2 controls (DESIGN_SYSTEM.md 13.5), restyled to v3 Liquid
/// Glass: the button/chip/section/sheet/dialog/snackbar
/// vocabulary feature pages should compose instead of restyling
/// Material widgets per page. All targets >= 48dp, semantic
/// labels from the visible Persian text, spring press feedback
/// through [GardenPressable] (reduce-motion safe).

enum GardenButtonKind { primary, secondary, ghost, danger }

/// The one button. Primary = glassProminent (tinted gradient,
/// ONE per screen), secondary = neutral content glass, ghost =
/// text only, danger = error-container glass. [loading] swaps
/// the label for a spinner and blocks taps without changing
/// size. Alignment law: primary 56dp, every other kind 48dp
/// (pass [height] when paired in a row with a 56 primary so
/// same-row heights match exactly); radius 20 for short
/// buttons, full pill only when expanded wide.
class GardenButton extends StatelessWidget {
  const GardenButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = GardenButtonKind.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final GardenButtonKind kind;
  final GardenIconData? icon;
  final bool loading;

  /// Stretch to the parent width (form/sheet primary actions).
  final bool expand;

  /// Explicit height override for same-row pairing.
  final double? height;

  double get _height =>
      height ??
      (kind == GardenButtonKind.primary
          ? GardenV6Tokens.ctaHeight
          : GardenV6Tokens.secondaryHeight);

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final enabled = onPressed != null && !loading;
    final fg = switch (kind) {
      GardenButtonKind.primary => tokens.onPrimary,
      GardenButtonKind.secondary => tokens.onSurface,
      GardenButtonKind.ghost => tokens.primary,
      GardenButtonKind.danger => tokens.onErrorContainer,
    };
    final effectiveFg = enabled || loading ? fg : tokens.onDisabled;
    final radius = BorderRadius.circular(
      expand ? GardenV6Tokens.radiusCapsule : GardenV6Tokens.radiusButton,
    );

    final content = loading
        ? SizedBox(
            width: tokens.spacingXl,
            height: tokens.spacingXl,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: effectiveFg,
              semanticsLabel: gardenStringsOf(context).rmInProgress,
            ),
          )
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                GardenIcon(icon, size: GardenIcon.small, color: effectiveFg),
                SizedBox(width: tokens.spacingSm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: false,
                    applyHeightToLastDescent: false,
                  ),
                  style: tokens
                      .labelStyle(color: effectiveFg)
                      .copyWith(
                        fontSize: GardenType.body,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        leadingDistribution: TextLeadingDistribution.even,
                      ),
                ),
              ),
            ],
          );

    // Fixed law height (56 primary / 48 other), 20dp side
    // padding, label optically centred on both axes.
    final padded = ConstrainedBox(
      constraints: BoxConstraints(minWidth: 64, minHeight: _height),
      child: SizedBox(
        height: _height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Center(widthFactor: expand ? null : 1, child: content),
        ),
      ),
    );

    // v3 material per kind. Disabled (not loading) goes quiet on
    // the measured disabled pair; loading keeps active colours.
    final Widget surface;
    if (!enabled && !loading) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.disabledFill,
          borderRadius: radius,
        ),
        child: padded,
      );
    } else {
      surface = switch (kind) {
        GardenButtonKind.primary => GardenLiquidSurface(
          level: GardenMaterialLevel.prominent,
          radius: radius,
          child: padded,
        ),
        GardenButtonKind.secondary => GardenLiquidSurface(
          level: GardenMaterialLevel.content,
          radius: radius,
          shadowLevel: 1,
          child: padded,
        ),
        GardenButtonKind.ghost => padded,
        GardenButtonKind.danger => GardenLiquidSurface(
          level: GardenMaterialLevel.prominent,
          radius: radius,
          tint: tokens.errorContainer,
          child: padded,
        ),
      };
    }

    final button = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: loading ? gardenStringsOf(context).rmInProgress : label,
      onTap: enabled ? onPressed : null,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled
                ? () {
                    HapticFeedback.selectionClick();
                    onPressed!();
                  }
                : null,
            borderRadius: radius,
            splashColor: tokens.primary.withValues(alpha: 0.10),
            highlightColor: Colors.transparent,
            focusColor: tokens.focusRing.withValues(alpha: 0.16),
            child: surface,
          ),
        ),
      ),
    );
    final wrapped = GardenPressable(enabled: enabled, child: button);
    return expand ? SizedBox(width: double.infinity, child: wrapped) : wrapped;
  }
}

/// Selectable chip, alignment law: visual height fixed at
/// 40dp for every chip (selected or not, icon or not — v6
/// filter chips «همه»/«پروژه‌ها» rendered at different heights),
/// 48dp touch box, radius 20, 16dp side padding. Selected =
/// glassProminent; unselected = neutral content glass, muted
/// label (v3 tint discipline: only the selected chip is tinted).
class GardenChip extends StatelessWidget {
  const GardenChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final GardenIconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final duration = gardenMotion(context, GardenMotion.fast);
    return GardenPressable(
      enabled: onSelected != null,
      child: Semantics(
        container: true,
        button: true,
        selected: selected,
        label: label,
        onTap: onSelected == null ? null : () => onSelected!(!selected),
        child: ExcludeSemantics(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onSelected == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onSelected!(!selected);
                    },
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusButton),
              splashColor: tokens.primary.withValues(alpha: 0.1),
              highlightColor: Colors.transparent,
              focusColor: tokens.focusRing.withValues(alpha: 0.16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: kGardenMinTouchTarget,
                  minWidth: kGardenMinTouchTarget,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: GardenMotion.enter,
                    height: GardenV6Tokens.chipHeight,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: selected
                            ? [
                                tokens.glassProminentTop,
                                tokens.glassProminentBottom,
                              ]
                            : [
                                tokens.contentGlassTop,
                                tokens.contentGlassBottom,
                              ],
                      ),
                      borderRadius: BorderRadius.circular(
                        GardenV6Tokens.radiusButton,
                      ),
                      // No hairline border (owner hard rule).
                      boxShadow: selected
                          ? tokens.glow(tokens.primary, alpha: 0.28)
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          GardenIcon(
                            icon,
                            size: GardenIcon.small,
                            color: selected
                                ? tokens.onPrimary
                                : tokens.mutedText,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: const TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                            applyHeightToLastDescent: false,
                          ),
                          style:
                              gardenBodyStyle(
                                context,
                                Theme.of(context).textTheme.labelMedium,
                              ).copyWith(
                                color: selected
                                    ? tokens.onPrimary
                                    : tokens.mutedText,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 14,
                                height: 1.25,
                                leadingDistribution:
                                    TextLeadingDistribution.even,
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
      ),
    );
  }
}

/// Section header: title (Pinar bold 17), optional warm subtitle,
/// optional trailing action («مشاهده همه»). Rhythm: [sectionGap]
/// above (caller's job), [sectionHeaderGap] below.
class GardenSectionHeader extends StatelessWidget {
  const GardenSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    // Alignment law: title block and trailing action share one
    // centre line; 12dp real separation between them.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: tokens.subtitleStyle()),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: tokens.bodySmallStyle(color: tokens.mutedText),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(width: 12),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: tokens.primary,
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.symmetric(horizontal: tokens.spacingSm),
              textStyle: gardenBodyStyle(
                context,
                Theme.of(context).textTheme.labelMedium,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            child: Text(actionLabel!),
          ),
        ],
      ],
    );
  }
}

/// Icon button; [filled] sits on a content-glass disc (v3).
/// 48dp target, tooltip = semantic label (pass warm Persian,
/// e.g. «بستن»).
class GardenIconButton extends StatelessWidget {
  const GardenIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.filled = false,
  });

  final GardenIconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final button = IconButton(
      tooltip: semanticLabel,
      onPressed: onPressed,
      icon: GardenIcon(icon, size: GardenIcon.medium),
      style: IconButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: tokens.onSurface,
        disabledForegroundColor: tokens.onDisabled,
        minimumSize: const Size(kGardenMinTouchTarget, kGardenMinTouchTarget),
        shape: const CircleBorder(),
      ),
    );
    // Alignment law: 48 touch box, 40 visual disc centred in it.
    return GardenPressable(
      enabled: onPressed != null,
      child: filled
          ? Stack(
              alignment: Alignment.center,
              children: [
                GardenLiquidSurface(
                  level: GardenMaterialLevel.content,
                  radius: BorderRadius.circular(tokens.radiusCapsule),
                  shadowLevel: 1,
                  child: const SizedBox.square(
                    dimension: GardenV6Tokens.iconButtonVisual,
                  ),
                ),
                button,
              ],
            )
          : button,
    );
  }
}

/// Garden bottom sheet (v3): chrome glass with live blur — this
/// spends the second of the two BackdropFilters allowed per
/// screen (dock + sheet). Chrome fill keeps onSurface/mutedText
/// AA over any content; do not put faintText directly on it.
/// Drag handle, title row with a 48dp close button, scrollable
/// content, safe-area aware. Performance mode /
/// reduce-transparency renders it opaque automatically.
/// Returns the value passed to `Navigator.pop`.
Future<T?> showGardenSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  String? closeLabel,
  bool liveBlur = true,
}) {
  final tokens = context.garden;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: tokens.scrim,
    builder: (sheetContext) {
      final sheetTokens = sheetContext.garden;
      return GardenLiquidSurface(
        level: GardenMaterialLevel.chrome,
        liveBlur: liveBlur,
        blurSigma: sheetTokens.blurSheet,
        radius: BorderRadius.vertical(
          top: Radius.circular(sheetTokens.radiusSheet),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              sheetTokens.pageMargin,
              sheetTokens.spacingSm,
              sheetTokens.pageMargin,
              sheetTokens.spacingXl +
                  MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle on the glass (40x4 capsule).
                Center(
                  child: Container(
                    width: GardenSpace.s40,
                    height: GardenSpace.s4,
                    decoration: BoxDecoration(
                      color: sheetTokens.mutedText.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(
                        sheetTokens.radiusCapsule,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: sheetTokens.spacingMd),
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: sheetTokens.titleStyle()),
                    ),
                    GardenIconButton(
                      icon: GardenIcons.closeRounded,
                      semanticLabel:
                          closeLabel ?? gardenStringsOf(context).close,
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                SizedBox(height: sheetTokens.spacingMd),
                Flexible(child: SingleChildScrollView(child: child)),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Garden dialog (v3): chrome glass that materializes (scale +
/// fade) instead of plain-fading, title + warm body + actions.
/// Spends the second live blur (dock + dialog); a dialog opened
/// over a sheet must pass `liveBlur: false` to stay in budget.
/// Destructive confirmations pass a danger [GardenButton] as the
/// last action; bulk/irreversible only (single deletes use Undo).
Future<T?> showGardenDialog<T>(
  BuildContext context, {
  required String title,
  required String message,
  required List<Widget> actions,
  bool liveBlur = true,
}) {
  final tokens = context.garden;
  return showGeneralDialog<T>(
    context: context,
    barrierColor: tokens.scrim,
    barrierDismissible: true,
    barrierLabel: gardenStringsOf(context).close,
    transitionDuration: GardenMotion.materialize,
    transitionBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: GardenMotion.enter,
        reverseCurve: GardenMotion.exit,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
    pageBuilder: (dialogContext, animation, secondary) {
      final dialogTokens = dialogContext.garden;
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: dialogTokens.pageMargin),
          child: GardenLiquidSurface(
            level: GardenMaterialLevel.chrome,
            liveBlur: liveBlur,
            radius: BorderRadius.circular(dialogTokens.radiusSheet),
            padding: EdgeInsets.all(dialogTokens.spacingXl),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: dialogTokens.titleStyle()),
                  SizedBox(height: dialogTokens.spacingMd),
                  Text(message, style: dialogTokens.bodyStyle()),
                  SizedBox(height: dialogTokens.spacingXl),
                  Wrap(
                    alignment: WrapAlignment.end,
                    // Same-row law: actions share one centre
                    // line with 12dp separation.
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 12,
                    children: actions,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

enum GardenSnackKind { success, info, warning, error }

/// Floating garden snackbar above the dock: icon disc + message +
/// optional action. For deletes with Undo use
/// `showGardenUndoSnackBar` (garden_undo_snackbar.dart) instead.
void showGardenSnackBar(
  BuildContext context, {
  required String message,
  GardenSnackKind kind = GardenSnackKind.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final tokens = context.garden;
  // Icon sits on its measured container pair — a bare *Text tint
  // on the inverse snackbar bar was under AA in light mode.
  final (icon, disc, onDisc) = switch (kind) {
    GardenSnackKind.success => (
      GardenIcons.checkCircleRounded,
      tokens.successContainer,
      tokens.onSuccessContainer,
    ),
    GardenSnackKind.info => (
      GardenIcons.infoRounded,
      tokens.infoContainer,
      tokens.onInfoContainer,
    ),
    GardenSnackKind.warning => (
      GardenIcons.warningRounded,
      tokens.warningContainer,
      tokens.onWarningContainer,
    ),
    GardenSnackKind.error => (
      GardenIcons.errorRounded,
      tokens.errorContainer,
      tokens.onErrorContainer,
    ),
  };
  final fg = tokens.isDark ? tokens.forest950 : tokens.cream;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        margin: gardenSnackBarMargin(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusCard),
        ),
        content: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: disc, shape: BoxShape.circle),
              child: SizedBox(
                width: GardenSpace.s32,
                height: GardenSpace.s32,
                child: GardenIcon(icon, size: GardenIcon.small, color: onDisc),
              ),
            ),
            SizedBox(width: tokens.spacingMd),
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: fg,
                onPressed: onAction ?? () {},
              ),
      ),
    );
}
