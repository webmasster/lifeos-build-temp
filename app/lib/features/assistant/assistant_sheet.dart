import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart'
    show GardenIcon, GardenIconData, GardenIcons, GardenV6Context;
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_voice_assistant.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/theme/garden_tokens.dart';
import '../goals/goals_controller.dart';
import '../habits/habits_controller.dart';
import '../tasks/tasks_controller.dart';
import '../voice_plan/voice_plan_page.dart';
import 'assistant_brain.dart';
import 'assistant_knowledge.dart';

/// Simple text assistant entry points (Phase 2, owner order).
///
/// The 3D/visual character layer — character image, builder,
/// poses/states and character voice — was removed completely.
/// What remains is the text assistant: a plain icon button, a
/// dialogue sheet with quick actions, and the offline/online
/// brain in [AssistantBrain]. The user's own profile photo is
/// a separate feature and is untouched by this removal.
class AssistantButton extends ConsumerWidget {
  const AssistantButton({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v6 = context.gardenV6;
    final strings = ref.watch(appStringsProvider);
    return Semantics(
      button: true,
      label: fillVa(strings.vaAssistantSemantic, {
        'name': strings.vaAssistantName,
      }),
      child: GestureDetector(
        onTap: () => showAssistantSheet(context),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: v6.tileGround,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: GardenIcon(
              GardenIcons.chatOutlined,
              color: v6.onCard,
              size: size * 0.52,
            ),
          ),
        ),
      ),
    );
  }
}

String _greeting(DateTime now, AppStrings strings) {
  final h = now.hour;
  final template = h < 5
      ? strings.vaGreetingNightOwl
      : h < 12
      ? strings.vaGreetingMorning
      : h < 17
      ? strings.vaGreetingDay
      : h < 21
      ? strings.vaGreetingEvening
      : strings.vaGreetingNight;
  return fillVa(template, {'name': strings.vaAssistantName});
}

/// Tap-to-interact text dialogue + quick actions.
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
  final _input = TextEditingController();
  final List<({bool mine, String text, bool online})> _chat = [];
  bool _sending = false;

  @override
  void dispose() {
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
      _chat.add((mine: true, text: text, online: false));
    });
    final brain = ref.read(assistantBrainProvider);
    final reply = await brain.reply(
      text,
      snapshot: _snapshot(),
      language: ref.read(appLanguageProvider),
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      _chat.add((mine: false, text: reply.text, online: reply.isOnline));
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
    final strings = ref.watch(appStringsProvider);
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: v6.tileGround,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: GardenIcon(
                        GardenIcons.chatOutlined,
                        color: v6.onCard,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Text(
                      _greeting(DateTime.now(), strings),
                      style: tokens
                          .bodyStyle(color: v6.onCard)
                          .copyWith(fontSize: 16.5, height: 1.9),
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
                              strings.vaOnlineReply,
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
                    fillVa(strings.vaThinking, {
                      'name': strings.vaAssistantName,
                    }),
                    style: tokens
                        .bodyStyle(color: v6.quietText)
                        .copyWith(fontSize: 12.5),
                  ),
                ),
              const SizedBox(height: GardenSpace.s12),
              Row(
                children: [
                  Expanded(
                    child: VoiceOrTypeField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: fillVa(strings.vaAskHint, {
                          'name': strings.vaAssistantName,
                        }),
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
                    tooltip: strings.vaSend,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
              if (brain.onlineConfigured)
                Padding(
                  padding: const EdgeInsets.only(top: GardenSpace.s8),
                  child: Text(
                    strings.vaOnlineNote,
                    style: tokens
                        .bodyStyle(color: v6.quietText)
                        .copyWith(fontSize: 11.5, height: 1.7),
                  ),
                ),
              const SizedBox(height: GardenSpace.s16),
              _QuickAction(
                icon: GardenIcons.micOutlined,
                label: strings.vaVoicePlanButton,
                hint: strings.vaVoicePlanHint,
                onTap: () => _push(const VoicePlanPage()),
              ),
              const SizedBox(height: GardenSpace.s12),
              _QuickAction(
                icon: GardenIcons.psychologyOutlined,
                label: strings.vaCoachLabel,
                hint: strings.vaCoachHint,
                onTap: () {
                  Navigator.of(context).pop();
                  goToPage(ref, NavPage.coach);
                },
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

/// Settings entry for the text assistant: opens the same
/// dialogue sheet. (Replaces the removed «شخصیت من» entry;
/// there is no character to edit any more.)
class AssistantSettingsEntry extends ConsumerWidget {
  const AssistantSettingsEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final strings = ref.watch(appStringsProvider);
    return Semantics(
      button: true,
      label: strings.vaAssistantName,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => showAssistantSheet(context),
          borderRadius: BorderRadius.circular(GardenRadius.card),
          child: Container(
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
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: v6.tileGround,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: GardenIcon(
                      GardenIcons.chatOutlined,
                      color: v6.onCard,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: GardenSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.vaAssistantName,
                        style: tokens
                            .bodyStyle(color: v6.onCard)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: GardenSpace.s8),
                      Text(
                        strings.vaSettingsSubtitle,
                        style: tokens
                            .bodyStyle(color: v6.quietText)
                            .copyWith(fontSize: 12.5, height: 1.7),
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

/// Coach/empty-state presence card: plain icon + line,
/// tappable into the same dialogue sheet.
class AssistantPresenceCard extends ConsumerWidget {
  const AssistantPresenceCard({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final strings = ref.watch(appStringsProvider);
    return Semantics(
      button: true,
      label: fillVa(strings.vaAssistantSemantic, {
        'name': strings.vaAssistantName,
      }),
      child: GestureDetector(
        onTap: () => showAssistantSheet(context),
        child: Container(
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
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: v6.tileGround,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: GardenIcon(
                    GardenIcons.chatOutlined,
                    color: v6.onCard,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  message ?? _greeting(DateTime.now(), strings),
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
