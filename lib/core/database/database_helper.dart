import 'package:material_ui/material_ui.dart' show ValueNotifier;
import 'package:path/path.dart' show join;
import 'package:sqflite/sqflite.dart';

/// A database problem with a message that is safe to show to the user.
class DatabaseFailure implements Exception {
  const DatabaseFailure(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// Owns the SQLite database: opens it, creates the tables and runs
/// generic CRUD. Services use this class; screens never touch SQL.
///
/// Every query uses `?` placeholders (via whereArgs / values maps), so user
/// input is never pasted into SQL text.
class DatabaseHelper {
  /// Pass [path] to use a different file (tests use [inMemoryDatabasePath]).
  DatabaseHelper({this.path});

  /// The database the app uses. Tests may replace it.
  static DatabaseHelper instance = DatabaseHelper();

  /// Bump this and add a step in [_onUpgrade] whenever the schema changes.
  static const int _version = 2;
  static const String _fileName = 'fitlog.db';

  final String? path;
  Future<Database>? _opening;

  /// Increases after every write. Screens listen to it and reload, so a change
  /// made on one screen shows up on the others.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Future<Database> _database() async {
    try {
      return await (_opening ??= _open());
    } catch (_) {
      _opening = null; // let the next call try again
      rethrow;
    }
  }

  Future<Database> _open() async {
    final dbPath = path ?? join(await getDatabasesPath(), _fileName);
    return openDatabase(
      dbPath,
      version: _version,
      singleInstance: false,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        date TEXT NOT NULL,
        duration INTEGER NOT NULL,
        distance REAL,
        calories INTEGER,
        notes TEXT,
        created_at TEXT NOT NULL
      )''');
    await db.execute('CREATE INDEX idx_activities_date ON activities(date)');
    // `height` is an addition to the original brief: the measurement form
    // records weight, height and date.
    await db.execute('''
      CREATE TABLE body_measurements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        weight REAL NOT NULL,
        height REAL,
        body_fat REAL,
        recorded_at TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY,
        name TEXT,
        height REAL,
        fitness_goal TEXT,
        created_at TEXT,
        theme_mode TEXT
      )''');
  }

  /// Future schema changes go here, one `if` per version, using ALTER TABLE
  /// (never DROP TABLE) so existing user data is preserved. Example:
  ///   if (oldVersion < 2) {
  ///     await db.execute('ALTER TABLE activities ADD COLUMN heart_rate INTEGER');
  ///   }
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // v2: remember the chosen light/dark mode. Existing rows are kept.
      await db.execute('ALTER TABLE user_profile ADD COLUMN theme_mode TEXT');
    }
  }

  /// Runs [body] and turns any database/file error into a [DatabaseFailure].
  Future<T> _run<T>(String action, Future<T> Function(Database db) body) async {
    try {
      return await body(await _database());
    } on Exception catch (e) {
      throw DatabaseFailure('Could not $action. Please try again.', e);
    }
  }

  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    ConflictAlgorithm? conflictAlgorithm,
  }) => _run('save your data', (db) async {
    final id = await db.insert(
      table,
      values,
      conflictAlgorithm: conflictAlgorithm,
    );
    revision.value++;
    return id;
  });

  Future<List<Map<String, Object?>>> query(
    String table, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) => _run(
    'load your data',
    (db) =>
        db.query(table, where: where, whereArgs: whereArgs, orderBy: orderBy),
  );

  /// Returns how many rows changed (0 if the id does not exist).
  Future<int> update(String table, Map<String, Object?> values, int id) =>
      _run('save your changes', (db) async {
        final count = await db.update(
          table,
          values,
          where: 'id = ?',
          whereArgs: [id],
        );
        revision.value++;
        return count;
      });

  Future<int> delete(String table, int id) =>
      _run('delete the item', (db) async {
        final count = await db.delete(table, where: 'id = ?', whereArgs: [id]);
        revision.value++;
        return count;
      });

  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening != null) await (await opening).close();
  }
}
