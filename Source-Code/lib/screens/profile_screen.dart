import 'package:flutter/material.dart';
import '../state/habit_hive_controller.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    required this.onThemeChanged,
    required this.selectedColor,
    required this.onColorChanged,
    required this.userName,
  });

  final HabitHiveController controller;
  final ValueChanged<bool> onThemeChanged;
  final Color selectedColor;
  final ValueChanged<Color> onColorChanged;
  final String userName;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _gentleNudgesEnabled = true;
  bool _dailyRemindersEnabled = true;
  bool _weeklySummaryEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 30);

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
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
                      'ME',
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
                  final selected = widget.selectedColor.toARGB32() == c.toARGB32();
                  return GestureDetector(
                    onTap: () => widget.onColorChanged(c),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: c,
                      child: selected
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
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
            onChanged: (v) => setState(() => _dailyRemindersEnabled = v),
          ),
          if (_dailyRemindersEnabled)
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Reminder Time'),
              trailing: Text(_reminderTime.format(context)),
              onTap: _pickReminderTime,
            ),
          SwitchListTile(
            secondary: const Icon(Icons.favorite_outline),
            title: const Text('Gentle Hive Nudges'),
            subtitle: const Text('Allow group members to send encouragement'),
            value: _gentleNudgesEnabled,
            onChanged: (v) => setState(() => _gentleNudgesEnabled = v),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.insights_outlined),
            title: const Text('Weekly Progress Summary'),
            subtitle: const Text('Receive weekly consistency recap'),
            value: _weeklySummaryEnabled,
            onChanged: (v) => setState(() => _weeklySummaryEnabled = v),
          ),
          const Divider(),
          Text(
            'Data',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Reset Demo Data'),
            subtitle: const Text('Restore initial hives, habits, and check-ins'),
            onTap: () async {
              await widget.controller.resetDemoData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Demo data restored')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
