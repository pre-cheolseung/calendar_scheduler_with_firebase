import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/repeat_type.dart';

import 'package:intl/intl.dart';

class RepeatSelector extends StatelessWidget {
  final DateTime selectedDate;   // 일정 시작 날짜 (종료일 선택 범위 기준)
  final RepeatType repeatType;   // 현재 선택된 반복 주기
  final DateTime repeatEndDate;   // 현재 선택된 반복 종료 날짜
  final ValueChanged<RepeatType> onRepeatTypeChanged;   // 반복 주기 변경 콜백
  final ValueChanged<DateTime> onEndDateChanged;   // 종료 날짜 변경 콜백

  const RepeatSelector({
    super.key,
    required this.selectedDate,
    required this.repeatType,
    required this.repeatEndDate,
    required this.onRepeatTypeChanged,
    required this.onEndDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final fillColor = isDark ? darkFieldFillColor : const Color(0xFFF5F6F8);
    final borderColor = isDark ? const Color(0xFF3A3A46) : Colors.grey.shade200;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.repeatLabel,
          style: TextStyle(
            color: accentColor,
            fontSize: 13.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        // 반복 주기 선택 칩 리스트
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: RepeatType.values.map((type) {
              final isSelected = repeatType == type;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(_getRepeatLabel(l10n, type)),
                  selected: isSelected,
                  selectedColor: accentColor,
                  backgroundColor: fillColor,
                  side: BorderSide(
                    color: isSelected ? accentColor : borderColor,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? (isDark ? const Color(0xFF121216) : Colors.white)
                        : (isDark ? Colors.white70 : Colors.black87),
                    fontWeight: FontWeight.w600,
                  ),
                  showCheckmark: false,
                  onSelected: (_) => onRepeatTypeChanged(type),
                ),
              );
            }).toList(),
          ),
        ),
        // 'None'이 아닐 때만 종료 날짜 선택 버튼 표시
        if (repeatType != RepeatType.none) ...[   // 조건이 참일 때만 실행하는 스프레드 연산자
          const SizedBox(height: 8.0),
          InkWell(
            onTap: () => _pickRepeatEndDate(context),
            borderRadius: BorderRadius.circular(12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(
                  color: borderColor,
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.repeatEndDate,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.92)
                          : Colors.black87,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        DateFormat('yyyy-MM-dd').format(repeatEndDate),
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 15.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      Icon(
                        Icons.calendar_today,
                        color: accentColor,
                        size: 16.0,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // 일정 반복 종료 날짜 선택 달력 팝업
  Future<void> _pickRepeatEndDate(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();   // 포커스 해제
    final picked = await showDatePicker(
      context: context,
      initialDate: repeatEndDate.isBefore(selectedDate)
          ? selectedDate
          : repeatEndDate,
      firstDate: selectedDate,
      // 과도한 데이터 생성 방지를 위해 최대 5년 후까지만 선택 허용
      lastDate: DateTime(
        selectedDate.year + (repeatType == RepeatType.yearly ? 5 : 1),
        selectedDate.month,
        selectedDate.day,
      ),
    );

    if (picked != null) {
      onEndDateChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  // 번역 라벨 변환 헬퍼
  String _getRepeatLabel(AppLocalizations l10n, RepeatType type) {
    switch (type) {
      case RepeatType.none:
        return l10n.repeatNone;
      case RepeatType.daily:
        return l10n.repeatDaily;
      case RepeatType.weekdays:
        return l10n.repeatWeekdays;
      case RepeatType.weekly:
        return l10n.repeatWeekly;
      case RepeatType.monthly:
        return l10n.repeatMonthly;
      case RepeatType.yearly:
        return l10n.repeatYearly;
    }
  }
}