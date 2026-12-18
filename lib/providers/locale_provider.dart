import 'package:flutter/material.dart';

import '../services/storage_service.dart';

// Язык интерфейса. Свой у каждого аккаунта (ключ «locale_<id>»), хранится на диске
// и читается до первого кадра, как тема. Аккаунт без сохранённого языка берёт язык
// экрана входа («locale_guest») и сохраняет его себе; русский — только если нет ни того, ни другого.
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
    : _locale = _initial(_storage, _userId);

  // Свой сохранённый язык важнее. Если его нет, аккаунт наследует язык, выбранный
  // на экране входа, и записывает его как свой.
  static Locale _initial(StorageService storage, String userId) {
    final own = storage.loadLocale(userId);
    if (own != null || userId == guestId) return _fromCode(own);
    final guest = storage.loadLocale(guestId);
    if (guest == null) return russian;
    final locale = _fromCode(guest);
    storage.saveLocale(userId, locale.languageCode);
    return locale;
  }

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
