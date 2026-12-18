import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/providers/theme_provider.dart';
import 'package:soobshi/services/storage_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('по умолчанию — тема аккаунта', () async {
    final s = await StorageService.create();
    expect(ThemeProvider(s, 'a').isDark, isFalse);
    expect(ThemeProvider(s, 'a', defaultDark: true).themeMode, ThemeMode.dark);
  });

  test('переключение сохраняется и переживает перезапуск', () async {
    final s = await StorageService.create();
    final t = ThemeProvider(s, 'a');
    var notified = 0;
    t.addListener(() => notified++);
    t.toggleTheme();
    expect(t.isDark, isTrue);
    expect(notified, 1);

    final again = ThemeProvider(await StorageService.create(), 'a');
    expect(again.isDark, isTrue);
  });

  test('выбор пользователя важнее темы по умолчанию', () async {
    final s = await StorageService.create();
    ThemeProvider(s, 'a', defaultDark: true).toggleTheme(); // -> светлая
    final again = ThemeProvider(s, 'a', defaultDark: true);
    expect(again.isDark, isFalse);
  });

  test('у аккаунтов раздельные темы', () async {
    final s = await StorageService.create();
    ThemeProvider(s, 'a').toggleTheme();
    expect(ThemeProvider(s, 'b').isDark, isFalse);
  });
}
