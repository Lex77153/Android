import 'package:flutter/material.dart';

import '../services/storage_service.dart';

// Язык интерфейса. Свой у каждого аккаунта (ключ «locale_<id>»), хранится на диске
// и читается до первого кадра, как тема. По умолчанию — русский.
class LocaleProvider extends ChangeNotifier {
  // Для экрана входа, когда никто не вошёл: общий ключ «locale_guest».
  static const String guestId = 'guest';

  static const Locale kazakh = Locale('kk');
  static const Locale russian = Locale('ru');
  static const Locale english = Locale('en');
  static const List<Locale> supported = [kazakh, russian, english];

  // Название языка всегда на самом языке: его узнают, даже если интерфейс
  // открыт на чужом.
  static String nativeName(Locale locale) => switch (locale.languageCode) {
    'kk' => 'Қазақша',
    'en' => 'English',
    _ => 'Русский',
  };

  final StorageService _storage;
  final String _userId;
  Locale _locale;

  LocaleProvider(this._storage, this._userId)
    : _locale = _fromCode(_storage.loadLocale(_userId));

  // Неизвестный или повреждённый код -> русский.
  static Locale _fromCode(String? code) => supported.firstWhere(
    (l) => l.languageCode == code,
    orElse: () => russian,
  );

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    if (locale.languageCode == _locale.languageCode) return;
    _locale = _fromCode(locale.languageCode);
    _storage.saveLocale(_userId, _locale.languageCode);
    notifyListeners();
  }
}
