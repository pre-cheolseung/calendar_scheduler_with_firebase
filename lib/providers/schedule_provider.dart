import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/repeat_type.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/auth_repository.dart';
import 'package:calendar_scheduler/repositories/schedule_repository.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class ScheduleProvider extends ChangeNotifier {
  // API 요청 로직을 담은 클래스
  final AuthRepository authRepository;
  final ScheduleRepository scheduleRepository;
  final FlutterSecureStorage storage = const FlutterSecureStorage();   // 보안 저장소

  static const _savedEmailKey = 'SAVED_EMAIL';   // 이메일 저장용 키
  static const _autoLoginKey = 'AUTO_LOGIN';   // 자동 로그인 여부용 키

  String? userEmail;   // 현재 로그인된 사용자 이메일 (필요 시 화면 표시용)

  DateTime selectedDate = RepeatDateHelper.normalizeDate(DateTime.now());   // 선택한 날짜
  Map<DateTime, List<ScheduleModel>> cache = {};   // 일정 정보를 저장해 둘 변수

  final Set<String> _deletingIds = {};   // 현재 서버에서 삭제 진행 중인 일정 ID 목록
  final Set<String> _loadedMonths = {};   // 이미 불러온 연-월 기록 (2026-12)

  // 생성자 (로그인 전이므로 초기 일정 조회 호출 제외)
  ScheduleProvider({
    required this.authRepository,
    required this.scheduleRepository,
  }) : super();

  // 이메일 로그인
  Future<void> login({
    required String email,
    required String password,
    bool rememberEmail = true,
    bool isAutoLogin = true,
  }) async {
    final user = await authRepository.loginWithEmail(
      email: email,
      password: password,
    );

    await _onLoginSuccess(
      user: user,
      rememberEmail: rememberEmail,
      isAutoLogin: isAutoLogin,
    );
  }

  // 이메일 회원가입
  Future<void> register({
    required String email,
    required String password,
    bool rememberEmail = true,
    bool isAutoLogin = true,
  }) async {
    final user = await authRepository.registerWithEmail(
      email: email,
      password: password,
    );

    await _onLoginSuccess(
      user: user,
      rememberEmail: rememberEmail,
      isAutoLogin: isAutoLogin,
    );
  }

  // 구글 소셜 로그인 (취소 시 false, 성공 시 true 반환)
  Future<bool> loginWithGoogle({
    bool isAutoLogin = true,
  }) async {
    final user = await authRepository.signInWithGoogle();
    if (user == null) return false;   // 사용자가 창을 닫아 취소한 경우

    await _onLoginSuccess(
      user: user,
      rememberEmail: false,   // 소셜 로그인은 이메일 입력칸에 덮어쓰지 않음 (이메일 저장 체크 상태 사용하지 않음)
      isAutoLogin: isAutoLogin,
    );
    return true;
  }

  // 공통 로그인 후처리 (이메일 저장 및 자동 로그인 설정 기록)
  Future<void> _onLoginSuccess({
    required User? user,
    required bool rememberEmail,
    required bool isAutoLogin,
  }) async {
    userEmail = user?.email;

    if (rememberEmail && userEmail != null) {
      await storage.write(key: _savedEmailKey, value: userEmail);
    } else if (!rememberEmail) {
      await storage.delete(key: _savedEmailKey);
    }

    await storage.write(key: _autoLoginKey, value: isAutoLogin.toString());
    notifyListeners();
  }

  // 로그아웃
  Future<void> logout() async {
    await authRepository.signOut();

    userEmail = null;
    cache.clear();
    _loadedMonths.clear();
    selectedDate = RepeatDateHelper.normalizeDate(DateTime.now());
    await storage.delete(key: _autoLoginKey);

    notifyListeners();
  }

  // 앱 시작 시 자동 로그인 확인
  Future<bool> autoLogin() async {
    final isAutoLogin = await storage.read(key: _autoLoginKey);
    final currentUser = authRepository.currentUser;

    // 자동 로그인 체크가 켜져 있고 Firebase 세션이 살아 있는 경우
    if (isAutoLogin == 'true' && currentUser != null) {
      userEmail = currentUser.email;
      await initTodaySchedule();
      return true;
    }

    // 자동 로그인을 껐던 상태라면 기존 Firebase 세션 정리
    if (currentUser != null) {
      await authRepository.signOut();
    }
    return false;
  }

  // 저장된 이메일 호출 (AuthScreen에서 사용)
  Future<String?> getSavedEmail() async {
    return await storage.read(key: _savedEmailKey);
  }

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
    final sorted = RepeatDateHelper.sortSchedules(filtered);   // 시작 시간순(같으면 종료 시간순)으로 정렬

    // 선택한 날짜의 일정들 업데이트
    cache.update(
      targetDate,
      (value) => sorted,
      ifAbsent: () => sorted,
    );

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
  }

  // 특정 월(1일 ~ 말일)의 모든 일정을 한 번에 불러오는 함수
  Future<void> getSchedulesForMonth(
    DateTime month, {
    bool forceRefresh = false,
  }) async {
    final monthKey = '${month.year}-${month.month}';

    // 이미 불러온 달이면 서버에 30번 다시 요청하지 않고 즉시 종료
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
        notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
      }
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
      (value) => RepeatDateHelper.sortSchedules([...value, newSchedule]),      // 시작 시간순(같으면 종료 시간순)으로 정렬
      ifAbsent: () => [newSchedule],
    );

    notifyListeners();   // 캐시 업데이트 반영

    try {
      final savedSchedule =
        await scheduleRepository.createSchedule(
          schedule: schedule.copyWith(date: targetDate),
        );   // API 요청
      // debugPrint('Server response complete! Issued ID: $savedSchedule');

      // 서버 응답 기반으로 캐시 업데이트
      cache.update(
        targetDate,
        (value) => value
          .map((e) => e.id == tempId ? e.copyWith(id: savedSchedule) : e)
          .toList(),
      );
    } catch (e) {
      // 생성 실패 시 캐시 롤백
      cache.update(
        targetDate,
        (value) => value.where((e) => e.id != tempId).toList(),
      );
    }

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
        (value) => RepeatDateHelper.sortSchedules([...value, item.tempSchedule]),      // 시작 시간순(같으면 종료 시간순)으로 정렬
        ifAbsent: () => [item.tempSchedule],
      );
    }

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
            // 발급받은 진짜 ID로 교체
            cache.update(
              item.date,
              (value) => value
                  .map((e) => e.id == item.tempId ? e.copyWith(id: savedId) : e)
                  .toList(),
            );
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
    // Cache 키와 100% 일치하도록 DateTime.utc로 날짜 정규화
    final targetDate = RepeatDateHelper.normalizeDate(oldSchedule.date);

    final uuid = Uuid();
    final tempId = uuid.v4();
    final tempSchedule = newSchedule.copyWith(id: tempId);

    // 긍정적 응답 구간 (캐시에서 기존 일정을 새 일정으로 즉시 교체 후 정렬)
    cache.update(
      targetDate,
      // 시작 시간순(같으면 종료 시간순)으로 정렬
      (value) => RepeatDateHelper.sortSchedules(
        value
            .map((e) => e.id == oldSchedule.id ? tempSchedule : e)
            .toList(),
      ),
      ifAbsent: () => [tempSchedule],
    );

    notifyListeners();   // 캐시 업데이트 반영

    try {
      // 서버에 새 일정 생성 후 기존 일정 삭제
      final savedId = 
        await scheduleRepository.createSchedule(
          schedule: newSchedule.copyWith(date: targetDate),
        );   // API 요청
        await scheduleRepository.deleteSchedule(
          id: oldSchedule.id,
        );   // API 요청

      // 서버에서 발급받은 진짜 ID로 캐시 갱신
      cache.update(
        targetDate,
        (value) => value
            .map((e) => e.id == tempId ? e.copyWith(id: savedId) : e)
            .toList(),
      );
    } catch (e) {
      // 실패 시 원래 일정으로 롤백
      cache.update(
        targetDate,
        // 시작 시간순(같으면 종료 시간순)으로 정렬
        (value) => RepeatDateHelper.sortSchedules(
          value
              .map((e) => e.id == tempId ? oldSchedule : e)
              .toList(),
        ),
      );
    }

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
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

    notifyListeners();   // 캐시 업데이트 반영

    try {
      await scheduleRepository.deleteSchedule(id: id);   // API 요청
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

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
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
            await scheduleRepository.deleteSchedule(id: item.id);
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

    notifyListeners();   // 리슨하는 위젯들 업데이트 (HomeScreen 위젯의 build 함수 재실행)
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
        if (item.content.toLowerCase().contains(trimmed)) {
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
}