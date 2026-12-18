import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';

// Полоска срока: «осталось N дн. из 7» / «просрочено» / «исправлено за N дн.».
// Цвета берём у статуса обращения (DisplayStatus).
class DeadlineBar extends StatelessWidget {
  final Report report;

  const DeadlineBar({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final l = context.l10n;
    final totalDays = kReportDeadline.inDays;
    final String text;
    final Color color;
    final double value;

    if (!report.isActive) {
      text = l.fixedInCapital(report.daysToFix);
      color = DisplayStatus.fixed.accent(brightness);
      value = 1;
    } else if (report.isOverdue) {
      text = l.overdueAgo(report.daysOverdue);
      color = DisplayStatus.overdue.accent(brightness);
      value = 1;
    } else {
      final left = report.daysLeft;
      text = l.daysLeftOfTotal(left, totalDays);
      color = (left <= 2 ? DisplayStatus.inProgress : DisplayStatus.accepted)
          .accent(brightness);
      value = (totalDays - left) / totalDays;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.18),
          ),
        ),
      ],
    );
  }
}
