import 'dart:async';

import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/google_calendar_repository.dart';
import 'package:calendar_scheduler/repositories/schedule_repository.dart';
import 'package:calendar_scheduler/services/google_sync_service.dart';
import 'package:calendar_scheduler/services/home_widget_service.dart';
import 'package:calendar_scheduler/services/notification_service.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';
import 'package:calendar_scheduler/utils/schedule_backup_helper.dart';
import 'package:calendar_scheduler/utils/schedule_search_helper.dart';
import 'package:calendar_scheduler/utils/schedule_stats_helper.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleRepository scheduleRepository;   // 일정 저장소

  DateTime selectedDate = RepeatDateHelper.normalizeDate(DateTime.now());   // 선택한 날짜
  Map<DateTime, List<ScheduleModel>> cache = {};   // 일정 정보를 저장해 둘 변수

  final Set<String> _deletingIds = {};   // 현재 서버에서 삭제 진행 중인 일정 ID 목록
  final Set<String> _loadedMonths = {};   // 이미 불러온 연-월 기록 (2026-12)
  StreamSubscription<List<ScheduleModel>>? _scheduleSubscription;   // 서버 데이터를 실시간 수신하는 구독 변수

  late final GoogleSyncService _googleSyncHelper;   // 구글 캘린더 동기화 서비스
  bool get isSyncingGoogle => _googleSyncHelper.isSyncing;   // 중복 동기화 방지

  // 생성자
  ScheduleProvider({
    required this.scheduleRepository,
    required GoogleCalendarRepository googleCalendarRepository,
  }) {
    _googleSyncHelper = GoogleSyncService(repository: googleCalendarRepository);
  }

  // 오늘 일정만 최우선으로 즉시 로딩
  Future<void> initTodaySchedule() async {
    selectedDate = RepeatDateHelper.normalizeDate(DateTime.now());   // 로그인 시점의 오늘 날짜로 확정
    await getSchedules(date: selectedDate);   // 오늘 일정 최우선 로딩
    startRealtimeSync();   // 안드로이드 <-> iOS 간 실시간 동기화
  }

  // 날짜별 일정을 호출
  // 서버에서 받아온 목록 중 '삭제 중인 ID'는 제외하고 캐시에 반영
  Future<void> getSchedules({required DateTime date}) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = RepeatDateHelper.normalizeDate(date);
    final resp = await scheduleRepository.getSchedules(date: targetDate);   // API 요청

    // 삭제 진행 중인 일정이 서버 응답에 섞여 와도 화면에 다시 나타나지 않게 차단
    final filtered = resp.where((e) => !_deletingIds.contains(e.id)).toList();
    // 이미 캐시에 합쳐둔 구글 캘린더 일정이 있다면 함께 유지
    final existingGoogle = (cache[targetDate] ?? [])
        .where((e) => e.id.startsWith('google_'))
        .toList();
    // 다른 날짜에서 시작해 오늘까지 이어지는 다일 일정도 함께 유지
    final existingCarryOver = (cache[targetDate] ?? [])
        .where((e) =>
            !e.id.startsWith('google_') &&
            e.isMultiDay &&
            RepeatDateHelper.normalizeDate(e.date) != targetDate)
        .toList();
    // 시작 시간순(같으면 종료 시간순)으로 정렬
    final sorted = RepeatDateHelper.sortSchedules([
      ...filtered,
      ...existingGoogle,
      ...existingCarryOver,
    ]);

    // 선택한 날짜의 일정들 업데이트
    cache.update(
      targetDate,
      (value) => sorted,
      ifAbsent: () => sorted,
    );
    // 방금 서버에서 받아온 일정 중 다일 일정이 있다면 다음 날들 캐시에도 전파 (데이터 처리)
    for (final s in filtered.where((e) => e.isMultiDay)) {
      _upsertScheduleToCache(s);
    }

    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
  }

  // 특정 월(1일 ~ 말일)의 모든 일정을 한 번에 호출
  Future<void> getSchedulesForMonth(
    DateTime month, {
    bool forceRefresh = false,
  }) async {
    final monthKey = '${month.year}-${month.month}';
    final alreadyLoaded = _loadedMonths.contains(monthKey);
    _loadedMonths.add(monthKey);

    // 이미 불러온 달이면 서버에 다시 요청하지 않고 즉시 종료
    // if (!forceRefresh && _loadedMonths.contains(monthKey)) return;
    // _loadedMonths.add(monthKey);

    final firstDay = DateTime.utc(month.year, month.month, 1);
    final lastDay = DateTime.utc(month.year, month.month + 1, 0);

    // 로컬 일정은 처음 방문한 달이거나 forceRefresh일 때만 서버 청크 조회
    if (!alreadyLoaded || forceRefresh) {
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
            // 이미 캐시에 합쳐둔 구글 캘린더 일정이 있다면 함께 유지
            final existingGoogle = (cache[date] ?? [])
                .where((e) => e.id.startsWith('google_'))
                .toList();
            // 시작 시간순(같으면 종료 시간순)으로 정렬
            final sorted = RepeatDateHelper.sortSchedules([
              ...filtered,
              ...existingGoogle,
            ]);
            cache[date] = sorted;
            if (sorted.isNotEmpty) hasNewEvents = true;
          }),
        );

        // 새로 발견된 일정이 있을 때만 화면 마커 갱신 (불필요한 리빌드 방지)
        if (hasNewEvents) _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
      }

      // 이번 달에 조회된 다일 일정이 다음 날(익일~종료일) 캐시에도 모두 표시되도록 전파
      final multiDayItems = cache.values
          .expand((list) => list)
          .where((s) => s.isMultiDay)
          .toList();
      for (final item in multiDayItems) {
        _upsertScheduleToCache(item);
      }
    }

    // 월을 넘길 때마다 해당 월의 구글 캘린더 일정은 항상 최신으로 조회 및 병합
    final hasGoogleUpdates = await _googleSyncHelper.refreshMonth(
      month: month,
      cache: cache,
      isAuto: false,   // 달력을 넘길 때는 쿨타임 없이 즉시 동기화
    );
    if (hasGoogleUpdates) _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
  }

  // 구글 캘린더 일정만 단독으로 새로고침 (자동 새로고침 10초 쿨타임 포함)
  Future<bool> refreshGoogleEventsForMonth(
    DateTime month, {
    bool isAuto = false,
  }) async {
    final updated = await _googleSyncHelper.refreshMonth(
      month: month,
      cache: cache,
      isAuto: isAuto,
    );
    if (updated) _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
    return updated;
  }

  // 일정을 생성
  Future<void> createSchedule({required ScheduleModel schedule}) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = RepeatDateHelper.normalizeDate(schedule.date);
    // debugPrint('Requested schedule creation to the server: ${schedule.toJson()}');
    final tempId = const Uuid().v4();   // 유일한 ID 값 생성
    final newSchedule = schedule.copyWith(
      id: tempId,   // 임시 ID 지정
      date: targetDate,   // 정규화된 날짜 적용
    );

    // 구글 일정 생성 처리
    if (schedule.id.startsWith('google_')) {
      final createdId = await _googleSyncHelper.createEvent(
        schedule.copyWith(date: targetDate),
      );
      // 구글 일정 생성 성공
      if (createdId != null) {
        final createdGoogle = schedule.copyWith(
          id: createdId,
          date: targetDate,
        );
        _upsertScheduleToCache(createdGoogle);
        await NotificationService.instance.scheduleReminder(createdGoogle);
        _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
      }
      return;
    }

    // 로컬 일정 긍정적 응답 구간 (서버에서 응답을 받기 전에 캐시를 먼저 업데이트)
    _upsertScheduleToCache(newSchedule);
    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)

    try {
      // API 요청
      final savedSchedule = await scheduleRepository.createSchedule(
          schedule: schedule.copyWith(date: targetDate),
        );
      // debugPrint('Server response complete! Issued ID: $savedSchedule');
      // 임시 ID(tempId) 대신 Firebase 서버에서 방금 발급받은 '진짜 ID'로 교체된 최종 일정 객체
      final finalSchedule = newSchedule.copyWith(id: savedSchedule);

      // 서버 응답 기반으로 캐시 업데이트
      _upsertScheduleToCache(finalSchedule, replaceId: tempId);
      // 실제 발급된 ID로 로컬 푸시 알림 예약 추가
      await NotificationService.instance.scheduleReminder(finalSchedule);
    } catch (_) {
      // 생성 실패 시 캐시 롤백
      // debugPrint('createSchedule Error: $e');
      _removeScheduleFromCache(newSchedule);
    }

    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
  }

  // 반복 일정을 일괄 생성 (일괄 캐시 반영 + 5개씩 병렬 전송)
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

    // 다일 및 야간 일정인 경우 원본의 일수 차이(1박 = 1일) 계산
    final baseStart = RepeatDateHelper.normalizeDate(baseSchedule.date);
    final durationDays = baseSchedule.effectiveEndDate.difference(baseStart).inDays;
    final uuid = const Uuid();

    // 각 날짜별 임시 일정 생성 (tempId 매핑)
    final items = dates.map((date) {
      final normalizedDate = RepeatDateHelper.normalizeDate(date);
      final itemEndDate = durationDays > 0
          ? DateTime.utc(
              normalizedDate.year,
              normalizedDate.month,
              normalizedDate.day + durationDays,
            )
          : null;
      final tempId = uuid.v4();   // 유일한 ID 값 생성
      final tempSchedule = baseSchedule.copyWith(
        id: tempId,
        date: normalizedDate,
        endDate: itemEndDate,
        repeatType: repeatType,
        repeatEndDate: RepeatDateHelper.normalizeDate(endDate),
      );
      return (date: normalizedDate, tempId: tempId, tempSchedule: tempSchedule);
    }).toList();

    // 로컬 일정 긍정적 응답 구간 (모든 날짜의 캐시를 한 번에 업데이트 후 화면 1회 갱신)
    for (final item in items) {
      _upsertScheduleToCache(item.tempSchedule);
    }

    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)

    const chunkSize = 5;   // 서버 부하를 막기 위해 5개씩 묶어서 병렬(Future.wait) 전송

    for (int i = 0; i < items.length; i += chunkSize) {
      final chunk = items.sublist(
        i,
        i + chunkSize > items.length ? items.length : i + chunkSize,
      );

      await Future.wait(
        chunk.map((item) async {
          try {
            // API 요청
            final savedId = await scheduleRepository.createSchedule(
              schedule: item.tempSchedule,
            );
            // 임시 ID(tempId) 대신 Firebase 서버에서 방금 발급받은 '진짜 ID'로 교체된 최종 일정 객체
            final finalSchedule = item.tempSchedule.copyWith(id: savedId);

            // 발급받은 진짜 ID로 교체 (다일 일정이면 익일 캐시까지 동시 교체)
            _upsertScheduleToCache(finalSchedule, replaceId: item.tempId);
            // 각 반복 날짜별 개별 알림 예약 추가
            await NotificationService.instance.scheduleReminder(finalSchedule);
          } catch (_) {
            // 실패한 항목만 롤백 (다일 일정이면 익일 캐시까지 동시 제거)
            _removeScheduleFromCache(item.tempSchedule);
          }
        }),
      );
    }
  }

  // 일정을 특정 대상 날짜로 복제 (단일 일정 및 반복 일정 기간 유지 처리 통합)
  Future<void> duplicateSchedule({
    required ScheduleModel source,
    required DateTime originalDate,
    required DateTime targetDate,
  }) async {
    final isGoogleEvent = source.id.startsWith('google_');
    final normalizedTarget = RepeatDateHelper.normalizeDate(targetDate);

    DateTime? targetEndDate;
    if (source.repeatType != RepeatType.none) {
      final durationDays = source.repeatEndDate != null
          ? source.repeatEndDate!.difference(originalDate).inDays
          : 7;
      targetEndDate = DateTime.utc(
        normalizedTarget.year,
        normalizedTarget.month,
        normalizedTarget.day + (durationDays > 0 ? durationDays : 7),
      );
    }

    final base = source.copyWith(
      id: isGoogleEvent ? 'google_new' : 'new_model',   // 임시 ID (어떤 값을 넣어도 서버에서 자동으로 생성된 값으로 대체)
      date: normalizedTarget,
      repeatEndDate: targetEndDate,
      isDone: false,
    );

    if (source.repeatType == RepeatType.none) {
      await createSchedule(schedule: base);
    } else {
      await createRepeatedSchedules(
        baseSchedule: base,
        repeatType: source.repeatType,
        endDate: targetEndDate!,
      );
    }

    // 복제된 날짜로 달력 자동 이동
    changeSelectedDate(date: normalizedTarget);
    if (!isGoogleEvent) {
      await getSchedules(date: normalizedTarget);
    }
  }

  // 특정 날짜의 로컬 일정 전체를 목표 날짜로 일괄 복제 (복제된 개수 반환)
  Future<int> duplicateDaySchedules({
    required DateTime sourceDate,
    required DateTime targetDate,
  }) async {
    final normalizedSource = RepeatDateHelper.normalizeDate(sourceDate);
    final normalizedTarget = RepeatDateHelper.normalizeDate(targetDate);

    final sourceSchedules = List<ScheduleModel>.from(
      cache[normalizedSource] ?? [],
    );
    if (sourceSchedules.isEmpty) return 0;

    // 대상 날짜의 기존 일정 조회 (같은 날짜에 두 번 실수로 복제했을 때 중복 생성 방지)
    if (!cache.containsKey(normalizedTarget)) {
      await getSchedules(date: normalizedTarget);
    }
    final existingTarget = cache[normalizedTarget] ?? [];

    int copiedCount = 0;
    bool hasGoogleEvent = false;
    bool hasLocalEvent = false;

    for (final item in sourceSchedules) {
      final isDuplicate = existingTarget.any((e) =>
          e.startTime == item.startTime &&
          e.startMinute == item.startMinute &&
          e.endTime == item.endTime &&
          e.endMinute == item.endMinute &&
          e.content == item.content);
      if (isDuplicate) continue;

      final isGoogle = item.id.startsWith('google_');
      isGoogle ? hasGoogleEvent = true : hasLocalEvent = true;

      final copied = item.copyWith(
        id: isGoogle ? 'google_new' : 'new_model',
        date: normalizedTarget,
        repeatType: RepeatType.none,
        repeatEndDate: null,
        isDone: false,
      );

      await createSchedule(schedule: copied);
      copiedCount++;
    }

    changeSelectedDate(date: normalizedTarget);
    if (hasLocalEvent) {
      await getSchedules(date: normalizedTarget);
    }
    if (hasGoogleEvent) {
      await getSchedulesForMonth(normalizedTarget);
    }
    return copiedCount;
  }

  // 기존 일정을 수정 (문서 ID 유지 + 제자리 덮어쓰기)
  Future<void> updateSchedule({
    required ScheduleModel oldSchedule,
    required ScheduleModel newSchedule,
  }) async {
    // 새 날짜를 각각 UTC 자정 기준으로 정규화
    final newDate = RepeatDateHelper.normalizeDate(newSchedule.date);
    final tempId = const Uuid().v4();
    final tempSchedule = newSchedule.copyWith(id: tempId);

    // Google 일정 분기 처리
    if (oldSchedule.id.startsWith('google_')) {
      final updatedGoogle = newSchedule.copyWith(
        id: oldSchedule.id,
        date: newDate,
      );
      _removeScheduleFromCache(oldSchedule);
      _upsertScheduleToCache(updatedGoogle);
      _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)

      final ok = await _googleSyncHelper.updateEvent(updatedGoogle);
      if (ok) {
        await NotificationService.instance.cancelReminder(oldSchedule.id);   // 서버 삭제 후 알림 삭제
        await NotificationService.instance.scheduleReminder(updatedGoogle);
      // Google 서버 수정 실패 시 앱 화면 캐시를 원래 일정(oldSchedule)으로 복원
      } else {
        _removeScheduleFromCache(updatedGoogle);
        _upsertScheduleToCache(oldSchedule);
        _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
        throw Exception('google_update_failed');
      }
      return;
    }

    // 긍정적 응답 구간: 기존 일정이 차지하던 날짜 구간(다일 포함) 제거 후 새 구간에 반영
    _removeScheduleFromCache(oldSchedule);
    _upsertScheduleToCache(tempSchedule);
    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)

    // API 요청
    try {
      final savedId = await scheduleRepository.createSchedule(
        schedule: newSchedule.copyWith(date: newDate),
      );
      await scheduleRepository.deleteSchedule(id: oldSchedule.id);

      final finalSchedule = newSchedule.copyWith(
        id: savedId,
        date: newDate,
      );

      _upsertScheduleToCache(finalSchedule, replaceId: tempId);
      // 기존 알림 취소 후 새 시간 및 설정으로 재예약
      await NotificationService.instance.cancelReminder(oldSchedule.id);   // 서버 삭제 후 알림 삭제
      await NotificationService.instance.scheduleReminder(finalSchedule);
    } catch (_) {
      // 실패 시 새 날짜 구간 제거 후 원래 날짜 구간으로 복원
      _removeScheduleFromCache(tempSchedule);
      _upsertScheduleToCache(oldSchedule);
    }

    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
  }

  // 캐시에 있는 동일한 시간 및 내용의 반복 일정을 모두 일괄 수정
  Future<void> updateMatchingSchedules({
    required ScheduleModel oldSchedule,
    required ScheduleModel newTemplate,
  }) async {
    final targetsToUpdate = _collectMatchingSchedules(oldSchedule);
    if (targetsToUpdate.isEmpty) return;

    // 삭제할 모든 반복 일정 수집 (다일 일정 중복 수집 방지)
    // for (final schedules in cache.values) {
    //   for (final item in schedules) {
    //     if (item.startTime == oldSchedule.startTime &&
    //         item.endTime == oldSchedule.endTime &&
    //         item.content == oldSchedule.content &&
    //         seenIds.add(item.id)) {
    //       targetsToUpdate.add(item);
    //     }
    //   }
    // }

    // 날짜가 바뀌었는지 계산 (하루 뒤로 미뤘으면 모든 반복 일정도 +1일 이동)
    final oldNormalized = RepeatDateHelper.normalizeDate(oldSchedule.date);
    final newNormalized = RepeatDateHelper.normalizeDate(newTemplate.date);
    final dayDiff = newNormalized.difference(oldNormalized).inDays;

    for (final item in targetsToUpdate) {
      final shiftedDate = DateTime.utc(
        item.date.year,
        item.date.month,
        item.date.day + dayDiff,
      );
      await updateSchedule(
        oldSchedule: item,
        newSchedule: newTemplate.copyWith(
          id: item.id,
          date: shiftedDate,
          isAllDay: newTemplate.isAllDay,
          isDone: item.isDone,
        ),
      );
    }
  }

  // 일정 완료 여부(isDone) 토글 (문서 ID 유지 + 부분 업데이트)
  Future<void> toggleScheduleDone(ScheduleModel schedule) async {
    final targetDate = RepeatDateHelper.normalizeDate(schedule.date);
    final toggledSchedule = schedule.copyWith(isDone: !schedule.isDone);

    // 긍정적 응답 구간: 캐시에서 즉시 상태 반전 + 미완료(상단) 및 완료(하단) 시간순 재정렬
    _upsertScheduleToCache(toggledSchedule);
    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)

    // 구글 캘린더에서 가져온 외부 일정은 로컬 상태 및 알림만 반영
    if (schedule.id.startsWith('google_')) {
      await _googleSyncHelper.setGoogleEventDone(
        schedule.id,
        toggledSchedule.isDone,
      );
      if (toggledSchedule.isDone) {
        await NotificationService.instance.cancelReminder(schedule.id);   // 서버 삭제 후 알림 삭제
      } else {
        await NotificationService.instance.scheduleReminder(toggledSchedule);
      }
      return;
    }

    final tempId = const Uuid().v4();
    final tempSchedule = toggledSchedule.copyWith(id: tempId);
    _upsertScheduleToCache(tempSchedule, replaceId: schedule.id);

    try {
      final savedId = await scheduleRepository.createSchedule(
        schedule: toggledSchedule.copyWith(date: targetDate),
      );
      await scheduleRepository.deleteSchedule(id: schedule.id);

      final finalSchedule = toggledSchedule.copyWith(
        id: savedId,
        date: targetDate,
      );

      _upsertScheduleToCache(finalSchedule, replaceId: tempId);

      await NotificationService.instance.cancelReminder(schedule.id);   // 서버 삭제 후 알림 삭제
      if (!finalSchedule.isDone) {
        await NotificationService.instance.scheduleReminder(finalSchedule);
      }
    } catch (_) {
      // 실패 시 원래 상태로 롤백
      _upsertScheduleToCache(schedule, replaceId: tempId);
    }

    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
  }

  // 단일 일정을 삭제 (_deletingIds 등록 후 완료되면 해제)
  Future<void> deleteSchedule({
    required String id,
    required DateTime date,
  }) async {
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = RepeatDateHelper.normalizeDate(date);
    // 삭제할 일정 기억 (일치하는 항목이 없어도 에러 없이 null 반환)
    final targetSchedule = cache[targetDate]?.where((e) => e.id == id).firstOrNull;

    _deletingIds.add(id);   // 삭제 시작 표시

    // 다일 일정이면 시작일부터 종료일 전체 캐시에서 제거
    if (targetSchedule != null) {
      _removeScheduleFromCache(targetSchedule);
    } else {
      // 긍정적 응답 구간 (응답 전에 캐시 먼저 업데이트)
      cache.update(
        targetDate,
        (value) => value.where((e) => e.id != id).toList(),
        ifAbsent: () => [],
      );
    }

    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)

    try {
      await NotificationService.instance.cancelReminder(id);   // API 호출 전 알림부터 즉시 취소
      if (id.startsWith('google_')) {
        await _googleSyncHelper.deleteEvent(id);
        await _googleSyncHelper.setGoogleEventDone(id, false);
      } else {
        await scheduleRepository.deleteSchedule(id: id);   // API 요청
      }
    } catch (_) {
      if (targetSchedule != null) {
        // 실패 시 원래 상태로 롤백
        _upsertScheduleToCache(targetSchedule);
      }
    } finally {
      _deletingIds.remove(id);   // 서버 처리 완료 후 목록에서 해제
    }

    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
  }

  // 캐시에 있는 동일한 시간 및 내용의 반복 일정을 모두 삭제
  Future<void> deleteMatchingSchedules(ScheduleModel target) async {
    final targetsToDelete = _collectMatchingSchedules(target);
    if (targetsToDelete.isEmpty) return;

    // 긍정적 응답 구간 (화면 에러 방지를 위해 모든 날짜의 캐시에서 한 번에 먼저 제거)
    _deletingIds.addAll(targetsToDelete.map((e) => e.id));   // 모든 반복 일정 ID를 삭제 중 목록에 등록
    // 캐시에서 한 번에 즉시 제거 (다일 일정의 모든 날짜 포함)
    for (final item in targetsToDelete) {
      _removeScheduleFromCache(item);
    }
    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)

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
          } catch (_) {
            _upsertScheduleToCache(item);
          } finally {
            _deletingIds.remove(item.id);
          }
        }),
      );
    }

    _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
  }

  // 완료 일정 일괄 삭제 
  Future<void> clearCompletedSchedules({
    required DateTime date,
    required bool includeGoogle,
  }) async {
    final normalized = RepeatDateHelper.normalizeDate(date);
    final targets = (cache[normalized] ?? []).where((s) {
      if (!s.isDone) return false;
      if (!includeGoogle && s.id.startsWith('google_')) return false;
      return true;
    }).toList();

    for (final schedule in targets) {
      await deleteSchedule(date: normalized, id: schedule.id);
    }
  }

  // 회원탈퇴 시 서버 데이터 + 로컬 캐시 모두 초기화
  Future<void> deleteAllUserData() async {
    await scheduleRepository.deleteAllSchedules();   // API 요청
    await NotificationService.instance.cancelAll();   // 예약된 모든 알림 일괄 취소
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('completed_google_event_ids');
    clearCache();
  }

  // Firestore 전체 로컬 일정을 JSON 파일로 내보내기 (공유 시트 호출)
  Future<int> exportSchedulesToJson() async {
    final allSchedules = await scheduleRepository.getAllSchedules();
    return ScheduleBackupHelper.shareBackupFile(allSchedules);
  }

  // JSON 파일에서 일정을 읽어와 일괄 복원 (중복 날짜 + 시작시간 + 종료시간 + 내용을 제외)
  Future<int?> importSchedulesFromJson() async {
    final imported = await ScheduleBackupHelper.pickAndParseBackupFile();
    if (imported == null) return null;   // 사용자가 파일 선택을 취소한 경우

    final existingAll = await scheduleRepository.getAllSchedules();
    int restoredCount = 0;

    for (final item in imported) {
      final normalizedDate = RepeatDateHelper.normalizeDate(item.date);

      // 동일한 날짜, 시간, 내용의 일정이 이미 있으면 중복 복원 건너뛰기
      final isDuplicate = existingAll.any((e) {
        final eDate = RepeatDateHelper.normalizeDate(e.date);
        return eDate == normalizedDate &&
            e.startTime == item.startTime &&
            e.startMinute == item.startMinute &&
            e.endTime == item.endTime &&
            e.endMinute == item.endMinute &&
            e.content == item.content;
      });
      if (isDuplicate) continue;

      final toCreate = item.copyWith(date: normalizedDate);
      await createSchedule(schedule: toCreate);
      existingAll.add(toCreate);   // 백업 파일 내부 중복도 함께 방지
      restoredCount++;
    }

    return restoredCount;
  }

  // 현재 선택된 날짜를 매개변수로 입력받은 날짜로 변경
  void changeSelectedDate({required DateTime date}) {
    selectedDate = RepeatDateHelper.normalizeDate(date);
    notifyListeners();   // 화면 리빌드 (build 함수 재실행)
  }

  // 등록된 모든 D-Day 일정을 다가오는 순으로 반환 (오늘, 미래 오름차순 -> 과거 내림차순)
  List<ScheduleModel> getDdaySchedules() =>
      ScheduleStatsHelper.getDdaySchedules(cache);

  // 특정 월의 완료된 일정 수, 전체 일정 수 반환
  ({int completed, int total}) getMonthlyCompletionStats(DateTime month) =>
      ScheduleStatsHelper.getMonthlyCompletionStats(cache, month);

  // 특정 월의 상세 통계 반환
  ({
    int total,
    int completed,
    Map<String, int> categoryCounts,
    int googleCount,
  }) getMonthlyDetailedStats(DateTime month) =>
      ScheduleStatsHelper.getMonthlyDetailedStats(cache, month);

  // 키워드가 포함된 일정 검색 (날짜순 -> 시작 시간순 정렬)
  List<ScheduleModel> searchSchedules(String query) =>
    ScheduleSearchHelper.search(cache, query);

  // 시간과 내용이 동일한 다른 일정이 2개 이상 있는지 확인 (반복 일정 여부 판별)
  bool hasMatchingSchedules(ScheduleModel target) {
    if (target.repeatType == RepeatType.none) return false;   // 복제된 일정 삭제 시 반복 일정 다이얼로그 방지
    return ScheduleSearchHelper.hasMatchingSchedules(cache, target);
  }

  // 로그아웃 시 일정 캐시 및 선택 날짜 초기화
  void clearCache() {
    _scheduleSubscription?.cancel();   // 실시간 동기화 구독 해지
    _scheduleSubscription = null;

    cache.clear();
    _loadedMonths.clear();
    _deletingIds.clear();
    _googleSyncHelper.reset();
    selectedDate = RepeatDateHelper.normalizeDate(DateTime.now());

    HomeWidgetService.instance.clear();   // 로그아웃 및 회원탈퇴 시 바탕화면 위젯 초기화
    notifyListeners();   // 화면 리빌드 (build 함수 재실행)
  }

  // 안드로이드 <-> iOS 간 실시간 동기화
  void startRealtimeSync() {
    _scheduleSubscription?.cancel();
    _scheduleSubscription = scheduleRepository.watchAllSchedules().listen(
      (allSchedules) {
        // 삭제 진행 중인 ID 제외
        final validSchedules = allSchedules
            .where((e) => !_deletingIds.contains(e.id))
            .toList();

        // 기존 캐시에서 구글 캘린더 일정만 보존하고 로컬 일정은 비움
        final Map<DateTime, List<ScheduleModel>> newCache = {};
        for (final entry in cache.entries) {
          final googleOnly =
              entry.value.where((e) => e.id.startsWith('google_')).toList();
          if (googleOnly.isNotEmpty) {
            newCache[entry.key] = googleOnly;
          }
        }

        // 서버에서 온 모든 일정(단일 + 연속 일정 전체 기간)을 새 캐시에 정확히 매핑
        for (final schedule in validSchedules) {
          final start = RepeatDateHelper.normalizeDate(schedule.date);
          final end = schedule.effectiveEndDate;
          final totalDays = end.difference(start).inDays.clamp(0, 365);

          for (int i = 0; i <= totalDays; i++) {
            final day = DateTime.utc(start.year, start.month, start.day + i);
            newCache.update(
              day,
              (list) => RepeatDateHelper.sortSchedules([...list, schedule]),
              ifAbsent: () => [schedule],
            );
          }
        }

        cache = newCache;
        _syncAndNotify();   // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
        NotificationService.instance.syncLocalReminders(validSchedules);   // 다른 기기 로컬 알림 자동 동기화
      },
      onError: (_) {},
    );
  }

  // 앱이 백그라운드에서 복귀했을 때 실시간 스트림 재연결
  void reconnectRealtimeSyncIfActive() {
    if (_scheduleSubscription != null) {
      startRealtimeSync();
    }
  }

  @override
  void dispose() {
    _scheduleSubscription?.cancel();
    super.dispose();
  }

  // 동일한 시간 및 내용의 반복 일정 수집 (다일 일정 중복 수집 방지)
  List<ScheduleModel> _collectMatchingSchedules(ScheduleModel target) {
    final List<ScheduleModel> matched = [];
    final Set<String> seenIds = {};

    for (final schedules in cache.values) {
      for (final item in schedules) {
        if (item.startTime == target.startTime &&
            item.endTime == target.endTime &&
            item.content == target.content &&
            seenIds.add(item.id)) {
          matched.add(item);
        }
      }
    }
    return matched;
  }

  // 시작일(date)부터 종료일(effectiveEndDate)까지 걸친 모든 날짜 캐시에 일정 반영
  void _upsertScheduleToCache(ScheduleModel schedule, {String? replaceId}) {
    final start = RepeatDateHelper.normalizeDate(schedule.date);
    final end = schedule.effectiveEndDate;
    final totalDays = end.difference(start).inDays.clamp(0, 365);

    for (int i = 0; i <= totalDays; i++) {
      final day = DateTime.utc(start.year, start.month, start.day + i);
      cache.update(
        day,
        (list) {
          final filtered = list
              .where((e) => e.id != schedule.id && (replaceId == null || e.id != replaceId))
              .toList();
          return RepeatDateHelper.sortSchedules([...filtered, schedule]);
        },
        ifAbsent: () => [schedule],
      );
    }
  }

  // 시작일에서 종료일 전체 캐시 중 특정 ID 일정 제거
  void _removeScheduleFromCache(ScheduleModel schedule) {
    final start = RepeatDateHelper.normalizeDate(schedule.date);
    final end = schedule.effectiveEndDate;
    final totalDays = end.difference(start).inDays.clamp(0, 365);

    for (int i = 0; i <= totalDays; i++) {
      final day = DateTime.utc(start.year, start.month, start.day + i);
      if (cache.containsKey(day)) {
        cache[day]!.removeWhere((e) => e.id == schedule.id);
        if (cache[day]!.isEmpty) cache.remove(day);
      }
    }
  }

  // 홈 위젯 및 브리핑 알림 동기화 + 화면 리빌드 일괄 호출 (build 함수 재실행)
  void _syncAndNotify() {
    final today = RepeatDateHelper.normalizeDate(DateTime.now());
    final todaySchedules = cache[today] ?? [];
    HomeWidgetService.instance.updateTodaySchedules(todaySchedules);
    HomeWidgetService.instance.updateWeeklySchedules(cache);
    NotificationService.instance.updateDailyBriefing(todaySchedules);
    notifyListeners();
  }
}