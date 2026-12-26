import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLockAuthResult {
  success,   // 인증 성공
  canceled,   // 사용자가 창을 닫거나 취소
  notAvailable,   // 기기에 지문, Face ID, PIN/패턴 미등록
}

class AppLockService {
  AppLockService._();
  static final AppLockService instance = AppLockService._();

  static const String _lockEnabledKey = 'app_lock_enabled';
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_lockEnabledKey) ?? false;
  }

  Future<void> setLockEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lockEnabledKey, enabled);
  }

  // 기기에 생체인증 또는 화면 잠금(PIN/패턴/비밀번호)이 현재 설정되어 있는지 확인
  Future<bool> hasDeviceSecurity() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  // 생체인증(지문 및 Face ID) 우선 시도 + 기기 PIN/패턴 폴백 허용
  Future<AppLockAuthResult> authenticate(
    String localizedReason, {
    String signInTitle = '본인 인증',
    String cancelButton = '취소',
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
        authMessages: <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: signInTitle,
            signInHint: '',   // Verify identity 숨김
            cancelButton: cancelButton,
          ),
        ],
      );
      return ok ? AppLockAuthResult.success : AppLockAuthResult.canceled;
    } on LocalAuthException catch (e) {
      if (e.code == LocalAuthExceptionCode.noCredentialsSet ||
          e.code == LocalAuthExceptionCode.noBiometricsEnrolled ||
          e.code == LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable) {
        return AppLockAuthResult.notAvailable;
      }
      return AppLockAuthResult.canceled;
    } catch (_) {
      return AppLockAuthResult.notAvailable;
    }
  }
}