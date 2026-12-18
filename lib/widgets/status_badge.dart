import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';

// Бейдж статуса: иконка + текст на светлом фоне цвета статуса.
// Кладём только на белую часть карточки, никогда на цветной фон,
// поэтому статус читается и без цвета (есть иконка и слово).
class StatusBadge extends StatelessWidget {
  final DisplayStatus status;
  // Свой текст (например «Исправлено за 3 дн.»); по умолчанию — название статуса.
  final String? label;

  const StatusBadge({super.key, required this.status, this.label});

  // Бейдж статуса обращения с учётом просрочки.
  factory StatusBadge.of(Report report, {Key? key}) =>
      StatusBadge(key: key, status: report.displayStatus);

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final fg = status.badgeForeground(brightness);
    final text = label ?? status.label(context.l10n);
    return Semantics(
      // Статус читается словом, иконка для диктора не нужна.
      label: context.l10n.semStatus(text),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: status.badgeBackground(brightness),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: 16, color: fg),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
