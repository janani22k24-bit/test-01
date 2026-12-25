import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../models/hive.dart';

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({
    super.key,
    required this.hives,
    required this.onSubmit,
    this.existingHabit,
  });

  final List<Hive> hives;
  final Habit? existingHabit;
  final void Function({
    required String title,
    required String description,
    required String category,
    required String hiveId,
    required int targetDaysPerWeek,
  }) onSubmit;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _category = 'Productivity';
  late String _hiveId;
  int _targetDays = 5;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingHabit;
    if (existing != null) {
      _titleController.text = existing.title;
      _descController.text = existing.description;
      _category = existing.category;
      _hiveId = existing.hiveId;
      _targetDays = existing.targetDaysPerWeek;
    } else {
      _hiveId = widget.hives.isNotEmpty ? widget.hives.first.id : 'hive_morning';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existingHabit == null ? 'New Habit' : 'Edit Habit',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Habit Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a habit name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  'Productivity',
                  'Fitness',
                  'Reading',
                  'Hydration',
                  'Mindfulness',
                ]
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? 'Productivity'),
              ),
              const SizedBox(height: 12),
              if (widget.hives.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _hiveId,
                  decoration: const InputDecoration(
                    labelText: 'Accountability Hive',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.hives
                      .map((h) => DropdownMenuItem(value: h.id, child: Text(h.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _hiveId = v ?? _hiveId),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Target days/week:'),
                  Expanded(
                    child: Slider(
                      value: _targetDays.toDouble(),
                      min: 1,
                      max: 7,
                      divisions: 6,
                      label: '$_targetDays days',
                      onChanged: (v) => setState(() => _targetDays = v.round()),
                    ),
                  ),
                  Text('$_targetDays'),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    widget.onSubmit(
                      title: _titleController.text.trim(),
                      description: _descController.text.trim(),
                      category: _category,
                      hiveId: _hiveId,
                      targetDaysPerWeek: _targetDays,
                    );
                    Navigator.pop(context);
                  }
                },
                child: Text(
                  widget.existingHabit == null ? 'Create Habit' : 'Save Changes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
