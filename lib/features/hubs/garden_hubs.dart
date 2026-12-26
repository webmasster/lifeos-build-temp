import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/logic/dates.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../fitness/fitness_controller.dart';
import '../focus/focus_controller.dart';
import '../goals/goals_controller.dart';
import '../habits/garden_page.dart';
import '../nutrition/nutrition_controller.dart';
import '../onboarding/personalization_page.dart';
import '../profile/profile_page.dart';
import '../quit/quit_controller.dart';
import '../tasks/program_garden_widgets.dart'
    show GardenProgramBackground, programClayImage;
import '../tasks/tasks_controller.dart';
import 'day_timeline_section.dart';
import 'garden_v2_kit.dart';

/// Living Garden hub pages (Steps 2–3): the landing surface of
/// each tab — برنامه، باغ، سلامت، من — plus the goals destination
/// (goals previously lived only as a coach section + home card).
///
/// Hubs are real navigation surfaces: every card goes somewhere
/// real and carries a live count/status from the existing
/// providers. No dead cards, no invented numbers — loading shows
/// «…», failure shows the load-error line, zero shows zero.
///
/// Tab mapping (see nav_model.dart for the full contract):
/// برنامه → tasks/calendar/goals/focus · باغ → habits/quit ·
/// سلامت → fitness/nutrition · من → profile (pushed route)/
/// learning/coach/settings.
///
/// Personalization (Track A2): modules the user deselected in
/// onboarding / «شخصی‌سازی باغ» hide their hub card here and the
/// remaining cards follow the user's pick order
/// ([orderHubCards]). تقویم, پروفایل, تنظیمات and the garden
/// itself are never hideable, so every hub keeps a way back to
/// re-enabling modules; data and routes are untouched.

String _fa(int value) => toPersianDigits(value.toString());

/// Count line from an [AsyncValue]: real number when loaded,
/// honest placeholders while loading / on error.
String _countLine<T>(AsyncValue<T> async, String Function(T value) describe) {
  return async.when(
    loading: () => Fa.hubLoading,
    error: (_, __) => Fa.loadError,
    data: describe,
  );
}

/// Filters out deselected modules and orders the rest by the
/// user's pick order (personalization, Track A2). Cards with a
/// null module are always visible and keep their slot.
List<Widget> _visibleCards(
  PersonalizationState personalization,
  List<({GardenModule? module, Widget card})> items,
) {
  final visible = items
      .where(
        (item) =>
            item.module == null || personalization.isEnabled(item.module!),
      )
      .toList();
  return orderHubCards(visible, personalization.enabledModules);
}

/// v6 page ground behind the hub BigCards (same quiet stone /
/// charcoal as Today and برنامه pages).
class _GardenPageBackground extends StatelessWidget {
  const _GardenPageBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GardenProgramBackground(child: child);
}

class _HubScaffold extends StatelessWidget {
  const _HubScaffold({
    required this.title,
    required this.subtitle,
    required this.children,
    this.hero,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  /// Full v6 mesh hero replacing the title block.
  final Widget? hero;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final now = DateTime.now();
    return _GardenPageBackground(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          GardenSpace.page,
          GardenSpace.s16,
          GardenSpace.page,
          // + floating-dock clearance (shell republishes it as
          // MediaQuery padding.bottom); content scrolls under
          // the chrome-glass dock.
          GardenSpace.s24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          GardenV2Entrance(
            index: 0,
            child:
                hero ??
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quiet Jalali eyebrow, one title, one quiet
                    // subtitle — v6 hierarchy by size/colour only.
                    Text(
                      '${jalaliWeekdayName(now)}، ${formatJalali(now)}',
                      style: context.gardenV6
                          .quietLabelStyle(tokens)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: GardenSpace.s4),
                    Text(
                      title,
                      style: tokens
                          .titleStyle(color: context.gardenV6.onCard)
                          .copyWith(
                            fontSize: 27,
                            fontWeight: FontWeight.w700,
                            height: 1.45,
                          ),
                    ),
                    Text(
                      subtitle,
                      style: context.gardenV6.quietLabelStyle(tokens),
                    ),
                  ],
                ),
          ),
          const SizedBox(height: GardenSpace.s20),
          // Sibling cards sit cardGap apart; a section header
          // child adds its own top padding to reach sectionGap
          // before it and keeps sectionHeaderGap under it.
          for (var i = 0; i < children.length; i++) ...[
            GardenV2Entrance(index: i + 1, child: children[i]),
            if (i + 1 < children.length)
              const SizedBox(height: GardenSpace.cardGap),
          ],
        ],
      ),
    );
  }
}

/// One hub destination card: icon disc, title, live status line,
/// forward chevron (mirrored for RTL by [GardenDirectionalIcon]).
class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.status,
    required this.onTap,
    this.clayName,
  });

  final GardenIconData icon;
  final Color accent;
  final String title;
  final String status;
  final VoidCallback onTap;

  /// 3D clay object for this destination (v6); falls back to the
  /// outline glyph on a quiet ground disc when absent.
  final String? clayName;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    // One semantic button for the whole card (title + live
    // status), announced exactly once via BigCard's label.
    return BigCard(
      onTap: onTap,
      semanticLabel: '$title، $status',
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            if (clayName != null)
              programClayImage(clayName!, size: 56)
            else
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: v6.tileGround,
                  shape: BoxShape.circle,
                ),
                child: GardenIcon(icon, color: accent, size: 24),
              ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: tokens
                        .titleStyle(color: v6.onCard)
                        .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(status, style: v6.quietLabelStyle(tokens)),
                ],
              ),
            ),
            const SizedBox(width: GardenSpace.s8),
            GardenDirectionalIcon(
              icon: GardenIcons.chevronRight,
              size: 18,
              color: v6.faintText,
            ),
          ],
        ),
      ),
    );
  }
}

/// برنامه hub: mesh hero with today's remaining count as the
/// giant number, today's timeline, then destination BigCards
/// with live status. Declutter (v8): the hero segmented switch
/// and the clay-tile row repeated the same four destinations
/// the shell tabs and the cards below already carry — removed;
/// each destination keeps its card entry with live status.
class PlanHubPage extends ConsumerWidget {
  const PlanHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final tasksAsync = ref.watch(tasksControllerProvider);
    final goalsAsync = ref.watch(goalsControllerProvider);
    final focus = ref.watch(focusControllerProvider);
    final personalization = ref.watch(personalizationProvider);
    final today = dayEpoch(DateTime.now());
    final now = DateTime.now();

    // Hero facts: today's remaining tasks (due today + open
    // overdue), active goals, today's focus minutes. Loading /
    // error stay honest placeholders, never invented zeros.
    final tasks = tasksAsync.valueOrNull?.tasks;
    final todayTasks = tasks
        ?.where(
          (t) =>
              (t.dueAt != null && dayEpoch(t.dueAt!) == today) ||
              (!t.completed && t.dueAt != null && dayEpoch(t.dueAt!) < today),
        )
        .toList();
    final remainingToday = todayTasks?.where((t) => !t.completed).length;
    final doneToday = todayTasks?.where((t) => t.completed).length;

    final heroValue = tasksAsync.isLoading && remainingToday == null
        ? '…'
        : tasksAsync.hasError || remainingToday == null
        ? '—'
        : _fa(remainingToday);
    final heroLabel = tasksAsync.hasError
        ? Fa.loadError
        : remainingToday == 0
        ? 'کارهای امروزت تموم شده'
        : 'کار روی مسیر امروزت مونده';

    return _HubScaffold(
      title: Fa.navPlan,
      subtitle: Fa.hubPlanSubtitle,
      hero: MeshHero(
        value: heroValue,
        eyebrow: '${jalaliWeekdayName(now)}، ${formatJalali(now)}',
        label: heroLabel,
        child: todayTasks != null && todayTasks.isNotEmpty
            ? GradientProgressBar(
                value: (doneToday ?? 0) / todayTasks.length,
                semanticLabel: 'پیشرفت کارهای امروز',
              )
            : null,
      ),
      children: [
        // Day view first (Structured pattern): today's timeline,
        // then the destination cards below it.
        const DayTimelineSection(),
        // cardGap (12, from the scaffold) + 16 = sectionGap (28)
        // before the header; the scaffold's 12 under it is the
        // sectionHeaderGap.
        const Padding(
          padding: EdgeInsets.only(top: GardenSpace.s16),
          child: GardenV2SectionHeader(title: 'بخش‌های برنامه‌ت'),
        ),
        ..._visibleCards(personalization, [
          (
            module: GardenModule.tasks,
            card: _HubCard(
              icon: NavPage.tasks.icon,
              accent: tokens.pine600,
              title: Fa.navTasks,
              clayName: 'book',
              status: _countLine(tasksAsync, (value) {
                final open = value.tasks.where((t) => !t.completed).length;
                final overdue = value.tasks
                    .where(
                      (t) =>
                          !t.completed &&
                          t.dueAt != null &&
                          dayEpoch(t.dueAt!) < today,
                    )
                    .length;
                return overdue > 0
                    ? '${_fa(open)} ${Fa.hubOpenTasks} • '
                          '${_fa(overdue)} ${Fa.overdueLabel}'
                    : '${_fa(open)} ${Fa.hubOpenTasks}';
              }),
              onTap: () => goToPage(ref, NavPage.tasks),
            ),
          ),
          (
            // تقویم is never hideable (see personalization doc).
            module: null,
            card: _HubCard(
              icon: NavPage.calendar.icon,
              accent: tokens.riverText,
              title: Fa.navCalendar,
              clayName: 'calendar',
              status: _countLine(tasksAsync, (value) {
                final thisWeek = value.tasks
                    .where(
                      (t) =>
                          !t.completed &&
                          t.dueAt != null &&
                          dayEpoch(t.dueAt!) >= today &&
                          dayEpoch(t.dueAt!) < today + 7,
                    )
                    .length;
                return '${_fa(thisWeek)} ${Fa.hubDueThisWeek}';
              }),
              onTap: () => goToPage(ref, NavPage.calendar),
            ),
          ),
          (
            module: GardenModule.goals,
            card: _HubCard(
              icon: NavPage.goals.icon,
              accent: tokens.amberText,
              title: Fa.goals,
              clayName: 'goal_mountain',
              status: _countLine(goalsAsync, (goals) {
                final active = goals.where((g) => !g.isComplete).length;
                return '${_fa(active)} ${Fa.hubActiveGoals}';
              }),
              onTap: () => goToPage(ref, NavPage.goals),
            ),
          ),
          (
            module: GardenModule.focus,
            card: _HubCard(
              icon: NavPage.focus.icon,
              accent: tokens.riverText,
              title: Fa.navFocus,
              clayName: 'clock',
              status: focus.loading
                  ? Fa.hubLoading
                  : focus.error != null
                  ? Fa.loadError
                  : focus.isRunning || focus.isPaused
                  ? Fa.todayFocusRunning
                  : '${_fa(focus.todayMinutes)} '
                        '${Fa.hubFocusTodayMinutes}',
              onTap: () => goToPage(ref, NavPage.focus),
            ),
          ),
        ]),
      ],
    );
  }
}

/// باغ hub: the garden island itself (Step 4) — habit plants
/// over the living background — with quit (weed clearing) kept
/// reachable as the footer card under the garden. Quit status is
/// a neutral count only — never a habit name (discreet mode).
class GardenHubPage extends ConsumerWidget {
  const GardenHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final quitAsync = ref.watch(quitControllerProvider);
    final personalization = ref.watch(personalizationProvider);
    final status = _countLine(quitAsync, (state) {
      if (state.stats.isEmpty) return Fa.hubNoDataYet;
      return '${_fa(state.stats.length)} ${Fa.hubQuitTracked} • '
          '${_fa(state.longestStreakDays)} ${Fa.streakSuffix}';
    });

    // ترک عادت deselected in personalization: footer card hides,
    // the garden itself always stays (re-enable in settings).
    if (!personalization.isEnabled(GardenModule.quit)) {
      return const GardenPage();
    }
    return GardenPage(
      footer: Semantics(
        container: true,
        button: true,
        label: '${Fa.navQuit}، $status',
        onTap: () => goToPage(ref, NavPage.quit),
        child: ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GardenRadius.card),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  tokens.forest800.withValues(alpha: 0.92),
                  tokens.forest950.withValues(alpha: 0.94),
                ],
              ),
              boxShadow: tokens.shadowsFor(2),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => goToPage(ref, NavPage.quit),
                borderRadius: BorderRadius.circular(GardenRadius.card),
                splashColor: tokens.moss400.withValues(alpha: 0.14),
                highlightColor: Colors.transparent,
                focusColor: tokens.moss400.withValues(alpha: 0.18),
                child: Padding(
                  padding: const EdgeInsets.all(GardenSpace.cardPadding),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        Container(
                          width: GardenSpace.s48,
                          height: GardenSpace.s48,
                          decoration: BoxDecoration(
                            color: tokens.berry.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: GardenIcon(
                            NavPage.quit.icon,
                            size: GardenIcon.medium,
                            color: tokens.cream,
                          ),
                        ),
                        const SizedBox(width: GardenSpace.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                Fa.navQuit,
                                style: tokens
                                    .titleStyle(color: tokens.cream)
                                    .copyWith(height: 1.6),
                              ),
                              Text(
                                'پاک‌سازی علف‌های هرز باغ • $status',
                                style: tokens
                                    .bodySmallStyle(color: tokens.sage200)
                                    .copyWith(height: 1.7),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: GardenSpace.s12),
                        Container(
                          width: GardenSpace.s40,
                          height: GardenSpace.s40,
                          decoration: BoxDecoration(
                            color: tokens.sage200.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: GardenDirectionalIcon(
                            icon: GardenIcons.chevronRight,
                            size: GardenIcon.small,
                            color: tokens.sage200,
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

/// سلامت hub: mesh hero with this week's real session count as
/// the giant number, then one destination BigCard per section
/// with clay objects and live status (v8: no duplicate tile
/// grid above the cards).
class HealthHubPage extends ConsumerWidget {
  const HealthHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final fitnessAsync = ref.watch(fitnessControllerProvider);
    final nutritionAsync = ref.watch(nutritionControllerProvider);
    final personalization = ref.watch(personalizationProvider);

    final now = DateTime.now();
    final weekStart = dayEpoch(now) - 6;
    final fitness = fitnessAsync.valueOrNull;
    final weeklySessions = fitness?.sessions
        .where((s) => dayEpoch(s.startedAt) >= weekStart)
        .length;

    final cards = _visibleCards(personalization, [
      (
        module: GardenModule.fitness,
        card: _HubCard(
          icon: NavPage.fitness.icon,
          accent: tokens.mossText,
          clayName: 'dumbbell',
          title: Fa.navFitness,
          status: _countLine(fitnessAsync, (state) {
            if (state.sessions.isEmpty && state.streak == 0) {
              return Fa.hubNoDataYet;
            }
            return '${_fa(state.streak)} ${Fa.hubFitnessStreak}';
          }),
          onTap: () => goToPage(ref, NavPage.fitness),
        ),
      ),
      (
        module: GardenModule.nutrition,
        card: _HubCard(
          icon: NavPage.nutrition.icon,
          accent: tokens.riverText,
          clayName: 'apple',
          title: Fa.navNutrition,
          status: _countLine(nutritionAsync, (state) {
            if (state.today.isEmpty) return Fa.hubNoDataYet;
            return '${_fa(state.totals.kcal.round())} '
                '${Fa.hubNutritionToday}';
          }),
          onTap: () => goToPage(ref, NavPage.nutrition),
        ),
      ),
    ]);

    return _HubScaffold(
      title: Fa.navHealthTab,
      subtitle: Fa.hubHealthSubtitle,
      hero: MeshHero(
        // Segment above already says «سلامت» (v8 declutter).
        eyebrow: '${jalaliWeekdayName(now)}، ${formatJalali(now)}',
        trailing: programClayImage('heart', size: 56),
        value: fitnessAsync.isLoading && weeklySessions == null
            ? '…'
            : fitnessAsync.hasError || weeklySessions == null
            ? '—'
            : _fa(weeklySessions),
        label: fitnessAsync.hasError
            ? Fa.loadError
            : weeklySessions == 0
            ? 'جلسهٔ ورزش در ۷ روز گذشته؛ اولین جلسه منتظر توئه'
            : 'جلسهٔ ورزش در ۷ روز گذشته',
      ),
      children: cards.isEmpty
          ? [
              // Both health modules deselected: honest empty
              // state with the way back, never a blank hub.
              _HubCard(
                icon: GardenIcons.ecoOutlined,
                accent: tokens.pine600,
                clayName: 'heart',
                title: 'بخش‌های سلامت پنهانن',
                status: 'از شخصی‌سازی باغ برشون گردون',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const PersonalizationPage(),
                  ),
                ),
              ),
            ]
          // v8 declutter: the clay-tile grid repeated the same
          // destinations as the cards below it (ورزش twice,
          // تغذیه twice). One card per destination, with its
          // live status; sleep keeps its entry as a card.
          : [
              ...cards,
              _HubCard(
                icon: GardenIcons.bedtimeOutlined,
                accent: tokens.riverText,
                clayName: 'sleep_moon',
                title: 'خواب و بیداری',
                status: 'ساعت خواب‌وبیداریت',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const ProfilePage(),
                  ),
                ),
              ),
            ],
    );
  }
}
