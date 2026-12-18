import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'services/api_service.dart';
import 'services/changelog_service.dart';
import 'services/camera_service.dart';
import 'services/location_service.dart';
import 'services/news_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Читаем диск ДО runApp: аккаунт, его тема и данные готовы уже
  // к первому кадру, поэтому нет мигания светлой темы при запуске.
  final storage = await StorageService.create();
  // Версия установленного приложения (из pubspec) — для «Что нового».
  final info = await PackageInfo.fromPlatform();

  runApp(
    // Общие для всего приложения данные и сервисы. Тема, свои обращения,
    // поддержанные и профиль — свои у каждого аккаунта (см. app.dart).
    MultiProvider(
      providers: [
        Provider.value(value: storage),
        Provider<ApiService>(create: (_) => ApiService()),
        Provider<NewsService>(create: (_) => NewsService()),
        Provider<ChangelogService>(create: (_) => ChangelogService()),
        Provider.value(value: AppInfo(info.version)),
        Provider<CameraService>(create: (_) => DeviceCameraService()),
        Provider<LocationService>(create: (_) => GeoLocationService()),
        ChangeNotifierProvider(create: (_) => AuthProvider(storage)),
      ],
      child: const SoobshiApp(),
    ),
  );
}
