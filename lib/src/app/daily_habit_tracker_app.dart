import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:daily_habit_tracker/src/core/theme/app_theme.dart' as app_theme;
import 'package:daily_habit_tracker/src/core/theme/theme_provider.dart';
import 'package:daily_habit_tracker/src/features/auth/application/auth_provider.dart';
import 'package:daily_habit_tracker/src/features/auth/presentation/login_screen.dart';
import 'package:daily_habit_tracker/src/features/dashboard/presentation/home_screen.dart';
import 'package:daily_habit_tracker/src/features/dashboard/presentation/statistics_screen.dart';
import 'package:daily_habit_tracker/src/features/habits/application/habit_provider.dart';
import 'package:daily_habit_tracker/src/features/habits/domain/habit.dart';
import 'package:daily_habit_tracker/src/features/habits/presentation/add_habit_screen.dart';
import 'package:daily_habit_tracker/src/features/habits/presentation/edit_habit_screen.dart';
import 'package:daily_habit_tracker/src/features/habits/presentation/habit_detail_screen.dart';
import 'package:daily_habit_tracker/src/features/habits/presentation/habit_list_screen.dart';
import 'package:daily_habit_tracker/src/features/settings/presentation/profile_screen.dart';
import 'package:daily_habit_tracker/src/features/settings/presentation/settings_screen.dart';

class DailyHabitTrackerApp extends ConsumerStatefulWidget {
  const DailyHabitTrackerApp({super.key});

  @override
  ConsumerState<DailyHabitTrackerApp> createState() =>
      _DailyHabitTrackerAppState();
}

class _DailyHabitTrackerAppState extends ConsumerState<DailyHabitTrackerApp> {
  late final GoRouter _router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/habits',
        builder: (context, state) => const HabitListScreen(),
      ),
      GoRoute(
        path: '/habit_detail',
        builder: (context, state) {
          final habit = state.extra;
          if (habit is! Habit) {
            return const HabitListScreen();
          }
          return HabitDetailScreen(habit: habit);
        },
      ),
      GoRoute(
        path: '/add_habit',
        builder: (context, state) => const AddHabitScreen(),
      ),
      GoRoute(
        path: '/edit_habit',
        builder: (context, state) {
          final habit = state.extra;
          if (habit is! Habit) {
            return const HabitListScreen();
          }
          return EditHabitScreen(habit: habit);
        },
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/statistics',
        builder: (context, state) => const StatisticsScreen(),
      ),
    ],
    redirect: (context, state) {
      final authState = ProviderScope.containerOf(context).read(authProvider);
      final isLoginPage = state.matchedLocation == '/login';

      if (!authState.isAuthenticated && !isLoginPage) {
        return '/login';
      }

      if (authState.isAuthenticated && isLoginPage) {
        return '/home';
      }

      return null;
    },
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final authState = ref.watch(authProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(themeProvider.notifier).updateFromSystemBrightness();

      final user = authState.user;
      if (authState.isAuthenticated && user != null) {
        ref.read(habitProvider.notifier).fetchHabits(user.id);
      }
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'متعقب العادات اليومية',
      theme: app_theme.AppTheme.lightTheme,
      darkTheme: app_theme.AppTheme.darkTheme,
      themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
