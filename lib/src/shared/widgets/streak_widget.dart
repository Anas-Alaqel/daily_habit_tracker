import 'package:flutter/material.dart';

class StreakWidget extends StatelessWidget {
  final int currentStreak;
  final int? longestStreak;
  final int? totalHabits;
  final Color? color;

  const StreakWidget({
    Key? key,
    required this.currentStreak,
    this.longestStreak,
    this.totalHabits,
    this.color,
  }) : super(key: key);

  factory StreakWidget.small({
    required int streak,
    Color? color,
  }) {
    return StreakWidget(
      currentStreak: streak,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final streakColor = color ?? theme.primaryColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: streakColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: streakColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department,
            size: 16,
            color: streakColor,
          ),
          const SizedBox(width: 4),
          Text(
            '$currentStreak',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: streakColor,
            ),
          ),
          if (longestStreak != null) ...[
            const SizedBox(width: 4),
            Text(
              '/$longestStreak',
              style: TextStyle(
                fontSize: 12,
                color: theme.hintColor,
              ),
            ),
          ],
          if (totalHabits != null) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.track_changes,
              size: 14,
              color: theme.hintColor,
            ),
            const SizedBox(width: 2),
            Text(
              '$totalHabits',
              style: TextStyle(
                fontSize: 12,
                color: theme.hintColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
