import 'dart:convert';

import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/services/holiday_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';

class HomeWidgetService {
  HomeWidgetService._();
  static final HomeWidgetService instance = HomeWidgetService._();
  // iOS App Group ID (iOS 위젯 확장 시 사용)
  static const String _iOSAppGroupId = 'group.com.example.calendarScheduler';

  Future<void> init() async {
    await HomeWidget.setAppGroupId(_iOSAppGroupId);
  }

  // 한 줄 글자 수를 13자(...)로 제한하는 헬퍼
  String _truncateText(String text, {int maxChars = 13}) {
    final trimmed = text.trim();
    if (trimmed.length <= maxChars) return trimmed;
    return '${trimmed.substring(0, maxChars)}…';
  }

  // 장소가 있을 때만 ' 📍 장소' 문자열을 가로로 붙여주는 헬퍼 (Today 4x2 전용)
  String _formatLineWithLocation(String baseText, String? location) {
    if (location != null && location.trim().isNotEmpty) {
      return '$baseText  📍 ${_truncateText(location, maxChars: 10)}';
    }
    return baseText;
  }

  // 오늘 일정 목록이 변경될 때마다 호출해 바탕화면 위젯 최신화 (4x2 목록형 및 2x1 컴팩트형 동시 갱신)
  Future<void> updateTodaySchedules(List<ScheduleModel> todaySchedules) async {
    final now = DateTime.now();
    final baseDateText = DateFormat('MMM d (E)', 'en_US').format(now);
    final holidayName = HolidayService.instance.getHolidayName(now);
    final detailDateText = holidayName != null && holidayName.trim().isNotEmpty
        ? '$baseDateText · ${_truncateText(holidayName, maxChars: 10)}'
        : baseDateText;

    final nowMinutes = now.hour * 60 + now.minute;

    // 이미 종료된 일정은 제외하고, 진행 중이거나 다가올 일정만 시간순 정렬
    final sorted = todaySchedules.where((s) {
      if (s.isDone) return false;
      final endMinutes = s.endTime * 60 + s.endMinute;
      return endMinutes > nowMinutes;
    }).toList()
      ..sort((a, b) => (a.startTime * 60 + a.startMinute)
          .compareTo(b.startTime * 60 + b.startMinute));

    // 4x2 오늘 일정 위젯용 (최대 6개, 시간 + 제목 + 장소 📍 + 초과 시 '+ N more' 표시)
    final detailItems = sorted.take(6).map((s) {
      final time =
          '${s.startTime.toString().padLeft(2, '0')}:${s.startMinute.toString().padLeft(2, '0')}';
      final shortTitle = _truncateText(s.content, maxChars: 15);
      return _formatLineWithLocation('$time  $shortTitle', s.location);
    }).toList();

    if (sorted.length > 6) {
      detailItems.add('  + ${sorted.length - 6} more');
    }

    // 2x1 컴팩트 위젯용 (최대 3개, 시간 + 제목 + 초과 시 '+ N more' 표시)
    final compactItems = sorted.take(3).map((s) {
      final time =
          '${s.startTime.toString().padLeft(2, '0')}:${s.startMinute.toString().padLeft(2, '0')}';
      return '$time ${_truncateText(s.content, maxChars: 10)}';
    }).toList();

    if (sorted.length > 3) {
      compactItems.add('  + ${sorted.length - 3} more');
    }

    await HomeWidget.saveWidgetData<String>('widget_date', detailDateText);   // Today 4x2 전용 (날짜 + 공휴일)
    await HomeWidget.saveWidgetData<String>('compact_date', baseDateText);   // Compact 2x1 전용 (날짜만)
    await HomeWidget.saveWidgetData<int>('widget_count', sorted.length);
    await HomeWidget.saveWidgetData<String>(
      'compact_items_json',
      jsonEncode(compactItems),
    );
    await HomeWidget.saveWidgetData<String>(
      'widget_items_json',
      jsonEncode(detailItems),
    );

    // 2가지 네이티브 홈 위젯(목록형 및 컴팩트형) 모두 동시 갱신
    await HomeWidget.updateWidget(
      androidName: 'TodayScheduleWidgetProvider',
      iOSName: 'TodayScheduleWidget',
    );
    await HomeWidget.updateWidget(
      androidName: 'CompactScheduleWidgetProvider',
      iOSName: 'CompactScheduleWidget',
    );
  }

  // 이번 주(일~토) 일정 위젯 (요일당 최대 3개, 시간 + 제목 표시 + 초과 시 '+ N more')
  Future<void> updateWeeklySchedules(
    Map<DateTime, List<ScheduleModel>> cache,
  ) async {
    final now = DateTime.now();
    final today = RepeatDateHelper.normalizeDate(now);
    // 이번 주 일요일 ~ 토요일 계산 (Dart weekday : 7 = 일 -> 0, 1 = 월 -> 1 ... 6 = 토 -> 6)
    final sunday = RepeatDateHelper.normalizeDate(
      today.subtract(Duration(days: today.weekday % 7)),
    );
    final saturday = RepeatDateHelper.normalizeDate(
      sunday.add(const Duration(days: 6)),
    );

    final rangeText =
        '${DateFormat('MMM d', 'en_US').format(sunday)} - ${DateFormat('MMM d', 'en_US').format(saturday)}';

    final leftGroups = <String>[];
    final rightGroups = <String>[];
    int totalCount = 0;

    int leftUsedLines = 0;
    int rightUsedLines = 0;
    const int maxLinesPerColumn = 25;   // 왼쪽 및 오른쪽 각 칸당 최대 18줄 제한

    for (int i = 0; i < 7; i++) {
      final day = RepeatDateHelper.normalizeDate(
        sunday.add(Duration(days: i)),
      );
      final daySchedules = [...(cache[day] ?? [])]
        ..sort((a, b) => (a.startTime * 60 + a.startMinute)
            .compareTo(b.startTime * 60 + b.startMinute));

      if (daySchedules.isEmpty) continue;
      totalCount += daySchedules.length;

      final isLeft = i < 4;
      final currentGroups = isLeft ? leftGroups : rightGroups;
      int usedLines = isLeft ? leftUsedLines : rightUsedLines;

      // 그룹 사이 빈 줄(1줄) + 날짜 헤더(1줄) + 최소 일정 1줄 공간 확인
      final headerCost = (currentGroups.isEmpty ? 0 : 1) + 1;
      if (usedLines + headerCost + 1 > maxLinesPerColumn) continue;

      final dayHeader = '▸ ${DateFormat('E d', 'en_US').format(day)}';
      final groupLines = <String>[dayHeader];
      usedLines += headerCost;

      int shownInDay = 0;
      // 요일(하루)당 최대 3개 일정까지 표시 (2칸 들여쓰기)
      for (final s in daySchedules.take(3)) {
        final hasMoreAfter = (shownInDay + 1) < daySchedules.length;
        // 뒤에 더 남은 일정이 있다면 '+ N more' 1줄 자리까지 미리 확보
        final cost = hasMoreAfter ? 2 : 1;
        if (usedLines + cost <= maxLinesPerColumn) {
          final time =
              '${s.startTime.toString().padLeft(2, '0')}:${s.startMinute.toString().padLeft(2, '0')}';
          groupLines.add('  • $time ${_truncateText(s.content)}');
          shownInDay++;
          usedLines++;
        } else {
          break;
        }
      }

      if (daySchedules.length > shownInDay) {
        groupLines.add('    + ${daySchedules.length - shownInDay} more');
        usedLines++;
      }

      // i: 0~3 (일~수) -> 왼쪽 칸, 4~6 (목~토) -> 오른쪽 칸
      currentGroups.add(groupLines.join('\n'));
      if (isLeft) {
        leftUsedLines = usedLines;
      } else {
        rightUsedLines = usedLines;
      }
    }

    await HomeWidget.saveWidgetData<String>('weekly_range', rangeText);
    await HomeWidget.saveWidgetData<int>('weekly_count', totalCount);
    await HomeWidget.saveWidgetData<String>(
      'weekly_left_json',
      jsonEncode(leftGroups),
    );
    await HomeWidget.saveWidgetData<String>(
      'weekly_right_json',
      jsonEncode(rightGroups),
    );

    await HomeWidget.updateWidget(
      androidName: 'WeeklyScheduleWidgetProvider',
      iOSName: 'WeeklyScheduleWidget',
    );
  }

  // 로그아웃 및 탈퇴 시 위젯 초기화
  Future<void> clear() async {
    await HomeWidget.saveWidgetData<String>('widget_date', '');   // Today 4x2 전용 (날짜 + 공휴일)
    await HomeWidget.saveWidgetData<String>('compact_date', '');   // Compact 2x1 전용 (날짜만)
    await HomeWidget.saveWidgetData<int>('widget_count', 0);
    await HomeWidget.saveWidgetData<String>('compact_items_json', '[]');
    await HomeWidget.saveWidgetData<String>('widget_items_json', '[]');

    await HomeWidget.saveWidgetData<String>('weekly_range', '');
    await HomeWidget.saveWidgetData<int>('weekly_count', 0);
    await HomeWidget.saveWidgetData<String>('weekly_left_json', '[]');
    await HomeWidget.saveWidgetData<String>('weekly_right_json', '[]');

    await HomeWidget.updateWidget(
      androidName: 'TodayScheduleWidgetProvider',
      iOSName: 'TodayScheduleWidget',
    );
    await HomeWidget.updateWidget(
      androidName: 'CompactScheduleWidgetProvider',
      iOSName: 'CompactScheduleWidget',
    );
    await HomeWidget.updateWidget(
      androidName: 'WeeklyScheduleWidgetProvider',
      iOSName: 'WeeklyScheduleWidget',
    );
  }
}