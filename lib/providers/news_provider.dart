import 'package:flutter/foundation.dart';

import '../models/news_item.dart';
import '../services/api_service.dart';
import '../services/news_service.dart';
import '../services/storage_service.dart';
import 'reports_provider.dart' show LoadStatus;

// Лента новостей: загрузка -> список -> ошибка. Язык ленты = язык интерфейса.
class NewsProvider extends ChangeNotifier {
  final NewsService _service;
  // Кэш RSS по языкам (null — без кэша, как в тестах).
  final StorageService? _cache;

  LoadStatus _status = LoadStatus.loading;
  ApiException? _error;
  List<NewsItem> _items = [];
  String? _language;
  // Показаны сохранённые данные, потому что загрузить свежие не удалось.
  bool _offline = false;
  DateTime? _dataTime;

  NewsProvider(this._service, {this._cache});

  static String cacheName(String language) => 'news_$language';

  LoadStatus get status => _status;
  ApiException? get error => _error;
  List<NewsItem> get items => _items;
  // Язык, на котором загружена (или грузится) лента.
  String? get language => _language;
  // Время данных, если сейчас показан кэш (нет интернета); иначе null.
  DateTime? get offlineSince => _offline ? _dataTime : null;

  // Загрузка ленты на языке [language]. Другой язык — список сбрасывается
  // и грузится заново; тот же язык (pull-to-refresh) — старый список остаётся
  // на экране, если обновление не удалось. Нет списка, но есть кэш — показываем
  // кэш; ошибка — только когда нет и кэша.
  Future<void> load(String language) async {
    final changed = _language != language;
    _language = language;
    if (changed || _items.isEmpty) {
      if (changed) {
        _items = [];
        _offline = false;
      }
      _status = LoadStatus.loading;
      notifyListeners();
    }
    try {
      final body = await _service.fetchRaw(language);
      final result = NewsService.parse(body);
      if (_language != language) return; // язык успели сменить: ответ устарел
      final now = DateTime.now();
      _items = result;
      _status = LoadStatus.success;
      _error = null;
      _offline = false;
      _dataTime = now;
      await _cache?.saveCache(cacheName(language), body, now);
    } on ApiException catch (e) {
      if (_language != language) return;
      _error = e;
      if (_items.isEmpty) {
        _restoreFromCache(language);
      } else {
        _offline = true;
      }
    }
    notifyListeners();
  }

  void _restoreFromCache(String language) {
    final cached = _cache?.loadCache(cacheName(language));
    if (cached != null) {
      try {
        _items = NewsService.parse(cached.body);
        _status = LoadStatus.success;
        _offline = true;
        _dataTime = cached.savedAt;
        return;
      } on ApiException {
        // Битый кэш — как будто его нет.
      }
    }
    _status = LoadStatus.error;
  }

  // Повтор или pull-to-refresh на текущем языке.
  Future<void> reload() => load(_language ?? 'ru');
}
