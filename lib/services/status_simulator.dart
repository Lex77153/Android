import '../models/report.dart';

// Демо-режим: «день» длится одну минуту, чтобы на защите успеть показать,
// как обращение переходит «Принято» -> «В работе» -> «Исправлено».
// Для настоящего времени поставьте false.
const bool kDemoMode = true;

const Duration _realDay = Duration(days: 1);
const Duration _demoDay = Duration(minutes: 1);

// Длительность одного «дня» с учётом демо-режима.
Duration get simulatedDay => kDemoMode ? _demoDay : _realDay;

// Статус по возрасту обращения (чистая функция, легко тестируется):
// меньше 1 дня — Принято, от 1 до 5 дней — В работе, от 5 — Исправлено.
ReportStatus statusForAge(Duration age, {Duration? day}) {
  final d = day ?? simulatedDay;
  if (age < d) return ReportStatus.accepted;
  if (age < d * 5) return ReportStatus.inProgress;
  return ReportStatus.fixed;
}

// Пересчитывает статус своего обращения на момент now.
// Исправленное обращение остаётся исправленным, fixedAt = createdAt + 5 дней.
Report simulateReport(Report report, DateTime now, {Duration? day}) {
  final d = day ?? simulatedDay;
  final status = statusForAge(now.difference(report.createdAt), day: d);
  if (status == report.status) return report;
  return report.copyWith(
    status: status,
    fixedAt: status == ReportStatus.fixed
        ? report.createdAt.add(d * 5)
        : report.fixedAt,
  );
}
