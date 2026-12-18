import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:eskert/providers/my_reports_provider.dart';
import 'package:eskert/screens/main_screen.dart';
import 'package:eskert/widgets/report_card.dart';

import '../fakes.dart';
import 'test_app.dart';

// Что читает экранный диктор: значок на «Мои», бейдж статуса, фото, категории.
void main() {
  testWidgets('значок «Мои» читается как число активных обращений', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    final mine = tester
        .element(find.byType(MainScreen))
        .read<MyReportsProvider>();
    await mine.add(
      makeReport(id: 'a', isMine: true, createdAt: DateTime.now()),
    );
    await mine.add(
      makeReport(id: 'b', isMine: true, createdAt: DateTime.now()),
    );
    await tester.pump();

    expect(find.bySemanticsLabel('Мои, Активных обращений: 2'), findsOneWidget);
    // Без обращений пункт читается просто как «Мои».
    expect(find.bySemanticsLabel('Лента'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('бейдж статуса, фото и плитки категорий читаются словами', (
    tester,
  ) async {
    await pumpApp(tester);
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Дорога, не выбрана'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Дорога, не выбрана'));
    await tester.pump();
    expect(find.bySemanticsLabel('Дорога, выбрана'), findsOneWidget);
    // Снимаем фильтр и ищем карточки обращений.
    await tester.tap(find.bySemanticsLabel('Дорога, выбрана'));
    await tester.pump();
    await tester.dragUntilVisible(
      find.byType(ReportCard),
      find.byType(CustomScrollView).first,
      const Offset(0, -150),
    );
    expect(find.bySemanticsLabel(RegExp('Статус: Принято')), findsWidgets);
    expect(
      find.bySemanticsLabel(RegExp('Фото обращения: Дорога')),
      findsWidgets,
    );
    handle.dispose();
  });

  testWidgets('кнопка «Сообщить» имеет подсказку', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.byTooltip('Сообщить'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('у поля пароля есть подсказка', (tester) async {
    await pumpApp(tester, loggedIn: false);
    expect(find.byTooltip('Показать пароль'), findsOneWidget);
  });
}
