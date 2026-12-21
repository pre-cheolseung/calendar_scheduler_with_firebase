import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/providers/schedule_provider.dart';
import 'package:calendar_scheduler/providers/theme_provider.dart';
import 'package:calendar_scheduler/services/holiday_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';
import 'package:calendar_scheduler/widgets/category_filter_bar.dart';
import 'package:calendar_scheduler/widgets/schedule_item_tile.dart';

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
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // 월간 -> 주간 모드로 처음 전환될 때도 현재 선택된 날짜 위치로 즉시 스크롤
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToDate(widget.selectedDate);
    });
  }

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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final mutedTextColor = isDark ? darkSubTextColor : subTextColor;
    final holidayColor = isDark ? const Color(0xFFFF6B6B) : Colors.redAccent;
    final saturdayColor = isDark ? const Color(0xFF64B5F6) : Colors.blueAccent;
    final l10n = AppLocalizations.of(context)!;
    final localeStr = l10n.localeName == 'ko' ? 'ko_KR' : 'en_US';
    final provider = context.watch<ScheduleProvider>();   // Provider 변경이 있을 때마다 build 함수 재실행
    final startWeekOnMonday = context.watch<ThemeProvider>().startWeekOnMonday;
    final weekDays = RepeatDateHelper.getWeekDays(
      widget.selectedDate,
      startOnMonday: startWeekOnMonday,
    );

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
          l10n.noSchedulesForWeek,
          style: TextStyle(
            color: isDark ? darkSubTextColor : Colors.grey.shade500,
            fontSize: 15.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      controller: _scrollController,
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
                      DateFormat('MM. dd (E)', localeStr).format(day),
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
                    const Spacer(),
                    Tooltip(
                      message: l10n.copyDaySchedulesTooltip,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime(day.year, day.month, day.day),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked == null || !context.mounted) return;

                          try {
                            final copiedCount = await context
                                .read<ScheduleProvider>()
                                .duplicateDaySchedules(
                                  sourceDate: day,
                                  targetDate: picked,
                                );
                            if (!context.mounted) return;
                            AppSnackBar.showSuccess(
                              context,
                              l10n.daySchedulesCopied(copiedCount),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            AppSnackBar.showError(context, '$e');
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6.0,
                            vertical: 2.0,
                          ),
                          child: Icon(
                            Icons.content_copy_rounded,
                            color: mutedTextColor,
                            size: 15.0,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // 해당 날짜의 일정 카드 리스트
              ...schedules.map(
                (schedule) => ScheduleItemTile(
                  schedule: schedule,
                  targetDate: schedule.date,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // 특정 날짜 헤더 위치로 부드럽게 스크롤하는 함수
  void _scrollToDate(DateTime date) {
    if (!mounted || !_scrollController.hasClients) return;

    final normalized = RepeatDateHelper.normalizeDate(date);
    final targetContext = _headerKeys[normalized]?.currentContext;
    if (targetContext == null) return;

    final targetBox = targetContext.findRenderObject() as RenderBox?;
    final scrollBox =
        _scrollController.position.context.storageContext.findRenderObject()
            as RenderBox?;
    if (targetBox == null || scrollBox == null) return;

    // 현재 스크롤 위치 기준으로 타겟 헤더까지의 정확한 Y 거리 계산
    final dy = targetBox.localToGlobal(Offset.zero, ancestor: scrollBox).dy;
    final targetOffset = (_scrollController.offset + dy).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }
}