import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/tween_demo.dart';
import 'package:motion_lab/main.dart';

void main() {
  testWidgets('opens both demos and returns to the home screen', (
    tester,
  ) async {
    await tester.pumpWidget(const MotionLabApp());

    expect(find.text('Motion Lab'), findsOneWidget);
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.text('4 · Implicit'), findsOneWidget);

    await tester.tap(find.text('1 · Tween'));
    await tester.pumpAndSettle();
    expect(find.byType(TweenDemo), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Motion Lab'), findsOneWidget);

    await tester.tap(find.text('4 · Implicit'));
    await tester.pumpAndSettle();
    expect(find.byType(ImplicitDemo), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Motion Lab'), findsOneWidget);
    expect(find.text('1 · Tween'), findsOneWidget);
  });
}
