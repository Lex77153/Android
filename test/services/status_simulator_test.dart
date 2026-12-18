import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/services/status_simulator.dart';

import '../fakes.dart';

void main() {
  const day = Duration(days: 1);

  group('statusForAge', () {
    test('меньше дня — Принято', () {
      expect(statusForAge(Duration.zero, day: day), ReportStatus.accepted);
      expect(
        statusForAge(const Duration(hours: 23), day: day),
        ReportStatus.accepted,
      );
    });

    test('от 1 до 5 дней — В работе', () {
      expect(statusForAge(day, day: day), ReportStatus.inProgress);
      expect(
        statusForAge(const Duration(days: 4, hours: 23), day: day),
        ReportStatus.inProgress,
      );
    });

    test('от 5 дней — Исправлено', () {
      expect(
        statusForAge(const Duration(days: 5), day: day),
        ReportStatus.fixed,
      );
      expect(
        statusForAge(const Duration(days: 30), day: day),
        ReportStatus.fixed,
      );
    });

    test('демо-день в одну минуту', () {
      const minute = Duration(minutes: 1);
      expect(
        statusForAge(const Duration(seconds: 30), day: minute),
        ReportStatus.accepted,
      );
      expect(
        statusForAge(const Duration(minutes: 2), day: minute),
        ReportStatus.inProgress,
      );
      expect(
        statusForAge(const Duration(minutes: 5), day: minute),
        ReportStatus.fixed,
      );
    });
  });

  test('kDemoMode включён: день по умолчанию — 1 минута', () {
    expect(kDemoMode, isTrue);
    expect(simulatedDay, const Duration(minutes: 1));
  });

  group('simulateReport', () {
    final created = DateTime(2026, 1, 1, 12);

    test('исправленное получает fixedAt = createdAt + 5 дней', () {
      final r = makeReport(createdAt: created);
      final out = simulateReport(
        r,
        created.add(const Duration(days: 6)),
        day: day,
      );
      expect(out.status, ReportStatus.fixed);
      expect(out.fixedAt, created.add(const Duration(days: 5)));
    });

    test('статус не изменился — возвращается тот же объект', () {
      final r = makeReport(createdAt: created);
      expect(identical(simulateReport(r, created, day: day), r), isTrue);
    });
  });
}
