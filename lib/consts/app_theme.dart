import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

class AppTheme {
  // 라이트 모드 테마
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      surface: Colors.white,
    ),
    cardColor: Colors.white,
    dividerColor: Colors.grey.shade200,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 0,
    ),
  );

  // 다크 모드 테마 (눈이 편안한 딥 차콜 & 다크 라벤더 톤)
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: darkPrimaryColor,
    scaffoldBackgroundColor: const Color(0xFF121216),
    colorScheme: ColorScheme.fromSeed(
      seedColor: darkPrimaryColor,
      brightness: Brightness.dark,
      surface: const Color(0xFF1E1E24),
    ),
    cardColor: const Color(0xFF1E1E24),
    dividerColor: const Color(0xFF2C2C35),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF121216),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );
}