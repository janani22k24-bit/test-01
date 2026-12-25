import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habithive/app.dart';
import 'package:habithive/state/habit_hive_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('HabitHiveApp renders LoginScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitHiveApp());
    await tester.pump();

    expect(find.text('HabitHive'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('color theme can be changed from Settings',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HabitHiveApp());
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'member@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Theme Color'), findsOneWidget);
  });

  test('daily focus is restored from local preferences', () async {
    final controller = HabitHiveController();
    await controller.init();
    await controller.setDailyFocusHabit('hab_walk');
    expect(controller.dailyFocusHabitId, 'hab_walk');
    controller.dispose();

    final restoredController = HabitHiveController();
    await restoredController.init();
    expect(restoredController.dailyFocusHabitId, 'hab_walk');
    await restoredController.deleteHabit('hab_walk');
    expect(restoredController.dailyFocusHabitId, isNull);
    restoredController.dispose();
  });
}
