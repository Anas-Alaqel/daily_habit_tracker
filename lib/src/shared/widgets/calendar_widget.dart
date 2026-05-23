import 'package:flutter/material.dart';

class CalendarWidget extends StatelessWidget {
  final List<DateTime> completionDates;
  final Color color;

  const CalendarWidget({
    Key? key,
    required this.completionDates,
    this.color = Colors.blue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;
    final daysInMonth = DateTime(currentYear, currentMonth + 1, 0).day;
    final firstDay = DateTime(currentYear, currentMonth, 1);
    final startingWeekday = firstDay.weekday % 7; // 0 = Sunday, 6 = Saturday

    // Group completion dates by day
    final completedDays = <int>{};
    for (final date in completionDates) {
      if (date.year == currentYear && date.month == currentMonth) {
        completedDays.add(date.day);
      }
    }

    return Column(
      children: [
        // Month header
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            _getMonthName(currentMonth),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        // Weekday headers
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 7,
          childAspectRatio: 1.5,
          children: ['أ', 'إ', 'ث', 'أ', 'خ', 'ج', 'س']
              .map((day) => Center(
                    child: Text(
                      day,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        // Calendar days
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 7,
          childAspectRatio: 1.5,
          children: List.generate(42, (index) {
            final dayIndex = index - startingWeekday + 1;

            if (dayIndex < 1 || dayIndex > daysInMonth) {
              return const SizedBox.shrink();
            }

            final isCompleted = completedDays.contains(dayIndex);
            final isToday = dayIndex == now.day;

            return Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: isCompleted
                    ? color.withValues(alpha: 0.3)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: isToday
                    ? Border.all(color: color, width: 2)
                    : Border.all(color: Colors.grey.shade200),
              ),
              child: Center(
                child: Text(
                  dayIndex.toString(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? color : Colors.black,
                  ),
                ),
              ),
            );
          }),
        ),
        // Legend
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: color),
                ),
              ),
              const SizedBox(width: 8),
              const Text('مكتملة'),
              const SizedBox(width: 16),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  border: Border.all(color: color, width: 2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              const Text('اليوم'),
            ],
          ),
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return months[month - 1];
  }
}
