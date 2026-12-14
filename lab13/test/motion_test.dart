import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/precanned_demo.dart';
import 'package:motion_lab/demos/shopping_list_demo.dart';

void main() {
  testWidgets('list adds Item 4 during its animation and removes it', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

    await tester.tap(find.byKey(const Key('demo-add')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete-item-4')));
    await tester.pumpAndSettle();
    expect(find.text('Item 4'), findsNothing);
    expect(find.text('Item 1'), findsOneWidget);
  });

  testWidgets('first Hero opens box-0 and returns to the grid', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

    await tester.tap(find.byKey(const Key('hero-box-0')));
    await tester.pumpAndSettle();
    expect(find.byType(HeroDetail), findsOneWidget);
    expect(find.text('box-0'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hero-box-0')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Material demos switch tabs, open content, and navigate steps', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PrecannedDemo()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('material-starred-tab')));
    await tester.pumpAndSettle();
    expect(find.text('No starred messages'), findsOneWidget);

    await tester.tap(find.byKey(const Key('material-inbox-tab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('message-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('message-detail-1')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('material-show-dialog')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('material-dialog')), findsOneWidget);
    await tester.tap(find.byKey(const Key('material-dialog-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('material-dialog')), findsNothing);

    await tester.tap(find.byKey(const Key('material-onboarding')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboarding-step-1')), findsOneWidget);

    final next = find.byKey(const Key('onboarding-next'));
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboarding-step-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboarding-step-1')), findsOneWidget);

    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboarding-step-3')), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingDemo), findsNothing);
    expect(find.byType(PrecannedDemo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shopping item slides in and keeps its name while leaving', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ShoppingListDemo()));

    await tester.enterText(find.byKey(const Key('shopping-input')), 'Coffee');
    await tester.tap(find.byKey(const Key('shopping-add')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('5 items'), findsOneWidget);

    final slide = find
        .ancestor(
          of: find.text('Coffee'),
          matching: find.byType(SlideTransition),
        )
        .first;
    final position = tester.widget<SlideTransition>(slide).position.value;
    expect(position.dx, greaterThan(0.0));
    expect(position.dx, lessThan(1.0));
    expect(position.dy, 0.0);

    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shopping-delete-5')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('4 items'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Coffee'), findsNothing);
    expect(find.text('Milk'), findsOneWidget);
  });

  testWidgets('clear removes one item every 80 ms and grid supports edits', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ShoppingListDemo()));
    expect(find.text('4 items'), findsOneWidget);

    await tester.tap(find.byKey(const Key('shopping-clear')));
    await tester.pump();
    expect(find.text('3 items'), findsOneWidget);
    expect(find.text('Milk'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 79));
    expect(find.text('3 items'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.text('2 items'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('1 item'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('0 items'), findsOneWidget);
    expect(find.byKey(const Key('shopping-empty')), findsNothing);

    await tester.pumpAndSettle(
      const Duration(milliseconds: 50),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );
    expect(find.byKey(const Key('shopping-empty')), findsOneWidget);

    await tester.tap(find.text('Grid'));
    await tester.pumpAndSettle();
    expect(find.byType(AnimatedGrid), findsOneWidget);

    await tester.enterText(find.byKey(const Key('shopping-input')), 'Tea');
    await tester.tap(find.byKey(const Key('shopping-add')));
    await tester.pumpAndSettle();
    expect(find.text('Tea'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.byKey(const Key('shopping-empty')), findsNothing);

    await tester.tap(find.byKey(const Key('shopping-delete-5')));
    await tester.pumpAndSettle();
    expect(find.text('Tea'), findsNothing);
    expect(find.text('0 items'), findsOneWidget);
    expect(find.byKey(const Key('shopping-empty')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
