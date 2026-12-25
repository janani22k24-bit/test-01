class HiveMember {
  const HiveMember({
    required this.id,
    required this.name,
    required this.avatarInitials,
    required this.streakDays,
    required this.checkedInToday,
    this.isCurrentUser = false,
    this.lastNudgedAt,
  });

  final String id;
  final String name;
  final String avatarInitials;
  final int streakDays;
  final bool checkedInToday;
  final bool isCurrentUser;
  final DateTime? lastNudgedAt;

  HiveMember copyWith({
    int? streakDays,
    bool? checkedInToday,
    DateTime? lastNudgedAt,
  }) {
    return HiveMember(
      id: id,
      name: name,
      avatarInitials: avatarInitials,
      streakDays: streakDays ?? this.streakDays,
      checkedInToday: checkedInToday ?? this.checkedInToday,
      isCurrentUser: isCurrentUser,
      lastNudgedAt: lastNudgedAt ?? this.lastNudgedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatarInitials': avatarInitials,
        'streakDays': streakDays,
        'checkedInToday': checkedInToday,
        'isCurrentUser': isCurrentUser,
        'lastNudgedAt': lastNudgedAt?.toIso8601String(),
      };

  factory HiveMember.fromJson(Map<String, dynamic> json) => HiveMember(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarInitials: json['avatarInitials'] as String,
        streakDays: json['streakDays'] as int? ?? 0,
        checkedInToday: json['checkedInToday'] as bool? ?? false,
        isCurrentUser: json['isCurrentUser'] as bool? ?? false,
        lastNudgedAt: json['lastNudgedAt'] != null
            ? DateTime.parse(json['lastNudgedAt'] as String)
            : null,
      );
}

class Hive {
  const Hive({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.inviteCode,
    required this.members,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String inviteCode;
  final List<HiveMember> members;

  int get sharedStreak {
    if (members.isEmpty) return 0;
    return members.map((m) => m.streakDays).reduce((a, b) => a < b ? a : b);
  }

  Hive copyWith({List<HiveMember>? members}) => Hive(
        id: id,
        name: name,
        description: description,
        category: category,
        inviteCode: inviteCode,
        members: members ?? this.members,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'inviteCode': inviteCode,
        'members': members.map((m) => m.toJson()).toList(),
      };

  factory Hive.fromJson(Map<String, dynamic> json) => Hive(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? 'Productivity',
        inviteCode: json['inviteCode'] as String,
        members: (json['members'] as List<dynamic>? ?? [])
            .map((e) => HiveMember.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
