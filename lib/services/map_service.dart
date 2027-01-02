import 'package:flutter/material.dart';

import 'package:calendar_scheduler/l10n/app_localizations.dart';

import 'package:shared_preferences/shared_preferences.dart';

enum PreferredMapApp {
  naver,
  kakao,
  google,
}

class MapService {
  MapService._();
  static final MapService instance = MapService._();

  static const String _prefKey = 'preferred_map_app';

  // 저장된 기본 지도 앱 조회 (미설정 시 null 반환)
  Future<PreferredMapApp?> getPreferredMap() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_prefKey);
    if (value == null) return null;

    return PreferredMapApp.values.cast<PreferredMapApp?>().firstWhere(
          (e) => e?.name == value,
          orElse: () => null,
        );
  }

  // 기본 지도 앱 저장 (null 전달 시 '매번 선택'으로 초기화)
  Future<void> setPreferredMap(PreferredMapApp? app) async {
    final prefs = await SharedPreferences.getInstance();
    if (app == null) {
      await prefs.remove(_prefKey);
    } else {
      await prefs.setString(_prefKey, app.name);
    }
  }

  // 지도 앱별 표시 이름
  String getDisplayName(AppLocalizations l10n, PreferredMapApp? app) {
    return switch (app) {
      PreferredMapApp.naver => l10n.mapNaver,
      PreferredMapApp.kakao => l10n.mapKakao,
      PreferredMapApp.google => l10n.mapGoogle,
      null => l10n.mapAskEveryTime,
    };
  }

  // 지도 앱별 브랜드 포인트 컬러
  Color getBrandColor(PreferredMapApp app) {
    return switch (app) {
      PreferredMapApp.naver => const Color(0xFF03C75A),
      PreferredMapApp.kakao => const Color(0xFFFEE500),
      PreferredMapApp.google => const Color(0xFF4285F4),
    };
  }

  // 지도 앱별 검색 URI 생성
  Uri buildMapUri(PreferredMapApp app, String query) {
    return switch (app) {
      PreferredMapApp.naver => Uri(
          scheme: 'https',
          host: ['m', 'map', 'naver', 'com'].join('.'),
          path: '/search2/search.naver',
          queryParameters: {'query': query},
        ),
      PreferredMapApp.kakao => Uri(
          scheme: 'https',
          host: ['m', 'map', 'kakao', 'com'].join('.'),
          path: '/actions/searchView',
          queryParameters: {'q': query},
        ),
      PreferredMapApp.google => Uri(
          scheme: 'https',
          host: ['www', 'google', 'com'].join('.'),
          path: '/maps/search/',
          queryParameters: {'api': '1', 'query': query},
        ),
    };
  }
}