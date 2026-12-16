import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';

// 카테고리(색상 태그 및 구글 일정) 필터 바 위젯
class CategoryFilterBar extends StatelessWidget {
  final String? selectedFilter;   // null = 전체, 'google' = 구글 일정, '8B5CF6' 등 = 6자리 hex
  final bool showGoogleFilter;    // 구글 로그인 유저일 때만 Google 칩 표시
  final ValueChanged<String?> onFilterChanged;
  final VoidCallback? onClearCompletedPressed;   // null이 아닐 때만 맨 앞에 '완료 정리' 칩 표시

  const CategoryFilterBar({
    super.key,
    required this.selectedFilter,
    required this.showGoogleFilter,
    required this.onFilterChanged,
    this.onClearCompletedPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activePalette = isDark ? darkScheduleTagColors : scheduleTagColors;
    final l10n = AppLocalizations.of(context)!;
    // scheduleTagColors(5종)와 1:1 매칭되는 라벨 목록
    final tagLabels = [
    l10n.tagPurple,
    l10n.tagBlue,
    l10n.tagMint,
    l10n.tagCoral,
    l10n.tagAmber,
  ];

    return SizedBox(
      height: 36.0,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          // 완료 일정 정리 액션 버튼 + 세로 구분선 (완료된 일정이 1개 이상 있을 때만 표시)
                    // 완료 일정 정리 액션 버튼 + 세로 구분선 (차분한 웜 그레이 톤)
          if (onClearCompletedPressed != null) ...[
            GestureDetector(
              onTap: onClearCompletedPressed,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11.0,
                  vertical: 6.0,
                ),
                decoration: BoxDecoration(
                  // 라이트: 차분한 웜 슬레이트 그레이 / 다크: 눈이 편안한 미디엄 그레이
                  color: isDark ? const Color(0xFF454152) : const Color(0xFF565164),
                  borderRadius: BorderRadius.circular(10.0),
                  border: isDark
                      ? Border.all(
                          color: const Color(0xFF5E596E),
                          width: 0.8,
                        )
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cleaning_services_rounded,
                      color: isDark ? const Color(0xFFEAE6F2) : Colors.white,
                      size: 14.0,
                    ),
                    const SizedBox(width: 5.0),
                    Text(
                      l10n.clearCompleted,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? const Color(0xFFEAE6F2) : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // 필터 칩들과 영역을 나누는 얇은 세로 구분선
            Container(
              height: 18.0,
              width: 1.0,
              margin: const EdgeInsets.symmetric(horizontal: 10.0),
              color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
            ),
          ],

          // 전체(All) 칩
          _buildChip(
            context: context,
            label: l10n.filterAll,
            isSelected: selectedFilter == null,
            activeColor: isDark ? darkPrimaryColor : primaryColor,
            onTap: () => onFilterChanged(null),
          ),
          const SizedBox(width: 8.0),

          // 구글 일정 필터 칩 (구글 로그인 유저만 표시)
          if (showGoogleFilter) ...[
            _buildChip(
              context: context,
              label: 'Google',
              isSelected: selectedFilter == 'google',
              activeColor: isDark ? darkGoogleEventColor : googleEventColor,
              leading: Image.asset(
                'assets/img/google_logo.png',
                height: 14.0,
                width: 14.0,
              ),
              onTap: () => onFilterChanged(
                selectedFilter == 'google' ? null : 'google',
              ),
            ),
            const SizedBox(width: 8.0),
          ],

          // scheduleTagColors 5종 기반 색상 필터 칩
          ...List.generate(scheduleTagColors.length, (index) {
            final baseHex = colorToHex(scheduleTagColors[index]);   // '8B5CF6' 형태로 자동 변환
            final displayColor = activePalette[index];
            final isSelected = selectedFilter?.replaceAll('#', '').toUpperCase() == baseHex;

            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: _buildChip(
                context: context,
                label: tagLabels[index],
                isSelected: isSelected,
                activeColor: displayColor,
                leading: Container(
                  height: 10.0,
                  width: 10.0,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark ? const Color(0xFF121216) : Colors.white)
                        : displayColor,
                    shape: BoxShape.circle,
                  ),
                ),
                onTap: () => onFilterChanged(isSelected ? null : baseHex),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required Color activeColor,
    Widget? leading,
    Color? backgroundColor,
    Color? borderColor,
    Color? textColor,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 12.0,
          vertical: 6.0,
        ),
        decoration: BoxDecoration(
          color: backgroundColor ??
              (isSelected
                  ? activeColor
                  : (isDark ? const Color(0xFF26262E) : const Color(0xFFF5F6F8))),
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: borderColor ??
                (isSelected
                    ? activeColor
                    : (isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading,
              const SizedBox(width: 6.0),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: (isSelected || textColor != null)
                  ? FontWeight.w600
                  : FontWeight.w500,
                color: textColor ??
                  (isSelected
                      ? (isDark ? const Color(0xFF121216) : Colors.white)   // 다크 파스텔 칩 위엔 짙은 글자
                      : (isDark ? Colors.white70 : Colors.black87)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 월간 및 주간 공용 일정 필터 판별 함수
  static bool matchesFilter(ScheduleModel schedule, String? filter) {
    if (filter == null) return true;
    if (filter == 'google') return schedule.id.startsWith('google_');
    if (schedule.id.startsWith('google_')) return false;
    return colorToHex(hexToColor(schedule.colorHex)) == filter;
  }
}