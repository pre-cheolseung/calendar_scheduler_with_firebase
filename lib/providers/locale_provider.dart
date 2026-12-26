import 'package:flutter/material.dart';

import 'package:calendar_scheduler/services/holiday_service.dart';
import 'package:calendar_scheduler/services/home_widget_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

// 앱 언어 상태를 관리하고 기기에 영구 저장하는 Provider
class LocaleProvider extends ChangeNotifier {
  static const String _prefKey = 'app_locale_code';

  Locale? _locale;   // null이면 기기 시스템 언어 자동 감지
  Locale? get locale => _locale;

  LocaleProvider() {
    _loadSavedLocale();
  }

  // 저장된 언어 설정 호출
  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_prefKey);
    if (savedCode != null && (savedCode == 'en' || savedCode == 'ko')) {
      _locale = Locale(savedCode);
      HomeWidgetService.instance.setLocale(_locale);
      notifyListeners();
      await HolidayService.instance.updateLocale(savedCode);   // 초기 로드 시에도 동기화
      await HomeWidgetService.instance.refreshWithCurrentLocale();
    }
  }

  // 언어 변경 및 영구 저장
  Future<void> setLocale(Locale newLocale) async {
    if (_locale == newLocale) return;
    _locale = newLocale;
    HomeWidgetService.instance.setLocale(newLocale);
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, newLocale.languageCode);
    await HolidayService.instance.updateLocale(newLocale.languageCode);
    await HomeWidgetService.instance.refreshWithCurrentLocale();
  }

  // 현재 한국어 모드인지 판별 (수동 선택 우선, 미선택 시 기기 언어 기준)
  bool isKorean(BuildContext context) {
    if (_locale != null) {
      return _locale!.languageCode == 'ko';
    }
    return Localizations.localeOf(context).languageCode == 'ko';
  }
}