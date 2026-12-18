import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/report.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'my_reports_provider.dart';

// Три состояния экрана ленты: загрузка -> список -> ошибка.
enum LoadStatus { loading, success, error }

// Лента обращений города: сервер + свои обращения сверху.
class ReportsProvider extends ChangeNotifier {
  final ApiService _api;
  final MyReportsProvider? _mine;
  // Кэш последнего удачного ответа (null — без кэша, как в тестах).
  final StorageService? _cache;

  static const String cacheName = 'reports';

  LoadStatus _status = LoadStatus.loading;
  ApiException? _error;
  List<Report> _server = [];
  // Показаны сохранённые данные, потому что загрузить свежие не удалось.
  bool _offline = false;
  DateTime? _dataTime;

  String _query = '';
  ReportCategory? _category;
  ReportStatus? _statusFilter;
  Timer? _debounce;

  // Как называется категория на текущем языке: нужно для поиска по подписи.
  // Экран ленты ставит сюда перевод; без него ищем по имени категории.
  String Function(ReportCategory) categoryLabel = _categoryName;

  static String _categoryName(ReportCategory c) => c.name;

  ReportsProvider(this._api, {this._mine, this._cache}) {
    // Новое своё обращение или смена его статуса сразу видны в ленте.
    _mine?.addListener(notifyListeners);
  }

  LoadStatus get status => _status;
  // Ошибка последней загрузки (код, не текст: текст подбирает экран).
  ApiException? get error => _error;
  // Время данных, если сейчас показан кэш (нет интернета); иначе null.
  DateTime? get offlineSince => _offline ? _dataTime : null;
  String get query => _query;
  ReportCategory? get category => _category;
  ReportStatus? get statusFilter => _statusFilter;

  // Загрузка с сервера. Если список уже есть, при ошибке он остаётся
  // на экране (pull-to-refresh не должен стирать ленту). Если списка нет,
  // но есть кэш прошлой удачной загрузки — показываем его с плашкой
  // «нет интернета»; ошибка — только когда нет и кэша.
  Future<void> load() async {
    if (_server.isEmpty) {
      _status = LoadStatus.loading;
      notifyListeners();
    }
    try {
      final body = await _api.fetchRaw();
      final now = DateTime.now();
      _server = ApiService.parse(body, now: now);
      _status = LoadStatus.success;
      _error = null;
      _offline = false;
      _dataTime = now;
      await _cache?.saveCache(cacheName, body, now);
    } on ApiException catch (e) {
      _error = e;
      if (_server.isEmpty) {
        _restoreFromCache();
      } else {
        _offline = true;
      }
    }
    notifyListeners();
  }

  void _restoreFromCache() {
    final cached = _cache?.loadCache(cacheName);
    if (cached != null) {
      try {
        _server = ApiService.parse(cached.body, now: cached.savedAt);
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

  // Все обращения: свои сверху, потом городские.
  List<Report> get all => [...?_mine?.reports, ..._server];

  // Список с учётом поиска и фильтров.
  List<Report> get visible {
    return all.where((r) {
      if (_category != null && r.category != _category) return false;
      if (_statusFilter != null && r.status != _statusFilter) return false;
      if (_query.isEmpty) return true;
      return r.description.toLowerCase().contains(_query) ||
          r.address.toLowerCase().contains(_query) ||
          categoryLabel(r.category).toLowerCase().contains(_query);
    }).toList();
  }

  // «Недавно исправлено»: исправленные, самые свежие первыми.
  List<Report> get featured {
    final fixed = all.where((r) => !r.isActive && r.fixedAt != null).toList()
      ..sort((a, b) => b.fixedAt!.compareTo(a.fixedAt!));
    return fixed.take(5).toList();
  }

  // Поиск с задержкой 400 мс: ищем, когда пользователь перестал печатать.
  void onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _query = text.trim().toLowerCase();
      notifyListeners();
    });
  }

  // Повторное нажатие на ту же категорию снимает фильтр.
  void toggleCategory(ReportCategory category) {
    _category = _category == category ? null : category;
    notifyListeners();
  }

  // null — «Все».
  void setStatusFilter(ReportStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _mine?.removeListener(notifyListeners);
    super.dispose();
  }
}
