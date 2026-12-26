import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_locale.dart';
import '../l10n/strings_remnants.dart';
import '../theme/garden_effects.dart';
import '../theme/garden_tokens.dart';
import 'garden_animated_icon.dart';
import 'garden_internal.dart';
import 'garden_liquid_glass.dart';
import 'garden_pressable.dart';
import 'garden_icons.dart';
import 'garden_v6_tokens.dart';

/// Height of the dock capsule itself (without its outer margins or
/// the gesture-bar inset). v6 «Iconly style»: icon-only tabs, so
/// the capsule is a fixed 64dp (48dp target + 8dp padding each
/// side) and the big circular quick-add matches it exactly; text
/// scale no longer drives dock height because there is no label.
double gardenDockCapsuleHeight(BuildContext context) =>
    GardenV6Tokens.dockHeight;

/// Bottom clearance the floating dock overlay needs: capsule +
/// its bottom margin + the raw gesture-bar inset + one breathing
/// step, so the last scrollable row can rest fully above the
/// capsule while content still scrolls underneath it. With the
/// focus mini-player visible its capsule and gap are included.
///
/// Reads `viewPadding` (the raw system inset), never `padding`:
/// the shell republishes this clearance AS `MediaQuery.padding.
/// bottom` for page content, and reading that back here would
/// double-count. On wide (desktop sidebar) layouts there is no
/// dock, so this returns one spacing step — the resting margin
/// snackbars/FABs want there anyway.
double gardenDockClearance(
  BuildContext context, {
  bool miniPlayerVisible = false,
}) {
  final tokens = context.garden;
  if (MediaQuery.sizeOf(context).width >= 800) return tokens.spacingLg;
  var clearance =
      gardenDockCapsuleHeight(context) +
      tokens.spacingMd + // dock bottom margin
      MediaQuery.viewPaddingOf(context).bottom +
      tokens.spacingMd; // breathing room above the capsule
  if (miniPlayerVisible) {
    // Mini-player capsule: 48dp button + vertical padding, plus
    // the gap it keeps above the dock.
    clearance += kGardenMinTouchTarget + tokens.spacingSm * 3;
  }
  return clearance;
}

/// Margin for a floating SnackBar on a shell page: standard 16dp
/// sides, bottom lifted clear of the dock overlay.
EdgeInsets gardenSnackBarMargin(BuildContext context) =>
    EdgeInsets.fromLTRB(16, 16, 16, gardenDockClearance(context));

/// Extra bottom padding for a page FAB so it floats above the
/// dock overlay instead of behind it. The Scaffold already adds
/// its 16dp FAB margin, so this is the clearance minus that
/// margin (never negative on desktop, where clearance is small).
double gardenFabBottomPadding(BuildContext context) {
  final extra = MediaQuery.paddingOf(context).bottom - 16;
  return extra > 0 ? extra : 0;
}

/// One destination in [GardenFloatingDock].
class GardenFloatingDockItem {
  const GardenFloatingDockItem({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.badgeCount = 0,
    this.badgeLabel,
  });

  final GardenIconData icon;

  /// Filled variant shown while selected; defaults to [icon].
  final GardenIconData? selectedIcon;
  final String label;

  /// Count badge (thirsty plants on باغ, today's open tasks on
  /// برنامه). 0 hides it. v6: red count pill like the reference
  /// dock; the spoken [badgeLabel] carries the meaning, so the
  /// colour is never the only signal.
  final int badgeCount;

  /// Spoken form of the badge, e.g. «۲ گیاه تشنه».
  final String? badgeLabel;
}

/// Floating icon-only dock, v6 «Iconly style» (owner references
/// 2026-12-13): a white (deep-charcoal in dark) pill floating
/// OVER the content — content scrolls underneath it, the owner
/// rule from v3/v5 is preserved — with filled-black active /
/// grey outline inactive glyphs that morph with a fluid squash
/// on switch ([AnimatedGardenIcon], moment dock), red count
/// badges that pop on change, an optional avatar slot, and a
/// BIG black circular quick-add button at the end (cream
/// inversion in dark).
///
/// Navigation stays the caller's: [onSelected] for tabs,
/// [onQuickAdd] for the + button (coordinator wires it to the
/// quick-add flow), [onAvatarTap] for the avatar. Without
/// [onQuickAdd]/[avatar] the dock is exactly the v5 call shape,
/// so existing call sites compile unchanged.
///
/// Blur budget: this is still the one resting live-blur layer.
/// The pill is near-solid (94%) so glyph contrast holds over any
/// content; [liveBlur] is gated by
/// `GardenEffects.liveBlurEnabled`, and performance mode /
/// reduce-transparency renders it fully opaque, same layout.
class GardenFloatingDock extends StatelessWidget {
  const GardenFloatingDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.liveBlur = true,
    this.onQuickAdd,
    this.quickAddLabel,
    this.avatar,
    this.onAvatarTap,
    this.avatarLabel,
  }) : assert(items.length >= 2, 'Dock needs at least two items'),
       assert(
         selectedIndex >= 0 && selectedIndex < items.length,
         'selectedIndex out of range',
       );

  final List<GardenFloatingDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool liveBlur;

  /// Big circular + at the end of the dock. Null hides it.
  final VoidCallback? onQuickAdd;

  /// Semantic label; null uses the localized quick-add label.
  final String? quickAddLabel;

  /// Optional avatar slot before the quick-add (48dp circle;
  /// caller supplies the image/initials widget).
  final Widget? avatar;
  final VoidCallback? onAvatarTap;

  /// Semantic label; null uses the localized my-account label.
  final String? avatarLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final effects = GardenEffects.of(context);
    final radius = BorderRadius.circular(GardenV6Tokens.radiusCapsule);
    final blur = liveBlur && effects.liveBlurEnabled;

    Widget capsule = Container(
      height: GardenV6Tokens.dockHeight,
      decoration: BoxDecoration(
        color: v6.dock.withValues(alpha: blur ? 0.94 : 1),
        borderRadius: radius,
        // Dark: cream hairline + deep shadow so the capsule
        // separates from the charcoal page (light: no border).
        border: Border.all(color: v6.dockBorder, width: 1),
        boxShadow: v6.dockShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _DockTab(
                  item: items[i],
                  selected: i == selectedIndex,
                  onTap: () {
                    if (i != selectedIndex) {
                      HapticFeedback.selectionClick();
                    }
                    onSelected(i);
                  },
                ),
              ),
          ],
        ),
      ),
    );
    if (blur) {
      capsule = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: tokens.blurDock,
            sigmaY: tokens.blurDock,
          ),
          child: capsule,
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        // Alignment law: dock edges align with the page/card
        // inset (20) on both sides; 12 gap to the big +.
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Row(
          children: [
            Expanded(child: capsule),
            if (avatar != null) ...[
              const SizedBox(width: 12),
              _DockAvatar(
                avatar: avatar!,
                label: avatarLabel ?? gardenStringsOf(context).rmMyAccount,
                onTap: onAvatarTap,
              ),
            ],
            if (onQuickAdd != null) ...[
              const SizedBox(width: 12),
              _QuickAddButton(
                label:
                    quickAddLabel ?? gardenStringsOf(context).rmQuickAddLabel,
                onTap: onQuickAdd!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The big black circular quick-add at the dock's end.
class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return GardenPressable(
      pressedScale: 0.94,
      child: Semantics(
        container: true,
        button: true,
        label: label,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Container(
            width: GardenV6Tokens.quickAddSize,
            height: GardenV6Tokens.quickAddSize,
            decoration: BoxDecoration(
              color: v6.cta,
              shape: BoxShape.circle,
              boxShadow: v6.dockShadow,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
                customBorder: const CircleBorder(),
                splashColor: v6.onCta.withValues(alpha: 0.14),
                highlightColor: Colors.transparent,
                child: Center(
                  child: GardenIcon(
                    GardenIcons.add,
                    size: GardenIcon.large,
                    color: v6.onCta,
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

class _DockAvatar extends StatelessWidget {
  const _DockAvatar({required this.avatar, required this.label, this.onTap});

  final Widget avatar;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return GardenPressable(
      enabled: onTap != null,
      child: Semantics(
        container: true,
        button: onTap != null,
        label: label,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Container(
            width: kGardenMinTouchTarget,
            height: kGardenMinTouchTarget,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: v6.tileGround,
              boxShadow: v6.softShadow,
            ),
            child: ClipOval(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  customBorder: const CircleBorder(),
                  child: avatar,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  const _DockTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GardenFloatingDockItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return GardenPressable(
      child: Semantics(
        container: true,
        button: true,
        selected: selected,
        label: item.badgeCount > 0 && item.badgeLabel != null
            ? '${item.label}${gardenStringsOf(context).rmListJoiner}'
                  '${item.badgeLabel}'
            : item.label,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
              splashColor: v6.onCard.withValues(alpha: 0.06),
              highlightColor: Colors.transparent,
              focusColor: v6.onCard.withValues(alpha: 0.10),
              child: SizedBox(
                height: kGardenMinTouchTarget,
                child: Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // v6: filled-black active / grey outline
                      // inactive, morphing with a fluid squash.
                      AnimatedGardenIcon(
                        icon: item.icon,
                        filledIcon: item.selectedIcon ?? item.icon,
                        active: selected,
                        moment: GardenIconMoment.dock,
                        size: 26,
                        color: v6.dockInactive,
                        activeColor: v6.dockActive,
                      ),
                      if (item.badgeCount > 0)
                        PositionedDirectional(
                          // Clear of the glyph: sits at the icon's
                          // corner, never covering it (v6 shot).
                          top: -9,
                          end: -15,
                          child: GardenBadgePop(
                            count: item.badgeCount,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: v6.badge,
                                borderRadius: BorderRadius.circular(
                                  GardenV6Tokens.radiusCapsule,
                                ),
                                border: Border.all(color: v6.dock, width: 1.5),
                              ),
                              child: Text(
                                _badgeCount(
                                  gardenStringsOf(context),
                                  item.badgeCount,
                                ),
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  fontFamily: tokens.bodyFontFamily,
                                  fontFamilyFallback:
                                      tokens.bodyFontFamilyFallback,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                  leadingDistribution:
                                      TextLeadingDistribution.even,
                                  color: v6.onBadge,
                                ),
                              ),
                            ),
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

/// Capsule segmented control (DESIGN_SYSTEM.md 7): a sunken track
/// with a morphing glassProminent pill that slides between
/// segments (v3). Every segment is at least 48dp tall and
/// announced as a selected/unselected button.
/// with a sliding primary pill. Every segment is at least 48dp tall
/// and announced as a selected/unselected button.
class GardenSegmentedPills<T> extends StatelessWidget {
  const GardenSegmentedPills({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.icons,
  }) : assert(
         values.length == labels.length,
         'values and labels must have the same length',
       ),
       assert(
         icons == null || icons.length == values.length,
         'icons must match values length',
       ),
       assert(values.length >= 2, 'Need at least two segments');

  final List<T> values;
  final List<String> labels;

  /// Optional per-segment glyphs (v5: theme-mode family in
  /// Settings). Decorative — the label carries the semantics.
  final List<GardenIconData>? icons;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final duration = gardenMotion(context, GardenMotion.morph);
    final selectedIndex = values.indexOf(selected);

    // Alignment law (same geometry as SegmentedPillToggle):
    // fixed 48 segment, 4 inset all sides, radii 28/24.
    return GardenLiquidSurface(
      level: GardenMaterialLevel.sunken,
      radius: BorderRadius.circular(GardenV6Tokens.radiusSegmentTrack),
      child: Padding(
        padding: const EdgeInsets.all(GardenV6Tokens.segmentInset),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final segmentWidth = constraints.maxWidth / values.length;
            return Stack(
              children: [
                // Morphing pill: one glassProminent capsule slides
                // under the labels (directional, so RTL mirrors).
                AnimatedPositionedDirectional(
                  duration: duration,
                  curve: GardenMotion.morphCurve,
                  start: selectedIndex < 0 ? 0 : selectedIndex * segmentWidth,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: GardenLiquidSurface(
                    level: GardenMaterialLevel.prominent,
                    radius: BorderRadius.circular(GardenV6Tokens.radiusSegment),
                    child: const SizedBox.expand(),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < values.length; i++)
                      Expanded(
                        child: GardenPressable(
                          child: Semantics(
                            container: true,
                            button: true,
                            selected: values[i] == selected,
                            label: labels[i],
                            onTap: () => onChanged(values[i]),
                            child: ExcludeSemantics(
                              child: Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  onTap: () {
                                    if (values[i] != selected) {
                                      HapticFeedback.selectionClick();
                                    }
                                    onChanged(values[i]);
                                  },
                                  borderRadius: BorderRadius.circular(
                                    GardenV6Tokens.radiusSegment,
                                  ),
                                  splashColor: tokens.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  highlightColor: Colors.transparent,
                                  focusColor: tokens.focusRing.withValues(
                                    alpha: 0.14,
                                  ),
                                  child: Container(
                                    height: GardenV6Tokens.segmentHeight,
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: AnimatedDefaultTextStyle(
                                      duration: duration,
                                      curve: GardenMotion.enter,
                                      style:
                                          gardenBodyStyle(
                                            context,
                                            textTheme.labelLarge,
                                          ).copyWith(
                                            color: values[i] == selected
                                                ? tokens.onPrimary
                                                : tokens.mutedText,
                                            fontSize: 14,
                                            fontWeight: values[i] == selected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            height: 1.25,
                                            leadingDistribution:
                                                TextLeadingDistribution.even,
                                          ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (icons != null) ...[
                                            GardenIcon(
                                              icons![i],
                                              size: 20,
                                              color: values[i] == selected
                                                  ? tokens.onPrimary
                                                  : tokens.mutedText,
                                            ),
                                            const SizedBox(width: 8),
                                          ],
                                          Flexible(
                                            child: Text(
                                              labels[i],
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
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
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Localized digits for the dock count badge (cap ۹+ in Persian).
String _badgeCount(AppStrings strings, int n) =>
    n > 9 ? '${strings.number(9)}+' : strings.number(n);
