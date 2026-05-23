import 'package:flutter/material.dart';

class Habit {
  final String id;
  final String userId;
  final String title;
  final String description;
  final int targetDays;
  final int currentStreak;
  final int longestStreak;
  final int completedDays;
  final DateTime createdDate;
  final DateTime? lastCompletedDate;
  final List<DateTime> completionDates;
  final Color color;
  final bool isArchived;
  final List<String> tags;
  final int reminderHour;
  final int reminderMinute;
  final bool reminderEnabled;

  Habit({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.targetDays,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.completedDays = 0,
    required this.createdDate,
    this.lastCompletedDate,
    this.completionDates = const [],
    this.color = Colors.blue,
    this.isArchived = false,
    this.tags = const [],
    this.reminderHour = 20,
    this.reminderMinute = 0,
    this.reminderEnabled = false,
  });

  double get progress {
    if (targetDays == 0) return 0.0;
    return completedDays / targetDays;
  }

  bool get isCompletedToday {
    final today = DateTime.now();
    return completionDates.any((date) =>
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day);
  }

  bool get isCompletedYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return completionDates.any((date) =>
        date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'targetDays': targetDays,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'completedDays': completedDays,
      'createdDate': createdDate.toIso8601String(),
      'lastCompletedDate': lastCompletedDate?.toIso8601String(),
      'completionDates':
          completionDates.map((date) => date.toIso8601String()).toList(),
      'color': color.toARGB32(),
      'isArchived': isArchived,
      'tags': tags,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'reminderEnabled': reminderEnabled,
    };
  }

  factory Habit.fromFirestore(Map<String, dynamic> data, String id) {
    return Habit(
      id: id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      targetDays: data['targetDays'] ?? 21,
      currentStreak: data['currentStreak'] ?? 0,
      longestStreak: data['longestStreak'] ?? 0,
      completedDays: data['completedDays'] ?? 0,
      createdDate: DateTime.parse(data['createdDate']),
      lastCompletedDate: data['lastCompletedDate'] != null
          ? DateTime.parse(data['lastCompletedDate'])
          : null,
      completionDates: (data['completionDates'] as List<dynamic>?)
              ?.map((date) => DateTime.parse(date))
              .toList() ??
          [],
      color: Color(data['color'] ?? Colors.blue.toARGB32()),
      isArchived: data['isArchived'] ?? false,
      tags: List<String>.from(data['tags'] ?? []),
      reminderHour: data['reminderHour'] ?? 20,
      reminderMinute: data['reminderMinute'] ?? 0,
      reminderEnabled: data['reminderEnabled'] ?? false,
    );
  }

  Habit copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    int? targetDays,
    int? currentStreak,
    int? longestStreak,
    int? completedDays,
    DateTime? createdDate,
    DateTime? lastCompletedDate,
    List<DateTime>? completionDates,
    Color? color,
    bool? isArchived,
    List<String>? tags,
    int? reminderHour,
    int? reminderMinute,
    bool? reminderEnabled,
  }) {
    return Habit(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      targetDays: targetDays ?? this.targetDays,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      completedDays: completedDays ?? this.completedDays,
      createdDate: createdDate ?? this.createdDate,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      completionDates: completionDates ?? this.completionDates,
      color: color ?? this.color,
      isArchived: isArchived ?? this.isArchived,
      tags: tags ?? this.tags,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
    );
  }
}
