import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/services/holiday_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/category_filter_bar.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';
import 'package:calendar_scheduler/widgets/schedule_card.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class WeeklyScheduleList extends StatefulWidget {
  final DateTime selectedDate;
  final String? selectedFilter;   // null = 전체, 'google' = 구글 일정, '8B5CF6' 등 = 6자리 hex

  const WeeklyScheduleList({
    super.key,
    required this.selectedDate,
    this.selectedFilter,
  });

  @override
  State<WeeklyScheduleList> createState() => _WeeklyScheduleListState();
}

class _WeeklyScheduleListState extends State<WeeklyScheduleList> {
  final Map<DateTime, GlobalKey> _headerKeys = {};

  @override
  void didUpdateWidget(covariant WeeklyScheduleList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 상단 주간 달력에서 선택된 날짜가 바뀌면 해당 날짜 위치로 자동 스크롤
    if (oldWidget.selectedDate != widget.selectedDate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToDate(widget.selectedDate);
      });
    }
  }

  // 특정 날짜 헤더 위치로 부드럽게 스크롤하는 함수
  void _scrollToDate(DateTime date) {
    final normalized = RepeatDateHelper.normalizeDate(date);
    final key = _headerKeys[normalized];
    final targetContext = key?.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: 0.0,   // 해당 날짜 헤더가 리스트 최상단에 오도록 정렬
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final holidayColor = isDark ? const Color(0xFFFF6B6B) : Colors.redAccent;
    final saturdayColor = isDark ? const Color(0xFF64B5F6) : Colors.blueAccent;
    final provider = context.watch<ScheduleProvider>();   // Provider 변경이 있을 때마다 build 함수 재실행
    final weekDays = RepeatDateHelper.getWeekDays(widget.selectedDate);

    // 이번 주 7일 중 선택된 필터에 맞는 일정이 있는 날짜만 수집 (일정이 아예 없으면 안내 문구 표시)
    final daysWithSchedules = weekDays
        .map((day) {
          final filtered = (provider.cache[day] ?? [])
              .where((s) => CategoryFilterBar.matchesFilter(s, widget.selectedFilter))
              .toList();
          return (day: day, schedules: filtered);
        })
        .where((entry) => entry.schedules.isNotEmpty)
        .toList();

    if (daysWithSchedules.isEmpty) {
      return Center(
        child: Text(
          'No schedules for this week!',
          style: TextStyle(
            color: isDark ? darkSubTextColor : Colors.grey.shade500,
            fontSize: 15.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 80.0),   // 우측 하단 + 버튼에 가리지 않게 여백 확보
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: daysWithSchedules.map((entry) {
          final day = entry.day;
          final schedules = entry.schedules;
          final normalizedDay = RepeatDateHelper.normalizeDate(day);
          final isSelectedDay =
              normalizedDay == RepeatDateHelper.normalizeDate(widget.selectedDate);

          // 각 날짜 헤더마다 고유 GlobalKey 할당 (자동 스크롤 타겟용)
          final headerKey =
              _headerKeys.putIfAbsent(normalizedDay, () => GlobalKey());

          // day와 isSelectedDay가 정의된 itemBuilder 내부에서 계산!
          final holidayName = HolidayService.instance.getHolidayName(day);
          final isSunday = day.weekday == DateTime.sunday;
          final isSaturday = day.weekday == DateTime.saturday;

          Color headerDateColor = isSelectedDay ? accentColor : mutedTextColor;
          if (holidayName != null || isSunday) {
            headerDateColor = holidayColor;
          } else if (isSaturday) {
            headerDateColor = saturdayColor;
          }

          return Column(
            key: headerKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 날짜별 소제목 헤더 (탭 시 해당 날짜 선택 + 맨 위로 자동 스크롤)
              Padding(
                padding: const EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 6.0),
                child: Row(
                  children: [
                    Container(
                      height: 6.0,
                      width: 6.0,
                      decoration: BoxDecoration(
                        color: isSelectedDay
                            ? accentColor
                            : (isDark ? Colors.white38 : Colors.grey.shade400),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6.0),
                    Text(
                      DateFormat('MM. dd (E)', 'en_US').format(day),
                      style: TextStyle(
                        color: headerDateColor,
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (holidayName != null) ...[
                      const SizedBox(width: 6.0),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6.0,
                          vertical: 1.0,
                        ),
                        decoration: BoxDecoration(
                          color: holidayColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          holidayName,
                          style: TextStyle(
                            color: holidayColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 6.0),
                    Text(
                      '${schedules.length}',
                      style: TextStyle(
                        color: isDark ? Colors.white38 : Colors.grey.shade500,
                        fontSize: 12.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // 해당 날짜의 일정 카드 리스트
              ...schedules.map((schedule) => _buildScheduleItem(context, provider, schedule)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildScheduleItem(
    BuildContext context,
    ScheduleProvider provider,
    ScheduleModel schedule,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    bool deleteAll = false;

    return Dismissible(
      key: ValueKey(schedule.id),   // 유니크한 키 값
      direction: DismissDirection.endToStart,   // 밀기 방향 (오른쪽에서 왼쪽)
      // 삭제 전 구글 일정 여부 및 반복 일정 여부 확인
      confirmDismiss: (DismissDirection direction) async {
        if (schedule.id.startsWith('google_')) {
          AppSnackBar.showInfo(
            context,
            'Google Calendar events are read-only.',
          );
          return false;   // 카드가 삭제되지 않고 원래 자리로 복귀
        }
        if (!provider.hasMatchingSchedules(schedule)) {
          deleteAll = false;
          return true;
        }

        final result = await AppDialog.showThreeOptions<String>(
          context,
          title: 'Delete Schedule',
          content: 'This looks like a recurring schedule.\n'
              'How would you like to delete it?',
          firstOptionText: 'This only',
          firstOptionValue: 'Single',
          secondOptionText: 'All recurring',
          secondOptionValue: 'All',
        );
        if (result == null) return false;

        deleteAll = (result == 'All');
        return true;
      },
      // 밀었을 때 실행할 함수
      onDismissed: (DismissDirection direction) {
        if (deleteAll) {
          provider.deleteMatchingSchedules(schedule);
        } else {
          provider.deleteSchedule(
            id: schedule.id,
            date: schedule.date,
          );
        }
      },
      // 밀었을 때 뒤편에 보이는 빨간색 삭제 배경
      background: Padding(
        padding: const EdgeInsets.only(
          bottom: 8.0,
          left: 8.0,
          right: 8.0,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: errorColor,
            borderRadius: BorderRadius.circular(8.0),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20.0),
          child: const Icon(
            Icons.delete,
            color: Colors.white,
          ),
        ),
      ),
      // 카드를 탭하면 올라오는 수정 시트
      child: Padding(
        padding: const EdgeInsets.only(
          bottom: 8.0,
          left: 8.0,
          right: 8.0,
        ),
        child: GestureDetector(
          onTap: () {
            if (schedule.id.startsWith('google_')) {
              AppSnackBar.showInfo(
                context,
                'Google Calendar events are read-only!',
              );
              return;
            }
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isDismissible: true,
              isScrollControlled: true,
              builder: (_) => ScheduleBottomSheet(
                selectedDate: schedule.date,
                existingSchedule: schedule,   // 탭한 일정 전달
              ),
            );
          },
          child: ScheduleCard(
            startTime: schedule.startTime,
            endTime: schedule.endTime,
            startMinute: schedule.startMinute,
            endMinute: schedule.endMinute,
            content: schedule.content,
            location: schedule.location,
            memo: schedule.memo,
            tagColor: schedule.id.startsWith('google_')
                ? (isDark ? darkGoogleEventColor : googleEventColor)
                : hexToColor(schedule.colorHex, isDark: isDark),
            isGoogleEvent: schedule.id.startsWith('google_'),
            hasReminder: schedule.reminderMinutes != null,
            isDone: schedule.isDone,
            onToggleDone: () => provider.toggleScheduleDone(schedule),
          ),
        ),
      ),
    );
  }
}