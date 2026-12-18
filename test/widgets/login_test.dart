import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/screens/main_screen.dart';

import 'test_app.dart';

Future<void> _enter(WidgetTester tester, String phone, String password) async {
  await tester.enterText(find.byKey(const Key('login_phone')), phone);
  await tester.enterText(find.byKey(const Key('login_password')), password);
  await tester.tap(find.byKey(const Key('login_button')));
  await tester.pump();
}

void main() {
  testWidgets('неверный пароль — сообщение об ошибке', (tester) async {
    await pumpApp(tester, loggedIn: false);
    await _enter(tester, '+77077777777', 'wrong');

    expect(find.text('Неверный номер или пароль'), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);
  });

  testWidgets('номер не в формате +7 (7XX) — подсказка о формате', (
    tester,
  ) async {
    await pumpApp(tester, loggedIn: false);
    await _enter(tester, '+71234567890', '123');

    expect(
      find.text('Введите номер в формате +7 (7XX) XXX-XX-XX'),
      findsOneWidget,
    );
    expect(find.byType(MainScreen), findsNothing);
  });

  testWidgets('маска расставляет скобки и дефисы', (tester) async {
    await pumpApp(tester, loggedIn: false);
    await tester.enterText(find.byKey(const Key('login_phone')), '87077777777');
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('login_phone')),
    );
    expect(field.controller!.text, '+7 (707) 777-77-77');
  });

  testWidgets('верный номер и пароль — открывается главный экран', (
    tester,
  ) async {
    await pumpApp(tester, loggedIn: false);
    await _enter(tester, '+7 (707) 777-77-77', '123');
    await tester.pump();

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
  });

  testWidgets('карточка демо-аккаунта подставляет номер и пароль', (
    tester,
  ) async {
    await pumpApp(tester, loggedIn: false);
    expect(find.text('+7 (701) 234-56-78'), findsOneWidget);
    await tester.tap(find.text('Алмасбек Балтабай'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pump();
    await tester.pump();

    expect(find.byType(MainScreen), findsOneWidget);
  });
}
