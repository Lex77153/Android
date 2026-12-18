import 'dart:io';

import 'package:flutter/material.dart';

import '../models/report.dart';

// Фото обращения. Есть снимок (свои обращения) — показываем файл,
// иначе — градиент цвета категории с крупной иконкой.
// Оборачиваем в Hero: фото «перелетает» с карточки на экран обращения.
class ReportPhoto extends StatelessWidget {
  final Report report;
  final double? height;
  final double borderRadius;
  // false — без Hero (если на экране уже есть такой же тег).
  final bool hero;

  const ReportPhoto({
    super.key,
    required this.report,
    this.height,
    this.borderRadius = 16,
    this.hero = true,
  });

  @override
  Widget build(BuildContext context) {
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: _content(),
      ),
    );
    if (!hero) return photo;
    return Hero(tag: 'report-photo-${report.id}', child: photo);
  }

  Widget _content() {
    final path = report.photoPath;
    if (path != null) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        // Файл могли удалить — показываем заглушку, а не ошибку.
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    final color = report.category.color;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.35)!],
        ),
      ),
      child: Center(
        child: Icon(
          report.category.icon,
          size: 56,
          color: Colors.white.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}
