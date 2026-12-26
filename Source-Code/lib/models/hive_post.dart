class HivePost {
  const HivePost({
    required this.id,
    required this.hiveId,
    required this.authorName,
    required this.message,
    required this.createdAt,
    this.type = 'message',
    this.reactionCount = 0,
    this.reactedByCurrentUser = false,
  });

  final String id;
  final String hiveId;
  final String authorName;
  final String message;
  final DateTime createdAt;
  final String type;
  final int reactionCount;
  final bool reactedByCurrentUser;

  HivePost copyWith({
    int? reactionCount,
    bool? reactedByCurrentUser,
  }) =>
      HivePost(
        id: id,
        hiveId: hiveId,
        authorName: authorName,
        message: message,
        createdAt: createdAt,
        type: type,
        reactionCount: reactionCount ?? this.reactionCount,
        reactedByCurrentUser: reactedByCurrentUser ?? this.reactedByCurrentUser,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'hiveId': hiveId,
        'authorName': authorName,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'type': type,
        'reactionCount': reactionCount,
        'reactedByCurrentUser': reactedByCurrentUser,
      };

  factory HivePost.fromJson(Map<String, dynamic> json) => HivePost(
        id: json['id'] as String,
        hiveId: json['hiveId'] as String,
        authorName: json['authorName'] as String? ?? 'Hive member',
        message: json['message'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        type: json['type'] as String? ?? 'message',
        reactionCount: json['reactionCount'] as int? ?? 0,
        reactedByCurrentUser: json['reactedByCurrentUser'] as bool? ?? false,
      );
}
