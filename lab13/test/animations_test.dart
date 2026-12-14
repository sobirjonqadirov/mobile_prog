import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/implicit_demo.dart';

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
}
