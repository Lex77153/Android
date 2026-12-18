import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soobshi/l10n/l10n.dart';
import 'package:soobshi/models/report.dart';
import 'package:soobshi/widgets/status_badge.dart';

import 'test_app.dart';

void main() {
  testWidgets('карточка ленты показывает статус бейджем с иконкой', (
    tester,
  ) async {
    await pumpApp(tester);

    // r1 «Принято»: слово и иконка в одном бейдже.
    final badge = find.ancestor(
      of: find.byIcon(Icons.mark_email_read_outlined),
      matching: find.byType(StatusBadge),
    );
    expect(badge, findsWidgets);
    expect(
      find.descendant(of: badge.first, matching: find.text('Принято')),
      findsOneWidget,
    );
  });

  testWidgets('бейдж: светлый фон и тёмный текст того же оттенка', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: StatusBadge(status: DisplayStatus.fixed)),
      ),
    );
    final box = tester.widget<Container>(
      find.descendant(
        of: find.byType(StatusBadge),
        matching: find.byType(Container),
      ),
    );
    final decoration = box.decoration! as BoxDecoration;
    expect(
      decoration.color,
      DisplayStatus.fixed.badgeBackground(Brightness.light),
    );
    final text = tester.widget<Text>(find.text('Исправлено'));
    expect(
      text.style!.color,
      DisplayStatus.fixed.badgeForeground(Brightness.light),
    );
  });
}
