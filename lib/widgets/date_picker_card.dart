import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

import 'package:intl/intl.dart';

// 일정 날짜를 선택하는 카드 위젯 (단일 날짜 및 시작일/종료일 겸용)
class DatePickerCard extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final String? label;   // 상단 소제목 ('시작일', '종료일' — null이면 생략)
  final DateTime? firstDate;   // 선택 가능한 최소 날짜 (종료일 선택 시 시작일로 제한)
  final bool compact;   // 가로 나란히 배치할 때 짧은 날짜 형식('MM. dd (E)') 사용

  const DatePickerCard({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    this.label,
    this.firstDate,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final isKo = Localizations.localeOf(context).languageCode == 'ko';
    final localeStr = isKo ? 'ko_KR' : 'en_US';
    final datePattern = compact ? 'MM. dd (E)' : 'yyyy. MM. dd (E)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(
              color: accentColor,
              fontSize: 13.0,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6.0),
        ],
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12.0),
            onTap: () async {
              FocusManager.instance.primaryFocus?.unfocus();   // 포커스 해제
              final localInitial = DateTime(
                selectedDate.year,
                selectedDate.month,
                selectedDate.day,
              );
              final minDate = firstDate != null
                  ? DateTime(firstDate!.year, firstDate!.month, firstDate!.day)
                  : DateTime(2000);
              final safeInitial = localInitial.isBefore(minDate)
                  ? minDate
                  : localInitial;

              final picked = await showDatePicker(
                context: context,
                initialDate: safeInitial,
                firstDate: minDate,
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                onDateChanged(
                  DateTime.utc(picked.year, picked.month, picked.day),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF252530) : const Color(0xFFF6F4F9),
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 17.0,
                    color: accentColor,
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Text(
                      DateFormat(datePattern, localeStr).format(selectedDate),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19.0,
                    color: mutedTextColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}