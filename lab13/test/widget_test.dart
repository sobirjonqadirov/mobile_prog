import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/main.dart';

void main() {
  testWidgets('opens a demo and returns to the home screen', (tester) async {
    await tester.pumpWidget(const MotionLabApp());

    expect(find.text('Motion Lab'), findsOneWidget);
    expect(find.text('1 · Tween'), findsOneWidget);
    expect(find.text('4 · Implicit'), findsOneWidget);

    await tester.tap(find.text('1 · Tween'));
    await tester.pumpAndSettle();

    expect(
      find.text('This demo will be implemented in Part 2.'),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Motion Lab'), findsOneWidget);
    expect(find.text('4 · Implicit'), findsOneWidget);
  });
}
