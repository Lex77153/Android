import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/report.dart';
import '../theme/app_theme.dart';

// Фото обращения. Есть снимок (свои обращения) — показываем файл,
// иначе — светло-синий квадрат с иконкой категории.
// Оборачиваем в Hero: фото «перелетает» с карточки на экран обращения.
class ReportPhoto extends StatelessWidget {
  final Report report;
  final double? height;
  // По умолчанию на всю ширину; миниатюре в карточке задаём размер.
  final double? width;
  final double borderRadius;
  final double iconSize;
  // false — без Hero (если на экране уже есть такой же тег).
  final bool hero;

  const ReportPhoto({
    super.key,
    required this.report,
    this.height,
    this.width = double.infinity,
    this.borderRadius = 12,
    this.iconSize = 40,
    this.hero = true,
  });

  @override
  Widget build(BuildContext context) {
    final photo = Semantics(
      label: context.l10n.semReportPhoto(report.category.label(context.l10n)),
      image: true,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(height: height, width: width, child: _content(context)),
      ),
    );
    if (!hero) return photo;
    return Hero(tag: 'report-photo-${report.id}', child: photo);
  }

  Widget _content(BuildContext context) {
    final path = report.photoPath;
    if (path != null) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        // Файл могли удалить — показываем заглушку, а не ошибку.
        errorBuilder: (_, _, _) => _placeholder(context),
      );
    }
    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return ColoredBox(
      color: AppColors.tileColor(brightness),
      child: Center(
        child: Icon(
          report.category.icon,
          size: iconSize,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
