import 'package:flutter/material.dart';
import '../models/checkin.dart';
import '../models/habit.dart';
import '../models/hive.dart';
import '../models/nudge.dart';
import '../services/local_storage_service.dart';
import '../services/seed_data.dart';

class HabitHiveController extends ChangeNotifier {
  HabitHiveController({LocalStorageService? storage})
      : _storage = storage ?? LocalStorageService();

  final LocalStorageService _storage;

  List<Habit> habits = [];
  List<CheckIn> checkIns = [];
  List<Hive> hives = [];
  List<Nudge> nudges = [];
  String? dailyFocusHabitId;
  bool isLoading = true;

  String get todayKey => SeedData.dateKey(DateTime.now());

  Future<void> init() async {
    isLoading = true;
    notifyListeners();
    habits = await _storage.loadHabits();
    checkIns = await _storage.loadCheckIns();
    hives = await _storage.loadHives();
    nudges = await _storage.loadNudges();
    dailyFocusHabitId = await _storage.loadDailyFocus(todayKey);
    isLoading = false;
    notifyListeners();
  }

  Future<void> setDailyFocusHabit(String? habitId) async {
    if (habitId != null &&
        !habits.any((habit) => habit.id == habitId && !habit.isArchived)) {
      throw ArgumentError.value(habitId, 'habitId', 'Habit is not available');
    }
    await _storage.saveDailyFocus(dateKey: todayKey, habitId: habitId);
    dailyFocusHabitId = habitId;
    notifyListeners();
  }

  bool isCompletedToday(String habitId) {
    return checkIns.any(
      (c) => c.habitId == habitId && c.dateKey == todayKey && c.completed,
    );
  }

  int currentStreak(String habitId) {
    int streak = 0;
    var day = DateTime.now();
    // If not completed today yet, start checking from yesterday
    if (!isCompletedToday(habitId)) {
      day = day.subtract(const Duration(days: 1));
    }
    while (true) {
      final key = SeedData.dateKey(day);
      final done = checkIns.any(
        (c) => c.habitId == habitId && c.dateKey == key && c.completed,
      );
      if (!done) break;
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  double monthlyCompletionRate(String habitId) {
    final now = DateTime.now();
    int completedDays = 0;
    const days = 30;
    for (int i = 0; i < days; i++) {
      final key = SeedData.dateKey(now.subtract(Duration(days: i)));
      if (checkIns.any(
        (c) => c.habitId == habitId && c.dateKey == key && c.completed,
      )) {
        completedDays++;
      }
    }
    return completedDays / days;
  }

  Future<void> toggleTodayCheckIn(String habitId) async {
    final existingIdx = checkIns.indexWhere(
      (c) => c.habitId == habitId && c.dateKey == todayKey,
    );
    if (existingIdx >= 0) {
      checkIns.removeAt(existingIdx);
    } else {
      checkIns.add(
        CheckIn(
          id: 'ci_${habitId}_$todayKey',
          habitId: habitId,
          memberId: 'user_me',
          dateKey: todayKey,
          completed: true,
          timestamp: DateTime.now(),
        ),
      );
    }
    await _storage.saveCheckIns(checkIns);
    notifyListeners();
  }

  Future<void> addHabit({
    required String title,
    required String description,
    required String category,
    required String hiveId,
    required int targetDaysPerWeek,
  }) async {
    final habit = Habit(
      id: 'hab_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      category: category,
      hiveId: hiveId,
      targetDaysPerWeek: targetDaysPerWeek,
      createdAt: DateTime.now(),
    );
    habits.add(habit);
    await _storage.saveHabits(habits);
    notifyListeners();
  }

  Future<void> deleteHabit(String habitId) async {
    habits.removeWhere((h) => h.id == habitId);
    checkIns.removeWhere((c) => c.habitId == habitId);
    await _storage.saveHabits(habits);
    await _storage.saveCheckIns(checkIns);
    if (dailyFocusHabitId == habitId) {
      await _storage.saveDailyFocus(dateKey: todayKey, habitId: null);
      dailyFocusHabitId = null;
    }
    notifyListeners();
  }

  Future<void> updateHabit({
    required String habitId,
    required String title,
    required String description,
    required String category,
    required String hiveId,
    required int targetDaysPerWeek,
  }) async {
    final idx = habits.indexWhere((h) => h.id == habitId);
    if (idx >= 0) {
      habits[idx] = habits[idx].copyWith(
        title: title,
        description: description,
        category: category,
        hiveId: hiveId,
        targetDaysPerWeek: targetDaysPerWeek,
      );
      await _storage.saveHabits(habits);
      notifyListeners();
    }
  }

  Future<void> markAllNudgesRead() async {
    nudges = nudges
        .map((n) => Nudge(
              id: n.id,
              hiveId: n.hiveId,
              fromMemberId: n.fromMemberId,
              toMemberId: n.toMemberId,
              toMemberName: n.toMemberName,
              message: n.message,
              sentAt: n.sentAt,
              isRead: true,
            ))
        .toList();
    await _storage.saveNudges(nudges);
    notifyListeners();
  }

  Future<void> sendNudge({
    required String hiveId,
    required HiveMember member,
    required String message,
  }) async {
    final nudge = Nudge(
      id: 'nudge_${DateTime.now().millisecondsSinceEpoch}',
      hiveId: hiveId,
      fromMemberId: 'user_me',
      toMemberId: member.id,
      toMemberName: member.name,
      message: message,
      sentAt: DateTime.now(),
    );
    nudges.insert(0, nudge);
    final hiveIdx = hives.indexWhere((h) => h.id == hiveId);
    if (hiveIdx >= 0) {
      final updatedMembers = hives[hiveIdx].members.map((m) {
        if (m.id == member.id) {
          return m.copyWith(lastNudgedAt: DateTime.now());
        }
        return m;
      }).toList();
      hives[hiveIdx] = hives[hiveIdx].copyWith(members: updatedMembers);
      await _storage.saveHives(hives);
    }
    await _storage.saveNudges(nudges);
    notifyListeners();
  }

  Future<void> createHive({
    required String name,
    required String description,
    required String category,
  }) async {
    final hive = Hive(
      id: 'hive_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      category: category,
      inviteCode: 'HIVE-${DateTime.now().millisecond}',
      members: const [
        HiveMember(
          id: 'user_me',
          name: 'You',
          avatarInitials: 'ME',
          streakDays: 1,
          checkedInToday: true,
          isCurrentUser: true,
        ),
      ],
    );
    hives.add(hive);
    await _storage.saveHives(hives);
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    await _storage.resetAll();
    await init();
  }
}
