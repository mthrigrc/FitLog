import '../../models/activity.dart';
import '../constants/activity_types.dart';
import 'formatters.dart';

/// Numbers shown on the dashboard and statistics screens.
/// Calculated from real activity records; nothing is stored or hard-coded.
///
/// shortcut: computed in Dart from the full list, not with SQL aggregates.
/// Fine for personal use (thousands of rows); switch to SQL if it ever lags.
class ActivityStats {
  const ActivityStats({
    required this.totalCount,
    required this.totalMinutes,
    required this.todayCount,
    required this.todayMinutes,
    required this.weekCount,
    required this.weekMinutes,
    required this.monthCount,
    required this.countByType,
  });

  final int totalCount;
  final int totalMinutes;
  final int todayCount;
  final int todayMinutes;
  final int weekCount;
  final int weekMinutes;
  final int monthCount;
  final Map<ActivityType, int> countByType;

  /// The week starts on Monday and includes [now]'s day.
  static DateTime startOfWeek(DateTime now) {
    final today = dateOnly(now);
    return DateTime(today.year, today.month, today.day - (today.weekday - 1));
  }

  factory ActivityStats.from(List<Activity> activities, DateTime now) {
    final today = dateOnly(now);
    final weekStart = startOfWeek(now);
    final monthStart = DateTime(today.year, today.month);

    var totalMinutes = 0;
    var todayCount = 0, todayMinutes = 0;
    var weekCount = 0, weekMinutes = 0;
    var monthCount = 0;
    final byType = <ActivityType, int>{};

    for (final a in activities) {
      final day = dateOnly(a.date);
      totalMinutes += a.duration;
      byType[a.type] = (byType[a.type] ?? 0) + 1;
      if (day == today) {
        todayCount++;
        todayMinutes += a.duration;
      }
      if (!day.isBefore(weekStart) && !day.isAfter(today)) {
        weekCount++;
        weekMinutes += a.duration;
      }
      if (!day.isBefore(monthStart) && !day.isAfter(today)) monthCount++;
    }

    return ActivityStats(
      totalCount: activities.length,
      totalMinutes: totalMinutes,
      todayCount: todayCount,
      todayMinutes: todayMinutes,
      weekCount: weekCount,
      weekMinutes: weekMinutes,
      monthCount: monthCount,
      countByType: byType,
    );
  }
}
