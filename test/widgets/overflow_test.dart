import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/providers/my_reports_provider.dart';
import 'package:soobshi/screens/main_screen.dart';
import 'package:provider/provider.dart';

import '../fakes.dart';
import 'test_app.dart';

// Переполнение (overflow) в тестах превращается в ошибку и роняет тест.
void main() {
  const sizes = {'320x568': Size(320, 568), '1280x800': Size(1280, 800)};

  for (final entry in sizes.entries) {
    testWidgets('нет overflow на вкладках, ${entry.key}', (tester) async {
      await pumpApp(tester, size: entry.value);
      final mine = tester
          .element(find.byType(MainScreen))
          .read<MyReportsProvider>();
      await mine.add(
        makeReport(
          id: 'my1',
          isMine: true,
          description: 'Очень длинное описание проблемы ' * 6,
          address:
              'Очень длинный адрес улицы Какой-то-Очень-Длинной, дом 123456',
          createdAt: DateTime.now(),
        ),
      );
      await mine.add(
        makeReport(
          id: 'my2',
          isMine: true,
          status: ReportStatus.fixed,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          fixedAt: DateTime.now(),
        ),
      );
      await tester.pump();

      for (final key in ['tab_feed', 'tab_news', 'tab_mine', 'tab_profile']) {
        await tester.tap(find.byKey(Key(key)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: key);
      }

      // Экран обращения и новое обращение.
      await tester.tap(find.byKey(const Key('tab_feed')));
      await tester.pump();
      await tester.tap(find.byType(ListView).first, warnIfMissed: false);
      await tester.tap(find.byKey(const Key('report_fab')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(const Key('take_photo_button')));
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('нет overflow на экране входа 320x568', (tester) async {
    await pumpApp(tester, loggedIn: false, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
  });
}
