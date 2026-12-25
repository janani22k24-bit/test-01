import 'package:flutter/material.dart';
import '../models/checkin.dart';
import '../services/seed_data.dart';

class MonthlyHeatmap extends StatelessWidget {
  const MonthlyHeatmap({super.key, required this.checkIns});

  final List<CheckIn> checkIns;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: List.generate(30, (index) {
        final day = now.subtract(Duration(days: 29 - index));
        final key = SeedData.dateKey(day);
        final count = checkIns.where((c) => c.dateKey == key && c.completed).length;

        Color cellColor;
        if (count == 0) {
          cellColor = scheme.surfaceContainerHighest;
        } else if (count == 1) {
          cellColor = scheme.primary.withValues(alpha: 0.4);
        } else {
          cellColor = scheme.primary;
        }

        return Tooltip(
          message: '$key: $count check-ins',
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: cellColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        );
      }),
    );
  }
}
