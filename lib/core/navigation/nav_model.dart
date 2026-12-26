import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/fa_strings.dart';
import '../design_system/garden_icons.dart';

/// Navigation model — Living Garden (Steps 2–3, 2026-12-12).
///
/// Five mobile tabs, exactly: امروز، برنامه، باغ، سلامت، من.
/// Every destination that existed before is still reachable; the
/// tabs are *groups* whose landing page is a hub (or, for امروز,
/// the Today page itself), and child pages keep the group's tab
/// selected in the dock.
///
/// Mapping (tab → pages, hub first):
/// * امروز  → [NavPage.home] (the Living Garden Today page; the
///   identifier stays `home` so existing `goToPage` callers and the
///   module registry keep compiling).
/// * برنامه → [NavPage.planHub] → tasks, calendar, goals, focus.
/// * باغ    → [NavPage.gardenHub] → habits (garden island, Step 4),
///   quit.
/// * سلامت  → [NavPage.healthHub] → fitness, nutrition.
/// * من     → [NavPage.meHub] → profile (pushed route, as before —
///   it owns its Scaffold), learning, coach, settings (the design
///   gallery lives inside settings).
///
/// Compatibility notes:
/// * The original eleven [NavPage] values keep their names AND
///   their order (the shell's IndexedStack index is the enum
///   index); hub/goal pages are appended after them.
/// * [MobileNavGroup] keeps its original identifiers
///   (today/work/growth/health/settings) because
///   `core/modules/module_registry.dart` — outside this change's
///   ownership — references them. Only labels, icons and page
///   membership changed: work=برنامه, growth=باغ, settings=من.
/// * Module hiding: `ModuleRegistry.hide()/show()` exists but has
///   zero callers outside its own file and no settings UI, so there
///   is no user-facing "disabled module" state to honour here.
///   Nothing is invented: every page above is always reachable
///   until the registry is really wired (AUDIT.md finding 10).
enum NavPage {
  // Original destinations — order preserved, do not reorder.
  home,
  tasks,
  calendar,
  habits,
  focus,
  coach,
  learning,
  quit,
  nutrition,
  fitness,
  settings,
  // Living Garden additions (appended).
  planHub,
  gardenHub,
  healthHub,
  meHub,
  goals,
}

extension NavPageData on NavPage {
  String get label => switch (this) {
    NavPage.home => Fa.navToday,
    NavPage.tasks => Fa.navTasks,
    NavPage.calendar => Fa.navCalendar,
    NavPage.habits => Fa.navHabits,
    NavPage.focus => Fa.navFocus,
    NavPage.coach => Fa.navCoach,
    NavPage.learning => Fa.navLearning,
    NavPage.quit => Fa.navQuit,
    NavPage.nutrition => Fa.navNutrition,
    NavPage.fitness => Fa.navFitness,
    NavPage.settings => Fa.navSettings,
    NavPage.planHub => Fa.navPlan,
    NavPage.gardenHub => Fa.navGarden,
    NavPage.healthHub => Fa.navHealthTab,
    NavPage.meHub => Fa.navMe,
    NavPage.goals => Fa.goals,
  };

  GardenIconData get icon => switch (this) {
    NavPage.home => GardenIcons.sunrise,
    NavPage.tasks => GardenIcons.checkCircleOutlined,
    NavPage.calendar => GardenIcons.calendarMonthOutlined,
    NavPage.habits => GardenIcons.localFloristOutlined,
    NavPage.focus => GardenIcons.timerOutlined,
    NavPage.coach => GardenIcons.psychologyOutlined,
    NavPage.learning => GardenIcons.schoolOutlined,
    NavPage.quit => GardenIcons.shieldOutlined,
    NavPage.nutrition => GardenIcons.restaurantOutlined,
    NavPage.fitness => GardenIcons.fitnessCenterOutlined,
    NavPage.settings => GardenIcons.settingsOutlined,
    NavPage.planHub => GardenIcons.plan,
    NavPage.gardenHub => GardenIcons.sprout,
    NavPage.healthHub => GardenIcons.heartPulse,
    NavPage.meHub => GardenIcons.personOutlined,
    NavPage.goals => GardenIcons.terrainOutlined,
  };

  GardenIconData get selectedIcon => switch (this) {
    NavPage.home => GardenIcons.sunriseFilled,
    NavPage.tasks => GardenIcons.checkCircle,
    NavPage.calendar => GardenIcons.calendarMonth,
    NavPage.habits => GardenIcons.localFlorist,
    NavPage.focus => GardenIcons.timer,
    NavPage.coach => GardenIcons.psychology,
    NavPage.learning => GardenIcons.school,
    NavPage.quit => GardenIcons.shield,
    NavPage.nutrition => GardenIcons.restaurant,
    NavPage.fitness => GardenIcons.fitnessCenter,
    NavPage.settings => GardenIcons.settings,
    NavPage.planHub => GardenIcons.planFilled,
    NavPage.gardenHub => GardenIcons.sproutFilled,
    NavPage.healthHub => GardenIcons.heartPulseFilled,
    NavPage.meHub => GardenIcons.person,
    NavPage.goals => GardenIcons.terrain,
  };

  /// True for the four hub landing pages (برنامه/باغ/سلامت/من).
  bool get isHub => switch (this) {
    NavPage.planHub ||
    NavPage.gardenHub ||
    NavPage.healthHub ||
    NavPage.meHub => true,
    _ => false,
  };
}

/// The five Living Garden tabs. Identifiers are the pre-redesign
/// ones (see the file doc); labels are امروز/برنامه/باغ/سلامت/من.
enum MobileNavGroup { today, work, growth, health, settings }

extension MobileNavGroupData on MobileNavGroup {
  String get label => switch (this) {
    MobileNavGroup.today => Fa.navToday,
    MobileNavGroup.work => Fa.navPlan,
    MobileNavGroup.growth => Fa.navGarden,
    MobileNavGroup.health => Fa.navHealthTab,
    MobileNavGroup.settings => Fa.navMe,
  };

  GardenIconData get icon => hubPage.icon;

  GardenIconData get selectedIcon => hubPage.selectedIcon;

  /// The page a tab tap lands on when the group has no remembered
  /// child page: Today itself, or the group's hub.
  NavPage get hubPage => switch (this) {
    MobileNavGroup.today => NavPage.home,
    MobileNavGroup.work => NavPage.planHub,
    MobileNavGroup.growth => NavPage.gardenHub,
    MobileNavGroup.health => NavPage.healthHub,
    MobileNavGroup.settings => NavPage.meHub,
  };

  /// Pages in this group, hub first. Every [NavPage] appears in
  /// exactly one group, so [groupOfPage] is total and the dock tab
  /// reflects the group for every child page.
  List<NavPage> get pages => switch (this) {
    MobileNavGroup.today => const [NavPage.home],
    MobileNavGroup.work => const [
      NavPage.planHub,
      NavPage.tasks,
      NavPage.calendar,
      NavPage.goals,
      NavPage.focus,
    ],
    MobileNavGroup.growth => const [
      NavPage.gardenHub,
      NavPage.habits,
      NavPage.quit,
    ],
    MobileNavGroup.health => const [
      NavPage.healthHub,
      NavPage.fitness,
      NavPage.nutrition,
    ],
    MobileNavGroup.settings => const [
      NavPage.meHub,
      NavPage.learning,
      NavPage.coach,
      NavPage.settings,
    ],
  };
}

MobileNavGroup groupOfPage(NavPage page) =>
    MobileNavGroup.values.firstWhere((g) => g.pages.contains(page));

/// One desktop sidebar section. [title] null = the frequent section
/// at the top, shown without a header.
class DesktopNavSection {
  const DesktopNavSection({this.title, required this.pages});

  final String? title;
  final List<NavPage> pages;
}

/// Desktop sidebar sections, mirroring the five tabs: امروز pinned
/// at the top without a header, then برنامه/باغ/سلامت/من sections
/// (hub first, then children). [NavPage.settings] is not repeated
/// here — the shell pins it at the sidebar bottom with the profile
/// row, as before, so every page appears exactly once across these
/// sections + settings.
const List<DesktopNavSection> desktopNavSections = [
  DesktopNavSection(pages: [NavPage.home]),
  DesktopNavSection(
    title: Fa.navPlan,
    pages: [
      NavPage.planHub,
      NavPage.tasks,
      NavPage.calendar,
      NavPage.goals,
      NavPage.focus,
    ],
  ),
  DesktopNavSection(
    title: Fa.navGarden,
    pages: [NavPage.gardenHub, NavPage.habits, NavPage.quit],
  ),
  DesktopNavSection(
    title: Fa.navHealthTab,
    pages: [NavPage.healthHub, NavPage.fitness, NavPage.nutrition],
  ),
  DesktopNavSection(
    title: Fa.navMe,
    pages: [NavPage.meHub, NavPage.learning, NavPage.coach],
  ),
];

/// The page currently shown. Nothing sets a raw index; navigate
/// with [goToPage].
final selectedPageProvider = StateProvider<NavPage>((ref) => NavPage.home);

/// Last visited page inside each tab group, so returning to a tab
/// restores its child page instead of always resetting to the hub.
/// The hub itself stays one tap away in the subgroup pills.
final groupLastPageProvider = StateProvider<Map<MobileNavGroup, NavPage>>(
  (ref) => {for (final group in MobileNavGroup.values) group: group.hubPage},
);

/// The single way to navigate: sets the page AND remembers it as
/// the group's last page. Use this from every button, card and
/// coach suggestion instead of writing the provider directly.
void goToPage(WidgetRef ref, NavPage page) {
  final group = groupOfPage(page);
  ref
      .read(groupLastPageProvider.notifier)
      .update((map) => {...map, group: page});
  ref.read(selectedPageProvider.notifier).state = page;
}
