import 'package:fitness_app/core/constants/activity_types.dart';
import 'package:fitness_app/core/utils/activity_stats.dart';
import 'package:fitness_app/models/activity.dart';
import 'package:flutter_test/flutter_test.dart';

Activity _a(
  DateTime date,
  int minutes, [
  ActivityType type = ActivityType.gym,
]) => Activity(
  title: 'x',
  type: type,
  date: date,
  duration: minutes,
  createdAt: date,
);

void main() {
  // Wednesday 16 Dec 2026. That week started on Monday 14 Dec.
  final now = DateTime(2026, 12, 16, 15, 30);

  test('empty list gives zeros', () {
    final s = ActivityStats.from([], now);
    expect(s.totalCount, 0);
    expect(s.totalMinutes, 0);
    expect(s.weekCount, 0);
    expect(s.countByType, isEmpty);
  });

  test('week starts on Monday', () {
    expect(ActivityStats.startOfWeek(now), DateTime(2026, 12, 14));
    // A Sunday belongs to the week that started the Monday before.
    expect(
      ActivityStats.startOfWeek(DateTime(2026, 12, 20)),
      DateTime(2026, 12, 14),
    );
  });

  test('today, week and month boundaries', () {
    final s = ActivityStats.from([
      _a(DateTime(2026, 12, 16), 30), // today
      _a(DateTime(2026, 12, 14), 20), // Monday: in this week
      _a(
        DateTime(2026, 12, 13),
        40,
      ), // Sunday before: not this week, this month
      _a(DateTime(2026, 12, 1), 10), // first of month: counts for the month
      _a(DateTime(2026, 11, 30), 50), // last month
      _a(DateTime(2026, 12, 17), 99), // future: ignored for week and month
    ], now);

    expect(s.totalCount, 6);
    expect(s.totalMinutes, 249);
    expect(s.todayCount, 1);
    expect(s.todayMinutes, 30);
    expect(s.weekCount, 2);
    expect(s.weekMinutes, 50);
    expect(s.monthCount, 4);
  });

  test('counts activities per type', () {
    final d = DateTime(2026, 12, 16);
    final s = ActivityStats.from([
      _a(d, 10, ActivityType.running),
      _a(d, 10, ActivityType.running),
      _a(d, 10, ActivityType.gym),
    ], now);

    expect(s.countByType[ActivityType.running], 2);
    expect(s.countByType[ActivityType.gym], 1);
    expect(s.countByType.containsKey(ActivityType.swimming), isFalse);
  });
}
