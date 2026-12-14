import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/body_measurement.dart';
import '../../services/measurement_service.dart';
import '../../widgets/async_loader.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_views.dart';
import 'measurement_form_screen.dart';
import 'statistics_view.dart';
import 'weight_chart.dart';

/// The Progress tab: body measurements and statistics, on two sub-tabs.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Progress'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Body'),
              Tab(text: 'Statistics'),
            ],
          ),
        ),
        body: const TabBarView(children: [_BodyTab(), StatisticsView()]),
      ),
    );
  }
}

class _BodyTab extends StatelessWidget {
  const _BodyTab();

  void _openForm(BuildContext context, [BodyMeasurement? m]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MeasurementFormScreen(measurement: m),
      ),
    );
  }

  Future<void> _delete(BuildContext context, BodyMeasurement m) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmDelete(
      context,
      title: 'Delete measurement?',
      message:
          'The ${formatWeight(m.weight)} entry from ${formatDate(m.recordedAt)} '
          'will be permanently deleted.',
    );
    if (!confirmed) return;
    try {
      await MeasurementService().delete(m.id!);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Measurement deleted')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AsyncLoader<List<BodyMeasurement>>(
      load: () => MeasurementService().getAll(),
      builder: (context, items) {
        if (items.isEmpty) {
          return EmptyState(
            icon: Icons.monitor_weight_outlined,
            title: 'No measurements yet',
            message: 'Record your weight to follow your progress over time.',
            actionLabel: 'Add measurement',
            onAction: () => _openForm(context),
          );
        }
        final latest = items.first; // list is newest first
        return ListView(
          padding: AppConstants.pagePadding,
          children: [
            StatRow(
              left: StatCard(
                icon: Icons.monitor_weight_outlined,
                value: formatWeight(latest.weight),
                label: 'Latest weight',
              ),
              right: StatCard(
                icon: Icons.swap_vert,
                value: _change(items),
                label: 'Since first entry',
              ),
            ),
            const SizedBox(height: 12),
            WeightChart(measurements: items),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Add measurement'),
            ),
            const SectionHeader(title: 'History'),
            for (final m in items) ...[
              Card(
                child: ListTile(
                  title: Text(formatWeight(m.weight)),
                  subtitle: Text(_subtitle(m)),
                  onTap: () => _openForm(context, m),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'More',
                    onSelected: (v) => v == 'edit'
                        ? _openForm(context, m)
                        : _delete(context, m),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }

  String _subtitle(BodyMeasurement m) => [
    formatDate(m.recordedAt),
    if (m.height != null) '${formatNumber(m.height!, decimals: 1)} cm',
    if (m.bodyFat != null) '${formatNumber(m.bodyFat!, decimals: 1)}% fat',
  ].join(' · ');

  /// Weight change between the oldest and newest entry, e.g. "-1.5 kg".
  String _change(List<BodyMeasurement> newestFirst) {
    if (newestFirst.length < 2) return '–';
    final diff = newestFirst.first.weight - newestFirst.last.weight;
    final sign = diff > 0 ? '+' : '';
    return '$sign${formatWeight(diff)}';
  }
}
