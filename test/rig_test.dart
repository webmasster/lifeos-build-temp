import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safar_vazheha/rig.dart';

void main() {
  test('every rig part asset exists on disk', () {
    final configs = [
      rigRahi,
      rigNaneh,
      rigOsta,
      rigNarrator,
      for (final d in [
        'host_tehran',
        'host_isfahan',
        'host_shiraz',
        'host_tabriz',
        'host_mashhad',
        'host_yazd',
      ])
        rigHost(d),
    ];
    for (final cfg in configs) {
      for (final s in RigState.values) {
        expect(File(cfg.head(s)).existsSync(), isTrue, reason: cfg.head(s));
        expect(File(cfg.body(s)).existsSync(), isTrue, reason: cfg.body(s));
      }
      for (final v in ['closed', 'open', 'round', 'slight', 'teeth']) {
        expect(File(cfg.mouth(v)).existsSync(), isTrue, reason: cfg.mouth(v));
      }
    }
  });

  testWidgets('rig renders all expression states without error', (
    tester,
  ) async {
    for (final s in RigState.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RiggedCharacter(
              config: rigRahi,
              state: s,
              height: 240,
              talking: s == RigState.happy,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(RiggedCharacter), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
