import '../core/constants/activity_types.dart';
import '../core/utils/formatters.dart';

/// One recorded workout / activity (a row of the `activities` table).
class Activity {
  const Activity({
    this.id,
    required this.title,
    required this.type,
    required this.date,
    required this.duration,
    this.distance,
    this.calories,
    this.notes,
    required this.createdAt,
  });

  /// Null until the row has been saved (SQLite assigns it).
  final int? id;
  final String title;
  final ActivityType type;

  /// The day the activity happened (time of day is ignored).
  final DateTime date;

  /// Minutes.
  final int duration;

  /// Kilometres, only for distance-based activities.
  final double? distance;
  final int? calories;
  final String? notes;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
    'id': ?id,
    'title': title,
    'type': type.name,
    'date': toDbDate(date),
    'duration': duration,
    'distance': distance,
    'calories': calories,
    'notes': notes,
    'created_at': createdAt.toIso8601String(),
  };

  factory Activity.fromMap(Map<String, Object?> map) => Activity(
    id: map['id'] as int?,
    title: map['title'] as String,
    type: ActivityType.fromName(map['type'] as String?),
    date: parseDbDate(map['date'] as String),
    duration: (map['duration'] as num).toInt(),
    distance: (map['distance'] as num?)?.toDouble(),
    calories: (map['calories'] as num?)?.toInt(),
    notes: map['notes'] as String?,
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}
