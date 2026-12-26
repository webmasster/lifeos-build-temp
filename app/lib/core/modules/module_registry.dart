import '../context/coach_domain.dart';
import '../design_system/garden_icons.dart';
import '../navigation/nav_model.dart';

/// The module registry (Super Core, Phase A — read-only).
///
/// Today every new page is wired by hand in three places: a value
/// in [NavPage], a slot in a mobile group / desktop section, and an
/// entry in the `_pages` list of `app_shell.dart`. That works for 10
/// pages and breaks quietly at 15. The registry is the single list
/// of what the app contains: id, title, icon, navigation group,
/// data domains and coach ids.
///
/// Phase A is deliberately read-only: the registry DESCRIBES the
/// modules, but [NavPage]/`goToPage`/the shell are untouched, so the
/// verified navigation cannot break. Full migration of navigation
/// to the registry is a later architecture phase, once every new
/// module is registered here.
///
/// Hiding a module ([hide]) only affects this in-memory view —
/// its data stays in the database and its coach reports "no data"
/// (the `hasData` pattern from Phase 4). Persistence of hidden
/// modules is Phase B/D work, not Phase A.
class ModuleDescriptor {
  const ModuleDescriptor({
    required this.id,
    required this.page,
    required this.navGroup,
    required this.dataDomains,
    required this.coachIds,
    this.order = 0,
  });

  /// Stable id (e.g. 'nutrition'). Never renamed once shipped.
  final String id;

  /// The navigation page this module opens.
  final NavPage page;

  /// Mobile bottom-bar group (see [MobileNavGroup]).
  final MobileNavGroup navGroup;

  /// Data domains this module feeds (see [CoachDomain]).
  final List<CoachDomain> dataDomains;

  /// Coach ids that read this module's data.
  final List<String> coachIds;

  /// Order inside its group (matches the current tab order).
  final int order;

  String get title => page.label;
  GardenIconData get icon => page.icon;

  /// Internal super-app owning this module, if any (1.5.0:
  /// registry is the single source; navigation groups and
  /// super-app ownership both derive from nav_model here).
  SuperApp? get superApp => superAppOfPage(page);
}

/// Every destination in the app (1.5.0): all 19 NavPages,
/// groups matching nav_model exactly, super-app ownership
/// derived — one list to update when a module is added.
const List<ModuleDescriptor> _allModules = [
  ModuleDescriptor(id: 'overview', page: NavPage.overview, navGroup: MobileNavGroup.today, dataDomains: [], coachIds: ['central'], order: 0),
  ModuleDescriptor(id: 'home', page: NavPage.home, navGroup: MobileNavGroup.today, dataDomains: [], coachIds: ['central'], order: 1),
  ModuleDescriptor(id: 'planHub', page: NavPage.planHub, navGroup: MobileNavGroup.work, dataDomains: [], coachIds: ['central'], order: 2),
  ModuleDescriptor(id: 'tasks', page: NavPage.tasks, navGroup: MobileNavGroup.work, dataDomains: [CoachDomain.time], coachIds: ['central', 'time', 'business'], order: 3),
  ModuleDescriptor(id: 'calendar', page: NavPage.calendar, navGroup: MobileNavGroup.work, dataDomains: [CoachDomain.time], coachIds: ['central', 'time'], order: 4),
  ModuleDescriptor(id: 'goals', page: NavPage.goals, navGroup: MobileNavGroup.work, dataDomains: [CoachDomain.growth], coachIds: ['central'], order: 5),
  ModuleDescriptor(id: 'focus', page: NavPage.focus, navGroup: MobileNavGroup.work, dataDomains: [CoachDomain.time], coachIds: ['central', 'time'], order: 6),
  ModuleDescriptor(id: 'money', page: NavPage.money, navGroup: MobileNavGroup.work, dataDomains: [CoachDomain.business], coachIds: ['central', 'business'], order: 7),
  ModuleDescriptor(id: 'notes', page: NavPage.notes, navGroup: MobileNavGroup.work, dataDomains: [], coachIds: ['central'], order: 8),
  ModuleDescriptor(id: 'gardenHub', page: NavPage.gardenHub, navGroup: MobileNavGroup.growth, dataDomains: [CoachDomain.habit], coachIds: ['central'], order: 9),
  ModuleDescriptor(id: 'habits', page: NavPage.habits, navGroup: MobileNavGroup.growth, dataDomains: [CoachDomain.habit], coachIds: ['central', 'time'], order: 10),
  ModuleDescriptor(id: 'quit', page: NavPage.quit, navGroup: MobileNavGroup.growth, dataDomains: [CoachDomain.quit], coachIds: ['central'], order: 11),
  ModuleDescriptor(id: 'healthHub', page: NavPage.healthHub, navGroup: MobileNavGroup.health, dataDomains: [], coachIds: ['central'], order: 12),
  ModuleDescriptor(id: 'fitness', page: NavPage.fitness, navGroup: MobileNavGroup.health, dataDomains: [CoachDomain.fitness], coachIds: ['fitness'], order: 13),
  ModuleDescriptor(id: 'nutrition', page: NavPage.nutrition, navGroup: MobileNavGroup.health, dataDomains: [CoachDomain.nutrition, CoachDomain.water], coachIds: ['central'], order: 14),
  ModuleDescriptor(id: 'meHub', page: NavPage.meHub, navGroup: MobileNavGroup.settings, dataDomains: [], coachIds: [], order: 15),
  ModuleDescriptor(id: 'learning', page: NavPage.learning, navGroup: MobileNavGroup.settings, dataDomains: [CoachDomain.learning, CoachDomain.language], coachIds: ['learning', 'language'], order: 16),
  ModuleDescriptor(id: 'coach', page: NavPage.coach, navGroup: MobileNavGroup.settings, dataDomains: [], coachIds: ['central'], order: 17),
  ModuleDescriptor(id: 'settings', page: NavPage.settings, navGroup: MobileNavGroup.settings, dataDomains: [], coachIds: [], order: 18),
];

/// Read-only view over [_allModules], with an in-memory hidden set.
class ModuleRegistry {
  ModuleRegistry([List<ModuleDescriptor>? modules])
      : _modules = List.of(modules ?? _allModules);

  final List<ModuleDescriptor> _modules;
  final Set<String> _hidden = {};

  /// All registered modules, in order.
  List<ModuleDescriptor> get all => List.unmodifiable(_modules);

  /// Modules not hidden by [hide].
  List<ModuleDescriptor> get visible =>
      _modules.where((m) => !_hidden.contains(m.id)).toList();

  /// A module by id, or null when no module has that id.
  ModuleDescriptor? byId(String id) {
    for (final m in _modules) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Modules in a mobile navigation group, in order.
  List<ModuleDescriptor> byGroup(MobileNavGroup group) =>
      _modules.where((m) => m.navGroup == group).toList();

  /// Modules that feed a data domain.
  List<ModuleDescriptor> byDomain(CoachDomain domain) => _modules
      .where((m) => m.dataDomains.contains(domain))
      .toList();

  /// Modules a coach reads.
  List<ModuleDescriptor> byCoach(String coachId) =>
      _modules.where((m) => m.coachIds.contains(coachId)).toList();

  /// Whether a module is currently visible.
  bool isVisible(String id) => !_hidden.contains(id);

  /// Hides a module from the [visible] list. Unknown ids are
  /// ignored. Data is never deleted — see the file doc comment.
  void hide(String id) {
    if (byId(id) != null) _hidden.add(id);
  }

  /// Shows a module hidden by [hide].
  void show(String id) => _hidden.remove(id);

  /// Shows every module again.
  void resetVisibility() => _hidden.clear();
}

/// The app-wide registry (every module, 1.5.0).
final moduleRegistry = ModuleRegistry();
