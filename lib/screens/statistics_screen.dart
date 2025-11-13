import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../stores/habit_store.dart';
import '../widgets/progress_chart.dart';
import '../utils/app_theme.dart';
import '../utils/motivational_quotes.dart';

/// Screen displaying habit statistics and progress charts
class StatisticsScreen extends StatefulWidget {
  final HabitStore habitStore;

  const StatisticsScreen({super.key, required this.habitStore});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Weekly'),
            Tab(text: 'Monthly'),
          ],
        ),
      ),
      body: Observer(
        builder: (_) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Overall completion rate
              CompletionRateChart(
                completionRate: widget.habitStore.overallCompletionRate,
                label: 'Overall Completion Rate (30 Days)',
              ),
              const SizedBox(height: 16),

              // Motivational message based on completion rate
              Card(
                color: AppTheme.primaryColor.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.emoji_events, color: AppTheme.primaryColor, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          MotivationalQuotes.getCompletionRateMessage(
                            widget.habitStore.overallCompletionRate,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Summary cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Total Habits',
                      value: widget.habitStore.habits.length.toString(),
                      icon: Icons.list,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Completions',
                      value: widget.habitStore.totalCompletions.toString(),
                      icon: Icons.check_circle,
                      color: AppTheme.successColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Max Streak',
                      value: widget.habitStore.maxCurrentStreak.toString(),
                      icon: Icons.local_fire_department,
                      color: AppTheme.accentColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Best Streak',
                      value: widget.habitStore.maxLongestStreak.toString(),
                      icon: Icons.emoji_events,
                      color: AppTheme.warningColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Charts
              SizedBox(
                height: 300,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    ProgressChart(
                      data: widget.habitStore.weeklyStats,
                      title: 'Weekly Progress',
                      barColor: AppTheme.primaryColor,
                    ),
                    ProgressChart(
                      data: widget.habitStore.monthlyStats,
                      title: 'Monthly Progress',
                      barColor: AppTheme.secondaryColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Habit breakdown by category
              _buildCategoryBreakdown(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown() {
    final categoryStats = <String, int>{};
    
    for (var habit in widget.habitStore.habits) {
      categoryStats[habit.category] = 
          (categoryStats[habit.category] ?? 0) + 1;
    }

    if (categoryStats.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Habits by Category',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            ...categoryStats.entries.map((entry) {
              final percentage = 
                  (entry.value / widget.habitStore.habits.length * 100).toInt();
              final color = AppTheme.getCategoryColor(entry.key);
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.key,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Text(
                          '${entry.value} habits ($percentage%)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: entry.value / widget.habitStore.habits.length,
                      backgroundColor: color.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
