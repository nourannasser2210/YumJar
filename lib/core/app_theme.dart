import 'package:flutter/material.dart';
import 'app_colors.dart';

abstract final class AppTheme {
  static final dark = ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.dark,
      primary: AppColors.pistachio,
      secondary: AppColors.peach,
      surface: const Color(0xff1c2b24),
      onSurface: const Color(0xfff5f7f3),
    ),
    scaffoldBackgroundColor: const Color(0xff121c18),
    appBarTheme: const AppBarTheme(backgroundColor: Color(0xff121c18)),
    cardTheme: theme.cardTheme.copyWith(color: const Color(0xff24382e)),
    navigationBarTheme: const NavigationBarThemeData(
      height: 70,
      indicatorColor: Color(0xffffdfcc),
    ),
    inputDecorationTheme: theme.inputDecorationTheme.copyWith(
      fillColor: Colors.white10,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.white38),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.6),
      titleMedium: TextStyle(fontWeight: FontWeight.bold),
    ),
  );
  static final theme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      primary: AppColors.forest,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
    ),
    scaffoldBackgroundColor: AppColors.cream,
    fontFamily: 'Poppins',
    fontFamilyFallback: const ['Roboto', 'Arial'],
    textTheme: const TextTheme(
      headlineSmall: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.6),
      titleMedium: TextStyle(fontWeight: FontWeight.bold),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white60,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.black26),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.white,
      indicatorColor: Color(0xffffdfcc),
      height: 70,
    ),
  );
}
