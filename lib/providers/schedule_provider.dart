import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/google_calendar_repository.dart';
import 'package:calendar_scheduler/repositories/schedule_repository.dart';
import 'package:calendar_scheduler/services/home_widget_service.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

import 'package:uuid/uuid.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleRepository scheduleRepository;   // 일정 저장소
  final GoogleCalendarRepository googleCalendarRepository;   // 구글 캘린더 저장소

  DateTime selectedDate = RepeatDateHelper.normalizeDate(DateTime.now());   // 선택한 날짜
  Map<DateTime, List<ScheduleModel>> cache = {};   // 일정 정보를 저장해 둘 변수

  final Set<String> _deletingIds = {};   // 현재 서버에서 삭제 진행 중인 일정 ID 목록
  final Set<String> _loadedMonths = {};   // 이미 불러온 연-월 기록 (2026-12)

  DateTime? _lastAutoRefreshTime;   // 자동 새로고침 쿨타임 기록
  bool isSyncingGoogle = false;   // 중복 동기화 방지

  // 생성자
  ScheduleProvider({
    required this.scheduleRepository,
    required this.googleCalendarRepository,
  }) : super();

  // 오늘 일정만 최우선으로 즉시 로딩
  Future<void> initTodaySchedule() async {
    selectedDate = RepeatDateHelper.normalizeDate(DateTime.now());   // 로그인 시점의 오늘 날짜로 확정
    await getSchedules(date: selectedDate);   // 오늘 일정 최우선 로딩
  }

  // 날짜별 일정을 불러오는 함수
  // 서버에서 받아온 목록 중 '삭제 중인 ID'는 제외하고 캐시에 반영
  Future<void> getSchedules({
    required DateTime date,
  }) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = RepeatDateHelper.normalizeDate(date);
    final resp = await scheduleRepository.getSchedules(date: targetDate);   // API 요청

    // 삭제 진행 중인 일정이 서버 응답에 섞여 와도 화면에 다시 나타나지 않게 차단
    final filtered = resp.where((e) => !_deletingIds.contains(e.id)).toList();
    // 이미 캐시에 합쳐둔 구글 캘린더 일정이 있다면 함께 유지
    final existingGoogle = (cache[targetDate] ?? [])
        .where((e) => e.id.startsWith('google_'))
        .toList();
    final sorted = RepeatDateHelper.sortSchedules([...filtered, ...existingGoogle]);   // 시작 시간순(같으면 종료 시간순)으로 정렬

    // 선택한 날짜의 일정들 업데이트
    cache.update(
      targetDate,
      (value) => sorted,
      ifAbsent: () => sorted,
    );

    _syncHomeWidget();
    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 특정 월(1일 ~ 말일)의 모든 일정을 한 번에 불러오는 함수
  Future<void> getSchedulesForMonth(
    DateTime month, {
    bool forceRefresh = false,
  }) async {
    final monthKey = '${month.year}-${month.month}';

    // 이미 불러온 달이면 서버에 다시 요청하지 않고 즉시 종료
    if (!forceRefresh && _loadedMonths.contains(monthKey)) return;
    _loadedMonths.add(monthKey);

    final firstDay = DateTime.utc(month.year, month.month, 1);
    final lastDay = DateTime.utc(month.year, month.month + 1, 0);

    // 방금 이미 불러온 selectedDate는 제외하고 나머지 날짜만 수집
    final List<DateTime> daysToFetch = [];
    for (int day = 1; day <= lastDay.day; day++) {
      final date = DateTime.utc(firstDay.year, firstDay.month, day);
      if (date != selectedDate) {
        daysToFetch.add(date);
      }
    }

    const chunkSize = 10;   // 10일씩 묶어서 병렬 조회 (로컬 서버 부하 방지) + 묶음마다 마커 점진적 표시

    for (int i = 0; i < daysToFetch.length; i += chunkSize) {
      final chunk = daysToFetch.sublist(
        i,
        i + chunkSize > daysToFetch.length ? daysToFetch.length : i + chunkSize,
      );

      bool hasNewEvents = false;

      await Future.wait(
        chunk.map((date) async {
          // API 요청
          final resp = await scheduleRepository.getSchedules(date: date);
          // 삭제 진행 중인 일정이 서버 응답에 섞여 와도 화면에 다시 나타나지 않게 차단
          final filtered = resp.where((e) => !_deletingIds.contains(e.id)).toList();
          final sorted = RepeatDateHelper.sortSchedules(filtered);   // 시작 시간순(같으면 종료 시간순)으로 정렬
          cache[date] = sorted;
          if (sorted.isNotEmpty) hasNewEvents = true;
        }),
      );

      // 새로 발견된 일정이 있을 때만 화면 마커 갱신 (불필요한 리빌드 방지)
      if (hasNewEvents) {
        _syncHomeWidget();
        notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
      }
    }

    // 한 달 치 구글 캘린더 일정도 함께 조회하여 캐시에 병합
    try {
      final googleEventsMap = await googleCalendarRepository.getEventsForRange(
        start: firstDay,
        end: lastDay,
      );

      await _syncGoogleReminders(googleEventsMap);   // 구글 일정 로컬 푸시 알림 동기화

      if (googleEventsMap.isNotEmpty) {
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

        _syncHomeWidget();
        notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
      }
    } catch (_) {
      // 구글 권한 거부 또는 네트워크 오류 시에도 앱 기본 일정은 정상 표시
    }
  }

  // 구글 캘린더 일정만 단독으로 새로고침
  Future<bool> refreshGoogleEventsForMonth(
    DateTime month, {
    bool isAuto = false,
  }) async {
    if (isSyncingGoogle) return false;

    // 자동 새로고침(isAuto: true)일 때는 10초 쿨타임을 두어 불필요한 중복 호출 방지
    if (isAuto && _lastAutoRefreshTime != null) {
      final elapsed = DateTime.now().difference(_lastAutoRefreshTime!);
      if (elapsed.inSeconds < 10) return false;
    }

    isSyncingGoogle = true;
    if (isAuto) _lastAutoRefreshTime = DateTime.now();

    // 한 달 치 구글 캘린더 일정을 조회하여 캐시에 병합
    try {
      final firstDay = DateTime.utc(month.year, month.month, 1);
      final lastDay = DateTime.utc(month.year, month.month + 1, 0);

      final googleEventsMap = await googleCalendarRepository.getEventsForRange(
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

      _syncHomeWidget();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    } finally {
      isSyncingGoogle = false;
    }
  }

  // 일정을 생성하는 함수
  Future<void> createSchedule({
    required ScheduleModel schedule,
  }) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = RepeatDateHelper.normalizeDate(schedule.date);
    // debugPrint('Requested schedule creation to the server: ${schedule.toJson()}');

    final uuid = Uuid();
    final tempId = uuid.v4();   // 유일한 ID 값 생성
    final newSchedule = schedule.copyWith(
      id: tempId,   // 임시 ID 지정
      date: targetDate,   // 정규화된 날짜 적용
    );

    // 긍정적 응답 구간 (서버에서 응답을 받기 전에 캐시를 먼저 업데이트)
    cache.update(
      targetDate,
      (value) => RepeatDateHelper.sortSchedules([...value, newSchedule]),   // 시작 시간순(같으면 종료 시간순)으로 정렬
      ifAbsent: () => [newSchedule],
    );

    _syncHomeWidget();
    notifyListeners();   // 캐시 업데이트 반영

    // API 요청
    try {
      final savedSchedule =
        await scheduleRepository.createSchedule(
          schedule: schedule.copyWith(date: targetDate),
        );
      // debugPrint('Server response complete! Issued ID: $savedSchedule');
      // 임시 ID(tempId) 대신 Firebase 서버에서 방금 발급받은 '진짜 ID'로 교체된 최종 일정 객체
      final finalSchedule = newSchedule.copyWith(id: savedSchedule);

      // 서버 응답 기반으로 캐시 업데이트
      cache.update(
        targetDate,
        (value) => value
          .map((e) => e.id == tempId ? finalSchedule : e)
          .toList(),
      );

      // 실제 발급된 ID로 로컬 푸시 알림 예약 추가
      await NotificationService.instance.scheduleReminder(finalSchedule);
    } catch (e) {
      // 생성 실패 시 캐시 롤백
      cache.update(
        targetDate,
        (value) => value.where((e) => e.id != tempId).toList(),
      );
    }

    _syncHomeWidget();
    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
    // debugPrint('Screen refresh (notifyListeners) complete!');
  }

  // 반복 일정을 일괄 생성하는 함수 (일괄 캐시 반영 + 5개씩 병렬 전송)
  Future<void> createRepeatedSchedules({
    required ScheduleModel baseSchedule,
    required RepeatType repeatType,
    required DateTime endDate,
  }) async {
    // 반복 안 함이면 기존 단일 생성 함수만 실행
    if (repeatType == RepeatType.none) {
      await createSchedule(schedule: baseSchedule);
      return;
    }

    // 시작일부터 종료일까지 반복 주기에 맞는 날짜 리스트 생성
    final dates = RepeatDateHelper.generateRepeatDates(
      startDate: baseSchedule.date,
      endDate: endDate,
      repeatType: repeatType,
    );

    if (dates.isEmpty) return;

    final uuid = Uuid();
    // 각 날짜별 임시 일정 생성 (tempId 매핑)
    final items = dates.map((date) {
      final normalizedDate = RepeatDateHelper.normalizeDate(date);
      final tempId = uuid.v4();
      final tempSchedule = baseSchedule.copyWith(
        id: tempId,
        date: normalizedDate,
      );
      return (date: normalizedDate, tempId: tempId, tempSchedule: tempSchedule);
    }).toList();

    // 긍정적 응답 구간 (모든 날짜의 캐시를 한 번에 업데이트 후 화면 1회 갱신)
    for (final item in items) {
      cache.update(
        item.date,
        (value) => RepeatDateHelper.sortSchedules([...value, item.tempSchedule]),   // 시작 시간순(같으면 종료 시간순)으로 정렬
        ifAbsent: () => [item.tempSchedule],
      );
    }

    _syncHomeWidget();
    notifyListeners();   // 캐시 업데이트 반영

    const chunkSize = 5;   // 서버 부하를 막기 위해 5개씩 묶어서 병렬(Future.wait) 전송

    for (int i = 0; i < items.length; i += chunkSize) {
      final chunk = items.sublist(
        i,
        i + chunkSize > items.length ? items.length : i + chunkSize,
      );

      await Future.wait(
        chunk.map((item) async {
          try {
            final savedId = await scheduleRepository.createSchedule(
              schedule: item.tempSchedule,
            );
            // 임시 ID(tempId) 대신 Firebase 서버에서 방금 발급받은 '진짜 ID'로 교체된 최종 일정 객체
            final finalSchedule = item.tempSchedule.copyWith(id: savedId);

            // 발급받은 진짜 ID로 교체
            cache.update(
              item.date,
              (value) => value
                  .map((e) => e.id == item.tempId ? finalSchedule : e)
                  .toList(),
            );
          
            // 각 반복 날짜별 개별 알림 예약 추가
            await NotificationService.instance.scheduleReminder(finalSchedule);
          } catch (e) {
            // 실패한 항목만 롤백
            cache.update(
              item.date,
              (value) => value.where((e) => e.id != item.tempId).toList(),
            );
          }
        }),
      );
    }
  }

  // 기존 일정을 수정하는 함수
  Future<void> updateSchedule({
    required ScheduleModel oldSchedule,
    required ScheduleModel newSchedule,
  }) async {
    // 기존 날짜와 변경된 새 날짜를 각각 UTC 자정 기준으로 정규화
    final oldDate = RepeatDateHelper.normalizeDate(oldSchedule.date);
    final newDate = RepeatDateHelper.normalizeDate(newSchedule.date);

    final uuid = Uuid();
    final tempId = uuid.v4();
    final tempSchedule = newSchedule.copyWith(id: tempId);

    // 긍정적 응답 구간: 기존 날짜 캐시에서 제거 후 새 날짜 캐시에 추가
    if (cache.containsKey(oldDate)) {
      cache[oldDate]!.removeWhere((e) => e.id == oldSchedule.id);
      if (cache[oldDate]!.isEmpty) {
        cache.remove(oldDate);
      }
    }

    cache.update(
      newDate,
      // 시작 시간순(같으면 종료 시간순)으로 정렬
      (value) => RepeatDateHelper.sortSchedules([...value, tempSchedule]),
      ifAbsent: () => [tempSchedule],
    );

    _syncHomeWidget();
    notifyListeners();   // 캐시 업데이트 반영

    // API 요청
    try {
      // 서버에 새 일정 생성 후 기존 일정 삭제
      final savedId = 
          await scheduleRepository.createSchedule(
            schedule: newSchedule.copyWith(date: newDate),
          );
          await scheduleRepository.deleteSchedule(
            id: oldSchedule.id,
          );

      // 임시 ID(tempId) 대신 Firebase 서버에서 방금 발급받은 '진짜 ID'로 교체된 최종 일정 객체
      final finalSchedule = newSchedule.copyWith(
        id: savedId,
        date: newDate,
      );
      // 서버에서 발급받은 진짜 ID로 캐시 갱신
      cache.update(
        newDate,
        (value) => value
            .map((e) => e.id == tempId ? finalSchedule : e)
            .toList(),
      );

      // 기존 알림 취소 후 새 시간 및 설정으로 재예약
      await NotificationService.instance.cancelReminder(oldSchedule.id);
      await NotificationService.instance.scheduleReminder(finalSchedule);
    } catch (e) {
      // 실패 시 새 날짜에서 임시 일정 제거 후 원래 날짜로 복원
      if (cache.containsKey(newDate)) {
        cache[newDate]!.removeWhere((e) => e.id == tempId);
        if (cache[newDate]!.isEmpty) {
          cache.remove(newDate);
        }
      }
      cache.update(
        oldDate,
        (value) => RepeatDateHelper.sortSchedules([...value, oldSchedule]),
        ifAbsent: () => [oldSchedule],
      );
    }

    _syncHomeWidget();
    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 일정 완료 여부(isDone)를 토글하는 함수
  Future<void> toggleScheduleDone(ScheduleModel schedule) async {
    final targetDate = RepeatDateHelper.normalizeDate(schedule.date);
    final toggledSchedule = schedule.copyWith(isDone: !schedule.isDone);

    // 긍정적 응답 구간: 캐시에서 즉시 상태 반전 + 미완료(상단) 및 완료(하단) 시간순 재정렬
    cache.update(
      targetDate,
      (value) => RepeatDateHelper.sortSchedules(
        value.map((e) => e.id == schedule.id ? toggledSchedule : e).toList(),
      ),
      ifAbsent: () => [toggledSchedule],
    );

    _syncHomeWidget();
    notifyListeners();

    // 구글 캘린더에서 가져온 외부 일정은 로컬 상태 및 알림만 반영
    if (schedule.id.startsWith('google_')) {
      if (toggledSchedule.isDone) {
        await NotificationService.instance.cancelReminder(schedule.id);
      } else {
        await NotificationService.instance.scheduleReminder(toggledSchedule);
      }
      return;
    }

    // Firebase 서버에 완료 상태 저장 (updateSchedule과 동일한 방식)
    final uuid = Uuid();
    final tempId = uuid.v4();
    final tempSchedule = toggledSchedule.copyWith(id: tempId);

    cache.update(
      targetDate,
      (value) => value.map((e) => e.id == schedule.id ? tempSchedule : e).toList(),
    );

    try {
      final savedId = await scheduleRepository.createSchedule(
        schedule: toggledSchedule.copyWith(date: targetDate),
      );
      await scheduleRepository.deleteSchedule(id: schedule.id);

      final finalSchedule = toggledSchedule.copyWith(
        id: savedId,
        date: targetDate,
      );

      cache.update(
        targetDate,
        (value) => value.map((e) => e.id == tempId ? finalSchedule : e).toList(),
      );

      if (finalSchedule.isDone) {
        await NotificationService.instance.cancelReminder(schedule.id);
      } else {
        await NotificationService.instance.cancelReminder(schedule.id);
        await NotificationService.instance.scheduleReminder(finalSchedule);
      }
    } catch (e) {
      // 실패 시 원래 상태로 롤백
      cache.update(
        targetDate,
        (value) => RepeatDateHelper.sortSchedules(
          value.map((e) => e.id == tempId ? schedule : e).toList(),
        ),
      );
    }

    _syncHomeWidget();
    notifyListeners();
  }

  // 단일 일정을 삭제하는 함수 (_deletingIds 등록 후 완료되면 해제)
  Future<void> deleteSchedule({
    required String id,
    required DateTime date,
  }) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = RepeatDateHelper.normalizeDate(date);
    // 삭제할 일정 기억 (일치하는 항목이 없어도 에러 없이 null 반환)
    final targetSchedule = cache[targetDate]?.where((e) => e.id == id).firstOrNull;

    _deletingIds.add(id);   // 삭제 시작 표시

    // 긍정적 응답 구간 (응답 전에 캐시 먼저 업데이트)
    cache.update(
      targetDate,
      (value) => value.where((e) => e.id != id).toList(),
      ifAbsent: () => [],
    );

    _syncHomeWidget();
    notifyListeners();   // 캐시 업데이트 반영

    try {
      await scheduleRepository.deleteSchedule(id: id);   // API 요청
      await NotificationService.instance.cancelReminder(id);   // 서버 삭제 후 알림 삭제
    } catch (e) {
      if (targetSchedule != null) {
        cache.update(
          targetDate,
          (value) => RepeatDateHelper.sortSchedules([...value, targetSchedule]),   // 시작 시간순(같으면 종료 시간순)으로 정렬
          ifAbsent: () => [targetSchedule],
        );
      }
    } finally {
      _deletingIds.remove(id);   // 서버 처리 완료 후 목록에서 해제
    }

    _syncHomeWidget();
    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 캐시에 있는 동일한 시간 및 내용의 반복 일정을 모두 삭제
  Future<void> deleteMatchingSchedules(ScheduleModel target) async {
    final List<ScheduleModel> targetsToDelete = [];

    // 삭제할 모든 반복 일정 수집
    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (item.startTime == target.startTime &&
            item.endTime == target.endTime &&
            item.content == target.content) {
          targetsToDelete.add(item);
        }
      }
    }

    if (targetsToDelete.isEmpty) return;

    // 긍정적 응답 구간 (화면 에러 방지를 위해 모든 날짜의 캐시에서 한 번에 먼저 제거)
    final targetIds = targetsToDelete.map((e) => e.id).toSet();
    _deletingIds.addAll(targetIds);   // 모든 반복 일정 ID를 삭제 중 목록에 등록

    // 캐시에서 한 번에 즉시 제거
    for (final dateKey in cache.keys) {
      cache[dateKey] = cache[dateKey]!
          .where((e) => !targetIds.contains(e.id))
          .toList();
    }

    _syncHomeWidget();
    notifyListeners();   // 방금 스와이프한 카드도 즉시 제거

    const chunkSize = 5;   // 5개씩 묶어서 병렬로 서버 삭제 (실패한 항목만 원래 날짜로 복구)

    for (int i = 0; i < targetsToDelete.length; i += chunkSize) {
      final chunk = targetsToDelete.sublist(
        i,
        i + chunkSize > targetsToDelete.length
            ? targetsToDelete.length
            : i + chunkSize,
      );

      await Future.wait(
        chunk.map((item) async {
          try {
            await scheduleRepository.deleteSchedule(id: item.id);   // API 요청
            await NotificationService.instance.cancelReminder(item.id);   // 서버 삭제 후 알림 삭제
          } catch (e) {
            final normalizedDate = RepeatDateHelper.normalizeDate(item.date);
            cache.update(
              normalizedDate,
              (value) => RepeatDateHelper.sortSchedules([...value, item]),   // 시작 시간순(같으면 종료 시간순)으로 정렬
              ifAbsent: () => [item],
            );
          } finally {
            _deletingIds.remove(item.id);
          }
        }),
      );
    }

    _syncHomeWidget();
    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 회원탈퇴 시 서버 데이터 + 로컬 캐시 모두 초기화
  Future<void> deleteAllUserData() async {
    await scheduleRepository.deleteAllSchedules();
    await NotificationService.instance.cancelAll();   // 예약된 모든 알림 일괄 취소
    clearCache();
  }

  // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경하는 함수
  void changeSelectedDate({
    required DateTime date,
  }) {
    // Cache 키와 100% 일치하도록 DateTime.utc로 정규화
    selectedDate = DateTime.utc(date.year, date.month, date.day);   // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 캐시에 저장된 일정 중 키워드가 포함된 일정 검색
  List<ScheduleModel> searchSchedules(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return [];

    final List<ScheduleModel> results = [];

    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (item.content.toLowerCase().contains(trimmed) ||
            (item.location?.toLowerCase().contains(trimmed) ?? false) ||
            (item.memo?.toLowerCase().contains(trimmed) ?? false)) {
          results.add(item);
        }
      }
    }

    // 날짜순에서 시작 시간순으로 정렬
    results.sort((a, b) {
      final dateCompare = a.date.compareTo(b.date);
      if (dateCompare != 0) return dateCompare;
      return a.startTime.compareTo(b.startTime);
    });

    return results;
  }

  // 반복 일정 존재 여부 확인 (캐시에 시간과 내용이 동일한 다른 일정이 2개 이상 있는지 확인)
  bool hasMatchingSchedules(ScheduleModel target) {
    int matchCount = 0;

    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (item.startTime == target.startTime &&
            item.endTime == target.endTime &&
            item.content == target.content) {
          matchCount++;
          if (matchCount >= 2) return true;
        }
      }
    }

    return false;
  }

  // 로그아웃 시 일정 캐시 및 선택 날짜 초기화
  void clearCache() {
    cache.clear();
    _loadedMonths.clear();
    _deletingIds.clear();
    selectedDate = RepeatDateHelper.normalizeDate(DateTime.now());

    HomeWidgetService.instance.clear();   // 로그아웃 및 회원탈퇴 시 바탕화면 위젯 초기화
    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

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
          // 구글 캘린더에서 알림을 끈 일정은 기존 예약이 있다면 함께 취소
          await NotificationService.instance.cancelReminder(googleSchedule.id);
        }
      }
    }
  }

  // 오늘 날짜 일정을 바탕화면 홈 위젯에 동기화
  void _syncHomeWidget() {
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final todaySchedules = cache[today] ?? [];
    HomeWidgetService.instance.updateTodaySchedules(todaySchedules);
    HomeWidgetService.instance.updateWeeklySchedules(cache); 
  }
}