import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppTheme { light, dark, system }

class ThemeProvider extends StateNotifier<ThemeState> {
  ThemeProvider() : super(ThemeState.initial()) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('theme') ?? 2;

    AppTheme theme;
    switch (themeIndex) {
      case 0:
        theme = AppTheme.light;
        break;
      case 1:
        theme = AppTheme.dark;
        break;
      default:
        theme = AppTheme.system;
    }

    final isDarkMode = _getIsDarkMode(theme);

    state = ThemeState(
      theme: theme,
      isDarkMode: isDarkMode,
    );
  }

  Future<void> _saveTheme(AppTheme theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme', theme.index);
  }

  bool _getIsDarkMode(AppTheme theme) {
    switch (theme) {
      case AppTheme.light:
        return false;
      case AppTheme.dark:
        return true;
      case AppTheme.system:
        final brightness =
            WidgetsBinding.instance.platformDispatcher.platformBrightness;
        return brightness == Brightness.dark;
    }
  }

  void setTheme(AppTheme theme) {
    final isDarkMode = _getIsDarkMode(theme);
    state = state.copyWith(theme: theme, isDarkMode: isDarkMode);
    _saveTheme(theme);
  }

  void toggleTheme() {
    final newTheme =
        state.theme == AppTheme.light ? AppTheme.dark : AppTheme.light;

    final isDarkMode = _getIsDarkMode(newTheme);
    state = state.copyWith(theme: newTheme, isDarkMode: isDarkMode);
    _saveTheme(newTheme);
  }

  void updateFromSystemBrightness() {
    if (state.theme == AppTheme.system) {
      final brightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      final isDarkMode = brightness == Brightness.dark;

      if (state.isDarkMode != isDarkMode) {
        state = state.copyWith(isDarkMode: isDarkMode);
      }
    }
  }
}

class ThemeState {
  final AppTheme theme;
  final bool isDarkMode;

  ThemeState({
    required this.theme,
    required this.isDarkMode,
  });

  factory ThemeState.initial() {
    return ThemeState(
      theme: AppTheme.system,
      isDarkMode: false,
    );
  }

  ThemeState copyWith({
    AppTheme? theme,
    bool? isDarkMode,
  }) {
    return ThemeState(
      theme: theme ?? this.theme,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}

final themeProvider = StateNotifierProvider<ThemeProvider, ThemeState>(
  (ref) => ThemeProvider(),
);
