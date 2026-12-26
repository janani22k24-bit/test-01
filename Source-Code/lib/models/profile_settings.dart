class ProfileSettings {
  const ProfileSettings({
    this.dailyRemindersEnabled = true,
    this.gentleNudgesEnabled = true,
    this.weeklySummaryEnabled = true,
    this.privateProfile = false,
    this.reminderMinutes = 510,
    this.monthlyGoalPercent = 70,
  });

  final bool dailyRemindersEnabled;
  final bool gentleNudgesEnabled;
  final bool weeklySummaryEnabled;
  final bool privateProfile;
  final int reminderMinutes;
  final int monthlyGoalPercent;

  ProfileSettings copyWith({int? monthlyGoalPercent}) => ProfileSettings(
        dailyRemindersEnabled: dailyRemindersEnabled,
        gentleNudgesEnabled: gentleNudgesEnabled,
        weeklySummaryEnabled: weeklySummaryEnabled,
        privateProfile: privateProfile,
        reminderMinutes: reminderMinutes,
        monthlyGoalPercent: monthlyGoalPercent ?? this.monthlyGoalPercent,
      );

  Map<String, dynamic> toJson() => {
        'dailyRemindersEnabled': dailyRemindersEnabled,
        'gentleNudgesEnabled': gentleNudgesEnabled,
        'weeklySummaryEnabled': weeklySummaryEnabled,
        'privateProfile': privateProfile,
        'reminderMinutes': reminderMinutes,
        'monthlyGoalPercent': monthlyGoalPercent,
      };

  factory ProfileSettings.fromJson(Map<String, dynamic> json) =>
      ProfileSettings(
        dailyRemindersEnabled: json['dailyRemindersEnabled'] as bool? ?? true,
        gentleNudgesEnabled: json['gentleNudgesEnabled'] as bool? ?? true,
        weeklySummaryEnabled: json['weeklySummaryEnabled'] as bool? ?? true,
        privateProfile: json['privateProfile'] as bool? ?? false,
        reminderMinutes: json['reminderMinutes'] as int? ?? 510,
        monthlyGoalPercent: json['monthlyGoalPercent'] as int? ?? 70,
      );
}
