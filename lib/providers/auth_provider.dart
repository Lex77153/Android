import 'package:flutter/foundation.dart';

import '../models/account.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

// Кто сейчас вошёл в приложение. null — никто, показываем экран входа.
class AuthProvider extends ChangeNotifier {
  final StorageService _storage;
  Account? _account;

  // Id последнего входа сохранён на диске: после перезапуска
  // приложения входить заново не нужно.
  AuthProvider(this._storage)
    : _account = AuthService.findById(_storage.loadCurrentUser());

  Account? get account => _account;

  // true — вход выполнен, false — неверный логин или пароль.
  bool login(String login, String password) {
    final account = AuthService.signIn(login, password);
    if (account == null) return false;
    _account = account;
    _storage.saveCurrentUser(account.id);
    notifyListeners();
    return true;
  }

  void logout() {
    _account = null;
    _storage.saveCurrentUser(null);
    notifyListeners();
  }
}
