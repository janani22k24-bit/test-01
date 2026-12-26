import 'package:flutter/material.dart';
import 'community_screen.dart';
import '../state/habit_hive_controller.dart';
import '../widgets/streak_badge.dart';
import 'hive_detail_screen.dart';

class HivesScreen extends StatelessWidget {
  const HivesScreen({
    super.key,
    required this.controller,
    required this.userName,
  });

  final HabitHiveController controller;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accountability Hives'),
        actions: [
          IconButton(
            tooltip: 'Hive activity feed',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CommunityScreen(
                  controller: controller,
                  userName: userName,
                ),
              ),
            ),
            icon: const Icon(Icons.forum_outlined),
          ),
          TextButton.icon(
            onPressed: () => _showJoinHiveDialog(context),
            icon: const Icon(Icons.login),
            label: const Text('Join'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: scheme.secondaryContainer,
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.emoji_events,
                          color: scheme.onSecondaryContainer),
                      const SizedBox(width: 8),
                      Text(
                        'Weekly Hive Challenge',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: scheme.onSecondaryContainer,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '7-Day Consistency Sprint · 5/7 days completed by your hives',
                    style: TextStyle(color: scheme.onSecondaryContainer),
                  ),
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(value: 5 / 7),
                ],
              ),
            ),
          ),
          ...controller.hives.map(
            (hive) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(Icons.hive, color: scheme.onPrimaryContainer),
                ),
                title: Text(
                  hive.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${hive.members.length} members · ${hive.category}\n${hive.description}',
                  ),
                ),
                trailing: StreakBadge(days: hive.sharedStreak),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HiveDetailScreen(
                        hiveId: hive.id,
                        controller: controller,
                        userName: userName,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateHiveDialog(context),
        icon: const Icon(Icons.group_add),
        label: const Text('New Hive'),
      ),
    );
  }

  void _showCreateHiveDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Accountability Hive'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Hive Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                controller.createHive(
                  name: nameCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  category: 'Productivity',
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showJoinHiveDialog(BuildContext context) {
    final codeCtrl = TextEditingController();
    const publicCodes = [
      ('STUDY-101', 'Study Sprint · Learning'),
      ('YOGA-EVE', 'Evening Yoga · Wellness'),
      ('WATER-8X', 'Hydration Squad · Health'),
    ];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Join a Hive'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Invite Code (e.g. RISE-2026)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Or tap a public Hive to join:',
                style: Theme.of(ctx).textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              ...publicCodes.map(
                (item) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.hive_outlined),
                  title: Text(item.$2),
                  subtitle: Text('Code: ${item.$1}'),
                  onTap: () async {
                    await controller.joinHiveByCode(item.$1);
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Joined ${item.$2}!')),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await controller.joinHiveByCode(codeCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted && ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Joined Hive!')),
                );
              }
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }
}
