import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:soobshi/app.dart';
import 'package:soobshi/providers/auth_provider.dart';
import 'package:soobshi/services/api_service.dart';
import 'package:soobshi/services/camera_service.dart';
import 'package:soobshi/services/changelog_service.dart';
import 'package:soobshi/services/location_service.dart';
import 'package:soobshi/services/news_service.dart';
import 'package:soobshi/services/storage_service.dart';
import 'package:soobshi/widgets/app_map.dart';

import '../fakes.dart';

// Несколько городских обращений для ленты.
List<Map<String, dynamic>> serverData() => [
  {
    'id': 'r1',
    'category': 'road',
    'description': 'Глубокая яма на проезжей части',
    'address': 'проспект Абая, 52',
    'lat': 43.24,
    'lng': 76.9,
    'created_hours_ago': 30,
    'status': 'accepted',
    'supporters': 5,
  },
  {
    'id': 'r2',
    'category': 'hatch',
    'description': 'Открытый люк во дворе',
    'address': 'улица Манаса, 34',
    'lat': 43.23,
    'lng': 76.91,
    'created_hours_ago': 60,
    'status': 'inProgress',
    'supporters': 7,
  },
  {
    'id': 'r3',
    'category': 'lighting',
    'description': 'Починили фонарь на аллее',
    'address': 'улица Гоголя, 10',
    'lat': 43.25,
    'lng': 76.93,
    'created_hours_ago': 100,
    'status': 'fixed',
    'fixed_hours_ago': 20,
    'supporters': 3,
  },
];

// RSS-лента новостей из фикстуры.
http.Client newsOkClient() => MockClient(
  (_) async => http.Response.bytes(
    File('test/fixtures/news.rss').readAsBytesSync(),
    200,
  ),
);

// Журнал изменений для тестов (текущая версия — 0.4.0).
String testChangelogJson() => jsonEncode([
  {
    'version': '0.4.0',
    'date': '2026-12-18',
    'changes': {
      'ru': ['Новая вкладка Новости', 'Журнал изменений'],
      'kk': ['Жаңалықтар қойындысы'],
      'en': ['News tab'],
    },
  },
  {
    'version': '0.3.0',
    'date': '2026-12-17',
    'changes': {
      'ru': ['Три языка'],
      'kk': ['Үш тіл'],
      'en': ['Three languages'],
    },
  },
]);

http.Client okClient() => MockClient(
  (_) async => http.Response.bytes(utf8.encode(jsonEncode(serverData())), 200),
);

// Всё, что нужно тесту: сервисы-фейки и хранилище.
class TestEnv {
  final StorageService storage;
  final FakeCameraService camera;
  final FakeLocationService location;

  TestEnv(this.storage, this.camera, this.location);
}

// Запускает приложение так же, как main.dart, но с фейками.
// loggedIn: true — сразу входим как Даниял.
Future<TestEnv> pumpApp(
  WidgetTester tester, {
  http.Client? client,
  // Клиент для RSS-ленты новостей (по умолчанию — фикстура).
  http.Client? newsClient,
  // Версия приложения; по умолчанию её «Что нового» уже видели.
  String appVersion = '0.4.0',
  // Последняя «увиденная» версия (null — первая установка).
  String? lastSeenVersion = '0.4.0',
  bool loggedIn = true,
  // Дополнительные значения SharedPreferences (например, сохранённый язык).
  Map<String, Object> prefs = const {},
  // Какой аккаунт уже вошёл (по умолчанию daniel).
  String userId = 'daniel',
  FakeCameraService? camera,
  FakeLocationService? location,
  Size size = const Size(400, 800),
}) async {
  AppMap.loadTiles = false; // тесты не ходят за плитками в сеть
  SharedPreferences.setMockInitialValues({
    if (loggedIn) StorageService.currentUserKey: userId,
    StorageService.lastSeenVersionKey: ?lastSeenVersion,
    ...prefs,
  });
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final storage = await StorageService.create();
  final cam =
      camera ??
      FakeCameraService(
        photo: CapturedPhoto(path: 'no_such_file.jpg', takenAt: DateTime.now()),
      );
  final loc = location ?? FakeLocationService(goodLocation);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider.value(value: storage),
        Provider<ApiService>(
          create: (_) =>
              ApiService(client: client ?? okClient(), url: 'https://x/r.json'),
        ),
        Provider<NewsService>(
          create: (_) => NewsService(client: newsClient ?? newsOkClient()),
        ),
        Provider<ChangelogService>(
          create: (_) =>
              ChangelogService(loader: () async => testChangelogJson()),
        ),
        Provider.value(value: AppInfo(appVersion)),
        Provider<CameraService>.value(value: cam),
        Provider<LocationService>.value(value: loc),
        ChangeNotifierProvider(create: (_) => AuthProvider(storage)),
      ],
      child: const SoobshiApp(),
    ),
  );
  await tester.pump(); // загрузка ленты
  await tester.pump();
  return TestEnv(storage, cam, loc);
}

// Клиент, который отвечает, только когда вызвали complete().
class PendingClient {
  final Completer<http.Response> completer = Completer();
  late final http.Client client = MockClient((_) => completer.future);
}

// Прокручивает экран профиля так, чтобы элемент оказался выше нижнего меню
// и кнопки «Сообщить» (ensureVisible ставит его ровно на край, под кнопку).
Future<void> scrollToProfileItem(WidgetTester tester, Finder item) async {
  await tester.ensureVisible(item);
  await tester.drag(find.byType(ListView).first, const Offset(0, -160));
  await tester.pump();
}
