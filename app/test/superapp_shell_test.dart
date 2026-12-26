import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/navigation/nav_model.dart';
import 'package:personal_life_os/features/money/money_repository.dart';
import 'package:personal_life_os/features/notes/notes_repository.dart';
import 'package:personal_life_os/features/today/superapp_essentials.dart';

/// Superapp shell gate: the switcher moves between internal
/// apps in one tap, each app remembers its last page (state is
/// not lost on switch), and the home essentials show one real
/// signal per app and open that app in one tap.
void main() {
  testWidgets('switching apps keeps each app last page', (tester) async {
    late WidgetRef capturedRef;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              final page = ref.watch(selectedPageProvider);
              return Scaffold(body: Text(page.name));
            },
          ),
        ),
      ),
    );

    // Inside the plan app, open tasks; switch to money; switch
    // back — the plan app still remembers tasks.
    goToPage(capturedRef, NavPage.tasks);
    await tester.pump();
    expect(find.text('tasks'), findsOneWidget);
    goToPage(capturedRef, SuperApp.money.homePage);
    await tester.pump();
    expect(find.text('money'), findsOneWidget);
    expect(
      capturedRef.read(superAppLastPageProvider)[SuperApp.plan],
      NavPage.tasks,
    );
    goToPage(
      capturedRef,
      capturedRef.read(superAppLastPageProvider)[SuperApp.plan]!,
    );
    await tester.pump();
    expect(find.text('tasks'), findsOneWidget);
    expect(superAppOfPage(NavPage.tasks), SuperApp.plan);
  });

  testWidgets('home essentials show real signals and open apps',
      (tester) async {
    final now = DateTime.now();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          moneyTransactionsProvider.overrideWith(
            (ref) async => [
              MoneyTransaction(
                id: 1,
                kind: MoneyKind.income,
                amountToman: 100000,
                category: 'حقوق',
                note: '',
                occurredAt: now,
              ),
              MoneyTransaction(
                id: 2,
                kind: MoneyKind.expense,
                amountToman: 40000,
                category: 'خوراک',
                note: 'ناهار',
                occurredAt: now,
              ),
            ],
          ),
          lifeNotesProvider.overrideWith(
            (ref) async => [
              LifeNote(
                id: 1,
                title: 'ژورنال امروز',
                body: 'خوب گذشت',
                isJournal: true,
                createdAt: now,
                updatedAt: now,
              ),
            ],
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: SuperAppEssentials()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('پول'), findsOneWidget);
    expect(find.textContaining('ماندهٔ این ماه'), findsOneWidget);
    expect(find.textContaining('۶۰٬۰۰۰'), findsOneWidget);
    expect(find.textContaining('ژورنال آخر'), findsOneWidget);

    await tester.tap(find.text('پول'));
    await tester.pump();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SuperAppEssentials)),
    );
    expect(container.read(selectedPageProvider), NavPage.money);
  });

  testWidgets('empty apps say so honestly on home', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          moneyTransactionsProvider.overrideWith((ref) async => []),
          lifeNotesProvider.overrideWith((ref) async => []),
        ],
        child: const MaterialApp(
          home: Scaffold(body: SuperAppEssentials()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('این ماه هنوز تراکنشی نیست'), findsOneWidget);
    expect(find.text('هنوز یادداشت یا ژورنالی نیست'), findsOneWidget);
  });
}
