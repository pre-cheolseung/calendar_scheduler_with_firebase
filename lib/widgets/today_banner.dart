import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/services/holiday_service.dart';
import 'package:calendar_scheduler/utils/date_formatter.dart';

import 'package:provider/provider.dart';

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

    // 이번 달 완료율 통계 계산
    final stats = context.select<ScheduleProvider, ({int completed, int total})>(
      (provider) => provider.getMonthlyCompletionStats(selectedDate),
    );
    final completionPercent = stats.total > 0
        ? ((stats.completed / stats.total) * 100).round()
        : null;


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
              Flexible(
                child: Row(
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
                      Flexible(
                        child: Text(
                          DateFormatter.formatDividerDate(selectedDate, context),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: dateTextColor,
                            fontWeight: FontWeight.w700,
                          ),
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
              ),
              const SizedBox(width: 8.0),
              // 우측: [ 이번 달 달성률 미니 배지 + 오늘 일정 개수 ]
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (completionPercent != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7.0,
                        vertical: 2.0,
                      ),
                      decoration: BoxDecoration(
                        color: arrowColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 12.0,
                            color: arrowColor,
                          ),
                          const SizedBox(width: 3.0),
                          Text(
                            '$completionPercent%',
                            style: TextStyle(
                              color: arrowColor,
                              fontSize: 11.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                  ],
                  Text(
                    AppLocalizations.of(context)!.scheduleCount(count),   // 일정 개수 표시
                    style: textStyle,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}