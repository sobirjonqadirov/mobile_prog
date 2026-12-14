import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';

void main() {
  testWidgets('implicit box grows through an intermediate width to 220', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    final box = find.byKey(const Key('implicit-box'));
    expect(tester.getSize(box).width, 100.0);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final halfwayWidth = tester.getSize(box).width;
    expect(halfwayWidth, greaterThan(100.0));
    expect(halfwayWidth, lessThan(220.0));

    await tester.pumpAndSettle();
    expect(tester.getSize(box).width, 220.0);
  });

  testWidgets('implicit text opacity changes from 0.2 to 1.0', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    final fade = find.descendant(
      of: find.byKey(const Key('implicit-opacity')),
      matching: find.byType(FadeTransition),
    );
    expect(tester.widget<FadeTransition>(fade).opacity.value, 0.2);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
  });

  testWidgets('explicit controller reaches 50 percent after one second', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.ensureVisible(find.text('Forward'));
    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('staggered box finishes at width 200', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byKey(const Key('staggered-box'))).width, 200.0);
  });

  testWidgets('dragged card springs back to its starting centre', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PhysicsDemo()));

    final card = find.byKey(const Key('physics-card'));
    final origin = tester.getCenter(card);

    final gesture = await tester.startGesture(origin);
    // Start the pan before sending the movement that should move the card.
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(60, 20));
    await tester.pump();

    expect((tester.getCenter(card) - origin).distance, greaterThan(10.0));

    await gesture.up();
    await tester.pump();
    await tester.pumpAndSettle(
      const Duration(milliseconds: 50),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );

    expect(tester.getCenter(card).dx, closeTo(origin.dx, 1.0));
    expect(tester.getCenter(card).dy, closeTo(origin.dy, 1.0));
  });

  testWidgets('ball falls, bounces upward, and settles at the bottom', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PhysicsDemo()));

    final drop = find.byKey(const Key('physics-drop'));
    final ball = find.byKey(const Key('physics-ball'));
    await tester.ensureVisible(drop);
    await tester.pumpAndSettle();
    final initialY = tester.getTopLeft(ball).dy;

    await tester.tap(drop);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Falling'), findsOneWidget);
    expect(tester.getTopLeft(ball).dy, greaterThan(initialY));

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Bouncing'), findsOneWidget);
    final floorY = tester.getTopLeft(ball).dy;

    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(ball).dy, lessThan(floorY));

    await tester.pumpAndSettle(
      const Duration(milliseconds: 50),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );
    expect(find.text('At rest'), findsOneWidget);
    expect(tester.getTopLeft(ball).dy, closeTo(floorY, 1.0));

    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('At rest'), findsOneWidget);
    expect(tester.getTopLeft(ball).dy, closeTo(floorY, 1.0));
  });
}
