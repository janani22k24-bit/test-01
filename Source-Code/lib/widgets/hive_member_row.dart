import 'package:flutter/material.dart';
import '../models/hive.dart';
import 'streak_badge.dart';

class HiveMemberRow extends StatelessWidget {
  const HiveMemberRow({
    super.key,
    required this.member,
    this.onNudge,
  });

  final HiveMember member;
  final VoidCallback? onNudge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canNudge = !member.isCurrentUser && !member.checkedInToday;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: member.checkedInToday
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        child: Text(
          member.avatarInitials,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: member.checkedInToday
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      title: Text(member.name),
      subtitle: Text(
        member.checkedInToday ? 'Checked in today' : 'Pending today',
        style: TextStyle(
          color: member.checkedInToday ? scheme.primary : scheme.error,
          fontSize: 12,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreakBadge(days: member.streakDays),
          if (canNudge && onNudge != null) ...[
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              onPressed: onNudge,
              icon: const Icon(Icons.notifications_active_outlined, size: 16),
              label: const Text('Nudge'),
            ),
          ],
        ],
      ),
    );
  }
}
