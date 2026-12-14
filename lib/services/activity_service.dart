import '../core/constants/activity_types.dart';
import '../core/database/database_helper.dart';
import '../core/utils/activity_stats.dart';
import '../core/utils/formatters.dart';
import '../models/activity.dart';

/// Application logic for activities. Screens call this; it calls the database.
class ActivityService {
  ActivityService([DatabaseHelper? db]) : _db = db ?? DatabaseHelper.instance;

  static const String _table = 'activities';
  final DatabaseHelper _db;

  Future<int> add(Activity activity) => _db.insert(_table, activity.toMap());

  Future<void> update(Activity activity) async {
    final id = activity.id;
    if (id == null) {
      throw ArgumentError('Cannot update an activity without an id');
    }
    final changed = await _db.update(_table, activity.toMap(), id);
    if (changed == 0) {
      throw const DatabaseFailure('This activity no longer exists.');
    }
  }

  Future<void> delete(int id) => _db.delete(_table, id);

  Future<Activity?> getById(int id) async {
    final rows = await _db.query(_table, where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Activity.fromMap(rows.first);
  }

  /// All activities, optionally narrowed to one [type] and/or one [date].
  Future<List<Activity>> getAll({
    ActivityType? type,
    DateTime? date,
    bool newestFirst = true,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    if (type != null) {
      where.add('type = ?');
      args.add(type.name);
    }
    if (date != null) {
      where.add('date = ?');
      args.add(toDbDate(date));
    }
    // The direction comes from a bool, never from user text.
    final dir = newestFirst ? 'DESC' : 'ASC';
    final rows = await _db.query(
      _table,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date $dir, created_at $dir, id $dir',
    );
    return rows.map(Activity.fromMap).toList();
  }

  Future<ActivityStats> getStats({DateTime? now}) async =>
      ActivityStats.from(await getAll(), now ?? DateTime.now());
}
