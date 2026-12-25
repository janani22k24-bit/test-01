class Nudge {
  const Nudge({
    required this.id,
    required this.hiveId,
    required this.fromMemberId,
    required this.toMemberId,
    required this.toMemberName,
    required this.message,
    required this.sentAt,
    this.isRead = false,
  });

  final String id;
  final String hiveId;
  final String fromMemberId;
  final String toMemberId;
  final String toMemberName;
  final String message;
  final DateTime sentAt;
  final bool isRead;

  Map<String, dynamic> toJson() => {
        'id': id,
        'hiveId': hiveId,
        'fromMemberId': fromMemberId,
        'toMemberId': toMemberId,
        'toMemberName': toMemberName,
        'message': message,
        'sentAt': sentAt.toIso8601String(),
        'isRead': isRead,
      };

  factory Nudge.fromJson(Map<String, dynamic> json) => Nudge(
        id: json['id'] as String,
        hiveId: json['hiveId'] as String,
        fromMemberId: json['fromMemberId'] as String,
        toMemberId: json['toMemberId'] as String,
        toMemberName: json['toMemberName'] as String? ?? 'Member',
        message: json['message'] as String,
        sentAt: DateTime.parse(json['sentAt'] as String),
        isRead: json['isRead'] as bool? ?? false,
      );
}
