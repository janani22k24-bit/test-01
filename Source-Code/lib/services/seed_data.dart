import '../models/checkin.dart';
import '../models/habit.dart';
import '../models/hive.dart';
import '../models/nudge.dart';

class SeedData {
  static String dateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static List<Hive> initialHives() => [
        const Hive(
          id: 'hive_morning',
          name: 'Morning Risers',
          description: 'Daily movement, hydration & focus before 9 AM.',
          category: 'Fitness',
          inviteCode: 'RISE-2026',
          members: [
            HiveMember(
              id: 'user_me',
              name: 'You',
              avatarInitials: 'ME',
              streakDays: 7,
              checkedInToday: false,
              isCurrentUser: true,
            ),
            HiveMember(
              id: 'm_alex',
              name: 'Alex Rivera',
              avatarInitials: 'AR',
              streakDays: 12,
              checkedInToday: true,
            ),
            HiveMember(
              id: 'm_priya',
              name: 'Priya Nair',
              avatarInitials: 'PN',
              streakDays: 5,
              checkedInToday: false,
            ),
          ],
        ),
        const Hive(
          id: 'hive_readers',
          name: '20-Page Readers',
          description: 'Read 20 pages every evening and share one takeaway.',
          category: 'Reading',
          inviteCode: 'READ-884',
          members: [
            HiveMember(
              id: 'user_me',
              name: 'You',
              avatarInitials: 'ME',
              streakDays: 4,
              checkedInToday: false,
              isCurrentUser: true,
            ),
            HiveMember(
              id: 'm_sam',
              name: 'Samira Patel',
              avatarInitials: 'SP',
              streakDays: 9,
              checkedInToday: true,
            ),
          ],
        ),
      ];

  static List<Habit> initialHabits() {
    final now = DateTime.now();
    return [
      Habit(
        id: 'hab_water',
        title: 'Drink 2L Water',
        description: 'Hydrate steadily throughout the morning.',
        category: 'Hydration',
        hiveId: 'hive_morning',
        targetDaysPerWeek: 7,
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      Habit(
        id: 'hab_walk',
        title: '20-Min Morning Walk',
        description: 'Outdoor sunlight walk before starting work.',
        category: 'Fitness',
        hiveId: 'hive_morning',
        targetDaysPerWeek: 6,
        createdAt: now.subtract(const Duration(days: 18)),
      ),
      Habit(
        id: 'hab_read',
        title: 'Read 20 Pages',
        description: 'Non-fiction or technical reading before bed.',
        category: 'Reading',
        hiveId: 'hive_readers',
        targetDaysPerWeek: 5,
        createdAt: now.subtract(const Duration(days: 14)),
      ),
    ];
  }

  static List<CheckIn> initialCheckIns() {
    final now = DateTime.now();
    final List<CheckIn> list = [];
    // Seed 14 days of realistic check-ins for analytics
    for (int i = 1; i <= 14; i++) {
      final d = now.subtract(Duration(days: i));
      final key = dateKey(d);
      if (i % 4 != 0) {
        list.add(CheckIn(
          id: 'ci_water_$i',
          habitId: 'hab_water',
          memberId: 'user_me',
          dateKey: key,
          completed: true,
          timestamp: d,
        ));
      }
      if (i % 3 != 0) {
        list.add(CheckIn(
          id: 'ci_walk_$i',
          habitId: 'hab_walk',
          memberId: 'user_me',
          dateKey: key,
          completed: true,
          timestamp: d,
        ));
      }
      if (i % 2 == 0) {
        list.add(CheckIn(
          id: 'ci_read_$i',
          habitId: 'hab_read',
          memberId: 'user_me',
          dateKey: key,
          completed: true,
          timestamp: d,
        ));
      }
    }
    return list;
  }

  static List<Nudge> initialNudges() => [
        Nudge(
          id: 'nudge_1',
          hiveId: 'hive_morning',
          fromMemberId: 'm_alex',
          toMemberId: 'user_me',
          toMemberName: 'You',
          message: 'Your Hive is cheering you on! One small step today.',
          sentAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
      ];
}
