import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/personalization/personalization.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/time/jalali.dart';

/// The four living-landscape phases, from local time.
enum GardenDayPhase { dawn, day, dusk, night }

/// Phase for a local [hour]: dawn 05–09, day 09–17, dusk 17–20,
/// night otherwise. Pure, so tests and screenshots can pin it.
GardenDayPhase gardenPhaseForHour(int hour) {
  if (hour >= 5 && hour < 9) return GardenDayPhase.dawn;
  if (hour >= 9 && hour < 17) return GardenDayPhase.day;
  if (hour >= 17 && hour < 20) return GardenDayPhase.dusk;
  return GardenDayPhase.night;
}

extension GardenDayPhaseData on GardenDayPhase {
  String label(AppStrings strings) => switch (this) {
    GardenDayPhase.dawn => strings.todayPhaseDawn,
    GardenDayPhase.day => strings.todayPhaseDay,
    GardenDayPhase.dusk => strings.todayPhaseDusk,
    GardenDayPhase.night => strings.todayPhaseNight,
  };

  /// Pre-blurred background asset, still used by the lock screen.
  String get assetPath => switch (this) {
    GardenDayPhase.dawn => 'assets/images/garden/bg_dawn.webp',
    GardenDayPhase.day => 'assets/images/garden/bg_day.webp',
    GardenDayPhase.dusk => 'assets/images/garden/bg_dusk.webp',
    GardenDayPhase.night => 'assets/images/garden/bg_night.webp',
  };
}

/// Today header, v6 «Iconly style»: a mesh-gradient hero
/// (peach dawn → sage → teal) carrying ONE giant real number
/// ([value], supplied by the page from real controllers — e.g.
/// tasks done/total), the greeting as its quiet label, the
/// phase + Jalali date as eyebrow, and an optional frosted
/// segmented pill where real segments exist (کارها/عادت‌ها).
///
/// Without [value] the greeting itself is the giant line, so the
/// header is never blank or fake. [parallaxOffset] is kept for
/// call-site compatibility; the mesh is static by design (calm,
/// reduce-motion friendly, no scroll-linked repaint).
///
/// [now] is injectable for tests/screenshots.
class LivingHeader extends ConsumerWidget {
  const LivingHeader({
    super.key,
    this.now,
    this.parallaxOffset = 0,
    this.value,
    this.label,
    this.segments,
    this.selectedSegment = 0,
    this.onSegmentChanged,
    this.child,
  });

  final DateTime? now;
  final double parallaxOffset;

  /// Giant number, pre-formatted (Persian digits). Real data only.
  final String? value;

  /// Honest fact appended after the greeting under the number,
  /// e.g. «۲ کار مونده». The greeting always stays.
  final String? label;
  final List<String>? segments;
  final int selectedSegment;
  final ValueChanged<int>? onSegmentChanged;

  /// Slot under the label (gradient progress, next-task line).
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Name-your-garden: the greeting carries the garden's name
    // when the user gave one.
    final strings = ref.watch(appStringsProvider);
    final gardenName = ref.watch(personalizationProvider).gardenName.trim();
    final effectiveNow = now ?? DateTime.now();
    final phase = gardenPhaseForHour(effectiveNow.hour);
    final greeting = gardenName.isEmpty
        ? strings.greeting(effectiveNow)
        : '${strings.greeting(effectiveNow)}, '
              '${strings.gardenerOf} $gardenName';

    return MeshHero(
      value: value ?? greeting,
      eyebrow: strings.language == AppLanguage.fa
          ? '${phase.label(strings)} · ${strings.weekday(effectiveNow)}, '
                '${formatJalali(effectiveNow)}'
          : '${phase.label(strings)} · ${strings.weekday(effectiveNow)}, '
                '${strings.date(effectiveNow)}',
      // With a giant number the greeting is the quiet label and
      // the page's honest fact rides after it.
      label: value == null
          ? label
          : (label == null ? greeting : '$greeting · $label'),
      segments: segments,
      selectedSegment: selectedSegment,
      onSegmentChanged: onSegmentChanged,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: child,
    );
  }
}
