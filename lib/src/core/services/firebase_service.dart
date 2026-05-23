import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:daily_habit_tracker/src/features/habits/domain/habit.dart';
import 'package:daily_habit_tracker/src/features/auth/domain/app_user.dart';

class FirebaseService {
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
  static FirebaseAuth get auth => FirebaseAuth.instance;

  static Future<AppUser?> createAppUser({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userId = userCredential.user!.uid;

      final user = AppUser(
        id: userId,
        email: email,
        name: name,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
        preferences: {
          'theme': 'light',
          'notifications': true,
          'reminders': true,
          'language': 'en',
        },
        totalHabitsCreated: 0,
        totalDaysTracked: 0,
      );

      await firestore.collection('users').doc(userId).set(user.toMap());

      return user;
    } catch (e) {
      if (kDebugMode) {
        print('Error creating user: $e');
      }
      rethrow;
    }
  }

  static Future<AppUser?> getUser(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        return AppUser.fromFirestore(doc.data()!, doc.id);
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting user: $e');
      }
      rethrow;
    }
  }

  static Future<void> updateUser(
      String userId, Map<String, dynamic> data) async {
    try {
      await firestore.collection('users').doc(userId).update(data);
    } catch (e) {
      if (kDebugMode) {
        print('Error updating user: $e');
      }
      rethrow;
    }
  }

  static Future<void> deleteUserAccount(String userId) async {
    try {
      // Delete all user habits first
      final habitsSnapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .get();

      for (final doc in habitsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Delete user document
      await firestore.collection('users').doc(userId).delete();

      // Delete auth user
      await auth.currentUser?.delete();
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting user account: $e');
      }
      rethrow;
    }
  }

  static Stream<List<Habit>> getHabitsStream(String userId) {
    return firestore
        .collection('users')
        .doc(userId)
        .collection('habits')
        .where('isArchived', isEqualTo: false)
        .orderBy('createdDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Habit.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  static Future<List<Habit>> getHabits(String userId) async {
    try {
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .where('isArchived', isEqualTo: false)
          .orderBy('createdDate', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Habit.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting habits: $e');
      }
      rethrow;
    }
  }

  static Future<List<Habit>> getTodayHabits(String userId) async {
    try {
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .where('isArchived', isEqualTo: false)
          .get();

      return snapshot.docs
          .map((doc) => Habit.fromFirestore(doc.data(), doc.id))
          .where((habit) => !habit.isCompletedToday)
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting today habits: $e');
      }
      rethrow;
    }
  }

  static Future<String> addHabit(String userId, Habit habit) async {
    try {
      final docRef = await firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .add(habit.toMap());

      // تحديث عدد العادات المنشأة للمستخدم
      await updateUser(userId, {
        'totalHabitsCreated': FieldValue.increment(1),
      });

      return docRef.id;
    } catch (e) {
      if (kDebugMode) {
        print('Error adding habit: $e');
      }
      rethrow;
    }
  }

  static Future<void> updateHabit(String userId, Habit habit) async {
    try {
      await firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habit.id)
          .update(habit.toMap());
    } catch (e) {
      if (kDebugMode) {
        print('Error updating habit: $e');
      }
      rethrow;
    }
  }

  static Future<void> deleteHabit(String userId, String habitId) async {
    try {
      await firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habitId)
          .delete();

      // تحديث عدد العادات المنشأة للمستخدم
      await updateUser(userId, {
        'totalHabitsCreated': FieldValue.increment(-1),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting habit: $e');
      }
      rethrow;
    }
  }

  static Future<void> markHabitCompleted(String userId, Habit habit) async {
    try {
      final today = DateTime.now();

      // التحقق إذا تم إكمال العادة اليوم
      if (!habit.isCompletedToday) {
        final updatedCompletionDates = [...habit.completionDates, today];

        // حساب السلسلة الجديدة
        final isCompletedYesterday = habit.isCompletedYesterday;
        final newStreak = isCompletedYesterday ? habit.currentStreak + 1 : 1;

        final updatedHabit = habit.copyWith(
          completedDays: habit.completedDays + 1,
          currentStreak: newStreak,
          longestStreak:
              newStreak > habit.longestStreak ? newStreak : habit.longestStreak,
          lastCompletedDate: today,
          completionDates: updatedCompletionDates,
        );

        await updateHabit(userId, updatedHabit);

        // تحديث عدد الأيام المتتبعة للمستخدم
        await updateUser(userId, {
          'totalDaysTracked': FieldValue.increment(1),
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error marking habit completed: $e');
      }
      rethrow;
    }
  }

  // ============ الإحصائيات ============

  static Future<Map<String, dynamic>> getUserStats(String userId) async {
    try {
      final habits = await getHabits(userId);

      final activeHabits = habits.where((h) => !h.isArchived).toList();
      final completedToday =
          activeHabits.where((h) => h.isCompletedToday).length;
      final totalStreak =
          activeHabits.fold(0, (total, h) => total + h.currentStreak);
      final overallProgress = activeHabits.isEmpty
          ? 0.0
          : activeHabits.fold(0.0, (total, h) => total + h.progress) /
              activeHabits.length;

      return {
        'totalHabits': activeHabits.length,
        'completedToday': completedToday,
        'totalStreak': totalStreak,
        'overallProgress': overallProgress,
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error getting user stats: $e');
      }
      return {
        'totalHabits': 0,
        'completedToday': 0,
        'totalStreak': 0,
        'overallProgress': 0.0,
      };
    }
  }
}
