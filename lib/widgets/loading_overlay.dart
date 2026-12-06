import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

// 로딩 중일 때 전체 화면 터치 차단 및 중앙 프로그레스 바
class LoadingOverlay extends StatelessWidget {
  final String? message;

  const LoadingOverlay({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AbsorbPointer(
        child: Container(
          color: Colors.black26,
          child: Center(
            child: Container(
              padding: EdgeInsets.all(message != null ? 24.0 : 20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(
                    color: PRIMARY_COLOR,
                  ),
                  // message가 null이 아닐 때만 간격과 텍스트 표시
                  if (message != null) ...[
                    const SizedBox(height: 16.0),
                    Text(
                      message!,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}