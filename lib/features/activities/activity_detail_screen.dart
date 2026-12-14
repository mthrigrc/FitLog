import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity.dart';
import '../../services/activity_service.dart';
import '../../widgets/async_loader.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';
import 'add_activity_screen.dart';

/// Everything about one activity, with edit and delete.
/// It loads by id, so it shows fresh data after an edit.
class ActivityDetailScreen extends StatelessWidget {
  const ActivityDetailScreen({super.key, required this.activityId});

  final int activityId;

  Future<void> _edit(BuildContext context, Activity activity) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddActivityScreen(activity: activity),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Activity activity) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmDelete(
      context,
      title: 'Delete activity?',
      message: '"${activity.title}" will be permanently deleted.',
    );
    if (!confirmed) return;
    try {
      await ActivityService().delete(activity.id!);
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Activity deleted')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AsyncLoader<Activity?>(
      load: () => ActivityService().getById(activityId),
      builder: (context, activity) {
        if (activity == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Activity')),
            body: const EmptyState(
              icon: Icons.search_off,
              title: 'Activity not found',
              message: 'It may have been deleted.',
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Activity'),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _edit(context, activity),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(context, activity),
              ),
            ],
          ),
          body: _Details(activity: activity),
        );
      },
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.activity});

  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final type = activity.type;
    final rows = <(IconData, String, String)>[
      (Icons.calendar_today_outlined, 'Date', formatLongDate(activity.date)),
      (Icons.timer_outlined, 'Duration', formatDuration(activity.duration)),
      if (activity.distance != null)
        (Icons.straighten, 'Distance', formatDistance(activity.distance!)),
      if (activity.calories != null)
        (
          Icons.local_fire_department_outlined,
          'Calories',
          '${activity.calories} kcal',
        ),
    ];

    return ListView(
      padding: AppConstants.pagePadding,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: type.color.withValues(alpha: 0.15),
              foregroundColor: type.color,
              child: Icon(type.icon, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.title, style: theme.textTheme.headlineMedium),
                  Text(
                    type.label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              for (final (icon, label, value) in rows)
                ListTile(
                  leading: Icon(icon, color: theme.colorScheme.primary),
                  title: Text(label),
                  trailing: Text(value, style: theme.textTheme.titleMedium),
                ),
            ],
          ),
        ),
        if (activity.notes != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notes', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  SelectableText(activity.notes!),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
