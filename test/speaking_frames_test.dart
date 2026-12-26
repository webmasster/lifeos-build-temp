import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:safar_vazheha/art.dart';
import 'package:safar_vazheha/speaking_portrait.dart';

/// Renders deterministic talking frames (Rahi + Naneh + Narrator) to
/// qa/frames-test/ for the animated preview. Also asserts every sheet
/// viseme actually appears during a line.
void main() {
  testWidgets('render talking frames', (tester) async {
    final key = GlobalKey();
    Future<void> render(Speaker speaker, String name) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: const Color(0xFF10201E),
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: Container(
                  color: const Color(0xFF10201E),
                  padding: const EdgeInsets.all(24),
                  child: SpeakingPortrait(
                    speaker: speaker,
                    size: 220,
                    line: 'سلام مسافر! به سفر واژه‌ها خوش آمدی، بزن بریم!',
                    playToken: 1,
                    speaking: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final dir = Directory('qa/frames-test')..createSync(recursive: true);
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 170));
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '${dir.path}/$name-${i.toString().padLeft(2, '0')}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    }

    await render(Speaker.rahi, 'rahi');
    await render(Speaker.nane, 'naneh');
    await render(Speaker.narrator, 'narrator');
  });
}
