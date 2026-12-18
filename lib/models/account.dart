import 'citizen_profile.dart';

// Демо-аккаунт для входа.
class Account {
  final String id; // внутренний ключ: по нему хранятся данные аккаунта
  final String phone; // нормализованный номер входа: 77077777777
  final String password;
  final String name; // отображаемое имя (ФИО)
  final String firstName; // имя для приветствия
  final bool darkTheme; // тема по умолчанию
  final CitizenProfile profile; // профиль по умолчанию

  const Account({
    required this.id,
    required this.phone,
    required this.password,
    required this.name,
    required this.firstName,
    required this.darkTheme,
    required this.profile,
  });
}
