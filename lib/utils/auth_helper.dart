import 'package:calendar_scheduler/l10n/app_localizations.dart';

// 로그인 및 회원가입 화면에서 공통으로 사용하는 인증 유효성 검증 및 에러 매핑 헬퍼
class AuthHelper {
  AuthHelper._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  // 이메일 형식 검증 (앞뒤 공백 제거 후 검사)
  static bool isValidEmail(String value) {
    return _emailRegex.hasMatch(value.trim());
  }

  // FirebaseAuthException 에러 코드를 현재 언어(AppLocalizations) 메시지로 변환
  static String mapFirebaseError(
    AppLocalizations l10n,
    String code, {
    bool isSignUp = false,
  }) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return l10n.authInvalidCredential;
      case 'wrong-password':
        return l10n.incorrectPassword;
      case 'email-already-in-use':
        return l10n.authEmailInUse;
      case 'weak-password':
        return l10n.authWeakPassword;
      case 'invalid-email':
        return l10n.authInvalidEmail;
      default:
        return isSignUp
            ? l10n.signUpFailedWithCode(code)
            : l10n.authFailedWithCode(code);
    }
  }
}