import 'package:flutter/material.dart';

ThemeData buildTheme() {
  const navy = Color(0xFF0E3A5D);
  final scheme = ColorScheme.fromSeed(
    seedColor: navy,
    primary: navy,
    secondary: const Color(0xFFD97706),
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF4F7FA),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: scheme.secondaryContainer,
    ),
  );
}
