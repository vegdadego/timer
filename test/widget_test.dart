// Basic Flutter widget test for Timer app.
//
// This is a simple smoke test to verify the app starts correctly.

import 'package:flutter_test/flutter_test.dart';

import 'package:timer/core/app/app.dart';

void main() {
  testWidgets('Timer app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TimerApp());

    // Verify that the app title is present.
    expect(find.text('Flutter Timer'), findsOneWidget);

    // Verify that the initial timer display shows 01:00 (60 seconds).
    expect(find.text('01:00'), findsOneWidget);

    // Verify that the START button is present.
    expect(find.text('START'), findsOneWidget);
  });
}
