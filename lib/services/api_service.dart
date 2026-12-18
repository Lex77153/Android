import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/report.dart';

// Своя ошибка с понятным сообщением, которое можно показать пользователю.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  // Адрес можно переопределить при запуске: --dart-define=API_URL=...
  static const String defaultUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://raw.githubusercontent.com/Lex77153/Android/main/api/reports.json',
  );

  final http.Client _client;
  final String url;

  // Клиент можно подменить в тестах (MockClient).
  ApiService({http.Client? client, this.url = defaultUrl})
    : _client = client ?? http.Client();

  Future<List<Report>> fetchReports({DateTime? now}) async {
    try {
      // Таймаут, чтобы приложение не ждало ответа бесконечно.
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw ApiException('Ошибка сервера: код ${response.statusCode}');
      }

      // utf8.decode нужен, чтобы русские буквы не превратились в "кракозябры".
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;
      final current = now ?? DateTime.now();
      return data
          .map(
            (item) =>
                Report.fromJson(item as Map<String, dynamic>, now: current),
          )
          .toList();
    } on ApiException {
      // Наша ошибка уже с готовым сообщением — пробрасываем как есть.
      rethrow;
    } on SocketException {
      // Нет сети или не удалось найти сервер.
      throw const ApiException('Нет подключения к интернету');
    } on http.ClientException {
      // Ошибка клиента http (например, обрыв соединения).
      throw const ApiException('Нет подключения к интернету');
    } on TimeoutException {
      // Сервер не ответил за 10 секунд.
      throw const ApiException('Сервер не отвечает, попробуйте позже');
    } on FormatException {
      // Тело ответа не является корректным JSON.
      throw const ApiException('Неверный формат данных');
    } on TypeError {
      // JSON корректный, но структура не та (например, нет нужного поля).
      throw const ApiException('Неверный формат данных');
    }
  }
}
