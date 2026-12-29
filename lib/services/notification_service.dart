import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';

import 'package:app_settings/app_settings.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// 초기화, 권한 요청, 알림 예약, 취소 서비스
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static const int _dailyBriefingId = 999999;
  static const String _briefingEnabledKey = 'daily_briefing_enabled';
  static const String _briefingHourKey = 'daily_briefing_hour';
  static const String _briefingMinuteKey = 'daily_briefing_minute';
  static const String _defaultReminderKey = 'default_reminder_minutes';

  // 앱 시작 시 1회 초기화 및 권한 요청
  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Seoul'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      ),
    );

    // Android 13+ 알림 권한 및 정확한 알람 권한 요청
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();
  }

  // 알림 설정 시 권한 확인 및 재요청 (허용 시 true, 거부/차단 시 false 반환)
  Future<bool> ensurePermission() async {
    // Android 권한 확인 및 요청
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final enabled = await androidImpl.areNotificationsEnabled() ?? false;
      if (enabled) {
        await androidImpl.requestExactAlarmsPermission();
        return true;
      }
      final granted =
          await androidImpl.requestNotificationsPermission() ?? false;
      if (granted) {
        await androidImpl.requestExactAlarmsPermission();
      }
      return granted;
    }

    // iOS 권한 확인 및 요청
    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosImpl != null) {
      final granted = await iosImpl.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
      return granted;
    }

    return true;
  }

  // 일정 ID 문자열을 고유한 정수 알림 ID로 변환
  int _toNotificationId(String scheduleId) => scheduleId.hashCode & 0x7FFFFFFF;

  // 저장된 앱 언어 설정(없으면 기기 시스템 언어)이 한국어인지 확인
  Future<bool> _isKorean() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString('app_locale_code');
    if (savedCode != null) {
      return savedCode == 'ko';
    }
    return PlatformDispatcher.instance.locale.languageCode == 'ko';
  }

  // 일정 시작 전 로컬 푸시 알림 예약 (이미 지난 시간이면 자동 취소)
  Future<void> scheduleReminder(ScheduleModel schedule) async {
    await cancelReminder(schedule.id);

    final minutes = schedule.reminderMinutes;
    if (minutes == null) return;

    // final notifyTime = DateTime.now().add(const Duration(seconds: 10)); // 테스트용 임시 코드 (10초 뒤 알림)
    /**********************************************************************/
    final startDateTime = DateTime(
      schedule.date.year,
      schedule.date.month,
      schedule.date.day,
      schedule.startTime,
      schedule.startMinute,
    );
    final notifyTime = startDateTime.subtract(Duration(minutes: minutes));

    if (notifyTime.isBefore(DateTime.now())) return;
    /**********************************************************************/
    
    final isKo = await _isKorean();
    final l10n = lookupAppLocalizations(Locale(isKo ? 'ko' : 'en'));

    final startStr =
        '${schedule.startTime.toString().padLeft(2, '0')}:${schedule.startMinute.toString().padLeft(2, '0')}';
    final endStr =
        '${schedule.endTime.toString().padLeft(2, '0')}:${schedule.endMinute.toString().padLeft(2, '0')}';
    final timeInfo = minutes == 0
        ? l10n.reminderStartingNow(startStr, endStr)
        : l10n.reminderStartsInMinutes(minutes, startStr, endStr);
    // 구글 일정일 때 · Google Calendar가 표시
    final parts = <String>[
      timeInfo,
      if (schedule.location != null && schedule.location!.isNotEmpty)
        schedule.location!,
      if (schedule.id.startsWith('google_')) 'Google Calendar',
    ];

    await _plugin.zonedSchedule(
      id: _toNotificationId(schedule.id),
      title: schedule.content,   // 첫 줄(굵은 제목): 일정 내용
      // 둘째 줄(본문): 시간 범위 및 장소
      // body: schedule.location != null && schedule.location!.isNotEmpty
      //     ? '$timeInfo · ${schedule.location}'
      //     : timeInfo,
      body: parts.join(' · '),   // 둘째 줄(본문): 시간 범위 및 장소, 알림 출처
      scheduledDate: tz.TZDateTime.from(notifyTime, tz.local),
      payload: '${schedule.id}|${schedule.date.toIso8601String().split('T').first}',   // 어떤 일정의 알림인지 식별
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'schedule_reminders',
          l10n.channelScheduleRemindersName,
          channelDescription: l10n.channelScheduleRemindersDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // 일정 수정 및 삭제 시 기존 알림 취소
  Future<void> cancelReminder(String scheduleId) async {
    await _plugin.cancel(id: _toNotificationId(scheduleId));
  }

  // 지정된 조회 기간(firstDay ~ lastDay) 내의 예약된 구글 알림 중,
  // 현재 유효한 구글 일정 ID 목록에 없는 삭제된 알림만 기기에서 제거
  Future<void> pruneStaleGoogleReminders({
    required Set<String> validActiveGoogleIds,
    required DateTime firstDay,
    required DateTime lastDay,
  }) async {
    final pending = await _plugin.pendingNotificationRequests();
    final startBound = DateTime.utc(firstDay.year, firstDay.month, firstDay.day);
    final endBound = DateTime.utc(lastDay.year, lastDay.month, lastDay.day);

    for (final req in pending) {
      final payload = req.payload;
      // 구버전(payload == null) 예약 중 브리핑 알림(_dailyBriefingId)이 아니면서 구글 알림 표시가 있는 항목 정리
      if (payload == null) {
        if (req.id != _dailyBriefingId && (req.body?.contains('Google Calendar') ?? false)) {
          await _plugin.cancel(id: req.id);
        }
        continue;
      }

      final parts = payload.split('|');
      final scheduleId = parts[0];

      // 날짜 정보가 함께 저장된 경우, 현재 조회 중인 월(firstDay ~ lastDay) 범위 밖의 알림은 건드리지 않음
      if (parts.length >= 2) {
        final eventDate = DateTime.tryParse(parts[1]);
        if (eventDate != null) {
          final normDate = DateTime.utc(eventDate.year, eventDate.month, eventDate.day);
          if (normDate.isBefore(startBound) || normDate.isAfter(endBound)) {
            continue;
          }
        }
      }

      if (!validActiveGoogleIds.contains(scheduleId)) {
        await _plugin.cancel(id: req.id);
      }
    }
  }

  // 실시간 동기화(snapshots)로 받은 전체 로컬 일정을 기준으로 현재 기기의 예약 알림을 일괄 동기화
  Future<void> syncLocalReminders(List<ScheduleModel> allSchedules) async {
    final pending = await _plugin.pendingNotificationRequests();
    final validLocalIds = <String>{};

    // 알림이 설정되어 있고 미완료 상태이며 미래 시간인 일정은 예약 또는 최신화
    for (final schedule in allSchedules) {
      if (schedule.id.startsWith('google_')) continue;
      if (schedule.isDone || schedule.reminderMinutes == null) continue;

      final startDateTime = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
        schedule.startTime,
        schedule.startMinute,
      );
      final notifyTime =
          startDateTime.subtract(Duration(minutes: schedule.reminderMinutes!));

      if (notifyTime.isAfter(DateTime.now())) {
        validLocalIds.add(schedule.id);
        await scheduleReminder(schedule);
      }
    }

    // 기기에 예약되어 있던 기존 로컬 알림 중 삭제, 완료, 알림해제된 항목 취소
    for (final req in pending) {
      if (req.id == _dailyBriefingId) continue;
      final payload = req.payload;
      if (payload == null) continue;

      final scheduleId = payload.split('|').first;
      // 구글 일정 알림 제외
      if (scheduleId.startsWith('google_')) continue;

      if (!validLocalIds.contains(scheduleId)) {
        await _plugin.cancel(id: req.id);
      }
    }
  }

  // 로그아웃 및 회원탈퇴 시 모든 예약 알림 일괄 취소
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // 스마트폰의 앱 알림 설정 화면으로 바로 이동
  Future<void> openNotificationSettings() async {
    await AppSettings.openAppSettings(type: AppSettingsType.notification);
  }

  // 브리핑 알림 설정 조회 (켜져 있으면 TimeOfDay 반환, 꺼져 있으면 null)
  Future<TimeOfDay?> getDailyBriefingTime() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_briefingEnabledKey) ?? false;
    if (!enabled) return null;
    final hour = prefs.getInt(_briefingHourKey) ?? 8;
    final minute = prefs.getInt(_briefingMinuteKey) ?? 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  // 브리핑 알림 켜기 및 시간 저장 후 오늘 일정 기준으로 즉시 예약
  Future<void> setDailyBriefing(
    TimeOfDay time,
    List<ScheduleModel> todaySchedules,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_briefingEnabledKey, true);
    await prefs.setInt(_briefingHourKey, time.hour);
    await prefs.setInt(_briefingMinuteKey, time.minute);
    await updateDailyBriefing(todaySchedules);
  }

  // 브리핑 알림 끄기 및 예약 취소
  Future<void> disableDailyBriefing() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_briefingEnabledKey, false);
    await _plugin.cancel(id: _dailyBriefingId);
  }

  // 오늘 일정 목록이 바뀔 때마다 매일 지정 시각의 브리핑 알림 내용을 최신화
  Future<void> updateDailyBriefing(List<ScheduleModel> todaySchedules) async {
    final time = await getDailyBriefingTime();
    await _plugin.cancel(id: _dailyBriefingId);
    if (time == null) return;

    final isKo = await _isKorean();
    final l10n = lookupAppLocalizations(Locale(isKo ? 'ko' : 'en'));
    final activeSchedules = todaySchedules.where((s) => !s.isDone).toList();

    final String title;
    final String body;
    if (activeSchedules.isEmpty) {
      title = l10n.briefingEmptyTitle;
      body = l10n.briefingEmptyBody;
    } else {
      final first = activeSchedules.first;
      final firstTime =
          '${first.startTime.toString().padLeft(2, '0')}:${first.startMinute.toString().padLeft(2, '0')}';
      title = l10n.briefingCountTitle(activeSchedules.length);
      body = l10n.briefingFirstBody(firstTime, first.content);
    }

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: _dailyBriefingId,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_briefing',
          l10n.channelDailyBriefingName,
          channelDescription: l10n.channelDailyBriefingDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,   // 매일 같은 시각 반복!
    );
  }

  // 기본 알림 시간 조회 (설정 안 함이면 null, 설정됨이면 0, 10, 30, 60 반환)
  Future<int?> getDefaultReminderMinutes() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_defaultReminderKey)) return null;
    final val = prefs.getInt(_defaultReminderKey);
    if (val == null || val < 0) return null;
    return val;
  }

  // 기본 알림 시간 저장 (null이면 -1로 저장하여 '없음' 구분)
  Future<void> setDefaultReminderMinutes(int? minutes) async {
    final prefs = await SharedPreferences.getInstance();
    if (minutes == null) {
      await prefs.setInt(_defaultReminderKey, -1);
    } else {
      await prefs.setInt(_defaultReminderKey, minutes);
    }
  }
}