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

  test('today check-ins remain unique when toggled on and off', () async {
    final controller = HabitHiveController();
    await controller.init();

    await controller.toggleTodayCheckIn('hab_walk');
    expect(
      controller.checkIns
          .where((checkIn) =>
              checkIn.habitId == 'hab_walk' &&
              checkIn.dateKey == controller.todayKey)
          .length,
      1,
    );

    await controller.toggleTodayCheckIn('hab_walk');
    expect(
      controller.checkIns.any((checkIn) =>
          checkIn.habitId == 'hab_walk' &&
          checkIn.dateKey == controller.todayKey),
      isFalse,
    );
    controller.dispose();
  });

  test('hive posts and reactions persist locally', () async {
    final controller = HabitHiveController();
    await controller.init();
    final hiveId = controller.hives.first.id;
    await controller.addHivePost(
      hiveId: hiveId,
      authorName: 'Janani',
      message: 'One step at a time!',
      type: 'celebration',
    );
    final postId = controller.hivePosts.first.id;
    await controller.togglePostReaction(postId);
    controller.dispose();

    final restoredController = HabitHiveController();
    await restoredController.init();
    expect(restoredController.hivePosts.first.message, 'One step at a time!');
    expect(restoredController.hivePosts.first.reactionCount, 1);
    expect(restoredController.hivePosts.first.reactedByCurrentUser, isTrue);
    restoredController.dispose();
  });

  test('a hive member cannot be nudged again within 24 hours', () async {
    final controller = HabitHiveController();
    await controller.init();
    final hive = controller.hives.first;
    final member = hive.members.firstWhere(
      (item) => !item.isCurrentUser && !item.checkedInToday,
    );

    await controller.sendNudge(
      hiveId: hive.id,
      member: member,
      message: 'You have got this!',
    );
    await expectLater(
      controller.sendNudge(
        hiveId: hive.id,
        member: member,
        message: 'Checking in again!',
      ),
      throwsA(isA<StateError>()),
    );
    controller.dispose();
  });

  test('leaving a hive removes its posts and unlinks its habits', () async {
    final controller = HabitHiveController();
    await controller.init();
    const hiveId = 'hive_morning';
    await controller.addHivePost(
      hiveId: hiveId,
      authorName: 'Janani',
      message: 'See you tomorrow!',
    );

    await controller.leaveHive(hiveId);

    expect(controller.hives.any((hive) => hive.id == hiveId), isFalse);
    expect(controller.hivePosts.any((post) => post.hiveId == hiveId), isFalse);
    expect(
      controller.habits
          .where((habit) => habit.hiveId == hiveId)
          .toList(),
      isEmpty,
    );
    controller.dispose();
  });
}
