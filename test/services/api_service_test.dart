import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/services/api_service.dart';

const _item = {
  'id': 'r1',
  'category': 'road',
  'description': 'Яма',
  'address': 'проспект Абая, 52',
  'lat': 43.24,
  'lng': 76.9,
  'created_hours_ago': 10,
  'status': 'accepted',
};

ApiService apiWith(http.Client client) =>
    ApiService(client: client, url: 'https://example.com/r.json');

Matcher apiError(Matcher m) =>
    throwsA(isA<ApiException>().having((e) => e.message, 'message', m));

void main() {
  test('успех: список обращений, русский текст не портится', () async {
    final client = MockClient(
      (_) async => http.Response.bytes(
        utf8.encode(jsonEncode([_item])),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    );
    final reports = await apiWith(client).fetchReports();
    expect(reports, hasLength(1));
    expect(reports.first.description, 'Яма');
    expect(reports.first.category, ReportCategory.road);
  });

  test('код 500 -> понятное сообщение с кодом', () {
    final client = MockClient((_) async => http.Response('oops', 500));
    expect(apiWith(client).fetchReports(), apiError(contains('500')));
  });

  test('SocketException -> нет интернета', () {
    final client = MockClient((_) async => throw const SocketException('x'));
    expect(
      apiWith(client).fetchReports(),
      apiError(equals('Нет подключения к интернету')),
    );
  });

  test('ClientException -> нет интернета', () {
    final client = MockClient((_) async => throw http.ClientException('x'));
    expect(
      apiWith(client).fetchReports(),
      apiError(equals('Нет подключения к интернету')),
    );
  });

  test('битый JSON -> неверный формат', () {
    final client = MockClient((_) async => http.Response('{bad json', 200));
    expect(
      apiWith(client).fetchReports(),
      apiError(equals('Неверный формат данных')),
    );
  });

  test('JSON не той структуры (TypeError) -> неверный формат', () {
    final client = MockClient((_) async => http.Response('{"a": 1}', 200));
    expect(
      apiWith(client).fetchReports(),
      apiError(equals('Неверный формат данных')),
    );
  });

  test('таймаут 10 секунд -> сервер не отвечает', () {
    fakeAsync((async) {
      final never = Completer<http.Response>();
      final client = MockClient((_) => never.future);
      Object? error;
      apiWith(client).fetchReports().catchError((Object e) {
        error = e;
        return <Report>[];
      });
      async.elapse(const Duration(seconds: 9));
      expect(error, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(error, isA<ApiException>());
      expect((error as ApiException).message, contains('не отвечает'));
    });
  });
}
