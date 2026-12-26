import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart'
    show GardenIcon, GardenIconData, GardenIcons, GardenV6Context;
import '../../core/navigation/nav_model.dart';
import '../../core/theme/garden_tokens.dart';
import '../goals/goals_controller.dart';
import '../habits/habits_controller.dart';
import '../tasks/tasks_controller.dart';
import '../voice_plan/voice_plan_page.dart';
import 'assistant_brain.dart';
import 'assistant_knowledge.dart';
import 'character_builder_page.dart';
import 'character_model.dart';
import 'character_stage.dart';
import 'character_tts.dart';
import 'tutorial_page.dart';

/// Persistent assistant presence: the user's character lives
/// at the top of the app (header avatar, like Muse's own
/// avatar — but richer), in the coach, and in empty states.
/// It breathes/blinks idle, waves when tapped, and opens a
/// dialogue sheet with quick actions. State animations show
/// what it is doing in the moment (listening/working/
/// thinking/celebrating/waiting) wherever it appears.
class AssistantAvatarButton extends ConsumerStatefulWidget {
  const AssistantAvatarButton({super.key, this.size = 44});

  final double size;

  @override
  ConsumerState<AssistantAvatarButton> createState() =>
      _AssistantAvatarButtonState();
}

class _AssistantAvatarButtonState extends ConsumerState<AssistantAvatarButton> {
  CharacterAnimState _state = CharacterAnimState.idle;
  Timer? _settle;

  @override
  void dispose() {
    _settle?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(characterProvider);
    final v6 = context.gardenV6;
    return Semantics(
      button: true,
      label: '${config.displayName}، دستیارت',
      child: GestureDetector(
        onTap: () {
          setState(() => _state = CharacterAnimState.wave);
          _settle?.cancel();
          _settle = Timer(const Duration(milliseconds: 1600), () {
            if (mounted) setState(() => _state = CharacterAnimState.idle);
          });
          showAssistantSheet(context);
        },
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: v6.tileGround,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: CharacterStage(
                config: config,
                state: _state,
                size: widget.size,
                ambientCycles: 6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _greeting(String name, DateTime now) {
  final h = now.hour;
  if (h < 5) {
    return 'هنوز بیداری؟ من $name‌ام؛ یه برنامهٔ سبک بچینیم و بخوابیم.';
  }
  if (h < 12) return 'صبح بخیر! من $name‌ام. امروز چی توی باغ بکاریم؟';
  if (h < 17) return 'سلام! من $name‌ام. ادامهٔ روز رو با هم مرتب کنیم؟';
  if (h < 21) return 'عصر بخیر! من $name‌ام. یه نگاه به امروز بندازیم؟';
  return 'شب بخیر! من $name‌ام. فردا رو همین حالا بچینیم؟';
}

/// Tap-to-interact dialogue + quick actions.
Future<void> showAssistantSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _AssistantSheet(),
  );
}

class _AssistantSheet extends ConsumerStatefulWidget {
  const _AssistantSheet();

  @override
  ConsumerState<_AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends ConsumerState<_AssistantSheet> {
  CharacterAnimState _state = CharacterAnimState.wave;
  Timer? _settle;
  final _input = TextEditingController();
  final List<({bool mine, String text, bool online})> _chat = [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _settle = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _state = CharacterAnimState.idle);
    });
  }

  @override
  void dispose() {
    _settle?.cancel();
    _input.dispose();
    super.dispose();
  }

  /// Real app state for the brain — counts only, read-only.
  AssistantAppSnapshot _snapshot() {
    final tasks = ref.read(tasksControllerProvider).valueOrNull?.tasks;
    final habits = ref.read(habitsControllerProvider).valueOrNull;
    final goals = ref.read(goalsControllerProvider).valueOrNull;
    final now = DateTime.now();
    bool isToday(DateTime? d) =>
        d != null &&
        d.year == now.year &&
        d.month == now.month &&
        d.day == now.day;
    return AssistantAppSnapshot(
      openTasks: tasks?.where((t) => !t.completed).length,
      tasksDoneToday: tasks
          ?.where((t) => t.completed && isToday(t.completedAt))
          .length,
      habitsTotal: habits?.length,
      habitsDoneToday: habits?.where((h) => h.todayDone).length,
      bestStreak: habits == null || habits.isEmpty
          ? null
          : habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b),
      goalsTotal: goals?.length,
      goalsComplete: goals?.where((g) => g.isComplete).length,
    );
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    _input.clear();
    setState(() {
      _sending = true;
      _state = CharacterAnimState.thinking;
      _chat.add((mine: true, text: text, online: false));
    });
    final brain = ref.read(assistantBrainProvider);
    final reply = await brain.replyAs(
      text,
      ref.read(characterProvider),
      snapshot: _snapshot(),
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      _state = CharacterAnimState.talk;
      _chat.add((mine: false, text: reply.text, online: reply.isOnline));
    });
    unawaited(ref.read(characterTtsProvider).speak(reply.text));
    _settle?.cancel();
    _settle = Timer(Duration(milliseconds: 1600 + reply.text.length * 45), () {
      if (mounted) setState(() => _state = CharacterAnimState.idle);
    });
  }

  void _push(Widget page) {
    Navigator.of(context).pop();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final config = ref.watch(characterProvider);
    final brain = ref.watch(assistantBrainProvider);
    return Container(
      margin: EdgeInsets.fromLTRB(
        GardenSpace.s12,
        GardenSpace.s12,
        GardenSpace.s12,
        GardenSpace.s12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      padding: const EdgeInsets.fromLTRB(
        GardenSpace.s20,
        GardenSpace.s20,
        GardenSpace.s20,
        GardenSpace.s24,
      ),
      decoration: BoxDecoration(
        color: v6.card,
        borderRadius: BorderRadius.circular(GardenRadius.sheet),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CharacterStage(
                    config: config,
                    state: _state,
                    size: 132,
                    // Tap cycle: wave -> thumbs-up -> celebrate.
                    onTap: () => setState(
                      () => _state = switch (_state) {
                        CharacterAnimState.wave => CharacterAnimState.thumbsUp,
                        CharacterAnimState.thumbsUp =>
                          CharacterAnimState.celebrate,
                        _ => CharacterAnimState.wave,
                      },
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: GardenSpace.s16),
                      child: Text(
                        _greeting(config.displayName, DateTime.now()),
                        style: tokens
                            .bodyStyle(color: v6.onCard)
                            .copyWith(fontSize: 16.5, height: 1.9),
                      ),
                    ),
                  ),
                ],
              ),
              if (_chat.isNotEmpty) ...[
                const SizedBox(height: GardenSpace.s12),
                for (final msg in _chat.skip(
                  _chat.length > 6 ? _chat.length - 6 : 0,
                ))
                  Align(
                    alignment: msg.mine
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.centerEnd,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: GardenSpace.s8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                        vertical: GardenSpace.s12,
                      ),
                      decoration: BoxDecoration(
                        color: v6.tileGround,
                        borderRadius: BorderRadius.circular(GardenRadius.card),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            msg.text,
                            style: tokens
                                .bodyStyle(color: v6.onCard)
                                .copyWith(height: 1.8),
                          ),
                          if (msg.online)
                            Text(
                              'پاسخ آنلاین',
                              style: tokens
                                  .bodyStyle(color: v6.quietText)
                                  .copyWith(fontSize: 11),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
              if (_sending)
                Padding(
                  padding: const EdgeInsets.only(bottom: GardenSpace.s8),
                  child: Text(
                    '${config.displayName} داره فکر می‌کنه…',
                    style: tokens
                        .bodyStyle(color: v6.quietText)
                        .copyWith(fontSize: 12.5),
                  ),
                ),
              const SizedBox(height: GardenSpace.s12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'از ${config.displayName} بپرس…',
                        filled: true,
                        fillColor: v6.tileGround,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            GardenRadius.card,
                          ),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    tooltip: 'بفرست',
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
              if (brain.onlineConfigured)
                Padding(
                  padding: const EdgeInsets.only(top: GardenSpace.s8),
                  child: Text(
                    'سؤال‌های باز برای پاسخ هوشمند آنلاین فرستاده می‌شن؛ '
                    'بقیهٔ جواب‌ها همین‌جا و آفلاینن.',
                    style: tokens
                        .bodyStyle(color: v6.quietText)
                        .copyWith(fontSize: 11.5, height: 1.7),
                  ),
                ),
              const SizedBox(height: GardenSpace.s16),
              _QuickAction(
                icon: GardenIcons.micOutlined,
                label: 'برنامه‌ریزی با صدا',
                hint: 'حرف بزن، من می‌چینم',
                onTap: () => _push(const VoicePlanPage()),
              ),
              const SizedBox(height: GardenSpace.s12),
              _QuickAction(
                icon: GardenIcons.psychologyOutlined,
                label: 'بریم پیش مربی',
                hint: 'پیشنهاد امروزت رو ببین',
                onTap: () {
                  Navigator.of(context).pop();
                  goToPage(ref, NavPage.coach);
                },
              ),
              const SizedBox(height: GardenSpace.s12),
              _QuickAction(
                icon: GardenIcons.schoolOutlined,
                label: 'آموزش دوباره',
                hint: 'با هم همهٔ باغ رو بگردیم',
                onTap: () => _push(
                  TutorialPage(onFinished: () => Navigator.of(context).pop()),
                ),
              ),
              const SizedBox(height: GardenSpace.s12),
              _QuickAction(
                icon: GardenIcons.faceOutlined,
                label: 'شخصیتم رو عوض کن',
                hint: 'پوست، مو، لباس، اسم',
                onTap: () => _push(
                  CharacterBuilderPage(
                    doneLabel: 'ذخیره کن',
                    onDone: (_) => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final GardenIconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GardenRadius.card),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s16,
              vertical: GardenSpace.s12,
            ),
            decoration: BoxDecoration(
              color: v6.tileGround,
              borderRadius: BorderRadius.circular(GardenRadius.card),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: v6.card,
                    shape: BoxShape.circle,
                  ),
                  child: GardenIcon(icon, color: v6.onCard, size: 22),
                ),
                const SizedBox(width: GardenSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: tokens
                            .bodyStyle(color: v6.onCard)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        hint,
                        style: tokens
                            .bodyStyle(color: v6.quietText)
                            .copyWith(fontSize: 12.5),
                      ),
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
}

/// Settings entry («شخصیت من»): edit the character or replay
/// the tutorial. Existing users meet their character here and
/// in the header — never through a forced flow.
class CharacterSettingsEntry extends ConsumerWidget {
  const CharacterSettingsEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final config = ref.watch(characterProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        GardenSpace.s16,
        GardenSpace.s12,
        GardenSpace.s20,
        GardenSpace.s12,
      ),
      decoration: BoxDecoration(
        color: v6.card,
        borderRadius: BorderRadius.circular(GardenRadius.card),
      ),
      child: Row(
        children: [
          CharacterStage(
            config: config,
            state: CharacterAnimState.idle,
            size: 76,
            ambientCycles: 6,
          ),
          const SizedBox(width: GardenSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'شخصیت من: ${config.displayName}',
                  style: tokens
                      .bodyStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: GardenSpace.s8),
                Wrap(
                  spacing: GardenSpace.s8,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => CharacterBuilderPage(
                            doneLabel: 'ذخیره کن',
                            onDone: (_) => Navigator.of(context).pop(),
                          ),
                        ),
                      ),
                      child: const Text('عوضش کن'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => TutorialPage(
                            onFinished: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ),
                      child: const Text('آموزش دوباره'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Coach/empty-state presence card: character + line, tappable
/// into the same dialogue sheet.
class AssistantPresenceCard extends ConsumerWidget {
  const AssistantPresenceCard({
    super.key,
    this.message,
    this.state = CharacterAnimState.idle,
  });

  final String? message;
  final CharacterAnimState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final config = ref.watch(characterProvider);
    return Semantics(
      button: true,
      label: '${config.displayName}، دستیارت',
      child: GestureDetector(
        onTap: () => showAssistantSheet(context),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.s16,
            GardenSpace.s8,
            GardenSpace.s20,
            GardenSpace.s8,
          ),
          decoration: BoxDecoration(
            color: v6.card,
            borderRadius: BorderRadius.circular(GardenRadius.card),
          ),
          child: Row(
            children: [
              CharacterStage(
                config: config,
                state: state,
                size: 92,
                ambientCycles: 6,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  message ?? _greeting(config.displayName, DateTime.now()),
                  style: tokens
                      .bodyStyle(color: v6.onCard)
                      .copyWith(height: 1.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
