import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/billing/entitlement.dart';
import '../../core/lock/app_lock.dart';
import '../../core/lock/biometric_auth.dart';
import '../premium/premium_gate.dart';
import '../../core/design_system/garden_components.dart'
    show BlackPillButton, GardenDirectionalIcon;
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart'
    show ClayAssets, ClayImage, V6QuietPillButton;
import 'pin_pad.dart';
import '../../core/design_system/garden_icons.dart';

/// Settings section for the whole-app lock (Track A2).
///
/// Default OFF; existing users see exactly this opt-in card and
/// nothing changes until they set a PIN. Every change after that
/// (timeout, biometric, change PIN, disable) first asks for the
/// current PIN or a biometric prompt — being inside an unlocked
/// session is not enough to weaken the lock. The recovery copy
/// is deliberately blunt, here and on the lock screen: there is
/// no backdoor and a forgotten PIN cannot be reset.
class LockSettingsSection extends ConsumerStatefulWidget {
  const LockSettingsSection({super.key});

  static const String title = 'قفل باغ';
  static const String recoveryWarning =
      'اگه رمزت رو فراموش کنی، راه بازیابی یا درِ پشتی وجود '
      'نداره؛ برنامه قفل می‌مونه و داده‌هات رمزگذاری‌شده روی '
      'همین گوشی می‌مونه. فقط پشتیبان رمزدار خودت می‌تونه توی '
      'یه نصب تازه برگردوندش. رمز رو جایی امن یادداشت کن.';
  static const String widgetNote =
      'ویجت صفحهٔ اصلی گوشی تعداد کارها و عادت‌های امروز رو '
      'نشون می‌ده؛ قفل برنامه اون رو پنهان نمی‌کنه.';

  @override
  ConsumerState<LockSettingsSection> createState() =>
      _LockSettingsSectionState();
}

class _LockSettingsSectionState extends ConsumerState<LockSettingsSection> {
  BiometricAvailability? _availability;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refreshAvailability();
  }

  Future<void> _refreshAvailability() async {
    final availability = await ref
        .read(appLockControllerProvider.notifier)
        .biometricAvailability();
    if (mounted) setState(() => _availability = availability);
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Asks for the current PIN (or biometric) and returns the
  /// proof for the controller operation, or null when cancelled.
  Future<({String? pin, bool biometric})?> _authorize(String title) async {
    final record = ref.read(appLockControllerProvider).record;
    if (record == null) return null;
    return showModalBottomSheet<({String? pin, bool biometric})>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AuthorizeSheet(
        title: title,
        pinLength: record.pinLength,
        biometricAvailable:
            record.biometricEnabled &&
            _availability == BiometricAvailability.available,
      ),
    );
  }

  Future<void> _enableFlow() async {
    // Phase 2: enabling the whole-app lock is premium. An
    // already-enabled lock is never gated — unlock, change PIN
    // and disable stay free even after a subscription lapses, so
    // nobody can be locked out of their own garden by billing.
    if (!hasPremiumFeature(ref, PremiumFeature.appLock)) {
      await showPaywall(context, PaywallTrigger.appLock);
      if (!mounted || !hasPremiumFeature(ref, PremiumFeature.appLock)) {
        return;
      }
    }
    final result = await showModalBottomSheet<_SetPinResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SetPinSheet(
        biometricAvailable: _availability == BiometricAvailability.available,
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _busy = true);
    final controller = ref.read(appLockControllerProvider.notifier);
    final ok = await controller.enable(
      pin: result.pin,
      timeout: result.timeout,
      biometricEnabled: result.biometricEnabled,
    );
    var biometricNote = '';
    if (ok && result.biometricEnabled) {
      // Prove the biometric path works before relying on it at
      // the gate; if the prompt fails, keep the PIN lock and
      // turn biometric back off honestly.
      final proven = await controller.authenticateForSettings();
      if (!proven) {
        await controller.setBiometricEnabled(false, pin: result.pin);
        biometricNote =
            ' تأیید زیستی انجام نشد، پس فعلاً فقط با رمز باز می‌شه.';
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(
      ok
          ? 'قفل باغ فعال شد. دفعهٔ بعد که برگردی، رمزت رو می‌خواد.'
                '$biometricNote'
          : 'فعال‌کردن قفل نشد. یه بار دیگه تلاش کن.',
    );
    await _refreshAvailability();
  }

  Future<void> _changePinFlow() async {
    final proof = await _authorize('برای تغییر رمز، رمز فعلی رو بزن');
    if (proof == null || !mounted) return;
    final result = await showModalBottomSheet<_SetPinResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          const _SetPinSheet(biometricAvailable: false, changeOnly: true),
    );
    if (result == null || !mounted) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .changePin(
          newPin: result.pin,
          currentPin: proof.pin,
          biometricVerified: proof.biometric,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(ok ? 'رمز باغت عوض شد.' : 'رمز فعلی درست نبود؛ چیزی عوض نشد.');
  }

  Future<void> _disableFlow() async {
    final proof = await _authorize('برای خاموش‌کردن قفل، رمزت رو بزن');
    if (proof == null || !mounted) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .disable(pin: proof.pin, biometricVerified: proof.biometric);
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(ok ? 'قفل باغ خاموش شد.' : 'رمز درست نبود؛ قفل روشن موند.');
  }

  Future<void> _setTimeout(AppLockTimeout timeout) async {
    final current = ref.read(appLockControllerProvider).record?.timeout;
    if (current == timeout) return;
    final proof = await _authorize('برای تغییر زمان قفل، رمزت رو بزن');
    if (proof == null || !mounted) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .setTimeout(
          timeout,
          pin: proof.pin,
          biometricVerified: proof.biometric,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(
      ok
          ? 'زمان قفل روی «${timeout.labelFa}» تنظیم شد.'
          : 'رمز درست نبود؛ چیزی عوض نشد.',
    );
  }

  Future<void> _setBiometric(bool enabled) async {
    setState(() => _busy = true);
    bool ok;
    if (enabled) {
      // The system prompt inside is both the enrollment proof
      // and the authorization.
      ok = await ref
          .read(appLockControllerProvider.notifier)
          .setBiometricEnabled(true);
    } else {
      final proof = await _authorize('برای خاموش‌کردن اثر انگشت، رمزت رو بزن');
      if (proof == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      ok = await ref
          .read(appLockControllerProvider.notifier)
          .setBiometricEnabled(
            false,
            pin: proof.pin,
            biometricVerified: proof.biometric,
          );
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(
      ok
          ? (enabled
                ? 'بازکردن با اثر انگشت یا چهره فعال شد.'
                : 'بازکردن زیستی خاموش شد؛ فقط رمز می‌مونه.')
          : 'انجام نشد؛ چیزی عوض نشد.',
    );
    await _refreshAvailability();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final lock = ref.watch(appLockControllerProvider);
    final record = lock.record;

    Widget body;
    switch (lock.phase) {
      case AppLockPhase.checking:
        body = const ListTile(
          minTileHeight: 56,
          leading: GardenIcon(GardenIcons.lockClockOutlined),
          title: Text('در حال بررسی قفل باغ…'),
        );
      case AppLockPhase.unavailable:
        body = const ListTile(
          minTileHeight: 56,
          leading: GardenIcon(GardenIcons.lockOpenOutlined),
          title: Text('قفل باغ روی این دستگاه در دسترس نیست'),
          subtitle: Text(
            'ذخیره‌سازی امن روی این نسخه فعال نیست، پس قفل رو '
            'نمی‌تونیم امن نگه داریم و روشنش نمی‌کنیم.',
          ),
        );
      case AppLockPhase.error:
        body = ListTile(
          minTileHeight: 56,
          leading: GardenIcon(GardenIcons.lockOutline, color: tokens.errorText),
          title: const Text('خواندن قفل باغ نشد'),
          subtitle: const Text('داده‌هات سر جاشه؛ دوباره تلاش کن.'),
          trailing: TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () =>
                ref.read(appLockControllerProvider.notifier).retryInit(),
            child: const Text('تلاش دوباره'),
          ),
        );
      case AppLockPhase.disabled:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'یه رمز ۴ تا ۶ رقمی بذار تا هر بار که برمی‌گردی، '
              'باغت فقط برای خودت باز بشه. پیش‌فرض خاموشه و تا '
              'خودت روشنش نکنی هیچی عوض نمی‌شه.',
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              LockSettingsSection.recoveryWarning,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.warningText,
                height: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              LockSettingsSection.widgetNote,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingMd),
            BlackPillButton(
              label: 'فعال‌کردن قفل باغ',
              icon: GardenIcons.lockOutlined,
              onPressed: _busy ? null : _enableFlow,
            ),
          ],
        );
      case AppLockPhase.locked:
      case AppLockPhase.unlocked:
        // Settings is only reachable unlocked in practice; the
        // locked arm renders the same controls disabled rather
        // than pretending the lock is off.
        final enabled = lock.phase == AppLockPhase.unlocked && !_busy;
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GardenIcon(GardenIcons.lock, color: tokens.successText),
                SizedBox(width: tokens.spacingSm),
                Expanded(
                  child: Text(
                    'قفل باغ روشنه',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.spacingMd),
            Text(
              'بعد از بیرون‌رفتن از برنامه، کی دوباره قفل بشه؟',
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
            SizedBox(height: tokens.spacingSm),
            Wrap(
              spacing: tokens.spacingSm,
              runSpacing: tokens.spacingSm,
              children: [
                for (final timeout in AppLockTimeout.values)
                  ChoiceChip(
                    label: Text(timeout.labelFa),
                    selected: record?.timeout == timeout,
                    onSelected: enabled ? (_) => _setTimeout(timeout) : null,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.spacingMd,
                      vertical: tokens.spacingMd,
                    ),
                  ),
              ],
            ),
            if (record?.timeout == AppLockTimeout.immediate) ...[
              SizedBox(height: tokens.spacingSm),
              Text(
                '«فوراً» یعنی با هر بار بیرون‌رفتن از برنامه '
                '(حتی برای انتخاب فایل پشتیبان) دوباره رمز '
                'می‌خواد.',
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.mutedText,
                  height: 1.8,
                ),
              ),
            ],
            if (_availability == BiometricAvailability.available ||
                (record?.biometricEnabled ?? false)) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('بازکردن با اثر انگشت یا چهره'),
                subtitle: Text(
                  _availability == BiometricAvailability.available
                      ? 'کنار رمزت، با تأیید زیستی گوشی هم باز می‌شه.'
                      : 'الان روی گوشی اثر انگشت یا چهره‌ای فعال '
                            'نیست؛ با رمزت وارد شو.',
                ),
                value: record?.biometricEnabled ?? false,
                onChanged:
                    enabled && _availability == BiometricAvailability.available
                    ? _setBiometric
                    : null,
              ),
            ] else if (_availability == BiometricAvailability.notEnrolled) ...[
              SizedBox(height: tokens.spacingSm),
              Text(
                'گوشی‌ات اثر انگشت یا چهره داره ولی هنوز توی '
                'تنظیمات گوشی فعالش نکردی؛ اول اونجا فعالش کن، '
                'بعد اینجا روشنش کن.',
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.mutedText,
                  height: 1.8,
                ),
              ),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: const GardenIcon(GardenIcons.pinOutlined),
              title: const Text('تغییر رمز باغ'),
              trailing: const GardenDirectionalIcon(
                icon: GardenIcons.chevronRight,
              ),
              onTap: enabled ? _changePinFlow : null,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              minTileHeight: 56,
              leading: GardenIcon(
                GardenIcons.lockOpenOutlined,
                color: tokens.errorText,
              ),
              title: const Text('خاموش‌کردن قفل باغ'),
              subtitle: const Text('با رمز فعلی یا تأیید زیستی'),
              onTap: enabled ? _disableFlow : null,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              LockSettingsSection.recoveryWarning,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.warningText,
                height: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              LockSettingsSection.widgetNote,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
          ],
        );
    }

    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GardenIcon(GardenIcons.lockOutlined, color: tokens.successText),
              SizedBox(width: tokens.spacingSm),
              Expanded(
                child: Text(
                  LockSettingsSection.title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spacingMd),
          body,
        ],
      ),
    );
  }
}

class _SetPinResult {
  const _SetPinResult({
    required this.pin,
    required this.timeout,
    required this.biometricEnabled,
  });

  final String pin;
  final AppLockTimeout timeout;
  final bool biometricEnabled;
}

/// Set-PIN sheet: enter (4–6 digits) → confirm → options.
/// [changeOnly] skips the options step (timeout/biometric stay).
class _SetPinSheet extends StatefulWidget {
  const _SetPinSheet({
    required this.biometricAvailable,
    this.changeOnly = false,
  });

  final bool biometricAvailable;
  final bool changeOnly;

  @override
  State<_SetPinSheet> createState() => _SetPinSheetState();
}

class _SetPinSheetState extends State<_SetPinSheet> {
  final _padKey = GlobalKey<PinPadState>();
  int _step = 0; // 0 enter, 1 confirm, 2 options
  String _firstPin = '';
  String _digits = '';
  String? _error;
  AppLockTimeout _timeout = AppLockTimeout.oneMinute;
  bool _biometric = false;

  void _continue() {
    if (_step == 0) {
      if (!isValidAppPin(_digits)) {
        setState(() => _error = 'رمز باید ۴ تا ۶ رقم باشه.');
        return;
      }
      setState(() {
        _firstPin = _digits;
        _digits = '';
        _error = null;
        _step = 1;
      });
      _padKey.currentState?.clear();
    } else if (_step == 1) {
      if (_digits != _firstPin) {
        setState(() {
          _error = 'دو رمز یکی نشدن. از اول بزنشون.';
          _step = 0;
          _firstPin = '';
          _digits = '';
        });
        _padKey.currentState?.clear();
        return;
      }
      if (widget.changeOnly) {
        Navigator.of(context).pop(
          _SetPinResult(
            pin: _firstPin,
            timeout: _timeout,
            biometricEnabled: false,
          ),
        );
      } else {
        setState(() {
          _error = null;
          _step = 2;
        });
      }
    } else {
      Navigator.of(context).pop(
        _SetPinResult(
          pin: _firstPin,
          timeout: _timeout,
          biometricEnabled: _biometric,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          tokens.pageMargin,
          tokens.spacingXl,
          tokens.pageMargin,
          tokens.spacingXl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              switch (_step) {
                0 => 'یه رمز برای باغت انتخاب کن',
                1 => 'همون رمز رو دوباره بزن',
                _ => 'قفل چطور کار کنه؟',
              },
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              switch (_step) {
                0 => '۴ تا ۶ رقم. ${LockSettingsSection.recoveryWarning}',
                1 => 'برای اینکه مطمئن بشیم اشتباه نزدی.',
                _ =>
                  'هر وقت خواستی از تنظیمات عوضشون می‌کنی؛ '
                      'تغییرشون رمز فعلی رو می‌خواد.',
              },
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            if (_step < 2)
              PinPad(
                key: _padKey,
                autofocus: true,
                expectedLength: _step == 1 ? _firstPin.length : null,
                onChanged: (digits) {
                  setState(() {
                    _digits = digits;
                    _error = null;
                  });
                  if (_step == 1 && digits.length == _firstPin.length) {
                    _continue();
                  }
                },
              )
            else ...[
              Text(
                'بعد از بیرون‌رفتن از برنامه، کی قفل بشه؟',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.6,
                ),
              ),
              SizedBox(height: tokens.spacingSm),
              Wrap(
                spacing: tokens.spacingSm,
                runSpacing: tokens.spacingSm,
                children: [
                  for (final timeout in AppLockTimeout.values)
                    ChoiceChip(
                      label: Text(timeout.labelFa),
                      selected: _timeout == timeout,
                      onSelected: (_) => setState(() => _timeout = timeout),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacingMd,
                        vertical: tokens.spacingMd,
                      ),
                    ),
                ],
              ),
              if (widget.biometricAvailable)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('بازکردن با اثر انگشت یا چهره'),
                  subtitle: const Text('کنار رمزت؛ رمز همیشه راه اصلیه.'),
                  value: _biometric,
                  onChanged: (value) => setState(() => _biometric = value),
                ),
            ],
            if (_error != null) ...[
              SizedBox(height: tokens.spacingSm),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: tokens.errorText,
                  height: 1.7,
                ),
              ),
            ],
            SizedBox(height: tokens.spacingLg),
            if (_step != 1) ...[
              BlackPillButton(
                label: _step == 2 ? 'فعال‌کردن قفل' : 'ادامه',
                onPressed: _step == 0 && _digits.length < 4 ? null : _continue,
              ),
              SizedBox(height: tokens.spacingSm),
            ],
            V6QuietPillButton(
              label: 'لغو',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Current-PIN / biometric proof sheet for settings changes.
class _AuthorizeSheet extends ConsumerStatefulWidget {
  const _AuthorizeSheet({
    required this.title,
    required this.pinLength,
    required this.biometricAvailable,
  });

  final String title;
  final int pinLength;
  final bool biometricAvailable;

  @override
  ConsumerState<_AuthorizeSheet> createState() => _AuthorizeSheetState();
}

class _AuthorizeSheetState extends ConsumerState<_AuthorizeSheet> {
  bool _busy = false;

  Future<void> _biometric() async {
    setState(() => _busy = true);
    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .authenticateForSettings();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      Navigator.of(context).pop((pin: null, biometric: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          tokens.pageMargin,
          tokens.spacingXl,
          tokens.pageMargin,
          tokens.spacingXl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: ClayImage(
                ClayAssets.quitShield,
                size: 72,
                semanticLabel: 'سپر سه‌بعدی قفل باغ',
              ),
            ),
            SizedBox(height: tokens.spacingMd),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            PinPad(
              autofocus: true,
              expectedLength: widget.pinLength,
              enabled: !_busy,
              onChanged: (digits) {
                if (digits.length == widget.pinLength) {
                  Navigator.of(context).pop((pin: digits, biometric: false));
                }
              },
              onBiometric: widget.biometricAvailable ? _biometric : null,
            ),
            SizedBox(height: tokens.spacingMd),
            V6QuietPillButton(
              label: 'لغو',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
