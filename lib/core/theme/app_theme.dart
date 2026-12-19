import 'package:flutter/material.dart';

/// 马卡龙低饱和度护眼配色与儿童友好主题规范
class AppTheme {
  AppTheme._();

  // 核心配色（樱花粉 + 奶油白 + 薄荷绿 + 鹅黄 + 淡紫）
  static const Color creamBackground = Color(0xFFFFFAF5);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color skyePink = Color(0xFFFF85B3);
  static const Color skyePinkSoft = Color(0xFFFFE6F0);
  static const Color skyePinkDark = Color(0xFFE0578A);
  static const Color mintGreen = Color(0xFF6DD5B4);
  static const Color mintGreenSoft = Color(0xFFE6FAF3);
  static const Color butterYellow = Color(0xFFFFD166);
  static const Color butterYellowSoft = Color(0xFFFFF6DC);
  static const Color lavender = Color(0xFFA68DF7);
  static const Color lavenderSoft = Color(0xFFF1ECFF);
  static const Color skyBlue = Color(0xFF6EC1FF);
  static const Color skyBlueSoft = Color(0xFFE8F5FF);
  static const Color warmText = Color(0xFF3E3442);
  static const Color softText = Color(0xFF7B6F82);
  static const Color gentleOrange = Color(0xFFFFA56B);

  static ThemeData buildLightTheme() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: creamBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: skyePink,
        primary: skyePink,
        secondary: mintGreen,
        tertiary: lavender,
        surface: cardSurface,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 44,
          fontWeight: FontWeight.w800,
          color: warmText,
          letterSpacing: 1.2,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: warmText,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: warmText,
        ),
        titleMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: warmText,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: warmText,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: softText,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 3,
        shadowColor: skyePink.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
