import 'package:flutter/material.dart';
import '../state/habit_hive_controller.dart';
import '../widgets/hive_member_row.dart';
import '../widgets/streak_badge.dart';

class HiveDetailScreen extends StatelessWidget {
  const HiveDetailScreen({
    super.key,
    required this.hiveId,
    required this.controller,
  });

  final String hiveId;
  final HabitHiveController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hive = controller.hives.firstWhere((h) => h.id == hiveId);
        final hiveNudges =
            controller.nudges.where((n) => n.hiveId == hiveId).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(hive.name),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(child: StreakBadge(days: hive.sharedStreak)),
              ),
            ],
          ),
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
                        hive.description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Invite Code: ${hive.inviteCode}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Members',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...hive.members.map(
                (member) => HiveMemberRow(
                  member: member,
                  onNudge: () async {
                    await controller.sendNudge(
                      hiveId: hive.id,
                      member: member,
                      message:
                          'Your Hive is cheering you on! A small step today keeps your streak alive.',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gentle nudge sent to ${member.name}')),
                      );
                    }
                  },
                ),
              ),
              if (hiveNudges.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Recent Nudges',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...hiveNudges.take(5).map(
                      (n) => ListTile(
                        leading: const Icon(Icons.favorite_outline),
                        title: Text('To ${n.toMemberName}'),
                        subtitle: Text(n.message),
                      ),
                    ),
              ],
            ],
          ),
        );
      },
    );
  }
}
