import 'package:mobx/mobx.dart';
import 'package:hive/hive.dart';
import '../models/habit.dart';
import '../models/user.dart';
import '../models/achievement.dart';
import '../services/notification_service.dart';

part 'habit_store.g.dart';

/// MobX Store for managing habits and related state
/// Handles CRUD operations, streak calculations, and statistics
class HabitStore = _HabitStore with _$HabitStore;

abstract class _HabitStore with Store {
  final NotificationService _notificationService = NotificationService();
  late Box<Habit> _habitBox;
  late Box<User> _userBox;

  @observable
  ObservableList<Habit> habits = ObservableList<Habit>();

  @observable
  User? currentUser;

  @observable
  ObservableList<String> categories = ObservableList<String>.of([
    'Health',
    'Fitness',
    'Productivity',
    'Learning',
    'Mindfulness',
    'Social',
    'Finance',
    'Hobbies',
  ]);

  @observable
  String? selectedCategory;

  @observable
  HabitPriority? selectedPriority;

  /// Initialize the store
  @action
  Future<void> initialize(User user) async {
    currentUser = user;
    _habitBox = await Hive.openBox<Habit>('habits');
    _userBox = await Hive.openBox<User>('users');

    // Load habits for current user
    loadHabits();
  }

  /// Load all habits for the current user
  @action
  void loadHabits() {
    if (currentUser == null) return;

    final userHabits = _habitBox.values
        .where((habit) => habit.userId == currentUser!.id)
        .toList();

    // Sort by priority and creation date
    userHabits.sort((a, b) {
      final priorityComparison = b.priority.index.compareTo(a.priority.index);
      if (priorityComparison != 0) return priorityComparison;
      return b.createdDate.compareTo(a.createdDate);
    });

    // Clear and add to existing ObservableList instead of reassigning
    habits.clear();
    habits.addAll(userHabits);
  }

  /// Create a new habit
  @action
  Future<void> createHabit({
    required String name,
    required String description,
    required String category,
    required HabitFrequency frequency,
    required HabitPriority priority,
    required DateTime targetTime,
    bool notificationsEnabled = false,
  }) async {
    if (currentUser == null) return;

    final habitId = DateTime.now().millisecondsSinceEpoch.toString();
    final habit = Habit(
      id: habitId,
      name: name,
      description: description,
      category: category,
      frequency: frequency,
      priority: priority,
      targetTime: targetTime,
      createdDate: DateTime.now(),
      userId: currentUser!.id,
      notificationsEnabled: notificationsEnabled,
    );

    await _habitBox.put(habitId, habit);
    
    // Reload habits to update the observable list
    loadHabits();

    // Update user statistics
    currentUser!.totalHabitsCreated++;
    await _userBox.put(currentUser!.id, currentUser!);

    // Schedule notification if enabled
    if (notificationsEnabled) {
      await _notificationService.scheduleHabitReminder(habit);
    }

    // Check for achievements
    await _checkAchievements();
  }

  /// Update an existing habit
  @action
  Future<void> updateHabit(Habit habit) async {
    await _habitBox.put(habit.id, habit);
    
    // Reload habits to update the observable list
    loadHabits();

    // Update notification if enabled
    if (habit.notificationsEnabled) {
      await _notificationService.scheduleHabitReminder(habit);
    } else {
      await _notificationService.cancelHabitReminder(habit);
    }
  }

  /// Delete a habit
  @action
  Future<void> deleteHabit(String habitId) async {
    final habit = habits.firstWhere((h) => h.id == habitId);
    
    await _habitBox.delete(habitId);
    
    // Reload habits to update the observable list
    loadHabits();
    
    // Cancel notification
    await _notificationService.cancelHabitReminder(habit);
  }

  /// Mark habit as completed for today
  @action
  Future<void> markHabitCompleted(String habitId) async {
    final habit = habits.firstWhere((h) => h.id == habitId);
    
    habit.markAsCompleted();
    await _habitBox.put(habitId, habit);

    // Update user statistics
    if (currentUser != null) {
      currentUser!.totalCompletions++;
      await _userBox.put(currentUser!.id, currentUser!);
    }

    // Reload habits to update the observable list
    loadHabits();

    // Check for achievements
    await _checkAchievements();
  }

  /// Unmark habit completion for a specific date
  @action
  Future<void> unmarkHabitCompletion(String habitId, DateTime date) async {
    final habit = habits.firstWhere((h) => h.id == habitId);
    
    habit.unmarkCompletion(date);
    await _habitBox.put(habitId, habit);

    // Update user statistics
    if (currentUser != null && currentUser!.totalCompletions > 0) {
      currentUser!.totalCompletions--;
      await _userBox.put(currentUser!.id, currentUser!);
    }

    // Reload habits to update the observable list
    loadHabits();
  }

  /// Get habits filtered by category
  @computed
  List<Habit> get filteredHabits {
    if (selectedCategory == null && selectedPriority == null) {
      return habits;
    }

    return habits.where((habit) {
      bool matchesCategory = selectedCategory == null ||
          habit.category == selectedCategory;
      bool matchesPriority = selectedPriority == null ||
          habit.priority == selectedPriority;
      return matchesCategory && matchesPriority;
    }).toList();
  }

  /// Get total completion count
  @computed
  int get totalCompletions {
    return habits.fold(0, (sum, habit) => sum + habit.completedDates.length);
  }

  /// Get habits completed today
  @computed
  int get completedToday {
    return habits.where((habit) => habit.isCompletedToday()).length;
  }

  /// Get overall completion rate for last 30 days
  @computed
  double get overallCompletionRate {
    if (habits.isEmpty) return 0.0;

    final rates = habits.map((habit) => habit.getCompletionRate(30)).toList();
    final sum = rates.fold(0.0, (a, b) => a + b);
    return sum / habits.length;
  }

  /// Get current streak for all habits (highest)
  @computed
  int get maxCurrentStreak {
    if (habits.isEmpty) return 0;
    return habits.map((h) => h.currentStreak).reduce((a, b) => a > b ? a : b);
  }

  /// Get longest streak for all habits (highest)
  @computed
  int get maxLongestStreak {
    if (habits.isEmpty) return 0;
    return habits.map((h) => h.longestStreak).reduce((a, b) => a > b ? a : b);
  }

  /// Get weekly statistics (last 7 days)
  @computed
  Map<String, int> get weeklyStats {
    final now = DateTime.now();
    final stats = <String, int>{};

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.day}/${date.month}';
      
      int completions = 0;
      for (var habit in habits) {
        if (habit.completedDates.any((d) =>
            d.year == date.year &&
            d.month == date.month &&
            d.day == date.day)) {
          completions++;
        }
      }
      
      stats[dateKey] = completions;
    }

    return stats;
  }

  /// Get monthly statistics (last 30 days)
  @computed
  Map<String, int> get monthlyStats {
    final now = DateTime.now();
    final stats = <String, int>{};

    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.day}/${date.month}';
      
      int completions = 0;
      for (var habit in habits) {
        if (habit.completedDates.any((d) =>
            d.year == date.year &&
            d.month == date.month &&
            d.day == date.day)) {
          completions++;
        }
      }
      
      stats[dateKey] = completions;
    }

    return stats;
  }

  /// Set category filter
  @action
  void setSelectedCategory(String? category) {
    selectedCategory = category;
  }

  /// Set priority filter
  @action
  void setSelectedPriority(HabitPriority? priority) {
    selectedPriority = priority;
  }

  /// Add a custom category
  @action
  void addCategory(String category) {
    if (!categories.contains(category)) {
      categories.add(category);
    }
  }

  /// Check and unlock achievements
  Future<void> _checkAchievements() async {
    if (currentUser == null) return;

    final unlockedAchievements = <Achievement>[];

    // Check first habit
    if (currentUser!.totalHabitsCreated >= 1 &&
        !currentUser!.hasAchievement('first_habit')) {
      currentUser!.addAchievement('first_habit');
      unlockedAchievements.add(Achievement.allAchievements
          .firstWhere((a) => a.id == 'first_habit'));
    }

    // Check first completion
    if (currentUser!.totalCompletions >= 1 &&
        !currentUser!.hasAchievement('first_completion')) {
      currentUser!.addAchievement('first_completion');
      unlockedAchievements.add(Achievement.allAchievements
          .firstWhere((a) => a.id == 'first_completion'));
    }

    // Check streak achievements
    final maxStreak = maxCurrentStreak;
    if (maxStreak >= 7 && !currentUser!.hasAchievement('streak_7')) {
      currentUser!.addAchievement('streak_7');
      unlockedAchievements.add(
          Achievement.allAchievements.firstWhere((a) => a.id == 'streak_7'));
    }
    if (maxStreak >= 30 && !currentUser!.hasAchievement('streak_30')) {
      currentUser!.addAchievement('streak_30');
      unlockedAchievements.add(
          Achievement.allAchievements.firstWhere((a) => a.id == 'streak_30'));
    }
    if (maxStreak >= 100 && !currentUser!.hasAchievement('streak_100')) {
      currentUser!.addAchievement('streak_100');
      unlockedAchievements.add(
          Achievement.allAchievements.firstWhere((a) => a.id == 'streak_100'));
    }

    // Check completion count achievements
    final total = currentUser!.totalCompletions;
    if (total >= 100 && !currentUser!.hasAchievement('complete_100')) {
      currentUser!.addAchievement('complete_100');
      unlockedAchievements.add(Achievement.allAchievements
          .firstWhere((a) => a.id == 'complete_100'));
    }
    if (total >= 500 && !currentUser!.hasAchievement('complete_500')) {
      currentUser!.addAchievement('complete_500');
      unlockedAchievements.add(Achievement.allAchievements
          .firstWhere((a) => a.id == 'complete_500'));
    }
    if (total >= 1000 && !currentUser!.hasAchievement('complete_1000')) {
      currentUser!.addAchievement('complete_1000');
      unlockedAchievements.add(Achievement.allAchievements
          .firstWhere((a) => a.id == 'complete_1000'));
    }

    // Check ten habits achievement
    if (currentUser!.totalHabitsCreated >= 10 &&
        !currentUser!.hasAchievement('ten_habits')) {
      currentUser!.addAchievement('ten_habits');
      unlockedAchievements.add(Achievement.allAchievements
          .firstWhere((a) => a.id == 'ten_habits'));
    }

    // Save user if achievements were unlocked
    if (unlockedAchievements.isNotEmpty) {
      await _userBox.put(currentUser!.id, currentUser!);

      // Show achievement notifications
      for (var achievement in unlockedAchievements) {
        await _notificationService.showAchievementNotification(
          title: achievement.title,
          description: achievement.description,
        );
      }
    }
  }
}
