import 'dart:convert';

// import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/auth_repository.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

import 'package:http/http.dart' as http;

class GoogleCalendarRepository {
  final AuthRepository authRepository;

  GoogleCalendarRepository({
    required this.authRepository,
  });

  // 특정 기간(start ~ end)의 구글 캘린더 일정을 날짜별로 묶어서 반환
  Future<Map<DateTime, List<ScheduleModel>>> getEventsForRange({
    required DateTime start,
    required DateTime end,
  }) async {
    final headers = await authRepository.getGoogleCalendarHeaders();
    if (headers == null) return {};

    final timeMin = DateTime.utc(start.year, start.month, start.day)
        .toIso8601String();
    final timeMax = DateTime.utc(end.year, end.month, end.day, 23, 59, 59)
        .toIso8601String();

    final uri = Uri.https(
      'www.googleapis.com',
      '/calendar/v3/calendars/primary/events',
      {
        'timeMin': timeMin,
        'timeMax': timeMax,
        'singleEvents': 'true',   // 반복 일정도 개별 날짜로 펼쳐서 수신
        'orderBy': 'startTime',
      },
    );

    final response = await http.get(uri, headers: headers);
    // debugPrint('Google Calendar Status: ${response.statusCode}');
    if (response.statusCode != 200) {
      // debugPrint('Google Calendar Error Body: ${response.body}');
      return {};
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>?) ?? [];

    final Map<DateTime, List<ScheduleModel>> result = {};

    for (final item in items) {
      final map = item as Map<String, dynamic>;
      final id = map['id'] as String? ?? '';
      final summary = (map['summary'] as String?)?.trim();
      final content = (summary != null && summary.isNotEmpty)
          ? summary
          : '(No title)';

      final startMap = map['start'] as Map<String, dynamic>?;
      final endMap = map['end'] as Map<String, dynamic>?;
      if (startMap == null || endMap == null) continue;

      DateTime eventDate;
      int startHour;
      int startMinute;
      int endHour;
      int endMinute;

      // 정각 단위 시간 지원
      // if (startMap['dateTime'] != null) {
      //   // 일반 시간 지정 일정 (로컬 시간대로 변환)
      //   final startDt = DateTime.parse(startMap['dateTime'] as String).toLocal();
      //   final endDt = DateTime.parse(endMap['dateTime'] as String).toLocal();

      //   eventDate = RepeatDateHelper.normalizeDate(startDt);
      //   startHour = startDt.hour;
      //   // 분 단위가 있거나 자정을 넘기는 경우 보정
      //   endHour = endDt.minute > 0 ? endDt.hour + 1 : endDt.hour;
      //   if (endHour <= startHour) endHour = startHour + 1;
      //   if (endHour > 24) endHour = 24;
      // } else if (startMap['date'] != null) {
      //   // 종일(All-day) 일정 (0시 ~ 24시로 표시)
      //   final parsed = DateTime.parse(startMap['date'] as String);
      //   eventDate = RepeatDateHelper.normalizeDate(parsed);
      //   startHour = 0;
      //   endHour = 24;
      // } else {
      //   continue;
      // }
      // 15분 단위 시간 지원
      if (startMap['dateTime'] != null) {
        // 일반 시간 지정 일정 (로컬 시간대로 변환)
        final startDt = DateTime.parse(startMap['dateTime'] as String).toLocal();
        final endDt = DateTime.parse(endMap['dateTime'] as String).toLocal();

        eventDate = RepeatDateHelper.normalizeDate(startDt);
        startHour = startDt.hour;
        startMinute = startDt.minute;
        endHour = endDt.hour;
        endMinute = endDt.minute;

        // 종료 시각이 시작 시각보다 이르거나 같으면 +15분 보정
        if (endHour * 60 + endMinute <= startHour * 60 + startMinute) {
          endMinute += 15;
          if (endMinute >= 60) {
            endHour = (endHour + 1).clamp(0, 24);
            endMinute = 0;
          }
        }
      } else if (startMap['date'] != null) {
        // 종일(All-day) 일정 (0시 ~ 24시로 표시)
        final parsed = DateTime.parse(startMap['date'] as String);
        eventDate = RepeatDateHelper.normalizeDate(parsed);
        startHour = 0;
        startMinute = 0;
        endHour = 24;
        endMinute = 0;
      } else {
        continue;
      }

      final rawLocation = (map['location'] as String?)?.trim();   // 구글 장소 자동 연결
      final rawDescription = (map['description'] as String?)?.trim();   // 구글 메모 자동 연결

      // 구글 캘린더 알림 파싱
      int? googleReminderMinutes;
      // 종일 일정은 정각 알림이 부자연스러우므로 시간이 지정된 일정에만 적용
      if (startMap['dateTime'] != null) {
        final remindersMap = map['reminders'] as Map<String, dynamic>?;
        if (remindersMap != null) {
          final overrides = remindersMap['overrides'] as List<dynamic>?;
          if (overrides != null && overrides.isNotEmpty) {
            final first = overrides.first as Map<String, dynamic>;
            googleReminderMinutes = first['minutes'] as int?;
          } else if (remindersMap['useDefault'] == true) {
            googleReminderMinutes = 10;   // 구글 캘린더 기본 알림 (10분 전)
          }
        }
      }

      // ScheduleModel 생성
      final schedule = ScheduleModel(
        id: 'google_$id',
        content: content,
        date: eventDate,
        startTime: startHour,
        endTime: endHour,
        startMinute: startMinute,
        endMinute: endMinute,
        location: (rawLocation != null && rawLocation.isNotEmpty)
            ? rawLocation
            : null,
        memo: (rawDescription != null && rawDescription.isNotEmpty)
            ? rawDescription
            : null,
        reminderMinutes: googleReminderMinutes
      );

      result.update(
        eventDate,
        (list) => [...list, schedule],
        ifAbsent: () => [schedule],
      );
    }

    return result;
  }
}