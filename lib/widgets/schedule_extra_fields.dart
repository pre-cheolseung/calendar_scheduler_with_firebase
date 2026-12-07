import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 장소 입력칸
        TextField(
          controller: locationController,
          cursorColor: primaryColor,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 14.5,
          ),
          decoration: InputDecoration(
            hintText: 'Add location (optional)',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14.0),
            prefixIcon: const Icon(
              Icons.location_on_outlined,
              color: subTextColor,
              size: 20.0,
            ),
            filled: true,
            fillColor: textFieldFillColor,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 12.0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        // 상세 메모 입력칸 (최대 3줄)
        TextField(
          controller: memoController,
          cursorColor: primaryColor,
          minLines: 1,   // 기본 높이 1줄
          maxLines: 3,   // 줄바꿈 또는 긴 글 입력 시 최대 3줄까지 자동 확장
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 14.5,
          ),
          decoration: InputDecoration(
            hintText: 'Add memo (optional)',
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14.0,
            ),
            prefixIcon: const Icon(
              Icons.notes_rounded,
              color: subTextColor,
              size: 20.0,
            ),
            filled: true,
            fillColor: textFieldFillColor,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 12.0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}