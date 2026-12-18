import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:eskert/providers/profile_provider.dart';
import 'package:eskert/screens/main_screen.dart';
import 'package:eskert/screens/report_details_screen.dart';
import 'package:eskert/widgets/report_card.dart';

import 'test_app.dart';

void main() {
  testWidgets('состояние 1: загрузка — индикатор', (tester) async {
    final pending = PendingClient();
    await pumpApp(tester, client: pending.client);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(ReportCard), findsNothing);
    // Завершаем запрос, чтобы не осталось таймера на 10 секунд.
    pending.completer.complete(http.Response('[]', 200));
    await tester.pump();
  });

  testWidgets('состояние 2: список обращений', (tester) async {
    await pumpApp(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
    expect(find.text('Недавно исправлено'), findsOneWidget);
  });

  testWidgets('состояние 3: ошибка и «Повторить»', (tester) async {
    var fail = true;
    final client = MockClient((_) async {
      if (fail) throw const SocketException('no net');
      return okClient().get(Uri.parse('https://x'));
    });
    await pumpApp(tester, client: client);

    expect(find.text('Нет подключения к интернету'), findsOneWidget);
    expect(find.text('Повторить'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Повторить'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Нет подключения к интернету'), findsNothing);
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
  });

  testWidgets('ошибка сервера показывает код', (tester) async {
    final client = MockClient((_) async => http.Response('', 500));
    await pumpApp(tester, client: client);
    expect(find.text('Ошибка сервера: код 500'), findsOneWidget);
  });

  testWidgets('потянуть вниз — обновление ленты', (tester) async {
    var calls = 0;
    final base = okClient();
    final client = MockClient((r) {
      calls++;
      return base.get(r.url);
    });
    await pumpApp(tester, client: client);
    expect(calls, 1);

    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(calls, 2);
  });

  testWidgets('фильтр по категории и сброс повторным нажатием', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Люк').first);
    await tester.pump();
    expect(find.text('Глубокая яма на проезжей части'), findsNothing);
    expect(find.text('Открытый люк во дворе'), findsOneWidget);

    await tester.tap(find.text('Люк').first);
    await tester.pump();
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
  });

  testWidgets('карточка открывает экран обращения, «Поддержать» считает', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.ensureVisible(find.text('Глубокая яма на проезжей части'));
    await tester.pump();
    await tester.tap(find.text('Глубокая яма на проезжей части'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ReportDetailsScreen), findsOneWidget);
    // Кнопка внизу длинного экрана — прокручиваем до неё.
    await tester.scrollUntilVisible(
      find.byKey(const Key('support_button')),
      300,
    );
    expect(find.text('Поддержали: 5'), findsOneWidget);
    expect(find.text('Поддержать'), findsOneWidget);

    await tester.tap(find.byKey(const Key('support_button')));
    await tester.pump();
    expect(find.text('Поддержали: 6'), findsOneWidget);
    expect(find.text('Вы поддержали'), findsOneWidget);

    await tester.tap(find.byKey(const Key('support_button')));
    await tester.pump();
    expect(find.text('Поддержали: 5'), findsOneWidget);
  });

  testWidgets('подзаголовок ленты: город из профиля', (tester) async {
    await pumpApp(tester);
    expect(find.text('Сообщите о проблеме в Алматы'), findsOneWidget);
  });

  testWidgets('подзаголовок ленты: другой город', (tester) async {
    await pumpApp(tester);
    final profile = tester
        .element(find.byType(MainScreen))
        .read<ProfileProvider>();
    profile.update(profile.profile.copyWith(city: 'Астана'));
    await tester.pump();
    expect(find.text('Сообщите о проблеме в Астана'), findsOneWidget);
  });

  testWidgets('подзаголовок ленты: без города — нейтральный текст', (
    tester,
  ) async {
    await pumpApp(tester);
    final profile = tester
        .element(find.byType(MainScreen))
        .read<ProfileProvider>();
    profile.update(profile.profile.copyWith(city: '  '));
    await tester.pump();
    expect(find.text('Сообщите о проблеме в вашем городе'), findsOneWidget);
  });
}
