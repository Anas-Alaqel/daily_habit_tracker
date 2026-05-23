import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daily_habit_tracker/src/features/habits/application/habit_provider.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitState = ref.watch(habitProvider);

    final activeHabits = habitState.activeHabits;
    final completedHabits = habitState.completedTodayHabits;
    final archivedHabits = habitState.archivedHabits;

    // Calculate statistics
    final totalHabits = activeHabits.length + archivedHabits.length;
    final completionRate = activeHabits.isEmpty
        ? 0.0
        : (completedHabits.length / activeHabits.length) * 100;

    final totalStreak = habitState.totalStreakDays;
    final totalCompletedDays =
        activeHabits.fold(0, (sum, habit) => sum + habit.completedDays);

    // Calculate success rate
    final totalTargetDays =
        activeHabits.fold(0, (sum, habit) => sum + habit.targetDays);
    final successRate = totalTargetDays > 0
        ? (totalCompletedDays / totalTargetDays) * 100
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإحصائيات'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Cards
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildStatCard(
                  context,
                  'العادات النشطة',
                  '${activeHabits.length}',
                  Icons.track_changes,
                  Colors.blue,
                ),
                _buildStatCard(
                  context,
                  'أيام متتالية',
                  '$totalStreak',
                  Icons.local_fire_department,
                  Colors.orange,
                ),
                _buildStatCard(
                  context,
                  'نسبة الإنجاز',
                  '${completionRate.toStringAsFixed(1)}%',
                  Icons.percent,
                  Colors.green,
                ),
                _buildStatCard(
                  context,
                  'معدل النجاح',
                  '${successRate.toStringAsFixed(1)}%',
                  Icons.star,
                  Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Progress by Habit
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'التقدم حسب العادة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...activeHabits.map((habit) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    habit.title,
                                    style: const TextStyle(fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${(habit.progress * 100).toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: habit.color,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: habit.progress,
                                backgroundColor: Colors.grey[200],
                                color: habit.color,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${habit.completedDays}/${habit.targetDays} يوم',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  '${habit.currentStreak} يوم متتالي',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Completion Calendar
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'إنجاز الشهر',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildMonthlyStats(activeHabits),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Streak Leaders
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'أفضل السلاسل',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...activeHabits
                        .where((habit) => habit.currentStreak > 0)
                        .toList()
                        .sortedByStreak()
                        .take(5)
                        .map((habit) {
                      return ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: habit.color.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_fire_department,
                            color: habit.color,
                          ),
                        ),
                        title: Text(habit.title),
                        subtitle: Text('${habit.currentStreak} يوم متتالي'),
                        trailing: Chip(
                          label: Text('${habit.longestStreak}'),
                          backgroundColor: habit.color.withValues(alpha: 0.1),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Habit Distribution
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'توزيع العادات',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              _buildDistributionItem(
                                'النشطة',
                                activeHabits.length,
                                totalHabits,
                                Colors.blue,
                              ),
                              _buildDistributionItem(
                                'المحفوظة',
                                archivedHabits.length,
                                totalHabits,
                                Colors.grey,
                              ),
                              _buildDistributionItem(
                                'المكتملة اليوم',
                                completedHabits.length,
                                totalHabits,
                                Colors.green,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: Stack(
                            children: [
                              Center(
                                child: Text(
                                  '${activeHabits.length}\nعادات',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyStats(List habits) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final monthCompletions = <int, int>{};

    for (final habit in habits) {
      for (final date in habit.completionDates) {
        if (date.year == now.year && date.month == now.month) {
          monthCompletions[date.day] = (monthCompletions[date.day] ?? 0) + 1;
        }
      }
    }

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: daysInMonth,
          itemBuilder: (context, index) {
            final day = index + 1;
            final completions = monthCompletions[day] ?? 0;

            Color color;
            if (completions == 0) {
              color = Colors.grey[200]!;
            } else if (completions == 1) {
              color = Colors.green[100]!;
            } else if (completions == 2) {
              color = Colors.green[300]!;
            } else {
              color = Colors.green;
            }

            return Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Text(
                  day.toString(),
                  style: TextStyle(
                    color: completions > 0 ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text('لا إنجاز'),
            const SizedBox(width: 16),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text('إنجاز'),
            const SizedBox(width: 16),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text('عدة إنجازات'),
          ],
        ),
      ],
    );
  }

  Widget _buildDistributionItem(
    String category,
    int count,
    int total,
    Color color,
  ) {
    final percentage = total > 0 ? (count / total * 100) : 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(category),
          ),
          Text('$count (${percentage.toStringAsFixed(1)}%)'),
        ],
      ),
    );
  }
}

extension on List {
  List sortedByStreak() {
    return [...this]
      ..sort((a, b) => b.currentStreak.compareTo(a.currentStreak));
  }
}
