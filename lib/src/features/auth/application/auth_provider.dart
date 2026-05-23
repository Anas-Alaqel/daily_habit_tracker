import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daily_habit_tracker/src/features/auth/domain/app_user.dart';
import 'package:daily_habit_tracker/src/core/services/firebase_service.dart';
import 'package:daily_habit_tracker/src/core/services/notification_service.dart';

class AuthProvider extends StateNotifier<AuthState> {
  AuthProvider() : super(AuthState.initial());

  Future<void> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final userCredential =
          await FirebaseService.auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = await FirebaseService.getUser(userCredential.user!.uid);

      if (user != null) {
        // Update last login
        await FirebaseService.updateUser(user.id, {
          'lastLogin': DateTime.now().toIso8601String(),
        });

        // Initialize notifications
        await NotificationService.init();

        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          error: 'User not found',
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  Future<void> register(String email, String password, String name) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final user = await FirebaseService.createAppUser(
        email: email,
        password: password,
        name: name,
      );

      if (user != null) {
        // Initialize notifications
        await NotificationService.init();

        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }

  Future<void> logout() async {
    try {
      await FirebaseService.auth.signOut();
      state = AuthState.initial();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await FirebaseService.auth.sendPasswordResetEmail(email: email);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
      rethrow;
    }
  }

  Future<void> updateProfile(String name) async {
    try {
      if (state.user != null) {
        await FirebaseService.updateUser(state.user!.id, {
          'name': name,
        });

        state = state.copyWith(
          user: state.user!.copyWith(name: name),
        );
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updatePreferences(Map<String, dynamic> preferences) async {
    try {
      if (state.user != null) {
        final updatedPreferences = {
          ...state.user!.preferences,
          ...preferences,
        };

        await FirebaseService.updateUser(state.user!.id, {
          'preferences': updatedPreferences,
        });

        state = state.copyWith(
          user: state.user!.copyWith(preferences: updatedPreferences),
        );
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteAccount() async {
    try {
      if (state.user != null) {
        await FirebaseService.deleteUserAccount(state.user!.id);
        state = AuthState.initial();
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> checkAuthStatus() async {
    try {
      state = state.copyWith(isLoading: true);
      final user = FirebaseService.auth.currentUser;

      if (user != null) {
        final appUser = await FirebaseService.getUser(user.uid);

        if (appUser != null) {
          // Initialize notifications
          await NotificationService.init();

          state = state.copyWith(
            user: appUser,
            isAuthenticated: true,
            isLoading: false,
          );
        } else {
          state = state.copyWith(isLoading: false);
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
      );
    }
  }
}

class AuthState {
  final bool isAuthenticated;
  final AppUser? user;
  final bool isLoading;
  final String? error;

  AuthState({
    required this.isAuthenticated,
    this.user,
    required this.isLoading,
    this.error,
  });

  factory AuthState.initial() {
    return AuthState(
      isAuthenticated: false,
      user: null,
      isLoading: false,
      error: null,
    );
  }

  AuthState copyWith({
    bool? isAuthenticated,
    AppUser? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

final authProvider = StateNotifierProvider<AuthProvider, AuthState>(
  (ref) => AuthProvider(),
);
