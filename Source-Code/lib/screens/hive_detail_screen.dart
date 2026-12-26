import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/habit_hive_controller.dart';
import '../widgets/hive_member_row.dart';
import '../widgets/streak_badge.dart';
import 'community_screen.dart';

class HiveDetailScreen extends StatelessWidget {
  const HiveDetailScreen({
    super.key,
    required this.hiveId,
    required this.controller,
    this.userName = 'You',
  });

  final String hiveId;
  final HabitHiveController controller;
  final String userName;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final matchingHives =
            controller.hives.where((hive) => hive.id == hiveId);
        if (matchingHives.isEmpty) return const SizedBox.shrink();
        final hive = matchingHives.first;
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
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'share') {
                    await Clipboard.setData(
                      ClipboardData(text: hive.inviteCode),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invite code copied')),
                      );
                    }
                  } else if (value == 'activity') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CommunityScreen(
                          controller: controller,
                          userName: userName,
                          initialHiveId: hive.id,
                        ),
                      ),
                    );
                  } else if (value == 'progress') {
                    final checkedIn = hive.members
                        .where((member) => member.checkedInToday)
                        .length;
                    final summary =
                        '${hive.name}: $checkedIn of ${hive.members.length} members checked in today, '
                        '${(controller.hiveCompletionRate(hive) * 100).round()}% group progress, '
                        '${hive.sharedStreak}-day shared streak.';
                    await Clipboard.setData(ClipboardData(text: summary));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Hive progress copied to clipboard'),
                        ),
                      );
                    }
                  } else if (value == 'leave') {
                    await _confirmLeave(context, hive.id, hive.name);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: 'share', child: Text('Copy invite code')),
                  PopupMenuItem(
                      value: 'activity', child: Text('Open activity')),
                  PopupMenuItem(
                      value: 'progress', child: Text('Copy progress')),
                  PopupMenuItem(value: 'leave', child: Text('Leave Hive')),
                ],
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
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      "Today's group check-ins",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  Text(
                                    '${(controller.hiveCompletionRate(hive) * 100).round()}%',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(
                                value: controller.hiveCompletionRate(hive),
                              ),
                            ],
                          ),
                        ),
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
                        SnackBar(
                            content:
                                Text('Gentle nudge sent to ${member.name}')),
                      );
                    }
                  },
                  onRemove: () => _confirmRemoveMember(
                    context,
                    hive.id,
                    member.id,
                    member.name,
                  ),
                ),
              ),
              ...controller.hivePosts
                  .where((post) => post.hiveId == hive.id)
                  .take(5)
                  .map(
                    (post) => ListTile(
                      leading: Icon(post.type == 'announcement'
                          ? Icons.campaign_outlined
                          : Icons.forum_outlined),
                      title: Text(post.authorName),
                      subtitle: Text(post.message),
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

  Future<void> _confirmRemoveMember(
    BuildContext context,
    String hiveId,
    String memberId,
    String memberName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Hive member?'),
        content: Text('Remove $memberName from this Hive?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.removeHiveMember(hiveId: hiveId, memberId: memberId);
    }
  }

  Future<void> _confirmLeave(
    BuildContext context,
    String hiveId,
    String hiveName,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave Hive?'),
        content: Text('You will leave $hiveName on this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.leaveHive(hiveId);
      if (context.mounted) Navigator.pop(context);
    }
  }
}
