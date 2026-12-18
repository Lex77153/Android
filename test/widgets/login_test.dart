import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/screens/main_screen.dart';

import 'test_app.dart';

void main() {
  testWidgets('неверный пароль — сообщение об ошибке', (tester) async {
    await pumpApp(tester, loggedIn: false);
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'don4ik@mail.kz',
    );
    await tester.enterText(find.byKey(const Key('login_password')), 'wrong');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pump();

    expect(find.text('Неверная почта или пароль'), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);
  });

  testWidgets('верный пароль — открывается главный экран', (tester) async {
    await pumpApp(tester, loggedIn: false);
    await tester.enterText(
      find.byKey(const Key('login_email')),
      'don4ik@mail.kz',
    );
    await tester.enterText(find.byKey(const Key('login_password')), '123');
    await tester.tap(find.byKey(const Key('login_button')));
    await tester.pump();
    await tester.pump();

    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
  });
}
