import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'l10n/l10n.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/my_reports_provider.dart';
import 'providers/news_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/reports_provider.dart';
import 'providers/supports_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'services/api_service.dart';
import 'services/news_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

// Всё, что нужно MaterialApp для переводов: делегаты gen_l10n + делегаты
// Flutter (кнопки, даты и подсказки самих виджетов — на выбранном языке).
const List<LocalizationsDelegate<dynamic>> _delegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

class EskertApp extends StatelessWidget {
  const EskertApp({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: после входа или выхода приложение перестраивается само.
    final account = context.watch<AuthProvider>().account;
    final storage = context.watch<StorageService>();

    // Никто не вошёл — экран входа на языке последнего вошедшего аккаунта
    // (или русском); свой переключатель языка там тоже есть.
    if (account == null) {
      return ChangeNotifierProvider(
        key: const ValueKey('guest'),
        create: (_) => LocaleProvider(storage, LocaleProvider.guestId),
        child: const _GuestApp(),
      );
    }

    // Свои провайдеры для каждого аккаунта. key = id аккаунта: когда входит
    // другой аккаунт, провайдеры создаются заново и читают с диска
    // уже его тему, язык, обращения, поддержанные и профиль.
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
          create: (_) => LocaleProvider(storage, account.id),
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
        // Новости Tengrinews: грузятся при первом открытии вкладки.
        ChangeNotifierProvider(
          create: (ctx) => NewsProvider(
            ctx.read<NewsService>(),
            cache: ctx.read<StorageService>(),
          ),
        ),
        // Лента города знает про свои обращения и сразу загружается.
        ChangeNotifierProvider(
          create: (ctx) => ReportsProvider(
            ctx.read<ApiService>(),
            mine: ctx.read<MyReportsProvider>(),
            cache: ctx.read<StorageService>(),
          )..load(),
        ),
      ],
      child: const _AccountApp(),
    );
  }
}

// Приложение без аккаунта: только экран входа.
class _GuestApp extends StatelessWidget {
  const _GuestApp();

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>().locale;
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: _delegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const LoginScreen(),
    );
  }
}

// Приложение вошедшего аккаунта: его тема, язык и главный экран с вкладками.
class _AccountApp extends StatelessWidget {
  const _AccountApp();

  @override
  Widget build(BuildContext context) {
    // watch: при смене темы или языка MaterialApp перестраивается автоматически.
    final themeMode = context.watch<ThemeProvider>().themeMode;
    final locale = context.watch<LocaleProvider>().locale;

    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: _delegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MainScreen(),
    );
  }
}
