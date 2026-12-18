import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

// Какие обращения поддержал гражданин. Свои у каждого аккаунта, на диске.
class SupportsProvider extends ChangeNotifier {
  final StorageService _storage;
  final String _userId;
  final Set<String> _ids;

  SupportsProvider(this._storage, this._userId)
    : _ids = _storage.loadSupported(_userId);

  int get count => _ids.length;

  bool isSupported(String reportId) => _ids.contains(reportId);

  // Нажали «Поддержать» — добавили, нажали ещё раз — убрали.
  void toggle(String reportId) {
    if (!_ids.remove(reportId)) _ids.add(reportId);
    _storage.saveSupported(_userId, _ids);
    notifyListeners();
  }
}
