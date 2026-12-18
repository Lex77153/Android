import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/providers/my_reports_provider.dart';
import 'package:soobshi/screens/main_screen.dart';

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

    await tester.tap(find.byKey(const Key('tab_map')));
    await tester.pump();
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('© OpenStreetMap'), findsOneWidget);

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

  testWidgets('нажатие на метку открывает карточку и детали', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('tab_map')));
    await tester.pump();
    expect(find.byKey(const Key('map_card')), findsNothing);

    await tester.tap(find.byIcon(Icons.location_on).first);
    await tester.pump();
    expect(find.byKey(const Key('map_card')), findsOneWidget);

    await tester.tap(find.byKey(const Key('map_card')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Обращение №'), findsOneWidget);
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
    expect(find.byKey(const Key('login_button')), findsOneWidget);
  });
}
