import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../models/news_item.dart';
import 'api_service.dart';

// Новости Казахстана из открытых RSS-лент Tengrinews.kz на языке интерфейса.
// Ошибки — те же коды ApiError, что у ленты обращений.
class NewsService {
  static const int maxItems = 6;

  static const Map<String, String> feeds = {
    'ru': 'https://tengrinews.kz/news.rss',
    'kk': 'https://kaz.tengrinews.kz/news.rss',
    'en': 'https://en.tengrinews.kz/news.rss',
  };

  // Адрес ленты по коду языка; неизвестный язык -> русская лента.
  static String feedUrl(String languageCode) => feeds[languageCode] ?? feeds['ru']!;

  final http.Client _client;

  // Клиент можно подменить в тестах (MockClient).
  NewsService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<NewsItem>> fetch(String languageCode) async =>
      parse(await fetchRaw(languageCode));

  // Сырой текст RSS (его же сохраняем в кэш).
  Future<String> fetchRaw(String languageCode) async {
    try {
      final response = await _client
          .get(Uri.parse(feedUrl(languageCode)))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw ApiException(ApiError.server, response.statusCode);
      }
      return utf8.decode(response.bodyBytes);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(ApiError.noInternet);
    } on http.ClientException {
      throw const ApiException(ApiError.noInternet);
    } on TimeoutException {
      throw const ApiException(ApiError.timeout);
    } on FormatException {
      throw const ApiException(ApiError.badFormat);
    }
  }

  // Разбор RSS: <rss><channel><item>…. Битый XML или чужой корень -> badFormat.
  static List<NewsItem> parse(String body, {int max = maxItems}) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(body);
    } on XmlException {
      throw const ApiException(ApiError.badFormat);
    }
    final root = doc.rootElement;
    if (root.name.local != 'rss') {
      throw const ApiException(ApiError.badFormat);
    }

    final items = <NewsItem>[];
    for (final node in root.findAllElements('item')) {
      final title = _text(node, 'title');
      final link = _text(node, 'link');
      // Без заголовка или ссылки новость бесполезна.
      if (title.isEmpty || link.isEmpty) continue;
      items.add(
        NewsItem(
          title: NewsItem.cleanSummary(title),
          link: link,
          summary: NewsItem.cleanSummary(_text(node, 'description')),
          publishedAt: NewsItem.parseRfc822(_text(node, 'pubDate')),
          imageUrl: _image(node),
        ),
      );
      if (items.length >= max) break;
    }
    return items;
  }

  static String _text(XmlElement item, String name) {
    for (final e in item.childElements) {
      if (e.name.local == name) return e.innerText.trim();
    }
    return '';
  }

  // media:content@url, media:thumbnail@url или enclosure@url.
  static String? _image(XmlElement item) {
    for (final name in const ['content', 'thumbnail', 'enclosure']) {
      for (final e in item.childElements) {
        if (e.name.local != name) continue;
        final url = e.getAttribute('url')?.trim();
        if (url != null && url.isNotEmpty) return url;
      }
    }
    return null;
  }
}
