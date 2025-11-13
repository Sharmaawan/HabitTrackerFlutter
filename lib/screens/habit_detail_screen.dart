import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/habit.dart';
import '../stores/habit_store.dart';
import '../widgets/streak_counter.dart';
import '../widgets/custom_dialog.dart';
import '../utils/app_theme.dart';
import '../utils/motivational_quotes.dart';
import 'edit_habit_screen.dart';

/// Detail screen for viewing and managing a single habit
class HabitDetailScreen extends StatefulWidget {
  final Habit habit;
  final HabitStore habitStore;

  const HabitDetailScreen({
    super.key,
    required this.habit,
    required this.habitStore,
  });

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final categoryColor = AppTheme.getCategoryColor(widget.habit.category);
    final completionRate = widget.habit.getCompletionRate(30);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editHabit,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteHabit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Habit header card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: categoryColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.spa,
                            color: categoryColor,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.habit.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.habit.category,
                                style: TextStyle(
                                  color: categoryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (widget.habit.description.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        widget.habit.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.color
                                  ?.withOpacity(0.7),
                            ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildInfoChip(
                          icon: Icons.flag,
                          label: widget.habit.priority.name.toUpperCase(),
                          color: AppTheme.getPriorityColor(widget.habit.priority),
                        ),
                        _buildInfoChip(
                          icon: Icons.repeat,
                          label: widget.habit.frequency.name.toUpperCase(),
                          color: AppTheme.primaryColor,
                        ),
                        _buildInfoChip(
                          icon: Icons.access_time,
                          label: DateFormat.jm().format(widget.habit.targetTime),
                          color: AppTheme.secondaryColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Streak counters
            Row(
              children: [
                Expanded(
                  child: StreakCounter(
                    streak: widget.habit.currentStreak,
                    label: 'Current',
                    color: AppTheme.accentColor,
                    size: MediaQuery.of(context).size.width * 0.35,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StreakCounter(
                    streak: widget.habit.longestStreak,
                    label: 'Best',
                    color: AppTheme.warningColor,
                    size: MediaQuery.of(context).size.width * 0.35,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Motivational message
            Card(
              color: AppTheme.primaryColor.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: AppTheme.primaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        MotivationalQuotes.getStreakMessage(
                          widget.habit.currentStreak,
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

            // Statistics
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Statistics',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 16),
                    _buildStatRow(
                      'Total Completions',
                      widget.habit.completedDates.length.toString(),
                      Icons.check_circle,
                    ),
                    const Divider(),
                    _buildStatRow(
                      '30-Day Completion Rate',
                      '${(completionRate * 100).toInt()}%',
                      Icons.trending_up,
                    ),
                    const Divider(),
                    _buildStatRow(
                      'Created On',
                      DateFormat.yMMMd().format(widget.habit.createdDate),
                      Icons.calendar_today,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Calendar view
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Completion History',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 16),
                    TableCalendar(
                      firstDay: widget.habit.createdDate.isBefore(DateTime.now()) 
                          ? widget.habit.createdDate 
                          : DateTime.now(),
                      lastDay: DateTime.now().add(const Duration(days: 365)),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) {
                        return isSameDay(_selectedDay, day);
                      },
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: const BoxDecoration(
                          color: AppTheme.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        markerDecoration: const BoxDecoration(
                          color: AppTheme.successColor,
                          shape: BoxShape.circle,
                        ),
                        markerSize: 8,
                        todayTextStyle: const TextStyle(color: Colors.white),
                        selectedTextStyle: const TextStyle(color: Colors.white),
                      ),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                      ),
                      daysOfWeekStyle: DaysOfWeekStyle(
                        weekdayStyle: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                        ),
                        weekendStyle: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                        ),
                      ),
                      eventLoader: (day) {
                        final normalizedDay = DateTime(day.year, day.month, day.day);
                        final isCompleted = widget.habit.completedDates.any((date) {
                          final normalizedDate = DateTime(date.year, date.month, date.day);
                          return normalizedDate.isAtSameMomentAs(normalizedDay);
                        });
                        return isCompleted ? [true] : [];
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Future<void> _editHabit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditHabitScreen(
          habit: widget.habit,
          habitStore: widget.habitStore,
        ),
      ),
    );

    // If habit was updated, pop back to refresh the list
    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteHabit() async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete Habit',
      message: 'Are you sure you want to delete "${widget.habit.name}"? This action cannot be undone.',
      confirmText: 'Delete',
      cancelText: 'Cancel',
      isDangerous: true,
    );

    if (confirmed == true) {
      await widget.habitStore.deleteHabit(widget.habit.id);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Habit deleted successfully'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    }
  }
}