import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/billing/billing_config.dart';
import '../../core/billing/entitlement.dart';
import '../../core/billing/entitlement_controller.dart';
import '../../core/design_system/garden_components.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart' show GardenGlassSection, gardenFaNum;
import '../coach/v6_lane_widgets.dart' show ClayAssets, ClayImage;
import 'premium_gate.dart';

/// Trial-ending upgrade reminder (owner order 2026-12-15):
/// like YouTube Premium / Spotify, the app itself tells the
/// user when the free trial is about to end — a professional
/// bottom sheet, never a blocking wall.
///
/// Frequency law (quiet by design):
/// * at most ONE sheet when ≤2 days remain, and ONE at expiry;
/// * never on first run / during onboarding;
/// * never for paid, lifetime or grandfathered users;
/// * dismissing («فعلاً نه») is final for that threshold —
///   the marker is persisted per trial, so relaunching the
///   app never re-nags;
/// * a stale expiry (trial ended long ago) stays silent.
enum TrialReminderKind { endingSoon, expired }

/// Pure decision, unit-testable with a fake clock. [shownFor]
/// holds the trial-start epoch millis each threshold was
/// already shown for (null = never shown).
TrialReminderKind? decideTrialReminder({
  required DateTime? trialStartedAt,
  required DateTime now,
  required bool hasPaidAccess,
  required bool onboardingSeen,
  int? endingSoonShownFor,
  int? expiredShownFor,
}) {
  if (!onboardingSeen || hasPaidAccess || trialStartedAt == null) {
    return null;
  }
  final endsAt = trialStartedAt.add(BillingConfig.trialDuration);
  final trialKey = trialStartedAt.millisecondsSinceEpoch;
  if (now.isBefore(endsAt)) {
    final remaining = endsAt.difference(now);
    if (remaining <= const Duration(days: 2) &&
        endingSoonShownFor != trialKey) {
      return TrialReminderKind.endingSoon;
    }
    return null;
  }
  // Expired: one quiet sheet, only while the ending is fresh
  // (14 days) — an old lapsed trial must not nag on return.
  if (now.difference(endsAt) <= const Duration(days: 14) &&
      expiredShownFor != trialKey) {
    return TrialReminderKind.expired;
  }
  return null;
}

const String _endingSoonKey = 'trial_reminder_ending_soon_for';
const String _expiredKey = 'trial_reminder_expired_for';

/// Wraps the shell: checks once after the first frame and
/// shows the sheet when [decideTrialReminder] says so. Lives
/// inside the onboarding gate, so first run never sees it.
class TrialReminderHost extends ConsumerStatefulWidget {
  const TrialReminderHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<TrialReminderHost> createState() => _TrialReminderHostState();
}

class _TrialReminderHostState extends ConsumerState<TrialReminderHost> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    if (_checked || !mounted) return;
    _checked = true;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final state = ref.read(entitlementControllerProvider);
    final now = DateTime.now();
    final source = state.entitlement.source;
    final hasPaidAccess =
        state.record.grandfathered ||
        source == EntitlementSource.subscription ||
        source == EntitlementSource.periodicPass ||
        source == EntitlementSource.lifetime ||
        source == EntitlementSource.grandfathered;
    final kind = decideTrialReminder(
      trialStartedAt: state.record.trialStartedAt,
      now: now,
      hasPaidAccess: hasPaidAccess,
      onboardingSeen: prefs.getBool('onboarding_seen') == true,
      endingSoonShownFor: prefs.getInt(_endingSoonKey),
      expiredShownFor: prefs.getInt(_expiredKey),
    );
    if (kind == null || !mounted) return;
    // Mark before showing: even a force-close mid-sheet must
    // not turn into a repeat nag on next launch.
    final trialKey = state.record.trialStartedAt!.millisecondsSinceEpoch;
    await prefs.setInt(
      kind == TrialReminderKind.endingSoon ? _endingSoonKey : _expiredKey,
      trialKey,
    );
    if (!mounted) return;
    final daysLeft = state.entitlement.daysRemainingAt(now);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => TrialReminderSheet(
        kind: kind,
        daysLeft: daysLeft,
        onUpgrade: () {
          Navigator.of(sheetContext).pop();
          showPaywall(
            context,
            kind == TrialReminderKind.expired
                ? PaywallTrigger.trialEnded
                : PaywallTrigger.settings,
          );
        },
        onDismiss: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The sheet itself: one fact, one upgrade action, one equal
/// «فعلاً نه». Data-safety sentence always present.
class TrialReminderSheet extends StatelessWidget {
  const TrialReminderSheet({
    super.key,
    required this.kind,
    required this.daysLeft,
    required this.onUpgrade,
    required this.onDismiss,
  });

  final TrialReminderKind kind;
  final int? daysLeft;
  final VoidCallback onUpgrade;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final ending = kind == TrialReminderKind.endingSoon;
    final title = ending
        ? 'هفتهٔ آزمایشی‌ت داره تموم می‌شه'
        : 'هفتهٔ آزمایشی تموم شد';
    final body = ending
        ? '${daysLeft == 1 ? 'فقط ۱ روز' : '${gardenFaNum(daysLeft ?? 2)} روز'} '
              'از پریمیوم رایگانت مونده. اگه دوست داشتی، '
              'بدون وقفه ادامه‌ش بده.'
        : 'داده‌هات سر جاشونه و چیزی قفل یا حذف نشده. '
              'اگه دوست داشتی، پریمیوم رو ادامه بده.';
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.pageMargin,
          0,
          tokens.pageMargin,
          tokens.spacingLg,
        ),
        child: GardenGlassSection(
          padding: EdgeInsets.all(tokens.spacingXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const ClayImage(
                    ClayAssets.flower,
                    size: 56,
                    semanticLabel: 'پریمیوم باغ',
                  ),
                  SizedBox(width: tokens.spacingMd),
                  Expanded(
                    child: Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        color: tokens.onSurface,
                        fontWeight: FontWeight.w700,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacingSm),
              Text(
                body,
                style: textTheme.bodyMedium?.copyWith(
                  color: tokens.mutedText,
                  height: 1.8,
                ),
              ),
              SizedBox(height: tokens.spacingLg),
              Row(
                children: [
                  Expanded(
                    child: GardenButton(
                      label: 'فعلاً نه',
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: onDismiss,
                    ),
                  ),
                  SizedBox(width: tokens.spacingMd),
                  Expanded(
                    child: GardenButton(
                      label: 'ارتقا بده',
                      expand: true,
                      onPressed: onUpgrade,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
