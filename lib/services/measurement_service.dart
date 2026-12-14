import '../core/database/database_helper.dart';
import '../models/body_measurement.dart';

/// Application logic for body measurements.
class MeasurementService {
  MeasurementService([DatabaseHelper? db])
    : _db = db ?? DatabaseHelper.instance;

  static const String _table = 'body_measurements';
  final DatabaseHelper _db;

  Future<int> add(BodyMeasurement m) => _db.insert(_table, m.toMap());

  Future<void> update(BodyMeasurement m) async {
    final id = m.id;
    if (id == null) {
      throw ArgumentError('Cannot update a measurement without an id');
    }
    final changed = await _db.update(_table, m.toMap(), id);
    if (changed == 0) {
      throw const DatabaseFailure('This measurement no longer exists.');
    }
  }

  Future<void> delete(int id) => _db.delete(_table, id);

  Future<List<BodyMeasurement>> getAll({bool newestFirst = true}) async {
    final dir = newestFirst ? 'DESC' : 'ASC';
    final rows = await _db.query(_table, orderBy: 'recorded_at $dir, id $dir');
    return rows.map(BodyMeasurement.fromMap).toList();
  }
}
