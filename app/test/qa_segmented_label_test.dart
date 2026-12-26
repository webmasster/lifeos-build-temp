import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/design_system/garden_icons.dart';

/// Regression test for the QA 2026-11-14 finding: the v2
/// `segmentedButtonTheme` (12sp labels) must not hide SegmentedButton
/// labels. A CDP screenshot of the post-fix web build showed the
/// subgroup/section-tab rows as icons only — no text.
void main() {
  testWidgets('segmented button labels render with text and size',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SegmentedButton<int>(
            segments: const [
              ButtonSegment<int>(
                value: 0,
                label: Text('خانه'),
                icon: GardenIcon(GardenIcons.homeOutlined),
              ),
              ButtonSegment<int>(
                value: 1,
                label: Text('تقویم'),
                icon: GardenIcon(GardenIcons.calendarMonthOutlined),
              ),
            ],
            selected: const {0},
            onSelectionChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('تقویم'), findsOneWidget);

    // The label must actually lay out with a non-zero width and a
    // visible (non-transparent) colour.
    for (final label in ['خانه', 'تقویم']) {
      final text = tester.widget<Text>(find.text(label));
      expect(text.style, isNull,
          reason: 'label Text carries no explicit style');
      final paragraph =
          tester.renderObject<RenderParagraph>(find.text(label));
      // ignore: avoid_print
      print(
          '$label paragraph size=${paragraph.size} '
          'style=${paragraph.text.style}');
      expect(paragraph.size.width, greaterThan(10));
      final color = paragraph.text.style?.color;
      expect(color, isNotNull);
      expect(color!.a, greaterThan(0.5));
    }
  });
}
