import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/theme_provider.dart';
import 'package:calendar_scheduler/services/holiday_service.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

// 달력 위젯
class MainCalendar extends StatelessWidget {
  final DateTime selectedDate;   // 선택된 날짜
  final OnDaySelected onDaySelected;   // 날짜 선택 시 실행할 함수
  final OnDaySelected? onDayLongPressed;   // 날짜 길게 누르기 콜백
  final CalendarFormat calendarFormat;   // 달력 형식
  final void Function(CalendarFormat format)? onFormatChanged;   // 스와이프 전환 콜백 
  final void Function(DateTime focusedDay)? onPageChanged;   // 달력 페이지(월) 이동 감지
  final void Function(DateTime targetMonth)? onMonthJump;   // 연·월 빠른 점프 콜백
  final List<dynamic> Function(DateTime day)? eventLoader;   // 이벤트 로더 (일정 유무 표시)

  const MainCalendar({
    super.key,
    required this.selectedDate,
    required this.onDaySelected,
    this.onDayLongPressed,
    this.calendarFormat = CalendarFormat.month,
    this.onFormatChanged,
    this.onPageChanged,
    this.onMonthJump,
    this.eventLoader,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final cellColor = isDark ? darkSurfaceColor : surfaceColor;
    final holidayColor = isDark ? const Color(0xFFFF6B6B) : Colors.redAccent;
    final saturdayColor = isDark ? const Color(0xFF64B5F6) : Colors.blueAccent;
    final isKo = Localizations.localeOf(context).languageCode == 'ko';
    final calendarLocale = isKo ? 'ko_KR' : 'en_US';
    final startWeekOnMonday = context.watch<ThemeProvider>().startWeekOnMonday;
    // 반복되는 박스 스타일
    final defaultBoxDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(6.0),
      color: cellColor,
      shape: BoxShape.rectangle,   // Default circle 해제
    );
    // 반복되는 글꼴 스타일 (라이트 -> 다크 웜 그레이, 다크 -> 밝은 회백색)
    final defaultTextStyle = TextStyle(
      color: isDark ? Colors.white70 : subTextColor,
      fontWeight: FontWeight.w600,
    );

    return AnimatedBuilder(
      animation: HolidayService.instance,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return SizedBox(
              width: constraints.maxWidth.floorToDouble(),   // 소수점 픽셀 제거 (정수 너비로 고정)
              child: TableCalendar(
                locale: calendarLocale,   // 앱 언어에 맞춰 헤더 및 요일 자동 전환
                startingDayOfWeek: startWeekOnMonday
                    ? StartingDayOfWeek.monday
                    : StartingDayOfWeek.sunday,
                rowHeight: 58.0,   // 숫자와 점 사이 공간 확보
                calendarFormat: calendarFormat,   // 현재 월간 및 주간 모드 적용
                // 2주(twoWeeks) 단계를 제거해 월간 <-> 주간 즉시 전환 (Default: month - twoWeeks - week)
                availableCalendarFormats: const {
                  CalendarFormat.month: 'Month',
                  CalendarFormat.week: 'Week',
                },
                // 월간 <-> 주간 높이 전환 애니메이션 설정
                formatAnimationDuration: const Duration(milliseconds: 500),
                formatAnimationCurve: Curves.easeInOutCubic,
                onFormatChanged: onFormatChanged,   // 상하 스와이프 전환 연결
                availableGestures: AvailableGestures.all,
                onDaySelected: onDaySelected,
                onDayLongPressed: onDayLongPressed,
                onPageChanged: onPageChanged,
                eventLoader: eventLoader,   // 달력에 이벤트 로더 연결
                // 날짜 선택 시 실행할 함수
                selectedDayPredicate: (date) =>   // 선택된 날짜를 구분할 로직
                  date.year == selectedDate.year &&
                  date.month == selectedDate.month &&
                  date.day == selectedDate.day,
                holidayPredicate: (date) => HolidayService.instance.getHolidayName(date) != null,
                focusedDay: selectedDate,   // 화면에 보여지는 날
                firstDay: DateTime(2000, 1, 1),   // 첫째 날
                lastDay: DateTime(2199, 12, 31),   // 마지막 날
                // 달력 최상단 스타일
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,   // 달력 크기 선택 옵션 삭제
                  titleCentered: true,   // 제목 중앙에 위치
                  // 제목 글꼴
                  titleTextStyle: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                calendarStyle: CalendarStyle(
                  isTodayHighlighted: false,
                  defaultDecoration: defaultBoxDecoration,   // 기본 날짜
                  weekendDecoration: defaultBoxDecoration,   // 주말 날짜
                  todayDecoration: defaultBoxDecoration,     // 오늘 날짜
                  outsideDecoration: defaultBoxDecoration,   // 이전 및 다음 달 날짜
                  disabledDecoration: defaultBoxDecoration,  // 비활성 날짜
                  holidayDecoration: defaultBoxDecoration,   // 공휴일
                  // 선택된 날짜
                  selectedDecoration: BoxDecoration(
                    color: cellColor,
                    borderRadius: BorderRadius.circular(6.0),
                    shape: BoxShape.rectangle,   // Default circle 해제
                    border: Border.all(
                      color: accentColor,
                      width: 1.5,   // 다크 모드에서도 보라색 테두리가 잘 보이도록 1.5로 살짝 강조
                    ),
                  ),
                  defaultTextStyle: defaultTextStyle,   // 기본 글꼴
                  weekendTextStyle: defaultTextStyle,   // 주말 글꼴
                  // 공휴일
                  holidayTextStyle: defaultTextStyle.copyWith(
                    color: holidayColor,
                  ),
                  // 선택된 날짜
                  selectedTextStyle: defaultTextStyle.copyWith(
                    color: accentColor,   // 선택된 날짜 글자색만 강조
                  ),
                  // 이전 및 다음 달 날짜만 흐리게 구분
                  outsideTextStyle: defaultTextStyle.copyWith(
                    color: isDark ? Colors.white24 : subTextColor.withValues(alpha: 0.35),
                  ),
                  markersMaxCount: 1,   // 일정이 여러 개여도 점은 1개만 표시
                  markerSize: 4.5,   // 점 크기
                  markersAutoAligned: false,   // 자동 테두리 고정 해제
                  markersAlignment: Alignment.bottomCenter,
                  markersOffset: const PositionedOffset(bottom: 10.0),
                  markerDecoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,   // 마커 점은 동그라미로 표시
                  ),
                ),
                calendarBuilders: CalendarBuilders(
                  // 상단 '2026년 12월' 헤더 타이틀 탭 시 연·월 빠른 점프 피커 호출
                  headerTitleBuilder: (context, day) {
                    final headerText = DateFormat.yMMMM(calendarLocale).format(day);
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onMonthJump == null
                          ? null
                          : () => _showYearMonthPicker(context, day, isDark, accentColor),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              headerText,
                              style: const TextStyle(
                                fontSize: 16.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4.0),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: isDark ? Colors.white60 : subTextColor,
                              size: 18.0,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  // 일반 날짜 (평일 / 토요일 파란색 / 일요일 빨간색)
                  defaultBuilder: (context, day, focusedDay) {
                    return _buildDayCell(
                      day: day,
                      isOutside: false,
                      isSelected: false,
                      cellColor: cellColor,
                      accentColor: accentColor,
                      holidayColor: holidayColor,
                      saturdayColor: saturdayColor,
                      defaultTextStyle: defaultTextStyle,
                      isDark: isDark,
                    );
                  },
                  // 공휴일 날짜 (빨간 숫자 + 공휴일 이름)
                  holidayBuilder: (context, day, focusedDay) {
                    final isOutside = day.month != focusedDay.month;
                    return _buildDayCell(
                      day: day,
                      isOutside: isOutside,
                      isSelected: false,
                      cellColor: cellColor,
                      accentColor: accentColor,
                      holidayColor: holidayColor,
                      saturdayColor: saturdayColor,
                      defaultTextStyle: defaultTextStyle,
                      isDark: isDark,
                    );
                  },
                  // 이전 및 다음 달 날짜 (항상 흐리게 처리)
                  outsideBuilder: (context, day, focusedDay) {
                    return _buildDayCell(
                      day: day,
                      isOutside: true,
                      isSelected: false,
                      cellColor: cellColor,
                      accentColor: accentColor,
                      holidayColor: holidayColor,
                      saturdayColor: saturdayColor,
                      defaultTextStyle: defaultTextStyle,
                      isDark: isDark,
                    );
                  },
                  // 선택된 날짜 (보라색 테두리 유지 + 주말 및 공휴일 색상·이름 반영)
                  selectedBuilder: (context, day, focusedDay) {
                    return _buildDayCell(
                      day: day,
                      isOutside: false,
                      isSelected: true,
                      cellColor: cellColor,
                      accentColor: accentColor,
                      holidayColor: holidayColor,
                      saturdayColor: saturdayColor,
                      defaultTextStyle: defaultTextStyle,
                      isDark: isDark,
                    );
                  },
                  // 날짜 하단에 서로 다른 카테고리(태그)별 컬러 점 1개씩 표시 (중복 색상 제거, 최대 4개)
                  markerBuilder: (context, day, events) {
                    if (events.isEmpty) return null;

                    final schedules = events.whereType<ScheduleModel>().toList();
                    if (schedules.isEmpty) return null;

                    // 미완료 일정을 먼저 순회하며 서로 다른 태그 색상만 1개씩 수집
                    final sorted = [
                      ...schedules.where((s) => !s.isDone),
                      ...schedules.where((s) => s.isDone),
                    ];
                    final isOutside = day.month != selectedDate.month;

                    final List<({Color color, bool isDone})> uniqueDots = [];
                    final Set<int> seenColorValues = {};

                    for (final s in sorted) {
                      final baseColor = s.id.startsWith('google_')
                          ? (isDark ? darkGoogleEventColor : googleEventColor)
                          : hexToColor(s.colorHex, isDark: isDark);
                      if (seenColorValues.add(baseColor.toARGB32())) {
                        uniqueDots.add((color: baseColor, isDone: s.isDone));
                        if (uniqueDots.length >= 4) break;
                      }
                    }

                    return Positioned(
                      bottom: 9.0,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(uniqueDots.length, (i) {
                          final item = uniqueDots[i];
                          final dotColor = isOutside
                              ? item.color.withValues(alpha: 0.3)
                              : (item.isDone
                                  ? item.color.withValues(alpha: 0.4)
                                  : item.color);

                          return Container(
                            width: 4.5,
                            height: 4.5,
                            margin: EdgeInsets.only(
                              left: i == 0 ? 0.0 : 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDayCell({
    required DateTime day,
    required bool isOutside,
    required bool isSelected,
    required Color cellColor,
    required Color accentColor,
    required Color holidayColor,
    required Color saturdayColor,
    required TextStyle defaultTextStyle,
    required bool isDark,
  }) {
    final holidayName = HolidayService.instance.getHolidayName(day);
    final isSunday = day.weekday == DateTime.sunday;
    final isSaturday = day.weekday == DateTime.saturday;

    // 우선순위: 공휴일 및 일요일(빨간색) > 토요일(파란색) > 선택됨(보라색) > 일반 날짜
    Color textColor;
    if (holidayName != null || isSunday) {
      textColor = holidayColor;
    } else if (isSaturday) {
      textColor = saturdayColor;
    } else if (isSelected) {
      textColor = accentColor;
    } else {
      textColor = defaultTextStyle.color ?? subTextColor;
    }

    // 이전 및 다음 달 날짜는 토요일·일요일·공휴일 포함 모두 투명도(0.32) 적용해 흐리게 구분
    if (isOutside) {
      textColor = textColor.withValues(alpha: isDark ? 0.28 : 0.35);
    }

    // 선택 테두리 색상: 공휴일 및 일요일(빨간색) > 토요일(파란색) > 평일(보라색)
    Color selectedBorderColor = accentColor;
    if (holidayName != null || isSunday) {
      selectedBorderColor = holidayColor;
    } else if (isSaturday) {
      selectedBorderColor = saturdayColor;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(6.0),
      padding: const EdgeInsets.only(top: 5.0, bottom: 12.0),
      decoration: BoxDecoration(
        color: cellColor,
        borderRadius: BorderRadius.circular(6.0),
        border: isSelected
            ? Border.all(
                color: selectedBorderColor,
                width: 1.5,
              )
            : null,
      ),
      child: Column(
        children: [
          Text(
            '${day.day}',
            style: defaultTextStyle.copyWith(
              color: textColor,
              fontSize: 14.0,
              height: 1.15,
            ),
          ),
          if (holidayName != null)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: Text(
                    holidayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // 연·월 빠른 점프 바텀 시트 (Cupertino 휠 피커)
  void _showYearMonthPicker(
    BuildContext context,
    DateTime currentFocusedDay,
    bool isDark,
    Color accentColor,
  ) {
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final l10n = AppLocalizations.of(context)!;
    DateTime tempPicked = DateTime(
      currentFocusedDay.year,
      currentFocusedDay.month,
      1,
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20.0),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 드래그 핸들 바
              Container(
                height: 4.0,
                width: 40.0,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3A3A46) : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
              const SizedBox(height: 10.0),
              // 상단 헤더 [취소 - 제목 - 확인]
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(
                      l10n.cancel,
                      style: TextStyle(
                        color: mutedTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    l10n.selectYearMonthTitle,
                    style: TextStyle(
                      color: isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87,
                      fontSize: 16.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onMonthJump?.call(tempPicked);
                    },
                    child: Text(
                      l10n.confirm,
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 180.0,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.monthYear,
                  initialDateTime: tempPicked,
                  minimumYear: 2000,
                  maximumYear: 2199,
                  onDateTimeChanged: (newDate) {
                    tempPicked = DateTime(newDate.year, newDate.month, 1);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}