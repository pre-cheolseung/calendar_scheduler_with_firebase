import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/auth_provider.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/screens/home_screen.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/login_text_field.dart';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();   // 비밀번호 수정 시 동기화용

  // 검증 규칙 헬퍼 3개
  bool _isValidEmail(String value) =>
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
          .hasMatch(value.trim());
  bool _isValidPassword(String value) =>
      value.trim().isNotEmpty && value.length >= 6 && value.length <= 12;
  bool _isValidConfirm(String value) =>
      value.trim().isNotEmpty && value == _passwordController.text;

  String email = '';
  String password = '';
  bool _isLoading = false;   // 로딩 상태 (Default: 꺼짐)

  // 실시간 통과 여부 상태
  bool _isEmailValid = false;
  bool _isPasswordValid = false;
  bool _isConfirmValid = false;


  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final provider = context.read<ScheduleProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,   // 라이트 -> 흰색, 다크 -> 딥차콜
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,   // 라이트 -> 흰색, 다크 -> 딥차콜
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: isDark ? Colors.white.withValues(alpha: 0.9) : Colors.black87,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      // 레이아웃 오버플로우 에러 방지
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              // 깔끔한 디자인을 위한 패딩
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 16.0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 32.0,
                ),
                child: Form(
                  key: formKey,
                  // 타이핑하는 즉시 실시간 유효성 검사 및 빨간 테두리 자동 해제
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,   // 세로로 중앙 배치
                    crossAxisAlignment: CrossAxisAlignment.stretch,   // 가로는 최대한의 크기로 확장
                    children: [
                      // 로고를 화면 너비의 42% 만큼의 크기로 렌더링하고 가운데 정렬
                      Align(
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/img/logo.png',
                          width: MediaQuery.of(context).size.width * 0.42,
                        ),
                      ),
                      const SizedBox(height: 12.0),
                      Text(
                        l10n.createAccountPrompt,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isDark ? darkSubTextColor : subTextColor,
                          fontSize: 15.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      // 이메일 텍스트 필드
                      LoginTextField(
                        isValid: _isEmailValid,
                        onChanged: (val) {
                          setState(() => _isEmailValid = _isValidEmail(val));
                        },
                        onSaved: (String? value) {
                          email = value!.trim();   // 앞뒤 공백 제거 후 저장
                        },
                        // Form의 validator 함수를 실행하면 입력 값을 확인
                        validator: (String? value) {
                          // 이메일이 입력되지 않았다면 에러 메시지를 반환
                          if (value == null || value.trim().isEmpty) {
                            return l10n.enterEmailError;
                          }
                          // 정규표현식을 이용해 앞뒤 공백을 제거(trim)한 상태로 이메일 형식 확인
                          if (!_isValidEmail(value)) {
                            return l10n.invalidEmailFormatError;
                          }
                          return null;   // 입력 값에 문제가 없다면 null 반환
                        },
                        hintText: l10n.emailHint,
                        keyboardType: TextInputType.emailAddress,   // 이메일 전용 키보드
                        textInputAction: TextInputAction.next,   // 키보드 우측 하단 '다음' 표시
                      ),
                      const SizedBox(height: 10.0),
                      // 비밀번호 텍스트 필드
                      LoginTextField(
                        controller: _passwordController,
                        isValid: _isPasswordValid,
                        onChanged: (val) {
                          setState(() {
                            _isPasswordValid = _isValidPassword(val);
                            // 위쪽 비밀번호를 고칠 때 아래쪽 '비밀번호 확인' 초록 테두리도 즉시 갱신
                            _isConfirmValid =
                                _isValidConfirm(_confirmController.text);
                          });
                        },
                        onSaved: (String? value) {
                          password = value!;   // 입력한 문자열 원본 그대로 저장
                        },
                        validator: (String? value) {
                          // 비밀번호이 입력되지 않았다면 에러 메시지를 반환
                          if (value == null || value.trim().isEmpty) {
                            return l10n.enterPasswordError;
                          }
                          // 회원가입(Sign up)일 때만 입력된 비밀번호가 6~12자리 사이인지 확인
                          if (!_isValidPassword(value)) {
                            return l10n.passwordLengthError;
                          }
                          return null;   // 입력 값에 문제가 없다면 null 반환
                        },
                        obscureText: true,   // 텍스트 필드에 입력된 값이 true일 경우 보이지 않도록 설정
                        hintText: l10n.passwordLengthHint,
                        textInputAction: TextInputAction.next,   // 키보드 우측 하단 '다음' 표시
                      ),
                      const SizedBox(height: 10.0),
                      // 비밀번호 확인 텍스트 필드
                      LoginTextField(
                        controller: _confirmController, 
                        isValid: _isConfirmValid,
                        onChanged: (val) {
                          setState(() => _isConfirmValid = _isValidConfirm(val));
                        },
                        onSaved: (_) {},
                        validator: (String? value) {
                          // 비밀번호이 입력되지 않았다면 에러 메시지를 반환
                          if (value == null || value.trim().isEmpty) {
                            return l10n.confirmPasswordError;
                          }
                          // 비밀번호가 위에서 입력한 비밀번호와 다르다면 에러 메시지를 반환
                          if (!_isValidConfirm(value)) {
                            return l10n.passwordsDoNotMatchError;
                          }
                          return null;
                        },
                        obscureText: true,   // 텍스트 필드에 입력된 값이 true일 경우 보이지 않도록 설정
                        hintText: l10n.confirmPasswordHint,
                        textInputAction: TextInputAction.done,   // 키보드 우측 하단 '완료' 표시
                        onFieldSubmitted: (_) => _onSignUpPressed(provider),   // 즉시 가입 실행
                      ),
                      const SizedBox(height: 24.0),
                      // 회원가입 완료 버튼
                      ElevatedButton(
                        onPressed: () => _onSignUpPressed(provider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? darkPrimaryColor : secondaryColor,
                          foregroundColor: isDark ? const Color(0xFF121216) : Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        child: Text(
                          l10n.signUp,
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      // 로그인 화면으로 돌아가기 링크
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.alreadyHaveAccountPrompt,
                            style: TextStyle(
                              color: isDark ? darkSubTextColor : subTextColor,
                              fontSize: 14.0,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: TextButton.styleFrom(
                              foregroundColor: isDark ? darkPrimaryColor : primaryColor,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6.0),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              l10n.login,
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                                decorationColor: isDark ? darkPrimaryColor : primaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _onSignUpPressed(ScheduleProvider provider) async {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) return; // 연타 방지
    if (!formKey.currentState!.validate()) return;   // Form을 검증하는 함수 실행
    formKey.currentState!.save();   // Form을 저장하는 함수 실행

    setState(() => _isLoading = true);
    String? message;   // 에러가 있을 경우 값을 이 변수에 저장

    try {
      await context.read<AuthProvider>().register(
        email: email,
        password: password,
      );
    // 에러가 있을 경우 message 변수에 저장 (메시지가 없다면 기본값 입력)
    } on FirebaseAuthException catch (e) {
      message = _mapFirebaseError(l10n, e.code);
    } catch (e) {
      message = l10n.unknownError;
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    if (!mounted) return;   // 비동기 작업이 끝났을 때 현재 화면이 닫혔다면 아무것도 하지 않고 종료

    // 에러가 있을 경우 스낵바 1회만 표시하고 여기서 함수 즉시 종료
    if (message != null) {
      AppSnackBar.showError(context, message);
      return; // 에러 시 여기서 즉시 종료
    }

    // 에러가 없을 때(진짜 회원가입 성공)만 일정 로드 후 홈 화면으로 이동
    AppSnackBar.showSuccess(context, l10n.signUpCompleteWelcome);
    await provider.initTodaySchedule();
    if (!mounted) return;

    // 나머지 이번 달 달력 마커는 기다리지 않고 백그라운드에서 빠르게 로딩
    provider.getSchedulesForMonth(provider.selectedDate);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  String _mapFirebaseError(AppLocalizations l10n, String code) {
    switch (code) {
      case 'email-already-in-use':
        return l10n.authEmailInUse;
      case 'weak-password':
        return l10n.authWeakPassword;
      case 'invalid-email':
        return l10n.authInvalidEmail;
      default:
        return l10n.signUpFailedWithCode(code);
    }
  }
}