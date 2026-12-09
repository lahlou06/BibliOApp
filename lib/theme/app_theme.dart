import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF0F172A);
  static const Color secondary = Color(0xFFD4AF37);
  static const Color background = Color(0xFF080F1E);
  static const Color surface = Color(0xFF1E293B);
  static const Color textColor = Color(0xFFF8FAFC);

  static const Color woodLight = Color(0xFFB88752);
  static const Color woodDark = Color(0xFF50321D);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF080F1E),
      Color(0xFF1E293B),
      Color(0xFF0F172A),
    ],
  );

  static const LinearGradient woodGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      woodLight,
      Color(0xFF85572F),
      woodDark,
    ],
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [
      Color(0xFFF5D98B),
      Color(0xFFD4AF37),
      Color(0xFF997526),
    ],
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,

    colorScheme: const ColorScheme.dark(
      primary: secondary,
      secondary: secondary,
      surface: surface,
      onPrimary: primary,
      onSurface: textColor,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: secondary,
      elevation: 0,
      centerTitle: false,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: secondary,
        foregroundColor: primary,
        minimumSize: const Size(120, 52),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      prefixIconColor: secondary,
      labelStyle: const TextStyle(color: textColor),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFF334155),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: secondary,
          width: 2,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
    ),

    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: secondary,
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: TextStyle(color: textColor),
      bodyMedium: TextStyle(color: textColor),
    ),
  );
}