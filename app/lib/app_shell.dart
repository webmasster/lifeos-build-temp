import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/design_system/garden_components.dart';
import 'core/google_account/google_account.dart';
import 'core/fitness/seed_exercises.dart';
import 'core/navigation/mobile_nav_dock.dart';
import 'core/navigation/nav_lens.dart';
import 'core/navigation/nav_model.dart';
import 'core/theme/garden_tokens.dart';
import 'features/calendar/calendar_page.dart';
import 'features/assistant/assistant_sheet.dart';
import 'features/coach/coach_page.dart';
import 'features/fitness/fitness_page.dart';
import 'features/focus/focus_controller.dart';
import 'features/focus/focus_page.dart';
import 'features/goals/goals_page.dart';
import 'features/habits/habits_controller.dart';
import 'features/habits/habits_page.dart';
import 'features/hubs/garden_hubs.dart';
import 'features/learning/learning_page.dart';
import 'features/money/money_page.dart';
import 'features/money/money_repository.dart';
import 'features/notes/notes_page.dart';
import 'features/notes/notes_repository.dart';
import 'features/overview/overview_page.dart';
import 'core/l10n/app_locale.dart';
import 'features/nutrition/nutrition_page.dart';
import 'features/profile/my_profile_page.dart';
import 'features/profile/profile_identity.dart';
import 'features/profile/profile_repository.dart';
import 'features/quit/quit_page.dart';
import 'features/settings/settings_page.dart';
import 'features/tasks/quick_add_bar.dart';
import 'features/tasks/tasks_controller.dart';
import 'features/tasks/tasks_page.dart';
import 'features/today/today_page.dart';
import 'core/l10n/strings_shell_misc.dart';

/// Navigation shell — Living Garden (Steps 2–3, 2026-12-12).
///
/// One nav model ([NavPage] + [goToPage]), two presentations:
///
/// * Mobile (< 800px): exactly five tabs — امروز، برنامه، باغ،
///   سلامت، من — in the [GardenFloatingDock] (active tab expands
///   its label), floating OVER the page as an overlay: no
///   bottom-navigation strip is reserved, content and the living
///   background run full-height underneath the glass capsule,
///   and pages add the republished dock clearance
///   (`MediaQuery.padding.bottom`) to their scroll padding so
///   the last row can rest above it. Each tab lands on its hub
///   (Today itself for
///   امروز); child pages keep their tab selected and show
///   subgroup pills (hub first) above the content. Returning to
///   a tab restores its last child page. The running-focus
///   mini-player floats above the dock, and real search (tasks /
///   habits / exercises) opens from the app bar as a sheet —
///   both preserved from the previous dock.
/// * Desktop (>= 800px): a permanent grouped sidebar mirroring
///   the five tabs (امروز pinned, then برنامه/باغ/سلامت/من
///   sections, hub first), Settings + profile pinned at the
///   bottom, real `/` search. Sections collapse independently;
///   the section holding the current page is always expanded.
///
/// System back on mobile walks child → hub → امروز before
/// exiting. The Today page replaced the old home page.
///
/// Chrome (Step 4b): the background is a token gradient (mist →
/// sage tint in light, forest 950 → forest 800 in dark), the app
/// bar is fake glass with no live blur, and the desktop sidebar
/// stays dark-forest in both themes. The only live blur layers in
/// the shell are the floating dock and the focus mini-player.
/// Phase 4: the web build is an unencrypted PREVIEW, never a
/// release surface. This banner is always visible on web so
/// nobody mistakes it for the encrypted Android app or stores
/// real data in it.
class WebPreviewBanner extends ConsumerWidget {
  const WebPreviewBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kIsWeb) return const SizedBox.shrink();
    final tokens = context.garden;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: tokens.warningContainer,
        child: Text(
          ref.watch(appStringsProvider).webPreviewBanner,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: tokens.onSurface,
            height: 1.7,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

/// Intent: focus the desktop sidebar search (`/` shortcut).
class _FocusSearchIntent extends Intent {
  const _FocusSearchIntent();
}

/// Intent: leave the search (Escape) — unfocus + clear the query.
class _UnfocusSearchIntent extends Intent {
  const _UnfocusSearchIntent();
}

/// The desktop sidebar is dark-forest in BOTH themes (forest ground,
/// cream text, sage muted, moss selected), so it always reads the
/// dark token set instead of `context.garden`.
final GardenTokens _sidebarTokens = GardenTokens.dark();

/// Content column cap, kept from the pre-garden shell.
const double _maxContentWidth = 720;

/// Collapsed-sidebar lens: a circle on the active icon.
const double _sidebarLensCircleSize = 50;

class _AppShellState extends ConsumerState<AppShell>
    with TickerProviderStateMixin {
  AppStrings get s => ref.read(appStringsProvider);

  /// Desktop sections the user collapsed, by section index. Section 0
  /// (frequent) has no header and never collapses.
  final Set<int> _collapsedSections = {};

  /// Desktop sidebar collapsed to icon-only (v3).
  bool _sidebarCollapsed = false;

  /// Sidebar search state (v3): real search over tasks/habits/
  /// exercises, triggered by typing or by the `/` shortcut.
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _searchQuery = '';

  /// v5 nav — desktop sidebar lens (one sliding lens for the
  /// active item, §3-5). Four edge springs; the target rect is
  /// measured from the active item's RenderBox after every build
  /// and on scroll (snapped while scrolling, sprung on a page
  /// change). Keys/focus nodes are per page, owned here so arrow
  /// keys can move focus between items.
  final _sidebarContentKey = GlobalKey();
  final Map<NavPage, GlobalKey> _sidebarItemKeys = {
    for (final p in NavPage.values) p: GlobalKey(),
  };
  final Map<NavPage, FocusNode> _sidebarFocusNodes = {
    for (final p in NavPage.values) p: FocusNode(),
  };
  final _sidebarScrollController = ScrollController();
  late final AnimationController _lensLeft;
  late final AnimationController _lensTop;
  late final AnimationController _lensWidth;
  late final AnimationController _lensHeight;
  bool _sidebarLensReady = false;
  bool _sidebarMeasureScheduled = false;

  /// Flat display order of the sidebar (frequent, sections,
  /// settings) for ArrowUp/ArrowDown focus movement.
  static const List<NavPage> _sidebarOrder = [
    NavPage.home,
    NavPage.planHub,
    NavPage.tasks,
    NavPage.calendar,
    NavPage.goals,
    NavPage.focus,
    NavPage.money,
    NavPage.notes,
    NavPage.gardenHub,
    NavPage.habits,
    NavPage.quit,
    NavPage.healthHub,
    NavPage.fitness,
    NavPage.nutrition,
    NavPage.meHub,
    NavPage.learning,
    NavPage.coach,
    NavPage.settings,
  ];

  @override
  void initState() {
    super.initState();
    _lensLeft = AnimationController.unbounded(vsync: this);
    _lensTop = AnimationController.unbounded(vsync: this);
    _lensWidth = AnimationController.unbounded(vsync: this);
    _lensHeight = AnimationController.unbounded(vsync: this);
    _sidebarScrollController.addListener(_onSidebarScrolled);
    // Silent Google sync: if signed in, background backup/restore
    // runs without any UI (owner order 2026-12-15). No-op when
    // signed out or unconfigured; failures retry quietly.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(googleAccountControllerProvider.notifier).refresh();
      }
    });
  }

  /// While the sidebar scrolls, the lens snaps to the active item
  /// (it must track the item, not spring-lag behind the scroll).
  void _onSidebarScrolled() => _scheduleSidebarLensMeasure(snap: true);

  void _scheduleSidebarLensMeasure({bool snap = false}) {
    if (_sidebarMeasureScheduled) return;
    _sidebarMeasureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sidebarMeasureScheduled = false;
      if (mounted) _measureSidebarLens(snap: snap);
    });
  }

  /// Measures the active sidebar item and moves the lens to it.
  /// [snap] (scrolling) sets the rect directly; otherwise the four
  /// edges spring (280/30, the one nav spring).
  void _measureSidebarLens({bool snap = false}) {
    final page = ref.read(selectedPageProvider);
    final itemBox =
        _sidebarItemKeys[page]?.currentContext?.findRenderObject()
            as RenderBox?;
    final columnBox =
        _sidebarContentKey.currentContext?.findRenderObject() as RenderBox?;
    if (itemBox == null ||
        columnBox == null ||
        !itemBox.attached ||
        !columnBox.attached) {
      return;
    }
    final topLeft = itemBox.localToGlobal(Offset.zero, ancestor: columnBox);
    var rect = Rect.fromLTWH(
      topLeft.dx,
      topLeft.dy,
      itemBox.size.width,
      itemBox.size.height,
    );
    if (_sidebarCollapsed) {
      // Collapsed sidebar: the lens is a circle on the icon.
      final cx = rect.center.dx;
      rect = Rect.fromLTWH(
        cx - _sidebarLensCircleSize / 2,
        rect.top + (rect.height - _sidebarLensCircleSize) / 2,
        _sidebarLensCircleSize,
        _sidebarLensCircleSize,
      );
    }
    if (!_sidebarLensReady) {
      _setSidebarLensRect(rect);
      _sidebarLensReady = true;
      return;
    }
    if (snap) {
      _setSidebarLensRect(rect);
      return;
    }
    const eps = 0.5;
    if ((rect.left - _lensLeft.value).abs() > eps) {
      springTo(_lensLeft, rect.left);
    }
    if ((rect.top - _lensTop.value).abs() > eps) {
      springTo(_lensTop, rect.top);
    }
    if ((rect.width - _lensWidth.value).abs() > eps) {
      springTo(_lensWidth, rect.width);
    }
    if ((rect.height - _lensHeight.value).abs() > eps) {
      springTo(_lensHeight, rect.height);
    }
  }

  void _setSidebarLensRect(Rect rect) {
    _lensLeft.value = rect.left;
    _lensTop.value = rect.top;
    _lensWidth.value = rect.width;
    _lensHeight.value = rect.height;
  }

  /// Pages in [NavPage] order — the IndexedStack index IS the page's
  /// enum index, so the stack and the nav model can never drift
  /// apart. [NavPage.home] is the Living Garden Today page now;
  /// hubs and goals are the appended destinations.
  static const List<Widget> _pages = [
    TodayPage(),
    TasksPage(),
    CalendarPage(),
    HabitsPage(),
    FocusPage(),
    CoachPage(),
    LearningPage(),
    QuitPage(),
    NutritionPage(),
    FitnessPage(),
    SettingsPage(),
    PlanHubPage(),
    GardenHubPage(),
    HealthHubPage(),
    MyProfilePage(),
    GoalsPage(),
    MoneyPage(),
    NotesPage(),
    OverviewPage(),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _sidebarScrollController.dispose();
    _lensLeft.dispose();
    _lensTop.dispose();
    _lensWidth.dispose();
    _lensHeight.dispose();
    for (final node in _sidebarFocusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    // A silent Google restore replaced local data: refresh the
    // always-mounted controllers (other pages reload on open).
    ref.listen(
      googleAccountControllerProvider.select((s) => s.restoreGeneration),
      (previous, next) {
        if (previous != null && next > previous) {
          ref.invalidate(tasksControllerProvider);
          ref.invalidate(habitsControllerProvider);
          ref.invalidate(focusControllerProvider);
        }
      },
    );
    final page = ref.watch(selectedPageProvider);
    final group = groupOfPage(page);
    // Select only the live flag: the shell must not rebuild on
    // every focus settings/stats change, only when the
    // mini-player appears or disappears.
    final focusLive = ref.watch(
      focusControllerProvider.select((s) => s.isRunning || s.isPaused),
    );

    // System back walks child → hub → امروز; only امروز exits.
    // Pushed routes (profile, goal detail, sheets) pop normally
    // above this and never reach here.
    return PopScope(
      canPop: page == NavPage.home,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (page != group.hubPage) {
          goToPage(ref, group.hubPage);
        } else {
          goToPage(ref, NavPage.home);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 800;
          // Token-gradient garden background behind the content
          // everywhere; the fake-glass app bar reads over it with
          // no live blur.
          final content = Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              // TickerMode per page: IndexedStack keeps every page
              // alive, so without this the hidden tabs' particle /
              // orb / plant animations keep ticking (and painting
              // into offstage layers) forever. Only the visible
              // page animates.
              child: IndexedStack(
                index: page.index,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    TickerMode(enabled: i == page.index, child: _pages[i]),
                ],
              ),
            ),
          );
          final body = Stack(
            children: [const _GardenShellBackground(), content],
          );
          if (wide) {
            return Shortcuts(
              shortcuts: const {
                SingleActivator(LogicalKeyboardKey.slash): _FocusSearchIntent(),
                SingleActivator(LogicalKeyboardKey.escape):
                    _UnfocusSearchIntent(),
              },
              child: Actions(
                actions: {
                  _FocusSearchIntent: CallbackAction<_FocusSearchIntent>(
                    onInvoke: (_) {
                      // Never steal focus while the user is typing in a
                      // text field (e.g. the nutrition search): `/`
                      // there is the text assistant, not a shortcut.
                      final focused = FocusManager.instance.primaryFocus;
                      if (focused?.context?.widget is EditableText) {
                        return null;
                      }
                      if (_sidebarCollapsed) {
                        setState(() => _sidebarCollapsed = false);
                      }
                      _searchFocusNode.requestFocus();
                      return null;
                    },
                  ),
                  _UnfocusSearchIntent: CallbackAction<_UnfocusSearchIntent>(
                    onInvoke: (_) {
                      _searchFocusNode.unfocus();
                      _clearSearch();
                      return null;
                    },
                  ),
                },
                child: Focus(
                  autofocus: true,
                  child: Scaffold(
                    appBar: gardenAppBar(
                      context: context,
                      title: const _GardenWordmark(),
                      centerTitle: false,
                      actions: const [
                        Padding(
                          padding: EdgeInsetsDirectional.only(end: 16),
                          child: AssistantButton(),
                        ),
                      ],
                    ),
                    body: Row(
                      children: [
                        _sidebar(page),
                        const SizedBox(width: 1),
                        Expanded(
                          child: Column(
                            children: [
                              const WebPreviewBanner(),
                              _superAppSwitcher(page),
                              Expanded(child: body),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          final groupPages = group.pages;
          // Mobile: the background runs full-bleed behind the
          // fake-glass app bar (extendBodyBehindAppBar) so the
          // gradient reads through its translucent fill; the
          // content is pushed down by status bar + app bar.
          //
          // The dock FLOATS OVER the page (owner order): there is
          // deliberately NO Scaffold.bottomNavigationBar reserving
          // a strip. The body runs full-height, content scrolls
          // underneath the glass capsule (frosted by its live
          // blur), and the living background shows around it. To
          // keep the last row reachable, the shell republishes
          // the dock clearance as MediaQuery.padding.bottom for
          // the content subtree; every page adds that to its
          // scroll bottom padding (and FABs lift by it). Pushed
          // routes keep the raw gesture inset, desktop keeps 0.
          final mediaQuery = MediaQuery.of(context);
          final topInset = mediaQuery.padding.top + kToolbarHeight;
          // Keyboard open: dock hides (it must not float above
          // the keyboard over a black void — v6 phone bug) and
          // its clearance drops to zero so content uses the
          // full space above the keyboard.
          final keyboardOpen = mediaQuery.viewInsets.bottom > 0;
          final dockClearance = keyboardOpen
              ? 0.0
              : gardenDockClearance(context, miniPlayerVisible: focusLive);
          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: gardenAppBar(
              context: context,
              // v5: quiet wordmark, not the page name repeated a
              // third time (segmented pill + page header already
              // say it). Theme mode lives in Settings (owner order).
              title: const _GardenWordmark(),
              centerTitle: false,
              actions: [
                const AssistantButton(),
                IconButton(
                  tooltip: s.smNavSearch,
                  icon: const GardenIcon(GardenIcons.search, size: 22),
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => _openSearchSheet(context),
                ),
              ],
            ),
            body: Stack(
              children: [
                const _GardenShellBackground(),
                Padding(
                  padding: EdgeInsets.only(top: topInset),
                  child: Column(
                    children: [
                      const WebPreviewBanner(),
                      _superAppSwitcher(page),
                      // Subgroup navigation: hub first, then the
                      // tab's children. Always visible on child
                      // pages, so the way back to the hub is one
                      // tap and the selected dock tab (the group)
                      // is unambiguous.
                      // «من» has NO inner segmented tabs (owner
                      // order 2026-12-15): پروفایل من is one page
                      // and یادگیری/مربی/تنظیمات open from its
                      // rows; system back returns to the profile.
                      if (groupPages.length > 1 &&
                          group != MobileNavGroup.settings)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: GardenSegmentedPills<NavPage>(
                            values: groupPages,
                            labels: [for (final p in groupPages) p.labelFor(s)],
                            selected: page,
                            onChanged: (selected) => goToPage(ref, selected),
                          ),
                        ),
                      Expanded(
                        child: MediaQuery(
                          data: mediaQuery.copyWith(
                            padding: mediaQuery.padding.copyWith(
                              bottom: dockClearance,
                            ),
                          ),
                          child: content,
                        ),
                      ),
                    ],
                  ),
                ),
                // Floating dock overlay: five tabs, active expands
                // its label. The focus mini-player floats above
                // it (it renders nothing while idle), aligned to
                // the capsule edges. Blur budget (max 2 live
                // layers): the dock normally — the app bar is fake
                // glass; while a session is live the mini-player
                // takes the live layer and the dock drops to fake
                // glass. The dock's own SafeArea keeps it clear
                // of the gesture bar.
                if (!keyboardOpen)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.garden.spacingLg,
                          ),
                          child: const FocusMiniPlayer(),
                        ),
                        GardenFloatingDock(
                          liveBlur: !focusLive,
                          items: [
                            for (final tab in MobileNavGroup.values)
                              GardenFloatingDockItem(
                                icon: tab.icon,
                                selectedIcon: tab.selectedIcon,
                                label: ref
                                    .watch(appStringsProvider)
                                    .navGroupLabel(tab.name),
                                badgeCount: _dockBadgeCount(tab),
                                badgeLabel: _dockBadgeLabel(tab),
                              ),
                          ],
                          selectedIndex: group.index,
                          onSelected: (index) {
                            final tapped = MobileNavGroup.values[index];
                            // «من» always lands on پروفایل من
                            // (like Instagram's profile tab);
                            // other tabs restore their last child.
                            final last = tapped == MobileNavGroup.settings
                                ? tapped.hubPage
                                : ref.read(groupLastPageProvider)[tapped] ??
                                      tapped.hubPage;
                            goToPage(ref, last);
                          },
                          // Agency standard: global quick capture
                          // in at most two taps from anywhere —
                          // one tap on + opens the Persian NL
                          // capture sheet directly, no page hunt.
                          onQuickAdd: () => _openQuickCapture(context),
                          quickAddLabel: ref
                              .watch(appStringsProvider)
                              .quickAddAction,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Superapp app-switcher toolbar (Mohammad's definition via
  /// Jarvis): several complete internal apps inside one app.
  /// One tap switches app; the IndexedStack keeps every page
  /// alive, so no internal app loses its state. Design,
  /// account, search, quick capture, calendar, notifications
  /// and data stay unified in the shell around it. On the
  /// superapp home (امروز) and account area nothing is
  /// selected — home shows only the essentials.
  Widget _superAppSwitcher(NavPage page) {
    final current = superAppOfPage(page);
    final strings = ref.watch(appStringsProvider);
    return Semantics(
      label: strings.switchApps,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Row(
          children: [
            ChoiceChip(
              label: Text(strings.overview),
              selected: page == NavPage.overview,
              onSelected: (_) => goToPage(ref, NavPage.overview),
            ),
            const SizedBox(width: 8),
            for (final app in SuperApp.values) ...[
              ChoiceChip(
                label: Text(strings.superAppShort(app.name)),
                tooltip: strings.superAppFull(app.name),
                selected: app == current,
                onSelected: (_) => goToPage(
                  ref,
                  ref.read(superAppLastPageProvider)[app] ?? app.homePage,
                ),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }

  /// Global quick-capture sheet (agency standard, ≤2 taps):
  /// the same Persian natural-language bar as Today, with
  /// editable parsed chips, reachable from every page via the
  /// dock +. Creating closes the sheet; the task lands in the
  /// day plan and Today reflects it immediately.
  Future<void> _openQuickCapture(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          GardenSpace.page,
          GardenSpace.s16,
          GardenSpace.page,
          GardenSpace.s16 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ref.read(appStringsProvider).quickCapture,
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: GardenSpace.s8),
            Text(ref.read(appStringsProvider).quickCaptureHint),
            const SizedBox(height: GardenSpace.s16),
            QuickAddBar(onCreated: () => Navigator.of(sheetContext).pop()),
          ],
        ),
      ),
    );
  }

  /// Mobile search sheet: the same real search the desktop
  /// sidebar runs ([_searchHitsFor] over tasks/habits/exercises),
  /// preserved from the old dock search island. A hit closes the
  /// sheet and navigates to the owning page.
  Future<void> _openSearchSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _MobileSearchSheet(
        search: (query) => _searchHitsFor(query, watch: false),
        onHit: (hit) => goToPage(ref, hit.page),
      ),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    if (_searchQuery.isNotEmpty) {
      setState(() => _searchQuery = '');
    }
  }

  /// Real search over tasks (titles), habits (titles) and the
  /// exercise bank (names). Nothing here is fake: a hit navigates
  /// to the page that owns the item (exercise → fitness). Shared
  /// by the desktop sidebar ([_searchQuery]) and the mobile
  /// search sheet ([_openSearchSheet]).
  /// Dock count badges (v4): thirsty plants on باغ, today's
  /// open tasks on برنامه. Real data only; zero hides the badge.
  int _dockBadgeCount(MobileNavGroup tab) {
    final now = DateTime.now();
    switch (tab) {
      case MobileNavGroup.growth:
        final habits =
            ref.watch(habitsControllerProvider).valueOrNull ?? const [];
        return habits
            .where(
              (p) =>
                  resolvePlantState(
                    checkedDays: p.checkedDays,
                    targetPerWeek: p.habit.targetPerWeek,
                    createdAt: p.habit.createdAt,
                    now: now,
                  ).thirsty &&
                  !p.reserve.protectsToday(now: now),
            )
            .length;
      case MobileNavGroup.work:
        final tasks =
            ref.watch(tasksControllerProvider).valueOrNull?.tasks ?? const [];
        return tasks
            .where(
              (t) =>
                  !t.completed &&
                  t.dueAt != null &&
                  t.dueAt!.year == now.year &&
                  t.dueAt!.month == now.month &&
                  t.dueAt!.day == now.day,
            )
            .length;
      default:
        return 0;
    }
  }

  String? _dockBadgeLabel(MobileNavGroup tab) {
    final count = _dockBadgeCount(tab);
    if (count == 0) return null;
    final strings = ref.read(appStringsProvider);
    final number = strings.number(count);
    return switch (tab) {
      MobileNavGroup.growth => '$number ${strings.thirstyPlants}',
      MobileNavGroup.work => '$number ${strings.todayTasks}',
      _ => null,
    };
  }

  List<NavSearchHit> _searchHitsFor(String rawQuery, {bool watch = true}) {
    final q = rawQuery.trim();
    if (q.isEmpty) return [];
    final hits = <NavSearchHit>[];
    // The mobile sheet builds outside the shell's Consumer build,
    // so it must read snapshots instead of registering watches
    // against the shell element from a route builder.
    final tasks =
        (watch
                ? ref.watch(tasksControllerProvider)
                : ref.read(tasksControllerProvider))
            .valueOrNull
            ?.tasks ??
        [];
    for (final t in tasks) {
      if (t.title.contains(q)) {
        hits.add(
          NavSearchHit(
            t.title,
            s.navTasks,
            GardenIcons.checkCircleOutline,
            NavPage.tasks,
          ),
        );
      }
    }
    final habits =
        (watch
                ? ref.watch(habitsControllerProvider)
                : ref.read(habitsControllerProvider))
            .valueOrNull ??
        [];
    for (final h in habits) {
      if (h.habit.title.contains(q)) {
        hits.add(
          NavSearchHit(
            h.habit.title,
            s.habitsSegment,
            GardenIcons.loop,
            NavPage.habits,
          ),
        );
      }
    }
    final money =
        (watch
                ? ref.watch(moneyTransactionsProvider)
                : ref.read(moneyTransactionsProvider))
            .valueOrNull ??
        [];
    for (final tx in money) {
      if (tx.note.contains(q) || tx.category.contains(q)) {
        hits.add(
          NavSearchHit(
            tx.note.isEmpty ? tx.category : tx.note,
            ref.read(appStringsProvider).appMoney,
            GardenIcons.savingsOutlined,
            NavPage.money,
          ),
        );
      }
    }
    final notes =
        (watch ? ref.watch(lifeNotesProvider) : ref.read(lifeNotesProvider))
            .valueOrNull ??
        [];
    for (final note in notes) {
      if (note.title.contains(q) || note.body.contains(q)) {
        hits.add(
          NavSearchHit(
            note.title,
            ref.read(appStringsProvider).note,
            GardenIcons.editNoteOutlined,
            NavPage.notes,
          ),
        );
      }
    }
    for (final e in seedExercises) {
      if (e.nameFa.contains(q)) {
        hits.add(
          NavSearchHit(
            e.nameFa,
            s.smFitness,
            GardenIcons.fitnessCenter,
            NavPage.fitness,
          ),
        );
      }
    }
    return hits.take(6).toList();
  }

  Widget _sidebar(NavPage page) {
    final collapsed = _sidebarCollapsed;
    final searchActive = _searchQuery.trim().isNotEmpty;
    final hits = searchActive
        ? _searchHitsFor(_searchQuery)
        : const <NavSearchHit>[];
    // v5: re-measure the lens after this build (page change,
    // collapse toggle, search open/close all move the active item).
    _scheduleSidebarLensMeasure();
    final tokens = _sidebarTokens;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : tokens.motionFast,
      curve: tokens.motionCurve,
      width: collapsed ? 76 : 264,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Dark-forest ground in BOTH themes: the garden island
          // lives at the bottom and shows through a gradient veil
          // — opaque forest at the top where the text sits, open
          // in the middle where the island breathes.
          Container(color: tokens.forest950),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ExcludeSemantics(
              child: SizedBox(
                height: 170,
                width: double.infinity,
                child: Image.asset(
                  // v4 calm-luxury: photographic river stones /
                  // silk under the sidebar veil.
                  'assets/images/garden/bg_dusk.webp',
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  // Decorative: a missing asset falls back to the
                  // plain forest ground + veils, never a crash.
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    tokens.forest950,
                    tokens.forest950.withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          // BOTTOM scrim: the top veil fades to transparent at
          // the bottom, where the island band (170px) sits — and
          // where the last section + Settings + profile live.
          // Unselected sage labels there would wash out over the
          // bright island. This second veil ramps forest 950 back
          // up to 88% opaque at the very bottom, so every label
          // in the lower sidebar sits on dark, in both themes.
          // The island still breathes in the middle band.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    tokens.forest950.withValues(alpha: 0.55),
                    tokens.forest950.withValues(alpha: 0.88),
                  ],
                  stops: const [0.45, 0.75, 1.0],
                ),
              ),
            ),
          ),
          // The sliding lens — one spring-driven indicator for
          // the active item, behind the content, above the scene.
          // Its rect is measured from the active item's RenderBox
          // (_measureSidebarLens); it springs on a page change and
          // snaps while the sidebar scrolls.
          AnimatedBuilder(
            animation: Listenable.merge([
              _lensLeft,
              _lensTop,
              _lensWidth,
              _lensHeight,
            ]),
            builder: (context, _) {
              if (!_sidebarLensReady) return const SizedBox.shrink();
              return Positioned(
                left: _lensLeft.value,
                top: _lensTop.value,
                width: _lensWidth.value,
                height: _lensHeight.value,
                child: Container(
                  key: const ValueKey('sidebar-lens'),
                  decoration: BoxDecoration(
                    // Contrast: a light glass fill would vanish
                    // over the bright island the veil exposes at
                    // the bottom. A forest 950 scrim (85%) keeps
                    // the cream selected label and moss icon AA
                    // anywhere in the sidebar; the moss border
                    // keeps the pill readable on the dark top
                    // rows, where the scrim nearly matches the
                    // ground.
                    color: tokens.forest950.withValues(alpha: 0.85),
                    // No hairline border (owner hard rule).
                    borderRadius: BorderRadius.circular(
                      collapsed ? tokens.radiusCapsule : tokens.radiusSmall,
                    ),
                  ),
                ),
              );
            },
          ),
          Column(
            key: _sidebarContentKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 12, 12),
                child: Row(
                  children: [
                    if (!collapsed)
                      Expanded(
                        child: Text(
                          s.smAppTitle,
                          // Decorative Kaghaz accent (no digits in
                          // the title); Pinar fallback via tokens.
                          style: tokens.decorativeStyle(
                            fontSize: 20,
                            color: tokens.cream,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                    IconButton(
                      tooltip: collapsed
                          ? s.smSidebarExpand
                          : s.smSidebarCollapse,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: GardenIcon(
                        collapsed
                            ? GardenIcons.chevronLeft
                            : GardenIcons.chevronRight,
                        color: tokens.sage200,
                      ),
                      onPressed: () =>
                          setState(() => _sidebarCollapsed = !collapsed),
                    ),
                  ],
                ),
              ),
              if (!collapsed) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: TextStyle(
                      color: tokens.cream,
                      fontFamily: tokens.bodyFontFamily,
                      fontFamilyFallback: tokens.bodyFontFamilyFallback,
                    ),
                    decoration: InputDecoration(
                      hintText: s.smSidebarSearchHint,
                      hintStyle: TextStyle(
                        color: tokens.sage200,
                        fontFamily: tokens.bodyFontFamily,
                        fontFamilyFallback: tokens.bodyFontFamilyFallback,
                      ),
                      prefixIcon: GardenIcon(
                        GardenIcons.search,
                        color: tokens.sage200,
                        size: 20,
                      ),
                      suffixIcon: searchActive
                          ? IconButton(
                              tooltip: s.smNavSearchClose,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              icon: GardenIcon(
                                GardenIcons.close,
                                color: tokens.sage200,
                                size: 18,
                              ),
                              onPressed: _clearSearch,
                            )
                          // The `/` shortcut chip, shown while
                          // idle — tapping it focuses the search,
                          // same as pressing `/`. The tap area is
                          // a full 48dp square around the chip.
                          : GestureDetector(
                              onTap: () => _searchFocusNode.requestFocus(),
                              child: SizedBox(
                                width: 48,
                                height: 48,
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tokens.cream.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '/',
                                      style: TextStyle(
                                        color: tokens.sage200,
                                        fontFamily: tokens.bodyFontFamily,
                                        fontFamilyFallback:
                                            tokens.bodyFontFamilyFallback,
                                        // 12sp floor (Track B sweep:
                                        // no UI text below caption).
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                      filled: true,
                      // Dark fake glass over the opaque forest
                      // top veil: cream/sage text stays AA.
                      fillColor: tokens.glassFill,
                      border: _glassSearchBorder(tokens.glassBorder),
                      enabledBorder: _glassSearchBorder(tokens.glassBorder),
                      focusedBorder: _glassSearchBorder(tokens.moss400),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: tokens.spacingLg,
                        vertical: tokens.spacingMd,
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                if (searchActive)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: hits.isEmpty
                        ? Text(
                            s.smSidebarSearchNoResults,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: tokens.sage200,
                                  fontFamily: tokens.bodyFontFamily,
                                  fontFamilyFallback:
                                      tokens.bodyFontFamilyFallback,
                                ),
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final hit in hits)
                                NavSearchHitTile(
                                  hit: hit,
                                  onDark: true,
                                  onTap: () {
                                    _searchFocusNode.unfocus();
                                    _clearSearch();
                                    goToPage(ref, hit.page);
                                  },
                                ),
                            ],
                          ),
                  ),
                const SizedBox(height: 8),
              ] else
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                  child: IconButton(
                    tooltip: s.smSidebarSearchHint,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: GardenIcon(GardenIcons.search, color: tokens.cream),
                    onPressed: () => setState(() => _sidebarCollapsed = false),
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _sidebarScrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < desktopNavSectionsFor(s).length; i++)
                        ..._desktopSection(
                          desktopNavSectionsFor(s)[i],
                          i,
                          page,
                          collapsed,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _SidebarItem(
                key: _sidebarItemKeys[NavPage.settings],
                item: NavPage.settings,
                selected: NavPage.settings == page,
                collapsed: collapsed,
                focusNode: _sidebarFocusNodes[NavPage.settings]!,
                onTap: () => goToPage(ref, NavPage.settings),
                onArrowKey: (down) => _moveSidebarFocus(NavPage.settings, down),
              ),
              _profileRow(collapsed),
              SizedBox(height: tokens.spacingSm),
            ],
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _glassSearchBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(_sidebarTokens.radiusCapsule),
    borderSide: BorderSide(color: color),
  );

  List<Widget> _desktopSection(
    DesktopNavSection section,
    int index,
    NavPage page,
    bool collapsed,
  ) {
    final holdsCurrentPage = section.pages.contains(page);
    final expanded = !_collapsedSections.contains(index) || holdsCurrentPage;
    final widgets = <Widget>[];
    if (section.title != null && !collapsed) {
      widgets.add(
        InkWell(
          onTap: () {
            setState(() {
              if (_collapsedSections.contains(index)) {
                _collapsedSections.remove(index);
              } else {
                _collapsedSections.add(index);
              }
            });
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                _sidebarTokens.spacingLg,
                _sidebarTokens.spacingLg,
                _sidebarTokens.spacingLg,
                _sidebarTokens.spacingSm,
              ),
              child: Row(
                children: [
                  Text(
                    section.title!,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: _sidebarTokens.sage200,
                      fontFamily: _sidebarTokens.bodyFontFamily,
                      fontFamilyFallback: _sidebarTokens.bodyFontFamilyFallback,
                    ),
                  ),
                  const Spacer(),
                  GardenIcon(
                    expanded ? GardenIcons.expandLess : GardenIcons.expandMore,
                    size: 20,
                    color: _sidebarTokens.sage200,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    // Collapsed sidebar shows every section's icons (tooltips carry
    // the labels); expanded mode respects the section's collapse.
    if (expanded || collapsed) {
      for (final p in section.pages) {
        widgets.add(
          _SidebarItem(
            key: _sidebarItemKeys[p],
            item: p,
            selected: p == page,
            collapsed: collapsed,
            focusNode: _sidebarFocusNodes[p]!,
            onTap: () => goToPage(ref, p),
            onArrowKey: (down) => _moveSidebarFocus(p, down),
          ),
        );
      }
    }
    return widgets;
  }

  /// ArrowUp/ArrowDown in the sidebar: moves keyboard focus to the
  /// next/previous VISIBLE item in display order (collapsed
  /// sections are skipped — their focus nodes are unattached).
  void _moveSidebarFocus(NavPage from, bool down) {
    final order = _sidebarOrder;
    final i = order.indexOf(from);
    for (var step = 1; step <= order.length; step++) {
      final candidate =
          order[(i + (down ? step : -step) + order.length * 2) % order.length];
      final node = _sidebarFocusNodes[candidate];
      if (node != null && node.context != null) {
        node.requestFocus();
        return;
      }
    }
  }

  Widget _profileRow(bool collapsed) {
    final tokens = _sidebarTokens;
    // The user's real identity in the sidebar header: own
    // photo (→ Google photo → placeholder) and the name they
    // set, falling back to the Google name.
    final localName = ref
        .watch(localProfileProvider)
        .valueOrNull
        ?.displayName
        .trim();
    final googleName = ref
        .watch(googleAccountControllerProvider.select((s) => s.account))
        ?.label;
    final displayName = (localName != null && localName.isNotEmpty)
        ? localName
        : (googleName ?? s.smUserName);
    final row = InkWell(
      onTap: () => goToPage(ref, NavPage.meHub),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacingLg,
          vertical: tokens.spacingMd,
        ),
        child: Row(
          mainAxisAlignment: collapsed
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            const ProfileAvatar(size: 36),
            if (!collapsed) ...[
              SizedBox(width: tokens.spacingLg),
              Expanded(
                child: Text(
                  displayName,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tokens.cream,
                    fontFamily: tokens.bodyFontFamily,
                    fontFamilyFallback: tokens.bodyFontFamilyFallback,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GardenIcon(
                GardenIcons.chevronLeft,
                color: tokens.sage200,
                size: 18,
              ),
            ],
          ],
        ),
      ),
    );
    // Collapsed: the name is hidden, so the tooltip carries it
    // (same pattern as the collapsed sidebar items).
    if (collapsed) {
      return Tooltip(message: displayName, child: row);
    }
    return row;
  }
}

/// Mobile search sheet content. Stateful so the text controller
/// lives exactly as long as the sheet route (including its exit
/// animation) and is disposed by the framework, never while the
/// field can still rebuild.
class _MobileSearchSheet extends ConsumerStatefulWidget {
  const _MobileSearchSheet({required this.search, required this.onHit});

  final List<NavSearchHit> Function(String query) search;
  final ValueChanged<NavSearchHit> onHit;

  @override
  ConsumerState<_MobileSearchSheet> createState() => _MobileSearchSheetState();
}

class _MobileSearchSheetState extends ConsumerState<_MobileSearchSheet> {
  AppStrings get s => ref.read(appStringsProvider);

  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _choose(NavSearchHit hit) {
    Navigator.of(context).pop();
    widget.onHit(hit);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final hits = widget.search(_query);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                onSubmitted: (_) {
                  if (hits.isNotEmpty) _choose(hits.first);
                },
                decoration: InputDecoration(
                  hintText: s.smMobileSearchHint,
                  prefixIcon: const GardenIcon(GardenIcons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: s.smNavSearchClose,
                          icon: const GardenIcon(GardenIcons.close),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          onPressed: () {
                            _controller.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: 12),
              if (_query.trim().isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(s.smMobileSearchHint),
                )
              else if (hits.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(s.smSidebarSearchNoResults),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final hit in hits)
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: NavSearchHitTile(
                            hit: hit,
                            onTap: () => _choose(hit),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One desktop sidebar row. The sliding lens is the only selected
/// indicator; this row adds the hover wash (pointer only, cream
/// 6% — weaker than the lens so the lens stays dominant on the
/// dark-forest sidebar), 1.03x icon on hover, a 2px moss focus
/// ring and ArrowUp/Down focus movement (roving tabindex: only
/// the active item is in Tab order). The [GlobalKey] is the
/// measurement anchor for the lens. Cream label, sage icon,
/// moss icon when selected — AA on the forest ground in both
/// themes.
class _SidebarItem extends ConsumerStatefulWidget {
  const _SidebarItem({
    super.key,
    required this.item,
    required this.selected,
    required this.collapsed,
    required this.focusNode,
    required this.onTap,
    required this.onArrowKey,
  });

  final NavPage item;
  final bool selected;
  final bool collapsed;
  final FocusNode focusNode;
  final VoidCallback onTap;

  /// true = ArrowDown/next, false = ArrowUp/previous.
  final ValueChanged<bool> onArrowKey;

  @override
  ConsumerState<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends ConsumerState<_SidebarItem> {
  AppStrings get s => ref.read(appStringsProvider);

  bool _hovered = false;
  bool _focused = false;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      widget.onArrowKey(true);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      widget.onArrowKey(false);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      widget.onTap();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final item = widget.item;
    final tokens = _sidebarTokens;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final tile = Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.spacingSm, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(tokens.radiusSmall),
        clipBehavior: Clip.antiAlias,
        child: Focus(
          focusNode: widget.focusNode,
          skipTraversal: !widget.selected,
          onFocusChange: (v) => setState(() => _focused = v),
          onKeyEvent: _onKey,
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: InkWell(
              onTap: widget.onTap,
              // The explicit Focus above owns keyboard focus;
              // the InkWell must not add a second tab stop.
              canRequestFocus: false,
              child: AnimatedContainer(
                duration: reduceMotion ? Duration.zero : tokens.motionFast,
                curve: tokens.motionCurve,
                decoration: BoxDecoration(
                  color: _hovered
                      ? tokens.cream.withValues(alpha: 0.06)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(tokens.radiusSmall),
                  border: _focused
                      ? Border.all(color: tokens.moss400, width: 2)
                      : null,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spacingLg,
                    vertical: tokens.spacingMd,
                  ),
                  child: Row(
                    mainAxisAlignment: widget.collapsed
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: [
                      AnimatedScale(
                        scale: _hovered && !reduceMotion ? 1.03 : 1.0,
                        duration: reduceMotion
                            ? Duration.zero
                            : tokens.motionFast,
                        curve: tokens.motionCurve,
                        child: GardenIcon(
                          widget.selected ? item.selectedIcon : item.icon,
                          color: widget.selected
                              ? tokens.moss400
                              : tokens.sage200,
                        ),
                      ),
                      if (!widget.collapsed) ...[
                        SizedBox(width: tokens.spacingLg),
                        Expanded(
                          child: Text(
                            item.labelFor(s),
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: tokens.cream,
                                  fontFamily: tokens.bodyFontFamily,
                                  fontFamilyFallback:
                                      tokens.bodyFontFamilyFallback,
                                  fontWeight: widget.selected
                                      ? FontWeight.w500
                                      : null,
                                ),
                            overflow: TextOverflow.ellipsis,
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
    if (widget.collapsed) {
      return Tooltip(message: item.labelFor(s), child: tile);
    }
    return tile;
  }
}

/// Quiet brand wordmark for the app bar (v5): leaf glyph in a
/// small glass chip + «مدیریت زندگی» in Pinar. Replaces the repeated
/// page title; the page header carries the page name once.
class _GardenWordmark extends ConsumerWidget {
  const _GardenWordmark();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GardenLiquidSurface(
          level: GardenMaterialLevel.content,
          radius: BorderRadius.circular(11),
          shadowLevel: 0,
          child: SizedBox(
            width: 34,
            height: 34,
            child: GardenIcon(
              GardenIcons.ecoOutlined,
              size: 19,
              color: tokens.primary,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
          ref.watch(appStringsProvider).lifeManagement,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.titleStyle().copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          ),
        ),
      ],
    );
  }
}

/// Shell background: a calm token gradient — mist into a sage
/// tint in light mode, forest 950 into forest 800 in dark mode.
/// No image, no live blur; the fake-glass app bar and dock read
/// over it, and semantic text colours keep AA on every stop
/// (forest 950 on mist/sage, cream on both forests). Isolated in
/// a [RepaintBoundary] so page scrolling never repaints it.
class _GardenShellBackground extends StatelessWidget {
  const _GardenShellBackground();

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final colors = tokens.pageGradientColors;
    return Positioned.fill(
      child: RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ),
          ),
        ),
      ),
    );
  }
}
