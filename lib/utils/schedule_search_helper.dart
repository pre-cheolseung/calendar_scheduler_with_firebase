import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';

// 캐시된 일정 목록에서 검색 및 반복 일정 판별을 수행하는 순수 헬퍼
class ScheduleSearchHelper {
  ScheduleSearchHelper._();

  // 키워드가 포함된 일정 검색 (날짜순 -> 시작 시간순 정렬, 연속 일정 중복 제거)
  static List<ScheduleModel> search(
    Map<DateTime, List<ScheduleModel>> cache,
    String query,
  ) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return [];

    final List<ScheduleModel> results = [];
    final Set<String> seenIds = {};

    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (!seenIds.add(item.id)) continue;   // 연속 일정 중복 노출 차단

        final matchesContent = item.content.toLowerCase().contains(trimmed);
        final matchesLocation =
            item.location?.toLowerCase().contains(trimmed) ?? false;
        final matchesMemo =
            item.memo?.toLowerCase().contains(trimmed) ?? false;
        final matchesChecklist = item.checklist
            .any((c) => c.title.toLowerCase().contains(trimmed));

        if (matchesContent ||
            matchesLocation ||
            matchesMemo ||
            matchesChecklist) {
          results.add(item);
        }
      }
    }

    // 날짜순에서 시작 시간순으로 정렬
    results.sort((a, b) {
      final dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) return dateCompare;
      return (a.startTime * 60 + a.startMinute)
          .compareTo(b.startTime * 60 + b.startMinute);
    });

    return results;
  }

  // 시간과 내용이 동일한 다른 일정이 2개 이상 있는지 확인 (반복 일정 여부 판별)
  static bool hasMatchingSchedules(
    Map<DateTime, List<ScheduleModel>> cache,
    ScheduleModel target,
  ) {
    // 반복 주기가 명시된 일정이면 무조건 반복 일정
    if (target.repeatType != RepeatType.none) return true;

    // 구버전 데이터 호환: repeatType 필드가 없더라도 시간 및 내용이 같은 일정이 2개 이상이면 반복 일정
    final Set<String> seenIds = {};
    int matchCount = 0;
    
    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (!seenIds.add(item.id)) continue;   // 연속 일정이 자기 자신과 중복 카운트되는 현상 방지
        if (item.startTime == target.startTime &&
            item.endTime == target.endTime &&
            item.startMinute == target.startMinute &&
            item.endMinute == target.endMinute &&
            item.content == target.content) {
          matchCount++;
          if (matchCount >= 2) return true;
        }
      }
    }
    return false;
  }
}