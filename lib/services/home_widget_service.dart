import 'dart:convert';
import 'dart:ui';

import 'package:calendar_scheduler/l10n/app_localizations.dart';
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

  // BuildContext 없이 현재 기기 언어에 맞는 AppLocalizations 반환
  // AppLocalizations get _l10n {
  //   final locale = PlatformDispatcher.instance.locale;
  //   final supported = AppLocalizations.supportedLocales.any(
  //     (l) => l.languageCode == locale.languageCode,
  //   );
  //   return lookupAppLocalizations(
  //     supported ? Locale(locale.languageCode) : const Locale('en'),
  //   );
  // }

  // bool get _isKo =>
  //     PlatformDispatcher.instance.locale.languageCode.toLowerCase() == 'ko';

  Locale? _appLocale;

  // 앱에서 언어를 변경하거나 앱 시작 시 호출
  void setLocale(Locale? locale) {
    _appLocale = locale;
  }

  Locale get _effectiveLocale {
    final locale = _appLocale ?? PlatformDispatcher.instance.locale;
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == locale.languageCode,
    );
    return supported ? Locale(locale.languageCode) : const Locale('en');
  }

  AppLocalizations get _l10n => lookupAppLocalizations(_effectiveLocale);

  bool get _isKo => _effectiveLocale.languageCode.toLowerCase() == 'ko';

  List<ScheduleModel>? _lastTodaySchedules;
  Map<DateTime, List<ScheduleModel>>? _lastWeeklyCache;

  // 언어 변경 시 마지막 데이터를 새 언어로 즉시 위젯에 재반영
  Future<void> refreshWithCurrentLocale() async {
    if (_lastTodaySchedules != null) {
      await updateTodaySchedules(_lastTodaySchedules!);
    }
    if (_lastWeeklyCache != null) {
      await updateWeeklySchedules(_lastWeeklyCache!);
    }
  }

  // 한 줄 글자 수를 maxChars(...)로 제한하는 헬퍼
  String _truncateText(String text, {int maxChars = 13}) {
    final trimmed = text.trim();
    if (trimmed.length <= maxChars) return trimmed;
    return '${trimmed.substring(0, maxChars)}…';
  }

  // 장소가 있을 때만 ' (장소)' 문자열을 붙여주는 헬퍼 (Today 4x2 전용)
  String _formatLineWithLocation(String baseText, String? location) {
    if (location != null && location.trim().isNotEmpty) {
      return '$baseText (${_truncateText(location, maxChars: 10)})';
    }
    return baseText;
  }

  // 특정 날짜(targetDay) 기준 일정의 시간 및 상태 라벨 반환
  String _formatScheduleTimeLabel(
    ScheduleModel s,
    DateTime targetDay,
    AppLocalizations l10n,
  ) {
    final target = DateTime.utc(targetDay.year, targetDay.month, targetDay.day);
    final start = DateTime.utc(s.date.year, s.date.month, s.date.day);
    final end = s.effectiveEndDate;

    final startText =
        '${s.startTime.toString().padLeft(2, '0')}:${s.startMinute.toString().padLeft(2, '0')}';
    final endText =
        '${s.endTime.toString().padLeft(2, '0')}:${s.endMinute.toString().padLeft(2, '0')}';

    if (s.isAllDay) return l10n.widgetAllDay;

    if (s.isMultiDay) {
      if (target.isAtSameMomentAs(start)) {
        return '$startText ~';
      } else if (target.isAtSameMomentAs(end)) {
        return '~ $endText';
      } else {
        return l10n.widgetAllDay;
      }
    }

    return startText;
  }

  // 오늘 기준으로 이미 종료되었는지 판별할 때 사용할 종료 분(minutes)
  int _effectiveEndMinutesForDay(ScheduleModel s, DateTime targetDay) {
    if (s.isAllDay) return 24 * 60;
    final target = DateTime.utc(targetDay.year, targetDay.month, targetDay.day);
    if (s.effectiveEndDate.isAfter(target)) return 24 * 60;
    return s.endTime * 60 + s.endMinute;
  }

  // 정렬용 분(minutes): 종일/중간날/마지막날(~ 17:00)은 상단, 첫째날/단일일정은 시작 시각 순
  int _sortKeyMinutesForDay(ScheduleModel s, DateTime targetDay) {
    if (s.isAllDay) return -2;
    if (s.isMultiDay) {
      final target = DateTime.utc(targetDay.year, targetDay.month, targetDay.day);
      final start = DateTime.utc(s.date.year, s.date.month, s.date.day);
      if (!target.isAtSameMomentAs(start)) return -1;
    }
    return s.startTime * 60 + s.startMinute;
  }

  // 오늘 일정 목록이 변경될 때마다 호출해 바탕화면 위젯 최신화 (4x2 목록형 및 2x1 컴팩트형 동시 갱신)
  Future<void> updateTodaySchedules(List<ScheduleModel> todaySchedules) async {
    _lastTodaySchedules = todaySchedules;
    final now = DateTime.now();
    final l10n = _l10n;
    final isKo = _isKo;

    final baseDateText = isKo
        ? DateFormat('M월 d일 (E)', 'ko_KR').format(now)
        : DateFormat('MMM d (E)', 'en_US').format(now);
    final holidayName = HolidayService.instance.getHolidayName(now);
    final hasHoliday = holidayName != null && holidayName.trim().isNotEmpty;
    final String todayDayType;
    if (hasHoliday || now.weekday == DateTime.sunday) {
      todayDayType = 'sunday';
    } else if (now.weekday == DateTime.saturday) {
      todayDayType = 'saturday';
    } else {
      todayDayType = 'normal';
    }
    final detailDateText = holidayName != null && holidayName.trim().isNotEmpty
        ? '$baseDateText · ${_truncateText(holidayName, maxChars: 10)}'
        : baseDateText;

    final nowMinutes = now.hour * 60 + now.minute;

    // 이미 종료된 일정은 제외하고, 진행 중이거나 다가올 일정만 시간순 정렬
    final sorted = todaySchedules.where((s) {
      if (s.isDone) return false;
      return _effectiveEndMinutesForDay(s, now) > nowMinutes;
    }).toList()
      ..sort((a, b) =>
          _sortKeyMinutesForDay(a, now).compareTo(_sortKeyMinutesForDay(b, now)));

    // 4x2 오늘 일정 위젯용 (최대 6개, 시간 + 제목 + 장소 📍 + 초과 시 '+ N more' 표시)
    final detailItems = sorted.take(6).map((s) {
      final timeLabel = _formatScheduleTimeLabel(s, now, l10n);
      final shortTitle = _truncateText(s.content, maxChars: 15);
      return _formatLineWithLocation('$timeLabel  ·  $shortTitle', s.location);
    }).toList();

    if (sorted.length > 6) {
      detailItems.add('  ${l10n.widgetMoreCount(sorted.length - 6)}');
    }

    // 2x1 컴팩트 위젯용 (최대 3개, 시간 + 제목 + 초과 시 '+ N more' 표시)
    final compactItems = sorted.take(3).map((s) {
      final timeLabel = _formatScheduleTimeLabel(s, now, l10n);
      return '$timeLabel · ${_truncateText(s.content, maxChars: 8)}';
    }).toList();

    if (sorted.length > 3) {
      compactItems.add('  ${l10n.widgetMoreCount(sorted.length - 3)}');
    }

    await HomeWidget.saveWidgetData<String>('today_day_type', todayDayType);
    await HomeWidget.saveWidgetData<String>('widget_date', detailDateText);   // Today 4x2 전용 (날짜 + 공휴일)
    await HomeWidget.saveWidgetData<String>('compact_date', baseDateText);   // Compact 2x1 전용 (날짜만)
    await HomeWidget.saveWidgetData<int>('widget_count', sorted.length);
    await HomeWidget.saveWidgetData<String>(
      'widget_count_text',
      l10n.widgetScheduleCount(sorted.length),
    );
    await HomeWidget.saveWidgetData<String>(
      'widget_empty_text',
      l10n.widgetNoTodaySchedules,
    );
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
    _lastWeeklyCache = cache;
    final now = DateTime.now();
    final l10n = _l10n;
    final isKo = _isKo;
    final today = RepeatDateHelper.normalizeDate(now);
    // 이번 주 일요일 ~ 토요일 계산 (Dart weekday : 7 = 일 -> 0, 1 = 월 -> 1 ... 6 = 토 -> 6)
    final sunday = RepeatDateHelper.normalizeDate(
      today.subtract(Duration(days: today.weekday % 7)),
    );
    final saturday = RepeatDateHelper.normalizeDate(
      sunday.add(const Duration(days: 6)),
    );

    final rangeText = isKo
        ? '${DateFormat('M월 d일', 'ko_KR').format(sunday)} - ${DateFormat('M월 d일', 'ko_KR').format(saturday)}'
        : '${DateFormat('MMM d', 'en_US').format(sunday)} - ${DateFormat('MMM d', 'en_US').format(saturday)}';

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
        ..sort((a, b) =>
            _sortKeyMinutesForDay(a, day).compareTo(_sortKeyMinutesForDay(b, day)));

      if (daySchedules.isEmpty) continue;
      totalCount += daySchedules.length;

      final isLeft = i < 4;
      final currentGroups = isLeft ? leftGroups : rightGroups;
      int usedLines = isLeft ? leftUsedLines : rightUsedLines;

      // 그룹 사이 빈 줄(1줄) + 날짜 헤더(1줄) + 최소 일정 1줄 공간 확인
      final headerCost = (currentGroups.isEmpty ? 0 : 1) + 1;
      if (usedLines + headerCost + 1 > maxLinesPerColumn) continue;

      final dayHeader = isKo
          ? '▸ ${DateFormat('E d일', 'ko_KR').format(day)}'
          : '▸ ${DateFormat('E d', 'en_US').format(day)}';
      final groupLines = <String>[dayHeader];
      usedLines += headerCost;

      int shownInDay = 0;
      // 요일(하루)당 최대 3개 일정까지 표시 (2칸 들여쓰기)
      for (final s in daySchedules.take(3)) {
        final hasMoreAfter = (shownInDay + 1) < daySchedules.length;
        // 뒤에 더 남은 일정이 있다면 '+ N more' 1줄 자리까지 미리 확보
        final cost = hasMoreAfter ? 2 : 1;
        if (usedLines + cost <= maxLinesPerColumn) {
          final timeLabel = _formatScheduleTimeLabel(s, day, l10n);
          groupLines.add(
            '   $timeLabel · ${_truncateText(s.content, maxChars: 11)}',
          );
          shownInDay++;
          usedLines++;
        } else {
          break;
        }
      }

      if (daySchedules.length > shownInDay) {
        groupLines.add('     ${l10n.widgetMoreCount(daySchedules.length - shownInDay)}');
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
      'weekly_count_text',
      l10n.widgetScheduleCount(totalCount),
    );
    await HomeWidget.saveWidgetData<String>(
      'weekly_empty_left',
      l10n.widgetNoWeeklyLeft,
    );
    await HomeWidget.saveWidgetData<String>(
      'weekly_empty_right',
      l10n.widgetNoWeeklyRight,
    );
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
    final l10n = _l10n;
    await HomeWidget.saveWidgetData<String>('widget_date', '');   // Today 4x2 전용 (날짜 + 공휴일)
    await HomeWidget.saveWidgetData<String>('compact_date', '');   // Compact 2x1 전용 (날짜만)
    await HomeWidget.saveWidgetData<int>('widget_count', 0);
    await HomeWidget.saveWidgetData<String>(
      'widget_empty_text',
      l10n.widgetNoTodaySchedules,
    );
    await HomeWidget.saveWidgetData<String>('compact_items_json', '[]');
    await HomeWidget.saveWidgetData<String>('widget_items_json', '[]');

    await HomeWidget.saveWidgetData('weekly_range', '');
    await HomeWidget.saveWidgetData('weekly_count', 0);
    await HomeWidget.saveWidgetData(
      'weekly_count_text',
      l10n.widgetScheduleCount(0),
    );
    await HomeWidget.saveWidgetData(
      'weekly_empty_left',
      l10n.widgetNoWeeklyLeft,
    );
    await HomeWidget.saveWidgetData(
      'weekly_empty_right',
      l10n.widgetNoWeeklyRight,
    );
    await HomeWidget.saveWidgetData('weekly_left_json', '[]');
    await HomeWidget.saveWidgetData('weekly_right_json', '[]');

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