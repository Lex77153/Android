import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soobshi/providers/news_provider.dart';
import 'package:soobshi/providers/reports_provider.dart';
import 'package:soobshi/services/api_service.dart';
import 'package:soobshi/services/news_service.dart';

String fixture() => File('test/fixtures/news.rss').readAsStringSync();

http.Response ok() => http.Response.bytes(utf8.encode(fixture()), 200);

void main() {
  test('успех: загрузка -> список', () async {
    final p = NewsProvider(NewsService(client: MockClient((_) async => ok())));
    expect(p.status, LoadStatus.loading);
    final states = <LoadStatus>[];
    p.addListener(() => states.add(p.status));
    await p.load('ru');
    expect(states.first, LoadStatus.loading);
    expect(p.status, LoadStatus.success);
    expect(p.items, hasLength(4));
    expect(p.language, 'ru');
  });

  test('ошибка: состояние error с кодом, затем «Повторить»', () async {
    var fail = true;
    final p = NewsProvider(
      NewsService(
        client: MockClient((_) async => fail ? http.Response('', 500) : ok()),
      ),
    );
    await p.load('ru');
    expect(p.status, LoadStatus.error);
    expect(p.error?.error, ApiError.server);

    fail = false;
    await p.reload();
    expect(p.status, LoadStatus.success);
    expect(p.error, isNull);
  });

  test('ошибка обновления не стирает уже загруженный список', () async {
    var fail = false;
    final p = NewsProvider(
      NewsService(
        client: MockClient((_) async => fail ? http.Response('', 500) : ok()),
      ),
    );
    await p.load('ru');
    fail = true;
    await p.reload();
    expect(p.status, LoadStatus.success);
    expect(p.items, hasLength(4));
    expect(p.error, isNotNull);
  });

  test('смена языка перезагружает ленту с нужного адреса', () async {
    final urls = <String>[];
    final p = NewsProvider(
      NewsService(
        client: MockClient((req) async {
          urls.add(req.url.host);
          return ok();
        }),
      ),
    );
    await p.load('ru');
    await p.load('kk');
    expect(urls, ['tengrinews.kz', 'kaz.tengrinews.kz']);
    expect(p.language, 'kk');
  });

  test('устаревший ответ при смене языка игнорируется', () async {
    final slow = Completer<http.Response>();
    var calls = 0;
    final p = NewsProvider(
      NewsService(
        client: MockClient((_) {
          calls++;
          return calls == 1 ? slow.future : Future.value(http.Response('<rss><channel></channel></rss>', 200));
        }),
      ),
    );
    final first = p.load('ru');
    await p.load('en'); // быстрый ответ: пустая лента
    expect(p.items, isEmpty);
    slow.complete(ok());
    await first;
    expect(p.language, 'en');
    expect(p.items, isEmpty, reason: 'русский ответ не должен затереть английский');
  });
}
