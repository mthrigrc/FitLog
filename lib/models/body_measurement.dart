import '../core/utils/formatters.dart';

/// One body measurement (a row of the `body_measurements` table).
class BodyMeasurement {
  const BodyMeasurement({
    this.id,
    required this.weight,
    this.height,
    this.bodyFat,
    required this.recordedAt,
  });

  final int? id;

  /// Kilograms.
  final double weight;

  /// Centimetres (optional).
  final double? height;

  /// Percent (optional).
  final double? bodyFat;

  /// The day of the measurement.
  final DateTime recordedAt;

  Map<String, Object?> toMap() => {
    'id': ?id,
    'weight': weight,
    'height': height,
    'body_fat': bodyFat,
    'recorded_at': toDbDate(recordedAt),
  };

  factory BodyMeasurement.fromMap(Map<String, Object?> map) => BodyMeasurement(
    id: map['id'] as int?,
    weight: (map['weight'] as num).toDouble(),
    height: (map['height'] as num?)?.toDouble(),
    bodyFat: (map['body_fat'] as num?)?.toDouble(),
    recordedAt: parseDbDate(map['recorded_at'] as String),
  );
}
