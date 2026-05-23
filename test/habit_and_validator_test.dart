import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:daily_habit_tracker/src/core/utils/validators.dart';
import 'package:daily_habit_tracker/src/features/habits/domain/habit.dart';

void main() {
  group('Validators', () {
    test('accepts valid email and password values', () {
      expect(Validators.emailValidator('user@example.com'), isNull);
      expect(Validators.passwordValidator('123456'), isNull);
    });

    test('rejects invalid email and short password values', () {
      expect(Validators.emailValidator('invalid-email'), isNotNull);
      expect(Validators.passwordValidator('123'), isNotNull);
    });
  });

  group('Habit', () {
    test('calculates progress and today completion correctly', () {
      final now = DateTime.now();
      final habit = Habit(
        id: 'habit-1',
        userId: 'user-1',
        title: 'قراءة',
        description: 'قراءة يومية',
        targetDays: 10,
        completedDays: 3,
        createdDate: now,
        completionDates: [now],
        color: Colors.green,
      );

      expect(habit.progress, 0.3);
      expect(habit.isCompletedToday, isTrue);
    });

    test('serializes and deserializes Firestore data', () {
      final createdDate = DateTime(2026, 1, 1);
      final habit = Habit(
        id: 'habit-1',
        userId: 'user-1',
        title: 'رياضة',
        description: 'تمرين صباحي',
        targetDays: 30,
        createdDate: createdDate,
        color: Colors.blue,
        tags: const ['صحة'],
      );

      final restored = Habit.fromFirestore(habit.toMap(), habit.id);

      expect(restored.id, habit.id);
      expect(restored.title, habit.title);
      expect(restored.targetDays, habit.targetDays);
      expect(restored.tags, habit.tags);
      expect(restored.createdDate, createdDate);
    });
  });
}
