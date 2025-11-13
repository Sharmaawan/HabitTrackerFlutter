import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/habit.dart';

/// Service class for handling local notifications
/// Provides daily habit reminders
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize timezone for notifications
    tz.initializeTimeZones();
    // Set to India timezone
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    
    print('🌍 Notification Service Timezone: ${tz.local.name}');

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _requestPermissions();
    _isInitialized = true;
  }

  /// Request notification permissions
  Future<bool> _requestPermissions() async {
    final androidImpl = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    // Request POST_NOTIFICATIONS permission (Android 13+)
    if (androidImpl != null) {
      final granted = await androidImpl.requestNotificationsPermission();
      
      // Request exact alarm permission (Android 12+)
      final exactAlarmPermission = await androidImpl.requestExactAlarmsPermission();
      
      // Check if exact alarms can be scheduled
      final canScheduleExactAlarms = await androidImpl.canScheduleExactNotifications();
      
      print('✅ Notification permission: $granted');
      print('✅ Exact alarm permission: $exactAlarmPermission');
      print('⚠️  Can schedule exact alarms: $canScheduleExactAlarms');
      
      if (canScheduleExactAlarms == false) {
        print('');
        print('❌ ERROR: Cannot schedule exact alarms!');
        print('📱 ACTION REQUIRED:');
        print('   1. Open phone Settings');
        print('   2. Go to Apps → Habit Tracker');
        print('   3. Find "Alarms & reminders" or "Set alarms"');
        print('   4. Enable it');
        print('   5. Restart the app');
        print('');
      }
      
      return granted ?? false;
    }

    // iOS permissions
    if (await _notifications
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
        false) {
      return true;
    }

    return false;
  }
  
  /// Check if exact notifications can be scheduled
  Future<bool> canScheduleExactNotifications() async {
    final androidImpl = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImpl != null) {
      return await androidImpl.canScheduleExactNotifications() ?? false;
    }
    
    return true; // iOS always can
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // Handle navigation when notification is tapped
    // This can be extended to navigate to specific habit details
    print('Notification tapped: ${response.payload}');
  }

  /// Schedule a daily reminder for a habit
  Future<void> scheduleHabitReminder(Habit habit) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (!habit.notificationsEnabled) return;

    // Cancel any existing notification for this habit first
    await cancelHabitReminder(habit);

    // Create notification details
    const androidDetails = AndroidNotificationDetails(
      'habit_reminders',
      'Habit Reminders',
      channelDescription: 'Daily reminders for your habits',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Schedule notification at target time
    final scheduledDate = _nextInstanceOfTime(habit.targetTime);
    
    // Debug logging
    print('');
    print('📅 Scheduling notification for: ${habit.name}');
    print('   User selected time: ${habit.targetTime.hour}:${habit.targetTime.minute.toString().padLeft(2, '0')}');
    print('   Current device time: ${DateTime.now()}');
    print('   Current TZ time: ${tz.TZDateTime.now(tz.local)}');
    print('   Timezone: ${tz.local.name}');
    print('   Scheduled for: $scheduledDate');
    print('   Notification ID: ${habit.id.hashCode}');
    print('   Time until notification: ${scheduledDate.difference(tz.TZDateTime.now(tz.local)).inMinutes} minutes');
    print('');

    await _notifications.zonedSchedule(
      habit.id.hashCode, // Use habit ID hash as notification ID
      'Time for ${habit.name}! 💪',
      habit.description.isNotEmpty
          ? habit.description
          : 'Don\'t forget to complete your habit today!',
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily at this time
    );
    
    print('✅ Notification scheduled successfully!');
  }

  /// Calculate next instance of a specific time
  tz.TZDateTime _nextInstanceOfTime(DateTime time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the scheduled time has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  /// Cancel a habit reminder
  Future<void> cancelHabitReminder(Habit habit) async {
    await _notifications.cancel(habit.id.hashCode);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Get list of pending notifications (for debugging)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  /// Print all pending notifications to console
  Future<void> debugPrintPendingNotifications() async {
    final pending = await getPendingNotifications();
    print('\n📋 Pending Notifications (${pending.length}):');
    for (var notification in pending) {
      print('   ID: ${notification.id}');
      print('   Title: ${notification.title}');
      print('   Body: ${notification.body}');
      print('   ---');
    }
    if (pending.isEmpty) {
      print('   No pending notifications');
    }
    print('');
  }

  /// Show immediate notification (for testing or achievements)
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    const androidDetails = AndroidNotificationDetails(
      'habit_achievements',
      'Achievements',
      channelDescription: 'Notifications for achievements and milestones',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// Show achievement notification
  Future<void> showAchievementNotification({
    required String title,
    required String description,
  }) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch,
      title: '🎉 Achievement Unlocked!',
      body: '$title - $description',
    );
  }
}
