import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/providers/my_reports_provider.dart';
import 'package:soobshi/services/storage_service.dart';

import '../fakes.dart';

void main() {
  const day = Duration(days: 1);
  final start = DateTime(2026, 6, 1, 12);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('добавление: новое сверху, активных столько же', () async {
    final storage = await StorageService.create();
    final p = MyReportsProvider(storage, 'a', clock: () => start, day: day);
    var notified = 0;
    p.addListener(() => notified++);

    await p.add(makeReport(id: 'm1', createdAt: start, isMine: true));
    await p.add(makeReport(id: 'm2', createdAt: start, isMine: true));
    expect(p.reports.map((r) => r.id), ['m2', 'm1']);
    expect(p.activeCount, 2);
    expect(notified, 2);
    p.dispose();
  });

  test('обращения сохраняются и читаются после «перезапуска»', () async {
    final storage = await StorageService.create();
    final p = MyReportsProvider(storage, 'a', clock: () => start, day: day);
    await p.add(makeReport(id: 'm1', createdAt: start, isMine: true));
    p.dispose();

    final again = MyReportsProvider(
      await StorageService.create(),
      'a',
      clock: () => start,
      day: day,
    );
    expect(again.reports.single.id, 'm1');
    expect(again.reports.single.isMine, isTrue);
    again.dispose();
  });

  test('у двух аккаунтов раздельные обращения', () async {
    final storage = await StorageService.create();
    final a = MyReportsProvider(storage, 'a', clock: () => start, day: day);
    await a.add(makeReport(id: 'm1', createdAt: start, isMine: true));
    final b = MyReportsProvider(storage, 'b', clock: () => start, day: day);
    expect(b.reports, isEmpty);
    a.dispose();
    b.dispose();
  });

  test('при загрузке статус пересчитывается по возрасту', () async {
    final storage = await StorageService.create();
    await storage.saveMyReports('a', [
      makeReport(id: 'old', createdAt: start, isMine: true),
    ]);
    final p = MyReportsProvider(
      storage,
      'a',
      clock: () => start.add(const Duration(days: 6)),
      day: day,
    );
    expect(p.reports.single.status, ReportStatus.fixed);
    expect(p.activeCount, 0);
    expect(p.fixedCount, 1);
    p.dispose();
  });

  test('Timer.periodic раз в 30 с меняет статус и активные', () async {
    final storage = await StorageService.create();
    var now = start;
    fakeAsync((async) {
      final p = MyReportsProvider(
        storage,
        'a',
        clock: () => now,
        day: const Duration(minutes: 1),
      );
      p.add(makeReport(id: 'm1', createdAt: start, isMine: true));
      async.flushMicrotasks();
      expect(p.reports.single.status, ReportStatus.accepted);
      expect(p.activeCount, 1);

      var notified = 0;
      p.addListener(() => notified++);

      now = start.add(const Duration(minutes: 2));
      async.elapse(const Duration(seconds: 30));
      expect(p.reports.single.status, ReportStatus.inProgress);
      expect(notified, 1);

      now = start.add(const Duration(minutes: 6));
      async.elapse(const Duration(seconds: 30));
      expect(p.reports.single.status, ReportStatus.fixed);
      expect(p.reports.single.fixedAt, start.add(const Duration(minutes: 5)));
      expect(p.activeCount, 0);

      // Без изменений слушатели не беспокоим.
      async.elapse(const Duration(seconds: 60));
      expect(notified, 2);

      p.dispose();
      expect(async.pendingTimers, isEmpty);
    });
  });
}
