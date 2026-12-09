import 'package:flutter/material.dart';

//********** 라이트 모드 포인트 컬러 **********//
const primaryColor = Color(0xFF8B62D6);   // 메인 컬러 : 로고 상단 라벤더와 어우러지는 메인 퍼플
const secondaryColor = Color(0xFF5E35B1);   // 서브 컬러 : 포커스 및 메인 버튼용 딥 바이올렛
const errorColor = Color(0xFFFF3B30);   // 에러 색상 : iOS 표준 시스템 레드

// 서브 컬러 : 퍼플과 자연스럽게 어우러지는 웜 그레이 톤
const subTextColor = Color(0xFF6B6475);   // 차분한 다크 웜 그레이 (본문, 아이콘용)
const surfaceColor = Color(0xFFF3F0F7);   // 아주 연한 라벤더 그레이 (배경, 카드용)
const textFieldFillColor = Color(0xFFE7E2EE);   // 입력창 배경용 웜 그레이

// 일정 카테고리 태그 색상 5종 (퍼플, 블루, 민트, 코랄, 앰버)
const List<Color> scheduleTagColors = [
  primaryColor,          // 기본 퍼플
  Color(0xFF3B82F6),     // 블루 (업무 및 공부)
  Color(0xFF10B981),     // 민트 (개인 및 운동)
  Color(0xFFF43F5E),     // 코랄 (중요 및 기념일)
  Color(0xFFF59E0B),     // 앰버 (약속 및 기타)
];

// 구글 캘린더 일정 전용 포인트 컬러
const Color googleEventColor = Color(0xFF64748B);   // 소프트 차콜 그레이

//********** 다크 모드 파스텔(소프트) 톤 포인트 컬러 ***********//
const darkPrimaryColor = Color(0xFFB39DDB);   // 소프트 라벤더 퍼플

const darkSubTextColor = Color(0xFFA09AA8);   // 부드러운 라이트 웜 그레이
const darkSurfaceColor = Color(0xFF22222A);   // 눈이 편안한 다크 차콜 카드색
const darkFieldFillColor = Color(0xFF2A2A34);   // 다크 입력창 배경색

// 일정 카테고리 태그 색상 5종
const List<Color> darkScheduleTagColors = [
  darkPrimaryColor,   // 소프트 라벤더 (기본)
  Color(0xFF93C5FD),   // 소프트 스카이 블루 (업무/공부)
  Color(0xFF6EE7B7),   // 소프트 민트 (개인/운동)
  Color(0xFFFDA4AF),   // 소프트 로즈 코랄 (중요/기념일)
  Color(0xFFFCD34D),   // 소프트 웜 앰버 (약속/기타)
];

// 구글 캘린더 일정 전용 포인트 컬러
const Color darkGoogleEventColor = Color(0xFF94A3B8);   // 소프트 슬레이트 그레이

// Color -> 6자리 16진수 문자열 (Firebase Firestore에는 색상 객체 자체를 저장할 수 없으므로 16진수 문자열 '8B5CF6' 형태로 저장)
String colorToHex(Color color) {
  return color.toARGB32().toRadixString(16).substring(2).toUpperCase();
}

// 6자리 16진수 문자열 -> Color (isDark: true일 때 파스텔 톤으로 자동 매핑)
Color hexToColor(String? hex, {bool isDark = false}) {
  final palette = isDark ? darkScheduleTagColors : scheduleTagColors;
  if (hex == null || hex.isEmpty) return palette[0];

  final cleaned = hex.replaceAll('#', '').toUpperCase();

  // 기존 5종 태그 색상과 일치하면 현재 테마(라이트 및 다크)에 맞는 팔레트 색상 반환
  for (int i = 0; i < scheduleTagColors.length; i++) {
    if (colorToHex(scheduleTagColors[i]) == cleaned) {
      return palette[i];
    }
  }

  final value = int.tryParse('FF$cleaned', radix: 16);
  return value != null ? Color(value) : palette[0];
}