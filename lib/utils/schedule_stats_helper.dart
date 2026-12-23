import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

class ScheduleStatsHelper {
  // 등록된 모든 D-Day 일정을 다가오는 순으로 반환 (오늘, 미래 오름차순 -> 과거 내림차순)
  static List<ScheduleModel> getDdaySchedules(
    Map<DateTime, List<ScheduleModel>> cache,
  ) {
    final today = RepeatDateHelper.normalizeDate(DateTime.now());   // 선택한 날짜
    final Set<String> seenIds = {};
    final List<ScheduleModel> upcoming = [];
    final List<ScheduleModel> past = [];

    for (final list in cache.values) {
      for (final s in list) {
        if (!s.isDday || !seenIds.add(s.id)) continue;
        final d = RepeatDateHelper.normalizeDate(s.date);
        if (d.isBefore(today)) {
          past.add(s);
        } else {
          upcoming.add(s);
        }
      }
    }

    upcoming.sort((a, b) => a.date.compareTo(b.date));
    past.sort((a, b) => b.date.compareTo(a.date));
    return [...upcoming, ...past];
  }

  // 특정 월의 완료된 일정 수, 전체 일정 수 반환
  static ({int completed, int total}) getMonthlyCompletionStats(
    Map<DateTime, List<ScheduleModel>> cache,
    DateTime month,
  ) {
    int total = 0;
    int completed = 0;
    final Set<String> seenIds = {};

    cache.forEach((date, list) {
      if (date.year == month.year && date.month == month.month) {
        for (final s in list) {
          if (!seenIds.add(s.id)) continue;
          total++;
          if (s.isDone) completed++;
        }
      }
    });

    return (completed: completed, total: total);
  }

  // 특정 월의 상세 통계 반환
  static ({
    int total,
    int completed,
    Map<String, int> categoryCounts,
    int googleCount,
  }) getMonthlyDetailedStats(
    Map<DateTime, List<ScheduleModel>> cache,
    DateTime month,
  ) {
    int total = 0;
    int completed = 0;
    int googleCount = 0;
    final Map<String, int> categoryCounts = {};
    final Set<String> seenIds = {};

    cache.forEach((date, list) {
      if (date.year == month.year && date.month == month.month) {
        for (final s in list) {
          if (!seenIds.add(s.id)) continue;
          total++;
          if (s.isDone) completed++;
          if (s.id.startsWith('google_')) {
            googleCount++;
          } else {
            final hex = colorToHex(hexToColor(s.colorHex));
            categoryCounts[hex] = (categoryCounts[hex] ?? 0) + 1;
          }
        }
      }
    });

    return (
      total: total,
      completed: completed,
      categoryCounts: categoryCounts,
      googleCount: googleCount,
    );
  }
}