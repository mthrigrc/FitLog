import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../models/body_measurement.dart';

/// Line chart of weight over time. Needs at least two measurements; with fewer
/// it explains what to do instead of drawing an empty chart.
class WeightChart extends StatelessWidget {
  const WeightChart({super.key, required this.measurements});

  final List<BodyMeasurement> measurements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = [...measurements]
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weight progression', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            if (points.length < 2)
              SizedBox(
                height: 120,
                child: Center(
                  child: Text(
                    points.isEmpty
                        ? 'Add your weight to start tracking.'
                        : 'Add one more measurement to see your progress.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              )
            else
              SizedBox(height: 220, child: _chart(theme, points)),
          ],
        ),
      ),
    );
  }

  Widget _chart(ThemeData theme, List<BodyMeasurement> points) {
    final first = points.first.recordedAt;
    // x = days since the first measurement, so spacing matches real time.
    double x(BodyMeasurement m) =>
        m.recordedAt.difference(first).inDays.toDouble();
    final span = math.max(1.0, x(points.last));

    final weights = points.map((m) => m.weight);
    final lo = weights.reduce(math.min);
    final hi = weights.reduce(math.max);
    final pad = math.max(1.0, (hi - lo) * 0.2);
    final color = theme.colorScheme.primary;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(color: muted);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: span,
        minY: (lo - pad).floorToDouble(),
        maxY: (hi + pad).ceilToDouble(),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: theme.colorScheme.outlineVariant, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(meta.formattedValue, style: labelStyle),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: span / 2, // labels at start, middle and end
              getTitlesWidget: (value, meta) {
                if (value != value.roundToDouble()) {
                  return const SizedBox.shrink();
                }
                final day = first.add(Duration(days: value.round()));
                return SideTitleWidget(
                  meta: meta,
                  child: Text(formatShortDate(day), style: labelStyle),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (final m in points) FlSpot(x(m), m.weight)],
            isCurved: true,
            curveSmoothness: 0.2,
            preventCurveOverShooting: true,
            color: color,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}
