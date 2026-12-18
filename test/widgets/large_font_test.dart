import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:eskert/models/report.dart';
import 'package:eskert/providers/my_reports_provider.dart';
import 'package:eskert/screens/main_screen.dart';
import 'package:eskert/screens/report_details_screen.dart';
import 'package:eskert/widgets/report_card.dart' show openReportDetails;

import '../fakes.dart';
import 'test_app.dart';

// Крупный шрифт (1.6) и альбомная ориентация: ни одного переполнения.
// Переполнение (overflow) в тестах превращается в ошибку.
void main() {
  const cases = {
    'крупный шрифт 1.6, 360x780': (Size(360, 780), 1.6),
    'альбомная 780x360': (Size(780, 360), 1.0),
    'альбомная 780x360 и шрифт 1.6': (Size(780, 360), 1.6),
  };

  for (final entry in cases.entries) {
    final (size, scale) = entry.value;

    testWidgets('нет overflow: ${entry.key}', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpApp(tester, size: size);

      final mine = tester
          .element(find.byType(MainScreen))
          .read<MyReportsProvider>();
      await mine.add(
        makeReport(
          id: 'my1',
          isMine: true,
          category: ReportCategory.crossing,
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
      expect(tester.takeException(), isNull, reason: 'лента');

      for (final key in ['tab_news', 'tab_mine', 'tab_profile']) {
        await tester.tap(find.byKey(Key(key)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull, reason: key);
      }

      // «Что нового» в сегментах новостей.
      await tester.tap(find.byKey(const Key('tab_news')));
      await tester.pump();
      await tester.tap(
        find.byKey(const Key('news_segments')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'новости');

      // Экран обращения.
      await tester.tap(find.byKey(const Key('tab_feed')));
      await tester.pump();
      openReportDetails(
        tester.element(find.byType(MainScreen)),
        makeReport(
          id: 'd1',
          description: 'Длинное описание ' * 12,
          createdAt: DateTime.now(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: 'обращение');
      expect(find.byType(ReportDetailsScreen), findsOneWidget);
      Navigator.of(tester.element(find.byType(ReportDetailsScreen))).pop();
      await tester.pump(const Duration(seconds: 1));

      // Новое обращение: до и после снимка.
      await tester.tap(find.byKey(const Key('report_fab')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: 'новое обращение');
      await tester.ensureVisible(find.byKey(const Key('take_photo_button')));
      await tester.tap(find.byKey(const Key('take_photo_button')));
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'после снимка');
      await tester.tap(
        find.byKey(const Key('category_crossing')),
        warnIfMissed: false,
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'категория выбрана');
    });

    testWidgets('нет overflow на экране входа: ${entry.key}', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpApp(tester, loggedIn: false, size: size);
      expect(tester.takeException(), isNull, reason: 'вход');
    });
  }

  testWidgets('плашка «нет интернета» не переполняется при шрифте 1.6', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    // Сначала ответ есть, затем сеть пропадает: лента остаётся с плашкой.
    var fail = false;
    final client = MockClient(
      (r) async => fail
          ? throw http.ClientException('x')
          : (await okClient().get(r.url)),
    );
    await pumpApp(tester, client: client, size: const Size(360, 780));
    fail = true;
    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, 300),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('offline_banner')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
