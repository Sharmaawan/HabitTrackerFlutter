import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:confetti/confetti.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../stores/habit_store.dart';
import '../stores/theme_store.dart';
import '../widgets/habit_card.dart';
import '../widgets/category_badge.dart';
import '../utils/motivational_quotes.dart';
import '../utils/app_theme.dart';
import 'add_habit_screen.dart';
import 'habit_detail_screen.dart';
import 'statistics_screen.dart';
import 'achievements_screen.dart';
import 'auth_screen.dart';

/// Home screen displaying all habits with filtering options
class HomeScreen extends StatefulWidget {
  final User user;
  final ThemeStore themeStore;

  const HomeScreen({super.key, required this.user, required this.themeStore});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HabitStore _habitStore;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _habitStore = HabitStore();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    
    _initializeStores();
  }

  Future<void> _initializeStores() async {
    await _habitStore.initialize(widget.user);
    setState(() {});
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _showConfetti() {
    _confettiController.play();
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.errorColor,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        // Initialize and logout
        final authService = AuthService();
        await authService.initialize();
        await authService.logout();

        if (mounted) {
          // Clear all navigation stack and go to auth screen
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => AuthScreen(themeStore: widget.themeStore),
            ),
            (route) => false,
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error logging out: ${e.toString()}'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Habit Tracker'),
            Text(
              'Hello, ${widget.user.name}!',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.color
                        ?.withOpacity(0.6),
                  ),
            ),
          ],
        ),
        actions: [
          Observer(
            builder: (_) => IconButton(
              icon: Icon(
                widget.themeStore.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              ),
              onPressed: () => widget.themeStore.toggleTheme(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AchievementsScreen(
                    user: widget.user,
                    habitStore: _habitStore,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => StatisticsScreen(habitStore: _habitStore),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Motivational quote card
              _buildQuoteCard(),
              
              // Stats summary
              _buildStatsSummary(),
              
              // Category filters
              _buildCategoryFilters(),
              
              // Habits list
              Expanded(
                child: Observer(
                  builder: (_) {
                    final habits = _habitStore.filteredHabits;
                    
                    if (habits.isEmpty) {
                      return _buildEmptyState();
                    }
                    
                    return RefreshIndicator(
                      onRefresh: () async {
                        _habitStore.loadHabits();
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          return HabitCard(
                            habit: habit,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => HabitDetailScreen(
                                    habit: habit,
                                    habitStore: _habitStore,
                                  ),
                                ),
                              );
                            },
                            onComplete: () async {
                              if (habit.isCompletedToday()) {
                                await _habitStore.unmarkHabitCompletion(
                                  habit.id,
                                  DateTime.now(),
                                );
                              } else {
                                await _habitStore.markHabitCompleted(habit.id);
                                _showConfetti();
                              }
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          
          // Confetti animation
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: 3.14 / 2,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.1,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddHabitScreen(habitStore: _habitStore),
            ),
          );
          if (result == true) {
            setState(() {});
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),
    );
  }

  Widget _buildQuoteCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.secondaryColor,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.format_quote, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              MotivationalQuotes.getQuoteOfTheDay(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    return Observer(
      builder: (_) => Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.check_circle,
                label: 'Today',
                value: '${_habitStore.completedToday}/${_habitStore.habits.length}',
                color: AppTheme.successColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.local_fire_department,
                label: 'Streak',
                value: _habitStore.maxCurrentStreak.toString(),
                color: AppTheme.accentColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                icon: Icons.emoji_events,
                label: 'Best',
                value: _habitStore.maxLongestStreak.toString(),
                color: AppTheme.warningColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return Observer(
      builder: (_) => Container(
        height: 40,
        margin: const EdgeInsets.only(top: 12, bottom: 8),
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            CategoryBadge(
              category: 'All',
              isSelected: _habitStore.selectedCategory == null,
              onTap: () => _habitStore.setSelectedCategory(null),
            ),
            const SizedBox(width: 8),
            ..._habitStore.categories.map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CategoryBadge(
                  category: category,
                  isSelected: _habitStore.selectedCategory == category,
                  onTap: () => _habitStore.setSelectedCategory(category),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.spa,
            size: 80,
            color: AppTheme.primaryColor.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No habits yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start building better habits today!',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.color
                      ?.withOpacity(0.6),
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddHabitScreen(habitStore: _habitStore),
                ),
              );
              setState(() {});
            },
            icon: const Icon(Icons.add),
            label: const Text('Create Your First Habit'),
          ),
        ],
      ),
    );
  }
}
