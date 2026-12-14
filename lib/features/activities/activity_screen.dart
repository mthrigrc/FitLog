import 'package:material_ui/material_ui.dart';

import '../../core/constants/activity_types.dart';
import '../../core/constants/app_constants.dart';
import 'add_activity_screen.dart';

/// The "Activity" tab: pick what you did, then fill in the matching form.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  void _open(BuildContext context, ActivityType type) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddActivityScreen(initialType: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Log activity')),
      body: ListView(
        padding: AppConstants.pagePadding,
        children: [
          Text('What did you do?', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Choose an activity type to record it.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 16),
          for (final type in ActivityType.values) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: CircleAvatar(
                  backgroundColor: type.color.withValues(alpha: 0.15),
                  foregroundColor: type.color,
                  child: Icon(type.icon),
                ),
                title: Text(type.label, style: theme.textTheme.titleMedium),
                subtitle: Text(_hint(type)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _open(context, type),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  String _hint(ActivityType type) => switch (type) {
    ActivityType.gym => 'Duration and notes',
    ActivityType.custom => 'Your own activity, name it yourself',
    _ => 'Duration and distance',
  };
}
