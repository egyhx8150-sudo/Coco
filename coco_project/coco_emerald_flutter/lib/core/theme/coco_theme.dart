import 'package:flutter/material.dart';

class CocoPalette {
  CocoPalette._();

  static const Color background = Color(0xFF09090B);
  static const Color surface = Color(0xFF111312);
  static const Color surfaceElevated = Color(0xFF161918);
  static const Color border = Color(0xFF222825);
  static const Color textPrimary = Color(0xFFF4F6F5);
  static const Color textSecondary = Color(0xFFA3ACA7);
  static const Color emeraldPrimary = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF059669);
  static const Color emeraldLight = Color(0xFF34D399);
  static const Color emeraldSoft = Color(0xFF064E3B);
  static const Color error = Color(0xFFF87171);
  static const Color success = Color(0xFF34D399);
}

class CocoTheme {
  CocoTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: CocoPalette.background,
      colorScheme: const ColorScheme.dark(
        primary: CocoPalette.emeraldPrimary,
        onPrimary: Color(0xFF032218),
        secondary: CocoPalette.emeraldLight,
        onSecondary: Color(0xFF032218),
        surface: CocoPalette.surface,
        onSurface: CocoPalette.textPrimary,
        error: CocoPalette.error,
        onError: Color(0xFF2A0909),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: CocoPalette.emeraldLight,
        ),
      ),
    );
  }
}
