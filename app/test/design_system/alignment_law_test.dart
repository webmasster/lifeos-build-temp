import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';

/// Alignment law (v7) geometry locks: one height per role,
/// radius 20 for short buttons (pill only when wide), chips
/// identical height selected or not, segmented inset equal on
/// all sides, same-row pairs share height and centre line,
/// icons never stretch to a tight parent box.
Widget _app(Widget child) {
  final tokens = GardenTokens.light();
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      fontFamily: tokens.bodyFontFamily,
      extensions: [tokens],
    ),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: tokens.background,
        body: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ),
  );
}

void main() {
  test('law constants', () {
    expect(GardenV6Tokens.ctaHeight, 56);
    expect(GardenV6Tokens.secondaryHeight, 48);
    expect(GardenV6Tokens.chipHeight, 40);
    expect(GardenV6Tokens.radiusButton, 20);
    expect(GardenV6Tokens.segmentHeight, 48);
    expect(GardenV6Tokens.segmentInset, 4);
    expect(GardenSpace.cardGap, 20);
    expect(GardenSpace.sectionGap, 32);
    expect(GardenSpace.sectionHeaderGap, 16);
    // Short button -> radius 20; wide CTA -> full pill.
    expect(GardenV6Tokens.buttonRadius(96, 56), 20);
    expect(GardenV6Tokens.buttonRadius(350, 56), GardenV6Tokens.radiusCapsule);
  });

  testWidgets('primary 56, secondary/ghost/danger 48', (tester) async {
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            GardenButton(label: 'اصلی', onPressed: () {}),
            GardenButton(
              label: 'دوم',
              kind: GardenButtonKind.secondary,
              onPressed: () {},
            ),
            GardenButton(
              label: 'روح',
              kind: GardenButtonKind.ghost,
              onPressed: () {},
            ),
            GardenButton(
              label: 'حذف',
              kind: GardenButtonKind.danger,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    final sizes = [
      for (final label in ['اصلی', 'دوم', 'روح', 'حذف'])
        tester
            .getSize(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(GardenButton),
              ),
            )
            .height,
    ];
    expect(sizes, [56, 48, 48, 48]);
  });

  testWidgets('chips identical height selected/unselected/icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Row(
          children: [
            GardenChip(label: 'همه', selected: true, onSelected: (_) {}),
            const SizedBox(width: 12),
            GardenChip(
              label: 'پروژه‌ها',
              icon: GardenIcons.folderOutlined,
              selected: false,
              onSelected: (_) {},
            ),
          ],
        ),
      ),
    );
    final a = tester.getRect(find.byType(GardenChip).first);
    final b = tester.getRect(find.byType(GardenChip).last);
    expect(a.height, 48); // touch box
    expect(b.height, 48);
    expect(a.top, b.top);
    expect(a.bottom, b.bottom);
  });

  testWidgets('segmented: 56 track, pill inset 4 on all sides', (tester) async {
    await tester.pumpWidget(
      _app(
        SegmentedPillToggle<String>(
          values: const ['وظایف', 'هدف‌ها', 'تمرکز'],
          labels: const ['وظایف', 'هدف‌ها', 'تمرکز'],
          selected: 'وظایف',
          onChanged: (_) {},
        ),
      ),
    );
    final track = tester.getRect(find.byType(SegmentedPillToggle<String>));
    expect(track.height, 56);
    final label = tester.getRect(find.text('وظایف'));
    expect(label.center.dy, closeTo(track.center.dy, 2));
  });

  testWidgets('hub segmented pills: same 56 geometry', (tester) async {
    await tester.pumpWidget(
      _app(
        GardenSegmentedPills<String>(
          values: const ['برنامه', 'وظایف', 'تقویم'],
          labels: const ['برنامه', 'وظایف', 'تقویم'],
          selected: 'وظایف',
          onChanged: (_) {},
        ),
      ),
    );
    final track = tester.getRect(find.byType(GardenSegmentedPills<String>));
    expect(track.height, 56);
    final label = tester.getRect(find.text('وظایف'));
    expect(label.center.dy, closeTo(track.center.dy, 2));
  });

  testWidgets('same-row pair: BlackPill + secondary share height/centre', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Row(
          children: [
            Expanded(
              child: BlackPillButton(label: 'شروع', onPressed: () {}),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GardenButton(
                label: 'رد کردن',
                kind: GardenButtonKind.secondary,
                expand: true,
                height: GardenV6Tokens.ctaHeight,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
    final a = tester.getRect(find.byType(BlackPillButton));
    final b = tester.getRect(find.byType(GardenButton));
    expect(a.height, 56);
    expect(b.height, 56);
    expect(a.top, b.top);
    expect(a.center.dy, b.center.dy);
  });

  testWidgets('icon never stretches inside a tight 48 box', (tester) async {
    await tester.pumpWidget(
      _app(
        const SizedBox(
          width: 48,
          height: 48,
          child: GardenIcon(GardenIcons.editOutlined, size: 20),
        ),
      ),
    );
    final paint = tester.getSize(find.byType(CustomPaint).first);
    expect(paint, const Size(20, 20));
  });

  testWidgets('short BlackPill label optically centred', (tester) async {
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: GardenV6Tokens.quickAddSubmitWidth,
          child: BlackPillButton(label: 'افزودن', onPressed: () {}),
        ),
      ),
    );
    final button = tester.getRect(find.byType(BlackPillButton));
    final label = tester.getRect(find.text('افزودن'));
    expect(button.height, 56);
    expect(label.center.dy, closeTo(button.center.dy, 2));
    expect(label.center.dx, closeTo(button.center.dx, 2));
  });
}
