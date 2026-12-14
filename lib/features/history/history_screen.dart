import 'package:material_ui/material_ui.dart';

import '../../core/constants/activity_types.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity.dart';
import '../../services/activity_service.dart';
import '../../widgets/activity_card.dart';
import '../../widgets/async_loader.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';
import '../activities/activity_detail_screen.dart';
import '../activities/add_activity_screen.dart';

/// All recorded activities, with sorting and filtering by type and date.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  ActivityType? _type;
  DateTime? _date;
  bool _newestFirst = true;

  bool get _hasFilters => _type != null || _date != null;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  void _clearFilters() => setState(() {
    _type = null;
    _date = null;
  });

  void _open(Activity a) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityDetailScreen(activityId: a.id!),
      ),
    );
  }

  void _edit(Activity a) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AddActivityScreen(activity: a)),
    );
  }

  Future<void> _delete(Activity a) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete activity?',
      message: '"${a.title}" will be permanently deleted.',
    );
    if (!confirmed) return;
    try {
      await ActivityService().delete(a.id!);
      if (mounted) showMessage(context, 'Activity deleted');
    } catch (e) {
      if (mounted) showMessage(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: _newestFirst ? 'Newest first' : 'Oldest first',
            icon: Icon(
              _newestFirst ? Icons.arrow_downward : Icons.arrow_upward,
            ),
            onPressed: () => setState(() => _newestFirst = !_newestFirst),
          ),
          IconButton(
            tooltip: 'Filter by date',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: _pickDate,
          ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(
            type: _type,
            date: _date,
            onType: (t) => setState(() => _type = t),
            onClearDate: () => setState(() => _date = null),
          ),
          Expanded(
            child: AsyncLoader<List<Activity>>(
              reloadKey: (_type, _date, _newestFirst),
              load: () => ActivityService().getAll(
                type: _type,
                date: _date,
                newestFirst: _newestFirst,
              ),
              builder: (context, items) {
                if (items.isEmpty) return _empty();
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => ActivityCard(
                    activity: items[i],
                    onTap: () => _open(items[i]),
                    trailing: PopupMenuButton<String>(
                      tooltip: 'More',
                      onSelected: (v) =>
                          v == 'edit' ? _edit(items[i]) : _delete(items[i]),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty() => _hasFilters
      ? EmptyState(
          icon: Icons.filter_alt_off_outlined,
          title: 'No matching activities',
          message: 'Try a different type or date.',
          actionLabel: 'Clear filters',
          onAction: _clearFilters,
        )
      : const EmptyState(
          icon: Icons.history,
          title: 'No activities yet',
          message: 'Record your first activity from the Activity tab.',
        );
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.type,
    required this.date,
    required this.onType,
    required this.onClearDate,
  });

  final ActivityType? type;
  final DateTime? date;
  final ValueChanged<ActivityType?> onType;
  final VoidCallback onClearDate;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppConstants.pagePadding.copyWith(top: 4, bottom: 12),
      child: Row(
        children: [
          if (date != null) ...[
            InputChip(
              avatar: const Icon(Icons.calendar_today_outlined, size: 16),
              label: Text(formatDate(date!)),
              onDeleted: onClearDate,
            ),
            const SizedBox(width: 8),
          ],
          ChoiceChip(
            label: const Text('All'),
            selected: type == null,
            onSelected: (_) => onType(null),
          ),
          for (final t in ActivityType.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: Icon(t.icon, size: 16),
              label: Text(t.label),
              selected: type == t,
              onSelected: (_) => onType(t),
            ),
          ],
        ],
      ),
    );
  }
}
