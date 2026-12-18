import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/my_reports_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/reports_provider.dart';
import 'providers/supports_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class SoobshiApp extends StatelessWidget {
  const SoobshiApp({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: после входа или выхода приложение перестраивается само.
    final account = context.watch<AuthProvider>().account;

    // Никто не вошёл — показываем экран входа.
    if (account == null) {
      return MaterialApp(
        title: 'Сообщи',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const LoginScreen(),
      );
    }

    final storage = context.watch<StorageService>();
    // Свои провайдеры для каждого аккаунта. key = id аккаунта: когда входит
    // другой аккаунт, провайдеры создаются заново и читают с диска
    // уже его тему, обращения, поддержанные и профиль.
    return MultiProvider(
      key: ValueKey(account.id),
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(
            storage,
            account.id,
            defaultDark: account.darkTheme,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ProfileProvider(storage, account.id, initial: account.profile),
        ),
        ChangeNotifierProvider(
          create: (_) => SupportsProvider(storage, account.id),
        ),
        ChangeNotifierProvider(
          create: (_) => MyReportsProvider(storage, account.id),
        ),
        // Лента города знает про свои обращения и сразу загружается.
        ChangeNotifierProvider(
          create: (ctx) => ReportsProvider(
            ctx.read<ApiService>(),
            mine: ctx.read<MyReportsProvider>(),
          )..load(),
        ),
      ],
      child: const _AccountApp(),
    );
  }
}

// Приложение вошедшего аккаунта: его тема и главный экран с вкладками.
class _AccountApp extends StatelessWidget {
  const _AccountApp();

  @override
  Widget build(BuildContext context) {
    // watch: при смене темы MaterialApp перестраивается автоматически.
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      title: 'Сообщи',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const MainScreen(),
    );
  }
}
