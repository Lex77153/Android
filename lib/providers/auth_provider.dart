import 'package:flutter/foundation.dart';

import '../models/account.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import 'locale_provider.dart';

// Кто сейчас вошёл в приложение. null — никто, показываем экран входа.
class AuthProvider extends ChangeNotifier {
  final StorageService _storage;
  Account? _account;

  // Id последнего входа сохранён на диске: после перезапуска
  // приложения входить заново не нужно.
  AuthProvider(this._storage)
    : _account = AuthService.findById(_storage.loadCurrentUser());

  Account? get account => _account;

  // true — вход выполнен, false — неверный номер или пароль.
  bool login(String phone, String password) {
    final account = AuthService.signIn(phone, password);
    if (account == null) return false;
    _account = account;
    _storage.saveCurrentUser(account.id);
    notifyListeners();
    return true;
  }

  void logout() {
    // Экран входа открывается на языке только что вышедшего аккаунта.
    final current = _account;
    if (current != null) {
      final code = _storage.loadLocale(current.id) ?? 'ru';
      _storage.saveLocale(LocaleProvider.guestId, code);
    }
    _account = null;
    _storage.saveCurrentUser(null);
    notifyListeners();
  }
}
