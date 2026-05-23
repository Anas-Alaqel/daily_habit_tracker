import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daily_habit_tracker/src/features/habits/domain/habit.dart';
import 'package:daily_habit_tracker/src/core/services/firebase_service.dart';
import 'package:daily_habit_tracker/src/core/services/notification_service.dart';

class HabitProvider extends StateNotifier<HabitState> {
  HabitProvider() : super(HabitState.initial());

  Future<void> fetchHabits(String userId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final habits = await FirebaseService.getHabits(userId);
      state = state.copyWith(
        habits: habits,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  Stream<List<Habit>> getHabitsStream(String userId) {
    return FirebaseService.getHabitsStream(userId);
  }

  Future<void> clearAllHabits(String userId) async {
    try {
      for (final habit in state.habits) {
        await NotificationService.cancelHabitReminder(habit.id);
      }

      for (final habit in state.habits) {
        await FirebaseService.deleteHabit(userId, habit.id);
      }

      state = state.copyWith(habits: []);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> addHabit(Habit habit) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Schedule notification if reminder is enabled
      if (habit.reminderEnabled) {
        await NotificationService.scheduleHabitReminder(habit);
      }

      final habitId = await FirebaseService.addHabit(habit.userId, habit);
      final newHabit = habit.copyWith(id: habitId);

      state = state.copyWith(
        habits: [...state.habits, newHabit],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
      rethrow;
    }
  }

  Future<void> updateHabit(Habit habit) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Update notification if reminder settings changed
      if (habit.reminderEnabled) {
        await NotificationService.scheduleHabitReminder(habit);
      } else {
        await NotificationService.cancelHabitReminder(habit.id);
      }

      await FirebaseService.updateHabit(habit.userId, habit);

      final index = state.habits.indexWhere((h) => h.id == habit.id);
      if (index != -1) {
        final updatedHabits = List<Habit>.from(state.habits);
        updatedHabits[index] = habit;

        state = state.copyWith(
          habits: updatedHabits,
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
      rethrow;
    }
  }

  Future<void> deleteHabit(String userId, String habitId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Cancel notification
      await NotificationService.cancelHabitReminder(habitId);

      await FirebaseService.deleteHabit(userId, habitId);

      state = state.copyWith(
        habits: state.habits.where((h) => h.id != habitId).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
      rethrow;
    }
  }

  Future<void> markHabitCompleted(Habit habit) async {
    try {
      final today = DateTime.now();
      if (!habit.isCompletedToday) {
        final updatedCompletionDates = [...habit.completionDates, today];
        final newStreak =
            habit.isCompletedYesterday ? habit.currentStreak + 1 : 1;

        final updatedHabit = habit.copyWith(
          completedDays: habit.completedDays + 1,
          currentStreak: newStreak,
          longestStreak:
              newStreak > habit.longestStreak ? newStreak : habit.longestStreak,
          lastCompletedDate: today,
          completionDates: updatedCompletionDates,
        );

        await updateHabit(updatedHabit);
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  Future<void> resetHabit(Habit habit) async {
    try {
      final updatedHabit = habit.copyWith(
        currentStreak: 0,
        completedDays: 0,
        completionDates: [],
        lastCompletedDate: null,
      );

      await updateHabit(updatedHabit);
    } catch (e) {
      state = state.copyWith(error: e.toString());
      rethrow;
    }
  }

  List<Habit> getTodayHabits() {
    return state.habits
        .where((habit) => !habit.isArchived && !habit.isCompletedToday)
        .toList();
  }

  List<Habit> getCompletedHabits() {
    return state.habits
        .where((habit) => !habit.isArchived && habit.isCompletedToday)
        .toList();
  }

  List<Habit> getActiveHabits() {
    return state.habits.where((habit) => !habit.isArchived).toList();
  }

  List<Habit> getArchivedHabits() {
    return state.habits.where((habit) => habit.isArchived).toList();
  }

  List<Habit> searchHabits(String query) {
    if (query.isEmpty) return state.habits;

    final lowercaseQuery = query.toLowerCase();
    return state.habits.where((habit) {
      return habit.title.toLowerCase().contains(lowercaseQuery) ||
          habit.description.toLowerCase().contains(lowercaseQuery) ||
          habit.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }

  double getOverallProgress() {
    final activeHabits = getActiveHabits();
    if (activeHabits.isEmpty) return 0.0;

    final totalProgress =
        activeHabits.fold(0.0, (sum, habit) => sum + habit.progress);

    return totalProgress / activeHabits.length;
  }

  int getTotalStreakDays() {
    return state.habits.fold(0, (sum, habit) => sum + habit.currentStreak);
  }

  Map<String, int> getHabitCompletionByMonth() {
    final Map<String, int> monthlyCompletions = {};

    for (final habit in state.habits) {
      for (final date in habit.completionDates) {
        final monthKey = '${date.year}-${date.month}';
        monthlyCompletions[monthKey] = (monthlyCompletions[monthKey] ?? 0) + 1;
      }
    }

    return monthlyCompletions;
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

class HabitState {
  final List<Habit> habits;
  final bool isLoading;
  final String? error;

  HabitState({
    required this.habits,
    required this.isLoading,
    this.error,
  });

  factory HabitState.initial() => HabitState(
        habits: [],
        isLoading: false,
      );

  HabitState copyWith({
    List<Habit>? habits,
    bool? isLoading,
    String? error,
  }) {
    return HabitState(
      habits: habits ?? this.habits,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  List<Habit> get activeHabits => habits.where((h) => !h.isArchived).toList();

  List<Habit> get archivedHabits => habits.where((h) => h.isArchived).toList();

  List<Habit> get todayHabits =>
      habits.where((h) => !h.isArchived && !h.isCompletedToday).toList();

  List<Habit> get completedTodayHabits =>
      habits.where((h) => !h.isArchived && h.isCompletedToday).toList();

  double get overallProgress {
    final active = activeHabits;
    if (active.isEmpty) return 0;
    return active.fold(0.0, (s, h) => s + h.progress) / active.length;
  }

  int get totalStreakDays => habits.fold(0, (sum, h) => sum + h.currentStreak);
}

final habitProvider = StateNotifierProvider<HabitProvider, HabitState>(
  (ref) => HabitProvider(),
);
