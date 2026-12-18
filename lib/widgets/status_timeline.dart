import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';

// Шкала из трёх шагов: Принято -> В работе -> Исправлено.
// Пройденные шаги закрашены цветом статуса и отмечены галочкой.
class StatusTimeline extends StatelessWidget {
  final ReportStatus status;

  const StatusTimeline({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final steps = ReportStatus.values;
    final current = status.index;
    final grey = Theme.of(context).disabledColor;
    Color colorOf(int i) => steps[i].display.accent(brightness);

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
                            : (i <= current ? colorOf(i) : grey),
                      ),
                    ),
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: i <= current ? colorOf(i) : grey,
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
                            : (i < current ? colorOf(i + 1) : grey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i].label(context.l10n),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: i == current
                        ? FontWeight.w800
                        : FontWeight.w500,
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
