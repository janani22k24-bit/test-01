class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.hiveId,
    required this.targetDaysPerWeek,
    required this.createdAt,
    this.isArchived = false,
    this.reminderEnabled = false,
    this.reminderMinutes,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String hiveId;
  final int targetDaysPerWeek;
  final DateTime createdAt;
  final bool isArchived;
  final bool reminderEnabled;
  final int? reminderMinutes;

  Habit copyWith({
    String? title,
    String? description,
    String? category,
    String? hiveId,
    int? targetDaysPerWeek,
    bool? isArchived,
    bool? reminderEnabled,
    int? reminderMinutes,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      hiveId: hiveId ?? this.hiveId,
      targetDaysPerWeek: targetDaysPerWeek ?? this.targetDaysPerWeek,
      createdAt: createdAt,
      isArchived: isArchived ?? this.isArchived,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'hiveId': hiveId,
        'targetDaysPerWeek': targetDaysPerWeek,
        'createdAt': createdAt.toIso8601String(),
        'isArchived': isArchived,
        'reminderEnabled': reminderEnabled,
        'reminderMinutes': reminderMinutes,
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? 'Productivity',
        hiveId: json['hiveId'] as String,
        targetDaysPerWeek: json['targetDaysPerWeek'] as int? ?? 5,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isArchived: json['isArchived'] as bool? ?? false,
        reminderEnabled: json['reminderEnabled'] as bool? ?? false,
        reminderMinutes: json['reminderMinutes'] as int?,
      );
}
