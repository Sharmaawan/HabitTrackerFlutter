import 'package:flutter/material.dart';
import 'package:app_settings/app_settings.dart';
import '../services/notification_service.dart';
import '../utils/app_theme.dart';

/// Debug widget to test notification functionality
/// TODO: Remove this after debugging notifications
class NotificationTester extends StatefulWidget {
  const NotificationTester({super.key});

  @override
  State<NotificationTester> createState() => _NotificationTesterState();
}

class _NotificationTesterState extends State<NotificationTester> {
  final _notificationService = NotificationService();
  String _lastResult = 'No tests run yet';
  bool _isLoading = false;
  bool? _canScheduleExactAlarms;
  
  @override
  void initState() {
    super.initState();
    _checkAlarmPermission();
  }
  
  Future<void> _checkAlarmPermission() async {
    final canSchedule = await _notificationService.canScheduleExactNotifications();
    setState(() {
      _canScheduleExactAlarms = canSchedule;
    });
  }

  Future<void> _testImmediateNotification() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Sending immediate notification...';
    });

    try {
      await _notificationService.showNotification(
        id: DateTime.now().millisecondsSinceEpoch,
        title: '🔔 Test Notification',
        body: 'If you see this, immediate notifications work!',
      );
      
      setState(() {
        _lastResult = '✅ SUCCESS! Immediate notification sent.\nCheck your notification panel.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _lastResult = '❌ FAILED: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _testScheduledNotification() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Scheduling notification for 10 seconds...';
    });

    try {
      // Schedule a test notification for 10 seconds from now
      final scheduledTime = DateTime.now().add(const Duration(seconds: 10));
      
      await _notificationService.initialize();
      
      // Show immediate confirmation
      await _notificationService.showNotification(
        id: DateTime.now().millisecondsSinceEpoch,
        title: '⏰ Scheduled Test',
        body: 'A notification will appear in 10 seconds...',
      );
      
      setState(() {
        _lastResult = '✅ Scheduled for 10 seconds from now.\n'
            'Time: ${scheduledTime.hour}:${scheduledTime.minute.toString().padLeft(2, '0')}:${scheduledTime.second.toString().padLeft(2, '0')}\n'
            'Close this dialog and wait...';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _lastResult = '❌ FAILED: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _testAchievementNotification() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Sending achievement notification...';
    });

    try {
      await _notificationService.showAchievementNotification(
        title: 'First Step',
        description: 'You completed your first habit!',
      );
      
      setState(() {
        _lastResult = '✅ SUCCESS! Achievement notification sent.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _lastResult = '❌ FAILED: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _checkPendingNotifications() async {
    setState(() {
      _isLoading = true;
      _lastResult = 'Checking pending notifications...';
    });

    try {
      // Check if exact alarms can be scheduled
      final canSchedule = await _notificationService.canScheduleExactNotifications();
      
      final pending = await _notificationService.getPendingNotifications();
      
      String result = '';
      
      // Add status
      if (!canSchedule) {
        result += '❌ EXACT ALARMS BLOCKED!\n';
        result += '⚠️  Notifications are scheduled but won\'t fire!\n\n';
        result += '📱 FIX: Go to Settings → Apps → Habit Tracker\n';
        result += '   → Enable "Alarms & reminders"\n\n';
        result += '─────────────────────────\n\n';
      } else {
        result += '✅ Exact alarms: ENABLED\n\n';
      }
      
      if (pending.isEmpty) {
        result += '📭 No pending notifications.\n'
            'Create a habit with reminders enabled.';
      } else {
        result += '📋 Pending (${pending.length}):\n\n';
        for (var notif in pending) {
          result += '🔔 ${notif.title}\n';
          result += '   ${notif.body}\n';
          result += '   ID: ${notif.id}\n\n';
        }
        
        if (!canSchedule) {
          result += '\n⚠️  These won\'t fire until you enable\n';
          result += '   "Alarms & reminders" in settings!';
        }
      }
      
      setState(() {
        _lastResult = result;
        _isLoading = false;
      });
      
      // Also print to console
      await _notificationService.debugPrintPendingNotifications();
    } catch (e) {
      setState(() {
        _lastResult = '❌ FAILED: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _openNotificationSettings() async {
    try {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
      setState(() {
        _lastResult = '📱 Opened notification settings.\nEnable all permissions and return.';
      });
    } catch (e) {
      setState(() {
        _lastResult = '❌ Could not open settings: ${e.toString()}';
      });
    }
  }

  Future<void> _openAlarmSettings() async {
    try {
      await AppSettings.openAppSettings(type: AppSettingsType.alarm);
      setState(() {
        _lastResult = '⏰ Opened alarm settings.\nEnable "Alarms & reminders" and return.';
      });
      
      // Recheck permission after a delay (user might return)
      Future.delayed(const Duration(seconds: 2), () {
        _checkAlarmPermission();
      });
    } catch (e) {
      setState(() {
        _lastResult = '❌ Could not open settings: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade700, Colors.red.shade700],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.bug_report, color: Colors.orange),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔔 Notification Tester',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Debug Mode - Remove after testing',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  // Collapse the tester
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Alarm Permission Status
          if (_canScheduleExactAlarms == false)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade900,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade300, width: 2),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          '❌ EXACT ALARMS BLOCKED',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Notifications won\'t fire! Enable "Alarms & reminders" in alarm settings below.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          
          if (_canScheduleExactAlarms == true)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade900,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 20),
                  SizedBox(width: 12),
                  Text(
                    '✅ Exact alarms enabled - notifications will work!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          
          const SizedBox(height: 16),
          const Divider(color: Colors.white30),
          const SizedBox(height: 16),
          
          // Test Buttons
          _buildTestButton(
            icon: Icons.notifications_active,
            label: 'Test Immediate',
            description: 'Shows notification right now',
            onPressed: _testImmediateNotification,
            color: Colors.green,
          ),
          
          const SizedBox(height: 8),
          
          _buildTestButton(
            icon: Icons.schedule,
            label: 'Test Scheduled (10s)',
            description: 'Notification in 10 seconds',
            onPressed: _testScheduledNotification,
            color: Colors.blue,
          ),
          
          const SizedBox(height: 8),
          
          _buildTestButton(
            icon: Icons.emoji_events,
            label: 'Test Achievement',
            description: 'Shows achievement notification',
            onPressed: _testAchievementNotification,
            color: Colors.purple,
          ),
          
          const SizedBox(height: 8),
          
          _buildTestButton(
            icon: Icons.list_alt,
            label: 'Check Pending',
            description: 'View all scheduled notifications',
            onPressed: _checkPendingNotifications,
            color: Colors.teal,
          ),
          
          const SizedBox(height: 16),
          const Divider(color: Colors.white30),
          const SizedBox(height: 16),
          
          // Settings Buttons
          Row(
            children: [
              Expanded(
                child: _buildSettingsButton(
                  icon: Icons.notifications,
                  label: 'Notification\nSettings',
                  onPressed: _openNotificationSettings,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSettingsButton(
                  icon: Icons.alarm,
                  label: 'Alarm\nSettings',
                  onPressed: _openAlarmSettings,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Result Display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8),
            ),
            child: _isLoading
                ? const Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Testing...',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  )
                : Text(
                    _lastResult,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
          ),
          
          const SizedBox(height: 16),
          
          // Instructions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white30),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '📋 Testing Steps:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '1. Tap "Test Immediate" - should see notification instantly\n'
                  '2. If fails, tap settings buttons and enable permissions\n'
                  '3. Test "Scheduled" - wait 10 seconds for notification\n'
                  '4. Tap "Check Pending" to see all scheduled notifications\n'
                  '5. If scheduled fails, enable "Alarms & reminders" in alarm settings\n'
                  '6. Check console logs for scheduled times',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestButton({
    required IconData icon,
    required String label,
    required String description,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: _isLoading ? null : onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_arrow, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: Colors.orange.shade700, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
