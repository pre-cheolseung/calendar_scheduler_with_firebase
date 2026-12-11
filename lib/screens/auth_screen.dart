import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/auth_provider.dart';
import 'package:calendar_scheduler/providers/locale_provider.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/widgets/loading_overlay.dart';
import 'package:calendar_scheduler/screens/home_screen.dart';
import 'package:calendar_scheduler/screens/sign_up_screen.dart';
import 'package:calendar_scheduler/utils/auth_helper.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/login_text_field.dart';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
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
  final _emailKey = GlobalKey<FormFieldState<String>>();
  final _passwordKey = GlobalKey<FormFieldState<String>>();

  String email = '';   // Form을 저장했을 때 이메일을 저장할 프로퍼티
  String password = '';   // Form을 저장했을 때 비밀번호를 저장할 프로퍼티
  bool _rememberEmail = true;   // 이메일 저장 체크 상태 (Default: 켜짐)
  bool _autoLogin = true;   // 자동 로그인 체크 상태 (Default: 켜짐)
  bool _isLoading = false;   // 로딩 상태 (Default: 꺼짐)

  @override
  void initState() {
    super.initState();
    _loadSavedEmail();   // 화면 시작 시 저장된 이메일 호출
  }

  Future<void> _loadSavedEmail() async {
    final savedEmail = await context.read<AuthProvider>().getSavedEmail();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final scheduleProvider = context.read<ScheduleProvider>();

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,   // 라이트 -> 흰색, 다크 -> 딥차콜
          appBar: AppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,   // 라이트 -> 흰색, 다크 -> 딥차콜
            elevation: 0,
            automaticallyImplyLeading: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Center(
                  child: Builder(
                    builder: (context) {
                      final localeProvider = context.watch<LocaleProvider>();
                      final isKorean = localeProvider.isKorean(context);

                      return InkWell(
                        borderRadius: BorderRadius.circular(20.0),
                        onTap: () {
                          localeProvider.setLocale(
                            isKorean ? const Locale('en') : const Locale('ko'),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 6.0,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF252530)
                                : const Color(0xFFF6F4F9),
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF3A3A46)
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.language_rounded,
                                size: 16.0,
                                color: isDark ? darkPrimaryColor : primaryColor,
                              ),
                              const SizedBox(width: 6.0),
                              Text(
                                isKorean ? '한국어' : 'English',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.9)
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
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
                            l10n.welcome,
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
                            controller: _emailController,   // 저장된 이메일 자동 채움
                            fieldKey: _emailKey,
                            onChanged: (value) {
                              // 에러(빨간 테두리)가 떠 있을 때만 다시 타이핑하는 즉시 해제
                              if (_emailKey.currentState?.hasError ?? false) {
                                _emailKey.currentState?.reset();
                                _emailController.value = TextEditingValue(
                                  text: value,
                                  selection: TextSelection.collapsed(offset: value.length),
                                );
                              }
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
                              if (!AuthHelper.isValidEmail(value)) {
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
                            fieldKey: _passwordKey,
                            onChanged: (_) {
                              // 에러(빨간 테두리)가 떠 있을 때만 다시 타이핑하는 즉시 해제
                              if (_passwordKey.currentState?.hasError ?? false) {
                                _passwordKey.currentState?.validate();
                              }
                            },
                            onSaved: (String? value) {
                              password = value!;   // 입력한 문자열 원본 그대로 저장
                            },
                            validator: (String? value) {
                              // 비밀번호이 입력되지 않았다면 에러 메시지를 반환
                              if (value == null || value.trim().isEmpty) {
                                return l10n.enterPasswordError;
                              }
                              return null;   // 입력 값에 문제가 없다면 null 반환
                            },
                            obscureText: true,   // 텍스트 필드에 입력된 값이 true일 경우 보이지 않도록 설정
                            hintText: l10n.passwordHint,
                            textInputAction: TextInputAction.done,   // 키보드 우측 하단 '완료' 표시
                            onFieldSubmitted: (_) => _onLoginPressed(scheduleProvider),   // 즉시 로그인 실행
                          ),
                          const SizedBox(height: 10.0),
                          // 이메일 저장 및 자동 로그인 체크박스 (글자를 눌러도 체크 토글 가능)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // 이메일 저장
                              _CheckOption(
                                label: l10n.rememberEmail,
                                value: _rememberEmail,
                                onChanged: (val) => setState(() => _rememberEmail = val),
                              ),
                              const SizedBox(width: 16.0),
                              // 자동 로그인
                              _CheckOption(
                                label: l10n.autoLogin,
                                value: _autoLogin,
                                onChanged: (val) => setState(() => _autoLogin = val),
                              ),
                            ],
                          ),
                          // 비밀번호 재설정
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _onForgotPasswordPressed,
                              style: TextButton.styleFrom(
                                foregroundColor: isDark ? darkSubTextColor : subTextColor,
                                padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 6.0),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                l10n.forgotPassword,
                                style: const TextStyle(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20.0),
                          // 메인 로그인 버튼
                          ElevatedButton(
                            onPressed: () => _onLoginPressed(scheduleProvider),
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
                              l10n.login,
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
                              Expanded(
                                child: Divider(
                                  color: isDark
                                      ? const Color(0xFF3A3A46)
                                      : Colors.grey.shade300,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.0),
                                child: Text(
                                  l10n.orDivider,
                                  style: TextStyle(
                                    color: isDark ? darkSubTextColor : subTextColor,
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: isDark
                                      ? const Color(0xFF3A3A46)
                                      : Colors.grey.shade300,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18.0),
                          // 구글 소셜 로그인 버튼
                          // Google 'G' 배지 + 화이트 카드 스타일
                          // 다크 모드에서는 다크 카드색 + 은은한 테두리
                          OutlinedButton(
                            onPressed: _onGoogleLoginPressed,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: isDark
                                  ? darkSurfaceColor
                                  : Colors.white,
                              foregroundColor: isDark
                                  ? Colors.white.withValues(alpha: 0.92)
                                  : Colors.black87,
                              padding: const EdgeInsets.symmetric(vertical: 14.0),
                              side: BorderSide(
                                color: isDark
                                    ? const Color(0xFF3A3A46)
                                    : Colors.grey.shade300,
                              ),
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
                                Text(
                                  l10n.continueWithGoogle,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24.0),
                          // 회원가입 화면으로 이동 링크 (박스 버튼 대신 가벼운 텍스트 버튼으로 배치)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.noAccountPrompt,
                                style: TextStyle(
                                  color: isDark ? darkSubTextColor : subTextColor,
                                  fontSize: 14.0,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const SignUpScreen()),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: isDark ? darkPrimaryColor : primaryColor,
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6.0),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  l10n.signUp,
                                  style: TextStyle(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                    decorationColor: isDark
                                        ? darkPrimaryColor
                                        : primaryColor,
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
        ),
        // 로딩 중일 때 전체 화면 터치 차단 및 중앙 프로그레스 바 표시
        if (_isLoading) const LoadingOverlay(),
      ],
    );
  }

  // 이메일 로그인 처리 함수
  Future<void> _onLoginPressed(ScheduleProvider provider) async {
    final l10n = AppLocalizations.of(context)!;
    
    if (_isLoading) return;   // 연타 방지
    if (!formKey.currentState!.validate()) return;   // Form을 검증하는 함수 실행
    formKey.currentState!.save();   // Form을 저장하는 함수 실행
    
    setState(() => _isLoading = true);
    String? message;   // 에러가 있을 경우 값을 이 변수에 저장

    try {
      await context.read<AuthProvider>().login(
        email: email,
        password: password,
        rememberEmail: _rememberEmail,
        isAutoLogin: _autoLogin,
      );
    // 에러가 있을 경우 message 변수에 저장 (메시지가 없다면 기본값 입력)
    } on FirebaseAuthException catch (e) {
      message = AuthHelper.mapFirebaseError(l10n, e.code);
    } catch (e) {
      message = l10n.unknownError;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }

    if (!mounted) return;   // 비동기 작업이 끝났을 때 현재 화면이 닫혔다면 아무것도 하지 않고 종료

    // 에러가 있을 경우 스낵바 1회만 표시하고 여기서 함수 즉시 종료
    if (message != null) {
      AppSnackBar.showError(context, message);
      return;   // 에러 시 여기서 즉시 종료
    }

    // 에러가 없을 때(진짜 로그인 성공)만 일정 로드 후 홈 화면으로 이동
    AppSnackBar.hide(context);
    await provider.initTodaySchedule();
    if (!mounted) return;

    provider.getSchedulesForMonth(provider.selectedDate);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  // 비밀번호 재설정 이메일 발송 다이얼로그 및 처리
  Future<void> _onForgotPasswordPressed() async {
    if (_isLoading) return;
    final l10n = AppLocalizations.of(context)!;

    final targetEmail = await AppDialog.showTextInput(
      context,
      title: l10n.resetPasswordTitle,
      content: l10n.resetPasswordContent,
      hintText: l10n.emailHint,
      initialValue: _emailController.text.trim(),
      confirmText: l10n.sendResetLink,
      keyboardType: TextInputType.emailAddress,
    );

    if (targetEmail == null || targetEmail.isEmpty || !mounted) return;
    if (!AuthHelper.isValidEmail(targetEmail)) {
      AppSnackBar.showError(context, l10n.invalidEmailFormatError);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await context.read<AuthProvider>().sendPasswordResetEmail(targetEmail);
      if (!mounted) return;
      AppSnackBar.showSuccess(context, l10n.resetPasswordSent);
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.showError(context, l10n.resetPasswordFailed);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 구글 소셜 로그인 처리 함수
  Future<void> _onGoogleLoginPressed() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    final provider = context.read<ScheduleProvider>();

    try {
      final success = await context.read<AuthProvider>().loginWithGoogle(
        isAutoLogin: _autoLogin,
      );
      if (!success || !mounted) return;   // 창을 닫아 취소한 경우 무시

      AppSnackBar.hide(context);
      await provider.initTodaySchedule();
      if (!mounted) return;

      provider.getSchedulesForMonth(provider.selectedDate);

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      // debugPrint('Google Sign-In Error: $e');   // 실제 에러 내용 출력
      if (!mounted) return;
      AppSnackBar.showError(context, AppLocalizations.of(context)!.googleSignInFailed);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,   // 글자와 빈 여백을 눌러도 체크 토글 가능
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          SizedBox(
            width: 24.0,
            height: 24.0,
            child: Checkbox(
              value: value,
              activeColor: isDark ? darkPrimaryColor : secondaryColor,
              checkColor: isDark ? const Color(0xFF121216) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4.0),
              ),
              onChanged: (val) => onChanged(val ?? false),
            ),
          ),
          const SizedBox(width: 6.0),
          Text(
            label,
            style: TextStyle(
              color: isDark ? darkSubTextColor : subTextColor,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}