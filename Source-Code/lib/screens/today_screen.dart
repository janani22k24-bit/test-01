import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../state/habit_hive_controller.dart';
import 'history_screen.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_form_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.controller,
    required this.onOpenSettings,
    required this.userName,
  });

  final HabitHiveController controller;
  final VoidCallback onOpenSettings;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final habits = controller.habits.where((h) => !h.isArchived).toList();
    final completedCount =
        habits.where((h) => controller.isCompletedToday(h.id)).length;
    final progress = habits.isEmpty ? 0.0 : completedCount / habits.length;
    final focusedHabits = habits
        .where((habit) => habit.id == controller.dailyFocusHabitId)
        .toList();
    final focusedHabit = focusedHabits.isEmpty ? null : focusedHabits.first;

    final unreadCount = controller.nudges.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HabitHive · Today'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => _showNotificationsSheet(context),
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Calendar & history',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HistoryScreen(controller: controller),
              ),
            ),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: scheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 7,
                            backgroundColor: scheme.onPrimaryContainer
                                .withValues(alpha: 0.15),
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome back, $userName',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$completedCount of ${habits.length} completed',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: scheme.onPrimaryContainer,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${habits.length - completedCount} pending · ${(progress * 100).round()}% daily progress',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: scheme.onPrimaryContainer),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  color: scheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.center_focus_strong,
                          color: scheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Focus',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: scheme.onSecondaryContainer,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                focusedHabit?.title ??
                                    'Choose one habit to prioritize today',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: scheme.onSecondaryContainer,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (focusedHabit != null)
                          Checkbox(
                            value: controller.isCompletedToday(focusedHabit.id),
                            onChanged: (_) =>
                                controller.toggleTodayCheckIn(focusedHabit.id),
                          ),
                        IconButton(
                          tooltip: focusedHabit == null
                              ? 'Choose daily focus'
                              : 'Change daily focus',
                          onPressed: () => _chooseDailyFocus(context, habits),
                          icon: Icon(
                            focusedHabit == null
                                ? Icons.add_circle_outline
                                : Icons.edit_outlined,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(
                                '${habits.length - completedCount}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const Text('Pending', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(
                                '${controller.hives.length}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const Text('Hives', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(
                                '${(progress * 100).round()}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const Text('Today', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Your Habits',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                if (habits.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('No habits yet. Tap + to create one!'),
                    ),
                  )
                else
                  ...habits.map(
                    (habit) => HabitCard(
                      habit: habit,
                      completedToday: controller.isCompletedToday(habit.id),
                      streakDays: controller.currentStreak(habit.id),
                      onToggle: () => controller.toggleTodayCheckIn(habit.id),
                      onEdit: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => HabitFormSheet(
                            hives: controller.hives,
                            existingHabit: habit,
                            onSubmit: ({
                              required title,
                              required description,
                              required category,
                              required hiveId,
                              required targetDaysPerWeek,
                              required reminderEnabled,
                              required reminderMinutes,
                            }) {
                              controller.updateHabit(
                                habitId: habit.id,
                                title: title,
                                description: description,
                                category: category,
                                hiveId: hiveId,
                                targetDaysPerWeek: targetDaysPerWeek,
                                reminderEnabled: reminderEnabled,
                                reminderMinutes: reminderMinutes,
                              );
                            },
                          ),
                        );
                      },
                      onPause: () => controller.togglePauseHabit(habit.id),
                      onDelete: () => controller.deleteHabit(habit.id),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => HabitFormSheet(
              hives: controller.hives,
              onSubmit: ({
                required title,
                required description,
                required category,
                required hiveId,
                required targetDaysPerWeek,
                required reminderEnabled,
                required reminderMinutes,
              }) {
                controller.addHabit(
                  title: title,
                  description: description,
                  category: category,
                  hiveId: hiveId,
                  targetDaysPerWeek: targetDaysPerWeek,
                  reminderEnabled: reminderEnabled,
                  reminderMinutes: reminderMinutes,
                );
              },
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),
    );
  }

  void _chooseDailyFocus(BuildContext context, List<Habit> habits) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                "Choose today's focus",
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
            ...habits.map(
              (habit) => ListTile(
                leading: const Icon(Icons.track_changes_outlined),
                title: Text(habit.title),
                selected: habit.id == controller.dailyFocusHabitId,
                onTap: () async {
                  await controller.setDailyFocusHabit(habit.id);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
              ),
            ),
            if (controller.dailyFocusHabitId != null)
              ListTile(
                leading: const Icon(Icons.clear),
                title: const Text("Clear today's focus"),
                onTap: () async {
                  await controller.setDailyFocusHabit(null);
                  if (sheetContext.mounted) Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Notifications & Nudges',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    controller.markAllNudgesRead();
                    Navigator.pop(ctx);
                  },
                  child: const Text('Mark all read'),
                ),
              ],
            ),
            const Divider(),
            if (controller.nudges.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No notifications yet.')),
              )
            else
              ...controller.nudges.take(6).map(
                    (n) => ListTile(
                      leading: Icon(
                        n.isRead
                            ? Icons.notifications_none
                            : Icons.notifications_active,
                      ),
                      title: Text('To ${n.toMemberName}'),
                      subtitle: Text(n.message),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
