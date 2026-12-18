import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:eskert/models/report.dart';
import 'package:eskert/providers/my_reports_provider.dart';
import 'package:eskert/screens/main_screen.dart';

import '../fakes.dart';
import 'test_app.dart';

// Значок на вкладке «Мои»: его число и видимость.
Badge badge(WidgetTester tester) => tester.widget<Badge>(
  find.descendant(
    of: find.byKey(const Key('tab_mine')),
    matching: find.byType(Badge),
  ),
);

void main() {
  testWidgets('переходы между вкладками', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('tab_news')));
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.text('Новости Казахстана'), findsOneWidget);
    expect(find.text('Источник: Tengrinews.kz'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_mine')));
    await tester.pump();
    expect(find.text('Мои обращения'), findsOneWidget);
    expect(find.text('Сообщить о проблеме'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_profile')));
    await tester.pump();
    expect(find.text('Мейрам Даниял'), findsOneWidget);
    expect(find.text('Отправлено'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_feed')));
    await tester.pump();
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
  });

  testWidgets('в нижнем меню нет «Карты», есть «Новости»', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('tab_map')), findsNothing);
    expect(find.text('Карта'), findsNothing);
    expect(find.byKey(const Key('tab_news')), findsOneWidget);
    expect(find.text('Новости'), findsOneWidget);
  });

  testWidgets('значок на «Мои» обновляется после добавления обращения', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(badge(tester).isLabelVisible, isFalse);

    final mine = tester
        .element(find.byType(MainScreen))
        .read<MyReportsProvider>();
    await mine.add(
      makeReport(id: 'my1', isMine: true, createdAt: DateTime.now()),
    );
    await tester.pump();
    expect(badge(tester).isLabelVisible, isTrue);
    expect((badge(tester).label as Text).data, '1');

    await mine.add(
      makeReport(id: 'my2', isMine: true, createdAt: DateTime.now()),
    );
    await tester.pump();
    expect((badge(tester).label as Text).data, '2');
  });

  testWidgets('своё обращение видно в «Мои» с пометкой в ленте', (
    tester,
  ) async {
    await pumpApp(tester);
    final mine = tester
        .element(find.byType(MainScreen))
        .read<MyReportsProvider>();
    await mine.add(
      makeReport(
        id: 'my1',
        isMine: true,
        description: 'Моя яма у подъезда',
        createdAt: DateTime.now(),
        status: ReportStatus.accepted,
      ),
    );
    await tester.pump();
    expect(find.text('Моё'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_mine')));
    await tester.pump();
    expect(find.text('Моя яма у подъезда'), findsOneWidget);
    expect(find.text('Активные (1)'), findsOneWidget);
  });

  testWidgets('тема переключается в профиле', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('tab_profile')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('theme_switch')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(
      Theme.of(tester.element(find.byType(MainScreen))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('выход возвращает экран входа', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('tab_profile')));
    await tester.pump();
    await scrollToProfileItem(tester, find.byKey(const Key('logout_button')));
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('logout_confirm')));
    await tester.pump();
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });

  testWidgets('выход: диалог подтверждения, «Отмена» оставляет в аккаунте', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('tab_profile')));
    await tester.pump();
    await scrollToProfileItem(tester, find.byKey(const Key('logout_button')));
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pump();
    expect(find.text('Выйти из аккаунта?'), findsOneWidget);
    expect(find.byKey(const Key('login_button')), findsNothing);

    await tester.tap(find.byKey(const Key('logout_cancel')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Выйти из аккаунта?'), findsNothing);
    expect(find.byKey(const Key('login_button')), findsNothing);
    expect(find.byKey(const Key('logout_button')), findsOneWidget);
  });
}
