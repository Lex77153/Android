import 'package:flutter/material.dart';

import '../models/report.dart';
import '../theme/app_theme.dart';

// Шкала из трёх шагов: Принято -> В работе -> Исправлено.
class StatusTimeline extends StatelessWidget {
  final ReportStatus status;

  const StatusTimeline({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final steps = ReportStatus.values;
    final current = status.index;
    final grey = Theme.of(context).disabledColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    // Линия слева от кружка (у первого шага её нет).
                    Expanded(
                      child: Container(
                        height: 3,
                        color: i == 0
                            ? Colors.transparent
                            : (i <= current ? steps[i].color : grey),
                      ),
                    ),
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: i <= current ? steps[i].color : grey,
                      child: Icon(
                        i <= current ? Icons.check : Icons.circle,
                        size: i <= current ? 16 : 6,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 3,
                        color: i == steps.length - 1
                            ? Colors.transparent
                            : (i < current ? steps[i + 1].color : grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i].label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: i == current
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: i == current ? AppColors.primary : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
