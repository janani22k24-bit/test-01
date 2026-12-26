import 'package:flutter/material.dart';
import '../services/profile_settings_service.dart';
import '../state/habit_hive_controller.dart';
import '../widgets/monthly_heatmap.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, required this.controller});

  final HabitHiveController controller;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _settingsService = ProfileSettingsService();
  int _monthlyGoalPercent = 70;

  @override
  void initState() {
    super.initState();
    _loadMonthlyGoal();
  }

  Future<void> _loadMonthlyGoal() async {
    final settings = await _settingsService.load();
    if (mounted) {
      setState(() => _monthlyGoalPercent = settings.monthlyGoalPercent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final scheme = Theme.of(context).colorScheme;
    final habits = controller.habits;
    final bestStreak = habits.fold<int>(
      0,
      (best, habit) {
        final longest = controller.longestStreak(habit.id);
        return longest > best ? longest : best;
      },
    );
    final stickingCount = habits
        .where((habit) =>
            controller.monthlyCompletionRate(habit.id) * 100 >=
            _monthlyGoalPercent)
        .length;
    final missedCount = habits.length - stickingCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Report',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: controller.weeklyCompletionRate(),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(controller.weeklyCompletionRate() * 100).round()}% of weekly habit targets completed',
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(label: Text('$stickingCount habits sticking')),
                      Chip(label: Text('$missedCount need attention')),
                      Chip(label: Text('$bestStreak longest streak')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Monthly Goal',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text('Target $_monthlyGoalPercent% completion per habit'),
                  Slider(
                    value: _monthlyGoalPercent.toDouble(),
                    min: 25,
                    max: 100,
                    divisions: 15,
                    label: '$_monthlyGoalPercent%',
                    onChanged: (value) =>
                        setState(() => _monthlyGoalPercent = value.round()),
                    onChangeEnd: (value) =>
                        _settingsService.saveMonthlyGoal(value.round()),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '30-Day Consistency Heatmap',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  MonthlyHeatmap(checkIns: controller.checkIns),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Achievement Badges',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: Icon(
                          bestStreak >= 7
                              ? Icons.local_fire_department
                              : Icons.lock_outline,
                          size: 18,
                        ),
                        label: Text(bestStreak >= 7
                            ? '7-Day Streak unlocked'
                            : '7-Day Streak · $bestStreak/7'),
                        backgroundColor: bestStreak >= 7
                            ? scheme.secondaryContainer
                            : scheme.surfaceContainerHighest,
                      ),
                      Chip(
                        avatar: Icon(
                          bestStreak >= 30
                              ? Icons.workspace_premium
                              : Icons.lock_outline,
                          size: 18,
                        ),
                        label: Text(bestStreak >= 30
                            ? '30-Day Streak unlocked'
                            : '30-Day Streak · $bestStreak/30'),
                        backgroundColor: scheme.secondaryContainer,
                      ),
                      Chip(
                        avatar: const Icon(Icons.hive, size: 18),
                        label: Text('${controller.hives.length} Active Hives'),
                        backgroundColor: scheme.primaryContainer,
                      ),
                      Chip(
                        avatar: const Icon(Icons.check_circle, size: 18),
                        label: Text('${controller.checkIns.length} Check-ins'),
                        backgroundColor: scheme.tertiaryContainer,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Hive Performance Today',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...controller.hives.map((hive) {
            final rate = controller.hiveCompletionRate(hive);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(hive.name)),
                        Text('${(rate * 100).round()}%'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: rate),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          Text(
            'Habit Breakdown (Sticking vs. Needs Redesign)',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...habits.map((habit) {
            final rate = controller.monthlyCompletionRate(habit.id);
            final pct = (rate * 100).round();
            final sticking = pct >= _monthlyGoalPercent;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          habit.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Chip(
                          label: Text(sticking ? 'Sticking' : 'Needs Redesign'),
                          backgroundColor: sticking
                              ? scheme.primaryContainer
                              : scheme.errorContainer,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: rate),
                    const SizedBox(height: 4),
                    Text('$pct% completed over last 30 days'),
                    if (controller.longestStreak(habit.id) == 0)
                      const Text('No completed days recorded yet.'),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
