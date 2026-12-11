import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';

class AppDialog {
  // 일반 확인용 다이얼로그 (보라색 확인 버튼)
  static Future<bool?> showConfirm(
    BuildContext context, {
    required String title,
    String? content,
    Widget? contentWidget,
    String? cancelText,
    String? confirmText,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    return _show(
      context,
      title: title,
      content: content,
      contentWidget: contentWidget,
      cancelText: cancelText ?? l10n.cancel,
      confirmText: confirmText ?? l10n.confirm,
      confirmColor: isDark ? darkPrimaryColor : primaryColor,
    );
  }

  // 삭제 및 로그아웃 등 주의가 필요한 확인용 다이얼로그 (레드 확인 버튼)
  static Future<bool?> showDanger(
    BuildContext context, {
    required String title,
    String? content,
    Widget? contentWidget,
    String? cancelText,
    String? confirmText,
  }) {
    final l10n = AppLocalizations.of(context)!;
    
    return _show(
      context,
      title: title,
      content: content,
      contentWidget: contentWidget,
      cancelText: cancelText ?? l10n.cancel,
      confirmText: confirmText ?? l10n.confirm,
      confirmColor: errorColor,
    );
  }

  // 비밀번호 입력 확인용 다이얼로그 (이메일 계정 삭제 재인증용)
  static Future<String?> showPasswordInput(
    BuildContext context, {
      String? cancelText,
      String? confirmText,
      String? hintText,
      String? title,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final resolvedCancel = cancelText ?? l10n.cancel;
    final resolvedConfirm = confirmText ?? l10n.confirm;
    final resolvedHint = hintText ?? l10n.enterPasswordHint;
    final resolvedTitle = title ?? l10n.confirmPasswordTitle;
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          resolvedTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          obscureText: true,
          cursorColor: accentColor,
          style: TextStyle(
            color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? darkFieldFillColor : const Color(0xFFF5F6F8),
            hintText: resolvedHint,
            hintStyle: TextStyle(
              color: isDark ? Colors.white38 : Colors.grey.shade400,
              fontSize: 14.5,
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 12.0,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(
                color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(
                color: accentColor,
                width: 1.5,
              ),
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(
              resolvedCancel,
              style: TextStyle(color: mutedTextColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(
              resolvedConfirm,
              style: const TextStyle(
                color: errorColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 일반 텍스트 입력 확인용 다이얼로그 (비밀번호 재설정 이메일 입력 등)
  static Future<String?> showTextInput(
    BuildContext context, {
    required String title,
    String? content,
    String? hintText,
    String? initialValue,
    String? cancelText,
    String? confirmText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final resolvedCancel = cancelText ?? l10n.cancel;
    final resolvedConfirm = confirmText ?? l10n.confirm;
    final controller = TextEditingController(text: initialValue);

    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (content != null) ...[
              Text(
                content,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: mutedTextColor,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14.0),
            ],
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: keyboardType,
              cursorColor: accentColor,
              style: TextStyle(
                color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? darkFieldFillColor : const Color(0xFFF5F6F8),
                hintText: hintText,
                hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : Colors.grey.shade400,
                  fontSize: 14.5,
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 12.0,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(
                    color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  borderSide: BorderSide(
                    color: accentColor,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(
              resolvedCancel,
              style: TextStyle(color: mutedTextColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(
              resolvedConfirm,
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 세 가지 선택지 다이얼로그 (취소 / 단일 삭제 / 전체 삭제 형식)
  static Future<T?> showThreeOptions<T>(
    BuildContext context, {
    required String title,
    String? content,
    Widget? contentWidget,
    String? cancelText,
    required String firstOptionText,
    required T firstOptionValue,
    required String secondOptionText,
    required T secondOptionValue,
    Color secondOptionColor = errorColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final resolvedCancel = cancelText ?? l10n.cancel;

    return showDialog<T>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
          ),
        ),
        content: contentWidget != null
            ? DefaultTextStyle.merge(
                textAlign: TextAlign.center,
                child: contentWidget,
              )
            : Text(
                content ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: mutedTextColor,
                  height: 1.4,
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(
              resolvedCancel,
              style: TextStyle(color: mutedTextColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(firstOptionValue),
            child: Text(
              firstOptionText,
              style: TextStyle(
                color: accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(secondOptionValue),
            child: Text(
              secondOptionText,
              style: TextStyle(
                color: secondOptionColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 내부 공통 빌더 (앱 전체 둥근 화이트 팝업 디자인 통일)
  static Future<bool?> _show(
    BuildContext context, {
    required String title,
    String? content,
    Widget? contentWidget,
    required String cancelText,
    required String confirmText,
    required Color confirmColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;

    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,   // 라이트 및 다크 모드 카드 배경색 자동 적용
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,   // 2버튼 팝업 제목 가운데 정렬
          style: TextStyle(
            color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18.0,
          ),
        ),
        content: contentWidget != null
            ? DefaultTextStyle.merge(
                textAlign: TextAlign.center,
                child: contentWidget,
              )
            : Text(
                content ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: mutedTextColor,
                  height: 1.4,
                ),
              ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,   // 하단 Cancel 및 Confirm 버튼 좌우 균등 배치
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              cancelText,
              style: TextStyle(color: mutedTextColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              confirmText,
              style: TextStyle(
                color: confirmColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}