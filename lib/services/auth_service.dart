import 'package:flutter/material.dart';

import '../models/account.dart';
import '../models/citizen_profile.dart';
import '../theme/app_theme.dart';

// Проверка логина и пароля.
// Демо-версия: аккаунты записаны прямо в коде. В настоящем приложении
// логин и пароль проверял бы сервер, а пароль не хранился бы в открытом виде.
class AuthService {
  static const List<Account> accounts = [
    Account(
      id: 'daniel',
      login: 'don4ik@mail.kz',
      password: '123',
      name: 'Даниэл Мейрам',
      icon: Icons.rocket_launch,
      color: AppColors.primary,
      darkTheme: false,
      profile: CitizenProfile(
        name: 'Даниэл Мейрам',
        city: 'Алматы',
        email: 'don4ik@mail.kz',
      ),
    ),
    Account(
      id: 'almazbek',
      login: 'almassbb@mail.kz',
      password: '456',
      name: 'Балтабай Алмазбек',
      icon: Icons.palette,
      color: AppColors.gold,
      darkTheme: true,
      profile: CitizenProfile(
        name: 'Балтабай Алмазбек',
        city: 'Алматы',
        email: 'almassbb@mail.kz',
      ),
    ),
  ];

  // Возвращает аккаунт, если логин и пароль верны, иначе null.
  // Логин не зависит от регистра и пробелов по краям.
  static Account? signIn(String login, String password) {
    final email = login.trim().toLowerCase();
    for (final account in accounts) {
      if (account.login == email && account.password == password) {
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
