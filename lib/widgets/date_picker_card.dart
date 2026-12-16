import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';

import 'package:intl/intl.dart';

// 일정 날짜를 선택하는 카드 위젯
class DatePickerCard extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  const DatePickerCard({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final isKo = Localizations.localeOf(context).languageCode == 'ko';
    final localeStr = isKo ? 'ko_KR' : 'en_US';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12.0),
        onTap: () async {
          FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
          final localInitial = DateTime(
            selectedDate.year,
            selectedDate.month,
            selectedDate.day,
          );
          final picked = await showDatePicker(
            context: context,
            initialDate: localInitial,
            firstDate: DateTime(2000),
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
                size: 18.0,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 10.0),
              Text(
                // 한국어일 때는 '2026. 12. 11 (금)', 영어일 때는 '2026. 12. 11 (Fri)'로 표시
                DateFormat('yyyy. MM. dd (E)', localeStr).format(selectedDate),
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.0,
                color: mutedTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}