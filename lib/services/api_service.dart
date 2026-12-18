import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/report.dart';

// Что пошло не так при загрузке. Текст ошибки подбирает интерфейс (l10n),
// сервис язык не знает.
enum ApiError { server, noInternet, timeout, badFormat }

// Своя ошибка с кодом: по нему экран показывает сообщение на нужном языке.
class ApiException implements Exception {
  final ApiError error;
  final int? statusCode; // код ответа для ApiError.server

  const ApiException(this.error, [this.statusCode]);

  @override
  String toString() =>
      statusCode == null ? error.name : '${error.name} $statusCode';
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

  Future<List<Report>> fetchReports({DateTime? now}) async =>
      parse(await fetchRaw(), now: now);

  // Сырой ответ сервера (его же сохраняем в кэш).
  Future<String> fetchRaw() async {
    try {
      // Таймаут, чтобы приложение не ждало ответа бесконечно.
      final response = await _client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw ApiException(ApiError.server, response.statusCode);
      }

      // utf8.decode нужен, чтобы русские буквы не превратились в "кракозябры".
      return utf8.decode(response.bodyBytes);
    } on ApiException {
      // Наша ошибка уже с кодом — пробрасываем как есть.
      rethrow;
    } on SocketException {
      // Нет сети или не удалось найти сервер.
      throw const ApiException(ApiError.noInternet);
    } on http.ClientException {
      // Ошибка клиента http (например, обрыв соединения).
      throw const ApiException(ApiError.noInternet);
    } on TimeoutException {
      // Сервер не ответил за 10 секунд.
      throw const ApiException(ApiError.timeout);
    } on FormatException {
      // Тело ответа не декодируется как UTF-8.
      throw const ApiException(ApiError.badFormat);
    }
  }

  // Разбор JSON ленты. now — «текущий» момент для created_hours_ago
  // (для кэша — время его сохранения).
  static List<Report> parse(String body, {DateTime? now}) {
    try {
      final data = jsonDecode(body) as List;
      final current = now ?? DateTime.now();
      return data
          .map(
            (item) =>
                Report.fromJson(item as Map<String, dynamic>, now: current),
          )
          .toList();
    } on FormatException {
      // Тело ответа не является корректным JSON.
      throw const ApiException(ApiError.badFormat);
    } on TypeError {
      // JSON корректный, но структура не та (например, нет нужного поля).
      throw const ApiException(ApiError.badFormat);
    }
  }
}
