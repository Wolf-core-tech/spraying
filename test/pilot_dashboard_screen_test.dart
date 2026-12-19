import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spraying/screens/pilot_dashboard_screen.dart';
import 'package:spraying/services/api_service.dart';

void main() {
  testWidgets('pilot dashboard exposes logs instead of owner reports', (
    tester,
  ) async {
    final previousBackendSetting = ApiService.useLiveBackend;
    ApiService.useLiveBackend = false;
    addTearDown(() => ApiService.useLiveBackend = previousBackendSetting);

    await tester.pumpWidget(
      const MaterialApp(home: PilotDashboardScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('My Logs'), findsOneWidget);
    expect(find.text('Owner View'), findsNothing);
    expect(find.text('Logs'), findsOneWidget);
    expect(find.text('Reports'), findsNothing);
  });
}
