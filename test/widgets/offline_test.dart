import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:eskert/providers/reports_provider.dart';
import 'package:eskert/services/storage_service.dart';

import 'test_app.dart';

http.Client _down() =>
    MockClient((_) async => throw http.ClientException('нет сети'));

void main() {
  final cachedAt = DateTime(2026, 12, 18, 21, 40);
  final cacheKey = '${StorageService.cachePrefix}${ReportsProvider.cacheName}';
  final cacheValue = jsonEncode({
    'at': cachedAt.toIso8601String(),
    'body': jsonEncode(serverData()),
  });

  testWidgets('нет сети, кэш есть: лента и плашка с временем', (tester) async {
    await pumpApp(tester, client: _down(), prefs: {cacheKey: cacheValue});
    await tester.pump();

    expect(
      find.text('Нет интернета · показаны данные от 18.12 21:40'),
      findsOneWidget,
    );
    await tester.dragUntilVisible(
      find.text('Глубокая яма на проезжей части'),
      find.byType(CustomScrollView).first,
      const Offset(0, -150),
    );
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
    expect(find.byKey(const Key('retry_button')), findsNothing);
  });

  testWidgets('нет сети, кэша нет: состояние ошибки без плашки', (
    tester,
  ) async {
    await pumpApp(tester, client: _down());
    await tester.pump();

    expect(find.byKey(const Key('retry_button')), findsOneWidget);
    expect(find.byKey(const Key('offline_banner')), findsNothing);
  });

  testWidgets('«Повторить» на плашке загружает свежие данные', (tester) async {
    var fail = true;
    final client = MockClient(
      (_) async => fail
          ? throw http.ClientException('нет сети')
          : http.Response.bytes(utf8.encode(jsonEncode(serverData())), 200),
    );
    await pumpApp(tester, client: client, prefs: {cacheKey: cacheValue});
    await tester.pump();
    expect(find.byKey(const Key('offline_banner')), findsOneWidget);

    fail = false;
    await tester.tap(find.byKey(const Key('offline_retry')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('offline_banner')), findsNothing);
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
  });

  testWidgets('новости: нет сети, кэш есть — список и плашка', (tester) async {
    final rss = File('test/fixtures/news.rss').readAsStringSync();
    await pumpApp(
      tester,
      newsClient: _down(),
      prefs: {
        '${StorageService.cachePrefix}news_ru': jsonEncode({
          'at': cachedAt.toIso8601String(),
          'body': rss,
        }),
      },
    );
    await tester.tap(find.byKey(const Key('tab_news')));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('offline_banner')), findsOneWidget);
    expect(find.text('Первая тестовая новость & ещё кое-что'), findsOneWidget);
  });
}
