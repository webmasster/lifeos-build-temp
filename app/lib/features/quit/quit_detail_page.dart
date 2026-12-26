import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/quit/quit_logic.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../garden_growth/clay_art.dart';
import '../habits/habits_controller.dart';
import 'quit_controller.dart';
import 'quit_editor_sheet.dart';
import 'quit_repository.dart';
import 'replacement_picker_sheet.dart';
import 'slip_sheet.dart';
import 'urge_page.dart';

/// Quit detail, v6 «Iconly style»: mesh hero with the giant real
/// clean-days number and clay shield, care StatFacts (clean days /
/// best record / savings — all real), live timer BigCard, one
/// BlackPill support CTA, then milestones (gradient progress +
/// clay trophy), reasons, replacement, rewards and events as
/// BigCards. A slip resets the timer but keeps history; copy stays
/// neutral and respectful throughout.
class QuitDetailPage extends ConsumerStatefulWidget {
  const QuitDetailPage({required this.quitId, super.key, this.now});

  final String quitId;

  /// Clock seam for golden tests (live timer seconds);
  /// production leaves it null and ticks every second.
  final DateTime? now;

  @override
  ConsumerState<QuitDetailPage> createState() => _QuitDetailPageState();
}

class _QuitDetailPageState extends ConsumerState<QuitDetailPage> {
  AppStrings get strings => ref.read(appStringsProvider);
  Timer? _timer;
  late DateTime _now = widget.now ?? DateTime.now();
  QuitHabit? _quit;
  List<QuitEvent> _events = const [];
  List<QuitReward> _rewards = const [];
  bool _loading = true;
  bool _loadFailed = false;
  bool _notFound = false;

  @override
  void initState() {
    super.initState();
    if (widget.now == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _now = DateTime.now());
      });
    }
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(quitRepositoryProvider);
    setState(() {
      _loading = true;
      _loadFailed = false;
      _notFound = false;
    });
    try {
      final quit = await repo.getQuit(widget.quitId);
      if (quit == null) {
        setState(() {
          _notFound = true;
          _loading = false;
        });
        return;
      }
      final events = await repo.listEvents(widget.quitId);
      final rewards = await repo.listRewards(widget.quitId);
      if (!mounted) return;
      setState(() {
        _quit = quit;
        _events = events;
        _rewards = rewards;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  Future<void> _openEditor() async {
    if (_quit == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => QuitEditorSheet(quit: _quit),
    );
    await _load();
    await ref.read(quitControllerProvider.notifier).refresh();
  }

  Future<void> _openSlipSheet() async {
    if (_quit == null) return;
    final recorded = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SlipSheet(quit: _quit!),
    );
    if (recorded == true) {
      await _load();
      await ref.read(quitControllerProvider.notifier).refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.quitSlipRecorded)));
    }
  }

  Future<void> _recordUrge() async {
    await ref
        .read(quitControllerProvider.notifier)
        .recordUrge(quitId: widget.quitId);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitUrgeRecorded)));
  }

  Future<void> _openUrgePage() async {
    if (_quit == null) return;
    final recorded = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => UrgePage(quit: _quit!)),
    );
    if (recorded == true) {
      await _load();
      await ref.read(quitControllerProvider.notifier).refresh();
    }
  }

  Future<void> _openReplacementPicker() async {
    if (_quit == null) return;
    final choice = await showReplacementPicker(
      context,
      currentHabitId: _quit!.replacementHabitId,
    );
    if (choice == null || !mounted) return;
    await ref
        .read(quitControllerProvider.notifier)
        .setReplacement(quitId: _quit!.id, choice: choice);
    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitReplacementLinked)));
  }

  Future<void> _unlinkReplacement() async {
    if (_quit == null) return;
    final quit = _quit!;
    final controller = ref.read(quitControllerProvider.notifier);
    await controller.setReplacement(quitId: quit.id);
    await _load();
    if (!mounted) return;
    showGardenUndoSnackBar(
      context,
      message: strings.quitReplacementUnlinked,
      onUndo: () async {
        final repo = ref.read(quitRepositoryProvider);
        final current = await repo.getQuit(quit.id);
        if (current == null) return;
        await repo.updateQuit(
          current.copyWith(replacementHabitId: quit.replacementHabitId),
        );
        await controller.refresh();
        await _load();
      },
    );
  }

  Future<void> _checkInReplacement(String habitId) async {
    await ref.read(quitControllerProvider.notifier).checkInReplacement(habitId);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitReplacementCheckedIn)));
  }

  Future<void> _addReward() async {
    final titleController = TextEditingController();
    final costController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        final v6 = context.gardenV6;
        return AlertDialog(
          backgroundColor: v6.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
          ),
          title: Text(
            strings.quitAddReward,
            style: context.garden.headlineStyle(color: v6.onCard),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VoiceOrTypeField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: strings.quitRewardTitleLabel,
                ),
              ),
              const SizedBox(height: GardenSpace.s16),
              TextField(
                controller: costController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.quitRewardCostLabel,
                ),
              ),
            ],
          ),
          actions: [
            GardenButton(
              label: strings.cancel,
              kind: GardenButtonKind.ghost,
              // Same-row law: match the 56dp save pill.
              height: GardenV6Tokens.ctaHeight,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            BlackPillButton(
              label: strings.save,
              expand: false,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
    if (result != true) return;
    final cost = double.tryParse(
      costController.text.trim().replaceAll('\u066c', ''),
    );
    if (cost == null || cost <= 0) return;
    await ref
        .read(quitControllerProvider.notifier)
        .addReward(
          quitId: widget.quitId,
          title: titleController.text.trim(),
          cost: cost,
        );
    await _load();
  }

  Future<void> _deleteQuit() async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(quitControllerProvider.notifier);
    final snapshot = await controller.deleteQuit(widget.quitId);
    if (!mounted) return;
    Navigator.of(context).pop();
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: strings.quitDeletedMessage,
      onUndo: () => controller.restoreQuit(snapshot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final quitState = ref.watch(quitControllerProvider).valueOrNull;
    final discreet = quitState?.discreet ?? true;
    final quit = _quit;

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.background,
        foregroundColor: v6.onCard,
        elevation: 0,
        title: Text(
          quit == null ? strings.navQuit : quit.shownName(discreet),
          style: tokens
              .titleStyle(color: v6.onCard)
              .copyWith(fontWeight: FontWeight.w700, fontSize: 19),
        ),
        actions: [
          if (quit != null)
            IconButton(
              onPressed: _openEditor,
              icon: const GardenIcon(GardenIcons.editOutlined),
              tooltip: strings.editQuit,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          if (quit != null)
            IconButton(
              onPressed: _deleteQuit,
              icon: const GardenIcon(GardenIcons.deleteOutlined),
              tooltip: strings.delete,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: _loading
            ? const SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: GardenSkeletonPage(),
              )
            : _loadFailed
            ? _messageBlock(
                context,
                strings.loadError,
                actionLabel: strings.todayRetry,
                onAction: _load,
              )
            : _notFound || quit == null
            ? _messageBlock(context, strings.quitNotFound)
            : _buildBody(context, quit, discreet),
      ),
    );
  }

  Widget _messageBlock(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GardenSpace.page),
        child: BigCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: ClayArt(
                  asset: GardenClay.leaf,
                  fallbackIcon: GardenIcons.ecoOutlined,
                  size: 72,
                ),
              ),
              const SizedBox(height: GardenSpace.s12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: v6
                    .quietLabelStyle(tokens, color: v6.onCard)
                    .copyWith(fontSize: 15),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: GardenSpace.s16),
                BlackPillButton(label: actionLabel, onPressed: onAction),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Text(
      title,
      style: tokens
          .subtitleStyle(color: v6.onCard)
          .copyWith(fontWeight: FontWeight.w700, fontSize: 18),
    );
  }

  Widget _buildBody(BuildContext context, QuitHabit quit, bool discreet) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final slips = _events
        .where((e) => e.isSlip)
        .map((e) => e.happenedAt)
        .toList();
    final current = currentStreak(quit.startAt, slips, _now);
    final best = bestStreak(quit.startAt, slips, _now);
    final start = streakStart(quit.startAt, slips);
    final reached = reachedMilestones(current, start, _now);
    final next = nextMilestone(current);
    final money = moneySaved(current, quit.costPerDay);
    final time = timeSavedMinutes(current, quit.minutesPerDay);
    final urges = _events.where((e) => e.isUrge).length;
    final showMoney = !discreet && quit.costPerDay > 0;
    final showTime = !discreet && quit.minutesPerDay > 0;

    final (savingsValue, savingsLabel, savingsClay, savingsIcon) = showMoney
        ? (
            strings.money((money).round()),
            strings.quitMoneySaved,
            GardenClay.flower,
            GardenIcons.savingsOutlined,
          )
        : showTime
        ? (
            strings.savedTime(time),
            strings.quitTimeSaved,
            GardenClay.sun,
            GardenIcons.scheduleOutlined,
          )
        : (
            toPersianDigits(urges.toString()),
            strings.quitUrgesCount,
            GardenClay.lotus,
            GardenIcons.selfImprovementOutlined,
          );

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        GardenSpace.page,
        GardenSpace.s16,
        GardenSpace.page,
        GardenSpace.s48,
      ),
      children: [
        MeshHero(
          eyebrow: quit.shownName(discreet),
          value: '${strings.number(current.inDays)} ${strings.dayUnit}',
          label: strings.cleanGrowingStepsCounted,
          semanticLabel:
              '${quit.shownName(discreet)}, '
              '${strings.number(current.inDays)} ${strings.cleanDayWord}',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ClayArt(
                asset: GardenClay.quitShield,
                fallbackIcon: GardenIcons.ecoOutlined,
                size: 44,
              ),
              const SizedBox(width: GardenSpace.s12),
              const ClayArt(
                asset: GardenClay.flameStreak,
                fallbackIcon: GardenIcons.localFireDepartmentOutlined,
                size: 44,
              ),
              const SizedBox(width: GardenSpace.s12),
              Flexible(
                child: Text(
                  strings.streakShort(current),
                  style: v6
                      .quietLabelStyle(tokens, color: v6.onMesh)
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
        if (quit.isTemplate) ...[
          const SizedBox(height: GardenSpace.cardGap),
          BigCard(
            child: Text(
              strings.quitTemplateNote,
              style: v6.quietLabelStyle(tokens),
            ),
          ),
        ],
        const SizedBox(height: GardenSpace.sectionGap),
        // Care overview: clean days / best record / savings.
        LayoutBuilder(
          builder: (context, constraints) {
            final tiles = <Widget>[
              StatFact(
                label: strings.quitCurrentStreak,
                value:
                    '${strings.number(current.inDays)} ${strings.cleanDayWord}',
                trailing: const ClayArt(
                  asset: GardenClay.leaf,
                  fallbackIcon: GardenIcons.ecoOutlined,
                  size: 36,
                ),
              ),
              StatFact(
                label: strings.quitBestStreak,
                value: '${strings.number(best.inDays)} ${strings.dayUnit}',
                trailing: const ClayArt(
                  asset: GardenClay.trophy,
                  fallbackIcon: GardenIcons.emojiEventsOutlined,
                  size: 36,
                ),
              ),
              StatFact(
                label: savingsLabel,
                value: savingsValue,
                trailing: ClayArt(
                  asset: savingsClay,
                  fallbackIcon: savingsIcon,
                  size: 36,
                ),
              ),
            ];
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final minTileWidth = 150 * scale;
            if (constraints.maxWidth >=
                minTileWidth * 3 + GardenSpace.cardGap * 2) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < tiles.length; i++) ...[
                      if (i > 0) const SizedBox(width: GardenSpace.cardGap),
                      Expanded(child: tiles[i]),
                    ],
                  ],
                ),
              );
            }
            if (constraints.maxWidth >=
                minTileWidth * 2 + GardenSpace.cardGap) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: tiles[0]),
                        const SizedBox(width: GardenSpace.cardGap),
                        Expanded(child: tiles[1]),
                      ],
                    ),
                  ),
                  const SizedBox(height: GardenSpace.cardGap),
                  tiles[2],
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < tiles.length; i++) ...[
                  if (i > 0) const SizedBox(height: GardenSpace.cardGap),
                  tiles[i],
                ],
              ],
            );
          },
        ),
        const SizedBox(height: GardenSpace.cardGap),
        // Live timer + the full honest ledger.
        BigCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.quitCurrentStreak,
                textAlign: TextAlign.center,
                style: v6.quietLabelStyle(tokens),
              ),
              const SizedBox(height: GardenSpace.s8),
              Semantics(
                liveRegion: false,
                label:
                    '${strings.quitCurrentStreak}: '
                    '${strings.number(current.inDays)} ${strings.dayUnit}',
                child: ExcludeSemantics(
                  child: Text(
                    strings.streakFull(current),
                    textAlign: TextAlign.center,
                    style: v6.bigValueStyle(tokens).copyWith(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(
                '${strings.quitBestStreak}: ${strings.streakShort(best)}',
                textAlign: TextAlign.center,
                style: v6
                    .quietLabelStyle(tokens, color: v6.onCard)
                    .copyWith(fontSize: 14.5),
              ),
              if (showMoney && showTime) ...[
                const SizedBox(height: GardenSpace.s4),
                Text(
                  '${strings.quitTimeSaved}: ${strings.savedTime(time)}',
                  textAlign: TextAlign.center,
                  style: v6.quietLabelStyle(tokens),
                ),
              ],
              const SizedBox(height: GardenSpace.s8),
              Text(
                '${strings.quitSlipsCount}: '
                '${toPersianDigits(slips.length.toString())} — '
                '${strings.quitUrgesCount}: '
                '${toPersianDigits(urges.toString())}',
                textAlign: TextAlign.center,
                style: v6.quietLabelStyle(tokens),
              ),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.s16),
        BlackPillButton(
          label: strings.quitUrgeButton,
          icon: GardenIcons.selfImprovementOutlined,
          onPressed: _openUrgePage,
        ),
        const SizedBox(height: GardenSpace.s8),
        Row(
          children: [
            Expanded(
              child: GardenButton(
                label: strings.quitRecordUrge,
                icon: GardenIcons.checkCircleOutlined,
                kind: GardenButtonKind.secondary,
                expand: true,
                onPressed: _recordUrge,
              ),
            ),
            const SizedBox(width: GardenSpace.s8),
            Expanded(
              child: GardenButton(
                label: strings.quitRecordSlip,
                icon: GardenIcons.noteAddOutlined,
                kind: GardenButtonKind.secondary,
                expand: true,
                onPressed: _openSlipSheet,
              ),
            ),
          ],
        ),
        const SizedBox(height: GardenSpace.sectionGap),
        Row(
          children: [
            const ClayArt(
              asset: GardenClay.trophy,
              fallbackIcon: GardenIcons.emojiEventsOutlined,
              size: 40,
            ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(child: _sectionTitle(context, strings.quitMilestones)),
          ],
        ),
        const SizedBox(height: GardenSpace.s12),
        BigCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (next != null) ...[
                GradientProgressBar(
                  value: milestoneProgress(current),
                  semanticLabel:
                      '${strings.quitNextMilestone}: ${strings.milestoneLabel(next.hours)}',
                ),
                const SizedBox(height: GardenSpace.s8),
                Text(
                  '${strings.quitNextMilestone}: ${strings.milestoneLabel(next.hours)}',
                  style: v6.quietLabelStyle(tokens),
                ),
              ] else
                Text(
                  strings.quitAllMilestones,
                  style: v6.quietLabelStyle(tokens),
                ),
              const SizedBox(height: GardenSpace.s12),
              Wrap(
                spacing: GardenSpace.s8,
                runSpacing: GardenSpace.s8,
                children: [
                  for (final m in quitMilestones)
                    _MilestonePill(
                      label: strings.milestoneLabel(m.hours),
                      reached: reached.any((r) => r.milestone == m),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (quit.reasons.isNotEmpty) ...[
          const SizedBox(height: GardenSpace.sectionGap),
          _sectionTitle(context, strings.quitReasonsLabel),
          const SizedBox(height: GardenSpace.s12),
          BigCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ClayArt(
                  asset: GardenClay.heart,
                  fallbackIcon: GardenIcons.favoriteOutlined,
                  size: 44,
                ),
                const SizedBox(width: GardenSpace.s12),
                Expanded(
                  child: Text(
                    quit.reasons,
                    style: v6
                        .quietLabelStyle(tokens, color: v6.onCard)
                        .copyWith(fontSize: 15, height: 1.8),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: GardenSpace.sectionGap),
        _buildReplacementCard(context, quit),
        const SizedBox(height: GardenSpace.sectionGap),
        Row(
          children: [
            const ClayArt(
              asset: GardenClay.flower,
              fallbackIcon: GardenIcons.localFloristOutlined,
              size: 40,
            ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(child: _sectionTitle(context, strings.quitRewardsTitle)),
            if (_rewards.isNotEmpty)
              TextButton.icon(
                onPressed: _addReward,
                icon: const GardenIcon(GardenIcons.add),
                label: Text(strings.quitAddReward),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              ),
          ],
        ),
        const SizedBox(height: GardenSpace.s12),
        if (_rewards.isEmpty)
          BigCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(strings.quitNoRewards, style: v6.quietLabelStyle(tokens)),
                const SizedBox(height: GardenSpace.s12),
                GardenButton(
                  label: strings.quitAddReward,
                  icon: GardenIcons.add,
                  kind: GardenButtonKind.secondary,
                  expand: true,
                  onPressed: _addReward,
                ),
              ],
            ),
          )
        else
          for (final reward in _rewards) ...[
            _RewardTile(
              reward: reward,
              moneySavedNow: money,
              onBuy: () async {
                await ref
                    .read(quitControllerProvider.notifier)
                    .purchaseReward(reward.id);
                await _load();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(strings.quitRewardBought)),
                  );
                }
              },
            ),
            const SizedBox(height: GardenSpace.cardGap),
          ],
        const SizedBox(height: GardenSpace.sectionGap),
        _sectionTitle(context, strings.quitEventsTitle),
        const SizedBox(height: GardenSpace.s12),
        if (_events.isEmpty)
          BigCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(strings.quitNoEvents, style: v6.quietLabelStyle(tokens)),
                const SizedBox(height: GardenSpace.s12),
                GardenButton(
                  label: strings.quitUrgeButton,
                  icon: GardenIcons.selfImprovementOutlined,
                  kind: GardenButtonKind.secondary,
                  expand: true,
                  onPressed: _openUrgePage,
                ),
              ],
            ),
          )
        else
          for (final event in _events) ...[
            BigCard(
              padding: const EdgeInsets.symmetric(
                horizontal: GardenSpace.s16,
                vertical: GardenSpace.s8,
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: ClayArt(
                  asset: event.isSlip ? GardenClay.rainCloud : GardenClay.sun,
                  fallbackIcon: event.isSlip
                      ? GardenIcons.replayOutlined
                      : GardenIcons.checkCircleOutlined,
                  size: 40,
                ),
                title: Text(
                  event.isSlip ? strings.quitSlipEvent : strings.quitUrgeEvent,
                  style: tokens
                      .subtitleStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatJalali(event.happenedAt),
                      style: v6.quietLabelStyle(tokens),
                    ),
                    if (event.trigger != null)
                      Text(
                        '${strings.triggerWord}: ${strings.triggerLabel(event.trigger!)}',
                        style: v6.quietLabelStyle(tokens),
                      ),
                    if (event.lesson != null && event.lesson!.isNotEmpty)
                      Text(
                        '${strings.lessonWord}: ${event.lesson}',
                        style: v6.quietLabelStyle(tokens),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: GardenSpace.cardGap),
          ],
      ],
    );
  }

  Widget _buildReplacementCard(BuildContext context, QuitHabit quit) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final habitsAsync = ref.watch(habitsControllerProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const ClayArt(
              asset: GardenClay.sproutPot,
              fallbackIcon: GardenIcons.sprout,
              size: 40,
            ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(
              child: _sectionTitle(context, strings.quitReplacementTitle),
            ),
          ],
        ),
        const SizedBox(height: GardenSpace.s12),
        habitsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (habits) {
            final linkedId = quit.replacementHabitId;
            if (linkedId == null) {
              return GardenButton(
                label: strings.quitReplacementPick,
                icon: GardenIcons.add,
                kind: GardenButtonKind.secondary,
                expand: true,
                onPressed: _openReplacementPicker,
              );
            }
            final found = habits.where((p) => p.habit.id == linkedId).toList();
            if (found.isEmpty) {
              return BigCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      strings.quitReplacementMissing,
                      style: v6.quietLabelStyle(tokens),
                    ),
                    const SizedBox(height: GardenSpace.s12),
                    GardenButton(
                      label: strings.quitReplacementPick,
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: _openReplacementPicker,
                    ),
                  ],
                ),
              );
            }
            final progress = found.first;
            return BigCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      AnimatedGardenIcon(
                        icon: GardenIcons.checkCircleOutlined,
                        filledIcon: GardenIcons.checkCircle,
                        active: progress.todayDone,
                        moment: GardenIconMoment.check,
                        color: v6.quietText,
                        activeColor: v6.onCard,
                      ),
                      const SizedBox(width: GardenSpace.s12),
                      Expanded(
                        child: Text(
                          progress.habit.title,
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
                  const SizedBox(height: GardenSpace.s8),
                  Text(
                    '${strings.quitReplacementStreak}: '
                    '${toPersianDigits(progress.streak.toString())} '
                    '${strings.dayUnit} — ${strings.quitReplacementWeek}: '
                    '${toPersianDigits(progress.weekDone.toString())} '
                    '${strings.ofLabel} ${strings.number(progress.habit.targetPerWeek)}',
                    style: v6.quietLabelStyle(tokens),
                  ),
                  const SizedBox(height: GardenSpace.s12),
                  if (progress.todayDone)
                    Text(
                      strings.quitReplacementDoneToday,
                      style: v6
                          .quietLabelStyle(tokens, color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700),
                    )
                  else
                    BlackPillButton(
                      label: strings.quitReplacementDoIt,
                      icon: GardenIcons.checkRounded,
                      onPressed: () => _checkInReplacement(progress.habit.id),
                    ),
                  const SizedBox(height: GardenSpace.s4),
                  Wrap(
                    spacing: GardenSpace.s8,
                    children: [
                      TextButton(
                        onPressed: _openReplacementPicker,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(strings.quitReplacementChange),
                      ),
                      TextButton(
                        onPressed: _unlinkReplacement,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                        ),
                        child: Text(strings.quitReplacementUnlink),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MilestonePill extends ConsumerWidget {
  const _MilestonePill({required this.label, required this.reached});

  final String label;
  final bool reached;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Semantics(
      label: '$label${reached ? ', ${strings.reachedSuffix}' : ''}',
      child: ExcludeSemantics(
        child: Container(
          height: GardenV6Tokens.chipHeight,
          padding: const EdgeInsets.symmetric(horizontal: GardenSpace.s16),
          decoration: BoxDecoration(
            color: reached ? v6.cta : v6.segmentTrack,
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusButton),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (reached) ...[
                GardenIcon(GardenIcons.checkRounded, size: 16, color: v6.onCta),
                const SizedBox(width: GardenSpace.s8),
              ],
              Text(
                label,
                style: v6
                    .quietLabelStyle(
                      tokens,
                      color: reached ? v6.onCta : v6.quietText,
                    )
                    .copyWith(
                      fontWeight: reached ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                      height: 1.25,
                      leadingDistribution: TextLeadingDistribution.even,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RewardTile extends ConsumerWidget {
  const _RewardTile({
    required this.reward,
    required this.moneySavedNow,
    required this.onBuy,
  });

  final QuitReward reward;
  final double moneySavedNow;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final progress = reward.progress(moneySavedNow);
    final pct = (progress * 100).round().clamp(0, 100);
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ClayArt(
                asset: GardenClay.flower,
                fallbackIcon: GardenIcons.localFloristOutlined,
                size: 40,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  reward.title,
                  style: tokens
                      .subtitleStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                strings.money((reward.cost).round()),
                style: v6
                    .quietLabelStyle(tokens, color: v6.onCard)
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 14.5),
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s12),
          GradientProgressBar(
            value: progress.clamp(0.0, 1.0),
            semanticLabel: '${strings.rewardProgressPrefix} ${reward.title}',
          ),
          const SizedBox(height: GardenSpace.s8),
          Row(
            children: [
              Text(
                '${strings.number(pct)}%',
                style: v6.quietLabelStyle(tokens),
              ),
              const Spacer(),
              if (reward.purchased)
                Text(
                  strings.quitRewardPurchased,
                  style: v6
                      .quietLabelStyle(tokens, color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700),
                )
              else
                TextButton(
                  onPressed: onBuy,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(strings.quitRewardBuy),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
