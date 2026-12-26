import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/quit/quit_logic.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../garden_growth/clay_art.dart';
import '../garden_growth/garden_plant_art.dart';
import '../hubs/garden_v2_kit.dart';
import 'quit_controller.dart';
import 'quit_detail_page.dart';
import 'quit_editor_sheet.dart';
import 'quit_repository.dart';

/// Quit Tracker tab, v6 «Iconly style»: segmented pill sections,
/// a mesh hero carrying the longest current clean streak as the
/// giant real number, then BigCards per quit (plant on a soft
/// well, bold clean-days number, gradient milestone progress,
/// clay shield). Screen-time logs and trigger stats keep their
/// exact data and flows. PIN lock unchanged in behaviour.
class QuitPage extends ConsumerWidget {
  const QuitPage({super.key});

  void _openEditor(BuildContext context, [QuitHabit? quit]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => QuitEditorSheet(quit: quit),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final section = ref.watch(selectedQuitSectionProvider);
    final async = ref.watch(quitControllerProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s16,
            GardenSpace.page,
            GardenSpace.s48 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Text(
              strings.navQuit,
              style: tokens
                  .titleStyle(color: v6.onCard)
                  .copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: GardenSpace.s16),
            SegmentedPillToggle<int>(
              values: const [0, 1, 2],
              labels: [
                strings.quitSectionQuits,
                strings.quitSectionScreen,
                strings.quitSectionStats,
              ],
              selected: section,
              onChanged: (value) =>
                  ref.read(selectedQuitSectionProvider.notifier).state = value,
            ),
            const SizedBox(height: GardenSpace.s20),
            async.when(
              loading: () => const GardenV2Skeleton(rows: 4),
              error: (e, _) => GardenV2Error(
                onRetry: () =>
                    ref.read(quitControllerProvider.notifier).refresh(),
              ),
              data: (state) {
                if (state.hasPin && !state.unlocked) {
                  return _PinLockView(lockRemaining: state.lockRemaining);
                }
                if (section == 1) {
                  return _ScreenSection(
                    state: state,
                    onAdd: () => _openEditor(context),
                  );
                }
                if (section == 2) {
                  return _StatsSection(
                    state: state,
                    onAdd: () => _openEditor(context),
                  );
                }
                return _QuitsSection(
                  state: state,
                  onAdd: () => _openEditor(context),
                  onEdit: (q) => _openEditor(context, q),
                  onOpen: (q) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QuitDetailPage(quitId: q.id),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: section == 0
          ? Padding(
              padding: EdgeInsets.only(bottom: gardenFabBottomPadding(context)),
              child: Semantics(
                container: true,
                button: true,
                label: strings.addQuit,
                onTap: () => _openEditor(context),
                child: ExcludeSemantics(
                  child: GardenPressable(
                    child: Material(
                      color: v6.cta,
                      shape: const CircleBorder(),
                      elevation: 4,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _openEditor(context),
                        child: SizedBox.square(
                          dimension: GardenV6Tokens.quickAddSize,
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
              ),
            )
          : null,
    );
  }
}

/// PIN lock screen for the quit module.
class _PinLockView extends ConsumerStatefulWidget {
  const _PinLockView({required this.lockRemaining});

  final Duration? lockRemaining;

  @override
  ConsumerState<_PinLockView> createState() => _PinLockViewState();
}

class _PinLockViewState extends ConsumerState<_PinLockView> {
  AppStrings get strings => ref.read(appStringsProvider);
  final _pinController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    final pin = _pinController.text.trim();
    if (!isValidPin(pin)) {
      setState(() => _error = strings.quitPinEnter);
      return;
    }
    final ok = await ref.read(quitControllerProvider.notifier).unlock(pin);
    if (!mounted) return;
    if (!ok) {
      setState(() => _error = strings.quitPinWrong);
      _pinController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final locked = widget.lockRemaining != null;
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: ClayArt(
              asset: GardenClay.quitShield,
              fallbackIcon: GardenIcons.lockOutlined,
              size: 96,
            ),
          ),
          const SizedBox(height: GardenSpace.s12),
          Text(
            strings.quitPinTitle,
            textAlign: TextAlign.center,
            style: tokens
                .titleStyle(color: v6.onCard)
                .copyWith(fontWeight: FontWeight.w700, fontSize: 19),
          ),
          const SizedBox(height: GardenSpace.s8),
          Text(
            locked ? strings.quitPinLocked : strings.quitPinSubtitle,
            textAlign: TextAlign.center,
            style: v6.quietLabelStyle(tokens),
          ),
          const SizedBox(height: GardenSpace.s20),
          TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 4,
            enabled: !locked,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              labelText: strings.quitPinEnter,
              errorText: _error,
              counterText: '',
            ),
            onSubmitted: (_) => _unlock(),
          ),
          const SizedBox(height: GardenSpace.s16),
          BlackPillButton(
            label: strings.openWord,
            icon: GardenIcons.lockOpenOutlined,
            onPressed: locked ? null : _unlock,
          ),
        ],
      ),
    );
  }
}

class _QuitsSection extends ConsumerWidget {
  const _QuitsSection({
    required this.state,
    required this.onAdd,
    required this.onEdit,
    required this.onOpen,
  });

  final QuitState state;
  final VoidCallback onAdd;
  final void Function(QuitHabit) onEdit;
  final void Function(QuitHabit) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    if (state.stats.isEmpty) {
      // One card (v8): no «۰» hero repeating the empty card.
      return BigCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: ClayArt(
                asset: GardenClay.quitShield,
                fallbackIcon: GardenIcons.ecoOutlined,
                size: 88,
              ),
            ),
            const SizedBox(height: GardenSpace.s16),
            Text(
              strings.noQuits,
              textAlign: TextAlign.center,
              style: tokens
                  .titleStyle(color: v6.onCard)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: GardenSpace.s8),
            Text(
              strings.noQuitsHint,
              textAlign: TextAlign.center,
              style: v6.quietLabelStyle(tokens),
            ),
            const SizedBox(height: GardenSpace.s20),
            BlackPillButton(
              label: strings.addQuit,
              icon: GardenIcons.add,
              onPressed: onAdd,
            ),
          ],
        ),
      );
    }
    final longest = state.stats
        .map((s) => s.current)
        .reduce((a, b) => a >= b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MeshHero(
          eyebrow: strings.longestCurrentStreakEyebrow,
          value: '${strings.number(longest.inDays)} ${strings.dayUnit}',
          label: strings.cleanGrowingSlipKeepsHistory,
          semanticLabel:
              '${strings.longestStreakIsPrefix} ${strings.streakShort(longest)} ${strings.isWord}',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ClayArt(
                asset: GardenClay.flameStreak,
                fallbackIcon: GardenIcons.localFireDepartmentOutlined,
                size: 30,
              ),
              const SizedBox(width: GardenSpace.s8),
              Flexible(
                child: Text(
                  '${strings.number(state.stats.length)} ${strings.activeQuitsSuffix}',
                  style: v6
                      .quietLabelStyle(tokens, color: v6.onMesh)
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.sectionGap),
        for (final s in state.stats)
          _QuitCard(
            stats: s,
            discreet: state.discreet,
            onOpen: () => onOpen(s.quit),
            onEdit: () => onEdit(s.quit),
          ),
      ],
    );
  }
}

class _QuitCard extends ConsumerWidget {
  const _QuitCard({
    required this.stats,
    required this.discreet,
    required this.onOpen,
    required this.onEdit,
  });

  final QuitStats stats;
  final bool discreet;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final quit = stats.quit;
    final name = quit.shownName(discreet);
    return Padding(
      padding: const EdgeInsets.only(bottom: GardenSpace.cardGap),
      child: BigCard(
        padding: const EdgeInsets.all(GardenSpace.s16),
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 88,
                  child: ClayWell(
                    height: 88,
                    child: GardenPlantArt(
                      stage: plantStageForTotalCheckIns(stats.current.inDays),
                      size: 80,
                    ),
                  ),
                ),
                const SizedBox(width: GardenSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens
                            .subtitleStyle(color: v6.onCard)
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            toPersianDigits(stats.current.inDays.toString()),
                            style: v6.bigValueStyle(tokens),
                          ),
                          const SizedBox(width: GardenSpace.s8),
                          Flexible(
                            child: Text(
                              strings.cleanDayWord,
                              style: v6.quietLabelStyle(tokens),
                            ),
                          ),
                        ],
                      ),
                      if (quit.isTemplate)
                        Padding(
                          padding: const EdgeInsets.only(top: GardenSpace.s4),
                          child: GardenV6Pill(label: strings.readyTemplateTag),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const GardenIcon(GardenIcons.editOutlined),
                  tooltip: strings.editQuit,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                ),
              ],
            ),
            const SizedBox(height: GardenSpace.s16),
            if (stats.next != null) ...[
              GradientProgressBar(
                value: stats.milestoneFraction,
                semanticLabel: '${strings.quitNextMilestone}: ${strings.milestoneLabel(stats.next!.hours)}',
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(
                '${strings.quitNextMilestone}: ${strings.milestoneLabel(stats.next!.hours)}',
                style: v6.quietLabelStyle(tokens),
              ),
            ] else
              Text(strings.quitAllMilestones, style: v6.quietLabelStyle(tokens)),
            if (!discreet && quit.costPerDay > 0) ...[
              const SizedBox(height: GardenSpace.s4),
              Text(
                '${strings.quitMoneySaved}: ${strings.money((stats.moneySavedNow).round())}',
                style: v6.quietLabelStyle(tokens),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScreenSection extends ConsumerWidget {
  const _ScreenSection({required this.state, required this.onAdd});

  final QuitState state;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final screenQuits = state.stats
        .where((s) => s.quit.type == QuitType.screen)
        .toList();
    if (screenQuits.isEmpty) {
      return BigCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.makeScreenQuitFirst,
              textAlign: TextAlign.center,
              style: v6.quietLabelStyle(tokens),
            ),
            const SizedBox(height: GardenSpace.s20),
            BlackPillButton(
              label: strings.addQuit,
              icon: GardenIcons.add,
              onPressed: onAdd,
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(strings.quitScreenNote, style: v6.quietLabelStyle(tokens)),
        const SizedBox(height: GardenSpace.s16),
        for (final s in screenQuits)
          _ScreenLogCard(
            stats: s,
            totals: state.screenTotals[s.quit.id],
            discreet: state.discreet,
          ),
      ],
    );
  }
}

class _ScreenLogCard extends ConsumerStatefulWidget {
  const _ScreenLogCard({
    required this.stats,
    required this.totals,
    required this.discreet,
  });

  final QuitStats stats;
  final ({int phoneMinutes, int socialMinutes, int opens, int days})? totals;
  final bool discreet;

  @override
  ConsumerState<_ScreenLogCard> createState() => _ScreenLogCardState();
}

class _ScreenLogCardState extends ConsumerState<_ScreenLogCard> {
  AppStrings get strings => ref.read(appStringsProvider);
  late final TextEditingController _phone;
  late final TextEditingController _social;
  late final TextEditingController _opens;

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController();
    _social = TextEditingController();
    _opens = TextEditingController();
  }

  @override
  void dispose() {
    _phone.dispose();
    _social.dispose();
    _opens.dispose();
    super.dispose();
  }

  int _parse(TextEditingController c) {
    return int.tryParse(c.text.trim().replaceAll('\u066c', '')) ?? 0;
  }

  Future<void> _save() async {
    await ref
        .read(quitControllerProvider.notifier)
        .logScreen(
          quitId: widget.stats.quit.id,
          day: DateTime.now(),
          phoneMinutes: _parse(_phone),
          socialMinutes: _parse(_social),
          opens: _parse(_opens),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitScreenSaved)));
    _phone.clear();
    _social.clear();
    _opens.clear();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final quit = widget.stats.quit;
    final totals = widget.totals;
    String fa(int n) => strings.number(n);
    return Padding(
      padding: const EdgeInsets.only(bottom: GardenSpace.cardGap),
      child: BigCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const ClayArt(
                  asset: GardenClay.sun,
                  fallbackIcon: GardenIcons.wbSunnyOutlined,
                  size: 44,
                ),
                const SizedBox(width: GardenSpace.s12),
                Expanded(
                  child: Text(
                    quit.shownName(widget.discreet),
                    style: tokens
                        .subtitleStyle(color: v6.onCard)
                        .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
                  ),
                ),
              ],
            ),
            const SizedBox(height: GardenSpace.s16),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: strings.quitScreenPhoneLabel,
              ),
            ),
            const SizedBox(height: GardenSpace.s12),
            TextField(
              controller: _social,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: strings.quitScreenSocialLabel,
              ),
            ),
            const SizedBox(height: GardenSpace.s12),
            TextField(
              controller: _opens,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: strings.quitScreenOpensLabel,
              ),
            ),
            const SizedBox(height: GardenSpace.s16),
            BlackPillButton(label: strings.save, onPressed: _save),
            const SizedBox(height: GardenSpace.s12),
            Text(
              totals != null
                  ? '${strings.quitScreenLast7}: ${fa(totals.phoneMinutes)} '
                        '${strings.phoneMinutesSummary}, '
                        '${fa(totals.socialMinutes)} '
                        '${strings.socialMinutesSummary}, ${fa(totals.opens)} '
                        '${strings.opensSummarySuffix} '
                        '(${fa(totals.days)} ${strings.recordedDaysSuffix})'
                  : strings.quitScreenNoLogs,
              style: v6.quietLabelStyle(tokens),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsSection extends ConsumerWidget {
  const _StatsSection({required this.state, required this.onAdd});

  final QuitState state;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    if (state.stats.isEmpty) {
      return BigCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.quitStatsEmpty,
              textAlign: TextAlign.center,
              style: v6.quietLabelStyle(tokens),
            ),
            const SizedBox(height: GardenSpace.s20),
            BlackPillButton(
              label: strings.addQuit,
              icon: GardenIcons.add,
              onPressed: onAdd,
            ),
          ],
        ),
      );
    }
    String fa(int n) => strings.number(n);
    final bestOverall = state.stats
        .map((s) => s.best)
        .reduce((a, b) => a >= b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MeshHero(
          eyebrow: strings.quitBestStreak,
          value: '${strings.number(bestOverall.inDays)} ${strings.dayUnit}',
          label: strings.bestStreakNeverTaken,
          semanticLabel:
              '${strings.quitBestStreak}: ${strings.streakShort(bestOverall)}',
          child: const Center(
            child: ClayArt(
              asset: GardenClay.trophy,
              fallbackIcon: GardenIcons.emojiEventsOutlined,
              size: 56,
            ),
          ),
        ),
        const SizedBox(height: GardenSpace.sectionGap),
        for (final s in state.stats)
          Padding(
            padding: const EdgeInsets.only(bottom: GardenSpace.cardGap),
            child: BigCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const ClayArt(
                        asset: GardenClay.leaf,
                        fallbackIcon: GardenIcons.ecoOutlined,
                        size: 44,
                      ),
                      const SizedBox(width: GardenSpace.s12),
                      Expanded(
                        child: Text(
                          s.quit.shownName(state.discreet),
                          style: tokens
                              .subtitleStyle(color: v6.onCard)
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: GardenSpace.s12),
                  _StatRow(strings.quitCurrentStreak, strings.streakShort(s.current)),
                  _StatRow(strings.quitBestStreak, strings.streakShort(s.best)),
                  _StatRow(strings.quitSlipsCount, fa(s.slipCount)),
                  _StatRow(strings.quitUrgesCount, fa(s.urgeCount)),
                  if (!state.discreet && s.quit.costPerDay > 0)
                    _StatRow(strings.quitMoneySaved, strings.money((s.moneySavedNow).round())),
                  if (!state.discreet && s.quit.minutesPerDay > 0)
                    _StatRow(
                      strings.quitTimeSaved,
                      strings.savedTime(s.timeSavedMinutesNow),
                    ),
                  const SizedBox(height: GardenSpace.s12),
                  Text(
                    strings.quitTriggerSummaryTitle,
                    style: tokens
                        .subtitleStyle(color: v6.onCard)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: GardenSpace.s4),
                  Builder(
                    builder: (context) {
                      final summary = state.triggerSummaries[s.quit.id];
                      final style = v6.quietLabelStyle(tokens);
                      if (summary == null) {
                        return Text(strings.quitTriggerNotEnough, style: style);
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (summary.topTrigger != null)
                            Text(
                              '${strings.quitTopTrigger}: '
                              '${summary.topTrigger} '
                              '(${fa(summary.topTriggerCount)} ${strings.timesSuffix})',
                              style: style,
                            ),
                          Text(
                            '${strings.quitNightSlips}: ${fa(summary.nightSlips)}',
                            style: style,
                          ),
                          if (summary.averageMood != null)
                            Text(
                              '${strings.quitAverageMood}: '
                              '${toPersianDigits(summary.averageMood!.toStringAsFixed(1))}',
                              style: style,
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GardenSpace.s4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: v6.quietLabelStyle(tokens))),
          const SizedBox(width: GardenSpace.s12),
          Text(
            value,
            style: v6
                .quietLabelStyle(tokens, color: v6.onCard)
                .copyWith(fontWeight: FontWeight.w700, fontSize: 14.5),
          ),
        ],
      ),
    );
  }
}
