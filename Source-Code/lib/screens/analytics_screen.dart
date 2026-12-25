import 'package:flutter/material.dart';
import '../state/habit_hive_controller.dart';
import '../widgets/monthly_heatmap.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key, required this.controller});

  final HabitHiveController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final habits = controller.habits;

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
            final sticking = pct >= 60;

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
