class CheckIn {
  const CheckIn({
    required this.id,
    required this.habitId,
    required this.memberId,
    required this.dateKey,
    required this.completed,
    required this.timestamp,
    this.note = '',
  });

  final String id;
  final String habitId;
  final String memberId;
  final String dateKey; // YYYY-MM-DD
  final bool completed;
  final DateTime timestamp;
  final String note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'habitId': habitId,
        'memberId': memberId,
        'dateKey': dateKey,
        'completed': completed,
        'timestamp': timestamp.toIso8601String(),
        'note': note,
      };

  factory CheckIn.fromJson(Map<String, dynamic> json) => CheckIn(
        id: json['id'] as String,
        habitId: json['habitId'] as String,
        memberId: json['memberId'] as String,
        dateKey: json['dateKey'] as String,
        completed: json['completed'] as bool? ?? true,
        timestamp: DateTime.parse(json['timestamp'] as String),
        note: json['note'] as String? ?? '',
      );
}
