import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/providers/theme_provider.dart';
import 'package:calendar_scheduler/services/holiday_service.dart';
import 'package:calendar_scheduler/utils/date_formatter.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/monthly_report_sheet.dart';

import 'package:provider/provider.dart';

// 선택 날짜와 해당되는 일정을 보여주는 위젯
class TodayBanner extends StatelessWidget {
  final DateTime selectedDate;   // 선택된 날짜
  final int count;   // 일정 개수
  final bool showCopyButton;   // 하루 일정 전체 복사 버튼 표시 여부 (주간 모드에서는 false)
  final VoidCallback? onPrevPressed;   // 이전 날짜(또는 주) 이동 콜백
  final VoidCallback? onNextPressed;   // 다음 날짜(또는 주) 이동 콜백

  const TodayBanner({
    super.key,
    required this.selectedDate,
    required this.count,
    this.showCopyButton = true,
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
    final showCompletionBadge = context.select<ThemeProvider, bool>(
      (provider) => provider.showCompletionBadge,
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
              // 우측: [ 이번 달 달성률 원형 게이지 배지 + 오늘 일정 개수 ] 그룹
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showCompletionBadge && completionPercent != null) ...[
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (_) => MonthlyReportSheet(targetMonth: selectedDate),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.5,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          // 라이트: 깔끔한 순백색 알약 / 다크: 배너보다 한 톤 깊은 다크 필
                          color: isDark ? const Color(0xFF1B1724) : Colors.white,
                          borderRadius: BorderRadius.circular(12.0),
                          border: isDark
                              ? Border.all(
                                  color: darkPrimaryColor.withValues(alpha: 0.4),
                                  width: 0.8,
                                )
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 11.5,
                              height: 11.5,
                              child: CircularProgressIndicator(
                                value: completionPercent / 100.0,
                                strokeWidth: 2.2,
                                strokeCap: StrokeCap.round,
                                backgroundColor: (isDark ? darkPrimaryColor : primaryColor)
                                    .withValues(alpha: 0.2),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  completionPercent == 100
                                      ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF10B981))
                                      : (isDark ? darkPrimaryColor : primaryColor),
                                ),
                              ),
                            ),
                            const SizedBox(width: 5.0),
                            Text(
                              '$completionPercent%',
                              style: TextStyle(
                                color: completionPercent == 100
                                    ? (isDark ? const Color(0xFF6EE7B7) : const Color(0xFF059669))
                                    : (isDark ? darkPrimaryColor : primaryColor),
                                fontSize: 11.0,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                  ],
                  Text(
                    AppLocalizations.of(context)!.scheduleCount(count),   // 일정 개수 표시
                    style: textStyle,
                  ),
                  if (showCopyButton && count > 0) ...[
                    const SizedBox(width: 8.0),
                    Tooltip(
                      message: AppLocalizations.of(context)!.copyDaySchedulesTooltip,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _onCopyDayPressed(context),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(
                            Icons.event_repeat_rounded,
                            color: arrowColor.withValues(alpha: 0.9),
                            size: 16.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

    Future<void> _onCopyDayPressed(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
      ),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !context.mounted) return;

    try {
      final copiedCount = await context
          .read<ScheduleProvider>()
          .duplicateDaySchedules(
            sourceDate: selectedDate,
            targetDate: picked,
          );
      if (!context.mounted) return;
      AppSnackBar.showSuccess(context, l10n.daySchedulesCopied(copiedCount));
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.showError(context, '$e');
    }
  }
}