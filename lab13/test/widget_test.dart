import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/precanned_demo.dart';
import 'package:motion_lab/demos/shopping_list_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/demos/staggered_list_demo.dart';
import 'package:motion_lab/demos/tween_demo.dart';
import 'package:motion_lab/main.dart';

void main() {
  testWidgets('opens every demo and disposes active animations on return', (
    tester,
  ) async {
    await tester.pumpWidget(const MotionLabApp());

    const demos = <String, Type>{
      '1 · Tween': TweenDemo,
      '2 · Physics': PhysicsDemo,
      '3 · Material motion': PrecannedDemo,
      '4 · Implicit': ImplicitDemo,
      '5 · Explicit': ExplicitDemo,
      '8 · Hero': HeroDemo,
      '9 · Staggered': StaggeredDemo,
      '10 · Animated list': AnimatedListDemo,
    };

    for (final demo in demos.entries) {
      expect(find.text('Motion Lab'), findsOneWidget);
      await tester.ensureVisible(find.text(demo.key));
      await tester.pumpAndSettle();
      await tester.tap(find.text(demo.key));
      await tester.pumpAndSettle();
      expect(find.byType(demo.value), findsOneWidget);

      if (demo.value == ExplicitDemo) {
        await tester.ensureVisible(find.text('Repeat'));
        await tester.tap(find.text('Repeat'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }

      if (demo.value == PhysicsDemo) {
        final drop = find.byKey(const Key('physics-drop'));
        await tester.ensureVisible(drop);
        await tester.tap(drop);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }

      if (demo.value == StaggeredDemo) {
        await tester.tap(find.text('List entrance'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(StaggeredListDemo), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(StaggeredDemo), findsOneWidget);
      }

      if (demo.value == AnimatedListDemo) {
        await tester.tap(find.text('Shopping list'));
        await tester.pumpAndSettle();
        expect(find.byType(ShoppingListDemo), findsOneWidget);

        await tester.tap(find.byKey(const Key('shopping-clear')));
        await tester.pump();
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(AnimatedListDemo), findsOneWidget);
      }

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Motion Lab'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
