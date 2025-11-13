// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$HabitStore on _HabitStore, Store {
  Computed<List<Habit>>? _$filteredHabitsComputed;

  @override
  List<Habit> get filteredHabits => (_$filteredHabitsComputed ??=
          Computed<List<Habit>>(() => super.filteredHabits,
              name: '_HabitStore.filteredHabits'))
      .value;
  Computed<int>? _$totalCompletionsComputed;

  @override
  int get totalCompletions => (_$totalCompletionsComputed ??= Computed<int>(
          () => super.totalCompletions,
          name: '_HabitStore.totalCompletions'))
      .value;
  Computed<int>? _$completedTodayComputed;

  @override
  int get completedToday =>
      (_$completedTodayComputed ??= Computed<int>(() => super.completedToday,
              name: '_HabitStore.completedToday'))
          .value;
  Computed<double>? _$overallCompletionRateComputed;

  @override
  double get overallCompletionRate => (_$overallCompletionRateComputed ??=
          Computed<double>(() => super.overallCompletionRate,
              name: '_HabitStore.overallCompletionRate'))
      .value;
  Computed<int>? _$maxCurrentStreakComputed;

  @override
  int get maxCurrentStreak => (_$maxCurrentStreakComputed ??= Computed<int>(
          () => super.maxCurrentStreak,
          name: '_HabitStore.maxCurrentStreak'))
      .value;
  Computed<int>? _$maxLongestStreakComputed;

  @override
  int get maxLongestStreak => (_$maxLongestStreakComputed ??= Computed<int>(
          () => super.maxLongestStreak,
          name: '_HabitStore.maxLongestStreak'))
      .value;
  Computed<Map<String, int>>? _$weeklyStatsComputed;

  @override
  Map<String, int> get weeklyStats => (_$weeklyStatsComputed ??=
          Computed<Map<String, int>>(() => super.weeklyStats,
              name: '_HabitStore.weeklyStats'))
      .value;
  Computed<Map<String, int>>? _$monthlyStatsComputed;

  @override
  Map<String, int> get monthlyStats => (_$monthlyStatsComputed ??=
          Computed<Map<String, int>>(() => super.monthlyStats,
              name: '_HabitStore.monthlyStats'))
      .value;

  late final _$habitsAtom = Atom(name: '_HabitStore.habits', context: context);

  @override
  ObservableList<Habit> get habits {
    _$habitsAtom.reportRead();
    return super.habits;
  }

  @override
  set habits(ObservableList<Habit> value) {
    _$habitsAtom.reportWrite(value, super.habits, () {
      super.habits = value;
    });
  }

  late final _$currentUserAtom =
      Atom(name: '_HabitStore.currentUser', context: context);

  @override
  User? get currentUser {
    _$currentUserAtom.reportRead();
    return super.currentUser;
  }

  @override
  set currentUser(User? value) {
    _$currentUserAtom.reportWrite(value, super.currentUser, () {
      super.currentUser = value;
    });
  }

  late final _$categoriesAtom =
      Atom(name: '_HabitStore.categories', context: context);

  @override
  ObservableList<String> get categories {
    _$categoriesAtom.reportRead();
    return super.categories;
  }

  @override
  set categories(ObservableList<String> value) {
    _$categoriesAtom.reportWrite(value, super.categories, () {
      super.categories = value;
    });
  }

  late final _$selectedCategoryAtom =
      Atom(name: '_HabitStore.selectedCategory', context: context);

  @override
  String? get selectedCategory {
    _$selectedCategoryAtom.reportRead();
    return super.selectedCategory;
  }

  @override
  set selectedCategory(String? value) {
    _$selectedCategoryAtom.reportWrite(value, super.selectedCategory, () {
      super.selectedCategory = value;
    });
  }

  late final _$selectedPriorityAtom =
      Atom(name: '_HabitStore.selectedPriority', context: context);

  @override
  HabitPriority? get selectedPriority {
    _$selectedPriorityAtom.reportRead();
    return super.selectedPriority;
  }

  @override
  set selectedPriority(HabitPriority? value) {
    _$selectedPriorityAtom.reportWrite(value, super.selectedPriority, () {
      super.selectedPriority = value;
    });
  }

  late final _$initializeAsyncAction =
      AsyncAction('_HabitStore.initialize', context: context);

  @override
  Future<void> initialize(User user) {
    return _$initializeAsyncAction.run(() => super.initialize(user));
  }

  late final _$createHabitAsyncAction =
      AsyncAction('_HabitStore.createHabit', context: context);

  @override
  Future<void> createHabit(
      {required String name,
      required String description,
      required String category,
      required HabitFrequency frequency,
      required HabitPriority priority,
      required DateTime targetTime,
      bool notificationsEnabled = false}) {
    return _$createHabitAsyncAction.run(() => super.createHabit(
        name: name,
        description: description,
        category: category,
        frequency: frequency,
        priority: priority,
        targetTime: targetTime,
        notificationsEnabled: notificationsEnabled));
  }

  late final _$updateHabitAsyncAction =
      AsyncAction('_HabitStore.updateHabit', context: context);

  @override
  Future<void> updateHabit(Habit habit) {
    return _$updateHabitAsyncAction.run(() => super.updateHabit(habit));
  }

  late final _$deleteHabitAsyncAction =
      AsyncAction('_HabitStore.deleteHabit', context: context);

  @override
  Future<void> deleteHabit(String habitId) {
    return _$deleteHabitAsyncAction.run(() => super.deleteHabit(habitId));
  }

  late final _$markHabitCompletedAsyncAction =
      AsyncAction('_HabitStore.markHabitCompleted', context: context);

  @override
  Future<void> markHabitCompleted(String habitId) {
    return _$markHabitCompletedAsyncAction
        .run(() => super.markHabitCompleted(habitId));
  }

  late final _$unmarkHabitCompletionAsyncAction =
      AsyncAction('_HabitStore.unmarkHabitCompletion', context: context);

  @override
  Future<void> unmarkHabitCompletion(String habitId, DateTime date) {
    return _$unmarkHabitCompletionAsyncAction
        .run(() => super.unmarkHabitCompletion(habitId, date));
  }

  late final _$_HabitStoreActionController =
      ActionController(name: '_HabitStore', context: context);

  @override
  void loadHabits() {
    final _$actionInfo = _$_HabitStoreActionController.startAction(
        name: '_HabitStore.loadHabits');
    try {
      return super.loadHabits();
    } finally {
      _$_HabitStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSelectedCategory(String? category) {
    final _$actionInfo = _$_HabitStoreActionController.startAction(
        name: '_HabitStore.setSelectedCategory');
    try {
      return super.setSelectedCategory(category);
    } finally {
      _$_HabitStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSelectedPriority(HabitPriority? priority) {
    final _$actionInfo = _$_HabitStoreActionController.startAction(
        name: '_HabitStore.setSelectedPriority');
    try {
      return super.setSelectedPriority(priority);
    } finally {
      _$_HabitStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void addCategory(String category) {
    final _$actionInfo = _$_HabitStoreActionController.startAction(
        name: '_HabitStore.addCategory');
    try {
      return super.addCategory(category);
    } finally {
      _$_HabitStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
habits: ${habits},
currentUser: ${currentUser},
categories: ${categories},
selectedCategory: ${selectedCategory},
selectedPriority: ${selectedPriority},
filteredHabits: ${filteredHabits},
totalCompletions: ${totalCompletions},
completedToday: ${completedToday},
overallCompletionRate: ${overallCompletionRate},
maxCurrentStreak: ${maxCurrentStreak},
maxLongestStreak: ${maxLongestStreak},
weeklyStats: ${weeklyStats},
monthlyStats: ${monthlyStats}
    ''';
  }
}
