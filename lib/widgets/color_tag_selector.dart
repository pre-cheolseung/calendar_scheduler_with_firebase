import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

// 일정 카테고리 태그 색상
class ColorTagSelector extends StatelessWidget {
  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;

  const ColorTagSelector({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final displayColors = isDark ? darkScheduleTagColors : scheduleTagColors;

    return Row(
      children: [
        Icon(
          Icons.palette_outlined,
          color: mutedTextColor,
          size: 20.0,
        ),
        const SizedBox(width: 12.0),
        ...List.generate(scheduleTagColors.length, (index) {
          final baseColor = scheduleTagColors[index];   // 저장 및 비교용 기준 색상
          final displayColor = displayColors[index];   // 화면 표시용 색상 (다크 모드면 파스텔)
          final isSelected = baseColor.toARGB32() == selectedColor.toARGB32();

          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () => onColorSelected(baseColor),   // 항상 기준 색상을 콜백으로 전달
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 28.0,
                width: 28.0,
                decoration: BoxDecoration(
                  color: displayColor,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(
                        color: isDark ? Colors.white : Colors.black87,
                        width: 2.0,
                        )
                      : null,
                ),
                child: isSelected
                    ? Icon(
                        Icons.check,
                        color: isDark ? const Color(0xFF121216) : Colors.white,
                        size: 16.0,
                      )
                    : null,
              ),
            ),
          );
        }),
      ],
    );
  }
}