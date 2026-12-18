import '../models/account.dart';
import '../models/citizen_profile.dart';
import 'phone_utils.dart';

// Проверка номера телефона и пароля.
// Демо-версия: аккаунты записаны прямо в коде. В настоящем приложении
// номер и пароль проверял бы сервер (с кодом из SMS), а пароль не хранился бы
// в открытом виде. Имена и город — данные, они не переводятся.
class AuthService {
  static const List<Account> accounts = [
    Account(
      id: 'daniel',
      phone: '77077777777', // +7 (707) 777-77-77
      password: '123',
      name: 'Мейрам Даниял',
      firstName: 'Даниял',
      darkTheme: false,
      profile: CitizenProfile(
        name: 'Мейрам Даниял',
        firstName: 'Даниял',
        phone: '+77077777777',
        city: 'Алматы',
      ),
    ),
    Account(
      id: 'almazbek',
      phone: '77012345678', // +7 (701) 234-56-78
      password: '456',
      name: 'Алмасбек Балтабай',
      firstName: 'Алмасбек',
      darkTheme: true,
      profile: CitizenProfile(
        name: 'Алмасбек Балтабай',
        firstName: 'Алмасбек',
        phone: '+77012345678',
        city: 'Алматы',
      ),
    ),
  ];

  // Возвращает аккаунт, если номер и пароль верны, иначе null.
  // Номер можно вводить как +77077777777, 87077777777 или 7077777777:
  // перед сравнением он приводится к виду 77077777777.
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
