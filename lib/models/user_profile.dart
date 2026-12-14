/// The single user's profile (one row, id = 1, in `user_profile`).
class UserProfile {
  const UserProfile({
    this.id = singleProfileId,
    this.name,
    this.height,
    this.fitnessGoal,
    required this.createdAt,
    this.themeMode,
  });

  /// There is only ever one profile, so it always uses this id.
  static const int singleProfileId = 1;

  final int id;
  final String? name;

  /// Centimetres.
  final double? height;
  final String? fitnessGoal;
  final DateTime createdAt;

  /// 'system', 'light' or 'dark' (null = system).
  final String? themeMode;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'height': height,
    'fitness_goal': fitnessGoal,
    'created_at': createdAt.toIso8601String(),
    'theme_mode': themeMode,
  };

  factory UserProfile.fromMap(Map<String, Object?> map) => UserProfile(
    id: map['id'] as int,
    name: map['name'] as String?,
    height: (map['height'] as num?)?.toDouble(),
    fitnessGoal: map['fitness_goal'] as String?,
    createdAt: DateTime.parse(map['created_at'] as String),
    themeMode: map['theme_mode'] as String?,
  );
}
