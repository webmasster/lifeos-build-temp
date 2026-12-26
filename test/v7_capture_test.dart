import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safar_vazheha/main.dart';
import 'package:safar_vazheha/screens/game.dart';
import 'package:safar_vazheha/state.dart';

Future<void> _capture(WidgetTester tester, GlobalKey key, String path) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('qa').createSync(recursive: true);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('v7 captures: home + crossword gameplay', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'seen_tutorial': true});
    final state = GameState();
    await state.load();
    final key = GlobalKey();

    await tester.pumpWidget(
      RepaintBoundary(key: key, child: SafarVazhehaApp(state: state)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tapAt(const Offset(195, 500));
    await tester.pump(const Duration(milliseconds: 900));
    await _capture(tester, key, 'qa/v7-home.png');

    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: GameScreen(state: state, levelIndex: 12),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await _capture(tester, key, 'qa/v7-game-crossword.png');
    expect(find.text('ثبت واژه'), findsNothing);
    expect(find.text('پاک کن'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
