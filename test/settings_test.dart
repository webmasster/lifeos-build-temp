import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('settings load defaults on first run', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsRepository(prefs).load();
    expect(settings, const AppSettings());
    expect(settings.themeMode, AppThemeMode.system);
    expect(settings.notificationsEnabled, isTrue);
    expect(settings.language, 'fa');
  });

  test('settings persist and reload', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = SettingsRepository(prefs);
    await repo.save(
      const AppSettings(
        themeMode: AppThemeMode.dark,
        notificationsEnabled: false,
      ),
    );
    final reloaded = SettingsRepository(prefs).load();
    expect(reloaded.themeMode, AppThemeMode.dark);
    expect(reloaded.notificationsEnabled, isFalse);
    expect(reloaded.language, 'fa');
  });

  test('reduceTransparency defaults off and persists', () async {
    expect(const AppSettings().reduceTransparency, isFalse);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = SettingsRepository(prefs);
    await repo.save(const AppSettings(reduceTransparency: true));
    expect(SettingsRepository(prefs).load().reduceTransparency, isTrue);
    await repo.save(const AppSettings(reduceTransparency: false));
    expect(SettingsRepository(prefs).load().reduceTransparency, isFalse);
    // copyWith/== carry the flag like reduceMotion.
    expect(
      const AppSettings().copyWith(reduceTransparency: true),
      const AppSettings(reduceTransparency: true),
    );
  });

  test('unknown stored theme falls back to system', () async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.keyThemeMode: 'bogus',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(SettingsRepository(prefs).load().themeMode, AppThemeMode.system);
  });

  test('theme mode round-trips through storage values', () {
    for (final mode in AppThemeMode.values) {
      expect(AppThemeModeX.fromStorage(mode.storageValue), mode);
    }
  });

  test('clearAll resets to defaults', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = SettingsRepository(prefs);
    await repo.save(const AppSettings(themeMode: AppThemeMode.light));
    await repo.clearAll();
    expect(SettingsRepository(prefs).load(), const AppSettings());
  });
}
