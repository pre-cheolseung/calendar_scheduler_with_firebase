import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';

// 장소 및 메모
class ScheduleExtraFields extends StatelessWidget {
  final TextEditingController locationController;
  final TextEditingController memoController;

  const ScheduleExtraFields({
    super.key,
    required this.locationController,
    required this.memoController,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final fillColor = isDark ? darkSurfaceColor : const Color(0xFFF5F6F8);
    final iconColor = isDark ? darkSubTextColor : subTextColor;
    final textColor = isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87;
    final hintColor = isDark ? Colors.white38 : Colors.grey.shade500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 장소 입력칸
        TextField(
          controller: locationController,
          cursorColor: accentColor,
          style: TextStyle(
            color: textColor,
            fontSize: 14.5,
          ),
          decoration: InputDecoration(
            hintText: l10n.addLocationHint,
            hintStyle: TextStyle(
              color: hintColor,
              fontSize: 14.0,
            ),
            prefixIcon: Icon(
              Icons.location_on_outlined,
              color: iconColor,
              size: 20.0,
            ),
            filled: true,
            fillColor: fillColor,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 12.0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        // 상세 메모 입력칸 (최대 3줄)
        TextField(
          controller: memoController,
          cursorColor: accentColor,
          minLines: 1,   // 기본 높이 1줄
          maxLines: 3,   // 줄바꿈 또는 긴 글 입력 시 최대 3줄까지 자동 확장
          style: TextStyle(
            color: textColor,
            fontSize: 14.5,
          ),
          decoration: InputDecoration(
            hintText: l10n.addMemoHint,
            hintStyle: TextStyle(
              color: hintColor,
              fontSize: 14.0,
            ),
            prefixIcon: Icon(
              Icons.notes_rounded,
              color: iconColor,
              size: 20.0,
            ),
            filled: true,
            fillColor: fillColor,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 12.0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}