import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

class AppDialog {
  // 일반 확인용 다이얼로그 (보라색 확인 버튼)
  static Future<bool?> showConfirm(
    BuildContext context, {
    required String title,
    String? content,
    Widget? contentWidget,
    String cancelText = 'Cancel',
    String confirmText = 'Confirm',
  }) {
    return _show(
      context,
      title: title,
      content: content,
      contentWidget: contentWidget,
      cancelText: cancelText,
      confirmText: confirmText,
      confirmColor: PRIMARY_COLOR,
    );
  }

  // 삭제 및 로그아웃 등 주의가 필요한 확인용 다이얼로그 (레드 확인 버튼)
  static Future<bool?> showDanger(
    BuildContext context, {
    required String title,
    String? content,
    Widget? contentWidget,
    String cancelText = 'Cancel',
    String confirmText = 'Confirm',
  }) {
    return _show(
      context,
      title: title,
      content: content,
      contentWidget: contentWidget,
      cancelText: cancelText,
      confirmText: confirmText,
      confirmColor: ERROR_COLOR,
    );
  }

  // 비밀번호 입력 확인용 다이얼로그 (이메일 계정 삭제 재인증용)
  static Future<String?> showPasswordInput(
    BuildContext context, {
      String cancelText = 'Cancel',
      String confirmText = 'Confirm',
      String hintText = 'Enter your password!',
      String title = 'Confirm Password',
  }) {
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          obscureText: true,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14.5,
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 12.0,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(
                color: PRIMARY_COLOR,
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
              cancelText,
              style: const TextStyle(color: DARK_GREY_COLOR),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(
              confirmText,
              style: const TextStyle(
                color: ERROR_COLOR,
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
    String cancelText = 'Cancel',
    required String firstOptionText,
    required T firstOptionValue,
    required String secondOptionText,
    required T secondOptionValue,
    Color secondOptionColor = ERROR_COLOR,
  }) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          title,
          style: const TextStyle(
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
                style: const TextStyle(
                  color: DARK_GREY_COLOR,
                  height: 1.4,
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: Text(
              cancelText,
              style: const TextStyle(color: DARK_GREY_COLOR),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(firstOptionValue),
            child: Text(
              firstOptionText,
              style: const TextStyle(
                color: PRIMARY_COLOR,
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
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,   // 2버튼 팝업 제목 가운데 정렬
          style: const TextStyle(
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
                style: const TextStyle(
                  color: DARK_GREY_COLOR,
                  height: 1.4,
                ),
              ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,   // 하단 Cancel 및 Confirm 버튼 좌우 균등 배치
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              cancelText,
              style: const TextStyle(color: DARK_GREY_COLOR),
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