import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppColors {
  // Dark theme
  static const darkBg = Color(0xFF0D0D14);
  static const darkSurface = Color(0xFF15151F);
  static const darkCard = Color(0xFF1C1C2A);
  static const darkElevated = Color(0xFF222233);

  static const accentPrimary = Color(0xFF6C63FF);   // violet
  static const accentSecondary = Color(0xFF00D2FF); // cyan
  static const accentGreen = Color(0xFF00E5A0);
  static const accentOrange = Color(0xFFFF7B54);
  static const accentRed = Color(0xFFFF4D6A);

  static const textPrimary = Color(0xFFF0F0FF);
  static const textSecondary = Color(0xFF9898B0);
  static const textTertiary = Color(0xFF55556A);

  // Light theme
  static const lightBg = Color(0xFFF5F5FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFEEEEF5);
  static const lightElevated = Color(0xFFE4E4EF);

  static const lightTextPrimary = Color(0xFF0D0D1A);
  static const lightTextSecondary = Color(0xFF555570);
}

class ThemeProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeProvider(this._prefs) {
    final saved = _prefs.getString('theme_mode');
    if (saved == 'light') _themeMode = ThemeMode.light;
    if (saved == 'system') _themeMode = ThemeMode.system;
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setString('theme_mode', _themeMode.name);
    notifyListeners();
  }

  ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accentPrimary,
          secondary: AppColors.accentSecondary,
          surface: AppColors.darkSurface,
          error: AppColors.accentRed,
        ),
        fontFamily: 'Outfit',
        useMaterial3: true,
      );

  ThemeData get lightTheme => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.lightBg,
        colorScheme: const ColorScheme.light(
          primary: AppColors.accentPrimary,
          secondary: AppColors.accentSecondary,
          surface: AppColors.lightSurface,
          error: AppColors.accentRed,
        ),
        fontFamily: 'Outfit',
        useMaterial3: true,
      );
}
