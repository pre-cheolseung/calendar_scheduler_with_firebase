import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/google_calendar_repository.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

import 'package:shared_preferences/shared_preferences.dart';

// 구글 캘린더 조회, 자동 새로고침 쿨타임, 알림 동기화 및 캐시 병합을 전담하는 서비스
class GoogleSyncService {
  final GoogleCalendarRepository repository;
  static const String _completedIdsKey = 'completed_google_event_ids';

  DateTime? _lastAutoRefreshTime;   // 자동 새로고침 쿨타임 기록
  bool isSyncing = false;   // 동기화 여부

  GoogleSyncService({required this.repository});

  // 상태 초기화 (로그아웃 및 탈퇴 시 호출)
  void reset() {
    _lastAutoRefreshTime = null;
    isSyncing = false;
  }

  // 완료된 구글 일정 ID 목록 호출
  Future<Set<String>> _getCompletedIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_completedIdsKey) ?? []).toSet();
  }

  // 구글 일정 완료 상태 저장 및 해제
  Future<void> setGoogleEventDone(String eventId, bool isDone) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = (prefs.getStringList(_completedIdsKey) ?? []).toSet();
    if (isDone) {
      ids.add(eventId);
    } else {
      ids.remove(eventId);
    }
    await prefs.setStringList(_completedIdsKey, ids.toList());
  }

  // 받아온 구글 일정 목록에 저장된 완료 상태(isDone) 복원
  List<ScheduleModel> _applySavedDoneState(
    List<ScheduleModel> events,
    Set<String> completedIds,
  ) {
    if (completedIds.isEmpty) return events;
    return events.map((e) {
      return completedIds.contains(e.id) ? e.copyWith(isDone: true) : e;
    }).toList();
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

      final completedIds = await _getCompletedIds();
      // 구글 일정 로컬 푸시 알림 동기화
      await _syncGoogleReminders(
        googleEvents: googleEventsMap,
        completedIds: completedIds,
        firstDay: firstDay,
        lastDay: lastDay,
      );

      if (googleEventsMap.isEmpty) return false;

      googleEventsMap.forEach((date, googleList) {
        final existing = cache[date] ?? [];
        // 기존 앱 일정 + 새로운 구글 일정 병합 (중복 ID 제거)
        final nonGoogle =
            existing.where((e) => !e.id.startsWith('google_')).toList();
        final restoredGoogle = _applySavedDoneState(googleList, completedIds);
        cache[date] = RepeatDateHelper.sortSchedules([
          ...nonGoogle,
          ...restoredGoogle,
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

      final completedIds = await _getCompletedIds();
      // 구글 일정 로컬 푸시 알림 동기화
      await _syncGoogleReminders(
        googleEvents: googleEventsMap,
        completedIds: completedIds,
        firstDay: firstDay,
        lastDay: lastDay,
      );

      for (int day = 1; day <= lastDay.day; day++) {
        final date = DateTime.utc(firstDay.year, firstDay.month, day);
        final existing = cache[date] ?? [];
        // 기존 앱 일정 + 새로운 구글 일정 병합 (중복 ID 제거)
        final nonGoogle =
            existing.where((e) => !e.id.startsWith('google_')).toList();
        final updatedGoogle = _applySavedDoneState(
          googleEventsMap[date] ?? [],
          completedIds,
        );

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
  // 이미 완료 체크(isDone)된 구글 일정은 알림이 울리지 않도록 예약 취소
  // scheduleReminder 내부에서 이미 지난 시간은 자동으로 건너뛰고
  // 기존 예약이 있으면 덮어쓰므로 중복 울림 걱정 없이 안전하게 호출
  Future<void> _syncGoogleReminders({
    required Map<DateTime, List<ScheduleModel>> googleEvents,
    required Set<String> completedIds,
    required DateTime firstDay,
    required DateTime lastDay,
  }) async {
    final Set<String> validActiveIds = {};

    for (final list in googleEvents.values) {
      for (final googleSchedule in list) {
        final isDone = completedIds.contains(googleSchedule.id);
        if (!isDone && googleSchedule.reminderMinutes != null) {
          validActiveIds.add(googleSchedule.id);
          await NotificationService.instance.scheduleReminder(googleSchedule);
        } else {
          await NotificationService.instance.cancelReminder(googleSchedule.id);
        }
      }
    }

    // 구글 캘린더 외부(웹/타 기기)에서 삭제되어 이번 조회 결과에 없는 구글 알림도 기기에서 제거
    await NotificationService.instance.pruneStaleGoogleReminders(
      validActiveGoogleIds: validActiveIds,
      firstDay: firstDay,
      lastDay: lastDay,
    );
  }
}