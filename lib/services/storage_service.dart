import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/citizen_profile.dart';
import '../models/report.dart';

// Обёртка над SharedPreferences: тема, язык, свои обращения, поддержанные и профиль.
// У каждого аккаунта свои ключи: "my_reports_daniel", "my_reports_almazbek",
// поэтому данные разных аккаунтов не смешиваются.
class StorageService {
  static const String currentUserKey = 'current_user';
  static const String darkModeKey = 'dark_mode';
  static const String myReportsKey = 'my_reports';
  static const String supportedKey = 'supported';
  static const String profileKey = 'profile';
  static const String localeKey = 'locale';
  // Общий для всех аккаунтов: версия, для которой уже показали «Что нового».
  static const String lastSeenVersionKey = 'last_seen_version';
  // Начало ключей кэша ответов сервера.
  static const String cachePrefix = 'cache_';

  final SharedPreferences _prefs;

  StorageService._(this._prefs);

  // getInstance асинхронный, поэтому создаём сервис через статический метод.
  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  // Ключ конкретного аккаунта: _key("supported", "daniel") -> "supported_daniel".
  String _key(String name, String userId) => '${name}_$userId';

  // Id аккаунта, который сейчас вошёл (null — никто не вошёл).
  String? loadCurrentUser() => _prefs.getString(currentUserKey);

  Future<void> saveCurrentUser(String? userId) async {
    if (userId == null) {
      await _prefs.remove(currentUserKey);
    } else {
      await _prefs.setString(currentUserKey, userId);
    }
  }

  // null — тему ещё не меняли, тогда берётся тема аккаунта по умолчанию.
  bool? loadDarkMode(String userId) {
    try {
      return _prefs.getBool(_key(darkModeKey, userId));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDarkMode(String userId, bool value) async {
    await _prefs.setBool(_key(darkModeKey, userId), value);
  }

  List<Report> loadMyReports(String userId) {
    try {
      final text = _prefs.getString(_key(myReportsKey, userId));
      if (text == null) return [];
      final data = jsonDecode(text) as List;
      return data
          .map((item) => Report.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Если данные повреждены, лучше показать пустой список, чем упасть.
      return [];
    }
  }

  Future<void> saveMyReports(String userId, List<Report> items) async {
    final text = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_key(myReportsKey, userId), text);
  }

  // Id обращений, которые аккаунт поддержал.
  Set<String> loadSupported(String userId) {
    try {
      final text = _prefs.getString(_key(supportedKey, userId));
      if (text == null) return {};
      return (jsonDecode(text) as List).map((e) => e as String).toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> saveSupported(String userId, Set<String> ids) async {
    await _prefs.setString(
      _key(supportedKey, userId),
      jsonEncode(ids.toList()),
    );
  }

  // Язык интерфейса: код языка («ru», «kk», «en») или null, если не выбирали.
  // Для экрана входа (никто не вошёл) userId = 'guest', ключ «locale_guest».
  String? loadLocale(String userId) {
    try {
      return _prefs.getString(_key(localeKey, userId));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLocale(String userId, String languageCode) async {
    await _prefs.setString(_key(localeKey, userId), languageCode);
  }

  // null — профиль ещё не сохраняли, тогда берётся профиль аккаунта по умолчанию.
  CitizenProfile? loadProfile(String userId) {
    try {
      final text = _prefs.getString(_key(profileKey, userId));
      if (text == null) return null;
      return CitizenProfile.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      // Повреждённый профиль не должен ронять приложение.
      return null;
    }
  }

  Future<void> saveProfile(String userId, CitizenProfile profile) async {
    await _prefs.setString(
      _key(profileKey, userId),
      jsonEncode(profile.toJson()),
    );
  }

  // null — приложение запущено впервые (после установки).
  String? loadLastSeenVersion() {
    try {
      return _prefs.getString(lastSeenVersionKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastSeenVersion(String version) async {
    await _prefs.setString(lastSeenVersionKey, version);
  }

  // Кэш ответов сервера (лента, новости): сырой текст и время сохранения.
  // Данные общие для всех аккаунтов, поэтому ключ без id пользователя.
  CachedData? loadCache(String name) {
    try {
      final text = _prefs.getString('$cachePrefix$name');
      if (text == null) return null;
      final map = jsonDecode(text) as Map<String, dynamic>;
      return CachedData(
        body: map['body'] as String,
        savedAt: DateTime.parse(map['at'] as String),
      );
    } catch (_) {
      // Повреждённый кэш равносилен его отсутствию.
      return null;
    }
  }

  Future<void> saveCache(String name, String body, DateTime savedAt) async {
    await _prefs.setString(
      '$cachePrefix$name',
      jsonEncode({'at': savedAt.toIso8601String(), 'body': body}),
    );
  }
}

// Сохранённый ответ сервера и момент, когда он был получен.
class CachedData {
  final String body;
  final DateTime savedAt;

  const CachedData({required this.body, required this.savedAt});
}
