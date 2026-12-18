import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soobshi/services/api_service.dart';
import 'package:soobshi/services/news_service.dart';

String fixture() => File('test/fixtures/news.rss').readAsStringSync();

NewsService serviceWith(
  Future<http.Response> Function(http.Request) handler,
) => NewsService(client: MockClient(handler));

Future<ApiError> errorOf(Future<Object?> future) async {
  try {
    await future;
  } on ApiException catch (e) {
    return e.error;
  }
  fail('ожидали ApiException');
}

void main() {
  group('parse (фикстура)', () {
    final items = NewsService.parse(fixture());

    test('читает все новости', () {
      expect(items, hasLength(4));
      expect(items.first.title, 'Первая тестовая новость & ещё кое-что');
      expect(
        items.first.link,
        'https://tengrinews.kz/kazakhstan_news/pervaya-novost-1/',
      );
    });

    test('описание очищено от HTML и сущностей', () {
      expect(
        items[0].summary,
        'В Астане «открыли» новый мост. Движение запустят в декабре.',
      );
      expect(items[2].summary, 'Анонс с экранированным HTML и числом №5.');
      expect(items[3].summary, '');
    });

    test('дата с часовым поясом приведена к UTC', () {
      expect(items[0].publishedAt, DateTime.utc(2026, 12, 18, 16, 49, 25));
      expect(items[2].publishedAt, DateTime.utc(2026, 12, 18, 15, 30, 10));
    });

    test('картинка: media:content, enclosure или нет', () {
      expect(
        items[0].imageUrl,
        'https://tengrinews.kz/userdata/news/photo1.jpg',
      );
      expect(items[1].imageUrl, isNull);
      expect(
        items[2].imageUrl,
        'https://tengrinews.kz/userdata/news/photo3.jpg',
      );
    });
  });

  group('parse (особые случаи)', () {
    test('новость без заголовка или ссылки пропускается', () {
      const xml = '''<rss><channel>
        <item><title>Есть всё</title><link>https://a/1</link></item>
        <item><title></title><link>https://a/2</link></item>
        <item><title>Нет ссылки</title></item>
      </channel></rss>''';
      expect(NewsService.parse(xml).map((e) => e.title), ['Есть всё']);
    });

    test('не больше 6 новостей (maxItems)', () {
      final body = StringBuffer('<rss><channel>');
      for (var i = 0; i < 45; i++) {
        body.write('<item><title>N$i</title><link>https://a/$i</link></item>');
      }
      body.write('</channel></rss>');
      final items = NewsService.parse(body.toString());
      expect(items, hasLength(NewsService.maxItems));
      expect(items.last.title, 'N5');
    });

    test('пустая лента -> пустой список', () {
      expect(NewsService.parse('<rss><channel></channel></rss>'), isEmpty);
    });

    test('битый XML и чужой корень -> badFormat', () {
      for (final bad in ['<rss><channel><item>', 'просто текст', '<html/>']) {
        expect(
          () => NewsService.parse(bad),
          throwsA(
            isA<ApiException>().having((e) => e.error, 'error', ApiError.badFormat),
          ),
          reason: bad,
        );
      }
    });
  });

  group('fetch', () {
    test('адрес ленты зависит от языка', () async {
      final urls = <String>[];
      final service = serviceWith((req) async {
        urls.add(req.url.toString());
        return http.Response.bytes(utf8.encode(fixture()), 200);
      });
      await service.fetch('ru');
      await service.fetch('kk');
      await service.fetch('en');
      await service.fetch('xx'); // неизвестный язык -> русская лента
      expect(urls, [
        'https://tengrinews.kz/news.rss',
        'https://kaz.tengrinews.kz/news.rss',
        'https://en.tengrinews.kz/news.rss',
        'https://tengrinews.kz/news.rss',
      ]);
    });

    test('успех: русские буквы не портятся', () async {
      final service = serviceWith(
        (_) async => http.Response.bytes(utf8.encode(fixture()), 200),
      );
      final items = await service.fetch('ru');
      expect(items, hasLength(4));
      expect(items[1].title, 'Вторая тестовая новость без картинки');
    });

    test('код не 200 -> server', () async {
      final service = serviceWith((_) async => http.Response('', 503));
      try {
        await service.fetch('ru');
        fail('нет ошибки');
      } on ApiException catch (e) {
        expect(e.error, ApiError.server);
        expect(e.statusCode, 503);
      }
    });

    test('нет сети -> noInternet', () async {
      expect(
        await errorOf(
          serviceWith((_) async => throw const SocketException('x')).fetch('ru'),
        ),
        ApiError.noInternet,
      );
      expect(
        await errorOf(
          serviceWith((_) async => throw http.ClientException('x')).fetch('ru'),
        ),
        ApiError.noInternet,
      );
    });

    test('таймаут -> timeout', () async {
      expect(
        await errorOf(
          serviceWith((_) async => throw TimeoutException('x')).fetch('ru'),
        ),
        ApiError.timeout,
      );
    });

    test('битый XML -> badFormat', () async {
      expect(
        await errorOf(
          serviceWith((_) async => http.Response('<rss><item>', 200)).fetch('ru'),
        ),
        ApiError.badFormat,
      );
    });
  });
}
