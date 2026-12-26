import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../notifications/alarm_sound.dart';
import '../theme/garden_effects.dart';

export '../theme/garden_effects.dart' show PerformanceMode;

/// Theme choice. Stored as its [name] in SharedPreferences.
enum AppThemeMode { system, light, dark }

extension AppThemeModeX on AppThemeMode {
  ThemeMode toFlutter() {
    switch (this) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  String get storageValue => name;

  static AppThemeMode fromStorage(String? value) {
    return AppThemeMode.values.firstWhere(
      (m) => m.name == value,
      orElse: () => AppThemeMode.system,
    );
  }
}

/// All Phase 1 settings + Phase 3 coach thresholds.
/// Language is fixed to 'fa' in Phase 1.
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.notificationsEnabled = true,
    this.language = 'fa',
    this.reduceMotion = false,
    this.reduceTransparency = false,
    this.performanceMode = PerformanceMode.auto,
    this.particlesEnabled = true,
    this.alarmSound = AlarmSound.chime,
    this.coachBufferPercent = 20,
    this.coachMealsMinutes = 90,
    this.coachCommuteMinutes = 0,
    this.coachOverdueDays = 3,
    this.coachHabitRiskDays = 3,
  });

  final AppThemeMode themeMode;
  final bool notificationsEnabled;
  final String language;

  /// Phase 2 (signed decision #4): focus-alarm sound — calm chime
  /// by default, ringing alarm as the option. Tone only: both go
  /// through the alarm channel + fullScreenIntent + ringing page.
  final AlarmSound alarmSound;

  /// v6 (P2) — a REAL reduce-motion setting, persisted like the
  /// other settings. Default false: the OS accessibility flags
  /// still apply on top (GardenEffectsScope resolves effective
  /// motion as this setting OR `disableAnimations` /
  /// `accessibleNavigation`), but the system flag is not the ONLY
  /// signal: a user who wants still motion without turning on the
  /// OS switch can set it here. UI row lives in settings_page.
  final bool reduceMotion;

  /// v3 Liquid Glass — reduce-transparency setting, persisted
  /// like [reduceMotion]. Default false: glass stays translucent;
  /// the platform high-contrast flag still applies on top
  /// (GardenEffectsScope ORs the two). When on, glass surfaces
  /// render their opaque equivalents and live blur turns off.
  /// UI row lives in settings_page.
  final bool reduceTransparency;

  /// Living Garden performance preference (presentation only).
  /// Default [PerformanceMode.auto]: GardenEffectsScope applies a
  /// conservative display heuristic; `on` always disables live
  /// blur + particles, `off` always allows them.
  final PerformanceMode performanceMode;

  /// Decorative garden particles (pollen / fireflies). Default
  /// true; still suppressed by reduce-motion and by an active
  /// performance mode at resolution time.
  final bool particlesEnabled;

  /// Coach thresholds (Phase 3, adjustable in Settings; see
  /// CoachThresholds for what each number means).
  final int coachBufferPercent;
  final int coachMealsMinutes;
  final int coachCommuteMinutes;
  final int coachOverdueDays;
  final int coachHabitRiskDays;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    bool? notificationsEnabled,
    String? language,
    bool? reduceMotion,
    bool? reduceTransparency,
    PerformanceMode? performanceMode,
    bool? particlesEnabled,
    AlarmSound? alarmSound,
    int? coachBufferPercent,
    int? coachMealsMinutes,
    int? coachCommuteMinutes,
    int? coachOverdueDays,
    int? coachHabitRiskDays,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      language: language ?? this.language,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      reduceTransparency: reduceTransparency ?? this.reduceTransparency,
      performanceMode: performanceMode ?? this.performanceMode,
      particlesEnabled: particlesEnabled ?? this.particlesEnabled,
      alarmSound: alarmSound ?? this.alarmSound,
      coachBufferPercent: coachBufferPercent ?? this.coachBufferPercent,
      coachMealsMinutes: coachMealsMinutes ?? this.coachMealsMinutes,
      coachCommuteMinutes: coachCommuteMinutes ?? this.coachCommuteMinutes,
      coachOverdueDays: coachOverdueDays ?? this.coachOverdueDays,
      coachHabitRiskDays: coachHabitRiskDays ?? this.coachHabitRiskDays,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.notificationsEnabled == notificationsEnabled &&
      other.language == language &&
      other.reduceMotion == reduceMotion &&
      other.reduceTransparency == reduceTransparency &&
      other.performanceMode == performanceMode &&
      other.particlesEnabled == particlesEnabled &&
      other.alarmSound == alarmSound &&
      other.coachBufferPercent == coachBufferPercent &&
      other.coachMealsMinutes == coachMealsMinutes &&
      other.coachCommuteMinutes == coachCommuteMinutes &&
      other.coachOverdueDays == coachOverdueDays &&
      other.coachHabitRiskDays == coachHabitRiskDays;

  @override
  int get hashCode => Object.hash(
    themeMode,
    notificationsEnabled,
    language,
    reduceMotion,
    reduceTransparency,
    performanceMode,
    particlesEnabled,
    alarmSound,
    coachBufferPercent,
    coachMealsMinutes,
    coachCommuteMinutes,
    coachOverdueDays,
    coachHabitRiskDays,
  );
}

/// Persists [AppSettings] in SharedPreferences (local only, no network).
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String keyThemeMode = 'theme_mode';
  static const String keyNotifications = 'notifications_enabled';
  static const String keyLanguage = 'language';
  static const String keyReduceMotion = 'reduce_motion';
  static const String keyReduceTransparency = 'reduce_transparency';
  static const String keyPerformanceMode = 'performance_mode';
  static const String keyParticlesEnabled = 'particles_enabled';
  static const String keyAlarmSound = 'alarm_sound';
  static const String keyCoachBuffer = 'coach_buffer_percent';
  static const String keyCoachMeals = 'coach_meals_minutes';
  static const String keyCoachCommute = 'coach_commute_minutes';
  static const String keyCoachOverdueDays = 'coach_overdue_days';
  static const String keyCoachHabitRiskDays = 'coach_habit_risk_days';

  AppSettings load() {
    return AppSettings(
      themeMode: AppThemeModeX.fromStorage(_prefs.getString(keyThemeMode)),
      notificationsEnabled: _prefs.getBool(keyNotifications) ?? true,
      language: _prefs.getString(keyLanguage) ?? 'fa',
      reduceMotion: _prefs.getBool(keyReduceMotion) ?? false,
      reduceTransparency: _prefs.getBool(keyReduceTransparency) ?? false,
      performanceMode: PerformanceModeX.fromStorage(
        _prefs.getString(keyPerformanceMode),
      ),
      particlesEnabled: _prefs.getBool(keyParticlesEnabled) ?? true,
      alarmSound: AlarmSound.fromStorage(_prefs.getString(keyAlarmSound)),
      coachBufferPercent: _prefs.getInt(keyCoachBuffer) ?? 20,
      coachMealsMinutes: _prefs.getInt(keyCoachMeals) ?? 90,
      coachCommuteMinutes: _prefs.getInt(keyCoachCommute) ?? 0,
      coachOverdueDays: _prefs.getInt(keyCoachOverdueDays) ?? 3,
      coachHabitRiskDays: _prefs.getInt(keyCoachHabitRiskDays) ?? 3,
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(keyThemeMode, settings.themeMode.storageValue);
    await _prefs.setBool(keyNotifications, settings.notificationsEnabled);
    await _prefs.setString(keyLanguage, settings.language);
    await _prefs.setBool(keyReduceMotion, settings.reduceMotion);
    await _prefs.setBool(keyReduceTransparency, settings.reduceTransparency);
    await _prefs.setString(
      keyPerformanceMode,
      settings.performanceMode.storageValue,
    );
    await _prefs.setBool(keyParticlesEnabled, settings.particlesEnabled);
    await _prefs.setString(keyAlarmSound, settings.alarmSound.storageValue);
    await _prefs.setInt(keyCoachBuffer, settings.coachBufferPercent);
    await _prefs.setInt(keyCoachMeals, settings.coachMealsMinutes);
    await _prefs.setInt(keyCoachCommute, settings.coachCommuteMinutes);
    await _prefs.setInt(keyCoachOverdueDays, settings.coachOverdueDays);
    await _prefs.setInt(keyCoachHabitRiskDays, settings.coachHabitRiskDays);
  }

  Future<void> clearAll() async => _prefs.clear();
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  throw UnimplementedError('SettingsRepository must be overridden in main()');
});

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController(this._repository) : super(_repository.load());

  final SettingsRepository _repository;

  /// Every setter below writes FIRST and only updates in-memory
  /// state after the write succeeds (P2 atomic settings writes):
  /// the old code set `state` first, so a failed save left the UI
  /// showing a value that was never persisted.
  Future<void> setThemeMode(AppThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    await _repository.save(next);
    state = next;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final next = state.copyWith(notificationsEnabled: enabled);
    await _repository.save(next);
    state = next;
  }

  Future<void> setReduceMotion(bool value) async {
    final next = state.copyWith(reduceMotion: value);
    await _repository.save(next);
    state = next;
  }

  Future<void> setReduceTransparency(bool value) async {
    final next = state.copyWith(reduceTransparency: value);
    await _repository.save(next);
    state = next;
  }

  Future<void> setPerformanceMode(PerformanceMode mode) async {
    final next = state.copyWith(performanceMode: mode);
    await _repository.save(next);
    state = next;
  }

  Future<void> setParticlesEnabled(bool value) async {
    final next = state.copyWith(particlesEnabled: value);
    await _repository.save(next);
    state = next;
  }

  Future<void> setAlarmSound(AlarmSound sound) async {
    final next = state.copyWith(alarmSound: sound);
    await _repository.save(next);
    state = next;
  }

  /// Coach thresholds (Phase 3). Values are clamped to their valid
  /// ranges before saving, matching CoachThresholds.clamped().
  Future<void> setCoachBufferPercent(int value) async {
    final next = state.copyWith(coachBufferPercent: value.clamp(0, 50));
    await _repository.save(next);
    state = next;
  }

  Future<void> setCoachMealsMinutes(int value) async {
    final next = state.copyWith(coachMealsMinutes: value.clamp(0, 300));
    await _repository.save(next);
    state = next;
  }

  Future<void> setCoachCommuteMinutes(int value) async {
    final next = state.copyWith(coachCommuteMinutes: value.clamp(0, 300));
    await _repository.save(next);
    state = next;
  }

  Future<void> setCoachOverdueDays(int value) async {
    final next = state.copyWith(coachOverdueDays: value.clamp(1, 14));
    await _repository.save(next);
    state = next;
  }

  Future<void> setCoachHabitRiskDays(int value) async {
    final next = state.copyWith(coachHabitRiskDays: value.clamp(1, 14));
    await _repository.save(next);
    state = next;
  }

  /// Clears persisted settings and resets to defaults.
  Future<void> resetAll() async {
    await _repository.clearAll();
    state = const AppSettings();
  }
}

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) {
      return SettingsController(ref.watch(settingsRepositoryProvider));
    });
