import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';

// 카테고리(색상 태그 및 구글 일정) 필터 바 위젯
class CategoryFilterBar extends StatelessWidget {
  final String? selectedFilter;   // null = 전체, 'google' = 구글 일정, '8B5CF6' 등 = 6자리 hex
  final bool showGoogleFilter;    // 구글 로그인 유저일 때만 Google 칩 표시
  final ValueChanged<String?> onFilterChanged;
  final VoidCallback? onClearCompletedPressed;   // ✅ null이 아닐 때만 맨 앞에 '완료 정리' 칩 표시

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
    final l10n = AppLocalizations.of(context)!;
    final activePalette = isDark ? darkScheduleTagColors : scheduleTagColors;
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
          // 완료 일정 정리 칩 (완료된 일정이 1개 이상 있을 때만 맨 앞에 표시)
          if (onClearCompletedPressed != null) ...[
            _buildChip(
              context: context,
              label: l10n.clearCompleted,
              isSelected: false,
              activeColor: errorColor,
              backgroundColor: errorColor.withValues(alpha: isDark ? 0.16 : 0.08),
              borderColor: errorColor.withValues(alpha: isDark ? 0.45 : 0.35),
              textColor: errorColor,
              leading: const Icon(
                Icons.delete_sweep_outlined,
                color: errorColor,
                size: 15.0,
              ),
              onTap: onClearCompletedPressed!,
            ),
            const SizedBox(width: 8.0),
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