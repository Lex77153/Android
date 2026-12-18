import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eskert/screens/main_screen.dart';
import 'package:eskert/services/storage_service.dart';

import 'test_app.dart';

Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('tab_profile')));
  await tester.pump();
}

Future<void> _pickLanguage(WidgetTester tester, String code) async {
  await scrollToProfileItem(tester, find.byKey(const Key('language_tile')));
  await tester.tap(find.byKey(const Key('language_tile')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('language_$code')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('в профиле язык переключается ru -> kk -> en без перезапуска', (
    tester,
  ) async {
    final env = await pumpApp(tester);
    await _openProfile(tester);
    expect(find.text('Настройки'), findsOneWidget);
    expect(find.text('Русский'), findsOneWidget);

    await _pickLanguage(tester, 'kk');
    expect(find.text('Баптаулар'), findsOneWidget);
    expect(find.text('Қазақша'), findsOneWidget);
    expect(find.text('Менікі'), findsOneWidget);
    expect(find.text('Мои'), findsNothing);
    expect(find.text('Хабарлау'), findsWidgets); // нижнее меню
    expect(env.storage.loadLocale('daniel'), 'kk');

    await _pickLanguage(tester, 'en');
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Feed'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    expect(env.storage.loadLocale('daniel'), 'en');

    await _pickLanguage(tester, 'ru');
    expect(find.text('Настройки'), findsOneWidget);
  });

  testWidgets('лист выбора языка: три названия и галочка у текущего', (
    tester,
  ) async {
    await pumpApp(tester);
    await _openProfile(tester);
    await scrollToProfileItem(tester, find.byKey(const Key('language_tile')));
    await tester.tap(find.byKey(const Key('language_tile')));
    await tester.pumpAndSettle();

    expect(find.text('Қазақша'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Русский'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const Key('language_ru')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('language_en')),
        matching: find.byIcon(Icons.check),
      ),
      findsNothing,
    );
  });

  testWidgets('сохранённый язык применяется при запуске', (tester) async {
    await pumpApp(tester, prefs: {'locale_daniel': 'kk'});
    expect(find.text('Сәлеметсіз бе, Даниял'), findsOneWidget);
    expect(find.text('Санаттар'), findsOneWidget);
  });

  testWidgets('у разных аккаунтов разные языки', (tester) async {
    await pumpApp(
      tester,
      userId: 'almazbek',
      prefs: {'locale_daniel': 'kk', 'locale_almazbek': 'en'},
    );
    expect(find.text('Hello, Алмасбек'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
  });

  testWidgets('ленту и статусы видно на казахском', (tester) async {
    await pumpApp(tester, prefs: {'locale_daniel': 'kk'});
    expect(find.text('Қабылданды'), findsWidgets);
    expect(find.text('Орындалуда'), findsWidgets);
    expect(find.text('Жол'), findsWidgets);
  });

  testWidgets('экран входа: свой переключатель, выбор в locale_guest', (
    tester,
  ) async {
    final env = await pumpApp(tester, loggedIn: false);
    expect(find.text('Вход в eskert.kz'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login_language_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language_en')));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to eskert.kz'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(env.storage.loadLocale('guest'), 'en');
    expect(env.storage.loadLocale('daniel'), isNull);

    // Ошибка входа тоже на выбранном языке.
    await tester.enterText(
      find.byKey(const Key('login_phone')),
      '+77077777777',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'bad');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pump();
    expect(find.text('Wrong phone number or password'), findsOneWidget);
  });

  testWidgets('экран входа открывается на сохранённом языке', (tester) async {
    await pumpApp(tester, loggedIn: false, prefs: {'locale_guest': 'kk'});
    expect(find.text('Кіру'), findsOneWidget);
    expect(find.text('Қазақша'), findsOneWidget); // кнопка языка
  });

  testWidgets('выход: экран входа на языке вышедшего аккаунта', (tester) async {
    await pumpApp(tester, prefs: {'locale_daniel': 'en'});
    await _openProfile(tester);
    await scrollToProfileItem(tester, find.byKey(const Key('logout_button')));
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout_confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);
  });

  testWidgets('вход: аккаунт без языка берёт язык экрана входа (kk)', (
    tester,
  ) async {
    final env = await pumpApp(tester, loggedIn: false);
    await tester.tap(find.byKey(const Key('login_language_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language_kk')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('login_phone')),
      '+77077777777',
    );
    await tester.enterText(find.byKey(const Key('login_password')), '123');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.text('Қабылданды'), findsWidgets);
    expect(env.storage.loadLocale('daniel'), 'kk');
  });

  testWidgets('вход: аккаунт с сохранённым en остаётся на en', (tester) async {
    await pumpApp(
      tester,
      loggedIn: false,
      prefs: {'locale_guest': 'kk', 'locale_almazbek': 'en'},
    );
    await tester.enterText(
      find.byKey(const Key('login_phone')),
      '+77012345678',
    );
    await tester.enterText(find.byKey(const Key('login_password')), '456');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pumpAndSettle();

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.text('Accepted'), findsWidgets);
  });

  testWidgets('приветствие берёт имя из firstName, а не первое слово ФИО', (
    tester,
  ) async {
    final env = await pumpApp(tester);
    // ФИО «Мейрам Даниял», а в приветствии — «Даниял».
    expect(find.text('Здравствуйте, Даниял'), findsOneWidget);
    expect(find.text('Здравствуйте, Мейрам'), findsNothing);
    expect(StorageService.localeKey, 'locale');
    expect(env.storage.loadLocale('daniel'), isNull);
  });
}
