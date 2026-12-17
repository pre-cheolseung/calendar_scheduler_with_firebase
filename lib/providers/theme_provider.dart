import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'app_theme_mode';
  static const String _completionBadgeKey = 'show_completion_badge';
  static const String _weekStartMondayKey = 'start_week_on_monday'; 

  ThemeMode _themeMode = ThemeMode.system;
  bool _showCompletionBadge = true;   // Default: On
  bool _startWeekOnMonday = false;   // Default: 일요일 시작 (false)

  ThemeMode get themeMode => _themeMode;
  bool get showCompletionBadge => _showCompletionBadge;
  bool get startWeekOnMonday => _startWeekOnMonday;

  ThemeProvider() {
    _loadThemeMode();
  }

  // 앱 시작 시 저장된 테마 설정 호출
  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themeKey);
    if (saved == 'light') {
      _themeMode = ThemeMode.light;
    } else if (saved == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    _showCompletionBadge = prefs.getBool(_completionBadgeKey) ?? true;
    _startWeekOnMonday = prefs.getBool(_weekStartMondayKey) ?? false;
    notifyListeners();
  }

  // 테마 변경 및 기기 영구 저장
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_themeKey, value);
  }

  // 달성률 배지 On/Off 전환 및 영구 저장
  Future<void> toggleCompletionBadge() async {
    _showCompletionBadge = !_showCompletionBadge;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completionBadgeKey, _showCompletionBadge);
  }

  // 주 시작 요일 (일요일 <-> 월요일) 전환 및 영구 저장
  Future<void> toggleWeekStartDay() async {
    _startWeekOnMonday = !_startWeekOnMonday;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_weekStartMondayKey, _startWeekOnMonday);
  }
}