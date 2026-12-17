import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';

// 날짜 정규화, 정렬, 반복 계산
class RepeatDateHelper {
  // Cache 키와 100% 일치하도록 DateTime.utc(년, 월, 일)로 날짜 정규화
  static DateTime normalizeDate(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  // 시작 시간순(같으면 종료 시간순)으로 정렬
  // 정각 단위 시간 지원
  // static List<ScheduleModel> sortSchedules(List<ScheduleModel> schedules) {
  //   return schedules
  //     ..sort((a, b) {
  //       final startCompare = a.startTime.compareTo(b.startTime);
  //       if (startCompare != 0) return startCompare;
  //       return a.endTime.compareTo(b.endTime);
  //     });
  // }
  // 분 단위 시간 지원
  static List<ScheduleModel> sortSchedules(List<ScheduleModel> list) {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final nowMinutes = now.hour * 60 + now.minute;

    int getGroupPriority(ScheduleModel s) {
      // 완료 체크된 일정은 무조건 최하단 (그룹 2)
      if (s.isDone) return 2;

      // 오늘 날짜인 경우, 이미 종료 시간이 지난 일정은 중간으로 내림 (그룹 1)
      final sDate = normalizeDate(s.date);
      if (sDate.isAtSameMomentAs(today)) {
        final endMinutes = s.endTime * 60 + s.endMinute;
        if (endMinutes <= nowMinutes) return 1;
      }

      // 진행 중이거나 앞으로 다가올 일정 (및 다른 날짜의 미완료 일정)은 최상단 (그룹 0)
      return 0;
    }

    final sorted = [...list];
    sorted.sort((a, b) {
      // 완료 여부가 다르면 미완료(false)가 위, 완료(true)가 아래로 이동
      final groupCompare = getGroupPriority(a).compareTo(getGroupPriority(b));
      if (groupCompare != 0) return groupCompare;
      
      // 같은 그룹 내에서는 시작 시간순 정렬
      final startCompare = (a.startTime * 60 + a.startMinute)
          .compareTo(b.startTime * 60 + b.startMinute);
      if (startCompare != 0) return startCompare;
      // 시작 시간이 같으면 종료 시간순 정렬
      return (a.endTime * 60 + a.endMinute)
          .compareTo(b.endTime * 60 + b.endMinute);
    });
    return sorted;
  }

  // 시작일부터 종료일까지 반복 주기에 맞는 날짜 리스트 생성
  static List<DateTime> generateRepeatDates({
    required DateTime startDate,
    required DateTime endDate,
    required RepeatType repeatType,
  }) {
    final List<DateTime> dates = [];
    final start = normalizeDate(startDate);
    final end = normalizeDate(endDate);

    DateTime current = start;
    int monthOffset = 0;
    int yearOffset = 0;

    while (!current.isAfter(end)) {
      if (repeatType == RepeatType.weekdays) {
        // 월요일(1) ~ 금요일(5)인 경우만 추가
        if (current.weekday >= DateTime.monday &&
            current.weekday <= DateTime.friday) {
          dates.add(current);
        }
        current = DateTime.utc(current.year, current.month, current.day + 1);
      } else if (repeatType == RepeatType.daily) {
        dates.add(current);
        current = DateTime.utc(current.year, current.month, current.day + 1);
      } else if (repeatType == RepeatType.weekly) {
        dates.add(current);
        current = DateTime.utc(current.year, current.month, current.day + 7);
      } else if (repeatType == RepeatType.monthly) {
        dates.add(current);
        monthOffset++;
        final targetYear = start.year + (start.month + monthOffset - 1) ~/ 12;
        final targetMonth = (start.month + monthOffset - 1) % 12 + 1;
        final lastDayOfTargetMonth =
            DateTime.utc(targetYear, targetMonth + 1, 0).day;
        final clampedDay =
            start.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : start.day;

        current = DateTime.utc(targetYear, targetMonth, clampedDay);
      } else if (repeatType == RepeatType.yearly) {
        dates.add(current);
        yearOffset++;
        final targetYear = start.year + yearOffset;
        final lastDayOfTargetMonth =
            DateTime.utc(targetYear, start.month + 1, 0).day;
        final clampedDay =
            start.day > lastDayOfTargetMonth ? lastDayOfTargetMonth : start.day;

        current = DateTime.utc(targetYear, start.month, clampedDay);
      }
    }

    return dates;
  }

  // 선택된 날짜가 속한 한 주(7일: 일~토 또는 월~일)의 날짜 리스트 반환
  static List<DateTime> getWeekDays(
    DateTime date, {
    bool startOnMonday = false,
  }) {
    final normalized = normalizeDate(date);
    // 일요일 시작: Sunday(7)->0, Monday(1)->1 ... Saturday(6)->6
    // 월요일 시작: Monday(1)->0, Tuesday(2)->1 ... Sunday(7)->6
    final diffFromStart = startOnMonday
        ? (normalized.weekday - DateTime.monday)
        : (normalized.weekday % 7);
    final weekStart = DateTime.utc(
      normalized.year,
      normalized.month,
      normalized.day - diffFromStart,
    );
    return List.generate(
      7,
      (i) => DateTime.utc(weekStart.year, weekStart.month, weekStart.day + i),
    );
  }
}