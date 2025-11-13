import 'package:hive/hive.dart';

part 'user.g.dart';

/// Model class representing a User
@HiveType(typeId: 1)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String email;

  @HiveField(2)
  String passwordHash;

  @HiveField(3)
  String name;

  @HiveField(4)
  DateTime createdDate;

  @HiveField(5)
  List<String> achievementIds;

  @HiveField(6)
  int totalHabitsCreated;

  @HiveField(7)
  int totalCompletions;

  User({
    required this.id,
    required this.email,
    required this.passwordHash,
    required this.name,
    required this.createdDate,
    this.achievementIds = const [],
    this.totalHabitsCreated = 0,
    this.totalCompletions = 0,
  });

  /// Adds an achievement to the user's collection
  void addAchievement(String achievementId) {
    if (!achievementIds.contains(achievementId)) {
      achievementIds.add(achievementId);
    }
  }

  /// Checks if user has a specific achievement
  bool hasAchievement(String achievementId) {
    return achievementIds.contains(achievementId);
  }
}
