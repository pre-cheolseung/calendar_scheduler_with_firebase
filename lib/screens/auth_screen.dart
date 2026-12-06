import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/screens/home_screen.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/login_text_field.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // Form을 제어할 때 사용되는 GlobalKey
  // 제어하고 싶은 Form의 key 매개변수에 입력
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController _emailController = TextEditingController();   // 이메일 저장 컨트롤러
  String email = '';   // Form을 저장했을 때 이메일을 저장할 프로퍼티
  String password = '';   // Form을 저장했을 때 비밀번호를 저장할 프로퍼티
  bool _isRegister = false;   // 회원가입 여부 구분용 변수
  bool _rememberEmail = true;   // 이메일 저장 체크 상태 (Default: 켜짐)
  bool _autoLogin = true;   // 자동 로그인 체크 상태 (Default: 켜짐)

  @override
  void initState() {
    super.initState();

    _loadSavedEmail();   // 화면 시작 시 저장된 이메일 호출
  }

  Future<void> _loadSavedEmail() async {
    final savedEmail = await context.read<ScheduleProvider>().getSavedEmail();
    if (savedEmail != null && mounted) {
      _emailController.text = savedEmail;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();   // 메모리 누수 방지

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ScheduleProvider>();

    return Scaffold(
      backgroundColor: Colors.white,   // 순백색 배경 명시
      // 레이아웃 오버플로우 에러 방지
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              // 깔끔한 디자인을 위한 좌, 우 패딩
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,   // 세로로 중앙 배치
                    crossAxisAlignment: CrossAxisAlignment.stretch,   // 가로는 최대한의 크기로 확장
                    children: [
                      // 로고를 화면 너비의 절반만큼의 크기로 렌더링하고 가운데 정렬
                      Align(
                        alignment: Alignment.center,
                        child: Image.asset(
                          'assets/img/logo.png',
                          width: MediaQuery.of(context).size.width * 0.38,
                        ),
                      ),
                      const SizedBox(height: 64.0),
                      // 로그인 텍스트 필드
                      LoginTextField(
                        controller: _emailController,   // 저장된 이메일 자동 채움
                        onSaved: (String? value) {
                          email = value!.trim();   // 앞뒤 공백 제거 후 저장
                        },
                        // Form의 validator 함수를 실행하면 입력 값을 확인
                        validator: (String? value) {
                          // 이메일이 입력되지 않았다면 에러 메시지를 반환
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your e-mail!';
                          }
                          // 정규표현식을 이용해 앞뒤 공백을 제거(trim)한 상태로 이메일 형식 확인
                          if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',)
                              .hasMatch(value.trim())) {
                            return 'Please enter a valid e-mail format!';
                          }
                          return null;   // 입력 값에 문제가 없다면 null 반환
                        },
                        hintText: 'E-mail',
                        keyboardType: TextInputType.emailAddress,   // 이메일 전용 키보드
                        textInputAction: TextInputAction.next,   // 키보드 우측 하단 '다음' 표시
                      ),
                      const SizedBox(height: 8.0),
                      // 비밀번호 텍스트 필드
                      LoginTextField(
                        onSaved: (String? value) {
                          password = value!;   // 입력한 문자열 원본 그대로 저장
                        },
                        validator: (String? value) {
                          // 비밀번호이 입력되지 않았다면 에러 메시지를 반환
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your password!';
                          }
                          // 회원가입(Sign up)일 때만 입력된 비밀번호가 6~12자리 사이인지 확인
                          if (_isRegister && (value.length < 6 || value.length > 12)) {
                            return 'Please enter a password 6~12 characters!';
                          }
                          return null;   // 입력 값에 문제가 없다면 null 반환
                        },
                        obscureText: true,   // 텍스트 필드에 입력된 값이 true일 경우 보이지 않도록 설정
                        hintText: 'Password',
                        textInputAction: TextInputAction.done,   // 키보드 우측 하단 '완료' 표시
                      ),
                      const SizedBox(height: 8.0),
                      // 체크박스 (글자를 눌러도 체크 토글 가능)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,   // 좀 더 넓은 터치 영역
                        onTap: () {
                          setState(() {
                            _rememberEmail = !_rememberEmail;
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // 이메일 저장
                            _CheckOption(
                              label: 'Remember email',
                              value: _rememberEmail,
                              onChanged: (val) => setState(() => _rememberEmail = val),
                            ),
                            const SizedBox(width: 16.0),
                            // 자동 로그인
                            _CheckOption(
                              label: 'Auto login',
                              value: _autoLogin,
                              onChanged: (val) => setState(() => _autoLogin = val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      // 메인 로그인 버튼
                      ElevatedButton(
                        onPressed: () => _submitAuth(
                          () => provider.login(
                            email: email,
                            password: password,
                            rememberEmail: _rememberEmail,
                            isAutoLogin: _autoLogin,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SECONDARY_COLOR,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        child: const Text(
                          'Log in',
                          style: TextStyle(
                            fontSize: 16.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18.0),
                      // 구분선 (OR)
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.0),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                color: DARK_GREY_COLOR,
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),
                      const SizedBox(height: 18.0),
                      // 구글 소셜 로그인 버튼 (Google 'G' 배지 + 화이트 카드 스타일)
                      OutlinedButton(
                        onPressed: _onGoogleLoginPressed,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Google 컬러 포인트 'G' 배지
                            // Container(
                            //   width: 22.0,
                            //   height: 22.0,
                            //   alignment: Alignment.center,
                            //   decoration: BoxDecoration(
                            //     color: const Color(0xFF4285F4).withValues(alpha: 0.12),
                            //     shape: BoxShape.circle,
                            //   ),
                            //   child: const Text(
                            //     'G',
                            //     style: TextStyle(
                            //       color: Color(0xFF4285F4),
                            //       fontWeight: FontWeight.w900,
                            //       fontSize: 14.0,
                            //     ),
                            //   ),
                            // ),
                            Image.asset(
                              'assets/img/google_logo.png',
                              width: 20.0,
                              height: 20.0,
                            ),
                            const SizedBox(width: 10.0),
                            const Text(
                              'Continue with Google',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      // 회원가입 보조 링크 (박스 버튼 대신 가벼운 텍스트 버튼으로 배치)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account?",
                            style: TextStyle(
                              color: DARK_GREY_COLOR,
                              fontSize: 14.0,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _submitAuth(
                              () => provider.register(
                                email: email,
                                password: password,
                                rememberEmail: _rememberEmail,
                                isAutoLogin: _autoLogin,
                              ),
                              successMessage: 'Sign up complete! Welcome!',   // 가입 환영 알림
                              isRegister: true,
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: PRIMARY_COLOR,
                              padding: const EdgeInsets.symmetric(horizontal: 6.0),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Sign up',
                              style: TextStyle(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                                decorationColor: PRIMARY_COLOR,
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

  bool saveAndValidateForm() {
    // Form을 검증하는 함수 실행
    if (!formKey.currentState!.validate()) {
      return false;
    }
    // Form을 저장하는 함수 실행
    formKey.currentState!.save();
    return true;
  }

  // 로그인과 회원가입 공통 처리 함수 (성공 시 선택적 스낵바 메시지 지원)
  Future<void> _submitAuth(
    Future<void> Function() authAction, {
    bool isRegister = false,   // 기본값은 false(Log in)
    String? successMessage,
  }) async {
    _isRegister = isRegister;
    
    if (!saveAndValidateForm()) return;   // saveAndValidateForm 함수로 Form 검증

    String? message;   // 에러가 있을 경우 값을 이 변수에 저장

    try {
      await authAction();
    } on FirebaseAuthException catch (e) {
      // 에러가 있을 경우 message 변수에 저장 (메시지가 없다면 기본값 입력)
      message = _mapFirebaseError(e.code);
    } catch (e) {
      message = 'An unknown error has occurred!';
    } 
    if (!mounted) return;   // 비동기 작업이 끝났을 때 현재 화면이 닫혔다면 아무것도 하지 않고 종료

    // 에러 메시지가 있을 경우 스낵바로 알림
    if (message != null) {
      AppSnackBar.showError(context, message);
    // 에러가 없을 경우 내 계정 일정을 먼저 불러온 뒤 홈 화면으로 이동
    } else {
      // 성공 메시지가 지정된 경우 완료 스낵바 표시
      if (successMessage != null) {
        AppSnackBar.showSuccess(context, successMessage);
      // 로그인 성공 시 이전에 떠 있던 에러 스낵바 즉시 제거
      } else {
        AppSnackBar.hide(context);
      }

      final provider = context.read<ScheduleProvider>();

      // 오늘 하루 일정만 먼저 받아온 뒤 완성된 홈 화면으로 이동
      await provider.initTodaySchedule();
      if (!mounted) return;

      // 나머지 이번 달 달력 마커는 기다리지 않고 백그라운드에서 빠르게 로딩
      provider.getSchedulesForMonth(provider.selectedDate);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    }
  }

  // 구글 소셜 로그인 처리 함수
  Future<void> _onGoogleLoginPressed() async {
    final provider = context.read<ScheduleProvider>();

    try {
      final success = await provider.loginWithGoogle(
        isAutoLogin: _autoLogin,
      );
      if (!success || !mounted) return;   // 창을 닫아 취소한 경우 무시

      AppSnackBar.hide(context);
      await provider.initTodaySchedule();
      if (!mounted) return;

      provider.getSchedulesForMonth(provider.selectedDate);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.showError(context, 'Google sign-in failed!');
    }
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password!';
      case 'wrong-password':
        return 'Incorrect password!';
      case 'email-already-in-use':
        return 'This email is already registered!';
      case 'weak-password':
        return 'Password is too weak (at least 6 characters)!';
      case 'invalid-email':
        return 'Invalid email format!';
      default:
        return 'Authentication failed! ($code)';
    }
  }
}

class _CheckOption extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _CheckOption({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          SizedBox(
            width: 24.0,
            height: 24.0,
            child: Checkbox(
              value: value,
              activeColor: SECONDARY_COLOR,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.0),
              ),
              onChanged: (val) => onChanged(val ?? false),
            ),
          ),
          const SizedBox(width: 6.0),
          Text(
            label,
            style: const TextStyle(
              color: DARK_GREY_COLOR,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}