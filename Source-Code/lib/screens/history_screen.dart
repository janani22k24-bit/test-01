import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../state/habit_hive_controller.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.controller});

  final HabitHiveController controller;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final firstDay = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = firstDay.weekday - 1;
    final dateKey = _dateKey(_selectedDate);
    final completedIds = controller.checkIns
        .where((checkIn) => checkIn.dateKey == dateKey && checkIn.completed)
        .map((checkIn) => checkIn.habitId)
        .toSet();
    final habits = controller.habits
        .where((habit) => completedIds.contains(habit.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar & Check-in History')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous month',
                        onPressed: () => setState(() {
                          _month = DateTime(_month.year, _month.month - 1);
                          _selectedDate = _month;
                        }),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          '${_monthName(_month.month)} ${_month.year}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        onPressed: () => setState(() {
                          _month = DateTime(_month.year, _month.month + 1);
                          _selectedDate = _month;
                        }),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                        .map((day) => SizedBox(
                              width: 36,
                              child: Center(child: Text(day)),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: offset + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < offset) return const SizedBox.shrink();
                      final day = index - offset + 1;
                      final date = DateTime(_month.year, _month.month, day);
                      final key = _dateKey(date);
                      final didCheckIn = controller.checkIns.any(
                        (checkIn) =>
                            checkIn.dateKey == key && checkIn.completed,
                      );
                      final selected = _dateKey(_selectedDate) == key;
                      return InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => setState(() => _selectedDate = date),
                        child: CircleAvatar(
                          backgroundColor: selected
                              ? Theme.of(context).colorScheme.primary
                              : didCheckIn
                                  ? Theme.of(context)
                                      .colorScheme
                                      .primaryContainer
                                  : Colors.transparent,
                          foregroundColor: selected
                              ? Theme.of(context).colorScheme.onPrimary
                              : null,
                          child: Text('$day'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.circle, size: 12),
                      SizedBox(width: 6),
                      Text('One or more habits completed'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Activity on ${_dateKey(_selectedDate)}',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (habits.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No completed habits recorded for this day.'),
              ),
            )
          else
            ...habits.map((habit) => _CompletedHabitTile(habit: habit)),
        ],
      ),
    );
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _monthName(int month) => const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ][month - 1];
}

class _CompletedHabitTile extends StatelessWidget {
  const _CompletedHabitTile({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: const Icon(Icons.check_circle),
          title: Text(habit.title),
          subtitle: Text(habit.category),
        ),
      );
}
