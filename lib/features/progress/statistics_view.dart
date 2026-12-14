import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/activity_types.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/activity_stats.dart';
import '../../core/utils/formatters.dart';
import '../../models/body_measurement.dart';
import '../../services/activity_service.dart';
import '../../services/measurement_service.dart';
import '../../widgets/async_loader.dart';
import '../../widgets/stat_card.dart';
import 'weight_chart.dart';

class _StatsData {
  const _StatsData(this.stats, this.measurements);

  final ActivityStats stats;
  final List<BodyMeasurement> measurements;
}

/// The "Statistics" tab: totals, activity mix and weight progression.
class StatisticsView extends StatelessWidget {
  const StatisticsView({super.key});

  Future<_StatsData> _load() async => _StatsData(
    await ActivityService().getStats(),
    await MeasurementService().getAll(),
  );

  @override
  Widget build(BuildContext context) {
    return AsyncLoader<_StatsData>(
      load: _load,
      builder: (context, data) {
        final s = data.stats;
        return ListView(
          padding: AppConstants.pagePadding,
          children: [
            StatRow(
              left: StatCard(
                icon: Icons.bolt,
                value: '${s.totalCount}',
                label: 'Total activities',
              ),
              right: StatCard(
                icon: Icons.timer_outlined,
                value: formatDuration(s.totalMinutes),
                label: 'Total duration',
              ),
            ),
            const SizedBox(height: 12),
            StatRow(
              left: StatCard(
                icon: Icons.date_range,
                value: '${s.weekCount}',
                label: 'This week',
              ),
              right: StatCard(
                icon: Icons.calendar_month_outlined,
                value: '${s.monthCount}',
                label: 'This month',
              ),
            ),
            const SizedBox(height: 16),
            _Distribution(stats: s),
            const SizedBox(height: 16),
            WeightChart(measurements: data.measurements),
          ],
        );
      },
    );
  }
}

/// Doughnut chart of how many activities of each type were recorded.
class _Distribution extends StatelessWidget {
  const _Distribution({required this.stats});

  final ActivityStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = stats.countByType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Activity distribution', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              SizedBox(
                height: 120,
                child: Center(
                  child: Text(
                    'Record activities to see how you split your time.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              )
            else ...[
              SizedBox(
                height: 180,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 44,
                    sections: [
                      for (final e in entries)
                        PieChartSectionData(
                          value: e.value.toDouble(),
                          color: e.key.color,
                          radius: 36,
                          title: '${e.value}',
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  for (final e in entries)
                    _LegendItem(type: e.key, count: e.value),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.type, required this.count});

  final ActivityType type;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: type.color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text('${type.label} ($count)'),
    ],
  );
}
