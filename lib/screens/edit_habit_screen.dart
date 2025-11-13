import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../stores/habit_store.dart';
import '../utils/app_theme.dart';
import '../widgets/category_badge.dart';

/// Screen for editing an existing habit
class EditHabitScreen extends StatefulWidget {
  final Habit habit;
  final HabitStore habitStore;

  const EditHabitScreen({
    super.key,
    required this.habit,
    required this.habitStore,
  });

  @override
  State<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends State<EditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  
  late String _selectedCategory;
  late HabitFrequency _selectedFrequency;
  late HabitPriority _selectedPriority;
  late TimeOfDay _selectedTime;
  late bool _notificationsEnabled;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize with existing habit data
    _nameController = TextEditingController(text: widget.habit.name);
    _descriptionController = TextEditingController(text: widget.habit.description);
    _selectedCategory = widget.habit.category;
    _selectedFrequency = widget.habit.frequency;
    _selectedPriority = widget.habit.priority;
    _selectedTime = TimeOfDay(
      hour: widget.habit.targetTime.hour,
      minute: widget.habit.targetTime.minute,
    );
    _notificationsEnabled = widget.habit.notificationsEnabled;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _updateHabit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Convert TimeOfDay to DateTime
      final now = DateTime.now();
      final targetDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      // Create updated habit with new values but keep existing data
      final updatedHabit = Habit(
        id: widget.habit.id,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory,
        frequency: _selectedFrequency,
        priority: _selectedPriority,
        targetTime: targetDateTime,
        createdDate: widget.habit.createdDate,
        userId: widget.habit.userId,
        completedDates: widget.habit.completedDates,
        currentStreak: widget.habit.currentStreak,
        longestStreak: widget.habit.longestStreak,
        notificationsEnabled: _notificationsEnabled,
      );

      await widget.habitStore.updateHabit(updatedHabit);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Habit updated successfully! 🎉'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        
        // Add a small delay to allow the user to see the success message
        await Future.delayed(const Duration(seconds: 1));
        
        if (mounted) {
          Navigator.pop(context, true); // Return true to indicate success
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Habit'),
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
            // Habit name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Habit Name',
                hintText: 'e.g., Morning Exercise',
                prefixIcon: Icon(Icons.edit),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a habit name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'Add a description...',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            
            // Category
            const Text(
              'Category',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                'Health',
                'Fitness',
                'Productivity',
                'Learning',
                'Mindfulness',
                'Social',
                'Finance',
                'Hobbies',
              ].map((category) {
                return CategoryBadge(
                  category: category,
                  isSelected: _selectedCategory == category,
                  onTap: () => setState(() => _selectedCategory = category),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            
            // Frequency
            const Text(
              'Frequency',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildFrequencyOption(
                    HabitFrequency.daily,
                    'Daily',
                    Icons.today,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFrequencyOption(
                    HabitFrequency.weekly,
                    'Weekly',
                    Icons.calendar_view_week,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Priority
            const Text(
              'Priority',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildPriorityOption(
                    HabitPriority.low,
                    'Low',
                    AppTheme.lowPriority,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPriorityOption(
                    HabitPriority.medium,
                    'Medium',
                    AppTheme.mediumPriority,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPriorityOption(
                    HabitPriority.high,
                    'High',
                    AppTheme.highPriority,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Target Time
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Target Time'),
              subtitle: Text(_selectedTime.format(context)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _selectTime,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            const SizedBox(height: 16),
            
            // Notifications toggle
            SwitchListTile(
              secondary: const Icon(Icons.notifications),
              title: const Text('Enable Reminders'),
              subtitle: const Text('Get daily notifications'),
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() => _notificationsEnabled = value);
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            const SizedBox(height: 32),
            
            // Save button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateHabit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Update Habit'),
              ),
            ),
          ],
        ),
      ),
        ),
    );
  }

  Widget _buildFrequencyOption(
    HabitFrequency frequency,
    String label,
    IconData icon,
  ) {
    final isSelected = _selectedFrequency == frequency;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedFrequency = frequency),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withOpacity(0.1)
              : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryColor : Colors.grey,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppTheme.primaryColor : Colors.grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityOption(
    HabitPriority priority,
    String label,
    Color color,
  ) {
    final isSelected = _selectedPriority == priority;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedPriority = priority),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
          border: Border.all(
            color: isSelected ? color : Colors.grey,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : Colors.grey,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}