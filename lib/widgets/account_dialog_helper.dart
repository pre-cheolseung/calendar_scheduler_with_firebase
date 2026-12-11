import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';   // 다국어 클래스
import 'package:calendar_scheduler/providers/auth_provider.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/screens/auth_screen.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';

// 로그아웃 및 회원탈퇴 다이얼로그와 계정 정리 로직을 전담하는 헬퍼
class AccountDialogHelper {
  AccountDialogHelper._();

  // 로그아웃 확인 다이얼로그 및 처리
  static Future<void> confirmAndLogout(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;   // context에서 현재 언어 번역기 호출
    // await 실행 전에 context에서 필요한 객체들을 미리 호출
    final authProvider = context.read<AuthProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();
    final userEmail = authProvider.userEmail;

    // 로그아웃 확인 다이얼로그 표시
    final shouldLogout = await AppDialog.showDanger(
      context,
      title: l10n.logout,
      contentWidget: userEmail != null
          ? Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                style: TextStyle(
                  color: isDark ? darkSubTextColor : subTextColor,
                  fontSize: 14.5,
                  height: 1.5,
                ),
                children: [
                  TextSpan(
                    text: l10n.logoutConfirmPrefix,
                  ),
                  TextSpan(
                    text: userEmail,
                    style: TextStyle(
                      color: isDark ? darkPrimaryColor : primaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: l10n.logoutConfirmSuffix),
                ],
              ),
            )
          : null,
      content: userEmail == null ? l10n.logoutConfirmNoEmail : null,
      confirmText: l10n.logout,
    );

    // 사용자가 'Log out'을 눌렀을 때 실제 로그아웃 진행
    if (shouldLogout != true || !context.mounted) return;

    // 예약된 알림 전체 취소 -> 로그아웃 -> 캐시 초기화 (두 프로바이더 모두 정리)
    await NotificationService.instance.cancelAll();   // 예약된 로컬 알림 모두 취소
    await authProvider.logout();
    if (!context.mounted) return;

    scheduleProvider.clearCache();
    AppSnackBar.showInfo(context, l10n.loggedOutInfo);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (route) => false,
    );
  }

  // 회원탈퇴 확인 다이얼로그 및 전체 데이터 삭제 처리 (이메일 가입자 비밀번호 재확인 포함)
  static Future<void> confirmAndDeleteAccount(
    BuildContext context, {
    required VoidCallback onLoadingStart,
    required VoidCallback onLoadingEnd,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = context.read<AuthProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();

    // 탈퇴 최종 확인 경고 팝업
    final confirmed = await AppDialog.showDanger(
      context,
      title: l10n.deleteAccount,
      content: l10n.deleteAccountConfirm,
      confirmText: l10n.delete,
    );
    if (confirmed != true || !context.mounted) return;

    // 이메일 가입자라면 본인 확인용 비밀번호 수신
    String? password;
    if (!authProvider.isGoogleUser) {
      password = await AppDialog.showPasswordInput(context);
      if (password == null || password.isEmpty || !context.mounted) return;
    }

    onLoadingStart();

    try {
      // Firestore 일정 먼저 삭제 후 계정 삭제 진행
      await scheduleProvider.deleteAllUserData();
      await authProvider.deleteAccount(password: password);

      if (!context.mounted) return;
      AppSnackBar.showInfo(context, l10n.accountDeletedInfo);

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return;
      if (e.code == 'canceled') return;
      final msg = e.code == 'wrong-password' || e.code == 'invalid-credential'
          ? l10n.incorrectPassword
          : l10n.deleteAccountFailedWithCode(e.code);
      AppSnackBar.showError(context, msg);
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, l10n.deleteAccountFailed);
    } finally {
      onLoadingEnd();
    }
  }
}