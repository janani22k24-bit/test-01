import 'package:flutter/material.dart';
import '../models/hive_post.dart';
import '../state/habit_hive_controller.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({
    super.key,
    required this.controller,
    required this.userName,
    this.initialHiveId,
  });

  final HabitHiveController controller;
  final String userName;
  final String? initialHiveId;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String? _selectedHiveId;

  @override
  void initState() {
    super.initState();
    _selectedHiveId = widget.initialHiveId;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final hives = widget.controller.hives;
        if (_selectedHiveId != null &&
            !hives.any((hive) => hive.id == _selectedHiveId)) {
          _selectedHiveId = null;
        }
        final posts = widget.controller.hivePosts
            .where((post) =>
                _selectedHiveId == null || post.hiveId == _selectedHiveId)
            .toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Hive Community')),
          body: hives.isEmpty
              ? const Center(
                  child: Text('Create or join a Hive to see its feed.'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    DropdownButtonFormField<String?>(
                      initialValue: _selectedHiveId,
                      decoration: const InputDecoration(
                        labelText: 'Activity feed',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Hives'),
                        ),
                        ...hives.map(
                          (hive) => DropdownMenuItem<String?>(
                            value: hive.id,
                            child: Text(hive.name),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _selectedHiveId = value),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: ListTile(
                        leading: const Icon(Icons.emoji_events_outlined),
                        title: const Text('Share progress with your Hives'),
                        subtitle: const Text(
                          'Post encouragement or an announcement for your group.',
                        ),
                        trailing: IconButton(
                          tooltip: 'Create post',
                          onPressed: () => _composePost(context),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (posts.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'No activity yet. Start the conversation!',
                            ),
                          ),
                        ),
                      )
                    else
                      ...posts.map((post) => _PostCard(
                            post: post,
                            hiveName: hives
                                .firstWhere((hive) => hive.id == post.hiveId)
                                .name,
                            onReact: () =>
                                widget.controller.togglePostReaction(post.id),
                          )),
                  ],
                ),
          floatingActionButton: hives.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _composePost(context),
                  icon: const Icon(Icons.add_comment_outlined),
                  label: const Text('New post'),
                ),
        );
      },
    );
  }

  Future<void> _composePost(BuildContext context) async {
    final hives = widget.controller.hives;
    final messageController = TextEditingController();
    String hiveId = _selectedHiveId ?? hives.first.id;
    String type = 'message';
    final message = await showDialog<_PostDraft>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Share with your Hive'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: hiveId,
                decoration: const InputDecoration(labelText: 'Hive'),
                items: hives
                    .map((hive) => DropdownMenuItem(
                          value: hive.id,
                          child: Text(hive.name),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => hiveId = value);
                  }
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Post type'),
                items: const [
                  DropdownMenuItem(value: 'message', child: Text('Message')),
                  DropdownMenuItem(
                    value: 'announcement',
                    child: Text('Announcement'),
                  ),
                  DropdownMenuItem(
                    value: 'celebration',
                    child: Text('Celebration'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => type = value);
                },
              ),
              TextField(
                controller: messageController,
                maxLines: 4,
                maxLength: 240,
                decoration: const InputDecoration(
                  labelText: 'Your message',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (messageController.text.trim().isNotEmpty) {
                  Navigator.pop(
                    dialogContext,
                    _PostDraft(
                      hiveId: hiveId,
                      type: type,
                      message: messageController.text.trim(),
                    ),
                  );
                }
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
    messageController.dispose();
    if (message == null) return;
    await widget.controller.addHivePost(
      hiveId: message.hiveId,
      authorName: widget.userName,
      message: message.message,
      type: message.type,
    );
  }
}

class _PostDraft {
  const _PostDraft({
    required this.hiveId,
    required this.type,
    required this.message,
  });

  final String hiveId;
  final String type;
  final String message;
}

class _PostCard extends StatelessWidget {
  const _PostCard({
    required this.post,
    required this.hiveName,
    required this.onReact,
  });

  final HivePost post;
  final String hiveName;
  final VoidCallback onReact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final icon = switch (post.type) {
      'announcement' => Icons.campaign_outlined,
      'celebration' => Icons.celebration_outlined,
      _ => Icons.forum_outlined,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  child: Text(
                    post.authorName
                        .split(RegExp(r'\s+'))
                        .where((part) => part.isNotEmpty)
                        .take(2)
                        .map((part) => part[0].toUpperCase())
                        .join(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.authorName,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        '$hiveName · ${_timeLabel(post.createdAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(icon, color: colorScheme.primary),
              ],
            ),
            const SizedBox(height: 12),
            Text(post.message),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReact,
                icon: Icon(
                  post.reactedByCurrentUser
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                label: Text('${post.reactionCount}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeLabel(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) return 'just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
  }
}
