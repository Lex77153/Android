import 'package:flutter/material.dart';

import 'citizen_profile.dart';

// Демо-аккаунт для входа.
class Account {
  final String id; // внутренний ключ: по нему хранятся данные аккаунта
  final String login;
  final String password;
  final String name;
  final IconData icon;
  final Color color;
  final bool darkTheme; // тема по умолчанию
  final CitizenProfile profile; // профиль по умолчанию

  const Account({
    required this.id,
    required this.login,
    required this.password,
    required this.name,
    required this.icon,
    required this.color,
    required this.darkTheme,
    required this.profile,
  });
}
