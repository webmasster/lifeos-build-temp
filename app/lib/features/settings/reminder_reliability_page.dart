import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/notifications/boot_reschedule.dart';
import '../../core/notifications/notification_policy.dart' show QuietHours;
import '../../core/notifications/notification_priming.dart';
import '../../core/notifications/reminder_reliability.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Phase 1.6 — «قابلیت اطمینان یادآورها» page.
///
/// Shows, honestly and in plain Persian, everything that can stop
/// a reminder from arriving on time on THIS phone: notification
/// permission, exact-alarm special access (Android 12+),
/// full-screen-intent special access (Android 14+), battery
/// optimisation, and the OEM autostart guidance for the detected
/// brand (Xiaomi/MIUI/HyperOS, Samsung, Huawei, Oppo, Vivo, or
/// generic). Each problem card carries a button that opens the
/// closest system settings screen; when the deep link fails the
/// manual steps on the card are the fallback, and the page says so
/// instead of pretending.
///
/// State is re-read on entry and on every resume, because the user
/// flips these switches in system settings and comes back.
///
/// NOT wired into settings_page.dart yet — the coordinator adds the
/// entry tile (see the Phase 1.6 report). The page is self-contained:
/// it needs no providers, only [ReminderReliabilityClient] (native
/// channel) and SharedPreferences for the last-restore stamp.
class ReminderReliabilityPage extends ConsumerStatefulWidget {
  const ReminderReliabilityPage({
    super.key,
    this.client = const ReminderReliabilityClient(),
    this.onRequestPermission,
    this.gardenName,
    this.quietHours = QuietHours.fallback,
  });

  /// Injectable for widget tests (mock method channel).
  final ReminderReliabilityClient client;

  /// Priming «فعال کن» (workstream 5): fires the system permission
  /// prompt. Arriving on this page is user-initiated, so showing
  /// the priming preview here never counts as re-nagging. Null in
  /// tests/previews: the card falls back to opening system
  /// notification settings.
  final Future<bool> Function()? onRequestPermission;

  final String? gardenName;
  final QuietHours quietHours;

  @override
  ConsumerState<ReminderReliabilityPage> createState() =>
      _ReminderReliabilityPageState();
}

class _ReminderReliabilityPageState
    extends ConsumerState<ReminderReliabilityPage>
    with WidgetsBindingObserver {
  AppStrings get s => ref.read(appStringsProvider);

  ReminderReliabilityStatus? _status;
  bool _loading = true;
  String? _lastRestoreText;
  bool _primingDismissed = false;
  bool _primingBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Returning from system settings: re-read everything so the
    // cards reflect the switch the user just flipped.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final status = await widget.client.fetchStatus();
    String? lastRestore;
    try {
      final prefs = await SharedPreferences.getInstance();
      final reason = alarmRescheduleReasonFromAction(
        prefs.getString(lastAlarmRescheduleReasonKey),
      );
      final completedAt = prefs.getInt(lastAlarmRescheduleCompletedAtKey);
      if (completedAt != null) {
        final when = DateTime.fromMillisecondsSinceEpoch(completedAt);
        lastRestore =
            '${alarmRescheduleReasonLabel(s, reason)} — '
            '${_dateTime(s, when)}';
      }
    } catch (_) {
      // Diagnostics only; the page works without it.
    }
    if (!mounted) return;
    setState(() {
      _status = status;
      _lastRestoreText = lastRestore;
      _loading = false;
    });
  }

  Future<void> _enableFromPriming() async {
    await const NotificationPrimingStore().markSeen();
    final request = widget.onRequestPermission;
    if (request == null) {
      await _open(
        widget.client.openNotificationSettings,
        s.smSettingsDidNotOpenTurnItOn,
      );
      return;
    }
    setState(() => _primingBusy = true);
    await request();
    if (!mounted) return;
    setState(() => _primingBusy = false);
    await _refresh();
  }

  Future<void> _open(Future<bool> Function() action, String failureText) async {
    final opened = await action();
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureText)));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final status = _status;
    final tokens = context.garden;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(s.reminderReliability),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: tokens.onBackground,
      ),
      body: GardenPageBackground(
        child: _loading
            ? ListView(
                padding: tokens.pagePadding,
                children: const [GardenSkeleton(rows: 3)],
              )
            : RefreshIndicator(
                onRefresh: _refresh,
                // Few status cards: build them all (no lazy
                // pop-in while scrolling a short page).
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: tokens.pagePadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _introCard(context, status),
                      SizedBox(height: tokens.cardGap),
                      if (status == null)
                        _unknownCard(context)
                      else ...[
                        if (status.notificationsEnabled == false &&
                            !_primingDismissed) ...[
                          GardenGlassSection(
                            elevation: GardenGlassElevation.raised,
                            child: NotificationPrimingCard(
                              gardenName: widget.gardenName,
                              quietHours: widget.quietHours,
                              busy: _primingBusy,
                              onEnable: _enableFromPriming,
                              onDecline: () =>
                                  setState(() => _primingDismissed = true),
                            ),
                          ),
                          SizedBox(height: tokens.cardGap),
                        ],
                        _notificationsCard(context, status),
                        SizedBox(height: tokens.cardGap),
                        _exactAlarmCard(context, status),
                        SizedBox(height: tokens.cardGap),
                        _fullScreenCard(context, status),
                        SizedBox(height: tokens.cardGap),
                        _batteryCard(context, status),
                        SizedBox(height: tokens.cardGap),
                        _autostartCard(context, status),
                      ],
                      if (_lastRestoreText != null) ...[
                        SizedBox(height: tokens.cardGap),
                        GardenGlassSection(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            minTileHeight: 56,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: GardenSpace.s16,
                              vertical: GardenSpace.s8,
                            ),
                            leading: const GardenRowLeading(
                              icon: GardenIcons.history,
                            ),
                            title: Text(s.smLastReminderRestore),
                            subtitle: Text(
                              s.smAfterPhoneRestartTimeOrTimeZone.smArgs([
                                _lastRestoreText,
                              ]),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _introCard(BuildContext context, ReminderReliabilityStatus? status) {
    final guidance = status == null
        ? null
        : brandGuidance(status.deviceBrand, s);
    final String headline;
    if (status == null) {
      headline = s.smYourPhoneStatusCouldNotBeRead;
    } else if (status.allClear) {
      headline = s.smEverythingIsInOrderYourRemindersAnd;
    } else {
      headline = s.smThereAreAFewThingsWhichIf;
    }
    final tokens = context.garden;
    return GardenGlassSection(
      elevation: GardenGlassElevation.raised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GardenIcon(
                status?.allClear == true
                    ? GardenIcons.checkCircleOutline
                    : GardenIcons.alarmOnOutlined,
                size: GardenIcon.medium,
                color: status?.allClear == true
                    ? tokens.successText
                    : tokens.warningText,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  headline,
                  style: tokens.subtitleStyle().copyWith(height: 1.7),
                ),
              ),
            ],
          ),
          if (status != null) ...[
            SizedBox(height: tokens.spacingSm),
            Text(
              s.smYourPhoneAndroidApi.smArgs([
                guidance!.displayNameFa,
                status.model.isEmpty ? '' : ' — ${status.model}',
                s.digits('${status.sdkInt}'),
              ]),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _unknownCard(BuildContext context) {
    final guidance = brandGuidance(DeviceBrand.other, s);
    return _stepsCard(
      context,
      icon: GardenIcons.helpOutline,
      title: s.smManualCheck,
      body: s.smOnAndroidThisPageShowsThePhone,
      steps: [...guidance.batteryStepsFa, ...guidance.autostartStepsFa],
      buttonLabel: s.smOpenAppSettings,
      onPressed: () => _open(
        widget.client.openAppSettings,
        s.smSettingsDidNotOpenOpenPersonalLife,
      ),
    );
  }

  Widget _notificationsCard(
    BuildContext context,
    ReminderReliabilityStatus status,
  ) {
    final enabled = status.notificationsEnabled;
    return _statusCard(
      context,
      icon: GardenIcons.notificationsOutlined,
      title: s.smNotificationPermission,
      state: enabled,
      okText: s.smOnRemindersCanBeShown,
      offText: s.smOffUntilYouTurnItOnNo,
      buttonLabel: s.smOpenNotificationSettings,
      onPressed: () => _open(
        widget.client.openNotificationSettings,
        s.smSettingsDidNotOpenTurnItOn,
      ),
    );
  }

  Widget _exactAlarmCard(
    BuildContext context,
    ReminderReliabilityStatus status,
  ) {
    if (!status.exactAlarmApplies) {
      return _statusCard(
        context,
        icon: GardenIcons.alarmOutlined,
        title: s.smExactAlarm,
        state: true,
        okText: s.smOnThisAndroidVersionThereIsNo,
      );
    }
    return _statusCard(
      context,
      icon: GardenIcons.alarmOutlined,
      title: s.smExactAlarm,
      state: status.canScheduleExact,
      okText: s.smOnRemindersArriveExactlyAtTheirTime,
      offText: inexactFallbackNotice(s),
      buttonLabel: s.smTurnOnExactAlarm,
      onPressed: () => _open(
        widget.client.openExactAlarmSettings,
        s.smSettingsPageDidNotOpenSearchPhone,
      ),
    );
  }

  Widget _fullScreenCard(
    BuildContext context,
    ReminderReliabilityStatus status,
  ) {
    if (!status.fullScreenIntentApplies) {
      return _statusCard(
        context,
        icon: GardenIcons.fullscreenOutlined,
        title: s.smFullScreenAlarmDisplay,
        state: true,
        okText: s.smOnThisAndroidVersionThereIsNo2,
      );
    }
    return _statusCard(
      context,
      icon: GardenIcons.fullscreenOutlined,
      title: s.smFullScreenAlarmDisplay,
      state: status.canUseFullScreenIntent,
      okText: s.smOnTheFocusEndAlarmOpensFull,
      offText: fullScreenIntentNotice(s),
      buttonLabel: s.smTurnOnFullScreenDisplay,
      onPressed: () => _open(
        widget.client.openFullScreenIntentSettings,
        s.smSettingsPageDidNotOpenSearchPhone2,
      ),
    );
  }

  Widget _batteryCard(BuildContext context, ReminderReliabilityStatus status) {
    final guidance = brandGuidance(status.deviceBrand, s);
    return _stepsCard(
      context,
      icon: GardenIcons.batterySaverOutlined,
      title: s.smBatteryOptimization,
      state: status.ignoringBatteryOptimizations,
      body: status.ignoringBatteryOptimizations == true
          ? s.smThisAppIsExemptFromBatteryOptimization
          : s.smIfThePhonePutsTheAppTo,
      steps: status.ignoringBatteryOptimizations == true
          ? const []
          : guidance.batteryStepsFa,
      buttonLabel: s.smOpenBatterySettings,
      onPressed: () => _open(
        widget.client.openBatteryOptimizationSettings,
        s.smSettingsDidNotOpenFollowThisCard,
      ),
    );
  }

  Widget _autostartCard(
    BuildContext context,
    ReminderReliabilityStatus status,
  ) {
    final guidance = brandGuidance(status.deviceBrand, s);
    return _stepsCard(
      context,
      icon: GardenIcons.restartAltOutlined,
      title: s.smAutostartAfterRestart,
      body: s.smForRemindersToReturnByThemselvesAfter.smArgs([
        guidance.displayNameFa,
      ]),
      steps: guidance.autostartStepsFa,
      buttonLabel: s.smOpenAutostartSettings,
      onPressed: () => _open(
        widget.client.openAutostartSettings,
        s.smAutostartPageWasNotFoundFollowThis,
      ),
    );
  }

  /// Compact card header: 24dp icon + 12 gap, title and state
  /// icon on one baseline row across every status card.
  Widget _cardHeader(
    BuildContext context, {
    required GardenIconData icon,
    required String title,
    Widget? trailing,
  }) {
    final tokens = context.garden;
    return Row(
      children: [
        GardenIcon(icon, size: GardenIcon.medium, color: tokens.successText),
        const SizedBox(width: GardenSpace.s12),
        Expanded(child: Text(title, style: tokens.subtitleStyle())),
        if (trailing != null) ...[
          const SizedBox(width: GardenSpace.s12),
          trailing,
        ],
      ],
    );
  }

  /// Card with a tri-state status line: true = ok, false = needs
  /// action, null = unknown («نامشخص», never guessed).
  Widget _statusCard(
    BuildContext context, {
    required GardenIconData icon,
    required String title,
    required bool? state,
    required String okText,
    String? offText,
    String? buttonLabel,
    VoidCallback? onPressed,
  }) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    final (stateIcon, stateColor, body) = switch (state) {
      true => (GardenIcons.checkCircleOutline, tokens.successText, okText),
      false => (GardenIcons.errorOutline, tokens.errorText, offText ?? okText),
      null => (
        GardenIcons.helpOutline,
        tokens.warningText,
        s.smThisItemSStatusCouldNotBe,
      ),
    };
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            context,
            icon: icon,
            title: title,
            trailing: Semantics(
              label: switch (state) {
                true => s.smOk,
                false => s.smNeedsAction,
                null => s.smUnknown,
              },
              child: GardenIcon(stateIcon, color: stateColor),
            ),
          ),
          const SizedBox(height: GardenSpace.s8),
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.8)),
          if (buttonLabel != null && state != true) ...[
            const SizedBox(height: GardenSpace.s16),
            GardenButton(
              label: buttonLabel,
              kind: GardenButtonKind.secondary,
              expand: true,
              onPressed: onPressed,
            ),
          ],
        ],
      ),
    );
  }

  Widget _stepsCard(
    BuildContext context, {
    required GardenIconData icon,
    required String title,
    required String body,
    required List<String> steps,
    bool? state,
    String? buttonLabel,
    VoidCallback? onPressed,
  }) {
    final theme = Theme.of(context);
    final tokens = context.garden;
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            context,
            icon: icon,
            title: title,
            trailing: state == null
                ? null
                : Semantics(
                    label: state ? s.smOk : s.smNeedsAction,
                    child: GardenIcon(
                      state
                          ? GardenIcons.checkCircleOutline
                          : GardenIcons.errorOutline,
                      color: state ? tokens.successText : tokens.errorText,
                    ),
                  ),
          ),
          const SizedBox(height: GardenSpace.s8),
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.8)),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: GardenSpace.s8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: GardenSpace.s24,
                    child: Text(
                      '${s.number(i + 1)}.',
                      style: tokens.subtitleStyle(),
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s8),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.8),
                    ),
                  ),
                ],
              ),
            ),
          if (buttonLabel != null) ...[
            const SizedBox(height: GardenSpace.s16),
            GardenButton(
              label: buttonLabel,
              kind: GardenButtonKind.secondary,
              expand: true,
              onPressed: onPressed,
            ),
          ],
        ],
      ),
    );
  }
}

String _dateTime(AppStrings s, DateTime when) {
  String two(int v) => s.digits(v.toString().padLeft(2, '0'));
  return s.smDateTimeAt.smArgs([
    s.digits('${when.year}'),
    two(when.month),
    two(when.day),
    two(when.hour),
    two(when.minute),
  ]);
}
