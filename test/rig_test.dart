import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safar_vazheha/rig.dart';
import 'package:safar_vazheha/toon.dart';

void main() {
  testWidgets('toon cast renders all states without error', (tester) async {
    final designs = [
      toonRahi, toonNaneh, toonOsta, toonNarrator, toonHostTehran,
      toonHostIsfahan, toonHostShiraz, toonHostTabriz, toonHostMashhad,
      toonHostYazd, toonVillain,
    ];
    for (final d in designs) {
      for (final s in ToonState.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ToonCharacter(
                design: d,
                state: s,
                height: 240,
                talking: s == ToonState.happy,
                walking: s == ToonState.idle,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      }
    }
    for (final a in ToonAnimal.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ToonAnimalWidget(animal: a, height: 160, walking: true),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RiggedCharacter(config: rigNarrator, height: 200),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(ToonCharacter), findsOneWidget);
  });

  testWidgets('capture toon cast sheet for visual QC', (tester) async {
    tester.view.physicalSize = const Size(1400, 1050);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    Widget cell(Widget child, String label) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 250, child: child),
        Text(label, style: const TextStyle(fontSize: 17)),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFFF7E8C8),
          body: RepaintBoundary(
            key: key,
            child: Container(
              color: const Color(0xFFF7E8C8),
              padding: const EdgeInsets.all(18),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  cell(const ToonCharacter(design: toonRahi, state: ToonState.happy, height: 250, talking: true), 'Rahi talk'),
                  cell(const ToonCharacter(design: toonNaneh, state: ToonState.laughing, height: 250), 'Naneh laugh'),
                  cell(const ToonCharacter(design: toonOsta, state: ToonState.celebrate, height: 250), 'Osta celebrate'),
                  cell(const ToonCharacter(design: toonNarrator, state: ToonState.happy, height: 250, talking: true), 'Narrator talk'),
                  cell(const ToonCharacter(design: toonHostTehran, state: ToonState.happy, height: 250), 'Borzu'),
                  cell(const ToonCharacter(design: toonHostIsfahan, state: ToonState.happy, height: 250), 'Kamal'),
                  cell(const ToonCharacter(design: toonHostShiraz, state: ToonState.happy, height: 250), 'Golmohammad'),
                  cell(const ToonCharacter(design: toonHostTabriz, state: ToonState.happy, height: 250), 'Reza'),
                  cell(const ToonCharacter(design: toonHostMashhad, state: ToonState.thinking, height: 250), 'MashHasan'),
                  cell(const ToonCharacter(design: toonHostYazd, state: ToonState.surprised, height: 250), 'Yazdan'),
                  cell(const ToonCharacter(design: toonVillain, state: ToonState.thinking, height: 250), 'Villain'),
                  cell(const ToonCharacter(design: toonRahi, state: ToonState.sad, height: 250), 'Rahi sad'),
                  cell(const ToonAnimalWidget(animal: ToonAnimal.cat, height: 170, walking: true), 'Cat walk'),
                  cell(const ToonAnimalWidget(animal: ToonAnimal.camel, height: 190, walking: true), 'Camel walk'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      return image.toByteData(format: ui.ImageByteFormat.png);
    });
    Directory('qa').createSync(recursive: true);
    File('qa/v7-toon-cast.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    expect(bytes.lengthInBytes, greaterThan(10000));
  });
}
