import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';

// 바텀 시트 내 상단 헤더 및 토글 카드 공용
class ScheduleSheetHeader extends StatelessWidget {
  final bool showDoneButton;   // [완료] 버튼 상태 변수
  final bool isLoading;   // 저장 중 로딩 상태 변수
  final VoidCallback onCopyPressed;   // [복사] 버튼 콜백
  final VoidCallback onSharePressed;   // [공유] 버튼 콜백
  final VoidCallback onClosePressed;   // [닫기] 버튼 콜백

  const ScheduleSheetHeader({
    super.key,
    required this.showDoneButton,
    required this.isLoading,
    required this.onCopyPressed,
    required this.onSharePressed,
    required this.onClosePressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final l10n = AppLocalizations.of(context)!;

    // 드래그 핸들 바 + 우측 [복사] + [공유] + [닫기] 버튼
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 좌측: 키보드가 올라왔을 때만 [완료] 버튼 표시
          if (showDoneButton)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => FocusScope.of(context).unfocus(),   // 터치하면 키보드와 커서 숨김
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.done,
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.0,
                  ),
                ),
              ),
            ),
          // 중앙: 드래그 핸들 바
          Container(
            height: 4.0,
            width: 40.0,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2.0),
            ),
          ),
          // 우측: [복사] + [공유] + [닫기] 버튼 배치
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: isLoading ? null : onCopyPressed,
                  icon: Icon(
                    Icons.copy_rounded,
                    color: mutedTextColor,
                    size: 19.0,
                  ),
                  tooltip: l10n.copyScheduleTooltip,
                  padding: const EdgeInsets.all(4.0),
                  constraints: const BoxConstraints(),
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 14.0),
                IconButton(
                  onPressed: isLoading ? null : onSharePressed,
                  icon: Icon(
                    Icons.share_outlined,
                    color: mutedTextColor,
                    size: 19.0,
                  ),
                  tooltip: l10n.shareScheduleTooltip,
                  padding: const EdgeInsets.all(4.0),
                  constraints: const BoxConstraints(),
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 14.0),
                IconButton(
                  onPressed: isLoading ? null : onClosePressed,
                  icon: Icon(
                    Icons.close,
                    color: mutedTextColor,
                    size: 21.0,
                  ),
                  padding: const EdgeInsets.all(4.0),
                  constraints: const BoxConstraints(),
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 종일 일정 및 D-Day 토글을 통일된 스타일로 보여주는 공용 스위치 카드
class ScheduleSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool value;
  final Color activeTrackColor;
  final ValueChanged<bool> onChanged;

  const ScheduleSwitchTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.value,
    required this.activeTrackColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14.0,
        vertical: subtitle != null ? 4.0 : 8.0,
      ),
      decoration: BoxDecoration(
        color: isDark ? darkFieldFillColor : const Color(0xFFF5F6F8),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 18.0,
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.9)
                        : Colors.black87,
                    fontSize: subtitle != null ? 13.5 : 14.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: mutedTextColor,
                      fontSize: 11.5,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 24.0,
            child: Transform.scale(
              scale: 0.85,
              alignment: Alignment.centerRight,
              child: Switch.adaptive(
                value: value,
                activeThumbColor: isDark ? const Color(0xFF1E1E24) : Colors.white,
                activeTrackColor: activeTrackColor,
                onChanged: (val) {
                  FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
                  onChanged(val);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}