import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/theme/app_theme.dart';

// Контраст двух цветов по WCAG (фон непрозрачный).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Report report(ReportStatus status, {required int hoursAgo}) => Report(
  id: 'x',
  category: ReportCategory.road,
  description: 'd',
  address: 'a',
  lat: 0,
  lng: 0,
  createdAt: DateTime(2026, 1, 1).subtract(Duration(hours: hoursAgo)),
  status: status,
);

void main() {
  test('у каждого статуса своя иконка и подпись', () {
    final icons = DisplayStatus.values.map((s) => s.icon).toSet();
    final labels = DisplayStatus.values.map((s) => s.label).toSet();
    expect(icons.length, DisplayStatus.values.length);
    expect(labels, {'Принято', 'В работе', 'Исправлено', 'Просрочено'});
  });

  test('просрочка перекрывает «Принято» и «В работе», но не «Исправлено»', () {
    final now = DateTime(2026, 1, 1);
    expect(
      report(ReportStatus.accepted, hoursAgo: 24).displayStatusAt(now),
      DisplayStatus.accepted,
    );
    expect(
      report(ReportStatus.inProgress, hoursAgo: 24 * 8).displayStatusAt(now),
      DisplayStatus.overdue,
    );
    expect(
      report(ReportStatus.fixed, hoursAgo: 24 * 8).displayStatusAt(now),
      DisplayStatus.fixed,
    );
  });

  test('контраст текста бейджа к его фону не меньше 4.5:1', () {
    for (final s in DisplayStatus.values) {
      final lightBg = s.badgeBackground(Brightness.light);
      expect(
        contrast(s.badgeForeground(Brightness.light), lightBg),
        greaterThanOrEqualTo(4.5),
        reason: '${s.name} light',
      );
      // Тёмная тема: фон бейджа полупрозрачный, считаем поверх карточки.
      final darkBg = Color.alphaBlend(
        s.badgeBackground(Brightness.dark),
        AppColors.darkCard,
      );
      expect(
        contrast(s.badgeForeground(Brightness.dark), darkBg),
        greaterThanOrEqualTo(4.5),
        reason: '${s.name} dark',
      );
    }
  });
}
