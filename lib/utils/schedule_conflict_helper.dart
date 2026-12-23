import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

class ScheduleConflictHelper {
  // 지정된 날짜 및 시간 구간과 겹치는 기존 일정 목록 반환 (없으면 빈 리스트)
  static List<ScheduleModel> findOverlappingSchedules({
    required Map<DateTime, List<ScheduleModel>> cache,
    required DateTime startDate,
    required DateTime endDate,
    required int startTime,
    required int startMinute,
    required int endTime,
    required int endMinute,
    String? excludeId,
  }) {
    final normStart = RepeatDateHelper.normalizeDate(startDate);
    final normEnd = RepeatDateHelper.normalizeDate(endDate);

    final targetStart = DateTime.utc(
      normStart.year,
      normStart.month,
      normStart.day,
      startTime,
      startMinute,
    );
    final targetEnd = DateTime.utc(
      normEnd.year,
      normEnd.month,
      normEnd.day,
      endTime,
      endMinute,
    );

    if (!targetEnd.isAfter(targetStart)) return [];

    final List<ScheduleModel> conflicts = [];
    final Set<String> seenIds = {};
    final totalDays = normEnd.difference(normStart).inDays.clamp(0, 365);

    for (int i = 0; i <= totalDays; i++) {
      final day = DateTime.utc(normStart.year, normStart.month, normStart.day + i);
      final daySchedules = cache[day] ?? [];

      for (final s in daySchedules) {
        if (s.isAllDay) continue;
        if (excludeId != null && s.id == excludeId) continue;
        if (!seenIds.add(s.id)) continue;

        final sStartDay = RepeatDateHelper.normalizeDate(s.date);
        final sEndDay = s.effectiveEndDate;

        final existingStart = DateTime.utc(
          sStartDay.year,
          sStartDay.month,
          sStartDay.day,
          s.startTime,
          s.startMinute,
        );
        final existingEnd = DateTime.utc(
          sEndDay.year,
          sEndDay.month,
          sEndDay.day,
          s.endTime,
          s.endMinute,
        );

        // 두 시간 구간이 겹치는지 판별: (A시작 < B종료) && (A종료 > B시작)
        if (targetStart.isBefore(existingEnd) && targetEnd.isAfter(existingStart)) {
          conflicts.add(s);
        }
      }
    }

    return conflicts;
  }
}