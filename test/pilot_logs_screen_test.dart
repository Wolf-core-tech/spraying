import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spraying/screens/pilot_logs_screen.dart';
import 'package:spraying/services/mock_data_service.dart';

void main() {
  testWidgets('pilot logs show daily and monthly mission totals', (
    tester,
  ) async {
    final mission = MockDataService.getActiveMission();
    mission.farmers.last.pendingReason = 'Weather conditions';

    await tester.pumpWidget(
      MaterialApp(
        home: PilotLogsScreen(
          pilotName: mission.pilotName,
          missions: [mission],
          ratePerTank: MockDataService.defaultRatePerTank,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('37.0 ac'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('34'), findsOneWidget);
    expect(find.text('₹ 500.00'), findsOneWidget);
    expect(find.text('₹ 6000.00'), findsOneWidget);
    expect(find.textContaining('Weather conditions'), findsOneWidget);

    await tester.tap(find.text('Monthly Log'));
    await tester.pumpAndSettle();

    expect(find.text('₹ 6000.00'), findsOneWidget);
    expect(find.textContaining('Weather conditions'), findsOneWidget);
  });
}
