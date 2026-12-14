import 'package:fitness_app/app/theme.dart';
import 'package:fitness_app/core/database/database_helper.dart';
import 'package:fitness_app/features/progress/statistics_view.dart';
import 'package:fitness_app/features/progress/weight_chart.dart';
import 'package:fitness_app/models/body_measurement.dart';
import 'package:fitness_app/models/activity.dart';
import 'package:fitness_app/core/constants/activity_types.dart';
import 'package:fitness_app/services/activity_service.dart';
import 'package:fitness_app/services/measurement_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Widget _wrap(Widget child, {bool dark = false}) => MaterialApp(
  theme: dark ? AppTheme.dark : AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  BodyMeasurement m(double w, int day) =>
      BodyMeasurement(weight: w, recordedAt: DateTime(2026, 12, day));

  for (final dark in [false, true]) {
    testWidgets('weight chart draws a line (dark: $dark)', (tester) async {
      await tester.pumpWidget(
        _wrap(
          WeightChart(measurements: [m(80, 1), m(79.2, 8), m(78.5, 15)]),
          dark: dark,
        ),
      );
      expect(find.byType(LineChart), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('weight chart explains itself with too little data', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const WeightChart(measurements: [])));
    expect(find.byType(LineChart), findsNothing);
    expect(find.text('Add your weight to start tracking.'), findsOneWidget);

    await tester.pumpWidget(_wrap(WeightChart(measurements: [m(80, 1)])));
    expect(find.byType(LineChart), findsNothing);
    expect(find.textContaining('one more measurement'), findsOneWidget);
  });

  testWidgets('weight chart handles two measurements on the same day', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(WeightChart(measurements: [m(80, 1), m(79, 1)])),
    );
    expect(find.byType(LineChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('statistics view: empty, then with stored data', (tester) async {
    final db = DatabaseHelper(path: inMemoryDatabasePath);
    DatabaseHelper.instance = db;
    // Open the database in real time first; opening it inside the fake-clock
    // test zone and awaiting it from runAsync would never finish.
    await tester.runAsync(() => ActivityService(db).getAll());

    Future<void> settle() async {
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) return;
      }
    }

    await tester.pumpWidget(_wrap(const StatisticsView()));
    await settle();
    expect(
      find.text('Record activities to see how you split your time.'),
      findsOneWidget,
    );

    await tester.runAsync(() async {
      final activities = ActivityService(db);
      final today = DateTime.now();
      for (final type in [
        ActivityType.gym,
        ActivityType.gym,
        ActivityType.running,
      ]) {
        await activities.add(
          Activity(
            title: type.label,
            type: type,
            date: DateTime(today.year, today.month, today.day),
            duration: 30,
            distance: type.usesDistance ? 5 : null,
            createdAt: today,
          ),
        );
      }
      final measurements = MeasurementService(db);
      await measurements.add(m(80, 1));
      await measurements.add(m(79, 10));
    });
    await settle();

    expect(find.byType(PieChart), findsOneWidget);
    expect(find.text('Gym (2)'), findsOneWidget);
    expect(find.text('Running (1)'), findsOneWidget);
    expect(find.text('3'), findsWidgets); // total activities
    expect(tester.takeException(), isNull);
  });
}
