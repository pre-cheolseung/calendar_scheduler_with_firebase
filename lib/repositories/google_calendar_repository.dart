import 'dart:convert';

// import 'package:flutter/material.dart';

import 'package:calendar_scheduler/models/schedule_model.dart';
import 'package:calendar_scheduler/repositories/auth_repository.dart';
import 'package:calendar_scheduler/utils/repeat_date_helper.dart';

import 'package:http/http.dart' as http;

class GoogleCalendarRepository {
  final AuthRepository authRepository;

  int? _cachedDefaultReminderMinutes;   // 구글 캘린더 기본 알림 시간 캐시
  bool _hasFetchedDefaultReminder = false;

  GoogleCalendarRepository({
    required this.authRepository,
  });

  // 사용자의 구글 기본 캘린더 기본 알림 시간(분) 조회 및 캐싱
  Future<int?> _getDefaultReminderMinutes(Map<String, String> headers) async {
    if (_hasFetchedDefaultReminder) return _cachedDefaultReminderMinutes;

    try {
      final uri = Uri.https(
        'www.googleapis.com',
        '/calendar/v3/users/me/calendarList/primary',
      );
      final response = await http.get(uri, headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final defaults = data['defaultReminders'] as List<dynamic>?;
        if (defaults != null && defaults.isNotEmpty) {
          // 팝업(popup) 알림 우선, 없으면 첫 번째 기본 알림 사용
          final popup = defaults.whereType<Map<String, dynamic>>().firstWhere(
                (r) => r['method'] == 'popup',
                orElse: () => defaults.first as Map<String, dynamic>,
              );
          _cachedDefaultReminderMinutes = popup['minutes'] as int?;
        } else {
          _cachedDefaultReminderMinutes = null;
        }
        _hasFetchedDefaultReminder = true;
      }
    } catch (_) {
      // 조회 실패 시 다음 호출 때 재시도할 수 있도록 _hasFetchedDefaultReminder는 false 유지
    }

    return _cachedDefaultReminderMinutes;
  }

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
            // 구글 캘린더 기본 알림 (10분 전)
            googleReminderMinutes = await _getDefaultReminderMinutes(headers) ?? 10;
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

  // 'google_xxx' ID에서 실제 Google Calendar 이벤트 ID만 추출
  String _extractRawEventId(String scheduleId) {
    return scheduleId.startsWith('google_')
        ? scheduleId.substring('google_'.length)
        : scheduleId;
  }

  // 반복 일정 인스턴스 ID('abc123_20261212T000000Z')에서 원본 마스터 ID('abc123') 추출
  String? _extractMasterEventId(String rawId) {
    final match = RegExp(r'^(.+)_\d{8}(T\d{6}Z)?$').firstMatch(rawId);
    return match?.group(1);
  }

  // ScheduleModel을 Google Calendar API 요청 바디(Map)로 변환
  Map<String, dynamic> _toGoogleEventBody(ScheduleModel schedule) {
    final isAllDay = schedule.startTime == 0 &&
        schedule.startMinute == 0 &&
        schedule.endTime == 24 &&
        schedule.endMinute == 0;

    final Map<String, dynamic> startMap;
    final Map<String, dynamic> endMap;

    if (isAllDay) {
      final startStr =
          '${schedule.date.year}-${schedule.date.month.toString().padLeft(2, '0')}-${schedule.date.day.toString().padLeft(2, '0')}';
      final nextDay = DateTime.utc(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day + 1,
      );
      final endStr =
          '${nextDay.year}-${nextDay.month.toString().padLeft(2, '0')}-${nextDay.day.toString().padLeft(2, '0')}';
      startMap = {'date': startStr};
      endMap = {'date': endStr};
    } else {
      final startLocal = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
        schedule.startTime,
        schedule.startMinute,
      );
      final endLocal = schedule.endTime == 24
          ? DateTime(
              schedule.date.year,
              schedule.date.month,
              schedule.date.day + 1,
              0,
              0,
            )
          : DateTime(
              schedule.date.year,
              schedule.date.month,
              schedule.date.day,
              schedule.endTime,
              schedule.endMinute,
            );
      startMap = {
        'date': null,   // 기존 종일(date) 필드 명시적 해제
        'dateTime': startLocal.toUtc().toIso8601String(),
        'timeZone': 'Asia/Seoul',
      };
      endMap = {
        'date': null,   // 기존 종일(date) 필드 명시적 해제
        'dateTime': endLocal.toUtc().toIso8601String(),
        'timeZone': 'Asia/Seoul',
      };
    }

    return {
      'summary': schedule.content,
      'location': schedule.location ?? '',
      'description': schedule.memo ?? '',
      'start': startMap,
      'end': endMap,
      if (!isAllDay)
        'reminders': schedule.reminderMinutes != null
            ? {
                'useDefault': false,
                'overrides': [
                  {'method': 'popup', 'minutes': schedule.reminderMinutes},
                ],
              }
            : {'useDefault': false, 'overrides': []},
    };
  }

  // Google 캘린더에 새 일정 생성 (POST) -> 생성된 'google_이벤트ID' 반환
  Future<String?> createGoogleEvent(ScheduleModel schedule) async {
    final headers = await authRepository.getGoogleCalendarHeaders();
    if (headers == null) return null;

    final uri = Uri.https(
      'www.googleapis.com',
      '/calendar/v3/calendars/primary/events',
    );

    final response = await http.post(
      uri,
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(_toGoogleEventBody(schedule)),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final createdId = data['id'] as String?;
      return createdId != null ? 'google_$createdId' : null;
    }
    return null;
  }

  // Google 캘린더 일정 수정 (PATCH)
  Future<bool> updateGoogleEvent(ScheduleModel schedule) async {
    final headers = await authRepository.getGoogleCalendarHeaders();
    if (headers == null) return false;

    final rawId = Uri.encodeComponent(_extractRawEventId(schedule.id));
    final uri = Uri.https(
      'www.googleapis.com',
      '/calendar/v3/calendars/primary/events/$rawId',
    );

    final response = await http.patch(
      uri,
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode(_toGoogleEventBody(schedule)),
    );
    // debugPrint('Google PATCH (${response.statusCode}): ${response.body}');
    return response.statusCode == 200;
  }

  // Google 캘린더 일정 삭제 (DELETE: 반복 인스턴스 실패 시 원본 마스터 ID로 자동 재시도)
  Future<bool> deleteGoogleEvent(String scheduleId) async {
    final headers = await authRepository.getGoogleCalendarHeaders();
    if (headers == null) return false;

    final rawId = _extractRawEventId(scheduleId);
    final uri = Uri.https(
      'www.googleapis.com',
      '/calendar/v3/calendars/primary/events/${Uri.encodeComponent(rawId)}',
    );

    final response = await http.delete(uri, headers: headers);
    // debugPrint('Google DELETE (${response.statusCode}): ${response.body}');
    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    }

    // 반복 일정 인스턴스 개별 삭제 실패 시 원본 마스터 ID로 재시도
    final masterId = _extractMasterEventId(rawId);
    if (masterId != null) {
      final masterUri = Uri.https(
        'www.googleapis.com',
        '/calendar/v3/calendars/primary/events/${Uri.encodeComponent(masterId)}',
      );
      final retry = await http.delete(masterUri, headers: headers);
      return retry.statusCode == 200 || retry.statusCode == 204;
    }

    return false;
  }
}