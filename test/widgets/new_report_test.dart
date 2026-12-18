import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:eskert/models/citizen_profile.dart';
import 'package:eskert/providers/my_reports_provider.dart';
import 'package:eskert/providers/profile_provider.dart';
import 'package:eskert/screens/edit_profile_screen.dart';
import 'package:eskert/screens/main_screen.dart';
import 'package:eskert/screens/new_report_screen.dart';
import 'package:eskert/services/camera_service.dart';
import 'package:eskert/services/location_service.dart';

import '../fakes.dart';
import 'test_app.dart';

FilledButton submit(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(const Key('submit_button')));

Future<void> openNewReport(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('report_fab')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> takePhoto(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('take_photo_button')));
  await tester.pump();
  await tester.pump();
}

Future<void> fillForm(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('category_road')));
  await tester.tap(find.byKey(const Key('category_road')));
  await tester.pump();
  await tester.enterText(
    find.byKey(const Key('description_field')),
    'Глубокая яма на проезжей части',
  );
  await tester.pump();
}

void main() {
  testWidgets('успешная отправка: диалог, вкладка «Мои», значок', (
    tester,
  ) async {
    final env = await pumpApp(tester);
    await openNewReport(tester);
    expect(find.byType(NewReportScreen), findsOneWidget);
    expect(submit(tester).onPressed, isNull);

    await takePhoto(tester);
    expect(env.camera.calls, 1);
    expect(find.byKey(const Key('location_address')), findsOneWidget);
    expect(find.text('проспект Абая, 1'), findsOneWidget);
    expect(find.text('Проверка пройдена'), findsOneWidget);
    // Пока нет категории и описания, кнопка неактивна.
    expect(submit(tester).onPressed, isNull);

    await fillForm(tester);
    expect(submit(tester).onPressed, isNotNull);

    await tester.ensureVisible(find.byKey(const Key('submit_button')));
    await tester.tap(find.byKey(const Key('submit_button')));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('принято, срок до'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dialog_ok')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Вернулись на главный экран, открыта вкладка «Мои».
    expect(find.byType(NewReportScreen), findsNothing);
    expect(find.text('Мои обращения'), findsOneWidget);
    expect(find.text('Глубокая яма на проезжей части'), findsOneWidget);
    final mine = tester
        .element(find.byType(MainScreen))
        .read<MyReportsProvider>();
    expect(mine.activeCount, 1);
    expect(mine.reports.first.isMine, isTrue);
    final badge = tester.widget<Badge>(
      find.descendant(
        of: find.byKey(const Key('tab_mine')),
        matching: find.byType(Badge),
      ),
    );
    expect(badge.isLabelVisible, isTrue);
  });

  testWidgets('подменённая геолокация блокирует отправку', (tester) async {
    await pumpApp(
      tester,
      location: FakeLocationService(
        const LocationResult(
          status: LocationStatus.ok,
          lat: 43.25,
          lng: 76.92,
          accuracy: 5,
          isMocked: true,
        ),
      ),
    );
    await openNewReport(tester);
    await takePhoto(tester);
    await fillForm(tester);

    expect(find.text('Обнаружена подменённая геолокация'), findsOneWidget);
    expect(submit(tester).onPressed, isNull);
  });

  testWidgets('неточная геолокация блокирует отправку', (tester) async {
    await pumpApp(
      tester,
      location: FakeLocationService(
        const LocationResult(
          status: LocationStatus.ok,
          lat: 43.25,
          lng: 76.92,
          accuracy: 250,
        ),
      ),
    );
    await openNewReport(tester);
    await takePhoto(tester);
    await fillForm(tester);

    expect(find.textContaining('Слишком неточное'), findsOneWidget);
    expect(submit(tester).onPressed, isNull);
  });

  testWidgets('GPS выключен: кнопка «Открыть настройки»', (tester) async {
    final env = await pumpApp(
      tester,
      location: FakeLocationService(
        const LocationResult.failure(LocationStatus.serviceDisabled),
      ),
    );
    await openNewReport(tester);
    await takePhoto(tester);

    expect(find.textContaining('Геолокация выключена'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open_settings_button')));
    await tester.pump();
    expect(env.location.openedSettingsFor, LocationStatus.serviceDisabled);
  });

  testWidgets('«Определить заново» после включения GPS снимает блок', (
    tester,
  ) async {
    final env = await pumpApp(
      tester,
      location: FakeLocationService(
        const LocationResult.failure(LocationStatus.permissionDenied),
      ),
    );
    await openNewReport(tester);
    await takePhoto(tester);
    expect(find.textContaining('Нет разрешения'), findsOneWidget);

    env.location.result = goodLocation; // пользователь дал разрешение
    await tester.tap(find.byKey(const Key('relocate_button')));
    await tester.pump();
    await tester.pump();
    expect(find.text('Проверка пройдена'), findsOneWidget);
  });

  testWidgets('старый снимок: нужно переснять', (tester) async {
    await pumpApp(
      tester,
      camera: FakeCameraService(
        photo: CapturedPhoto(
          path: 'old.jpg',
          takenAt: DateTime.now().subtract(const Duration(minutes: 10)),
        ),
      ),
    );
    await openNewReport(tester);
    await takePhoto(tester);

    expect(find.text('Снимок устарел, сфотографируйте заново'), findsOneWidget);
    expect(find.byKey(const Key('retake_button')), findsOneWidget);
    await fillForm(tester);
    expect(submit(tester).onPressed, isNull);
  });

  testWidgets('отмена съёмки ничего не меняет', (tester) async {
    await pumpApp(tester, camera: FakeCameraService(photo: null));
    await openNewReport(tester);
    await takePhoto(tester);
    expect(find.byKey(const Key('take_photo_button')), findsOneWidget);
  });

  testWidgets('короткое описание не проходит проверку', (tester) async {
    await pumpApp(tester);
    await openNewReport(tester);
    await takePhoto(tester);
    await tester.ensureVisible(find.byKey(const Key('category_road')));
    await tester.tap(find.byKey(const Key('category_road')));
    await tester.enterText(find.byKey(const Key('description_field')), 'Яма');
    await tester.pump();

    expect(find.text('Минимум 10 символов'), findsOneWidget);
    expect(submit(tester).onPressed, isNull);
  });

  testWidgets('без имени в профиле: SnackBar с переходом в профиль', (
    tester,
  ) async {
    await pumpApp(tester);
    final profile = tester
        .element(find.byType(MainScreen))
        .read<ProfileProvider>();
    profile.update(const CitizenProfile(name: ''));

    await openNewReport(tester);
    await takePhoto(tester);
    await fillForm(tester);
    await tester.ensureVisible(find.byKey(const Key('submit_button')));
    await tester.tap(find.byKey(const Key('submit_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Укажите имя в профиле'), findsOneWidget);
    expect(
      tester
          .element(find.byType(MainScreen, skipOffstage: false))
          .read<MyReportsProvider>()
          .reports,
      isEmpty,
    );

    await tester.tap(find.text('Профиль'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(EditProfileScreen), findsOneWidget);
  });

  testWidgets('нет доступа к камере: блок и кнопка настроек', (tester) async {
    final photo = CapturedPhoto(
      path: 'no_such_file.jpg',
      takenAt: DateTime.now(),
    );
    final env = await pumpApp(
      tester,
      camera: FakeCameraService(
        photo: photo,
        state: PhotoState.permissionDenied,
      ),
    );
    await openNewReport(tester);
    expect(find.byKey(const Key('camera_denied_block')), findsNothing);
    await takePhoto(tester);

    expect(find.byKey(const Key('camera_denied_block')), findsOneWidget);
    expect(find.textContaining('Нет доступа к камере'), findsOneWidget);
    expect(find.byKey(const Key('take_photo_button')), findsOneWidget);
    expect(find.byKey(const Key('location_address')), findsNothing);

    await tester.tap(find.byKey(const Key('camera_open_settings_button')));
    await tester.pump();
    expect(env.camera.settingsOpened, 1);

    // Разрешили в настройках — новая съёмка проходит, блок исчезает.
    env.camera.state = null;
    await takePhoto(tester);
    expect(find.byKey(const Key('camera_denied_block')), findsNothing);
    expect(find.byKey(const Key('location_address')), findsOneWidget);
  });

  testWidgets('ошибка камеры: SnackBar', (tester) async {
    await pumpApp(tester, camera: FakeCameraService(state: PhotoState.error));
    await openNewReport(tester);
    await takePhoto(tester);

    expect(find.text('Не удалось сделать снимок'), findsOneWidget);
    expect(find.byKey(const Key('camera_denied_block')), findsNothing);
    expect(find.byKey(const Key('take_photo_button')), findsOneWidget);
  });

  testWidgets('адрес запрашивается на языке интерфейса', (tester) async {
    final env = await pumpApp(tester, prefs: {'locale_daniel': 'kk'});
    await openNewReport(tester);
    await takePhoto(tester);
    expect(env.location.lastLanguageCode, 'kk');
  });

  group('файлы снимков', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('eskert_shots'));
    tearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } catch (_) {}
    });

    File shot(String name) => File('${dir.path}/$name')..writeAsStringSync('x');
    CapturedPhoto photoOf(File f) =>
        CapturedPhoto(path: f.path, takenAt: DateTime.now());

    testWidgets('«Переснять» удаляет прежний файл', (tester) async {
      final first = shot('a.jpg');
      final second = shot('b.jpg');
      final env = await pumpApp(
        tester,
        camera: FakeCameraService(photo: photoOf(first)),
      );
      await openNewReport(tester);
      await takePhoto(tester);

      env.camera.photo = photoOf(second);
      await tester.tap(find.byKey(const Key('retake_button')));
      await tester.pump();
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );

      expect(first.existsSync(), isFalse);
      expect(second.existsSync(), isTrue);
    });

    testWidgets('выход без отправки удаляет снимок', (tester) async {
      final f = shot('a.jpg');
      await pumpApp(tester, camera: FakeCameraService(photo: photoOf(f)));
      await openNewReport(tester);
      await takePhoto(tester);
      expect(f.existsSync(), isTrue);

      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );

      expect(find.byType(NewReportScreen), findsNothing);
      expect(f.existsSync(), isFalse);
    });

    testWidgets('отправленное обращение сохраняет файл', (tester) async {
      final f = shot('a.jpg');
      await pumpApp(tester, camera: FakeCameraService(photo: photoOf(f)));
      await openNewReport(tester);
      await takePhoto(tester);
      await fillForm(tester);
      await tester.ensureVisible(find.byKey(const Key('submit_button')));
      await tester.tap(find.byKey(const Key('submit_button')));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('dialog_ok')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );

      expect(find.byType(NewReportScreen), findsNothing);
      expect(f.existsSync(), isTrue);
    });
  });
}
