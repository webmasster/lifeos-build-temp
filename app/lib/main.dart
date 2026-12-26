import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_shell.dart';
import 'core/l10n/app_locale.dart';
import 'core/billing/entitlement.dart';
import 'core/billing/entitlement_controller.dart';
import 'core/billing/license_cache.dart';
import 'core/errors/crash_reporter.dart';
import 'core/errors/friendly_error_page.dart';
import 'core/errors/global_error_handlers.dart';
import 'core/home_widget/home_widget_bridge.dart';
import 'core/lock/app_lock.dart';
import 'core/lock/biometric_auth.dart';
import 'core/notifications/boot_reschedule.dart';
import 'core/notifications/notification_scheduler.dart';
import 'core/notifications/notification_service.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/garden_effects.dart';
import 'data/database/app_database.dart';
import 'data/database/backup_service.dart';
import 'features/focus/alarm_ringing_page.dart';
import 'features/lock/lock_gate.dart';
import 'features/onboarding/onboarding_gate.dart';
import 'features/premium/trial_reminder.dart';
import 'features/settings/settings_page.dart';
import 'features/tasks/tasks_controller.dart';

/// Navigator key for opening the ringing page from outside the
/// widget tree (a tapped alarm notification / its fullScreenIntent).
final appNavigatorKey = GlobalKey<NavigatorState>();

/// Entry point: local-only bootstrap inside a guarded zone
/// (Phase 1.4). No network calls are made. The local notification
/// service is initialised best-effort (it is a no-op on web);
/// failure to initialise must never stop the app.
void main() {
  // Crash reporting is consent-gated and OFF by default; the sink
  // is a no-op until the owner picks a service and wires it here
  // (see core/errors/crash_reporter.dart). The persisted consent is
  // applied to this exact instance once prefs are loaded, and the
  // Settings switch controls the same gate via
  // crashReporterProvider.
  final crashReporter = ConsentGatedCrashReporter(
    sink: const NoOpCrashReporter(),
  );
  var appStarted = false;

  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      // FlutterError.onError + PlatformDispatcher.onError +
      // friendly Persian ErrorWidget page. Installed before any
      // other bootstrap so even a startup failure is caught; the
      // reporter drops everything until consent is loaded below.
      installGlobalErrorHandlers(
        reporter: crashReporter,
        onRetry: () =>
            appNavigatorKey.currentState?.popUntil((route) => route.isFirst),
      );
      await _bootstrap(crashReporter, () => appStarted = true);
    },
    zoneErrorHandler(
      reporter: crashReporter,
      onUncaught: (error, stackTrace) {
        // Startup itself failed before the app ever ran: show the
        // friendly error page instead of a dead/blank screen. An
        // uncaught error after startup is only reported — the app
        // keeps running.
        if (appStarted) return;
        appStarted = true;
        runApp(const _StartupErrorApp());
      },
    ),
  );
}

/// Full-screen fallback when bootstrap fails before [LifeOsApp]
/// could start. Restart guidance only — there is no home page to
/// return to yet.
class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const FriendlyErrorPage(),
    );
  }
}

Future<void> _bootstrap(
  ConsentGatedCrashReporter crashReporter,
  void Function() markAppStarted,
) async {
  final prefs = await SharedPreferences.getInstance();
  // Apply the user's persisted crash-reporting consent (default
  // off). Until this line the gate is closed, so nothing from
  // early startup can be reported without consent.
  final crashConsent = CrashReportingConsentStore(prefs).load();
  crashReporter.setConsentGranted(crashConsent);
  final settingsRepository = SettingsRepository(prefs);
  // Track A2: pre-read the app-lock record before the first
  // frame so a locked garden never flashes its content on cold
  // start. Bounded + fail-closed inside loadInitialState; the
  // default (no record) is the unlocked state everyone has.
  final appLockStore = SecureAppLockStore();
  final appLockInitial = await AppLockController.loadInitialState(appLockStore);
  final database = AppDatabase();
  // Force the database open (runs migrations) before the first frame.
  await database.ensureReady();
  // Phase 2 monetization: the one-time grandfathering epoch check
  // MUST run here — before the first frame, before onboarding can
  // complete, and before this build writes any prefs of its own
  // (boot callback handle below). That timing is what tells a
  // 1.0.0 upgrader (onboarding seen / legacy prefs / user data
  // already present) from a fresh install of this build (none of
  // those yet). See entitlement_controller.dart for the mechanism
  // and its honest limits. Failure must never block startup: an
  // unreadable license store falls back to a fresh record and the
  // check re-runs next launch.
  final licenseStore = SecureLicenseStore();
  var licenseRecord = const LicenseRecord();
  try {
    licenseRecord = await runMonetizationEpochCheck(
      store: licenseStore,
      gatherEvidence: () =>
          gatherPreMonetizationEvidence(prefs: prefs, database: database),
    );
  } catch (error, stackTrace) {
    crashReporter.report(
      CrashReport(
        error: error,
        stackTrace: stackTrace,
        source: CrashReportSource.handled,
      ),
    );
  }

  final notificationService = LocalNotificationService();
  // Timezone init happens FIRST inside init() (B-01: tz.local is set
  // from the device zone, fallback Asia/Tehran) — before any
  // scheduling anywhere in the app.
  // Phase 2 (F-00): a tapped focus alarm (or its fullScreenIntent
  // launch) opens the ringing page via the navigator key. The
  // in-app ticker opens the same page directly (focus_page.dart).
  await notificationService.init(
    onFocusAlarmTap: (phaseKey) {
      if (AlarmRingingPage.isOpen) return;
      appNavigatorKey.currentState?.push(
        MaterialPageRoute<void>(
          builder: (_) => AlarmRingingPage(phaseKey: phaseKey),
        ),
      );
    },
  );

  // Phase 2: register the background entrypoint the native
  // BOOT_COMPLETED receiver runs (AlarmBootReceiver). The handle is
  // read natively from FlutterSharedPreferences; absent until the
  // app has launched once with this build (then the startup re-sync
  // below remains the fallback).
  // PluginUtilities.getCallbackHandle throws UnimplementedError on
  // web (there is no native boot receiver there), so only register
  // the handle on native platforms. Without this guard the web
  // preview died in bootstrap before the first frame.
  if (!kIsWeb) {
    final bootHandle = PluginUtilities.getCallbackHandle(bootRescheduleAlarms);
    if (bootHandle != null) {
      await prefs.setInt(
        bootRescheduleCallbackHandleKey,
        bootHandle.toRawHandle(),
      );
    }
  }

  // Startup re-sync (T-01c): after a reboot the platform drops all
  // scheduled notifications and this plugin ships no boot receiver,
  // so the first launch after a reboot restores every reminder the
  // local database still marks 'scheduled'. Best-effort: a failure
  // here must never stop the app from starting.
  try {
    final scheduler = NotificationScheduler(
      notificationService,
      NotificationStore(database),
    );
    await scheduler.reschedulePendingReminders();
  } catch (error, stackTrace) {
    // Best-effort only; reminders are re-synced again on the next
    // task change via the tasks controller. Reported (through the
    // consent gate) so a silently broken re-sync is at least
    // visible if the user opted in to crash reports.
    crashReporter.report(
      CrashReport(
        error: error,
        stackTrace: stackTrace,
        source: CrashReportSource.handled,
      ),
    );
  }

  markAppStarted();
  runApp(
    ProviderScope(
      overrides: [
        // Phase 1.4: the Settings consent switch must control the
        // exact reporter instance the global handlers use.
        crashReporterProvider.overrideWithValue(crashReporter),
        crashReportingConsentProvider.overrideWith((ref) => crashConsent),
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        // Phase 2: seed entitlement with the epoch-checked record
        // so the first frame already knows grandfathering/trial.
        licenseStoreProvider.overrideWithValue(licenseStore),
        initialLicenseRecordProvider.overrideWithValue(licenseRecord),
        appDatabaseProvider.overrideWithValue(database),
        notificationServiceProvider.overrideWithValue(notificationService),
        appLockStoreProvider.overrideWithValue(appLockStore),
        appLockControllerProvider.overrideWith(
          (ref) => AppLockController(
            store: appLockStore,
            biometric: LocalAuthBiometricAuth(),
            initialState: appLockInitial,
          ),
        ),
        // P0-8: text size — stored value (default normal 1.0).
        textScaleProvider.overrideWith(
          (ref) => prefs.getDouble(textScalePrefsKey) ?? textScaleNormal,
        ),
      ],
      child: const LifeOsApp(),
    ),
  );
  // Daily encrypted auto-backup (keeps the last 7), silently in
  // the background. Owner order 2026-12-15: NO manual-backup
  // reminder banner/snackbar anywhere — backup is invisible,
  // like professional apps. Runs after the first frame so it
  // never delays startup; runStartupCheck never throws.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_runAutoBackupCheck(database, licenseRecord));
  });
}

/// Creates today's auto-backup when due. Best-effort and fully
/// silent: any failure is swallowed here.
Future<void> _runAutoBackupCheck(
  AppDatabase database,
  LicenseRecord licenseRecord,
) async {
  // Daily auto-backup creation is premium
  // (PremiumFeature.autoBackup). Manual encrypted backup is
  // always free, and existing auto-backups stay restorable —
  // only creating new automatic ones is gated.
  final entitlement = resolveEntitlement(
    now: DateTime.now(),
    grandfathered: licenseRecord.grandfathered,
    purchase: licenseRecord.purchase,
    trialEndsAt: trialEndsAt(licenseRecord.trialStartedAt),
    storeReachable: false,
  );
  if (!entitlement.hasFeature(PremiumFeature.autoBackup, now: DateTime.now())) {
    return;
  }
  await BackupService(database).autoBackupManager.runStartupCheck();
}

class LifeOsApp extends ConsumerWidget {
  const LifeOsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final textScale = ref.watch(textScaleProvider);
    final language = ref.watch(appLanguageProvider);
    return MaterialApp(
      title: 'سیستم زندگی شخصی',
      debugShowCheckedModeBanner: false,
      navigatorKey: appNavigatorKey,
      locale: language.locale,
      supportedLocales: [
        for (final supported in AppLanguage.values) supported.locale,
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode.toFlutter(),
      // P0-8: apply the user's text-size choice app-wide. The
      // stored factor multiplies the platform factor (so the OS
      // accessibility size still applies) instead of replacing it.
      // Living Garden: explicit RTL directionality (locale is fa)
      // and the effects scope fed from the persisted settings, so
      // every component resolves motion/blur/particles the same way.
      builder: (context, child) {
        final base = MediaQuery.of(context).textScaler;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(base.scale(1.0) * textScale),
          ),
          child: Directionality(
            textDirection: language.direction,
            child: GardenEffectsScope(
              reduceMotion: settings.reduceMotion,
              reduceTransparency: settings.reduceTransparency,
              performanceMode: settings.performanceMode,
              particlesEnabled: settings.particlesEnabled,
              // Track A2: whole-app lock overlay above the
              // Navigator (covers pushed routes too; the alarm
              // ringing page exempts itself, widget/notification
              // taps land on the lock first — see lock_gate.dart).
              // Default off: no record in secure storage, no gate.
              child: AppLockGate(child: child ?? const SizedBox.shrink()),
            ),
          ),
        );
      },
      // P0-5: first-run onboarding gate (shows once, then AppShell).
      // Track A3: HomeWidgetSync keeps the Android home-screen
      // widget's last-known counts fresh and routes widget taps
      // into the shell; it renders its child unchanged.
      // Trial-ending sheet lives inside the gate: first run
      // never sees it, later launches get at most one quiet
      // reminder per threshold (see trial_reminder.dart).
      home: const OnboardingGate(
        child: TrialReminderHost(child: HomeWidgetSync(child: AppShell())),
      ),
    );
  }
}
