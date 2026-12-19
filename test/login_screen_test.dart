import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spraying/screens/login_screen.dart';

void main() {
  testWidgets('login lets the user choose a role before signing in', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Role'), findsOneWidget);
    expect(find.text('Pilot'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Field Officer').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Field Officer: Task Assignment'), findsOneWidget);
  });
}
