import 'package:fitness_app/core/constants/activity_types.dart';
import 'package:fitness_app/models/activity.dart';
import 'package:fitness_app/models/body_measurement.dart';
import 'package:fitness_app/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Activity survives toMap -> fromMap', () {
    final original = Activity(
      id: 7,
      title: 'Morning run',
      type: ActivityType.running,
      date: DateTime(2026, 12, 1),
      duration: 42,
      distance: 6.5,
      calories: 400,
      notes: 'Felt good',
      createdAt: DateTime(2026, 12, 1, 7, 30),
    );
    final copy = Activity.fromMap(original.toMap());

    expect(copy.id, 7);
    expect(copy.title, 'Morning run');
    expect(copy.type, ActivityType.running);
    expect(copy.date, DateTime(2026, 12, 1));
    expect(copy.duration, 42);
    expect(copy.distance, 6.5);
    expect(copy.calories, 400);
    expect(copy.notes, 'Felt good');
    expect(copy.createdAt, DateTime(2026, 12, 1, 7, 30));
  });

  test('Activity without id leaves id out so SQLite can assign it', () {
    final map = Activity(
      title: 'Gym',
      type: ActivityType.gym,
      date: DateTime(2026, 1, 2),
      duration: 60,
      createdAt: DateTime(2026, 1, 2),
    ).toMap();

    expect(map.containsKey('id'), isFalse);
    expect(map['date'], '2026-01-02');
    expect(map['distance'], isNull);
  });

  test('unknown stored type falls back to custom', () {
    expect(ActivityType.fromName('rowing'), ActivityType.custom);
    expect(ActivityType.fromName(null), ActivityType.custom);
    expect(ActivityType.fromName('gym'), ActivityType.gym);
  });

  test('gym has no distance field, running requires it', () {
    expect(ActivityType.gym.usesDistance, isFalse);
    expect(ActivityType.running.distanceMode, DistanceMode.required);
    expect(ActivityType.custom.distanceMode, DistanceMode.optional);
  });

  test('BodyMeasurement survives toMap -> fromMap', () {
    final copy = BodyMeasurement.fromMap(
      BodyMeasurement(
        id: 1,
        weight: 72.4,
        height: 178,
        recordedAt: DateTime(2026, 5, 3),
      ).toMap(),
    );

    expect(copy.weight, 72.4);
    expect(copy.height, 178);
    expect(copy.bodyFat, isNull);
    expect(copy.recordedAt, DateTime(2026, 5, 3));
  });

  test('UserProfile survives toMap -> fromMap and uses id 1', () {
    final copy = UserProfile.fromMap(
      UserProfile(
        name: 'Ata',
        height: 175.5,
        fitnessGoal: 'Run a 10k',
        createdAt: DateTime(2026, 2, 2),
      ).toMap(),
    );

    expect(copy.id, UserProfile.singleProfileId);
    expect(copy.name, 'Ata');
    expect(copy.height, 175.5);
    expect(copy.fitnessGoal, 'Run a 10k');
  });
}
