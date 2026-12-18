import '../models/account.dart';
import '../models/citizen_profile.dart';
import 'phone_utils.dart';

// Проверка номера телефона и пароля.
// Демо-версия: аккаунты записаны прямо в коде. В настоящем приложении
// номер и пароль проверял бы сервер (с кодом из SMS), а пароль не хранился бы
// в открытом виде.
class AuthService {
  static const List<Account> accounts = [
    Account(
      id: 'daniel',
      phone: '77011234567', // +7 (701) 123-45-67
      password: '123',
      name: 'Даниэл Мейрам',
      darkTheme: false,
      profile: CitizenProfile(
        name: 'Даниэл Мейрам',
        phone: '+77011234567',
        city: 'Алматы',
      ),
    ),
    Account(
      id: 'almazbek',
      phone: '77027654321', // +7 (702) 765-43-21
      password: '456',
      name: 'Балтабай Алмазбек',
      darkTheme: true,
      profile: CitizenProfile(
        name: 'Балтабай Алмазбек',
        phone: '+77027654321',
        city: 'Алматы',
      ),
    ),
  ];

  // Возвращает аккаунт, если номер и пароль верны, иначе null.
  // Номер можно вводить как +77011234567, 87011234567 или 7011234567:
  // перед сравнением он приводится к виду 77011234567.
  static Account? signIn(String phone, String password) {
    final normalized = normalizePhone(phone);
    if (normalized == null) return null;
    for (final account in accounts) {
      if (account.phone == normalized && account.password == password) {
        return account;
      }
    }
    return null;
  }

  // Аккаунт по внутреннему ключу: нужен, чтобы восстановить вход после перезапуска.
  static Account? findById(String? id) {
    for (final account in accounts) {
      if (account.id == id) return account;
    }
    return null;
  }
}
