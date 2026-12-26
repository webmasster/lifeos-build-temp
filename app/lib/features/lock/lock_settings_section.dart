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
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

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

  static String get title => const AppStrings(AppLanguage.fa).smAppLock;
  static String get recoveryWarning =>
      const AppStrings(AppLanguage.fa).smIfYouForgetYourPinThereIs;
  static String get widgetNote =>
      const AppStrings(AppLanguage.fa).smTheHomeScreenWidgetShowsTodayS;

  @override
  ConsumerState<LockSettingsSection> createState() =>
      _LockSettingsSectionState();
}

class _LockSettingsSectionState extends ConsumerState<LockSettingsSection> {
  AppStrings get s => ref.read(appStringsProvider);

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
        biometricNote = s.smBiometricVerificationDidNotCompleteSoFor;
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(
      ok
          ? s.smAppLockIsOnNextTimeYou.smArgs([biometricNote])
          : s.smTurningOnTheLockFailedTryOnce,
    );
    await _refreshAvailability();
  }

  Future<void> _changePinFlow() async {
    final proof = await _authorize(s.smToChangeThePinEnterTheCurrent);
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
    _snack(
      ok ? s.smYourGardenPinChanged : s.smCurrentPinWasNotCorrectNothingChanged,
    );
  }

  Future<void> _disableFlow() async {
    final proof = await _authorize(s.smToTurnOffTheLockEnterYour);
    if (proof == null || !mounted) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .disable(pin: proof.pin, biometricVerified: proof.biometric);
    if (!mounted) return;
    setState(() => _busy = false);
    _snack(ok ? s.smAppLockTurnedOff : s.smPinWasNotCorrectTheLockStayed);
  }

  Future<void> _setTimeout(AppLockTimeout timeout) async {
    final current = ref.read(appLockControllerProvider).record?.timeout;
    if (current == timeout) return;
    final proof = await _authorize(s.smToChangeLockTimingEnterYourPin);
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
          ? s.smLockTimingSetTo.smArgs([_lockTimeoutLabel(s, timeout)])
          : s.smPinWasNotCorrectNothingChanged,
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
      final proof = await _authorize(s.smToTurnOffFingerprintEnterYourPin);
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
                ? s.smFingerprintOrFaceUnlockIsOn
                : s.smBiometricUnlockTurnedOffOnlyThePin)
          : s.smItDidNotWorkNothingChanged,
    );
    await _refreshAvailability();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final lock = ref.watch(appLockControllerProvider);
    final record = lock.record;

    Widget body;
    switch (lock.phase) {
      case AppLockPhase.checking:
        body = ListTile(
          minTileHeight: 56,
          leading: GardenIcon(GardenIcons.lockClockOutlined),
          title: Text(s.smCheckingAppLock),
        );
      case AppLockPhase.unavailable:
        body = ListTile(
          minTileHeight: 56,
          leading: GardenIcon(GardenIcons.lockOpenOutlined),
          title: Text(s.smAppLockIsNotAvailableOnThis),
          subtitle: Text(s.smSecureStorageIsNotActiveInThis),
        );
      case AppLockPhase.error:
        body = ListTile(
          minTileHeight: 56,
          leading: GardenIcon(GardenIcons.lockOutline, color: tokens.errorText),
          title: Text(s.smAppLockCouldNotBeRead),
          subtitle: Text(s.smYourDataIsIntactTryAgain),
          trailing: TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () =>
                ref.read(appLockControllerProvider.notifier).retryInit(),
            child: Text(s.retry),
          ),
        );
      case AppLockPhase.disabled:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.smSetADigitPinSoEveryTime,
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              s.smIfYouForgetYourPinThereIs,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.warningText,
                height: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              s.smTheHomeScreenWidgetShowsTodayS,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingMd),
            BlackPillButton(
              label: s.smTurnOnAppLock,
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
                    s.smAppLockIsOn,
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
              s.smAfterLeavingTheAppWhenShouldIt,
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
            SizedBox(height: tokens.spacingSm),
            Wrap(
              spacing: tokens.spacingSm,
              runSpacing: tokens.spacingSm,
              children: [
                for (final timeout in AppLockTimeout.values)
                  ChoiceChip(
                    label: Text(_lockTimeoutLabel(s, timeout)),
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
                s.smImmediatelyMeansItAsksForThePin,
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
                title: Text(s.smUnlockWithFingerprintOrFace2),
                subtitle: Text(
                  _availability == BiometricAvailability.available
                      ? s.smBesidesYourPinItAlsoOpensWith
                      : s.smNoFingerprintOrFaceIsActiveOn,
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
                s.smYourPhoneHasFingerprintOrFaceBut,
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
              title: Text(s.smChangeGardenPin),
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
              title: Text(s.smTurnOffAppLock),
              subtitle: Text(s.smWithCurrentPinOrBiometricVerification),
              onTap: enabled ? _disableFlow : null,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              s.smIfYouForgetYourPinThereIs,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.warningText,
                height: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              s.smTheHomeScreenWidgetShowsTodayS,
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
                  s.smAppLock,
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
class _SetPinSheet extends ConsumerStatefulWidget {
  const _SetPinSheet({
    required this.biometricAvailable,
    this.changeOnly = false,
  });

  final bool biometricAvailable;
  final bool changeOnly;

  @override
  ConsumerState<_SetPinSheet> createState() => _SetPinSheetState();
}

class _SetPinSheetState extends ConsumerState<_SetPinSheet> {
  AppStrings get s => ref.read(appStringsProvider);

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
        setState(() => _error = s.smPinMustBeToDigits);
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
          _error = s.smTheTwoPinsDidNotMatchEnter;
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
    ref.watch(appStringsProvider);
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
                0 => s.smChooseAPinForYourGarden,
                1 => s.smEnterTheSamePinAgain,
                _ => s.smHowShouldTheLockWork,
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
                0 => s.smToDigits.smArgs([s.smIfYouForgetYourPinThereIs]),
                1 => s.smSoWeAreSureYouDidNot,
                _ => s.smChangeThemInSettingsAnytimeChangingThem,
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
                s.smAfterLeavingTheAppWhenShouldIt2,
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
                      label: Text(_lockTimeoutLabel(s, timeout)),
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
                  title: Text(s.smUnlockWithFingerprintOrFace2),
                  subtitle: Text(s.smBesidesYourPinThePinIsAlways),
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
                label: _step == 2 ? s.smTurnOnLock : s.smContinue,
                onPressed: _step == 0 && _digits.length < 4 ? null : _continue,
              ),
              SizedBox(height: tokens.spacingSm),
            ],
            V6QuietPillButton(
              label: s.cancel,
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
  AppStrings get s => ref.read(appStringsProvider);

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
    ref.watch(appStringsProvider);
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
            Center(
              child: ClayImage(
                ClayAssets.quitShield,
                size: 72,
                semanticLabel: s.smDAppLockShield,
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
              label: s.cancel,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

String _lockTimeoutLabel(AppStrings s, AppLockTimeout timeout) =>
    switch (timeout) {
      AppLockTimeout.immediate => s.smLockImmediately,
      AppLockTimeout.oneMinute => s.smLockOneMinute,
      AppLockTimeout.fiveMinutes => s.smLockFiveMinutes,
      AppLockTimeout.fifteenMinutes => s.smLockFifteenMinutes,
    };
