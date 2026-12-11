import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:calendar_scheduler/firebase_options.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HolidayService extends ChangeNotifier {
  HolidayService._();
  static final HolidayService instance = HolidayService._();

  // 언어별 캐시 키 및 동기화 시각 키 분리
  String get _cacheKey => 'cached_kr_holidays_${_langCode}_v1';
  String get _lastSyncKey => 'cached_kr_holidays_last_sync_${_langCode}_v1';

  // 언어에 따라 한국어('ko.') 또는 영어('en.') Google 공휴일 캘린더 ID 자동 선택
  // String get _calendarId => '$_langCode.south_korea#holiday@group.v.calendar.google.com';
  // 언어에 따라 한국어('ko.south_korea') 또는 영어('en.south_korea.official') 공식 캘린더 ID 선택
  String get _calendarId => _langCode == 'ko'
      ? 'ko.south_korea#holiday@group.v.calendar.google.com'
      : 'en.south_korea.official#holiday@group.v.calendar.google.com';

  String _langCode = 'ko';
  // 'YYYY-MM-DD' -> 공휴일 이름 맵
  Map<String, String> _holidays = {};

  // 앱 시작 시 호출: 저장된 언어(또는 기기 언어)를 확인 후 캐시 로드 및 백그라운드에서 최신 공휴일 및 임시공휴일 동기화
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // 구버전(v1, v2, ...) 낡은 캐시 키가 남아있다면 자동으로 정리
    // await prefs.remove('cached_kr_holidays_v1');
    // await prefs.remove('cached_kr_holidays_last_sync_v1');

    final savedCode = prefs.getString('app_locale_code');
    if (savedCode == 'en' || savedCode == 'ko') {
      _langCode = savedCode!;
    } else {
      _langCode =
          PlatformDispatcher.instance.locale.languageCode == 'ko' ? 'ko' : 'en';
    }

    await _loadFromCache();
    syncHolidays();   // 네트워크 응답을 기다리지 않고 백그라운드에서 최신화
  }

  // 앱 내 언어 전환 시 호출: 해당 언어 캐시를 즉시 불러오고 필요 시 API 동기화
  Future<void> updateLocale(String languageCode) async {
    final normalized = languageCode == 'ko' ? 'ko' : 'en';
    if (_langCode == normalized && _holidays.isNotEmpty) return;

    _langCode = normalized;
    _holidays = {};
    notifyListeners();

    await _loadFromCache();
    await syncHolidays(force: _holidays.isEmpty);
  }

  // 해당 날짜가 공휴일이면 이름 반환, 아니면 null
  String? getHolidayName(DateTime date) {
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return _holidays[key];
  }

  Future<void> _loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _holidays = decoded.map((k, v) => MapEntry(k, v.toString()));
        notifyListeners();
      } catch (_) {}
    }
  }

  // Google 공개 공휴일 캘린더 API에서 올해 전후 3년 치 공휴일 및 임시공휴일 조회
  Future<void> syncHolidays({bool force = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastSyncMs = prefs.getInt(_lastSyncKey) ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      // 캐시가 이미 있고 마지막 동기화로부터 24시간이 지나지 않았으면 불필요한 API 호출 생략
      if (!force &&
          _holidays.isNotEmpty &&
          (nowMs - lastSyncMs) < const Duration(hours: 24).inMilliseconds) {
        return;
      }

      final apiKey = DefaultFirebaseOptions.currentPlatform.apiKey;
      final now = DateTime.now();
      final timeMin = DateTime.utc(now.year - 1, 1, 1).toIso8601String();
      final timeMax = DateTime.utc(now.year + 1, 12, 31).toIso8601String();

      // syncHolidays() 내부의 API 호출 URL 수정
      final encodedId = Uri.encodeComponent(_calendarId);
      final baseUrl = 'https://www.googleapis.com/calendar/v3/calendars/';
      final uri = Uri.parse(
        '$baseUrl$encodedId/events'
        '?key=$apiKey'
        // '&hl=$_langCode'
        '&timeMin=$timeMin'
        '&timeMax=$timeMax'
        '&singleEvents=true'
        '&maxResults=250',
      );

      final response = await http.get(
        uri,
        headers: {
          'X-Android-Package': 'com.example.calendar_scheduler',
          'X-Ios-Bundle-Identifier': 'com.example.calendarScheduler',
        },
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final items = (data['items'] as List<dynamic>?) ?? [];

        final updated = <String, String>{};
        for (final item in items) {
          final map = item as Map<String, dynamic>;
          final summary = map['summary'] as String?;
          final description = (map['description'] as String?) ?? '';
          final start = map['start'] as Map<String, dynamic>?;
          final dateStr = start?['date'] as String?;   // 'YYYY-MM-DD' 형식

          // 'Public holiday' 또는 '공휴일'만 필터링 (크리스마스이브, 12월 31일 등 일반 기념일 제외)
          final isPublicHoliday = description.contains('Public holiday') || description.contains('공휴일');

          if (isPublicHoliday && summary != null && dateStr != null && dateStr.length >= 10) {
            final key = dateStr.substring(0, 10);
            updated[key] = summary;
          }
        }

        if (updated.isNotEmpty) {
          _holidays = updated;
          await prefs.setString(_cacheKey, jsonEncode(_holidays));
          await prefs.setInt(_lastSyncKey, nowMs);
          notifyListeners();
        }
      } else {
        // debugPrint('Holiday API Error (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      // debugPrint('Holiday sync skipped: $e');
    }
  }
}