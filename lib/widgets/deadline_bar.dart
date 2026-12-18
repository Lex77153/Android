import 'package:flutter/material.dart';

import '../models/report.dart';
import '../theme/app_theme.dart';

// Полоска срока: «осталось N дн. из 7» / «просрочено» / «исправлено за N дн.».
class DeadlineBar extends StatelessWidget {
  final Report report;

  const DeadlineBar({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final totalDays = kReportDeadline.inDays;
    final String text;
    final Color color;
    final double value;

    if (!report.isActive) {
      text = 'Исправлено за ${report.daysToFix} дн.';
      color = AppColors.fixed;
      value = 1;
    } else if (report.isOverdue) {
      text = 'Срок исправления истёк (просрочено)';
      color = AppColors.overdue;
      value = 1;
    } else {
      final left = report.daysLeft;
      text = 'Осталось $left дн. из $totalDays';
      color = left <= 2 ? AppColors.inProgress : AppColors.primary;
      value = (totalDays - left) / totalDays;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
          ),
        ),
      ],
    );
  }
}
