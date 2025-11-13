/// Represents different types of achievements
enum AchievementType {
  firstHabit,
  firstCompletion,
  streak7,
  streak30,
  streak100,
  complete100,
  complete500,
  complete1000,
  tenHabits,
  perfectWeek,
  perfectMonth,
}

/// Model class representing an Achievement
class Achievement {
  final String id;
  final AchievementType type;
  final String title;
  final String description;
  final String icon;
  final int requiredValue;

  const Achievement({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.requiredValue,
  });

  /// Predefined achievements
  static const List<Achievement> allAchievements = [
    Achievement(
      id: 'first_habit',
      type: AchievementType.firstHabit,
      title: 'Getting Started',
      description: 'Create your first habit',
      icon: '🌱',
      requiredValue: 1,
    ),
    Achievement(
      id: 'first_completion',
      type: AchievementType.firstCompletion,
      title: 'First Step',
      description: 'Complete a habit for the first time',
      icon: '✅',
      requiredValue: 1,
    ),
    Achievement(
      id: 'streak_7',
      type: AchievementType.streak7,
      title: 'Week Warrior',
      description: 'Maintain a 7-day streak',
      icon: '🔥',
      requiredValue: 7,
    ),
    Achievement(
      id: 'streak_30',
      type: AchievementType.streak30,
      title: 'Month Master',
      description: 'Maintain a 30-day streak',
      icon: '💪',
      requiredValue: 30,
    ),
    Achievement(
      id: 'streak_100',
      type: AchievementType.streak100,
      title: 'Century Champion',
      description: 'Maintain a 100-day streak',
      icon: '🏆',
      requiredValue: 100,
    ),
    Achievement(
      id: 'complete_100',
      type: AchievementType.complete100,
      title: 'Centurion',
      description: 'Complete 100 habits',
      icon: '💯',
      requiredValue: 100,
    ),
    Achievement(
      id: 'complete_500',
      type: AchievementType.complete500,
      title: 'Elite Performer',
      description: 'Complete 500 habits',
      icon: '⭐',
      requiredValue: 500,
    ),
    Achievement(
      id: 'complete_1000',
      type: AchievementType.complete1000,
      title: 'Legend',
      description: 'Complete 1000 habits',
      icon: '👑',
      requiredValue: 1000,
    ),
    Achievement(
      id: 'ten_habits',
      type: AchievementType.tenHabits,
      title: 'Habit Collector',
      description: 'Create 10 different habits',
      icon: '📚',
      requiredValue: 10,
    ),
    Achievement(
      id: 'perfect_week',
      type: AchievementType.perfectWeek,
      title: 'Perfect Week',
      description: 'Complete all habits for a week',
      icon: '🎯',
      requiredValue: 7,
    ),
    Achievement(
      id: 'perfect_month',
      type: AchievementType.perfectMonth,
      title: 'Perfect Month',
      description: 'Complete all habits for a month',
      icon: '🌟',
      requiredValue: 30,
    ),
  ];

  /// Get achievement by ID
  static Achievement? getById(String id) {
    try {
      return allAchievements.firstWhere((achievement) => achievement.id == id);
    } catch (e) {
      return null;
    }
  }
}
