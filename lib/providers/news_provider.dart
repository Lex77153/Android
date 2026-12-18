import 'package:flutter/foundation.dart';

import '../models/news_item.dart';
import '../services/api_service.dart';
import '../services/news_service.dart';
import 'reports_provider.dart' show LoadStatus;

// Лента новостей: загрузка -> список -> ошибка. Язык ленты = язык интерфейса.
class NewsProvider extends ChangeNotifier {
  final NewsService _service;

  LoadStatus _status = LoadStatus.loading;
  ApiException? _error;
  List<NewsItem> _items = [];
  String? _language;

  NewsProvider(this._service);

  LoadStatus get status => _status;
  ApiException? get error => _error;
  List<NewsItem> get items => _items;
  // Язык, на котором загружена (или грузится) лента.
  String? get language => _language;

  // Загрузка ленты на языке [language]. Другой язык — список сбрасывается
  // и грузится заново; тот же язык (pull-to-refresh) — старый список остаётся
  // на экране, если обновление не удалось.
  Future<void> load(String language) async {
    final changed = _language != language;
    _language = language;
    if (changed || _items.isEmpty) {
      if (changed) _items = [];
      _status = LoadStatus.loading;
      notifyListeners();
    }
    try {
      final result = await _service.fetch(language);
      if (_language != language) return; // язык успели сменить: ответ устарел
      _items = result;
      _status = LoadStatus.success;
      _error = null;
    } on ApiException catch (e) {
      if (_language != language) return;
      _error = e;
      if (_items.isEmpty) _status = LoadStatus.error;
    }
    notifyListeners();
  }

  // Повтор или pull-to-refresh на текущем языке.
  Future<void> reload() => load(_language ?? 'ru');
}
