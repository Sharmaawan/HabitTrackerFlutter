import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'models/habit.dart';
import 'models/user.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'stores/theme_store.dart';
import 'utils/app_theme.dart';

/// Main entry point for the Habit Tracker application
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local data persistence
  await Hive.initFlutter();
  
  // Register Hive type adapters
  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(HabitFrequencyAdapter());
  Hive.registerAdapter(HabitPriorityAdapter());
  
  // Initialize timezone data for notifications
  tz.initializeTimeZones();
  // Set to India timezone for accurate notifications
  final location = tz.getLocation('Asia/Kolkata');
  tz.setLocalLocation(location);
  
  // Initialize notification service
  await NotificationService().initialize();
  
  runApp(const HabitTrackerApp());
}

/// Root widget of the application
class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({super.key});

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  final AuthService _authService = AuthService();
  final ThemeStore _themeStore = ThemeStore();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  /// Initialize authentication and theme services
  Future<void> _initialize() async {
    await _authService.initialize();
    await _themeStore.initialize();
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryColor,
            ),
          ),
        ),
      );
    }

    return Observer(
      builder: (_) => MaterialApp(
        title: 'Habit Tracker',
        debugShowCheckedModeBanner: false,
        theme: _themeStore.isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
        home: _authService.isLoggedIn
            ? HomeScreen(user: _authService.currentUser!, themeStore: _themeStore)
            : AuthScreen(themeStore: _themeStore),
      ),
    );
  }
}
