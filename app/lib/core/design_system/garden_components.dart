/// Living Garden component library (DESIGN_SYSTEM.md 7).
///
/// Every component reads the garden tokens through `context.garden` and
/// the resolved effect switches through `GardenEffects.of` — no
/// hard-coded colours or spacing. Import this barrel instead of the
/// individual files.
///
/// Contrast and accessibility contract for callers:
/// * body text on glass uses semantic tokens (`onSurface`,
///   `mutedText`, `*Text` variants), never raw moss/terracotta/river
///   on light surfaces; faintText never sits on chrome glass or
///   light sunken wells (measured under AA);
/// * interactive components guarantee >= 48dp targets, semantic
///   labels/roles, RTL layout and reduce-motion behaviour;
/// * v3 Liquid Glass: chrome (dock/header/sheet/dialog) is the
///   only live-blur level, capped at two BackdropFilters per
///   screen including the dock; content cards are fake glass;
///   one tinted glassProminent action per screen.
library;

export 'garden_animated_icon.dart';
export 'garden_charts.dart';
export 'garden_chrome.dart';
// GardenSectionHeader/GardenSkeleton are hidden from the barrel:
// feature pages currently import same-named widgets from
// features/coach/garden_presentation.dart (concurrent workstream),
// and exporting both breaks their compilation. The design-system
// versions remain available via direct import of garden_controls
// / garden_skeleton; coordinator: deduplicate onto these.
export 'garden_controls.dart' hide GardenSectionHeader;
export 'garden_dock.dart';
export 'garden_glass.dart';
export 'garden_hero.dart';
export 'garden_icons.dart';
export 'garden_liquid_glass.dart';
export 'garden_mood.dart';
export 'garden_motion.dart';
export 'garden_particles.dart';
export 'garden_pressable.dart';
export 'garden_plant.dart';
export 'garden_showcase.dart';
export 'garden_skeleton.dart' hide GardenSkeleton;
export 'garden_task_tile.dart';
export 'garden_undo_snackbar.dart';
// v6 «Iconly style»: tokens + components (additive; v5 above
// keeps serving existing pages).
export 'garden_v6_components.dart';
export 'garden_v6_tokens.dart';
