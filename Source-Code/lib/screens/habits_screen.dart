import 'package:flutter/material.dart';
import '../state/habit_hive_controller.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_form_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.controller});

  final HabitHiveController controller;

  @override
  Widget build(BuildContext context) {
    final active = controller.habits.where((h) => !h.isArchived).toList();
    final paused = controller.habits.where((h) => h.isArchived).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Habits')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Active Habits (${active.length})',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...active.map(
            (habit) => HabitCard(
              habit: habit,
              completedToday: controller.isCompletedToday(habit.id),
              streakDays: controller.currentStreak(habit.id),
              onToggle: () => controller.toggleTodayCheckIn(habit.id),
              onEdit: () => _openForm(context, habit),
              onPause: () => controller.togglePauseHabit(habit.id),
              onDelete: () => controller.deleteHabit(habit.id),
            ),
          ),
          if (paused.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Paused Habits (${paused.length})',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...paused.map(
              (habit) => Card(
                child: ListTile(
                  title: Text(habit.title),
                  subtitle: Text('${habit.category} · Paused'),
                  trailing: TextButton(
                    onPressed: () => controller.togglePauseHabit(habit.id),
                    child: const Text('Restart'),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),
    );
  }

  void _openForm(BuildContext context, dynamic existing) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => HabitFormSheet(
        hives: controller.hives,
        existingHabit: existing,
        onSubmit: ({
          required title,
          required description,
          required category,
          required hiveId,
          required targetDaysPerWeek,
          required reminderEnabled,
          required reminderMinutes,
        }) {
          if (existing == null) {
            controller.addHabit(
              title: title,
              description: description,
              category: category,
              hiveId: hiveId,
              targetDaysPerWeek: targetDaysPerWeek,
              reminderEnabled: reminderEnabled,
              reminderMinutes: reminderMinutes,
            );
          } else {
            controller.updateHabit(
              habitId: existing.id,
              title: title,
              description: description,
              category: category,
              hiveId: hiveId,
              targetDaysPerWeek: targetDaysPerWeek,
              reminderEnabled: reminderEnabled,
              reminderMinutes: reminderMinutes,
            );
          }
        },
      ),
    );
  }
}
