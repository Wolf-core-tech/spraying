import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spraying/screens/pilot_daily_log_screen.dart';
import 'package:spraying/services/api_service.dart';
import 'package:spraying/services/mock_data_service.dart';

void main() {
  testWidgets('first field cannot be completed before arrival photo capture', (
    tester,
  ) async {
    final previousBackendSetting = ApiService.useLiveBackend;
    ApiService.useLiveBackend = true;
    addTearDown(() => ApiService.useLiveBackend = previousBackendSetting);

    await tester.pumpWidget(
      MaterialApp(
        home: PilotDailyLogScreen(mission: MockDataService.getActiveMission()),
      ),
    );
    await tester.ensureVisible(find.text('Vikram Joshi • Village B'));
    await tester.pumpAndSettle();

    final firstTaskButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Complete Task').first,
    );
    expect(firstTaskButton.onPressed, isNull);
  });

  testWidgets('task completion rejects non-positive acres and tanks', (
    tester,
  ) async {
    final previousBackendSetting = ApiService.useLiveBackend;
    ApiService.useLiveBackend = true;
    addTearDown(() => ApiService.useLiveBackend = previousBackendSetting);

    final mission = MockDataService.getActiveMission();
    await tester.pumpWidget(
      MaterialApp(home: PilotDailyLogScreen(mission: mission)),
    );
    await tester.ensureVisible(find.text('Gopal Reddy • Village D'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Complete Task').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, '0');
    await tester.enterText(find.byType(TextFormField).last, '-1');
    await tester.tap(find.text('Save Task Completion'));
    await tester.pumpAndSettle();

    expect(find.text('Enter acres greater than zero'), findsOneWidget);
    expect(find.text('Enter tanks greater than zero'), findsOneWidget);
    expect(mission.farmers.last.isCompleted, isFalse);
  });

  testWidgets('pending status requires a non-empty reason', (tester) async {
    final previousBackendSetting = ApiService.useLiveBackend;
    ApiService.useLiveBackend = true;
    addTearDown(() => ApiService.useLiveBackend = previousBackendSetting);

    final mission = MockDataService.getActiveMission();
    await tester.pumpWidget(
      MaterialApp(home: PilotDailyLogScreen(mission: mission)),
    );
    await tester.ensureVisible(find.text('Gopal Reddy • Village D'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Pending').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Pending Status'));
    await tester.pumpAndSettle();

    expect(find.text('A reason is required'), findsOneWidget);
    expect(mission.farmers.last.pendingReason, isNull);
  });
}
