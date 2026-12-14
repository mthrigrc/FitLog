import 'dart:io';

import 'package:fitness_app/core/constants/activity_types.dart';
import 'package:fitness_app/core/database/database_helper.dart';
import 'package:fitness_app/models/activity.dart';
import 'package:fitness_app/models/body_measurement.dart';
import 'package:fitness_app/models/user_profile.dart';
import 'package:fitness_app/services/activity_service.dart';
import 'package:fitness_app/services/measurement_service.dart';
import 'package:fitness_app/services/profile_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Activity _activity(
  String title,
  DateTime date, {
  ActivityType type = ActivityType.gym,
  int minutes = 30,
  double? distance,
}) => Activity(
  title: title,
  type: type,
  date: date,
  duration: minutes,
  distance: distance,
  createdAt: DateTime.now(),
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late DatabaseHelper db;
  setUp(() => db = DatabaseHelper(path: inMemoryDatabasePath));
  tearDown(() => db.close());

  group('activities', () {
    test('add, read, update, delete', () async {
      final service = ActivityService(db);

      final id = await service.add(
        _activity(
          'Run',
          DateTime(2026, 12, 1),
          type: ActivityType.running,
          distance: 5,
        ),
      );
      var saved = await service.getById(id);
      expect(saved?.title, 'Run');
      expect(saved?.distance, 5);

      await service.update(
        Activity(
          id: id,
          title: 'Long run',
          type: ActivityType.running,
          date: DateTime(2026, 12, 2),
          duration: 70,
          distance: 12,
          createdAt: DateTime(2026, 12, 1),
        ),
      );
      saved = await service.getById(id);
      expect(saved?.title, 'Long run');
      expect(saved?.duration, 70);
      expect(saved?.date, DateTime(2026, 12, 2));

      await service.delete(id);
      expect(await service.getById(id), isNull);
      expect(await service.getAll(), isEmpty);
    });

    test('updating a missing activity reports an error', () async {
      final ghost = Activity(
        id: 999,
        title: 'Ghost',
        type: ActivityType.gym,
        date: DateTime(2026, 1, 1),
        duration: 5,
        createdAt: DateTime(2026, 1, 1),
      );
      expect(
        ActivityService(db).update(ghost),
        throwsA(isA<DatabaseFailure>()),
      );
    });

    test('sorts newest/oldest and filters by type and date', () async {
      final service = ActivityService(db);
      await service.add(_activity('A', DateTime(2026, 12, 1)));
      await service.add(
        _activity(
          'B',
          DateTime(2026, 12, 3),
          type: ActivityType.running,
          distance: 3,
        ),
      );
      await service.add(_activity('C', DateTime(2026, 12, 2)));

      expect((await service.getAll()).map((a) => a.title), ['B', 'C', 'A']);
      expect((await service.getAll(newestFirst: false)).map((a) => a.title), [
        'A',
        'C',
        'B',
      ]);
      expect(
        (await service.getAll(type: ActivityType.gym)).map((a) => a.title),
        ['C', 'A'],
      );
      expect(
        (await service.getAll(date: DateTime(2026, 12, 2))).map((a) => a.title),
        ['C'],
      );
      expect(
        await service.getAll(
          type: ActivityType.running,
          date: DateTime(2026, 12, 1),
        ),
        isEmpty,
      );
    });

    test('quotes in user text are stored as text, not run as SQL', () async {
      final service = ActivityService(db);
      const nasty = "x'); DROP TABLE activities; --";
      await service.add(_activity(nasty, DateTime(2026, 12, 1)));

      final all = await service.getAll();
      expect(all.single.title, nasty);
    });

    test('stats come from stored records', () async {
      final service = ActivityService(db);
      await service.add(
        _activity('Today', DateTime(2026, 12, 16), minutes: 40),
      );
      await service.add(_activity('Old', DateTime(2026, 10, 1), minutes: 20));

      final stats = await service.getStats(now: DateTime(2026, 12, 16));
      expect(stats.totalCount, 2);
      expect(stats.totalMinutes, 60);
      expect(stats.todayCount, 1);
      expect(stats.monthCount, 1);
    });
  });

  group('measurements', () {
    test('add, read newest first, update, delete', () async {
      final service = MeasurementService(db);
      final first = await service.add(
        BodyMeasurement(weight: 80, recordedAt: DateTime(2026, 11, 1)),
      );
      await service.add(
        BodyMeasurement(
          weight: 78,
          height: 180,
          recordedAt: DateTime(2026, 12, 1),
        ),
      );

      var all = await service.getAll();
      expect(all.map((m) => m.weight), [78, 80]);
      expect(all.first.height, 180);

      await service.update(
        BodyMeasurement(
          id: first,
          weight: 79.5,
          bodyFat: 18,
          recordedAt: DateTime(2026, 11, 1),
        ),
      );
      all = await service.getAll(newestFirst: false);
      expect(all.first.weight, 79.5);
      expect(all.first.bodyFat, 18);

      await service.delete(first);
      expect((await service.getAll()).length, 1);
    });
  });

  group('profile', () {
    test(
      'is empty at first, then saved and replaced (still one row)',
      () async {
        final service = ProfileService(db);
        expect(await service.get(), isNull);

        final created = DateTime(2026, 1, 1);
        await service.save(UserProfile(name: 'Ata', createdAt: created));
        await service.save(
          UserProfile(
            name: 'Ata S.',
            height: 176,
            fitnessGoal: 'Run 10k',
            createdAt: created,
          ),
        );

        final profile = await service.get();
        expect(profile?.name, 'Ata S.');
        expect(profile?.height, 176);
        expect(profile?.fitnessGoal, 'Run 10k');
        expect(profile?.createdAt, created);
      },
    );
  });

  test('data persists after the database is closed and reopened', () async {
    final dir = Directory.systemTemp.createTempSync('fitlog_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = p.join(dir.path, 'fitlog.db');

    final first = DatabaseHelper(path: path);
    await ActivityService(first).add(_activity('Saved', DateTime(2026, 12, 1)));
    await first.close();

    final second = DatabaseHelper(path: path);
    addTearDown(second.close);
    final all = await ActivityService(second).getAll();
    expect(all.single.title, 'Saved');
  });

  migrationTests();

  test('writes bump the revision so screens can reload', () async {
    final before = db.revision.value;
    await ActivityService(db).add(_activity('A', DateTime(2026, 12, 1)));
    expect(db.revision.value, before + 1);
  });
}

void migrationTests() {
  test('upgrading a version 1 database keeps data and adds theme_mode', () async {
    final dir = Directory.systemTemp.createTempSync('fitlog_migrate');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = p.join(dir.path, 'old.db');

    // Build a database exactly as version 1 of the app created it.
    final old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE activities (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'title TEXT NOT NULL, type TEXT NOT NULL, date TEXT NOT NULL, '
            'duration INTEGER NOT NULL, distance REAL, calories INTEGER, '
            'notes TEXT, created_at TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE body_measurements (id INTEGER PRIMARY KEY '
            'AUTOINCREMENT, weight REAL NOT NULL, height REAL, body_fat REAL, '
            'recorded_at TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE user_profile (id INTEGER PRIMARY KEY, name TEXT, '
            'height REAL, fitness_goal TEXT, created_at TEXT)',
          );
          await db.insert('user_profile', {
            'id': 1,
            'name': 'Ata',
            'height': 175.0,
            'fitness_goal': 'Run 10k',
            'created_at': '2026-01-01T00:00:00.000',
          });
          await db.insert('activities', {
            'title': 'Old run',
            'type': 'running',
            'date': '2026-01-02',
            'duration': 30,
            'created_at': '2026-01-02T08:00:00.000',
          });
        },
      ),
    );
    await old.close();

    final helper = DatabaseHelper(path: path);
    addTearDown(helper.close);

    final profile = await ProfileService(helper).get();
    expect(profile?.name, 'Ata');
    expect(profile?.themeMode, isNull);
    expect((await ActivityService(helper).getAll()).single.title, 'Old run');

    await ProfileService(helper).saveThemeMode('dark');
    final updated = await ProfileService(helper).get();
    expect(updated?.themeMode, 'dark');
    expect(updated?.name, 'Ata'); // other fields untouched
    expect(updated?.fitnessGoal, 'Run 10k');
  });

  test('saveThemeMode works before a profile exists', () async {
    final db = DatabaseHelper(path: inMemoryDatabasePath);
    addTearDown(db.close);
    await ProfileService(db).saveThemeMode('light');
    expect((await ProfileService(db).get())?.themeMode, 'light');
  });
}
