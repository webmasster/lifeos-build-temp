import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/navigation/nav_model.dart';

/// Superapp grouping invariants: overview is the first
/// destination, then the inner apps behind five tabs
/// (امروز، برنامه، رشد، سلامت، من) and the app switcher; every
/// destination reachable exactly once in mobile groups and
/// desktop sections.
void main() {
  group('mobile groups', () {
    test('cover all pages exactly once', () {
      final all = MobileNavGroup.values.expand((g) => g.pages).toList();
      expect(all.length, NavPage.values.length);
      expect(all.toSet().length, NavPage.values.length);
      expect(all.toSet(), NavPage.values.toSet());
    });

    test('sizes are 2+7+3+3+4 with hub first', () {
      // امروز group carries the superapp overview + Today;
      // برنامه carries the money/notes inner apps too.
      expect(MobileNavGroup.today.pages, const [
        NavPage.home,
        NavPage.overview,
      ]);
      expect(MobileNavGroup.work.pages.length, 7);
      expect(MobileNavGroup.work.pages, contains(NavPage.money));
      expect(MobileNavGroup.work.pages, contains(NavPage.notes));
      expect(MobileNavGroup.growth.pages.length, 3);
      expect(MobileNavGroup.health.pages.length, 3);
      expect(MobileNavGroup.settings.pages.length, 4);
      for (final group in MobileNavGroup.values) {
        expect(group.pages.first, group.hubPage);
      }
    });

    test('labels are the five superapp tabs', () {
      expect(MobileNavGroup.values.map((g) => g.label), [
        'امروز',
        'برنامه',
        'رشد',
        'سلامت',
        'من',
      ]);
      for (final group in MobileNavGroup.values) {
        expect(group.icon, isNot(group.selectedIcon));
      }
    });
  });

  group('desktop sections', () {
    test('sections + settings cover all pages exactly once', () {
      final all = [
        ...desktopNavSections.expand((s) => s.pages),
        NavPage.settings,
      ];
      expect(all.length, NavPage.values.length);
      expect(all.toSet().length, NavPage.values.length);
      expect(all.toSet(), NavPage.values.toSet());
    });

    test('overview first, then plan/growth/health/me sections', () {
      expect(desktopNavSections.first.title, isNull);
      // Overview is the first destination in the sidebar.
      expect(desktopNavSections.first.pages, const [
        NavPage.overview,
        NavPage.home,
      ]);
      expect(desktopNavSections.map((s) => s.title), [
        null,
        'برنامه',
        'رشد',
        'سلامت',
        'من',
      ]);
      expect(desktopNavSections[1].pages, const [
        NavPage.planHub,
        NavPage.tasks,
        NavPage.calendar,
        NavPage.goals,
        NavPage.focus,
        NavPage.money,
        NavPage.notes,
      ]);
      expect(desktopNavSections[2].pages, const [
        NavPage.gardenHub,
        NavPage.habits,
        NavPage.quit,
      ]);
      expect(desktopNavSections[3].pages, const [
        NavPage.healthHub,
        NavPage.fitness,
        NavPage.nutrition,
      ]);
      expect(desktopNavSections[4].pages, const [
        NavPage.meHub,
        NavPage.learning,
        NavPage.coach,
      ]);
    });
  });

  test('groupOfPage matches the Living Garden mapping', () {
    expect(groupOfPage(NavPage.home), MobileNavGroup.today);
    expect(groupOfPage(NavPage.overview), MobileNavGroup.today);
    expect(groupOfPage(NavPage.money), MobileNavGroup.work);
    expect(groupOfPage(NavPage.notes), MobileNavGroup.work);
    expect(groupOfPage(NavPage.planHub), MobileNavGroup.work);
    expect(groupOfPage(NavPage.tasks), MobileNavGroup.work);
    expect(groupOfPage(NavPage.calendar), MobileNavGroup.work);
    expect(groupOfPage(NavPage.goals), MobileNavGroup.work);
    expect(groupOfPage(NavPage.focus), MobileNavGroup.work);
    expect(groupOfPage(NavPage.gardenHub), MobileNavGroup.growth);
    expect(groupOfPage(NavPage.habits), MobileNavGroup.growth);
    expect(groupOfPage(NavPage.quit), MobileNavGroup.growth);
    expect(groupOfPage(NavPage.healthHub), MobileNavGroup.health);
    expect(groupOfPage(NavPage.fitness), MobileNavGroup.health);
    expect(groupOfPage(NavPage.nutrition), MobileNavGroup.health);
    expect(groupOfPage(NavPage.meHub), MobileNavGroup.settings);
    expect(groupOfPage(NavPage.learning), MobileNavGroup.settings);
    expect(groupOfPage(NavPage.coach), MobileNavGroup.settings);
    expect(groupOfPage(NavPage.settings), MobileNavGroup.settings);
  });

  test('every page has a label and distinct icons', () {
    for (final page in NavPage.values) {
      expect(page.label, isNotEmpty);
      expect(page.icon, isNot(page.selectedIcon));
    }
  });

  test('IndexedStack order matches NavPage order', () {
    for (var i = 0; i < NavPage.values.length; i++) {
      expect(NavPage.values[i].index, i);
    }
  });

  group('superapp internal apps', () {
    test('six internal apps cover every destination once', () {
      final covered = [for (final app in SuperApp.values) ...app.pages];
      expect(covered.toSet().length, covered.length);
      final shellOnly = {
        NavPage.home,
        NavPage.overview,
        NavPage.meHub,
        NavPage.settings,
      };
      expect(covered.toSet(), NavPage.values.toSet().difference(shellOnly));
    });

    test('switching lands on each app home and ownership is exact', () {
      expect(SuperApp.plan.homePage, NavPage.planHub);
      expect(SuperApp.growth.homePage, NavPage.gardenHub);
      expect(SuperApp.money.homePage, NavPage.money);
      expect(SuperApp.body.homePage, NavPage.healthHub);
      expect(SuperApp.learning.homePage, NavPage.learning);
      expect(SuperApp.pomodoro.homePage, NavPage.focus);
      expect(SuperApp.values.length, 6);
      expect(superAppOfPage(NavPage.tasks), SuperApp.plan);
      expect(superAppOfPage(NavPage.habits), SuperApp.growth);
      expect(superAppOfPage(NavPage.money), SuperApp.money);
      expect(superAppOfPage(NavPage.nutrition), SuperApp.body);
      // Pomodoro is standalone now — no longer owned by learning.
      expect(superAppOfPage(NavPage.focus), SuperApp.pomodoro);
      expect(SuperApp.learning.pages, isNot(contains(NavPage.focus)));
      expect(NavPage.focus.label, 'پومودورو');
      expect(SuperApp.pomodoro.label, 'پومودورو');
      expect(SuperApp.pomodoro.shortLabel, 'پومودورو');
      expect(superAppOfPage(NavPage.home), isNull);
      expect(superAppOfPage(NavPage.settings), isNull);
    });
  });
}
