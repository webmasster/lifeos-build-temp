import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/errors/crash_reporter.dart';
import '../../core/google_account/google_account.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';
import '../../core/version.dart';
import '../../core/notifications/alarm_sound.dart';
import '../../core/notifications/notification_policy.dart' show QuietHours;
import '../../core/lock/app_lock.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/personalization/personalization.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/garden_tokens.dart';
import '../../data/database/app_database.dart';
import '../assistant/assistant_sheet.dart';
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart';
import '../gallery/component_gallery_page.dart';
import '../lock/lock_settings_section.dart';
import '../onboarding/personalization_prompt.dart';
import '../profile/profile_repository.dart';
import '../quit/pin_dialogs.dart';
import '../quit/quit_controller.dart';
import '../tasks/tasks_controller.dart';
import 'backup_section.dart';
import 'reminder_reliability_page.dart';
import 'theme_mode_cards.dart';

/// Text-size setting (P0-8). Lives in its own SharedPreferences key
/// in the SAME storage as the other settings, but outside
/// [AppSettings]: that class lives in app_settings.dart, which is
/// outside this task's file list, so the scale is kept here as a
/// plain double with the same write-first-then-state pattern the
/// settings controller uses. main() overrides this provider with
/// the stored value at startup and applies it app-wide via
/// MediaQuery textScaler. A future cleanup may fold the key into
/// AppSettings (key: 'text_scale', default 1.0).
const String textScalePrefsKey = 'text_scale';
const double textScaleSmall = 0.85;
const double textScaleNormal = 1.0;
const double textScaleLarge = 1.3;

final textScaleProvider = StateProvider<double>((ref) => textScaleNormal);

/// Settings — Living Garden «من» (Step 4b): theme (persisted),
/// performance/particles/reduce-motion, component gallery entry,
/// notifications (the toggle really enables/disables reminder
/// scheduling via the tasks controller), alarm sound, reminder
/// reliability, profile, coach thresholds, quit lock, language
/// (Persian only), crash-reporting consent, privacy, about, backup
/// and a working "delete local data" action. Presentation only —
/// every control keeps its exact previous behaviour.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  /// Delete-local-data flow: deleting everything REQUIRES an
  /// export first. The dialog runs the Phase 1.3 encrypted
  /// backup flow (password → save via the system file picker or
  /// share sheet) and the Delete button stays disabled until a
  /// backup file was actually saved/shared in this dialog.
  /// No raw error text or file path is ever shown. After the
  /// wipe, all scheduled notifications are cancelled too
  /// (a deleted task must never fire a reminder).
  Future<void> _confirmDeleteLocalData(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final strings = ref.read(appStringsProvider);
    var exported = false;
    var exportNote = '';
    // Phase 4: explicit, separate choice for the Drive copy.
    // Default OFF: deleting local data must never silently
    // delete (or silently keep) the cloud backup — the user
    // decides, in words, in this dialog.
    var deleteDriveCopy = false;
    final googleSignedIn = ref.read(googleAccountControllerProvider).signedIn;
    final confirmed = await showGardenChromeDialog<bool>(
      context,
      title: strings.deleteConfirmTitle,
      child: StatefulBuilder(
        builder: (context, setDialogState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.deleteConfirmBody),
            const SizedBox(height: GardenSpace.s12),
            Text(
              ref.read(appStringsProvider).deleteBackupFirst,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (exportNote.isNotEmpty) ...[
              const SizedBox(height: GardenSpace.s8),
              Text(exportNote),
            ],
            const SizedBox(height: GardenSpace.s12),
            GardenButton(
              label: ref.read(appStringsProvider).takeEncryptedBackup,
              icon: GardenIcons.lockOutlined,
              kind: GardenButtonKind.secondary,
              expand: true,
              onPressed: () async {
                final done = await runEncryptedBackupExport(context, ref);
                setDialogState(() {
                  if (done) {
                    exported = true;
                    exportNote = ref
                        .read(appStringsProvider)
                        .encryptedBackupReady;
                  } else if (!exported) {
                    exportNote = ref.read(appStringsProvider).noBackupYetDelete;
                  }
                });
              },
            ),
            if (googleSignedIn) ...[
              const SizedBox(height: GardenSpace.s12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: deleteDriveCopy,
                onChanged: (value) =>
                    setDialogState(() => deleteDriveCopy = value ?? false),
                title: Text(ref.read(appStringsProvider).deleteDriveCopyTitle),
                subtitle: Text(
                  ref.read(appStringsProvider).deleteDriveCopyHint,
                ),
              ),
            ],
            const SizedBox(height: GardenSpace.s20),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: GardenSpace.s8,
              runSpacing: GardenSpace.s8,
              children: [
                GardenButton(
                  label: strings.cancel,
                  kind: GardenButtonKind.ghost,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                GardenButton(
                  label: strings.delete,
                  kind: GardenButtonKind.danger,
                  // Disabled until an export succeeded in this dialog.
                  onPressed: exported
                      ? () => Navigator.of(context).pop(true)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    if (deleteDriveCopy) {
      // Remote first: if Drive cannot be reached, abort the
      // whole deletion instead of wiping locally while the user
      // believes the cloud copy is gone too.
      final remoteDeleted = await ref
          .read(googleAccountControllerProvider.notifier)
          .deleteRemoteData();
      if (!remoteDeleted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ref.read(appStringsProvider).driveUnreachableNothingDeleted,
              ),
            ),
          );
        }
        return;
      }
    }
    await ref.read(appDatabaseProvider).deleteAllLocalData();
    // "Delete everything" also removes the daily auto-backups,
    // pre-restore snapshots and their device key — no restorable
    // copy may survive the wipe.
    await clearAutoBackups(ref);
    await ref.read(settingsControllerProvider.notifier).resetAll();
    // The wipe includes the app lock record (secure storage,
    // not cleared by resetAll) and personalization state.
    await ref.read(appLockControllerProvider.notifier).clearAfterDataWipe();
    ref.invalidate(personalizationProvider);
    // resetAll clears every pref, including the crash-reporting
    // consent — close the live gate too so the in-memory state
    // cannot keep reporting after the user wiped everything.
    ref.read(crashReportingConsentProvider.notifier).state = false;
    ref.read(crashReporterProvider).setConsentGranted(false);
    await ref.read(notificationServiceProvider).cancelAll();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.deletedMessage),
        margin: gardenSnackBarMargin(context),
      ),
    );
  }

  Future<void> _confirmDeleteAllQuitData(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final strings = ref.read(appStringsProvider);
    final confirmed = await showGardenChromeDialog<bool>(
      context,
      title: strings.quitDeleteAllConfirmTitle,
      child: Text(strings.quitDeleteAllConfirmBody),
      actions: [
        GardenButton(
          label: strings.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GardenButton(
          label: strings.delete,
          kind: GardenButtonKind.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(quitControllerProvider.notifier).deleteAllQuitData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.quitDeleteAllDone),
        margin: gardenSnackBarMargin(context),
      ),
    );
  }

  /// Privacy summary (P0-2). Key points only — the full text lives
  /// in PRIVACY.md at the repo root and is published with the store
  /// listing; nothing here is pasted in full.
  Future<void> _showPrivacyDialog(BuildContext context, WidgetRef ref) async {
    final strings = ref.read(appStringsProvider);
    await showGardenChromeDialog<void>(
      context,
      title: strings.privacy,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.privacyIntro),
          SizedBox(height: GardenSpace.s8),
          Text(strings.privacyLocal),
          Text(strings.privacyNoAds),
          Text(strings.privacyPayment),
          Text(strings.privacyCrash),
          Text(strings.privacyReminders),
          Text(strings.privacyBackupFile),
          Text(strings.privacyPin),
          Text(strings.privacyDelete),
          Text(strings.privacyAssistant),
          Text(strings.privacyWeb),
          SizedBox(height: GardenSpace.s8),
          Text(
            strings.privacyFullText,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        GardenButton(
          label: strings.understood,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _sectionTitle(
    BuildContext context, {
    required GardenIconData icon,
    required String title,
  }) {
    final tokens = context.garden;
    return GardenSectionHeader(
      title: title,
      icon: icon,
      iconColor: tokens.successText,
    );
  }

  /// Group label between setting clusters (v2 grouping law):
  /// quiet eyebrow, never a card of its own.
  Widget _groupLabel(BuildContext context, String label) {
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.only(
        top: tokens.sectionGap,
        bottom: tokens.sectionHeaderGap,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: tokens.mutedText,
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final settings = ref.watch(settingsControllerProvider);
    final notifier = ref.read(settingsControllerProvider.notifier);
    final textScale = ref.watch(textScaleProvider);
    final quitAsync = ref.watch(quitControllerProvider);
    final quitState = quitAsync.valueOrNull;
    final notificationService = ref.watch(notificationServiceProvider);
    final localNotifications = notificationService is LocalNotificationService
        ? notificationService
        : null;
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;

    return GardenPageBackground(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          tokens.pageMargin,
          tokens.spacingLg,
          tokens.pageMargin,
          // + floating-dock clearance (see app_shell).
          tokens.spacingXxl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          // v8 declutter: the segment above already says
          // «تنظیمات» — one quiet title row, no eyebrow, no
          // explanatory paragraph repeating the groups below.
          // v10 (owner: settings much emptier, professional):
          // Quiet title only. The profile header below carries
          // identity + plan chip (big-app pattern); everything
          // rare lives in the «پیشرفته» fold below.
          GardenEntrance(
            child: Row(
              children: [
                ClayImage(
                  ClayAssets.leaf,
                  size: 44,
                  semanticLabel: ref.watch(appStringsProvider).yourAppSettings,
                ),
                SizedBox(width: tokens.spacingMd),
                Expanded(
                  child: Text(
                    ref.watch(appStringsProvider).settings,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.titleStyle().copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const PersonalizationPrompt(),
          // Account + subscription live on «پروفایل من» now
          // (owner order 2026-12-15); settings is just
          // settings. No backup section here either — sync is
          // silent background work.
          _groupLabel(context, ref.watch(appStringsProvider).languageLabel),
          GardenGlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ref.watch(appStringsProvider).languageHint),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final language in AppLanguage.values)
                      ChoiceChip(
                        label: Text(language.nativeName),
                        selected: ref.watch(appLanguageProvider) == language,
                        onSelected: (_) => ref
                            .read(appLanguageProvider.notifier)
                            .setLanguage(language),
                      ),
                  ],
                ),
              ],
            ),
          ),
          _groupLabel(context, ref.watch(appStringsProvider).appearance),
          GardenGlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // v5 (owner order): theme mode lives here, not in
                // the chrome. v6: the sun/moon-leaf glyph morphs
                // with the theme moment on every change.
                Row(
                  children: [
                    AnimatedGardenIcon(
                      icon: switch (settings.themeMode) {
                        AppThemeMode.light => GardenIcons.themeLightGarden,
                        AppThemeMode.dark => GardenIcons.themeDarkGarden,
                        AppThemeMode.system => GardenIcons.themeSystemGarden,
                      },
                      active: true,
                      moment: GardenIconMoment.theme,
                      trigger: settings.themeMode,
                      size: 28,
                      color: tokens.successText,
                      semanticLabel: strings.themeModeChoose,
                    ),
                    SizedBox(width: tokens.spacingSm),
                    Expanded(
                      child: Text(
                        strings.themeModeChoose,
                        style: tokens.subtitleStyle().copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // No clay sun/moon here: header glyph + the
                    // three segment glyphs already say it (v8).
                  ],
                ),
                SizedBox(height: tokens.spacingMd),
                // v9 (owner rejected the segmented pill): three
                // preview cards, Apple/GitHub Appearance style.
                ThemeModeCards(
                  selected: settings.themeMode,
                  onChanged: notifier.setThemeMode,
                ),
                SizedBox(height: tokens.spacingMd),
                // P0-8: text size — Small / Normal / Large, applied
                // app-wide via MediaQuery textScaler (see main.dart).
                _sectionTitle(
                  context,
                  icon: GardenIcons.textFieldsOutlined,
                  title: ref.watch(appStringsProvider).textSize,
                ),
                SizedBox(height: tokens.spacingSm),
                SegmentedPillToggle<double>(
                  values: const [
                    textScaleSmall,
                    textScaleNormal,
                    textScaleLarge,
                  ],
                  labels: [
                    ref.watch(appStringsProvider).small,
                    ref.watch(appStringsProvider).normal,
                    ref.watch(appStringsProvider).large,
                  ],
                  selected: textScale,
                  onChanged: (value) async {
                    ref.read(textScaleProvider.notifier).state = value;
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setDouble(textScalePrefsKey, value);
                  },
                ),
              ],
            ),
          ),
          _groupLabel(context, ref.watch(appStringsProvider).reminders),
          GardenGlassSection(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: GardenSpace.s16,
              ),
              secondary: const GardenRowLeading(
                icon: GardenIcons.notificationsOutlined,
              ),
              title: Text(strings.notifications),
              subtitle: Text(
                kIsWeb
                    ? strings.notificationsSubtitleWeb
                    : strings.notificationsSubtitle,
              ),
              value: settings.notificationsEnabled,
              onChanged: (enabled) async {
                await notifier.setNotificationsEnabled(enabled);
                await ref
                    .read(tasksControllerProvider.notifier)
                    .applyNotificationSetting(enabled);
              },
            ),
          ),
          SizedBox(height: tokens.cardGap),
          // Phase 2 (F-00, signed decision #4): focus-alarm sound —
          // calm chime by default, ringing alarm as the option.
          GardenGlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(
                  context,
                  icon: GardenIcons.alarmOutlined,
                  title: strings.alarmSoundTitle,
                ),
                SizedBox(height: tokens.spacingSm),
                Text(
                  strings.alarmSoundSubtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    height: 1.8,
                  ),
                ),
                SizedBox(height: tokens.spacingMd),
                SegmentedPillToggle<AlarmSound>(
                  values: const [AlarmSound.chime, AlarmSound.ringing],
                  labels: [strings.alarmSoundChime, strings.alarmSoundRinging],
                  selected: settings.alarmSound,
                  onChanged: notifier.setAlarmSound,
                ),
              ],
            ),
          ),
          if (localNotifications != null &&
              localNotifications.remindersOff) ...[
            SizedBox(height: tokens.cardGap),
            GardenGlassSection(
              padding: EdgeInsets.zero,
              child: ListTile(
                minTileHeight: 56,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: GardenSpace.s16,
                ),
                leading: GardenRowLeading(
                  icon: GardenIcons.notificationsOffOutlined,
                  color: tokens.warningText,
                ),
                title: Text(strings.remindersOffTitle),
                subtitle: Text(strings.remindersOffBody),
              ),
            ),
          ] else if (localNotifications != null &&
              localNotifications.exactAlarmsDenied) ...[
            SizedBox(height: tokens.cardGap),
            GardenGlassSection(
              padding: EdgeInsets.zero,
              child: ListTile(
                minTileHeight: 56,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: GardenSpace.s16,
                ),
                leading: GardenRowLeading(
                  icon: GardenIcons.scheduleOutlined,
                  color: tokens.warningText,
                ),
                title: Text(strings.notifications),
                subtitle: Text(strings.remindersInexactBody),
              ),
            ),
          ],
          SizedBox(height: tokens.cardGap),
          // Phase 1.6: exact-alarm/full-screen/battery/autostart
          // status for this phone, with brand-specific guidance.
          GardenGlassSection(
            padding: EdgeInsets.zero,
            child: ListTile(
              minTileHeight: 56,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: GardenSpace.s16,
              ),
              leading: const GardenRowLeading(
                icon: GardenIcons.alarmOnOutlined,
              ),
              title: Text(ref.watch(appStringsProvider).reminderReliability),
              subtitle: Text(
                ref.watch(appStringsProvider).reminderReliabilityHint,
              ),
              trailing: const GardenDirectionalIcon(
                icon: GardenIcons.chevronRight,
              ),
              onTap: () async {
                // Priming preview on that page shows the real
                // garden name + quiet hours from personalization.
                final profile = await ProfileRepository(
                  ref.read(appDatabaseProvider),
                ).load();
                if (!context.mounted) return;
                final gardenName = ref.read(personalizationProvider).gardenName;
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => ReminderReliabilityPage(
                      onRequestPermission:
                          localNotifications?.ensureReminderPermissions,
                      gardenName: gardenName,
                      quietHours: QuietHours.fromWakeSleep(
                        wakeTime:
                            '${profile.wakeTime.hour.toString().padLeft(2, '0')}:'
                            '${profile.wakeTime.minute.toString().padLeft(2, '0')}',
                        sleepTime:
                            '${profile.sleepTime.hour.toString().padLeft(2, '0')}:'
                            '${profile.sleepTime.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _groupLabel(context, ref.watch(appStringsProvider).myApp),
          // Track A2: personalization entry + whole-app lock
          // (optional, default off).
          const PersonalizationSettingsEntry(),
          SizedBox(height: tokens.cardGap),
          const AssistantSettingsEntry(),
          SizedBox(height: tokens.cardGap),
          const LockSettingsSection(),
          SizedBox(height: tokens.cardGap),
          // v10 declutter: coach thresholds + quit settings are
          // rare — one quiet fold, still fully reachable.
          _SettingsFold(
            icon: GardenIcons.tuneOutlined,
            title: ref.watch(appStringsProvider).coachAndQuit,
            children: [
              GardenGlassSection(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(
                      context,
                      icon: GardenIcons.psychologyOutlined,
                      title: strings.coachThresholdsTitle,
                    ),
                    SizedBox(height: tokens.spacingXs),
                    Text(
                      strings.coachThresholdsSubtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.mutedText,
                        height: 1.8,
                      ),
                    ),
                    SizedBox(height: tokens.spacingSm),
                    _StepperRow(
                      label: strings.coachBufferLabel,
                      valueText:
                          '${strings.smNum(settings.coachBufferPercent)} '
                          '${strings.percentUnit}',
                      onDecrease: () => notifier.setCoachBufferPercent(
                        settings.coachBufferPercent - 5,
                      ),
                      onIncrease: () => notifier.setCoachBufferPercent(
                        settings.coachBufferPercent + 5,
                      ),
                    ),
                    _StepperRow(
                      label: strings.coachMealsLabel,
                      valueText:
                          '${strings.smNum(settings.coachMealsMinutes)} '
                          '${strings.minutesUnit}',
                      onDecrease: () => notifier.setCoachMealsMinutes(
                        settings.coachMealsMinutes - 15,
                      ),
                      onIncrease: () => notifier.setCoachMealsMinutes(
                        settings.coachMealsMinutes + 15,
                      ),
                    ),
                    _StepperRow(
                      label: strings.coachCommuteLabel,
                      valueText:
                          '${strings.smNum(settings.coachCommuteMinutes)} '
                          '${strings.minutesUnit}',
                      onDecrease: () => notifier.setCoachCommuteMinutes(
                        settings.coachCommuteMinutes - 15,
                      ),
                      onIncrease: () => notifier.setCoachCommuteMinutes(
                        settings.coachCommuteMinutes + 15,
                      ),
                    ),
                    _StepperRow(
                      label: strings.coachOverdueDaysLabel,
                      valueText:
                          '${strings.smNum(settings.coachOverdueDays)} '
                          '${strings.daysUnit}',
                      onDecrease: () => notifier.setCoachOverdueDays(
                        settings.coachOverdueDays - 1,
                      ),
                      onIncrease: () => notifier.setCoachOverdueDays(
                        settings.coachOverdueDays + 1,
                      ),
                    ),
                    _StepperRow(
                      label: strings.coachHabitRiskDaysLabel,
                      valueText:
                          '${strings.smNum(settings.coachHabitRiskDays)} '
                          '${strings.daysUnit}',
                      onDecrease: () => notifier.setCoachHabitRiskDays(
                        settings.coachHabitRiskDays - 1,
                      ),
                      onIncrease: () => notifier.setCoachHabitRiskDays(
                        settings.coachHabitRiskDays + 1,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: tokens.cardGap),
              GardenGlassSection(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        tokens.spacingLg,
                        tokens.spacingLg,
                        tokens.spacingLg,
                        0,
                      ),
                      child: _sectionTitle(
                        context,
                        icon: GardenIcons.ecoOutlined,
                        title: strings.navQuit,
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      secondary: const GardenRowLeading(
                        icon: GardenIcons.visibilityOffOutlined,
                      ),
                      title: Text(strings.quitDiscreetTitle),
                      subtitle: Text(strings.quitDiscreetSubtitle),
                      value: quitState?.discreet ?? true,
                      onChanged: (value) async {
                        await ref
                            .read(quitControllerProvider.notifier)
                            .setDiscreet(value);
                      },
                    ),
                    ListTile(
                      minTileHeight: 56,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      leading: const GardenRowLeading(
                        icon: GardenIcons.lockOutlined,
                      ),
                      title: Text(strings.quitPinTitle),
                      subtitle: Text(
                        quitState?.hasPin == true
                            ? ref.watch(appStringsProvider).pinSet
                            : strings.quitPinSubtitle,
                      ),
                      trailing: GardenButton(
                        label: quitState?.hasPin == true
                            ? strings.quitPinRemove
                            : strings.quitPinSet,
                        kind: GardenButtonKind.ghost,
                        onPressed: () {
                          if (quitState?.hasPin == true) {
                            showRemovePinDialog(context, ref);
                          } else {
                            showSetPinDialog(context, ref);
                          }
                        },
                      ),
                    ),
                    if (quitState?.hasPin == true)
                      ListTile(
                        minTileHeight: 56,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: GardenSpace.s16,
                        ),
                        // Empty leading keeps the label on the same
                        // column as the rows above.
                        leading: const SizedBox(width: GardenSpace.s40),
                        title: Text(strings.quitPinChange),
                        trailing: const GardenDirectionalIcon(
                          icon: GardenIcons.chevronRight,
                        ),
                        onTap: () => showSetPinDialog(context, ref),
                      ),
                    ListTile(
                      minTileHeight: 56,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      leading: GardenRowLeading(
                        icon: GardenIcons.deleteOutline,
                        color: tokens.errorText,
                      ),
                      title: Text(strings.quitDeleteAllTitle),
                      subtitle: Text(strings.quitDeleteAllSubtitle),
                      onTap: () => _confirmDeleteAllQuitData(context, ref),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _groupLabel(context, ref.watch(appStringsProvider).dataPrivacy),
          GardenGlassSection(
            padding: EdgeInsets.zero,
            child: ListTile(
              minTileHeight: 56,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: GardenSpace.s16,
              ),
              leading: const GardenRowLeading(
                icon: GardenIcons.privacyTipOutlined,
              ),
              title: Text(ref.watch(appStringsProvider).privacy),
              subtitle: Text(ref.watch(appStringsProvider).privacyHint),
              trailing: const GardenDirectionalIcon(
                icon: GardenIcons.chevronRight,
              ),
              onTap: () => _showPrivacyDialog(context, ref),
            ),
          ),
          SizedBox(height: tokens.cardGap),
          // No backup section in settings (owner order
          // 2026-12-15): Google sync is silent; the encrypted
          // export survives only inside the delete-data dialog
          // as its safety step.
          GardenGlassSection(
            padding: EdgeInsets.zero,
            child: ListTile(
              minTileHeight: 56,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: GardenSpace.s16,
              ),
              leading: GardenRowLeading(
                icon: GardenIcons.deleteOutline,
                color: tokens.errorText,
              ),
              title: Text(strings.deleteLocalData),
              subtitle: Text(strings.deleteLocalDataSubtitle),
              onTap: () => _confirmDeleteLocalData(context, ref),
            ),
          ),
          SizedBox(height: tokens.cardGap),
          // «پیشرفته» fold (v10): everything rare in one quiet
          // place — motion/performance, language, crash
          // consent, version, internal gallery. Reachable,
          // never competing with everyday settings.
          _SettingsFold(
            icon: GardenIcons.scienceOutlined,
            title: ref.watch(appStringsProvider).advanced,
            children: [
              GardenGlassSection(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      secondary: const GardenRowLeading(
                        icon: GardenIcons.motionPhotosOffOutlined,
                      ),
                      title: Text(strings.reduceMotionTitle),
                      subtitle: Text(strings.reduceMotionSubtitle),
                      value: settings.reduceMotion,
                      onChanged: (value) => notifier.setReduceMotion(value),
                    ),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      secondary: const GardenRowLeading(
                        icon: GardenIcons.opacityOutlined,
                      ),
                      title: Text(strings.reduceTransparencyTitle),
                      subtitle: Text(strings.reduceTransparencySubtitle),
                      value: settings.reduceTransparency,
                      onChanged: (value) =>
                          notifier.setReduceTransparency(value),
                    ),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      secondary: const GardenRowLeading(
                        icon: GardenIcons.autoAwesomeOutlined,
                      ),
                      title: Text(
                        ref.watch(appStringsProvider).backgroundParticles,
                      ),
                      subtitle: Text(
                        ref.watch(appStringsProvider).backgroundParticlesHint,
                      ),
                      value: settings.particlesEnabled,
                      onChanged: (value) => notifier.setParticlesEnabled(value),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        tokens.spacingLg,
                        tokens.spacingSm,
                        tokens.spacingLg,
                        tokens.spacingLg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(
                            context,
                            icon: GardenIcons.speedOutlined,
                            title: ref
                                .watch(appStringsProvider)
                                .performanceMode,
                          ),
                          SizedBox(height: tokens.spacingSm),
                          SegmentedPillToggle<PerformanceMode>(
                            values: const [
                              PerformanceMode.auto,
                              PerformanceMode.on,
                              PerformanceMode.off,
                            ],
                            labels: [
                              ref.watch(appStringsProvider).auto,
                              ref.watch(appStringsProvider).on,
                              ref.watch(appStringsProvider).off,
                            ],
                            selected: settings.performanceMode,
                            onChanged: notifier.setPerformanceMode,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: tokens.cardGap),
              GardenGlassSection(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      minTileHeight: 56,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      leading: const GardenRowLeading(
                        icon: GardenIcons.languageOutlined,
                      ),
                      title: Text(strings.languageLabel),
                      trailing: Text(
                        strings.language.nativeName,
                        style: tokens.subtitleStyle(),
                      ),
                    ),
                    const CrashReportingConsentTile(),
                    ListTile(
                      minTileHeight: 56,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      leading: const GardenRowLeading(
                        icon: GardenIcons.infoOutlined,
                      ),
                      title: Text(strings.version),
                      subtitle: Text(strings.dataStateValue),
                      trailing: Text(
                        '${strings.language == AppLanguage.fa ? AppVersion.displayFa : AppVersion.versionName} — ${strings.versionTagline}',
                        style: tokens.subtitleStyle(),
                      ),
                    ),
                    // Commercial release: internal component
                    // gallery is debug-only, never shipped UI.
                    if (kDebugMode)
                    ListTile(
                      minTileHeight: 56,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: GardenSpace.s16,
                      ),
                      leading: const SizedBox(width: GardenSpace.s40),
                      title: Text(
                        ref.watch(appStringsProvider).componentGallery,
                      ),
                      subtitle: Text(ref.watch(appStringsProvider).devOnly),
                      trailing: const GardenDirectionalIcon(
                        icon: GardenIcons.chevronRight,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const ComponentGalleryPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One quiet fold for rare settings (v10 declutter): a single
/// row that expands in place — no extra page, no hairlines.
class _SettingsFold extends StatelessWidget {
  const _SettingsFold({
    required this.icon,
    required this.title,
    required this.children,
  });

  final GardenIconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: GardenSpace.s16),
          childrenPadding: EdgeInsets.fromLTRB(
            tokens.spacingSm,
            0,
            tokens.spacingSm,
            tokens.spacingMd,
          ),
          leading: GardenRowLeading(icon: icon),
          title: Text(title),
          children: children,
        ),
      ),
    );
  }
}

/// Crash-reporting consent switch (Phase 1.4).
///
/// Explicit opt-in, default OFF, and revocable here at any time —
/// turning it off closes the live reporter gate immediately, in
/// this session. Honest copy: no crash service is connected yet
/// (the sink in main() is a no-op), so even switched on, nothing
/// leaves the phone today; the switch records the user's choice
/// for when a service is wired in.
class CrashReportingConsentTile extends ConsumerWidget {
  const CrashReportingConsentTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(crashReportingConsentProvider);
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: GardenSpace.s16),
      secondary: const GardenRowLeading(icon: GardenIcons.bugReportOutlined),
      title: Text(ref.watch(appStringsProvider).crashTitle),
      subtitle: Text(ref.watch(appStringsProvider).crashHint),
      value: consent,
      onChanged: (granted) async {
        // Write first, then state + live gate (same pattern as the
        // settings controller): a failed save must not leave the
        // UI showing a choice that was never persisted.
        try {
          final prefs = await SharedPreferences.getInstance();
          await CrashReportingConsentStore(prefs).save(granted);
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ref.read(appStringsProvider).saveFailedRetry),
              margin: gardenSnackBarMargin(context),
            ),
          );
          return;
        }
        ref.read(crashReportingConsentProvider.notifier).state = granted;
        ref.read(crashReporterProvider).setConsentGranted(granted);
      },
    );
  }
}

/// A label + value with − / + buttons (touch targets ≥ 48px).
class _StepperRow extends ConsumerWidget {
  const _StepperRow({
    required this.label,
    required this.valueText,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final String valueText;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacingXs),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IconButton(
            icon: const GardenIcon(GardenIcons.remove),
            tooltip: ref.watch(appStringsProvider).less,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onDecrease,
          ),
          SizedBox(
            // Fixed value column: steppers align across rows and
            // the number never shifts the + button.
            width: GardenSpace.s40 + GardenSpace.s32,
            child: Semantics(
              label: '$label: $valueText',
              child: ExcludeSemantics(
                child: Text(
                  valueText,
                  textAlign: TextAlign.center,
                  style: tokens.subtitleStyle(),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const GardenIcon(GardenIcons.add),
            tooltip: ref.watch(appStringsProvider).more,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onIncrease,
          ),
        ],
      ),
    );
  }
}
