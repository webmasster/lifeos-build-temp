import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/features/assistant/assistant_sheet.dart';
import 'package:personal_life_os/features/onboarding/entry_flow.dart';

/// Phase 2 replacement for the deleted character_flow_test:
/// the entry decision and the plain text-assistant button are
/// what remain of that surface. The character builder,
/// tutorial, poses and character voice are gone.
void main() {
  group('entry decision', () {
    test('existing and signed-in users skip to app', () {
      expect(
        resolveEntry(onboardingSeen: true, hasCachedGoogleSession: false),
        EntryDecision.app,
      );
      expect(
        resolveEntry(onboardingSeen: false, hasCachedGoogleSession: true),
        EntryDecision.app,
      );
      expect(
        resolveEntry(onboardingSeen: false, hasCachedGoogleSession: false),
        EntryDecision.entry,
      );
    });
  });

  testWidgets('assistant button opens the text dialogue sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: Center(child: AssistantButton())),
        ),
      ),
    );
    await tester.tap(find.byType(AssistantButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('دستیار'), findsWidgets);
    expect(find.byType(TextField), findsOneWidget);
  });
}
