import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/profile_settings.dart';
import '../state/habit_hive_controller.dart';
import '../services/profile_settings_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onThemeChanged,
    required this.selectedColor,
    required this.onColorChanged,
    required this.userName,
    required this.onUserNameChanged,
    required this.onLogout,
  });

  final HabitHiveController controller;
  final ValueChanged<bool> onThemeChanged;
  final Color selectedColor;
  final ValueChanged<Color> onColorChanged;
  final String userName;
  final ValueChanged<String> onUserNameChanged;
  final VoidCallback onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _gentleNudgesEnabled = true;
  bool _dailyRemindersEnabled = true;
  bool _weeklySummaryEnabled = true;
  bool _privateProfile = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 30);
  int _monthlyGoalPercent = 70;
  final _settingsService = ProfileSettingsService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsService.load();
    if (!mounted) return;
    setState(() {
      _dailyRemindersEnabled = settings.dailyRemindersEnabled;
      _gentleNudgesEnabled = settings.gentleNudgesEnabled;
      _weeklySummaryEnabled = settings.weeklySummaryEnabled;
      _privateProfile = settings.privateProfile;
      _monthlyGoalPercent = settings.monthlyGoalPercent;
      _reminderTime = TimeOfDay(
        hour: settings.reminderMinutes ~/ 60,
        minute: settings.reminderMinutes % 60,
      );
    });
  }

  Future<void> _saveSettings() => _settingsService.save(
        ProfileSettings(
          dailyRemindersEnabled: _dailyRemindersEnabled,
          gentleNudgesEnabled: _gentleNudgesEnabled,
          weeklySummaryEnabled: _weeklySummaryEnabled,
          privateProfile: _privateProfile,
          reminderMinutes: _reminderTime.hour * 60 + _reminderTime.minute,
          monthlyGoalPercent: _monthlyGoalPercent,
        ),
      );

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
      await _saveSettings();
    }
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2);
    final initials = parts.map((part) => part[0].toUpperCase()).join();
    return initials.isEmpty ? 'ME' : initials;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final totalCheckIns = widget.controller.checkIns.length;
    final totalHabits = widget.controller.habits.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      _initials(widget.userName),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.userName,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$totalHabits habits · $totalCheckIns total check-ins',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit personal details',
                    onPressed: _editName,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _ProfileStat(
                      label: 'Current streak',
                      value: '${_bestCurrentStreak()} days',
                    ),
                  ),
                  Expanded(
                    child: _ProfileStat(
                      label: 'Longest streak',
                      value: '${_bestLongestStreak()} days',
                    ),
                  ),
                  Expanded(
                    child: _ProfileStat(
                      label: 'Hives',
                      value: '${widget.controller.hives.length}',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Appearance',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark Mode'),
            subtitle: const Text('Switch between light and dark theme'),
            value: isDark,
            onChanged: widget.onThemeChanged,
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Theme Color'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 10,
                children: [
                  const Color(0xFF21865B), // Forest Green
                  const Color(0xFF7C3AED), // Soft Purple
                  const Color(0xFF2563EB), // Ocean Blue
                  const Color(0xFFD97706), // Warm Amber
                  const Color(0xFFE11D48), // Rose
                ].map((c) {
                  final selected =
                      widget.selectedColor.toARGB32() == c.toARGB32();
                  return GestureDetector(
                    onTap: () => widget.onColorChanged(c),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: c,
                      child: selected
                          ? const Icon(Icons.check,
                              size: 16, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(),
          Text(
            'Notifications & Accountability',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text('Daily Habit Reminders'),
            subtitle: Text('Remind me at ${_reminderTime.format(context)}'),
            value: _dailyRemindersEnabled,
            onChanged: (v) async {
              setState(() => _dailyRemindersEnabled = v);
              await _saveSettings();
            },
          ),
          if (_dailyRemindersEnabled)
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Reminder Time'),
              trailing: Text(_reminderTime.format(context)),
              onTap: _pickReminderTime,
            ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'These are saved reminder preferences. This offline demo does not schedule operating-system notifications.',
              style: TextStyle(fontSize: 12),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.favorite_outline),
            title: const Text('Gentle Hive Nudges'),
            subtitle: const Text('Allow group members to send encouragement'),
            value: _gentleNudgesEnabled,
            onChanged: (v) async {
              setState(() => _gentleNudgesEnabled = v);
              await _saveSettings();
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.insights_outlined),
            title: const Text('Weekly Progress Summary'),
            subtitle: const Text('Receive weekly consistency recap'),
            value: _weeklySummaryEnabled,
            onChanged: (v) async {
              setState(() => _weeklySummaryEnabled = v);
              await _saveSettings();
            },
          ),
          const Divider(),
          Text(
            'Data',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.lock_outline),
            title: const Text('Private profile'),
            subtitle: const Text('Keep profile details private on this device'),
            value: _privateProfile,
            onChanged: (value) async {
              setState(() => _privateProfile = value);
              await _saveSettings();
            },
          ),
          ListTile(
            leading: const Icon(Icons.password_outlined),
            title: const Text('Change Password'),
            subtitle: const Text('Requires a connected authentication service'),
            onTap: _showAuthUnavailable,
          ),
          ListTile(
            leading: const Icon(Icons.ios_share_outlined),
            title: const Text('Export my data'),
            subtitle:
                const Text('Copy your local habits and check-ins as JSON'),
            onTap: _exportData,
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Reset Demo Data'),
            subtitle:
                const Text('Restore initial hives, habits, and check-ins'),
            onTap: () async {
              await widget.controller.resetDemoData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Demo data restored')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Log Out'),
            onTap: _confirmLogout,
          ),
        ],
      ),
    );
  }

  int _bestCurrentStreak() => widget.controller.habits.fold<int>(
        0,
        (best, habit) {
          final streak = widget.controller.currentStreak(habit.id);
          return streak > best ? streak : best;
        },
      );

  int _bestLongestStreak() => widget.controller.habits.fold<int>(
        0,
        (best, habit) {
          final streak = widget.controller.longestStreak(habit.id);
          return streak > best ? streak : best;
        },
      );

  Future<void> _editName() async {
    final nameController = TextEditingController(text: widget.userName);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit personal details'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Display name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, nameController.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameController.dispose();
    if (name != null && name.isNotEmpty) widget.onUserNameChanged(name);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Return to the local demo sign-in screen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) widget.onLogout();
  }

  Future<void> _showAuthUnavailable() => showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Authentication unavailable'),
          content: const Text(
            'Password changes are not available until a secure authentication service is connected.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );

  Future<void> _exportData() async {
    final data = {
      'habits':
          widget.controller.habits.map((habit) => habit.toJson()).toList(),
      'checkIns': widget.controller.checkIns
          .map((checkIn) => checkIn.toJson())
          .toList(),
      'hives': widget.controller.hives.map((hive) => hive.toJson()).toList(),
    };
    await Clipboard.setData(
        ClipboardData(text: const JsonEncoder.withIndent('  ').convert(data)));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your data was copied to the clipboard')),
      );
    }
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: Theme.of(context).textTheme.titleMedium),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
}
