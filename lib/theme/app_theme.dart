import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Все цвета приложения в одном месте. Стиль «госприложения»:
// белые экраны, тонкие рамки, один основной синий цвет.
class AppColors {
  static const Color primary = Color(0xFF1B5FD9); // госсиний
  static const Color primaryDark = Color(0xFF0F3F99);
  static const Color background = Color(0xFFF4F6F9);
  static const Color border = Color(0xFFE3E8EF);
  static const Color tile = Color(
    0xFFE8F0FE,
  ); // светло-синий квадрат под иконкой

  // Тёмная тема.
  static const Color darkPrimary = Color(0xFF5B8DEF);
  static const Color darkBackground = Color(0xFF0E1420);
  static const Color darkCard = Color(0xFF172033);
  static const Color darkBorder = Color(0xFF26324A);
  static const Color darkTile = Color(0xFF1F2D4D);

  // Красный для ошибок и значка-счётчика (это не цвет статуса).
  static const Color error = Color(0xFFD93025);
  static const Color darkError = Color(0xFFEF5350);

  // Цвета статусов. Для каждого: насыщенный (шкала, полоса срока),
  // тёмный (маркер на карте), фон и текст бейджа. Контраст текста бейджа
  // к его фону не меньше 4.5:1. Используются только через DisplayStatus.
  static const Color acceptedAccent = Color(0xFF2F6FEB);
  static const Color acceptedDeep = Color(0xFF1849A9);
  static const Color acceptedSoft = Color(0xFFE3ECFD);

  static const Color inProgressAccent = Color(0xFFE08A00);
  static const Color inProgressDeep = Color(0xFF8A4B00);
  static const Color inProgressSoft = Color(0xFFFFF1D6);

  static const Color fixedAccent = Color(0xFF1E9E5A);
  static const Color fixedDeep = Color(0xFF146C3A);
  static const Color fixedSoft = Color(0xFFDDF5E6);

  static const Color overdueAccent = Color(0xFFD93025);
  static const Color overdueDeep = Color(0xFFA61B1B);
  static const Color overdueSoft = Color(0xFFFDE3E3);

  // Светлые тексты бейджей для тёмной темы.
  static const Color acceptedLight = Color(0xFFAFC8FA);
  static const Color inProgressLight = Color(0xFFFFD58A);
  static const Color fixedLight = Color(0xFF8EE0AF);
  static const Color overdueLight = Color(0xFFFFB3B3);

  static Color tileColor(Brightness b) =>
      b == Brightness.dark ? darkTile : tile;

  static Color borderColor(Brightness b) =>
      b == Brightness.dark ? darkBorder : border;
}

class AppTheme {
  // Один шрифт на всё приложение: Manrope (заголовки — w700/w800).
  static const String fontFamily = 'Manrope';

  // Значки строки состояния: тёмные на светлой теме, светлые на тёмной.
  static SystemUiOverlayStyle overlayStyle(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: dark ? Brightness.dark : Brightness.light,
    );
  }

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final card = dark ? AppColors.darkCard : Colors.white;
    final background = dark ? AppColors.darkBackground : AppColors.background;
    final border = AppColors.borderColor(brightness);
    final primary = dark ? AppColors.darkPrimary : AppColors.primary;
    final textColor = dark ? Colors.white : const Color(0xFF1A2233);

    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: dark ? const Color(0xFF0E1420) : Colors.white,
          surface: card,
          error: dark ? AppColors.darkError : AppColors.error,
          outline: border,
          outlineVariant: border,
        );

    final base = ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: fontFamily,
      useMaterial3: true,
    );

    // Заголовки — тот же Manrope, но жирнее.
    TextStyle heading(TextStyle? s, FontWeight w) =>
        (s ?? const TextStyle()).copyWith(fontWeight: w);
    final text = base.textTheme.copyWith(
      headlineLarge: heading(base.textTheme.headlineLarge, FontWeight.w800),
      headlineMedium: heading(base.textTheme.headlineMedium, FontWeight.w800),
      headlineSmall: heading(base.textTheme.headlineSmall, FontWeight.w700),
      titleLarge: heading(base.textTheme.titleLarge, FontWeight.w800),
      titleMedium: heading(base.textTheme.titleMedium, FontWeight.w700),
    );

    return base.copyWith(
      textTheme: text,
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: card,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: overlayStyle(brightness),
        shape: Border(bottom: BorderSide(color: border)),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w800,
          fontSize: 18,
          color: textColor,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: scheme.onPrimary,
        shape: const CircleBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: AppColors.tileColor(brightness),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const CircularNotchedRectangle(),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.error,
        textColor: Colors.white,
      ),
    );
  }
}
