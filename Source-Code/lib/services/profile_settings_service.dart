import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/profile_settings.dart';

class ProfileSettingsService {
  static const _settingsKey = 'habithive_profile_settings_v1';

  Future<ProfileSettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_settingsKey);
    if (raw == null) return const ProfileSettings();
    return ProfileSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(ProfileSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<void> saveMonthlyGoal(int percentage) async {
    final current = await load();
    await save(current.copyWith(monthlyGoalPercent: percentage));
  }
}
