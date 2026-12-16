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
      primary: primaryColor,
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
    timePickerTheme: _buildTimePickerTheme(isDark: false),
  );

  // 다크 모드 테마 (눈이 편안한 딥 차콜 & 다크 라벤더 톤)
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: darkPrimaryColor,
    scaffoldBackgroundColor: const Color(0xFF121216),
    colorScheme: ColorScheme.fromSeed(
      primary: darkPrimaryColor,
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
    timePickerTheme: _buildTimePickerTheme(isDark: true),
  );

  static TimePickerThemeData _buildTimePickerTheme({required bool isDark}) {
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final unselectedBoxColor = isDark ? darkFieldFillColor : surfaceColor;

    return TimePickerThemeData(
      backgroundColor: isDark ? darkSurfaceColor : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      dayPeriodColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return accentColor.withValues(alpha: 0.22);
        }
        return unselectedBoxColor;
      }),
      dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return accentColor;
        }
        return mutedTextColor;
      }),
      dayPeriodBorderSide: BorderSide(
        color: accentColor.withValues(alpha: 0.35),
        width: 1.0,
      ),
      hourMinuteColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return accentColor.withValues(alpha: 0.22);
        }
        return unselectedBoxColor;
      }),
      hourMinuteTextColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return accentColor;
        }
        return isDark ? Colors.white.withValues(alpha: 0.9) : Colors.black87;
      }),
      dialHandColor: accentColor,
      dialBackgroundColor: isDark ? darkSurfaceColor : textFieldFillColor,
      dialTextColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return isDark ? const Color(0xFF121216) : Colors.white;
        }
        return isDark ? Colors.white70 : Colors.black87;
      }),
      entryModeIconColor: mutedTextColor,
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: mutedTextColor),
    );
  }
}