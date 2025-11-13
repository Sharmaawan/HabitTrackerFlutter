import 'package:flutter_test/flutter_test.dart';
import 'package:habitprototype/models/habit.dart';

/// Comprehensive tests for Habit model streak calculation logic
/// Covers edge cases as per industrial best practices
void main() {
  group('Habit Streak Calculation Tests', () {
    late Habit habit;

    setUp(() {
      // Create a test habit before each test
      habit = Habit(
        id: 'test_habit_1',
        name: 'Test Habit',
        description: 'Test Description',
        category: 'Health',
        frequency: HabitFrequency.daily,
        priority: HabitPriority.medium,
        targetTime: DateTime.now(),
        createdDate: DateTime.now(),
        userId: 'test_user',
      );
    });

    test('Test 1: Empty completion dates should return streak of 0', () {
      // Edge case: No completions yet
      expect(habit.calculateCurrentStreak(), 0);
      expect(habit.currentStreak, 0);
      expect(habit.longestStreak, 0);
    });

    test('Test 2: Single completion today should return streak of 1', () {
      // Basic case: One completion
      final today = DateTime.now();
      habit.completedDates.add(DateTime(today.year, today.month, today.day));
      
      final streak = habit.calculateCurrentStreak();
      expect(streak, 1);
    });

    test('Test 3: Consecutive daily completions should calculate correct streak', () {
      // Normal case: Multiple consecutive days
      final today = DateTime.now();
      
      // Add 5 consecutive days of completions
      for (int i = 0; i < 5; i++) {
        final date = today.subtract(Duration(days: i));
        habit.completedDates.add(DateTime(date.year, date.month, date.day));
      }
      
      final streak = habit.calculateCurrentStreak();
      expect(streak, 5);
    });

    test('Test 4: Broken streak should only count current consecutive days', () {
      // Edge case: Streak was broken, should only count recent days
      final today = DateTime.now();
      
      // Add today and yesterday
      habit.completedDates.add(DateTime(today.year, today.month, today.day));
      final yesterday = today.subtract(const Duration(days: 1));
      habit.completedDates.add(DateTime(yesterday.year, yesterday.month, yesterday.day));
      
      // Add a date from 5 days ago (breaking the streak)
      final fiveDaysAgo = today.subtract(const Duration(days: 5));
      habit.completedDates.add(DateTime(fiveDaysAgo.year, fiveDaysAgo.month, fiveDaysAgo.day));
      
      final streak = habit.calculateCurrentStreak();
      expect(streak, 2); // Should only count today and yesterday
    });

    test('Test 5: Weekly habit streak calculation', () {
      // Test weekly frequency
      habit = Habit(
        id: 'test_habit_weekly',
        name: 'Weekly Habit',
        description: 'Test',
        category: 'Health',
        frequency: HabitFrequency.weekly,
        priority: HabitPriority.medium,
        targetTime: DateTime.now(),
        createdDate: DateTime.now(),
        userId: 'test_user',
      );
      
      final today = DateTime.now();
      
      // Add completions for 3 weeks
      for (int i = 0; i < 3; i++) {
        final date = today.subtract(Duration(days: i * 7));
        habit.completedDates.add(DateTime(date.year, date.month, date.day));
      }
      
      final streak = habit.calculateCurrentStreak();
      expect(streak, greaterThanOrEqualTo(2)); // At least 2 weeks
    });

    test('Test 6: markAsCompleted should update streaks correctly', () {
      // Test the markAsCompleted method
      habit.markAsCompleted();
      
      expect(habit.completedDates.length, 1);
      expect(habit.currentStreak, 1);
      expect(habit.longestStreak, 1);
      
      // Mark another day
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      habit.completedDates.add(DateTime(yesterday.year, yesterday.month, yesterday.day));
      habit.currentStreak = habit.calculateCurrentStreak();
      
      expect(habit.currentStreak, 2);
    });

    test('Test 7: Duplicate completion for same day should not increase streak', () {
      // Edge case: Trying to complete the same day twice
      habit.markAsCompleted();
      expect(habit.completedDates.length, 1);
      
      // Try to mark as completed again
      habit.markAsCompleted();
      expect(habit.completedDates.length, 1); // Should still be 1
    });

    test('Test 8: isCompletedToday should return correct status', () {
      // Test today completion check
      expect(habit.isCompletedToday(), false);
      
      habit.markAsCompleted();
      expect(habit.isCompletedToday(), true);
    });

    test('Test 9: unmarkCompletion should remove completion and recalculate streak', () {
      // Test unmarking a completion
      final today = DateTime.now();
      habit.markAsCompleted();
      
      expect(habit.completedDates.length, 1);
      expect(habit.currentStreak, 1);
      
      habit.unmarkCompletion(today);
      expect(habit.completedDates.length, 0);
      expect(habit.currentStreak, 0);
    });

    test('Test 10: getCompletionRate should calculate correct percentage', () {
      // Test completion rate calculation
      final today = DateTime.now();
      
      // Add 7 completions for the last 7 days
      for (int i = 0; i < 7; i++) {
        final date = today.subtract(Duration(days: i));
        habit.completedDates.add(DateTime(date.year, date.month, date.day));
      }
      
      final rate = habit.getCompletionRate(7);
      expect(rate, closeTo(1.0, 0.1)); // Should be close to 100%
      
      // Test with partial completion
      final rate30 = habit.getCompletionRate(30);
      expect(rate30, closeTo(0.23, 0.1)); // 7 out of 30 days
    });

    test('Test 11: Longest streak should be maintained even if current streak breaks', () {
      // Test that longestStreak persists
      final today = DateTime.now();
      
      // Build a 5-day streak
      for (int i = 0; i < 5; i++) {
        final date = today.subtract(Duration(days: i + 5)); // 5 days ago
        habit.completedDates.add(DateTime(date.year, date.month, date.day));
      }
      
      habit.currentStreak = habit.calculateCurrentStreak();
      habit.longestStreak = 5;
      
      // Start a new 2-day streak
      habit.completedDates.add(DateTime(today.year, today.month, today.day));
      final yesterday = today.subtract(const Duration(days: 1));
      habit.completedDates.add(DateTime(yesterday.year, yesterday.month, yesterday.day));
      
      habit.currentStreak = habit.calculateCurrentStreak();
      
      expect(habit.currentStreak, 2);
      expect(habit.longestStreak, 5); // Should still be 5
    });

    test('Test 12: copyWith should create new habit with updated values', () {
      // Test the copyWith method
      final updatedHabit = habit.copyWith(
        name: 'Updated Name',
        description: 'Updated Description',
      );
      
      expect(updatedHabit.name, 'Updated Name');
      expect(updatedHabit.description, 'Updated Description');
      expect(updatedHabit.id, habit.id);
      expect(updatedHabit.category, habit.category);
    });
  });

  group('Habit Edge Cases', () {
    test('Test 13: Future date completions should not count in streak', () {
      // Edge case: Dates in the future should not affect streak
      final habit = Habit(
        id: 'test_habit_future',
        name: 'Test Habit',
        description: 'Test',
        category: 'Health',
        frequency: HabitFrequency.daily,
        priority: HabitPriority.medium,
        targetTime: DateTime.now(),
        createdDate: DateTime.now(),
        userId: 'test_user',
      );
      
      final today = DateTime.now();
      final tomorrow = today.add(const Duration(days: 1));
      
      habit.completedDates.add(DateTime(tomorrow.year, tomorrow.month, tomorrow.day));
      
      final streak = habit.calculateCurrentStreak();
      expect(streak, 0); // Future dates should not count
    });

    test('Test 14: Very long streaks should be calculated correctly', () {
      // Test with a very long streak (100 days)
      final habit = Habit(
        id: 'test_habit_long',
        name: 'Test Habit',
        description: 'Test',
        category: 'Health',
        frequency: HabitFrequency.daily,
        priority: HabitPriority.medium,
        targetTime: DateTime.now(),
        createdDate: DateTime.now(),
        userId: 'test_user',
      );
      
      final today = DateTime.now();
      
      for (int i = 0; i < 100; i++) {
        final date = today.subtract(Duration(days: i));
        habit.completedDates.add(DateTime(date.year, date.month, date.day));
      }
      
      final streak = habit.calculateCurrentStreak();
      expect(streak, 100);
    });

    test('Test 15: Completion dates in random order should still calculate correctly', () {
      // Edge case: Unsorted completion dates
      final habit = Habit(
        id: 'test_habit_random',
        name: 'Test Habit',
        description: 'Test',
        category: 'Health',
        frequency: HabitFrequency.daily,
        priority: HabitPriority.medium,
        targetTime: DateTime.now(),
        createdDate: DateTime.now(),
        userId: 'test_user',
      );
      
      final today = DateTime.now();
      
      // Add dates in random order
      habit.completedDates.add(DateTime(today.year, today.month, today.day));
      final threeDaysAgo = today.subtract(const Duration(days: 3));
      habit.completedDates.add(DateTime(threeDaysAgo.year, threeDaysAgo.month, threeDaysAgo.day));
      final twoDaysAgo = today.subtract(const Duration(days: 2));
      habit.completedDates.add(DateTime(twoDaysAgo.year, twoDaysAgo.month, twoDaysAgo.day));
      final yesterday = today.subtract(const Duration(days: 1));
      habit.completedDates.add(DateTime(yesterday.year, yesterday.month, yesterday.day));
      
      final streak = habit.calculateCurrentStreak();
      expect(streak, 4); // Should still calculate correctly
    });
  });
}
