import 'package:flutter/material.dart';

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

// Color -> 6자리 16진수 문자열 (Firebase Firestore에는 색상 객체 자체를 저장할 수 없으므로 16진수 문자열 '8B5CF6' 형태로 저장)
String colorToHex(Color color) {
  return color.toARGB32().toRadixString(16).substring(2).toUpperCase();
}

// 16진수 문자열 -> Color 변환 (값이 없거나 잘못된 경우 기본 퍼플 반환)
Color hexToColor(String? hex) {
  if (hex == null || hex.isEmpty) return primaryColor;
  final cleaned = hex.replaceAll('#', '');
  final value = int.tryParse('FF$cleaned', radix: 16);
  return value != null ? Color(value) : primaryColor;
}