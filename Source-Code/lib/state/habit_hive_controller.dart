import 'package:flutter/material.dart';
import '../models/checkin.dart';
import '../models/habit.dart';
import '../models/hive.dart';
import '../models/hive_post.dart';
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
  List<HivePost> hivePosts = [];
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
    hivePosts = await _storage.loadHivePosts();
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
      day = DateTime(day.year, day.month, day.day - 1);
    }
    while (true) {
      final key = SeedData.dateKey(day);
      final done = checkIns.any(
        (c) => c.habitId == habitId && c.dateKey == key && c.completed,
      );
      if (!done) break;
      streak++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return streak;
  }

  int longestStreak(String habitId) {
    final dates = checkIns
        .where((checkIn) => checkIn.habitId == habitId && checkIn.completed)
        .map((checkIn) => DateTime.parse(checkIn.dateKey))
        .toSet()
        .toList()
      ..sort();
    var longest = 0;
    var current = 0;
    DateTime? previous;
    for (final date in dates) {
      final nextDay = previous == null
          ? null
          : DateTime(previous.year, previous.month, previous.day + 1);
      if (nextDay == null ||
          date.year != nextDay.year ||
          date.month != nextDay.month ||
          date.day != nextDay.day) {
        current = 1;
      } else {
        current++;
      }
      if (current > longest) longest = current;
      previous = date;
    }
    return longest;
  }

  double weeklyCompletionRate() {
    final now = DateTime.now();
    final startOfWeek = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final weekKeys = List.generate(
      7,
      (index) => SeedData.dateKey(startOfWeek.add(Duration(days: index))),
    ).toSet();
    final activeHabits = habits.where((habit) => !habit.isArchived).toList();
    if (activeHabits.isEmpty) return 0;
    final target = activeHabits.fold<int>(
      0,
      (sum, habit) => sum + habit.targetDaysPerWeek,
    );
    if (target == 0) return 0;
    final completed = checkIns
        .where((checkIn) =>
            checkIn.completed &&
            weekKeys.contains(checkIn.dateKey) &&
            activeHabits.any((habit) => habit.id == checkIn.habitId))
        .length;
    return (completed / target).clamp(0.0, 1.0).toDouble();
  }

  double hiveCompletionRate(Hive hive) {
    if (hive.members.isEmpty) return 0;
    return hive.members.where((member) => member.checkedInToday).length /
        hive.members.length;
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
    final exists = checkIns.any(
      (checkIn) => checkIn.habitId == habitId && checkIn.dateKey == todayKey,
    );
    if (exists) {
      checkIns.removeWhere(
        (checkIn) => checkIn.habitId == habitId && checkIn.dateKey == todayKey,
      );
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
    bool reminderEnabled = false,
    int? reminderMinutes,
  }) async {
    final habit = Habit(
      id: 'hab_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      description: description,
      category: category,
      hiveId: hiveId,
      targetDaysPerWeek: targetDaysPerWeek,
      createdAt: DateTime.now(),
      reminderEnabled: reminderEnabled,
      reminderMinutes: reminderMinutes,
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
    bool? reminderEnabled,
    int? reminderMinutes,
  }) async {
    final idx = habits.indexWhere((h) => h.id == habitId);
    if (idx >= 0) {
      habits[idx] = habits[idx].copyWith(
        title: title,
        description: description,
        category: category,
        hiveId: hiveId,
        targetDaysPerWeek: targetDaysPerWeek,
        reminderEnabled: reminderEnabled,
        reminderMinutes: reminderMinutes,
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
    final hiveIndex = hives.indexWhere((item) => item.id == hiveId);
    HiveMember? hiveMember;
    if (hiveIndex >= 0) {
      for (final hiveUser in hives[hiveIndex].members) {
        if (hiveUser.id == member.id) {
          hiveMember = hiveUser;
          break;
        }
      }
    }
    if (hiveMember?.lastNudgedAt != null &&
        DateTime.now().difference(hiveMember!.lastNudgedAt!) <
            const Duration(hours: 24)) {
      throw StateError('This member was nudged within the last 24 hours');
    }
    final nudge = Nudge(
      id: 'nudge_${DateTime.now().microsecondsSinceEpoch}',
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

  Future<void> addHivePost({
    required String hiveId,
    required String authorName,
    required String message,
    String type = 'message',
  }) async {
    if (!hives.any((hive) => hive.id == hiveId)) {
      throw ArgumentError.value(hiveId, 'hiveId', 'Hive does not exist');
    }
    final trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty) {
      throw ArgumentError.value(message, 'message', 'Message cannot be empty');
    }
    hivePosts.insert(
      0,
      HivePost(
        id: 'post_${DateTime.now().microsecondsSinceEpoch}',
        hiveId: hiveId,
        authorName: authorName,
        message: trimmedMessage,
        createdAt: DateTime.now(),
        type: type,
      ),
    );
    await _storage.saveHivePosts(hivePosts);
    notifyListeners();
  }

  Future<void> togglePostReaction(String postId) async {
    final index = hivePosts.indexWhere((post) => post.id == postId);
    if (index < 0) {
      throw ArgumentError.value(postId, 'postId', 'Post does not exist');
    }
    final post = hivePosts[index];
    final reacted = !post.reactedByCurrentUser;
    hivePosts[index] = post.copyWith(
      reactedByCurrentUser: reacted,
      reactionCount: post.reactionCount + (reacted ? 1 : -1),
    );
    await _storage.saveHivePosts(hivePosts);
    notifyListeners();
  }

  Future<void> removeHiveMember({
    required String hiveId,
    required String memberId,
  }) async {
    final index = hives.indexWhere((hive) => hive.id == hiveId);
    if (index < 0) {
      throw ArgumentError.value(hiveId, 'hiveId', 'Hive not found');
    }
    final hive = hives[index];
    final member = hive.members.where((item) => item.id == memberId);
    if (member.isEmpty) return;
    if (member.first.isCurrentUser) {
      throw ArgumentError.value(memberId, 'memberId', 'Cannot remove yourself');
    }
    hives[index] = hive.copyWith(
      members: hive.members.where((item) => item.id != memberId).toList(),
    );
    await _storage.saveHives(hives);
    notifyListeners();
  }

  Future<void> createHive({
    required String name,
    required String description,
    required String category,
  }) async {
    final hive = Hive(
      id: 'hive_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      description: description,
      category: category,
      inviteCode:
          'HIVE-${DateTime.now().microsecondsSinceEpoch.toRadixString(36).toUpperCase()}',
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

  Future<void> togglePauseHabit(String habitId) async {
    final idx = habits.indexWhere((h) => h.id == habitId);
    if (idx >= 0) {
      habits[idx] = habits[idx].copyWith(isArchived: !habits[idx].isArchived);
      await _storage.saveHabits(habits);
      notifyListeners();
    }
  }

  Future<bool> joinHiveByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return false;
    final already = hives.any((h) => h.inviteCode.toUpperCase() == normalized);
    if (already) return true;
    hives.add(
      Hive(
        id: 'hive_${DateTime.now().microsecondsSinceEpoch}',
        name: 'Hive $normalized',
        description: 'Joined via invite code $normalized',
        category: 'Community',
        inviteCode: normalized,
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
      ),
    );
    await _storage.saveHives(hives);
    notifyListeners();
    return true;
  }

  Future<void> leaveHive(String hiveId) async {
    hives.removeWhere((h) => h.id == hiveId);
    hivePosts.removeWhere((post) => post.hiveId == hiveId);
    for (var index = 0; index < habits.length; index++) {
      if (habits[index].hiveId == hiveId) {
        habits[index] = habits[index].copyWith(hiveId: '');
      }
    }
    await _storage.saveHives(hives);
    await _storage.saveHivePosts(hivePosts);
    await _storage.saveHabits(habits);
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    await _storage.resetAll();
    await init();
  }
}
