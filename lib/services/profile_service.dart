import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

import '../core/database/database_helper.dart';
import '../models/user_profile.dart';

/// Application logic for the single user profile.
class ProfileService {
  ProfileService([DatabaseHelper? db]) : _db = db ?? DatabaseHelper.instance;

  static const String _table = 'user_profile';
  final DatabaseHelper _db;

  /// Null until the user has saved a profile once.
  Future<UserProfile?> get() async {
    final rows = await _db.query(
      _table,
      where: 'id = ?',
      whereArgs: [UserProfile.singleProfileId],
    );
    return rows.isEmpty ? null : UserProfile.fromMap(rows.first);
  }

  /// Creates the profile, or replaces it if it already exists.
  Future<void> save(UserProfile profile) => _db.insert(
    _table,
    profile.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  /// Stores only the light/dark choice, keeping the other profile fields.
  Future<void> saveThemeMode(String mode) async {
    final existing = await get();
    await save(
      UserProfile(
        name: existing?.name,
        height: existing?.height,
        fitnessGoal: existing?.fitnessGoal,
        createdAt: existing?.createdAt ?? DateTime.now(),
        themeMode: mode,
      ),
    );
  }
}
