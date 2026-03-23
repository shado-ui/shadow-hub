import 'package:flutter/material.dart';

class AppTheme {
  static Color background = Color(0xFF212121);
  static Color surface = Color(0xFF2F2F2F);
  static Color surfaceAlt = Color(0xFF3A3A3A);
  static Color sidebar = Color(0xFF171717);
  static Color textPrimary = Color(0xFFECECEC);
  static Color textSecondary = Color(0xFF9A9A9A);
  static Color accent = Color(0xFF10A37F);
  static Color accentGlow = Color(0x3310A37F);
  static Color border = Color(0xFF3E3E3E);
  static Color online = Color(0xFF10A37F);
  static Color offline = Color(0xFF6B7280);
  static Color auto_ = Color(0xFFFFA500);

  static Color customAccent = Color(0xFFE50914);
  static String currentTheme = 'Dark';
  static late ThemeData themeData;

  static const List<String> availableThemes = [
    'Dark',
    'Light',
    'Midnight',
    'Ocean',
    'Sunset',
    'Cyberpunk',
  ];

  static void setTheme(String themeName) {
    currentTheme = themeName;
    switch (themeName) {
      case 'Light':
        background = Color(0xFFFFFFFF);
        surface = Color(0xFFF7F7F8);
        surfaceAlt = Color(0xFFEFEFF1);
        sidebar = Color(0xFFF7F7F8);
        textPrimary = Color(0xFF1A1A1A);
        textSecondary = Color(0xFF6B6B6B);
        accent = Color(0xFF10A37F);
        accentGlow = Color(0x2210A37F);
        border = Color(0xFFE5E5E5);
        online = Color(0xFF10A37F);
        auto_ = Color(0xFFF59E0B);
        themeData = _buildTheme(Brightness.light);
        break;
      case 'Midnight':
        background = Color(0xFF0D1117);
        surface = Color(0xFF161B22);
        surfaceAlt = Color(0xFF21262D);
        sidebar = Color(0xFF010409);
        textPrimary = Color(0xFFC9D1D9);
        textSecondary = Color(0xFF8B949E);
        accent = Color(0xFF58A6FF);
        accentGlow = Color(0x3358A6FF);
        border = Color(0xFF30363D);
        online = Color(0xFF3FB950);
        auto_ = Color(0xFFD29922);
        themeData = _buildTheme(Brightness.dark);
        break;
      case 'Ocean':
        background = Color(0xFF0F172A);
        surface = Color(0xFF1E293B);
        surfaceAlt = Color(0xFF334155);
        sidebar = Color(0xFF0B1120);
        textPrimary = Color(0xFFF1F5F9);
        textSecondary = Color(0xFF94A3B8);
        accent = Color(0xFF38BDF8);
        accentGlow = Color(0x3338BDF8);
        border = Color(0xFF334155);
        online = Color(0xFF34D399);
        auto_ = Color(0xFFFBBF24);
        themeData = _buildTheme(Brightness.dark);
        break;
      case 'Sunset':
        background = Color(0xFF1C1017);
        surface = Color(0xFF2A1B22);
        surfaceAlt = Color(0xFF3D2830);
        sidebar = Color(0xFF140B10);
        textPrimary = Color(0xFFF5E6EC);
        textSecondary = Color(0xFFB89AA5);
        accent = Color(0xFFFF6B6B);
        accentGlow = Color(0x33FF6B6B);
        border = Color(0xFF4A3038);
        online = Color(0xFF4ADE80);
        auto_ = Color(0xFFFBBF24);
        themeData = _buildTheme(Brightness.dark);
        break;
      case 'Cyberpunk':
        background = Color(0xFF0A0A0F);
        surface = Color(0xFF14141F);
        surfaceAlt = Color(0xFF1E1E2E);
        sidebar = Color(0xFF06060A);
        textPrimary = Color(0xFFE0E0FF);
        textSecondary = Color(0xFF9090B0);
        accent = Color(0xFFBB86FC);
        accentGlow = Color(0x33BB86FC);
        border = Color(0xFF2A2A3E);
        online = Color(0xFF4ADE80);
        auto_ = Color(0xFFE879F9);
        themeData = _buildTheme(Brightness.dark);
        break;
      default: // Dark (ChatGPT style)
        background = Color(0xFF212121);
        surface = Color(0xFF2F2F2F);
        surfaceAlt = Color(0xFF3A3A3A);
        sidebar = Color(0xFF171717);
        textPrimary = Color(0xFFECECEC);
        textSecondary = Color(0xFF9A9A9A);
        accent = Color(0xFF10A37F);
        accentGlow = Color(0x3310A37F);
        border = Color(0xFF3E3E3E);
        online = Color(0xFF10A37F);
        auto_ = Color(0xFFFFA500);
        themeData = _buildTheme(Brightness.dark);
        break;
    }
  }

  static ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        brightness: brightness,
        seedColor: accent,
        surface: surface,
      ),
      fontFamily: 'Segoe UI',
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogTheme(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardTheme(
        color: surface,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        hintStyle: TextStyle(color: textSecondary),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(border),
        thickness: WidgetStateProperty.all(4),
      ),
    );
  }
}
