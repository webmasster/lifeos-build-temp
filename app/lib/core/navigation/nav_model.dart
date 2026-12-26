import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/garden_icons.dart';
import '../l10n/app_locale.dart';
import '../l10n/strings_fitness_focus.dart';
import '../l10n/strings_shell_misc.dart';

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
  money,
  notes,
  overview,
}

extension NavPageData on NavPage {
  String get label => labelFor(const AppStrings(AppLanguage.fa));

  String labelFor(AppStrings s) => switch (this) {
    NavPage.home => s.today,
    NavPage.tasks => s.navTasks,
    NavPage.calendar => s.smNavCalendar,
    NavPage.habits => s.habitsSegment,
    // Pomodoro is its own standalone section now, not a focus
    // sub-page of learning — the label says so.
    NavPage.focus => s.ffPomodoroWord,
    NavPage.coach => s.smCoach,
    NavPage.learning => s.learningShort,
    NavPage.quit => s.navQuit,
    NavPage.nutrition => s.nutritionEyebrow,
    NavPage.fitness => s.smFitness,
    NavPage.settings => s.settings,
    NavPage.planHub => s.navPlan,
    NavPage.gardenHub => s.growthShort,
    NavPage.healthHub => s.catHealth,
    NavPage.meHub => s.me,
    NavPage.goals => s.smGoals3,
    NavPage.money => s.appMoney,
    NavPage.notes => s.note,
    NavPage.overview => s.overview,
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
    NavPage.money => GardenIcons.savingsOutlined,
    NavPage.notes => GardenIcons.editNoteOutlined,
    NavPage.overview => GardenIcons.sunrise,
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
    // No filled piggy in the icon set: same geometry with a
    // filled body silhouette so selected ≠ unselected, like
    // every other destination.
    NavPage.money => const GardenIconData(
      'M5 13 C5 9.5 8.5 7 12.8 7 C16.5 7 19.5 9.3 19.8 12.5 '
      'M8.5 8 C7.8 6.5 8.2 5 9.5 4.2 C10.3 5.5 10.4 6.8 10 8 '
      'O18.8 13.5 1.9 M8.5 17.5 L8.5 20 M15.5 17.5 L15.5 20 '
      'M11 7.2 L14.5 7.2 D9.5 11.5 0.9 '
      'M5 12 C3.8 11.5 3.5 10 4.3 9',
      fill: 'E 12.4 12.8 7.4 5.6',
      clear: 'D 9.5 11.5 0.9',
      name: 'piggyFilled',
    ),
    NavPage.notes => GardenIcons.eventNote,
    NavPage.overview => GardenIcons.sunriseFilled,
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
  String get label => labelFor(const AppStrings(AppLanguage.fa));

  String labelFor(AppStrings s) => switch (this) {
    MobileNavGroup.today => s.today,
    MobileNavGroup.work => s.navPlan,
    MobileNavGroup.growth => s.growthShort,
    MobileNavGroup.health => s.catHealth,
    MobileNavGroup.settings => s.me,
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
    MobileNavGroup.today => const [NavPage.home, NavPage.overview],
    MobileNavGroup.work => const [
      NavPage.planHub,
      NavPage.tasks,
      NavPage.calendar,
      NavPage.goals,
      NavPage.focus,
      NavPage.money,
      NavPage.notes,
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
List<DesktopNavSection> get desktopNavSections =>
    desktopNavSectionsFor(const AppStrings(AppLanguage.fa));

List<DesktopNavSection> desktopNavSectionsFor(AppStrings s) => [
  // Superapp overview is the first destination, then امروز;
  // money/notes (inner apps) sit with برنامه so the sidebar
  // covers every page exactly once, switcher or not.
  DesktopNavSection(pages: [NavPage.overview, NavPage.home]),
  DesktopNavSection(
    title: s.navPlan,
    pages: [
      NavPage.planHub,
      NavPage.tasks,
      NavPage.calendar,
      NavPage.goals,
      NavPage.focus,
      NavPage.money,
      NavPage.notes,
    ],
  ),
  DesktopNavSection(
    title: s.growthShort,
    pages: [NavPage.gardenHub, NavPage.habits, NavPage.quit],
  ),
  DesktopNavSection(
    title: s.catHealth,
    pages: [NavPage.healthHub, NavPage.fitness, NavPage.nutrition],
  ),
  DesktopNavSection(
    title: s.me,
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
  final app = superAppOfPage(page);
  if (app != null) {
    ref
        .read(superAppLastPageProvider.notifier)
        .update((map) => {...map, app: page});
  }
  ref.read(selectedPageProvider.notifier).state = page;
}

/// Last visited page inside each internal superapp, so switching
/// away and back restores exactly where that app was left —
/// switching never loses an internal app's place or state.
final superAppLastPageProvider = StateProvider<Map<SuperApp, NavPage>>(
  (ref) => {for (final app in SuperApp.values) app: app.homePage},
);

/// Superapp definition (Mohammad, via Jarvis 2026-12-24): several
/// complete apps inside one app, with an app-switcher toolbar.
/// Each internal app keeps its own navigation and environment;
/// design language, account, search, quick capture, calendar,
/// notifications and data stay unified. Switching is instant and
/// loses no state — the shell IndexedStack keeps every page
/// alive. The superapp home (امروز) shows only the essentials.
/// This explicitly supersedes the earlier five-destination
/// research model; the five dock groups remain the shell chrome
/// until visual QA, and each internal app is reachable in one
/// tap from the switcher.
enum SuperApp { plan, growth, money, body, learning, pomodoro }

extension SuperAppData on SuperApp {
  String get label => labelFor(const AppStrings(AppLanguage.fa));

  String labelFor(AppStrings s) => switch (this) {
    SuperApp.plan => s.appPlan,
    SuperApp.growth => s.appGrowth,
    SuperApp.money => s.appMoney,
    SuperApp.body => s.appBody,
    SuperApp.learning => s.appLearning,
    SuperApp.pomodoro => s.ffPomodoroWord,
  };

  String get shortLabel => shortLabelFor(const AppStrings(AppLanguage.fa));

  String shortLabelFor(AppStrings s) => switch (this) {
    SuperApp.plan => s.planShort,
    SuperApp.growth => s.growthShort,
    SuperApp.money => s.appMoney,
    SuperApp.body => s.bodyShort,
    SuperApp.learning => s.learningShort,
    SuperApp.pomodoro => s.ffPomodoroWord,
  };

  /// Where switching to this internal app lands.
  NavPage get homePage => switch (this) {
    SuperApp.plan => NavPage.planHub,
    SuperApp.growth => NavPage.gardenHub,
    SuperApp.money => NavPage.money,
    SuperApp.body => NavPage.healthHub,
    SuperApp.learning => NavPage.learning,
    SuperApp.pomodoro => NavPage.focus,
  };

  /// Every page owned by this internal app. Together the six
  /// apps cover every destination except the superapp home
  /// (امروز), the overview and the shell account area.
  List<NavPage> get pages => switch (this) {
    SuperApp.plan => const [
      NavPage.planHub,
      NavPage.tasks,
      NavPage.calendar,
      NavPage.goals,
      NavPage.notes,
    ],
    SuperApp.growth => const [NavPage.gardenHub, NavPage.habits, NavPage.quit],
    SuperApp.money => const [NavPage.money],
    SuperApp.body => const [
      NavPage.healthHub,
      NavPage.fitness,
      NavPage.nutrition,
    ],
    SuperApp.learning => const [NavPage.learning, NavPage.coach],
    // Pomodoro stands alone: a timer for any purpose the user
    // sets (study, work, exercise, reading, custom, …), not a
    // learning/focus sub-tool.
    SuperApp.pomodoro => const [NavPage.focus],
  };
}

/// The internal app owning [page], or null on the superapp home
/// and the shell account area.
SuperApp? superAppOfPage(NavPage page) {
  for (final app in SuperApp.values) {
    if (app.pages.contains(page)) return app;
  }
  return null;
}
