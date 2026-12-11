import 'package:flutter/material.dart';

import 'package:calendar_scheduler/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository authRepository;   // API 요청 로직을 담은 클래스
  final FlutterSecureStorage storage = const FlutterSecureStorage();   // 보안 저장소

  static const _savedEmailKey = 'SAVED_EMAIL';   // 이메일 저장용 키
  static const _autoLoginKey = 'AUTO_LOGIN';   // 자동 로그인 여부용 키

  // 생성자 (로그인 전이므로 초기 일정 조회 호출 제외)
  AuthProvider({
    required this.authRepository,
  });

  String? userEmail;   // 현재 로그인된 사용자 이메일 (필요 시 화면 표시용)

  // 현재 로그인된 사용자가 구글 계정인지 확인
  bool get isGoogleUser =>
      authRepository.currentUser?.providerData
          .any((info) => info.providerId == 'google.com') ??
      false;

  // 앱 시작 시 자동 로그인 확인
  Future<bool> autoLogin() async {
    final isAutoLogin = await storage.read(key: _autoLoginKey);
    final currentUser = authRepository.currentUser;

    // 자동 로그인 체크가 켜져 있고 Firebase 세션이 살아 있는 경우
    if (isAutoLogin == 'true' && currentUser != null) {
      userEmail = currentUser.email;

      notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
      return true;
    }

    // 자동 로그인을 껐던 상태라면 기존 Firebase 세션 정리
    if (currentUser != null) {
      await authRepository.signOut();
    }
    return false;
  }

  // 이메일 로그인
  Future<void> login({
    required String email,
    required String password,
    bool rememberEmail = true,
    bool isAutoLogin = true,
  }) async {
    final user = await authRepository.loginWithEmail(
      email: email,
      password: password,
    );

    await _onLoginSuccess(
      user: user,
      rememberEmail: rememberEmail,
      isAutoLogin: isAutoLogin,
    );
  }

  // 비밀번호 재설정 이메일 발송
  Future<void> sendPasswordResetEmail(String email) async {
    await authRepository.sendPasswordResetEmail(email);
  }

  // 이메일 회원가입
  Future<void> register({
    required String email,
    required String password,
    bool rememberEmail = true,
    bool isAutoLogin = true,
  }) async {
    final user = await authRepository.registerWithEmail(
      email: email,
      password: password,
    );

    await _onLoginSuccess(
      user: user,
      rememberEmail: rememberEmail,
      isAutoLogin: isAutoLogin,
    );
  }

  // 구글 소셜 로그인 (취소 시 false, 성공 시 true 반환)
  Future<bool> loginWithGoogle({
    bool isAutoLogin = true,
  }) async {
    final user = await authRepository.signInWithGoogle();
    if (user == null) return false;   // 사용자가 창을 닫아 취소한 경우

    await _onLoginSuccess(
      user: user,
      rememberEmail: false,   // 소셜 로그인은 이메일 입력칸에 덮어쓰지 않음 (이메일 저장 체크 상태 사용하지 않음)
      isAutoLogin: isAutoLogin,
    );
    return true;
  }

  // 공통 로그인 후처리 (이메일 저장 및 자동 로그인 설정 기록)
  Future<void> _onLoginSuccess({
    required User? user,
    required bool rememberEmail,
    required bool isAutoLogin,
  }) async {
    userEmail = user?.email;

    if (rememberEmail && userEmail != null) {
      await storage.write(key: _savedEmailKey, value: userEmail);
    } else if (!rememberEmail) {
      await storage.delete(key: _savedEmailKey);
    }

    await storage.write(key: _autoLoginKey, value: isAutoLogin.toString());
    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 로그아웃
  Future<void> logout() async {
    await authRepository.signOut();

    userEmail = null;
    await storage.delete(key: _autoLoginKey);

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 저장된 이메일 호출 (AuthScreen에서 사용)
  Future<String?> getSavedEmail() async {
    return await storage.read(key: _savedEmailKey);
  }

  // 회원탈퇴 실행 및 기기 저장 정보(이메일 및 자동로그인) 초기화
  Future<void> deleteAccount({String? password}) async {
    await authRepository.deleteAccount(password: password);

    userEmail = null;
    await storage.delete(key: _savedEmailKey);
    await storage.delete(key: _autoLoginKey);

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }
}