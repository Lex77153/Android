import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:soobshi/providers/locale_provider.dart';
import 'package:soobshi/screens/main_screen.dart';

import 'test_app.dart';

Future<void> openNews(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('tab_news')));
  await tester.pump();
  await tester.pump(); // postFrame -> load
  await tester.pump(); // ответ
}

void main() {
  testWidgets('лента новостей из MockClient и подпись источника', (
    tester,
  ) async {
    await pumpApp(tester);
    await openNews(tester);

    expect(find.text('Новости'), findsWidgets);
    expect(find.text('Источник: Tengrinews.kz'), findsOneWidget);
    expect(
      find.text('Первая тестовая новость & ещё кое-что'),
      findsOneWidget,
    );
    expect(
      find.text('В Астане «открыли» новый мост. Движение запустят в декабре.'),
      findsOneWidget,
    );
    expect(find.textContaining('Tengrinews.kz · '), findsWidgets);
    // Без картинки — заглушка с иконкой, без падения.
    expect(find.byIcon(Icons.newspaper_outlined), findsWidgets);
  });

  testWidgets('переключатель открывает «Что нового», текущая версия помечена', (
    tester,
  ) async {
    await pumpApp(tester);
    await openNews(tester);

    await tester.tap(find.text('Что нового в приложении'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Версия 0.4.0'), findsOneWidget);
    expect(find.text('Версия 0.3.0'), findsOneWidget);
    expect(find.text('Текущая'), findsOneWidget);
    expect(find.text('Новая вкладка Новости'), findsOneWidget);
    expect(find.text('Три языка'), findsOneWidget);

    await tester.tap(find.text('Новости Казахстана'));
    await tester.pump();
    expect(
      find.text('Первая тестовая новость & ещё кое-что'),
      findsOneWidget,
    );
  });

  testWidgets('ошибка: сообщение и «Повторить» загружает ленту', (tester) async {
    var fail = true;
    final client = MockClient(
      (_) async => fail
          ? http.Response('', 500)
          : http.Response.bytes(
              File('test/fixtures/news.rss').readAsBytesSync(),
              200,
            ),
    );
    await pumpApp(tester, newsClient: client);
    await openNews(tester);

    expect(find.byKey(const Key('retry_button')), findsOneWidget);
    expect(find.text('Источник: Tengrinews.kz'), findsNothing);

    fail = false;
    await tester.tap(find.byKey(const Key('retry_button')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('retry_button')), findsNothing);
    expect(
      find.text('Первая тестовая новость & ещё кое-что'),
      findsOneWidget,
    );
  });

  testWidgets('смена языка перезагружает ленту на нужном языке', (
    tester,
  ) async {
    final hosts = <String>[];
    final client = MockClient((req) async {
      hosts.add(req.url.host);
      return http.Response.bytes(
        File('test/fixtures/news.rss').readAsBytesSync(),
        200,
      );
    });
    await pumpApp(
      tester,
      newsClient: client,
      prefs: {'locale_daniel': 'kk'},
    );
    await openNews(tester);
    expect(hosts, ['kaz.tengrinews.kz']);
    expect(find.text('Қазақстан жаңалықтары'), findsOneWidget);

    tester
        .element(find.byType(MainScreen))
        .read<LocaleProvider>()
        .setLocale(LocaleProvider.english);
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(hosts, ['kaz.tengrinews.kz', 'en.tengrinews.kz']);
    expect(find.text('Kazakhstan news'), findsOneWidget);
    expect(find.text('Source: Tengrinews.kz'), findsOneWidget);
  });

  group('«Что нового» после обновления', () {
    testWidgets('первая установка: лист не показывается, версия сохраняется', (
      tester,
    ) async {
      final env = await pumpApp(tester, lastSeenVersion: null);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('whats_new_title')), findsNothing);
      expect(env.storage.loadLastSeenVersion(), '0.4.0');
    });

    testWidgets('та же версия: лист не показывается', (tester) async {
      await pumpApp(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('whats_new_title')), findsNothing);
    });

    testWidgets('обновление: лист показывается, «Понятно» закрывает', (
      tester,
    ) async {
      final env = await pumpApp(tester, lastSeenVersion: '0.3.0');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Что нового в версии 0.4.0'), findsOneWidget);
      expect(find.text('Новая вкладка Новости'), findsWidgets);
      expect(env.storage.loadLastSeenVersion(), '0.4.0');

      await tester.tap(find.byKey(const Key('whats_new_ok')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('whats_new_title')), findsNothing);
    });

    testWidgets('профиль: «О приложении · версия» открывает журнал', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('tab_profile')));
      await tester.pump();
      await scrollToProfileItem(tester, find.byKey(const Key('about_tile')));
      expect(find.text('О приложении · версия 0.4.0'), findsOneWidget);
      await tester.tap(find.byKey(const Key('about_tile')));
      await tester.pumpAndSettle();
      expect(find.text('Версия 0.4.0'), findsOneWidget);
      expect(find.text('Текущая'), findsOneWidget);
    });
  });

  for (final lang in ['ru', 'kk', 'en']) {
    for (final size in const [Size(320, 568), Size(1280, 800)]) {
      testWidgets('нет overflow на «Новости», $lang ${size.width.toInt()}', (
        tester,
      ) async {
        await pumpApp(
          tester,
          size: size,
          prefs: {'locale_daniel': lang},
        );
        await openNews(tester);
        expect(tester.takeException(), isNull);
        // Правый сегмент.
        final box = tester.getRect(find.byKey(const Key('news_segments')));
        await tester.tapAt(Offset(box.right - 20, box.center.dy));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('нет overflow на ошибке новостей, 320x568', (tester) async {
    await pumpApp(
      tester,
      size: const Size(320, 568),
      newsClient: MockClient((_) async => http.Response('', 500)),
    );
    await openNews(tester);
    expect(find.byKey(const Key('retry_button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
