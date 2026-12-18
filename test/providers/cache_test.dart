import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eskert/providers/news_provider.dart';
import 'package:eskert/providers/reports_provider.dart';
import 'package:eskert/services/api_service.dart';
import 'package:eskert/services/news_service.dart';
import 'package:eskert/services/storage_service.dart';

const _json =
    '[{"id":"r1","category":"road","description":"Яма","address":"Абая, 1",'
    '"lat":43.2,"lng":76.9,"created_hours_ago":5,"status":"accepted",'
    '"supporters":2}]';

http.Client _ok() =>
    MockClient((_) async => http.Response.bytes(utf8.encode(_json), 200));

http.Client _down() =>
    MockClient((_) async => throw const SocketException('нет сети'));

ApiService _api(http.Client c) =>
    ApiService(client: c, url: 'https://x/r.json');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('кэш ленты обращений', () {
    test('ошибка сети без кэша: состояние ошибки', () async {
      final storage = await StorageService.create();
      final p = ReportsProvider(_api(_down()), cache: storage);
      await p.load();
      expect(p.status, LoadStatus.error);
      expect(p.error?.error, ApiError.noInternet);
      expect(p.offlineSince, isNull);
    });

    test('ошибка сети с кэшем: список из кэша и время данных', () async {
      final storage = await StorageService.create();
      final first = ReportsProvider(_api(_ok()), cache: storage);
      await first.load();
      expect(first.status, LoadStatus.success);
      expect(first.offlineSince, isNull);
      final saved = storage.loadCache(ReportsProvider.cacheName)!.savedAt;

      // «Перезапуск»: новый провайдер, сети нет, но кэш на диске.
      final second = ReportsProvider(_api(_down()), cache: storage);
      await second.load();
      expect(second.status, LoadStatus.success);
      expect(second.all.single.id, 'r1');
      expect(second.offlineSince, saved);
    });

    test('кэш переживает пересоздание хранилища', () async {
      var storage = await StorageService.create();
      await ReportsProvider(_api(_ok()), cache: storage).load();

      // Заново читаем SharedPreferences, как после запуска приложения.
      storage = await StorageService.create();
      final p = ReportsProvider(_api(_down()), cache: storage);
      await p.load();
      expect(p.all, hasLength(1));
      expect(p.offlineSince, isNotNull);
    });

    test('успешное обновление снимает плашку', () async {
      final storage = await StorageService.create();
      await ReportsProvider(_api(_ok()), cache: storage).load();
      var fail = true;
      final p = ReportsProvider(
        _api(
          MockClient(
            (_) async => fail
                ? throw const SocketException('x')
                : http.Response.bytes(utf8.encode(_json), 200),
          ),
        ),
        cache: storage,
      );
      await p.load();
      expect(p.offlineSince, isNotNull);
      fail = false;
      await p.load();
      expect(p.offlineSince, isNull);
    });

    test(
      'ошибка обновления поверх загруженного списка: данные остаются',
      () async {
        var fail = false;
        final storage = await StorageService.create();
        final p = ReportsProvider(
          _api(
            MockClient(
              (_) async => fail
                  ? throw const SocketException('x')
                  : http.Response.bytes(utf8.encode(_json), 200),
            ),
          ),
          cache: storage,
        );
        await p.load();
        fail = true;
        await p.load();
        expect(p.status, LoadStatus.success);
        expect(p.all, hasLength(1));
        expect(p.offlineSince, isNotNull);
      },
    );

    test('повреждённый кэш равен отсутствию кэша', () async {
      SharedPreferences.setMockInitialValues({
        '${StorageService.cachePrefix}${ReportsProvider.cacheName}': 'не json',
      });
      final storage = await StorageService.create();
      final p = ReportsProvider(_api(_down()), cache: storage);
      await p.load();
      expect(p.status, LoadStatus.error);
    });
  });

  group('кэш новостей', () {
    String rss() => File('test/fixtures/news.rss').readAsStringSync();

    test('без кэша: ошибка; с кэшем: список и время', () async {
      final storage = await StorageService.create();
      final down = NewsService(client: _down());

      final empty = NewsProvider(down, cache: storage);
      await empty.load('ru');
      expect(empty.status, LoadStatus.error);
      expect(empty.offlineSince, isNull);

      final ok = NewsProvider(
        NewsService(
          client: MockClient(
            (_) async => http.Response.bytes(utf8.encode(rss()), 200),
          ),
        ),
        cache: storage,
      );
      await ok.load('ru');
      expect(ok.items, isNotEmpty);

      final restarted = NewsProvider(down, cache: storage);
      await restarted.load('ru');
      expect(restarted.status, LoadStatus.success);
      expect(restarted.items, hasLength(ok.items.length));
      expect(restarted.offlineSince, isNotNull);

      // Кэш по языкам раздельный: для казахского его нет.
      final kk = NewsProvider(down, cache: storage);
      await kk.load('kk');
      expect(kk.status, LoadStatus.error);
    });
  });
}
