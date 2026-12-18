import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/l10n/app_localizations_ru.dart';
import 'package:soobshi/l10n/l10n.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/providers/my_reports_provider.dart';
import 'package:soobshi/providers/reports_provider.dart';
import 'package:soobshi/services/api_service.dart';
import 'package:soobshi/services/storage_service.dart';

import '../fakes.dart';

Map<String, dynamic> item(
  String id,
  String category,
  String status,
  String description,
  String address, {
  num? fixedAgo,
}) => {
  'id': id,
  'category': category,
  'description': description,
  'address': address,
  'lat': 43.25,
  'lng': 76.9,
  'created_hours_ago': 100,
  'status': status,
  'fixed_hours_ago': fixedAgo,
};

final _data = [
  item('1', 'road', 'accepted', 'Глубокая яма', 'проспект Абая'),
  item('2', 'hatch', 'inProgress', 'Открытый люк', 'улица Манаса'),
  item(
    '3',
    'lighting',
    'fixed',
    'Не горит фонарь',
    'улица Гоголя',
    fixedAgo: 50,
  ),
  item('4', 'road', 'fixed', 'Трещина', 'улица Абая', fixedAgo: 5),
];

ApiService okApi() => ApiService(
  client: MockClient(
    (_) async => http.Response.bytes(utf8.encode(jsonEncode(_data)), 200),
  ),
  url: 'https://x/r.json',
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('три состояния: загрузка -> список', () async {
    final p = ReportsProvider(okApi());
    expect(p.status, LoadStatus.loading);
    final future = p.load();
    expect(p.status, LoadStatus.loading);
    await future;
    expect(p.status, LoadStatus.success);
    expect(p.visible, hasLength(4));
    p.dispose();
  });

  test('ошибка сети -> error, «Повторить» загружает список', () async {
    var fail = true;
    final api = ApiService(
      client: MockClient((_) async {
        if (fail) throw const SocketException('no net');
        return http.Response.bytes(utf8.encode(jsonEncode(_data)), 200);
      }),
      url: 'https://x/r.json',
    );
    final p = ReportsProvider(api);
    await p.load();
    expect(p.status, LoadStatus.error);
    expect(p.error?.error, ApiError.noInternet);

    fail = false;
    await p.load();
    expect(p.status, LoadStatus.success);
    expect(p.error, isNull);
    p.dispose();
  });

  test('ошибка при обновлении не стирает уже загруженный список', () async {
    var fail = false;
    final api = ApiService(
      client: MockClient((_) async {
        if (fail) return http.Response('x', 500);
        return http.Response.bytes(utf8.encode(jsonEncode(_data)), 200);
      }),
      url: 'https://x/r.json',
    );
    final p = ReportsProvider(api);
    await p.load();
    fail = true;
    await p.load();
    expect(p.status, LoadStatus.success);
    expect(p.visible, hasLength(4));
    expect(p.error?.error, ApiError.server);
    expect(p.error?.statusCode, 500);
    p.dispose();
  });

  test('фильтр по категории: повторное нажатие снимает', () async {
    final p = ReportsProvider(okApi());
    await p.load();
    p.toggleCategory(ReportCategory.road);
    expect(p.visible.map((r) => r.id), ['1', '4']);
    p.toggleCategory(ReportCategory.road);
    expect(p.category, isNull);
    expect(p.visible, hasLength(4));
    p.dispose();
  });

  test('фильтр по статусу и «Все»', () async {
    final p = ReportsProvider(okApi());
    await p.load();
    p.setStatusFilter(ReportStatus.fixed);
    expect(p.visible.map((r) => r.id), ['3', '4']);
    p.setStatusFilter(null);
    expect(p.visible, hasLength(4));
    p.dispose();
  });

  test('«Недавно исправлено»: исправленные, свежие первыми', () async {
    final p = ReportsProvider(okApi());
    await p.load();
    expect(p.featured.map((r) => r.id), ['4', '3']);
    p.dispose();
  });

  test('поиск с debounce 400 мс (по описанию, адресу, категории)', () async {
    final p = ReportsProvider(okApi());
    // Экран ставит перевод подписи; здесь — русский.
    p.categoryLabel = (c) => c.label(AppLocalizationsRu());
    await p.load();
    fakeAsync((async) {
      p.onSearchChanged('люк');
      async.elapse(const Duration(milliseconds: 399));
      expect(p.visible, hasLength(4)); // ещё не искали
      async.elapse(const Duration(milliseconds: 1));
      expect(p.visible.map((r) => r.id), ['2']);

      // Быстрый ввод: срабатывает только последнее значение.
      p.onSearchChanged('г');
      async.elapse(const Duration(milliseconds: 300));
      p.onSearchChanged('гоголя');
      async.elapse(const Duration(milliseconds: 399));
      expect(p.visible.map((r) => r.id), ['2']);
      async.elapse(const Duration(milliseconds: 1));
      expect(p.visible.map((r) => r.id), ['3']); // по адресу

      p.onSearchChanged('ОСВЕЩЕНИЕ'); // по категории, без учёта регистра
      async.elapse(const Duration(milliseconds: 400));
      expect(p.visible.map((r) => r.id), ['3']);

      p.onSearchChanged('');
      async.elapse(const Duration(milliseconds: 400));
      expect(p.visible, hasLength(4));
    });
    p.dispose();
  });

  test('dispose отменяет таймер поиска', () {
    fakeAsync((async) {
      final p = ReportsProvider(okApi());
      p.onSearchChanged('яма');
      p.dispose();
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('свои обращения сверху и обновляются сразу', () async {
    final storage = await StorageService.create();
    final now = DateTime(2026, 6, 1, 12);
    final mine = MyReportsProvider(
      storage,
      'a',
      clock: () => now,
      day: const Duration(days: 1),
    );
    final p = ReportsProvider(okApi(), mine: mine);
    await p.load();

    var notified = 0;
    p.addListener(() => notified++);
    await mine.add(makeReport(id: 'm1', createdAt: now, isMine: true));

    expect(p.visible.first.id, 'm1');
    expect(p.visible, hasLength(5));
    expect(notified, greaterThan(0));
    p.dispose();
    mine.dispose();
  });
}
