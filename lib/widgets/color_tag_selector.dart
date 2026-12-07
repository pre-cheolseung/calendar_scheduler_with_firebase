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
    return Row(
      children: [
        const Icon(
          Icons.palette_outlined,
          color: subTextColor,
          size: 20.0,
        ),
        const SizedBox(width: 12.0),
        ...scheduleTagColors.map((color) {
          final isSelected = color.toARGB32() == selectedColor.toARGB32();
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () => onColorSelected(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 28.0,
                width: 28.0,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(
                        color: Colors.black87,
                        width: 2.0,
                        )
                      : null,
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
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