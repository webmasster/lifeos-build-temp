import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/notifications/boot_reschedule.dart';
import '../../core/notifications/notification_policy.dart' show QuietHours;
import '../../core/notifications/notification_priming.dart';
import '../../core/notifications/reminder_reliability.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';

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
class ReminderReliabilityPage extends StatefulWidget {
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
  State<ReminderReliabilityPage> createState() =>
      _ReminderReliabilityPageState();
}

class _ReminderReliabilityPageState extends State<ReminderReliabilityPage>
    with WidgetsBindingObserver {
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
            '${alarmRescheduleReasonLabelFa(reason)} — '
            '${_faDateTime(when)}';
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
        'تنظیمات باز نشد؛ از تنظیمات گوشی ← برنامه‌ها ← '
        '«سیستم زندگی شخصی» ← اعلان‌ها، روشنش کن.',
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
    final status = _status;
    final tokens = context.garden;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('قابلیت اطمینان یادآورها'),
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
                            title: const Text('آخرین بازیابی یادآورها'),
                            subtitle: Text(
                              '$_lastRestoreText\n'
                              'بعد از ری‌استارت گوشی، تغییر ساعت یا '
                              'منطقهٔ زمانی و به‌روزرسانی برنامه، '
                              'یادآورهایت خودکار دوباره ثبت می‌شوند.',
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
    final guidance = status == null ? null : brandGuidance(status.deviceBrand);
    final String headline;
    if (status == null) {
      headline = 'وضعیت گوشی‌ات خوانده نشد؛ قدم‌های زیر را دستی بررسی کن.';
    } else if (status.allClear) {
      headline = 'همه‌چیز مرتب است؛ یادآورها و زنگ تمرکزت باید سرِ وقت برسند.';
    } else {
      headline =
          'چند مورد هست که اگر درستشان کنی، یادآورها مطمئن‌تر '
          'سرِ وقت می‌رسند. هر کارت دکمهٔ تنظیمات خودش را دارد.';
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
              'گوشی تو: ${guidance!.displayNameFa}'
              '${status.model.isEmpty ? '' : ' — ${status.model}'}'
              '، اندروید (API ${_faDigits('${status.sdkInt}')})',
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
    final guidance = brandGuidance(DeviceBrand.other);
    return _stepsCard(
      context,
      icon: GardenIcons.helpOutline,
      title: 'بررسی دستی',
      body:
          'این صفحه روی اندروید وضعیت واقعی گوشی را نشان می‌دهد. '
          'اگر این متن را می‌بینی، وضعیت خوانده نشده است؛ '
          'قدم‌های عمومی زیر را انجام بده.',
      steps: [...guidance.batteryStepsFa, ...guidance.autostartStepsFa],
      buttonLabel: 'باز کردن تنظیمات برنامه',
      onPressed: () => _open(
        widget.client.openAppSettings,
        'تنظیمات باز نشد؛ از تنظیمات گوشی ← برنامه‌ها، '
        '«سیستم زندگی شخصی» را باز کن.',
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
      title: 'اجازهٔ اعلان',
      state: enabled,
      okText: 'روشن است؛ یادآورها می‌توانند نمایش داده شوند.',
      offText:
          'خاموش است؛ تا روشنش نکنی هیچ یادآوری و زنگی نمایش '
          'داده نمی‌شود.',
      buttonLabel: 'باز کردن تنظیمات اعلان',
      onPressed: () => _open(
        widget.client.openNotificationSettings,
        'تنظیمات باز نشد؛ از تنظیمات گوشی ← برنامه‌ها ← '
        '«سیستم زندگی شخصی» ← اعلان‌ها، روشنش کن.',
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
        title: 'زنگ دقیق',
        state: true,
        okText:
            'روی این نسخهٔ اندروید محدودیت زنگ دقیق وجود ندارد؛ '
            'یادآورها سرِ وقت ثبت می‌شوند.',
      );
    }
    return _statusCard(
      context,
      icon: GardenIcons.alarmOutlined,
      title: 'زنگ دقیق',
      state: status.canScheduleExact,
      okText: 'روشن است؛ یادآورها دقیقاً سرِ ساعت خودشان می‌رسند.',
      offText: inexactFallbackNoticeFa,
      buttonLabel: 'روشن کردن «زنگ دقیق»',
      onPressed: () => _open(
        widget.client.openExactAlarmSettings,
        'صفحهٔ تنظیمات باز نشد؛ در تنظیمات گوشی «زنگ دقیق» یا '
        '«Alarms & reminders» را جست‌وجو کن و برای این برنامه '
        'روشنش کن.',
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
        title: 'نمایش تمام‌صفحهٔ زنگ',
        state: true,
        okText:
            'روی این نسخهٔ اندروید محدودیتی نیست؛ صفحهٔ زنگ روی '
            'صفحهٔ قفل‌شده باز می‌شود.',
      );
    }
    return _statusCard(
      context,
      icon: GardenIcons.fullscreenOutlined,
      title: 'نمایش تمام‌صفحهٔ زنگ',
      state: status.canUseFullScreenIntent,
      okText:
          'روشن است؛ زنگ پایان تمرکز روی صفحهٔ قفل‌شده تمام‌صفحه '
          'باز می‌شود.',
      offText: fullScreenIntentNoticeFa,
      buttonLabel: 'روشن کردن نمایش تمام‌صفحه',
      onPressed: () => _open(
        widget.client.openFullScreenIntentSettings,
        'صفحهٔ تنظیمات باز نشد؛ در تنظیمات گوشی «نمایش تمام‌صفحه» '
        'یا «Full screen notifications» را جست‌وجو کن و برای این '
        'برنامه روشنش کن.',
      ),
    );
  }

  Widget _batteryCard(BuildContext context, ReminderReliabilityStatus status) {
    final guidance = brandGuidance(status.deviceBrand);
    return _stepsCard(
      context,
      icon: GardenIcons.batterySaverOutlined,
      title: 'بهینه‌سازی باتری',
      state: status.ignoringBatteryOptimizations,
      body: status.ignoringBatteryOptimizations == true
          ? 'این برنامه از بهینه‌سازی باتری مستثناست؛ گوشی '
                'یادآورها را برای صرفه‌جویی عقب نمی‌اندازد.'
          : 'اگر گوشی برنامه را برای صرفه‌جویی باتری بخواباند، '
                'یادآورها دیر می‌رسند یا اصلاً نمی‌رسند. '
                'این قدم‌ها را برای گوشی‌ات انجام بده:',
      steps: status.ignoringBatteryOptimizations == true
          ? const []
          : guidance.batteryStepsFa,
      buttonLabel: 'باز کردن تنظیمات باتری',
      onPressed: () => _open(
        widget.client.openBatteryOptimizationSettings,
        'تنظیمات باز نشد؛ قدم‌های همین کارت را دستی انجام بده.',
      ),
    );
  }

  Widget _autostartCard(
    BuildContext context,
    ReminderReliabilityStatus status,
  ) {
    final guidance = brandGuidance(status.deviceBrand);
    return _stepsCard(
      context,
      icon: GardenIcons.restartAltOutlined,
      title: 'شروع خودکار بعد از ری‌استارت',
      body:
          'برای اینکه بعد از روشن شدن دوبارهٔ گوشی، یادآورها '
          'خودشان برگردند، شروع خودکار برنامه باید مجاز باشد. '
          'راهنمای ${guidance.displayNameFa}:',
      steps: guidance.autostartStepsFa,
      buttonLabel: 'باز کردن تنظیمات شروع خودکار',
      onPressed: () => _open(
        widget.client.openAutostartSettings,
        'صفحهٔ شروع خودکار پیدا نشد؛ قدم‌های همین کارت را دستی '
        'انجام بده.',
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
        'وضعیت این مورد روی گوشی‌ات خوانده نشد (نامشخص). '
            'اگر یادآوری دیر رسید، از دکمهٔ زیر بررسی‌اش کن.',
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
                true => 'درست است',
                false => 'نیاز به اقدام دارد',
                null => 'نامشخص',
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
                    label: state ? 'درست است' : 'نیاز به اقدام دارد',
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
                      '${_faDigits('${i + 1}')}.',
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

/// Latin digits -> Persian digits, for numbers shown on this page.
String _faDigits(String input) {
  const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  return input.replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => fa[int.parse(m.group(0)!)],
  );
}

String _faDateTime(DateTime when) {
  String two(int v) => _faDigits(v.toString().padLeft(2, '0'));
  return '${_faDigits('${when.year}')}/${two(when.month)}/'
      '${two(when.day)} ساعت ${two(when.hour)}:${two(when.minute)}';
}
