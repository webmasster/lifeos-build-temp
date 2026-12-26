import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/navigation/nav_model.dart';

/// Living Garden grouping invariants: five tabs
/// (امروز، برنامه، باغ، سلامت، من), hub first, every destination
/// reachable exactly once in mobile groups and desktop sections.
void main() {
  group('mobile groups', () {
    test('cover all pages exactly once', () {
      final all = MobileNavGroup.values.expand((g) => g.pages).toList();
      expect(all.length, NavPage.values.length);
      expect(all.toSet().length, NavPage.values.length);
      expect(all.toSet(), NavPage.values.toSet());
    });

    test('sizes are 1+5+3+3+4 with hub first', () {
      expect(MobileNavGroup.today.pages, const [NavPage.home]);
      expect(MobileNavGroup.work.pages.length, 5);
      expect(MobileNavGroup.growth.pages.length, 3);
      expect(MobileNavGroup.health.pages.length, 3);
      expect(MobileNavGroup.settings.pages.length, 4);
      for (final group in MobileNavGroup.values) {
        expect(group.pages.first, group.hubPage);
      }
    });

    test('labels are the five Living Garden tabs', () {
      expect(MobileNavGroup.values.map((g) => g.label), [
        'امروز',
        'برنامه',
        'باغ',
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

    test('today is pinned, then plan/garden/health/me sections', () {
      expect(desktopNavSections.first.title, isNull);
      expect(desktopNavSections.first.pages, const [NavPage.home]);
      expect(desktopNavSections.map((s) => s.title), [
        null,
        'برنامه',
        'باغ',
        'سلامت',
        'من',
      ]);
      expect(desktopNavSections[1].pages, const [
        NavPage.planHub,
        NavPage.tasks,
        NavPage.calendar,
        NavPage.goals,
        NavPage.focus,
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
}
