import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/checkin.dart';
import '../models/habit.dart';
import '../models/hive.dart';
import '../models/hive_post.dart';
import '../models/nudge.dart';
import 'seed_data.dart';

class LocalStorageService {
  static const _habitsKey = 'habithive_habits_v1';
  static const _checkInsKey = 'habithive_checkins_v1';
  static const _hivesKey = 'habithive_hives_v1';
  static const _nudgesKey = 'habithive_nudges_v1';
  static const _hivePostsKey = 'habithive_hive_posts_v1';
  static const _dailyFocusKey = 'habithive_daily_focus_v1';

  Future<String?> loadDailyFocus(String dateKey) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dailyFocusKey);
    if (raw == null) return null;
    final saved = jsonDecode(raw) as Map<String, dynamic>;
    if (saved['dateKey'] != dateKey) return null;
    return saved['habitId'] as String?;
  }

  Future<void> saveDailyFocus({
    required String dateKey,
    required String? habitId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (habitId == null) {
      await prefs.remove(_dailyFocusKey);
      return;
    }
    await prefs.setString(
      _dailyFocusKey,
      jsonEncode({'dateKey': dateKey, 'habitId': habitId}),
    );
  }

  Future<List<Habit>> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_habitsKey);
    if (raw == null) {
      final seeded = SeedData.initialHabits();
      await saveHabits(seeded);
      return seeded;
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Habit.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _habitsKey,
      jsonEncode(habits.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<CheckIn>> loadCheckIns() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_checkInsKey);
    if (raw == null) {
      final seeded = SeedData.initialCheckIns();
      await saveCheckIns(seeded);
      return seeded;
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => CheckIn.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveCheckIns(List<CheckIn> checkIns) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _checkInsKey,
      jsonEncode(checkIns.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<Hive>> loadHives() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_hivesKey);
    if (raw == null) {
      final seeded = SeedData.initialHives();
      await saveHives(seeded);
      return seeded;
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Hive.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveHives(List<Hive> hives) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _hivesKey,
      jsonEncode(hives.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<Nudge>> loadNudges() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_nudgesKey);
    if (raw == null) {
      final seeded = SeedData.initialNudges();
      await saveNudges(seeded);
      return seeded;
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Nudge.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveNudges(List<Nudge> nudges) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _nudgesKey,
      jsonEncode(nudges.map((e) => e.toJson()).toList()),
    );
  }

  Future<List<HivePost>> loadHivePosts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_hivePostsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => HivePost.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveHivePosts(List<HivePost> posts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _hivePostsKey,
      jsonEncode(posts.map((post) => post.toJson()).toList()),
    );
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_habitsKey);
    await prefs.remove(_checkInsKey);
    await prefs.remove(_hivesKey);
    await prefs.remove(_nudgesKey);
    await prefs.remove(_hivePostsKey);
    await prefs.remove(_dailyFocusKey);
  }
}
