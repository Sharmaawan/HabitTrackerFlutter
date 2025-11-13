import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/habit.dart';
import '../utils/app_theme.dart';

/// Reusable widget for displaying a habit card
/// Shows habit information, completion status, and streak
class HabitCard extends StatefulWidget {
  final Habit habit;
  final VoidCallback onTap;
  final VoidCallback onComplete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onTap,
    required this.onComplete,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleComplete() {
    _controller.forward().then((_) {
      _controller.reverse();
      widget.onComplete();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = widget.habit.isCompletedToday();
    final categoryColor = AppTheme.getCategoryColor(widget.habit.category);
    final priorityColor = AppTheme.getPriorityColor(widget.habit.priority);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with name and completion button
                Row(
                  children: [
                    // Category indicator
                    Container(
                      width: 4,
                      height: 40,
                      decoration: BoxDecoration(
                        color: categoryColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Habit name and description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.habit.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  decoration: isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                          ),
                          if (widget.habit.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              widget.habit.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color
                                        ?.withOpacity(0.6),
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    
                    // Completion checkbox
                    GestureDetector(
                      onTap: _handleComplete,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? AppTheme.successColor
                              : Colors.transparent,
                          border: Border.all(
                            color: isCompleted
                                ? AppTheme.successColor
                                : Colors.grey,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: isCompleted
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Metadata row
                Row(
                  children: [
                    // Category badge
                    _buildBadge(
                      context,
                      icon: Icons.category,
                      label: widget.habit.category,
                      color: categoryColor,
                    ),
                    const SizedBox(width: 8),
                    
                    // Priority badge
                    _buildBadge(
                      context,
                      icon: Icons.flag,
                      label: widget.habit.priority.name.toUpperCase(),
                      color: priorityColor,
                    ),
                    const SizedBox(width: 8),
                    
                    // Target time
                    _buildBadge(
                      context,
                      icon: Icons.access_time,
                      label: DateFormat.jm().format(widget.habit.targetTime),
                      color: Colors.grey,
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Streak information
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.light
                        ? Colors.grey.shade100
                        : Colors.grey.shade800,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStreakInfo(
                        context,
                        icon: '🔥',
                        label: 'Current',
                        value: widget.habit.currentStreak.toString(),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.grey.shade400,
                      ),
                      _buildStreakInfo(
                        context,
                        icon: '🏆',
                        label: 'Best',
                        value: widget.habit.longestStreak.toString(),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.grey.shade400,
                      ),
                      _buildStreakInfo(
                        context,
                        icon: '📊',
                        label: 'Total',
                        value: widget.habit.completedDates.length.toString(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakInfo(
    BuildContext context, {
    required String icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Text(
          icon,
          style: const TextStyle(fontSize: 20),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.color
                    ?.withOpacity(0.6),
              ),
        ),
      ],
    );
  }
}
