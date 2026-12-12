import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/google_calendar_repository.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

// 구글 캘린더 조회, 자동 새로고침 쿨타임, 알림 동기화 및 캐시 병합을 전담하는 서비스
class GoogleSyncService {
  final GoogleCalendarRepository repository;

  DateTime? _lastAutoRefreshTime;   // 자동 새로고침 쿨타임 기록
  bool isSyncing = false;   // 동기화 여부

  GoogleSyncService({required this.repository});

  // 상태 초기화 (로그아웃 및 탈퇴 시 호출)
  void reset() {
    _lastAutoRefreshTime = null;
    isSyncing = false;
  }

  // 특정 월의 구글 캘린더 일정을 조회하여 기존 캐시에 병합 (병합된 데이터가 있으면 true 반환)
  Future<bool> fetchAndMergeMonth({
    required DateTime firstDay,
    required DateTime lastDay,
    required Map<DateTime, List<ScheduleModel>> cache,
  }) async {
    // 한 달 치 구글 캘린더 일정도 함께 조회하여 캐시에 병합
    try {
      final googleEventsMap = await repository.getEventsForRange(
        start: firstDay,
        end: lastDay,
      );

      await _syncGoogleReminders(googleEventsMap);

      if (googleEventsMap.isEmpty) return false;

      googleEventsMap.forEach((date, googleList) {
        final existing = cache[date] ?? [];
        // 기존 앱 일정 + 새로운 구글 일정 병합 (중복 ID 제거)
        final nonGoogle =
            existing.where((e) => !e.id.startsWith('google_')).toList();
        cache[date] = RepeatDateHelper.sortSchedules([
          ...nonGoogle,
          ...googleList,
        ]);
      });

      return true;
    } catch (_) {
      return false;
    }
  }

  // 구글 캘린더 일정만 단독으로 새로고침 (자동 새로고침 10초 쿨타임 포함)
  Future<bool> refreshMonth({
    required DateTime month,
    required Map<DateTime, List<ScheduleModel>> cache,
    bool isAuto = false,
  }) async {
    if (isSyncing) return false;

    // 자동 새로고침(isAuto: true)일 때는 10초 쿨타임을 두어 불필요한 중복 호출 방지
    if (isAuto && _lastAutoRefreshTime != null) {
      final elapsed = DateTime.now().difference(_lastAutoRefreshTime!);
      if (elapsed.inSeconds < 10) return false;
    }

    isSyncing = true;
    if (isAuto) _lastAutoRefreshTime = DateTime.now();

    // 한 달 치 구글 캘린더 일정을 조회하여 캐시에 병합
    try {
      final firstDay = DateTime.utc(month.year, month.month, 1);
      final lastDay = DateTime.utc(month.year, month.month + 1, 0);

      final googleEventsMap = await repository.getEventsForRange(
        start: firstDay,
        end: lastDay,
      );

      await _syncGoogleReminders(googleEventsMap);   // 구글 일정 로컬 푸시 알림 동기화

      for (int day = 1; day <= lastDay.day; day++) {
        final date = DateTime.utc(firstDay.year, firstDay.month, day);
        final existing = cache[date] ?? [];
        // 기존 앱 일정 + 새로운 구글 일정 병합 (중복 ID 제거)
        final nonGoogle =
            existing.where((e) => !e.id.startsWith('google_')).toList();
        final updatedGoogle = googleEventsMap[date] ?? [];

        final merged = RepeatDateHelper.sortSchedules([
          ...nonGoogle,
          ...updatedGoogle,
        ]);

        if (merged.isEmpty) {
          cache.remove(date);
        } else {
          cache[date] = merged;
        }
      }

      return true;
    } catch (_) {
      return false;
    } finally {
      isSyncing = false;
    }
  }

  Future<String?> createEvent(ScheduleModel schedule) =>
      repository.createGoogleEvent(schedule);

  Future<bool> updateEvent(ScheduleModel schedule) =>
      repository.updateGoogleEvent(schedule);

  Future<bool> deleteEvent(String scheduleId) =>
      repository.deleteGoogleEvent(scheduleId);

  // 구글 캘린더 일정의 알림을 기기 로컬 푸시 알림에 일괄 동기화
  // scheduleReminder 내부에서 이미 지난 시간은 자동으로 건너뛰고
  // 기존 예약이 있으면 덮어쓰므로 중복 울림 걱정 없이 안전하게 호출
  Future<void> _syncGoogleReminders(
    Map<DateTime, List<ScheduleModel>> googleEvents,
  ) async {
    for (final list in googleEvents.values) {
      for (final googleSchedule in list) {
        if (googleSchedule.reminderMinutes != null) {
          await NotificationService.instance.scheduleReminder(googleSchedule);
        } else {
          await NotificationService.instance.cancelReminder(googleSchedule.id);
        }
      }
    }
  }
}