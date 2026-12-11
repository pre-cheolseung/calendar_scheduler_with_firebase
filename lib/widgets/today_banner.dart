import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/services/holiday_service.dart';
import 'package:calendar_scheduler/utils/date_formatter.dart';

// 선택 날짜와 해당되는 일정을 보여주는 위젯
class TodayBanner extends StatelessWidget {
  final DateTime selectedDate;   // 선택된 날짜
  final int count;   // 일정 개수
  final VoidCallback? onPrevPressed;   // 이전 날짜(또는 주) 이동 콜백
  final VoidCallback? onNextPressed;   // 다음 날짜(또는 주) 이동 콜백

  const TodayBanner({
    super.key,
    required this.selectedDate,
    required this.count,
    this.onPrevPressed,
    this.onNextPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // 보라색 배너 위 시인성을 맞춘 공휴일 및 일요일(붉은색) & 토요일(푸른색) 통일 색상
    final holidayColor = isDark ? const Color(0xFFFF8A8A) : const Color(0xFFFFECEC);
    final saturdayColor = isDark ? const Color(0xFF90CAF9) : const Color(0xFFE3F2FD);
    final arrowColor = isDark ? darkPrimaryColor : Colors.white;

    // 기본으로 사용할 글꼴
    final textStyle = TextStyle(
      color: isDark ? darkPrimaryColor : Colors.white,
      fontWeight: FontWeight.w600,
    );

    return AnimatedBuilder(
      animation: HolidayService.instance,
      builder: (context, _) {
        final holidayName = HolidayService.instance.getHolidayName(selectedDate);
        final isSunday = selectedDate.weekday == DateTime.sunday;
        final isSaturday = selectedDate.weekday == DateTime.saturday;

        // 선택된 날짜의 배너 글자색 결정
        Color dateTextColor = isDark ? darkPrimaryColor : Colors.white;
        if (holidayName != null || isSunday) {
          dateTextColor = holidayColor;
        } else if (isSaturday) {
          dateTextColor = saturdayColor;
        }

        return Container(
          height: 38.0,   // 공휴일 배지 유무와 관계없이 배너 높이 고정
          color: isDark ? const Color(0xFF2B2438) : primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // [ < 버튼 + 날짜 + 공휴일 배지 + > 버튼 ] 그룹
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onPrevPressed != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onPrevPressed,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 10.0, top: 4.0, bottom: 4.0),
                        child: Icon(
                          Icons.chevron_left_rounded,
                          color: arrowColor.withValues(alpha: 0.85),
                          size: 20.0,
                        ),
                      ),
                    ),
                  Text(
                    DateFormatter.formatDividerDate(selectedDate, context),
                    style: TextStyle(
                      color: dateTextColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (holidayName != null) ...[
                    const SizedBox(width: 6.0),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7.0,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: holidayColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: holidayColor.withValues(alpha: 0.5),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        holidayName,
                        style: TextStyle(
                          color: holidayColor,
                          height: 1.2,
                          fontSize: 11.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  if (onNextPressed != null)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onNextPressed,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10.0, top: 4.0, bottom: 4.0),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: arrowColor.withValues(alpha: 0.85),
                          size: 20.0,
                        ),
                      ),
                    ),
                ],
              ),
              Text(
                AppLocalizations.of(context)!.scheduleCount(count),   // 일정 개수 표시
                style: textStyle,
              ),
            ],
          ),
        );
      },
    );
  }
}