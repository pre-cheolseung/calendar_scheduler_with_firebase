import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/widgets/schedule_bottom_sheet.dart';

class DailyTimelineView extends StatefulWidget {
  final DateTime selectedDate;
  final List<ScheduleModel> schedules;

  const DailyTimelineView({
    super.key,
    required this.selectedDate,
    required this.schedules,
  });

  @override
  State<DailyTimelineView> createState() => _DailyTimelineViewState();
}

class _DailyTimelineViewState extends State<DailyTimelineView> {
  static const double _hourHeight = 56.0;
  static const double _leftAxisWidth = 48.0;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToInitialHour());
  }

  @override
  void didUpdateWidget(covariant DailyTimelineView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToInitialHour());
    }
  }

  void _scrollToInitialHour() {
    if (!mounted || !_scrollController.hasClients) return;
    final now = DateTime.now();
    final isToday = widget.selectedDate.year == now.year &&
        widget.selectedDate.month == now.month &&
        widget.selectedDate.day == now.day;

    final timed = widget.schedules.where((s) => !s.isAllDay).toList();
    int targetHour = 8;
    if (isToday) {
      targetHour = (now.hour - 1).clamp(0, 18);
    } else if (timed.isNotEmpty) {
      targetHour = (timed.first.startTime - 1).clamp(0, 18);
    }

    final offset = (targetHour * _hourHeight).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );
    _scrollController.animateTo(
      offset,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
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
    final mutedColor = isDark ? darkSubTextColor : subTextColor;
    final gridLineColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.grey.shade200;
    final l10n = AppLocalizations.of(context)!;

    final allDaySchedules = widget.schedules.where((s) => s.isAllDay).toList();
    final timedSchedules = widget.schedules.where((s) => !s.isAllDay).toList();

    final now = DateTime.now();
    final isToday = widget.selectedDate.year == now.year &&
        widget.selectedDate.month == now.month &&
        widget.selectedDate.day == now.day;
    final nowTop = ((now.hour * 60 + now.minute) / 60.0) * _hourHeight;

    return Column(
      children: [
        // 상단 종일 일정 바 (있을 때만 표시)
        if (allDaySchedules.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16.0, 6.0, 16.0, 8.0),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: gridLineColor)),
            ),
            child: Wrap(
              spacing: 6.0,
              runSpacing: 6.0,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.timelineAllDaySection,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                ...allDaySchedules.map((s) {
                  final isGoogle = s.id.startsWith('google_');
                  final tagColor = isGoogle
                      ? (isDark ? darkGoogleEventColor : googleEventColor)
                      : hexToColor(s.colorHex, isDark: isDark);
                  return GestureDetector(
                    onTap: () => _openEditSheet(context, s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 4.0,
                      ),
                      decoration: BoxDecoration(
                        color: tagColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(
                          color: tagColor.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        s.content,
                        style: TextStyle(
                          color: tagColor,
                          decoration: s.isDone ? TextDecoration.lineThrough : null,
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        // 00시 ~ 24시 세로 시간표 영역
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12.0, 12.0, 16.0, 88.0),
            child: SizedBox(
              height: _hourHeight * 24 + 12.0,
              child: Stack(
                children: [
                  // 00시 ~ 24시 가로 눈금선 및 좌측 시간 텍스트
                  for (int hour = 0; hour <= 24; hour++)
                    Positioned(
                      top: hour * _hourHeight,
                      left: 0,
                      right: 0,
                      child: Row(
                        children: [
                          SizedBox(
                            width: _leftAxisWidth,
                            child: Text(
                              '${hour.toString().padLeft(2, '0')}:00',
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 11.0,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              color: gridLineColor,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  // 시간별 일정 블록 배치
                  ...timedSchedules.map((s) => _buildEventBlock(context, s, isDark)),
                  // 오늘 날짜일 때 현재 시각 빨간색 인디케이터 라인
                  if (isToday)
                    Positioned(
                      top: nowTop + 6.0,
                      left: _leftAxisWidth - 4.0,
                      right: 0,
                      child: Row(
                        children: [
                          Container(
                            height: 8.0,
                            width: 8.0,
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Container(
                              color: accentColor,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEventBlock(
    BuildContext context,
    ScheduleModel schedule,
    bool isDark,
  ) {
    final isGoogle = schedule.id.startsWith('google_');
    final tagColor = isGoogle
        ? (isDark ? darkGoogleEventColor : googleEventColor)
        : hexToColor(schedule.colorHex, isDark: isDark);

    // 현재 선택된 날짜 기준 시작·종료 분(0 ~ 1440) 계산 (다일 및 야간 일정 대응)
    final current = RepeatDateHelper.normalizeDate(widget.selectedDate);
    final sDay = RepeatDateHelper.normalizeDate(schedule.date);
    final eDay = schedule.effectiveEndDate;

    int startMin = schedule.startTime * 60 + schedule.startMinute;
    int endMin = schedule.endTime * 60 + schedule.endMinute;

    if (schedule.isMultiDay) {
      if (current == sDay) {
        endMin = 24 * 60;
      } else if (current == eDay) {
        startMin = 0;
      } else {
        startMin = 0;
        endMin = 24 * 60;
      }
    }

    final durationMin = (endMin - startMin).clamp(25, 24 * 60);
    final top = (startMin / 60.0) * _hourHeight + 6.0;
    final height = (durationMin / 60.0) * _hourHeight;

    final timeLabel =
        '${schedule.startTime.toString().padLeft(2, '0')}:${schedule.startMinute.toString().padLeft(2, '0')}'
        ' - '
        '${schedule.endTime.toString().padLeft(2, '0')}:${schedule.endMinute.toString().padLeft(2, '0')}';

    return Positioned(
      top: top,
      left: _leftAxisWidth + 6.0,
      right: 0,
      height: height - 2.0,
      child: GestureDetector(
        onTap: () => _openEditSheet(context, schedule),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10.0,
            vertical: 4.0,
          ),
          decoration: BoxDecoration(
            color: tagColor.withValues(alpha: isDark ? 0.24 : 0.15),
            borderRadius: BorderRadius.circular(8.0),
            border: Border(
              left: BorderSide(
                color: tagColor,
                width: 3.5,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                schedule.content,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  decoration: schedule.isDone ? TextDecoration.lineThrough : null,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (height >= 40.0)
              Text(
                schedule.location != null && schedule.location!.isNotEmpty
                    ? '$timeLabel · ${schedule.location}'
                    : timeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: tagColor,
                  fontSize: 11.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEditSheet(BuildContext context, ScheduleModel schedule) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      isScrollControlled: true,
      builder: (_) => ScheduleBottomSheet(
        selectedDate: widget.selectedDate,
        existingSchedule: schedule,
      ),
    );
  }
}