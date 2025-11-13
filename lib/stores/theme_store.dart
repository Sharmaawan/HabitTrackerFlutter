import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'theme_store.g.dart';

/// MobX Store for managing app theme (light/dark mode)
class ThemeStore = _ThemeStore with _$ThemeStore;

abstract class _ThemeStore with Store {
  static const String _themeKey = 'theme_mode';

  @observable
  ThemeMode themeMode = ThemeMode.light;

  /// Initialize theme from saved preferences
  @action
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_themeKey);
    
    if (savedTheme != null) {
      themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.toString() == savedTheme,
        orElse: () => ThemeMode.light,
      );
    }
  }

  /// Toggle between light and dark theme
  @action
  Future<void> toggleTheme() async {
    themeMode = themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, themeMode.toString());
  }

  /// Set specific theme mode
  @action
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, themeMode.toString());
  }

  /// Check if dark mode is enabled
  @computed
  bool get isDarkMode => themeMode == ThemeMode.dark;
}
