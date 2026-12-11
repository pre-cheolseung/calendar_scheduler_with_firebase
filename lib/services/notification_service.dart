import 'dart:ui';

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

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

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

    final startStr =
        '${schedule.startTime.toString().padLeft(2, '0')}:${schedule.startMinute.toString().padLeft(2, '0')}';
    final endStr =
        '${schedule.endTime.toString().padLeft(2, '0')}:${schedule.endMinute.toString().padLeft(2, '0')}';
    final timeInfo = isKo
        ? (minutes == 0
            ? '지금 시작 ($startStr - $endStr)'
            : '$minutes분 후 시작 ($startStr - $endStr)')
        : (minutes == 0
            ? 'Starting now ($startStr - $endStr)'
            : 'Starts in $minutes min ($startStr - $endStr)');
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
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'schedule_reminders',
          'Schedule Reminders',
          channelDescription: 'Notifications before scheduled events',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // 일정 수정 및 삭제 시 기존 알림 취소
  Future<void> cancelReminder(String scheduleId) async {
    await _plugin.cancel(id: _toNotificationId(scheduleId));
  }

  // 로그아웃 및 회원탈퇴 시 모든 예약 알림 일괄 취소
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // 스마트폰의 앱 알림 설정 화면으로 바로 이동
  Future<void> openNotificationSettings() async {
    await AppSettings.openAppSettings(type: AppSettingsType.notification);
  }
}