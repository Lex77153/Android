import 'package:flutter/material.dart';

// Все цвета приложения в одном месте (цвета флага Казахстана).
class AppColors {
  static const Color primary = Color(0xFF00A3B4); // бирюзовый
  static const Color primaryDark = Color(0xFF007C8A); // низ градиента шапки
  static const Color gold = Color(0xFFF2B705); // акцент: кнопка «Сообщить»
  static const Color background = Color(0xFFF2F5F7);

  // Цвета статусов.
  static const Color accepted = Color(0xFF2F6FEB);
  static const Color inProgress = Color(0xFFF28C28);
  static const Color fixed = Color(0xFF1E9E5A);
  static const Color overdue = Color(0xFFD93025);

  // Тёмная тема.
  static const Color darkBackground = Color(0xFF0F1517);
  static const Color darkCard = Color(0xFF1A2326);
}

class AppTheme {
  // Шрифты: Unbounded — заголовки, Manrope — основной текст.
  static const String headingFont = 'Unbounded';
  static const String bodyFont = 'Manrope';

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final card = dark ? AppColors.darkCard : Colors.white;
    final background = dark ? AppColors.darkBackground : AppColors.background;

    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xFF3CC4D3) : AppColors.primary,
          secondary: AppColors.gold,
          onSecondary: Colors.black,
          surface: card,
          error: AppColors.overdue,
        );

    final base = ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: bodyFont,
      useMaterial3: true,
    );

    // Заголовки — Unbounded, остальной текст — Manrope.
    TextStyle heading(TextStyle? s) => (s ?? const TextStyle()).copyWith(
      fontFamily: headingFont,
      fontWeight: FontWeight.w600,
    );
    final text = base.textTheme.copyWith(
      headlineLarge: heading(base.textTheme.headlineLarge),
      headlineMedium: heading(base.textTheme.headlineMedium),
      headlineSmall: heading(base.textTheme.headlineSmall),
      titleLarge: heading(base.textTheme.titleLarge),
    );

    return base.copyWith(
      textTheme: text,
      cardTheme: CardThemeData(
        color: card,
        elevation: dark ? 0 : 2,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: dark ? Colors.white : Colors.black87,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: heading(
          null,
        ).copyWith(fontSize: 18, color: dark ? Colors.white : Colors.black87),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.gold,
        foregroundColor: Colors.black,
        shape: CircleBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: AppColors.primary.withValues(alpha: 0.18),
      ),
      badgeTheme: const BadgeThemeData(
        backgroundColor: AppColors.gold,
        textColor: Colors.black,
      ),
    );
  }
}
