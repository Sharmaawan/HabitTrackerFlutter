import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitprototype/models/habit.dart';
import 'package:habitprototype/widgets/habit_card.dart';

/// Widget tests for HabitCard component
void main() {
  group('HabitCard Widget Tests', () {
    late Habit testHabit;

    setUp(() {
      testHabit = Habit(
        id: 'test_1',
        name: 'Morning Exercise',
        description: '30 minutes of cardio',
        category: 'Fitness',
        frequency: HabitFrequency.daily,
        priority: HabitPriority.high,
        targetTime: DateTime(2024, 1, 1, 9, 0),
        createdDate: DateTime.now(),
        userId: 'user_1',
        currentStreak: 5,
        longestStreak: 10,
        completedDates: [],
      );
    });

    testWidgets('HabitCard displays habit name and description', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              onTap: () {},
              onComplete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Morning Exercise'), findsOneWidget);
      expect(find.text('30 minutes of cardio'), findsOneWidget);
    });

    testWidgets('HabitCard displays category badge', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              onTap: () {},
              onComplete: () {},
            ),
          ),
        ),
      );

      expect(find.text('Fitness'), findsOneWidget);
    });

    testWidgets('HabitCard displays streak information', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              onTap: () {},
              onComplete: () {},
            ),
          ),
        ),
      );

      expect(find.text('5'), findsOneWidget); // Current streak
      expect(find.text('10'), findsOneWidget); // Best streak
    });

    testWidgets('HabitCard completion checkbox is interactive', (WidgetTester tester) async {
      bool completeCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              onTap: () {},
              onComplete: () {
                completeCalled = true;
              },
            ),
          ),
        ),
      );

      // Find and tap the completion checkbox area
      final checkboxFinder = find.byType(GestureDetector).last;
      await tester.tap(checkboxFinder);
      await tester.pump();

      expect(completeCalled, true);
    });

    testWidgets('HabitCard shows completed state correctly', (WidgetTester tester) async {
      // Mark habit as completed today
      final today = DateTime.now();
      testHabit.completedDates.add(DateTime(today.year, today.month, today.day));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              onTap: () {},
              onComplete: () {},
            ),
          ),
        ),
      );

      await tester.pump();

      // Verify the card renders (checking structure)
      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('HabitCard onTap callback is triggered', (WidgetTester tester) async {
      bool tapCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              onTap: () {
                tapCalled = true;
              },
              onComplete: () {},
            ),
          ),
        ),
      );

      // Tap the card
      await tester.tap(find.byType(InkWell));
      await tester.pump();

      expect(tapCalled, true);
    });

    testWidgets('HabitCard displays priority badge', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              onTap: () {},
              onComplete: () {},
            ),
          ),
        ),
      );

      expect(find.text('HIGH'), findsOneWidget);
    });

    testWidgets('HabitCard shows target time', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HabitCard(
              habit: testHabit,
              onTap: () {},
              onComplete: () {},
            ),
          ),
        ),
      );

      // The time should be displayed
      expect(find.textContaining('9:00'), findsOneWidget);
    });
  });
}
