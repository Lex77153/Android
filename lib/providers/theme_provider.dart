import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  final StorageService _storage;
  final String _userId; // id аккаунта: у каждого своя тема
  bool _isDark;

  // Тема с диска; если её ещё не меняли — тема аккаунта по умолчанию.
  ThemeProvider(this._storage, this._userId, {bool defaultDark = false})
    : _isDark = _storage.loadDarkMode(_userId) ?? defaultDark;

  bool get isDark => _isDark;

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _isDark = !_isDark;
    _storage.saveDarkMode(_userId, _isDark);
    notifyListeners();
  }
}
