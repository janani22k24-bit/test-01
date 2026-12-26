import 'package:flutter/material.dart';
import '../models/hive.dart';
import 'streak_badge.dart';

class HiveMemberRow extends StatelessWidget {
  const HiveMemberRow({
    super.key,
    required this.member,
    this.onNudge,
    this.onRemove,
  });

  final HiveMember member;
  final VoidCallback? onNudge;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final recentlyNudged = member.lastNudgedAt != null &&
        DateTime.now().difference(member.lastNudgedAt!) <
            const Duration(hours: 24);
    final canNudge =
        !member.isCurrentUser && !member.checkedInToday && !recentlyNudged;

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
        member.checkedInToday
            ? 'Checked in today'
            : recentlyNudged
                ? 'Pending · recently nudged'
                : 'Pending today',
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
          if (!member.isCurrentUser && onRemove != null)
            IconButton(
              tooltip: 'Remove member',
              onPressed: onRemove,
              icon: const Icon(Icons.person_remove_outlined),
            ),
        ],
      ),
    );
  }
}
