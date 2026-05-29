// lib/utils/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  // Couleurs principales
  static const Color primary     = Color(0xFF1565C0); // Bleu foncé
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color accent      = Color(0xFF00ACC1); // Cyan
  static const Color background  = Color(0xFFF0F4FF); // Bleu très clair

  // Couleurs d'état (Restaurées pour corriger les erreurs dans les écrans)
  static const Color success     = Color(0xFF43A047); // Vert
  static const Color warning     = Color(0xFFFB8C00); // Orange
  static const Color danger      = Color(0xFFE53935); // Rouge
  static const Color locked      = Color(0xFFE53935);
  static const Color unlocked    = Color(0xFF43A047);

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          secondary: accent,
        ),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        // Utilisation de CardThemeData pour Material 3
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 1,
          margin: EdgeInsets.all(8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
        ),
      );
}

class AppRoutes {
  static const String splash     = '/';
  static const String register   = '/register';
  static const String login      = '/login';
  static const String dashboard  = '/dashboard';
  static const String settings   = '/settings';
  static const String lockOverlay = '/lock-overlay';
}
