import 'package:material_ui/material_ui.dart';

/// Whether an activity type asks for a distance in its form.
enum DistanceMode { none, optional, required }

/// The kinds of activity FitLog can record.
/// Each type carries what the UI needs: a label, an icon, a chart color and
/// whether its form should ask for a distance. The database stores [name].
enum ActivityType {
  gym('Gym', Icons.fitness_center, DistanceMode.none, Color(0xFF16A34A)),
  running(
    'Running',
    Icons.directions_run,
    DistanceMode.required,
    Color(0xFFF97316),
  ),
  walking(
    'Walking',
    Icons.directions_walk,
    DistanceMode.required,
    Color(0xFF0EA5E9),
  ),
  swimming('Swimming', Icons.pool, DistanceMode.required, Color(0xFF6366F1)),
  cycling(
    'Cycling',
    Icons.directions_bike,
    DistanceMode.required,
    Color(0xFFF59E0B),
  ),
  custom(
    'Custom',
    Icons.star_outline,
    DistanceMode.optional,
    Color(0xFF6B7280),
  );

  const ActivityType(this.label, this.icon, this.distanceMode, this.color);

  final String label;
  final IconData icon;
  final DistanceMode distanceMode;
  final Color color;

  bool get usesDistance => distanceMode != DistanceMode.none;

  /// Reads a stored name back into a type. Unknown values become [custom]
  /// so an old or edited row never crashes the app.
  static ActivityType fromName(String? name) => ActivityType.values.firstWhere(
    (t) => t.name == name,
    orElse: () => ActivityType.custom,
  );
}
