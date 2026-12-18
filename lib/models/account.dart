import 'citizen_profile.dart';

// Демо-аккаунт для входа.
class Account {
  final String id; // внутренний ключ: по нему хранятся данные аккаунта
  final String phone; // нормализованный номер входа: 77011234567
  final String password;
  final String name;
  final bool darkTheme; // тема по умолчанию
  final CitizenProfile profile; // профиль по умолчанию

  const Account({
    required this.id,
    required this.phone,
    required this.password,
    required this.name,
    required this.darkTheme,
    required this.profile,
  });
}
