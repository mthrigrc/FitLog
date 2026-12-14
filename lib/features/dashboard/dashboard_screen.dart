import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/activity_stats.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity.dart';
import '../../services/activity_service.dart';
import '../../services/profile_service.dart';
import '../../widgets/activity_card.dart';
import '../../widgets/async_loader.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';
import '../activities/activity_detail_screen.dart';
import '../activities/add_activity_screen.dart';

class _DashboardData {
  const _DashboardData(this.stats, this.recent, this.name);

  final ActivityStats stats;
  final List<Activity> recent;
  final String? name;
}

/// The Home tab: greeting, today / week / all-time numbers and recent activity.
/// Every number comes from the database.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onViewHistory});

  /// Called by "See all" to jump to the History tab.
  final VoidCallback onViewHistory;

  Future<_DashboardData> _load() async {
    final activities = await ActivityService().getAll(); // newest first
    final profile = await ProfileService().get();
    return _DashboardData(
      ActivityStats.from(activities, DateTime.now()),
      activities.take(5).toList(),
      profile?.name?.trim(),
    );
  }

  void _addActivity(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AddActivityScreen()));
  }

  void _openDetail(BuildContext context, Activity a) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityDetailScreen(activityId: a.id!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: AsyncLoader<_DashboardData>(
          load: _load,
          builder: (context, data) {
            final stats = data.stats;
            final name = data.name;
            return ListView(
              padding: AppConstants.pagePadding,
              children: [
                Text(
                  name == null || name.isEmpty
                      ? 'Welcome to FitLog'
                      : 'Welcome back, $name',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  formatLongDate(DateTime.now()),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _addActivity(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add activity'),
                ),
                const SizedBox(height: 8),
                _Summary(
                  title: 'Today',
                  count: stats.todayCount,
                  minutes: stats.todayMinutes,
                ),
                _Summary(
                  title: 'This week',
                  count: stats.weekCount,
                  minutes: stats.weekMinutes,
                ),
                _Summary(
                  title: 'All time',
                  count: stats.totalCount,
                  minutes: stats.totalMinutes,
                ),
                SectionHeader(
                  title: 'Recent activities',
                  actionLabel: data.recent.isEmpty ? null : 'See all',
                  onAction: onViewHistory,
                ),
                if (data.recent.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: SizedBox(
                      height: 200,
                      child: EmptyState(
                        icon: Icons.directions_run,
                        title: 'No activities yet',
                        message: 'Tap "Add activity" to record your first one.',
                      ),
                    ),
                  )
                else
                  for (final a in data.recent) ...[
                    ActivityCard(
                      activity: a,
                      onTap: () => _openDetail(context, a),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A titled pair of cards: number of activities and total duration.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.title,
    required this.count,
    required this.minutes,
  });

  final String title;
  final int count;
  final int minutes;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionHeader(title: title),
      StatRow(
        left: StatCard(
          icon: Icons.bolt,
          value: '$count',
          label: count == 1 ? 'Activity' : 'Activities',
        ),
        right: StatCard(
          icon: Icons.timer_outlined,
          value: minutes == 0 ? '0 min' : formatDuration(minutes),
          label: 'Duration',
        ),
      ),
    ],
  );
}
