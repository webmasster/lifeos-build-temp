import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Phase 1.6 — reminder/alarm reliability (exact alarms, full-screen
/// intent, battery optimisation, OEM autostart).
///
/// Why this file exists: on modern Android a reminder can silently
/// degrade in four independent ways, and the user deserves to see
/// each one plainly instead of discovering a missed alarm:
///
/// 1. Notifications off (Android 13+ runtime permission) — nothing
///    fires at all.
/// 2. Exact alarms off (Android 12+, `SCHEDULE_EXACT_ALARM` special
///    access) — scheduling falls back to inexact and may arrive
///    late. The fallback is deliberate and must be announced, never
///    silent (see [inexactFallbackNoticeFa]).
/// 3. Full-screen intent off (Android 14+, `USE_FULL_SCREEN_INTENT`
///    special access) — the focus alarm no longer opens the ringing
///    page over the lock screen; it demotes to a heads-up
///    notification. No exception is thrown by the platform.
/// 4. Battery optimisation / OEM autostart restrictions (Xiaomi,
///    Samsung, Huawei, Oppo, Vivo…) — the OEM may kill or defer the
///    app even when every Android permission is granted.
///
/// The native half lives in `ReliabilityChannel.kt` (channel
/// [ReminderReliabilityClient.channelName]), registered by
/// MainActivity. Everything here is safe on non-Android platforms
/// and when the channel is absent (web, Windows, the headless boot
/// engine): status is null and every "open settings" call returns
/// false instead of throwing.
///
/// Brand detection and guidance are pure functions so they are
/// unit-tested without a device (test/reminder_reliability_test.dart).

/// Transparent notice shown whenever exact alarms are off and
/// scheduling therefore uses the inexact fallback. Warm «تو» tone;
/// says what happens and how to fix it, without blaming the user.
const String inexactFallbackNoticeFa =
    'اجازهٔ «زنگ دقیق» خاموش است، پس یادآورهایت فعلاً با زمان‌بندی '
    'تقریبی ثبت می‌شوند و ممکن است چند دقیقه دیرتر برسند. برای '
    'سرِ وقت رسیدنشان، «زنگ دقیق» را از تنظیمات گوشی روشن کن.';

/// Notice for the Android 14+ full-screen-intent special access.
const String fullScreenIntentNoticeFa =
    'اجازهٔ نمایش تمام‌صفحه خاموش است؛ زنگ پایان تمرکز روی صفحهٔ '
    'قفل‌شده باز نمی‌شود و فقط به‌صورت اعلان بالای صفحه می‌آید. '
    'برای باز شدن صفحهٔ زنگ، این اجازه را از تنظیمات گوشی روشن کن.';

/// Device families with known aggressive background restrictions.
/// [other] still gets the generic Android guidance.
enum DeviceBrand { xiaomi, samsung, huawei, oppo, vivo, other }

/// One concrete thing standing between the user and a reliable
/// reminder. Computed purely from [ReminderReliabilityStatus].
enum ReminderIssue {
  notificationsOff,
  exactAlarmOff,
  fullScreenIntentOff,
  batteryOptimised,
}

/// Detects the OEM family from `Build.MANUFACTURER` / `Build.BRAND`
/// plus optional system-property hints read natively:
///
/// - `miuiVersion` (`ro.miui.ui.version.name`, also set on HyperOS)
/// - `emuiVersion` (`ro.build.version.emui`, Huawei/Honor)
/// - `oplusRomVersion` (`ro.build.version.oplusrom`, Oppo/Realme/
///   OnePlus ColorOS family)
///
/// Property hints win over the manufacturer string: a Xiaomi phone
/// reporting a generic manufacturer still gets MIUI guidance.
/// Pure — unit-tested.
DeviceBrand detectDeviceBrand({
  String? manufacturer,
  String? brand,
  Map<String, String?> properties = const {},
}) {
  bool hasProperty(String key) => (properties[key]?.trim().isNotEmpty ?? false);
  if (hasProperty('miuiVersion')) return DeviceBrand.xiaomi;
  if (hasProperty('emuiVersion')) return DeviceBrand.huawei;
  if (hasProperty('oplusRomVersion')) return DeviceBrand.oppo;

  final names = <String>{
    (manufacturer ?? '').trim().toLowerCase(),
    (brand ?? '').trim().toLowerCase(),
  }..remove('');
  bool anyOf(Set<String> candidates) => names.any(candidates.contains);

  if (anyOf({'xiaomi', 'redmi', 'poco', 'blackshark'})) {
    return DeviceBrand.xiaomi;
  }
  if (anyOf({'samsung'})) return DeviceBrand.samsung;
  if (anyOf({'huawei', 'honor'})) return DeviceBrand.huawei;
  if (anyOf({'oppo', 'realme', 'oneplus'})) return DeviceBrand.oppo;
  if (anyOf({'vivo', 'iqoo'})) return DeviceBrand.vivo;
  return DeviceBrand.other;
}

/// Persian step-by-step guidance for one brand family: how to stop
/// battery optimisation from deferring reminders, and how to allow
/// autostart / background running. Menu names differ between ROM
/// versions, so every list ends by pointing at the in-app button
/// that opens the closest settings screen directly.
class BrandGuidance {
  const BrandGuidance({
    required this.brand,
    required this.displayNameFa,
    required this.batteryStepsFa,
    required this.autostartStepsFa,
  });

  final DeviceBrand brand;

  /// Human name shown on the reliability page, e.g. «شیائومی».
  final String displayNameFa;

  final List<String> batteryStepsFa;
  final List<String> autostartStepsFa;
}

/// Guidance for [brand]. Pure — unit-tested for completeness.
BrandGuidance brandGuidance(DeviceBrand brand) {
  switch (brand) {
    case DeviceBrand.xiaomi:
      return const BrandGuidance(
        brand: DeviceBrand.xiaomi,
        displayNameFa: 'شیائومی (MIUI / HyperOS)',
        batteryStepsFa: [
          'تنظیمات گوشی ← برنامه‌ها ← مدیریت برنامه‌ها ← «سیستم زندگی شخصی» را باز کن.',
          '«صرفه‌جویی باتری» (Battery saver) را روی «بدون محدودیت» (No restrictions) بگذار.',
          'در همان صفحه، «اعلان‌ها» را روشن کن و اجازهٔ نمایش روی صفحهٔ قفل را بده.',
        ],
        autostartStepsFa: [
          'تنظیمات گوشی ← برنامه‌ها ← مجوزها ← «شروع خودکار» (Autostart) را باز کن.',
          'شروع خودکار «سیستم زندگی شخصی» را روشن کن تا بعد از ری‌استارت گوشی، یادآورها خودشان برگردند.',
          'اگر دکمهٔ «باز کردن تنظیمات شروع خودکار» در همین صفحه تو را مستقیم برد، همان‌جا روشنش کن.',
        ],
      );
    case DeviceBrand.samsung:
      return const BrandGuidance(
        brand: DeviceBrand.samsung,
        displayNameFa: 'سامسونگ (One UI)',
        batteryStepsFa: [
          'تنظیمات گوشی ← مراقبت از دستگاه (Device care) ← باتری ← محدودیت‌های استفاده در پس‌زمینه را باز کن.',
          'مطمئن شو «سیستم زندگی شخصی» در فهرست «برنامه‌های خوابیده/خواب عمیق» نیست؛ اگر هست، حذفش کن.',
          'تنظیمات ← برنامه‌ها ← «سیستم زندگی شخصی» ← باتری را روی «بدون محدودیت» (Unrestricted) بگذار.',
        ],
        autostartStepsFa: [
          'سامسونگ گزینهٔ جداگانهٔ «شروع خودکار» ندارد؛ همان «بدون محدودیت» بودن باتری مهم‌ترین قدم است.',
          'اگر یادآوری دیر رسید، در مراقبت از دستگاه گزینهٔ «بهینه‌سازی خودکار» را برای این برنامه خاموش کن.',
        ],
      );
    case DeviceBrand.huawei:
      return const BrandGuidance(
        brand: DeviceBrand.huawei,
        displayNameFa: 'هواوی / آنر (EMUI / MagicOS)',
        batteryStepsFa: [
          'تنظیمات گوشی ← باتری ← راه‌اندازی برنامه (App launch) را باز کن.',
          '«سیستم زندگی شخصی» را پیدا کن و مدیریت خودکارش را خاموش کن.',
          'در پنجره‌ای که باز می‌شود هر سه گزینهٔ «شروع خودکار»، «شروع ثانویه» و «اجرا در پس‌زمینه» را روشن کن.',
        ],
        autostartStepsFa: [
          'همان صفحهٔ «راه‌اندازی برنامه» جای شروع خودکار هواوی است؛ هر سه گزینه باید روشن باشند.',
          'اگر دکمهٔ «باز کردن تنظیمات شروع خودکار» در همین صفحه تو را مستقیم برد، همان‌جا انجامش بده.',
        ],
      );
    case DeviceBrand.oppo:
      return const BrandGuidance(
        brand: DeviceBrand.oppo,
        displayNameFa: 'اوپو / ریلمی / وان‌پلاس (ColorOS)',
        batteryStepsFa: [
          'تنظیمات گوشی ← باتری ← بهینه‌سازی مصرف باتری را باز کن و «سیستم زندگی شخصی» را روی «بهینه‌سازی نشود» بگذار.',
          'تنظیمات ← برنامه‌ها ← «سیستم زندگی شخصی» ← مصرف باتری را روی «اجازهٔ فعالیت در پس‌زمینه» بگذار.',
          'در همان صفحهٔ برنامه، «اعلان‌ها» و نمایش روی صفحهٔ قفل را روشن کن.',
        ],
        autostartStepsFa: [
          'تنظیمات گوشی ← برنامه‌ها ← مدیریت شروع خودکار (Auto-start) را باز کن.',
          'شروع خودکار «سیستم زندگی شخصی» را روشن کن تا بعد از ری‌استارت گوشی، یادآورها خودشان برگردند.',
        ],
      );
    case DeviceBrand.vivo:
      return const BrandGuidance(
        brand: DeviceBrand.vivo,
        displayNameFa: 'ویوو / آیکو (Funtouch / OriginOS)',
        batteryStepsFa: [
          'تنظیمات گوشی ← باتری ← مصرف بالای پس‌زمینه (High background power consumption) را باز کن.',
          '«سیستم زندگی شخصی» را در فهرست برنامه‌های مجاز بگذار تا در پس‌زمینه متوقف نشود.',
          'تنظیمات ← برنامه‌ها ← «سیستم زندگی شخصی» ← اعلان‌ها را روشن کن.',
        ],
        autostartStepsFa: [
          'تنظیمات گوشی ← برنامه‌ها و مجوزها ← مدیریت مجوزها ← «شروع خودکار» را باز کن.',
          'شروع خودکار «سیستم زندگی شخصی» را روشن کن تا بعد از ری‌استارت گوشی، یادآورها خودشان برگردند.',
        ],
      );
    case DeviceBrand.other:
      return const BrandGuidance(
        brand: DeviceBrand.other,
        displayNameFa: 'گوشی تو',
        batteryStepsFa: [
          'تنظیمات گوشی ← برنامه‌ها ← «سیستم زندگی شخصی» ← باتری را باز کن.',
          'بهینه‌سازی باتری را برای این برنامه روی «بدون محدودیت» یا «بهینه‌سازی نشود» بگذار.',
          'اگر گوشی‌ات بخش «شروع خودکار» دارد، آن را هم برای این برنامه روشن کن.',
        ],
        autostartStepsFa: [
          'بعضی گوشی‌ها شروع خودکار برنامه‌ها بعد از ری‌استارت را می‌بندند؛ اگر چنین گزینه‌ای در تنظیمات گوشی‌ات هست، برای این برنامه روشنش کن.',
          'دکمه‌های همین صفحه تو را به نزدیک‌ترین تنظیمات گوشی می‌برند.',
        ],
      );
  }
}

/// Snapshot of everything that decides whether a reminder fires on
/// time, as reported by the native channel. Nullable fields mean
/// "the platform could not tell us" — the UI must say «نامشخص»,
/// never guess.
class ReminderReliabilityStatus {
  const ReminderReliabilityStatus({
    required this.sdkInt,
    required this.manufacturer,
    required this.brandName,
    required this.model,
    required this.deviceBrand,
    required this.notificationsEnabled,
    required this.canScheduleExact,
    required this.canUseFullScreenIntent,
    required this.ignoringBatteryOptimizations,
  });

  /// Android API level (`Build.VERSION.SDK_INT`); 0 when unknown.
  final int sdkInt;
  final String manufacturer;
  final String brandName;
  final String model;
  final DeviceBrand deviceBrand;

  /// POST_NOTIFICATIONS / notifications enabled for the app.
  final bool? notificationsEnabled;

  /// `AlarmManager.canScheduleExactAlarms()` (Android 12+; true by
  /// definition below API 31, where no such restriction exists).
  final bool? canScheduleExact;

  /// `NotificationManager.canUseFullScreenIntent()` (Android 14+;
  /// true by definition below API 34).
  final bool? canUseFullScreenIntent;

  /// `PowerManager.isIgnoringBatteryOptimizations()` — true means
  /// the app is on the battery-optimisation allow-list.
  final bool? ignoringBatteryOptimizations;

  /// Parses the native channel map. Tolerates missing/wrong-typed
  /// values (older native side, partial OEM answers) by degrading
  /// to null/empty instead of throwing. Pure — unit-tested.
  factory ReminderReliabilityStatus.fromMap(Map<Object?, Object?> map) {
    String text(String key) => map[key]?.toString() ?? '';
    bool? flag(String key) => map[key] is bool ? map[key] as bool : null;
    final properties = <String, String?>{};
    final rawProperties = map['properties'];
    if (rawProperties is Map) {
      for (final entry in rawProperties.entries) {
        properties[entry.key.toString()] = entry.value?.toString();
      }
    }
    return ReminderReliabilityStatus(
      sdkInt: map['sdkInt'] is int ? map['sdkInt'] as int : 0,
      manufacturer: text('manufacturer'),
      brandName: text('brand'),
      model: text('model'),
      deviceBrand: detectDeviceBrand(
        manufacturer: text('manufacturer'),
        brand: text('brand'),
        properties: properties,
      ),
      notificationsEnabled: flag('notificationsEnabled'),
      canScheduleExact: flag('canScheduleExact'),
      canUseFullScreenIntent: flag('canUseFullScreenIntent'),
      ignoringBatteryOptimizations: flag('ignoringBatteryOptimizations'),
    );
  }

  /// Exact-alarm special access only exists on Android 12+ (API 31).
  bool get exactAlarmApplies => sdkInt >= 31;

  /// Full-screen-intent special access only exists on Android 14+
  /// (API 34).
  bool get fullScreenIntentApplies => sdkInt >= 34;

  bool get exactAlarmOff => exactAlarmApplies && canScheduleExact == false;

  bool get fullScreenIntentOff =>
      fullScreenIntentApplies && canUseFullScreenIntent == false;

  /// Everything currently standing in the way, worst first.
  /// Unknown (null) states are not listed as issues — they are
  /// shown as «نامشخص» on the page instead of a false alarm.
  List<ReminderIssue> get issues => [
    if (notificationsEnabled == false) ReminderIssue.notificationsOff,
    if (exactAlarmOff) ReminderIssue.exactAlarmOff,
    if (fullScreenIntentOff) ReminderIssue.fullScreenIntentOff,
    if (ignoringBatteryOptimizations == false) ReminderIssue.batteryOptimised,
  ];

  bool get allClear => issues.isEmpty;
}

/// Dart side of the native `ir.misan.lifeos/reliability` channel
/// (`ReliabilityChannel.kt`). Every call is best-effort: on
/// non-Android platforms or when the channel is not registered
/// (web/Windows/headless boot engine) it returns null/false.
class ReminderReliabilityClient {
  const ReminderReliabilityClient([
    this._channel = const MethodChannel(channelName),
  ]);

  static const String channelName = 'ir.misan.lifeos/reliability';

  final MethodChannel _channel;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Current reliability snapshot, or null when unavailable.
  Future<ReminderReliabilityStatus?> fetchStatus() async {
    if (!_isAndroid) return null;
    try {
      final map = await _channel.invokeMapMethod<Object?, Object?>('getStatus');
      if (map == null) return null;
      return ReminderReliabilityStatus.fromMap(map);
    } catch (_) {
      return null;
    }
  }

  Future<bool> _open(String method) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Android 12+: `Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM`
  /// for this package (the «زنگ دقیق» special-access screen).
  Future<bool> openExactAlarmSettings() => _open('openExactAlarmSettings');

  /// Android 14+: `Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT`
  /// for this package (the «نمایش تمام‌صفحه» special-access screen).
  Future<bool> openFullScreenIntentSettings() =>
      _open('openFullScreenIntentSettings');

  /// `Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS` — the
  /// system allow-list screen. Deliberately NOT the direct
  /// `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` prompt: that
  /// needs the sensitive `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`
  /// permission, which this app does not declare.
  Future<bool> openBatteryOptimizationSettings() =>
      _open('openBatteryOptimizationSettings');

  /// Best-known OEM autostart screen for the detected brand, with
  /// the app-details settings page as fallback. Returns false only
  /// when even the fallback could not be opened.
  Future<bool> openAutostartSettings() => _open('openAutostartSettings');

  /// `Settings.ACTION_APP_NOTIFICATION_SETTINGS` for this package.
  Future<bool> openNotificationSettings() => _open('openNotificationSettings');

  /// `Settings.ACTION_APPLICATION_DETAILS_SETTINGS` for this package.
  Future<bool> openAppSettings() => _open('openAppSettings');
}
