import 'package:hive/hive.dart';

part 'habit.g.dart';

/// Represents the frequency at which a habit should be performed
@HiveType(typeId: 2)
enum HabitFrequency {
  @HiveField(0)
  daily,
  @HiveField(1)
  weekly,
}

/// Represents the priority level of a habit
@HiveType(typeId: 3)
enum HabitPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
}

/// Model class representing a Habit
/// Uses Hive for local data persistence
@HiveType(typeId: 0)
class Habit extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  String category;

  @HiveField(4)
  HabitFrequency frequency;

  @HiveField(5)
  HabitPriority priority;

  @HiveField(6)
  DateTime targetTime;

  @HiveField(7)
  DateTime createdDate;

  @HiveField(8)
  List<DateTime> completedDates;

  @HiveField(9)
  int currentStreak;

  @HiveField(10)
  int longestStreak;

  @HiveField(11)
  String userId;

  @HiveField(12)
  bool notificationsEnabled;

  Habit({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.frequency,
    required this.priority,
    required this.targetTime,
    required this.createdDate,
    required this.userId,
    List<DateTime>? completedDates,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.notificationsEnabled = false,
  }) : completedDates = completedDates ?? [];

  /// Calculates the current streak based on completed dates
  /// Returns the number of consecutive days/weeks the habit has been completed
  int calculateCurrentStreak() {
    if (completedDates.isEmpty) return 0;

    final sortedDates = List<DateTime>.from(completedDates)
      ..sort((a, b) => b.compareTo(a)); // Sort descending

    int streak = 0;
    DateTime expectedDate = DateTime.now();

    for (var date in sortedDates) {
      // Normalize dates to ignore time component
      final normalizedDate = DateTime(date.year, date.month, date.day);
      final normalizedExpected =
          DateTime(expectedDate.year, expectedDate.month, expectedDate.day);

      if (frequency == HabitFrequency.daily) {
        // For daily habits, check if the date matches expected date
        if (normalizedDate.isAtSameMomentAs(normalizedExpected)) {
          streak++;
          expectedDate = expectedDate.subtract(const Duration(days: 1));
        } else if (normalizedDate
            .isAtSameMomentAs(normalizedExpected.subtract(const Duration(days: 1)))) {
          // Allow for today not being completed yet
          expectedDate = expectedDate.subtract(const Duration(days: 1));
        } else {
          break; // Streak broken
        }
      } else {
        // For weekly habits, check if dates are within a week of each other
        final difference = normalizedExpected.difference(normalizedDate).inDays;
        if (difference >= 0 && difference <= 7) {
          streak++;
          expectedDate = expectedDate.subtract(const Duration(days: 7));
        } else {
          break;
        }
      }
    }

    return streak;
  }

  /// Marks the habit as completed for today
  /// Updates current and longest streaks accordingly
  void markAsCompleted() {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    // Check if already completed today
    final alreadyCompleted = completedDates.any((date) {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      return normalizedDate.isAtSameMomentAs(normalizedToday);
    });

    if (!alreadyCompleted) {
      completedDates.add(normalizedToday);
      currentStreak = calculateCurrentStreak();
      
      // Update longest streak if current streak is higher
      if (currentStreak > longestStreak) {
        longestStreak = currentStreak;
      }
    }
  }

  /// Unmarks the habit for a specific date
  void unmarkCompletion(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    completedDates.removeWhere((d) {
      final normalizedD = DateTime(d.year, d.month, d.day);
      return normalizedD.isAtSameMomentAs(normalizedDate);
    });
    currentStreak = calculateCurrentStreak();
  }

  /// Checks if the habit is completed today
  bool isCompletedToday() {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    return completedDates.any((date) {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      return normalizedDate.isAtSameMomentAs(normalizedToday);
    });
  }

  /// Calculates completion rate for a given period
  /// Returns a percentage (0.0 to 1.0)
  double getCompletionRate(int days) {
    if (days <= 0) return 0.0;

    final now = DateTime.now();
    final startDate = now.subtract(Duration(days: days));

    int expectedCompletions = days;
    int actualCompletions = completedDates.where((date) {
      return date.isAfter(startDate) && date.isBefore(now.add(const Duration(days: 1)));
    }).length;

    return actualCompletions / expectedCompletions;
  }

  /// Creates a copy of the habit with updated fields
  Habit copyWith({
    String? name,
    String? description,
    String? category,
    HabitFrequency? frequency,
    HabitPriority? priority,
    DateTime? targetTime,
    bool? notificationsEnabled,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      priority: priority ?? this.priority,
      targetTime: targetTime ?? this.targetTime,
      createdDate: createdDate,
      userId: userId,
      completedDates: completedDates,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
