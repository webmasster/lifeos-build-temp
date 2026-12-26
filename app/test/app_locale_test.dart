import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/l10n/app_locale.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every shipped language has every core string', () {
    for (final language in AppLanguage.values) {
      for (final key in AppStrings.keys) {
        expect(
          AppStrings.hasTranslation(key, language),
          isTrue,
          reason: '$key missing in ${language.code}',
        );
      }
    }
  });

  test('direction follows language', () {
    expect(AppLanguage.fa.direction, TextDirection.rtl);
    expect(AppLanguage.ar.direction, TextDirection.rtl);
    expect(AppLanguage.en.direction, TextDirection.ltr);
    expect(AppLanguage.es.direction, TextDirection.ltr);
    expect(AppLanguage.de.direction, TextDirection.ltr);
    expect(AppLanguage.fr.direction, TextDirection.ltr);
  });

  test('number, money and date formatting are locale-correct', () {
    const fa = AppStrings(AppLanguage.fa);
    const en = AppStrings(AppLanguage.en);
    expect(fa.number(60000), '۶۰٬۰۰۰');
    expect(en.number(60000), '60,000');
    expect(fa.money(60000), '۶۰٬۰۰۰ تومان');
    expect(en.money(60000), '60,000 Toman');
    // 2026-12-24 is 1405-10-03 Jalali.
    expect(fa.date(DateTime(2026, 12, 24)), '۱۴۰۵/۱۰/۳');
    expect(en.date(DateTime(2026, 12, 24)), '2026-12-24');
  });

  test('language switch persists without restart', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = AppLanguageController();
    await controller.setLanguage(AppLanguage.en);
    expect(controller.state, AppLanguage.en);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(appLanguagePrefsKey), 'en');
    await controller.setLanguage(AppLanguage.fa);
    expect(controller.state, AppLanguage.fa);
    expect(prefs.getString(appLanguagePrefsKey), 'fa');
  });
}
