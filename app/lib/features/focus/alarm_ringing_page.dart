import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/lock/app_lock.dart';
import '../../core/notifications/alarm_ringing.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/garden_tokens.dart';
import '../tasks/program_garden_widgets.dart' show programClayImage;
import '../tasks/tasks_controller.dart' show notificationServiceProvider;
import 'focus_controller.dart';
import '../../core/design_system/garden_icons.dart';

/// Full-screen ringing UI for the end of a focus phase (Phase 2,
/// F-00), in the Living Garden language. Shown when the alarm
/// notification is tapped, when its `fullScreenIntent` launches the
/// app, or when the in-app ticker sees a countdown phase hit zero.
///
/// The audible ring comes from the native `AlarmRingingService`
/// (ALARM audio stream — bypasses silent mode), started here in
/// [initState] and stopped on dismiss / snooze / dispose. The page
/// is solid deep forest with cream text in both brightness modes —
/// a ringing screen must stay legible at a glance, on a locked
/// phone, in the dark. No glass, no animation, no live blur.
///
/// [phaseKey] is 'focus', 'break', or 'snooze' — it only chooses
/// the label; the next action comes from the live controller state
/// (a pending break offers «شروع استراحت»).
///
/// Push sites must check [isOpen] first: the notification tap and
/// the in-app ticker can both fire for the same phase end, and the
/// page must never stack twice.
class AlarmRingingPage extends ConsumerStatefulWidget {
  const AlarmRingingPage({super.key, required this.phaseKey});

  final String phaseKey;

  /// True while an instance is on the navigation stack.
  static bool isOpen = false;

  @override
  ConsumerState<AlarmRingingPage> createState() => _AlarmRingingPageState();
}

class _AlarmRingingPageState extends ConsumerState<AlarmRingingPage> {
  AppStrings get str => ref.read(appStringsProvider);

  // Captured in initState: ref must not be read in dispose.
  late final AppLockController _lockController;

  @override
  void initState() {
    super.initState();
    AlarmRingingPage.isOpen = true;
    // Track A2: a ringing alarm is never blocked by the app
    // lock — the gate hides its overlay while this page is open
    // and restores it on dismiss (dismissing never unlocks).
    _lockController = ref.read(appLockControllerProvider.notifier);
    _lockController.setAlarmOpen(true);
    final sound = ref.read(settingsControllerProvider).alarmSound;
    AlarmRinging.start(sound);
  }

  @override
  void dispose() {
    AlarmRingingPage.isOpen = false;
    _lockController.setAlarmOpen(false);
    AlarmRinging.stop();
    super.dispose();
  }

  Future<void> _dismiss() async {
    await AlarmRinging.stop();
    if (mounted) Navigator.of(context).pop();
  }

  /// Stop the ring and re-alarm in 5 minutes (a plain reminder
  /// alarm — the phase itself already ended and is complete in
  /// the database).
  Future<void> _snooze() async {
    await AlarmRinging.stop();
    final service = ref.read(notificationServiceProvider);
    final sound = ref.read(settingsControllerProvider).alarmSound;
    await service.scheduleFocusAlarm(
      triggerAt: snoozeTriggerAt(DateTime.now()),
      title: str.ffAlarmRingingSnoozeTitle,
      body: str.ffAlarmRingingSnoozeBody,
      sound: sound,
      payload: 'focus_alarm:snooze',
    );
    if (mounted) Navigator.of(context).pop();
  }

  /// Dismiss the ring and start the waiting break, when the
  /// controller says one is pending.
  Future<void> _startBreak() async {
    await AlarmRinging.stop();
    final controller = ref.read(focusControllerProvider.notifier);
    if (mounted) Navigator.of(context).pop();
    await controller.startBreak();
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    // Forced dark garden palette: legibility on a locked phone
    // beats following the app brightness here.
    final tokens = GardenTokens.dark();
    final state = ref.watch(focusControllerProvider);
    final isBreak = widget.phaseKey == 'break';
    final isSnooze = widget.phaseKey == 'snooze';
    final title = isBreak
        ? str.ffAlarmRingingBreakTitle
        : isSnooze
        ? str.ffAlarmRingingSnoozeTitle
        : str.ffAlarmRingingFocusTitle;
    final body = isBreak
        ? str.ffAlarmRingingBreakBody
        : isSnooze
        ? str.ffAlarmRingingSnoozeBody
        : str.ffAlarmRingingFocusBody;
    final showStartBreak = state.pendingBreak && state.isIdle;

    // Forced-dark capsule buttons (GardenButton reads the ambient
    // brightness, wrong for this locked-phone surface): one filled
    // primary, the rest borderless soft wash, all 56dp on the grid.
    ButtonStyle filledStyle(Color background, Color foreground) {
      return FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusCapsule),
        ),
        textStyle: tokens
            .labelStyle(color: foreground)
            .copyWith(fontSize: GardenType.body, fontWeight: FontWeight.w700),
      );
    }

    ButtonStyle outlinedStyle() {
      return OutlinedButton.styleFrom(
        foregroundColor: tokens.cream,
        // Borderless soft wash on the forced-dark ground —
        // no outline hairline (owner rule).
        backgroundColor: tokens.sage200.withValues(alpha: 0.16),
        side: BorderSide.none,
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusCapsule),
        ),
        textStyle: tokens
            .labelStyle(color: tokens.cream)
            .copyWith(fontSize: GardenType.body, fontWeight: FontWeight.w700),
      );
    }

    return Scaffold(
      backgroundColor: tokens.forest950,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.all(GardenSpace.page),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // One big clay clock (v6), still and solid —
                      // no motion on a ringing screen.
                      Center(
                        child: Semantics(
                          label: title,
                          child: programClayImage('clock', size: 140),
                        ),
                      ),
                      const SizedBox(height: GardenSpace.s20),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        // Leila hero on the forced-dark ground.
                        style: tokens.heroStyle(color: tokens.cream),
                      ),
                      const SizedBox(height: GardenSpace.s8),
                      Text(
                        body,
                        textAlign: TextAlign.center,
                        style: tokens.bodyStyle(color: tokens.sage200),
                      ),
                      if (state.taskTitle != null) ...[
                        const SizedBox(height: GardenSpace.s12),
                        Text(
                          state.taskTitle!,
                          textAlign: TextAlign.center,
                          style: tokens.subtitleStyle(color: tokens.cream),
                        ),
                      ],
                      const SizedBox(height: GardenSpace.s32),
                      if (showStartBreak) ...[
                        FilledButton.icon(
                          onPressed: _startBreak,
                          // Cream inversion of the black pill (v6 dark).
                          style: filledStyle(tokens.cream, tokens.forest950),
                          icon: const GardenIcon(
                            GardenIcons.coffeeOutlined,
                            size: GardenIcon.small,
                          ),
                          label: Text(str.ffAlarmRingingStartBreak),
                        ),
                        const SizedBox(height: GardenSpace.s12),
                        OutlinedButton(
                          onPressed: _dismiss,
                          style: outlinedStyle(),
                          child: Text(str.ffAlarmRingingDismiss),
                        ),
                      ] else
                        FilledButton(
                          onPressed: _dismiss,
                          style: filledStyle(tokens.cream, tokens.forest950),
                          child: Text(str.ffAlarmRingingDismiss),
                        ),
                      const SizedBox(height: GardenSpace.s12),
                      OutlinedButton(
                        onPressed: _snooze,
                        style: outlinedStyle(),
                        child: Text(str.ffAlarmRingingSnooze),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
