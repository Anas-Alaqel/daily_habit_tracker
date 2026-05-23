import 'package:flutter/material.dart';

class ProgressChart extends StatelessWidget {
  final double progress;
  final double size;

  const ProgressChart({
    Key? key,
    required this.progress,
    this.size = 120,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progressColor = _getProgressColor(progress, theme);

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 12,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            Text(
              '${(progress * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: size * 0.2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          _getProgressMessage(progress),
          style: TextStyle(
            fontSize: 14,
            color: theme.hintColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Color _getProgressColor(double progress, ThemeData theme) {
    if (progress < 0.3) {
      return Colors.red;
    } else if (progress < 0.6) {
      return Colors.orange;
    } else if (progress < 0.9) {
      return Colors.blue;
    } else {
      return Colors.green;
    }
  }

  String _getProgressMessage(double progress) {
    if (progress == 0) return 'ابدأ بعادتك الأولى!';
    if (progress < 0.3) return 'بداية رائعة! استمر!';
    if (progress < 0.6) return 'تقدم جيد! أحسنت!';
    if (progress < 0.9) return 'ممتاز! كادت تنتهي!';
    return 'مذهل! أنت خبير في العادات!';
  }
}
