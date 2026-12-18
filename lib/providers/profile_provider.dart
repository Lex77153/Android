import 'package:flutter/foundation.dart';

import '../models/citizen_profile.dart';
import '../services/storage_service.dart';

// Профиль гражданина. Свой у каждого аккаунта, сохраняется на диск.
class ProfileProvider extends ChangeNotifier {
  final StorageService _storage;
  final String _userId;
  CitizenProfile _profile;

  // Профиль с диска; если его ещё не меняли — профиль аккаунта по умолчанию.
  ProfileProvider(
    this._storage,
    this._userId, {
    required CitizenProfile initial,
  }) : _profile = _storage.loadProfile(_userId) ?? initial;

  CitizenProfile get profile => _profile;

  // Можно ли отправлять обращения (имя заполнено).
  bool get canReport => _profile.canReport;

  void update(CitizenProfile profile) {
    _profile = profile;
    _storage.saveProfile(_userId, profile);
    notifyListeners();
  }
}
