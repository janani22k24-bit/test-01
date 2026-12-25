import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryGreen = Color(0xFF21865B);
  static const Color honeyYellow = Color(0xFFF4C542);
  static const Color warmBackground = Color(0xFFF8FAF6);
  static const Color darkBackground = Color(0xFF121A16);
  static const Color darkSurface = Color(0xFF1B2620);

  static ThemeData light({Color seedColor = primaryGreen}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      secondary: honeyYellow,
      brightness: Brightness.light,
      surface: warmBackground,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: warmBackground,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: warmBackground,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
    );
  }

  static ThemeData dark({Color seedColor = primaryGreen}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      secondary: honeyYellow,
      brightness: Brightness.dark,
      surface: darkSurface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: darkBackground,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.3)),
        ),
      ),
    );
  }
}
