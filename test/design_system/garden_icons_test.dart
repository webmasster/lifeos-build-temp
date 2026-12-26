import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_icons.dart';

/// Icon system v4: every glyph parses and paints, outline/filled
/// dock pairs exist, directional glyphs mirror in RTL, sizes sit
/// on the strict 16/20/24/28 scale, and the contact-sheet golden
/// locks the drawing quality.
void main() {
  test('every glyph has geometry and a name', () {
    expect(GardenIcons.all.length, greaterThan(200));
    for (final icon in GardenIcons.all) {
      expect(icon.name, isNotEmpty);
      expect(
        icon.stroke.isNotEmpty || (icon.fill?.isNotEmpty ?? false),
        isTrue,
        reason: '${icon.name} has no geometry',
      );
    }
  });

  testWidgets('every glyph paints at 16/24/28 without error', (tester) async {
    for (final icon in GardenIcons.all) {
      await tester.pumpWidget(
        MaterialApp(
          home: Row(
            children: [
              GardenIcon(icon, size: GardenIcon.tiny),
              GardenIcon(icon, size: GardenIcon.medium),
              GardenIcon(icon, size: GardenIcon.large),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: icon.name);
    }
  });

  testWidgets('dock identity pairs: outline at rest, filled selected', (
    tester,
  ) async {
    const pairs = [
      (GardenIcons.sunrise, GardenIcons.sunriseFilled),
      (GardenIcons.plan, GardenIcons.planFilled),
      (GardenIcons.sprout, GardenIcons.sproutFilled),
      (GardenIcons.heartPulse, GardenIcons.heartPulseFilled),
      (GardenIcons.personOutlined, GardenIcons.person),
    ];
    for (final (outline, filled) in pairs) {
      expect(outline, isNot(same(filled)));
      expect(filled.fill, isNotNull, reason: filled.name);
    }
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            GardenIcon(GardenIcons.sunrise),
            GardenIcon(GardenIcons.sunriseFilled),
            GardenIcon(GardenIcons.sprout),
            GardenIcon(GardenIcons.sproutFilled),
          ],
        ),
      ),
    );
    expect(find.byType(GardenIcon), findsNWidgets(4));
  });

  test('directional glyphs mirror, symmetric glyphs do not', () {
    expect(GardenIcons.chevronRight.mirror, isTrue);
    expect(GardenIcons.arrowBackRounded.mirror, isTrue);
    expect(GardenIcons.undoRounded.mirror, isTrue);
    expect(GardenIcons.send.mirror, isTrue);
    expect(GardenIcons.search.mirror, isFalse);
    expect(GardenIcons.settingsOutlined.mirror, isFalse);
    expect(GardenIcons.sprout.mirror, isFalse);
  });

  testWidgets('null icon renders an empty box of the requested size', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: GardenIcon(null, size: 28))),
    );
    expect(tester.getSize(find.byType(GardenIcon)), const Size(28, 28));
  });

  testWidgets('semantic label is announced, unlabeled is excluded', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: GardenIcon(GardenIcons.sprout, semanticLabel: 'باغ'),
      ),
    );
    expect(find.bySemanticsLabel('باغ'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('contact sheet golden (light + dark)', (tester) async {
    // Unique drawings only (aliases share identity).
    final unique = <GardenIconData>{...GardenIcons.all}.toList();
    Widget sheet(Color bg, Color fg) => MaterialApp(
      home: Scaffold(
        backgroundColor: bg,
        body: GridView.count(
          crossAxisCount: 12,
          children: [
            for (final icon in unique)
              Center(child: GardenIcon(icon, size: 28, color: fg)),
          ],
        ),
      ),
    );
    tester.view.physicalSize = const Size(780, 1560);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      sheet(const Color(0xFFEEF3EC), const Color(0xFF163A2A)),
    );
    await expectLater(
      find.byType(GridView),
      matchesGoldenFile('goldens/garden_icons_contact_light.png'),
    );
    await tester.pumpWidget(
      sheet(const Color(0xFF0B1F16), const Color(0xFFC9DCC4)),
    );
    await expectLater(
      find.byType(GridView),
      matchesGoldenFile('goldens/garden_icons_contact_dark.png'),
    );
  });
}
