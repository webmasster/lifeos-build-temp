import 'package:flutter/material.dart';

import '../../core/design_system/garden_components.dart'
    show GardenLiquidSurface, GardenMaterialLevel, GardenPressable;
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart' show formatTimeOfDay;
import '../../core/design_system/garden_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Shared personalization form pieces, used by both the
/// onboarding steps and the «شخصی‌سازی باغ» settings page so
/// the two can never drift apart. Every field is optional with
/// a sane default — skipping is always a valid answer.
///
/// v3 materials: text entry is a sunken well, tappable tiles
/// and chips are fake content glass (no live blur), selected
/// state is a primary wash + disc/check — never a second
/// glassProminent competing with the screen's primary action.
/// All gaps on the GardenSpace grid; targets ≥48dp.

/// Name + wake/sleep times. Wake/sleep feed the coach's daily
/// capacity through the existing profile row.
class NameTimesFields extends ConsumerWidget {
  const NameTimesFields({
    super.key,
    required this.nameController,
    required this.wake,
    required this.sleep,
    required this.onWakeChanged,
    required this.onSleepChanged,
    this.nameHint,
    this.enabled = true,
  });

  final TextEditingController nameController;
  final TimeOfDay wake;
  final TimeOfDay sleep;
  final ValueChanged<TimeOfDay> onWakeChanged;
  final ValueChanged<TimeOfDay> onSleepChanged;
  final String? nameHint;
  final bool enabled;

  Future<void> _pick(BuildContext context, {required bool isWake}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isWake ? wake : sleep,
    );
    if (picked == null) return;
    if (isWake) {
      onWakeChanged(picked);
    } else {
      onSleepChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    InputDecoration decoration(String label, String hint) {
      return InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(
          fontFamily: tokens.bodyFontFamily,
          fontFamilyFallback: tokens.bodyFontFamilyFallback,
          color: tokens.mutedText,
        ),
        hintStyle: TextStyle(
          fontFamily: tokens.bodyFontFamily,
          fontFamilyFallback: tokens.bodyFontFamilyFallback,
          color: tokens.mutedText,
        ),
        filled: true,
        // Sunken well: opaque recessed entry surface (v3).
        fillColor: tokens.surfaceSunken,
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.spacingLg,
          vertical: tokens.spacingLg,
        ),
        // Borderless sunken fill at rest (owner rule); the
        // 2dp focus ring below is the only outline.
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusInput),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusInput),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusInput),
          borderSide: BorderSide(color: tokens.focusRing, width: 2),
        ),
      );
    }

    Widget timeTile({
      required GardenIconData icon,
      required Color iconColor,
      required String title,
      required String subtitle,
      required TimeOfDay time,
      required VoidCallback onTap,
    }) {
      final timeLabel = formatTimeOfDay(time.hour, time.minute);
      final radius = BorderRadius.circular(GardenRadius.input);
      return Semantics(
        button: true,
        enabled: enabled,
        label: s.smAt.smArgs([title, timeLabel, subtitle]),
        onTap: enabled ? onTap : null,
        child: ExcludeSemantics(
          child: GardenPressable(
            enabled: enabled,
            child: GardenLiquidSurface(
              level: GardenMaterialLevel.content,
              radius: radius,
              shadowLevel: 1,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: enabled ? onTap : null,
                  borderRadius: radius,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 64),
                    padding: const EdgeInsets.symmetric(
                      horizontal: GardenSpace.s16,
                      vertical: GardenSpace.s12,
                    ),
                    child: Row(
                      children: [
                        GardenIcon(
                          icon,
                          size: GardenIcon.medium,
                          color: iconColor,
                        ),
                        const SizedBox(width: GardenSpace.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: tokens
                                    .subtitleStyle(color: tokens.onSurface)
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                subtitle,
                                style: tokens.bodySmallStyle(
                                  color: tokens.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: GardenSpace.s12),
                        Text(
                          timeLabel,
                          style: tokens
                              .subtitleStyle(color: tokens.onSurface)
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: GardenType.tabular,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VoiceOrTypeField(
          controller: nameController,
          enabled: enabled,
          textInputAction: TextInputAction.done,
          style: TextStyle(
            fontFamily: tokens.bodyFontFamily,
            fontFamilyFallback: tokens.bodyFontFamilyFallback,
            fontSize: 16,
            color: tokens.onSurface,
          ),
          decoration: decoration(
            s.smWhatSYourNameOptional,
            nameHint ?? s.smEGSara,
          ),
        ),
        SizedBox(height: tokens.spacingMd),
        timeTile(
          icon: GardenIcons.wbSunnyOutlined,
          iconColor: tokens.warningText,
          title: s.smWakeTime,
          subtitle: s.smYourGardenWakesUpAtThisTime,
          time: wake,
          onTap: () => _pick(context, isWake: true),
        ),
        SizedBox(height: tokens.spacingMd),
        timeTile(
          icon: GardenIcons.nightlightOutlined,
          iconColor: tokens.infoText,
          title: s.smSleepTime,
          subtitle: s.smFromThisTimeTheGardenSettlesDown,
          time: sleep,
          onTap: () => _pick(context, isWake: false),
        ),
        SizedBox(height: tokens.spacingSm),
        Text(
          s.smTheCoachUsesTheseTimesToCalculate,
          style: textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.8,
          ),
        ),
      ],
    );
  }
}

/// Name-your-garden field (DESIGN-RESEARCH pattern 1): one-tap
/// suggestions plus a free-text name, always skippable, editable
/// later in settings. The name greets the user on امروز and
/// titles their garden notifications.
class GardenNameField extends ConsumerWidget {
  const GardenNameField({
    super.key,
    required this.controller,
    this.enabled = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.smChooseANameForYourGarden,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),
        ),
        SizedBox(height: tokens.spacingXs),
        Text(
          s.smYourGardenNameAppearsInTheToday,
          style: textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.8,
          ),
        ),
        SizedBox(height: tokens.spacingMd),
        Wrap(
          spacing: tokens.spacingSm,
          runSpacing: tokens.spacingSm,
          children: [
            for (final suggestion in gardenNameSuggestionsFor(s))
              GardenPressable(
                enabled: enabled,
                child: Semantics(
                  button: true,
                  label: s.smGardenName.smArgs([suggestion]),
                  onTap: enabled
                      ? () {
                          controller.text = suggestion;
                          onChanged?.call(suggestion);
                        }
                      : null,
                  child: ExcludeSemantics(
                    child: GardenLiquidSurface(
                      level: GardenMaterialLevel.content,
                      radius: BorderRadius.circular(GardenRadius.capsule),
                      shadowLevel: 0,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: enabled
                              ? () {
                                  controller.text = suggestion;
                                  onChanged?.call(suggestion);
                                }
                              : null,
                          borderRadius: BorderRadius.circular(
                            GardenRadius.capsule,
                          ),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: GardenSpace.s16,
                              vertical: GardenSpace.s12,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GardenIcon(
                                  GardenIcons.ecoOutlined,
                                  size: GardenIcon.small,
                                  color: tokens.successText,
                                ),
                                const SizedBox(width: GardenSpace.s8),
                                // Flexible so a long suggestion wraps
                                // inside the chip at 200% text instead
                                // of overflowing the row.
                                Flexible(
                                  child: Text(
                                    suggestion,
                                    style: tokens
                                        .bodyStyle(color: tokens.onSurface)
                                        .copyWith(
                                          fontWeight: FontWeight.w700,
                                          height: 1.4,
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
              ),
          ],
        ),
        SizedBox(height: tokens.spacingMd),
        VoiceOrTypeField(
          controller: controller,
          enabled: enabled,
          textInputAction: TextInputAction.done,
          onChanged: onChanged,
          style: TextStyle(
            fontFamily: tokens.bodyFontFamily,
            fontFamilyFallback: tokens.bodyFontFamilyFallback,
            fontSize: 16,
            color: tokens.onSurface,
          ),
          decoration: InputDecoration(
            labelText: s.smYourGardenNameOptional,
            hintText: s.smEGMoonlightGarden,
            labelStyle: TextStyle(
              fontFamily: tokens.bodyFontFamily,
              fontFamilyFallback: tokens.bodyFontFamilyFallback,
              color: tokens.mutedText,
            ),
            hintStyle: TextStyle(
              fontFamily: tokens.bodyFontFamily,
              fontFamilyFallback: tokens.bodyFontFamilyFallback,
              color: tokens.mutedText,
            ),
            filled: true,
            fillColor: tokens.surfaceSunken,
            contentPadding: EdgeInsets.symmetric(
              horizontal: tokens.spacingLg,
              vertical: tokens.spacingLg,
            ),
            // Borderless sunken fill at rest (owner rule);
            // the 2dp focus ring below is the only outline.
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusInput),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusInput),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusInput),
              borderSide: BorderSide(color: tokens.focusRing, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

/// Module multi-picker. Selected modules carry their order
/// number (the order they were picked is the hub card order);
/// deselected modules hide from their hub and can be re-enabled
/// here or in settings at any time — nothing is deleted.
class ModulePicker extends ConsumerWidget {
  const ModulePicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  /// Selected modules in pick order.
  final List<GardenModule> selected;
  final ValueChanged<List<GardenModule>> onChanged;
  final bool enabled;

  void _toggle(GardenModule module) {
    if (!enabled) return;
    final next = List<GardenModule>.of(selected);
    if (next.contains(module)) {
      next.remove(module);
    } else {
      next.add(module);
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: tokens.spacingSm,
          runSpacing: tokens.spacingSm,
          children: [
            for (final module in GardenModule.values)
              _ModuleChip(
                module: module,
                order: selected.indexOf(module),
                enabled: enabled,
                onTap: () => _toggle(module),
              ),
          ],
        ),
        SizedBox(height: tokens.spacingSm),
        Text(
          s.smTurningAnyOffOnlyHidesItFrom,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: tokens.mutedText, height: 1.8),
        ),
      ],
    );
  }
}

class _ModuleChip extends ConsumerWidget {
  const _ModuleChip({
    required this.module,
    required this.order,
    required this.enabled,
    required this.onTap,
  });

  final GardenModule module;

  /// Index in the selected list, or -1 when deselected.
  final int order;
  final bool enabled;
  final VoidCallback onTap;

  bool get _selected => order >= 0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final label = _selected
        ? s.smChoice.smArgs([
            module.labelFor(s),
            s.digits((order + 1).toString()),
          ])
        : module.labelFor(s);
    return GardenPressable(
      enabled: enabled,
      child: Semantics(
        button: true,
        selected: _selected,
        enabled: enabled,
        label: label,
        onTap: enabled ? onTap : null,
        child: ExcludeSemantics(
          // Selected = content glass + primary wash + numbered
          // disc; unselected = sunken. Many selected chips must
          // not become many tinted primaries (tint discipline).
          child: GardenLiquidSurface(
            level: _selected
                ? GardenMaterialLevel.content
                : GardenMaterialLevel.sunken,
            radius: BorderRadius.circular(GardenRadius.capsule),
            tint: _selected ? tokens.primary : null,
            shadowLevel: 0,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: enabled ? onTap : null,
                borderRadius: BorderRadius.circular(GardenRadius.capsule),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s16,
                    vertical: GardenSpace.s12,
                  ),
                  // No border hairline: selected reads via the
                  // liquid surface level/tint + numbered disc.
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GardenIcon(
                        module.icon,
                        size: GardenIcon.small,
                        color: _selected ? tokens.primary : tokens.mutedText,
                      ),
                      const SizedBox(width: GardenSpace.s8),
                      Flexible(
                        child: Text(
                          module.labelFor(s),
                          style: tokens
                              .bodyStyle(color: tokens.onSurface)
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                              ),
                        ),
                      ),
                      if (_selected) ...[
                        const SizedBox(width: GardenSpace.s8),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tokens.primary,
                          ),
                          child: Center(
                            child: Text(
                              s.digits((order + 1).toString()),
                              style: tokens
                                  .captionStyle(color: tokens.onPrimary)
                                  .copyWith(
                                    fontWeight: FontWeight.w700,
                                    height: 1.2,
                                  ),
                            ),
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
