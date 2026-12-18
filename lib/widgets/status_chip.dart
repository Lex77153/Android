import 'package:flutter/material.dart';

import '../models/report.dart';
import '../theme/app_theme.dart';

// Цвет и подпись статуса с учётом просрочки: просроченное — красное.
Color reportStatusColor(Report r) =>
    r.isOverdue ? AppColors.overdue : r.status.color;

String reportStatusLabel(Report r) =>
    r.isOverdue ? 'Просрочено' : r.status.label;

// Маленькая «таблетка» со статусом обращения.
class StatusChip extends StatelessWidget {
  final Report report;

  const StatusChip({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final color = reportStatusColor(report);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        reportStatusLabel(report),
        maxLines: 1,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
