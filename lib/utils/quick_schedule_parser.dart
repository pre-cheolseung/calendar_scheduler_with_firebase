import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/models/schedule_model.dart';

class QuickParsedSchedule {
  final DateTime date;
  final DateTime? endDate;
  final int startTime;
  final int startMinute;
  final int endTime;
  final int endMinute;
  final bool isAllDay;
  final String content;

  const QuickParsedSchedule({
    required this.date,
    this.endDate,
    required this.startTime,
    required this.startMinute,
    required this.endTime,
    required this.endMinute,
    required this.isAllDay,
    required this.content,
  });

  ScheduleModel toScheduleModel({int? defaultReminderMinutes}) {
    return ScheduleModel(
      id: 'new_model',
      date: date,
      endDate: endDate,
      startTime: startTime,
      endTime: endTime,
      startMinute: startMinute,
      endMinute: endMinute,
      content: content,
      colorHex: colorToHex(primaryColor),
      reminderMinutes: defaultReminderMinutes,
      isAllDay: isAllDay,
    );
  }
}

class QuickScheduleParser {
  // 자연어 한 줄 텍스트를 날짜, 시간, 제목으로 파싱
  static QuickParsedSchedule parse(
    String input, {
    required DateTime baseDate,
  }) {
    String text = input.trim();
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    DateTime parsedDate = DateTime.utc(
      baseDate.year,
      baseDate.month,
      baseDate.day,
    );

    // 종일 키워드 감지 ('종일', '하루종일', 'all day', 'all-day')
    bool isAllDay = false;
    final allDayRegex = RegExp(
      r'(하루\s*종일|종일|all[\s-]?day)',
      caseSensitive: false,
    );
    if (allDayRegex.hasMatch(text)) {
      isAllDay = true;
      text = text.replaceAll(allDayRegex, ' ');
    }

    // 날짜 파싱 (상대 날짜 -> 요일 -> M월 D일 / M/D)
    bool dateMatched = false;

    // 오늘 / 내일 / 모레 / 글피 / tomorrow / today
    final relKoRegex = RegExp(r'(오늘|내일|모레|글피)');
    final relKoMatch = relKoRegex.firstMatch(text);
    if (relKoMatch != null) {
      final token = relKoMatch.group(1)!;
      final offset = switch (token) {
        '오늘' => 0,
        '내일' => 1,
        '모레' => 2,
        '글피' => 3,
        _ => 0,
      };
      parsedDate = DateTime.utc(today.year, today.month, today.day + offset);
      text = text.replaceFirst(relKoMatch.group(0)!, ' ');
      dateMatched = true;
    }

    if (!dateMatched) {
      final relEnRegex = RegExp(r'\b(today|tomorrow)\b', caseSensitive: false);
      final relEnMatch = relEnRegex.firstMatch(text);
      if (relEnMatch != null) {
        final token = relEnMatch.group(1)!.toLowerCase();
        final offset = token == 'tomorrow' ? 1 : 0;
        parsedDate = DateTime.utc(today.year, today.month, today.day + offset);
        text = text.replaceFirst(relEnMatch.group(0)!, ' ');
        dateMatched = true;
      }
    }

    // 요일 파싱 (다음주 금요일, 이번주 월요일, 금요일, Fri, Friday)
    if (!dateMatched) {
      final koWeekdayRegex = RegExp(
        r'(다음\s*주\s*|이번\s*주\s*)?(월|화|수|목|금|토|일)요일',
      );
      final koWdMatch = koWeekdayRegex.firstMatch(text);
      if (koWdMatch != null) {
        final prefix = (koWdMatch.group(1) ?? '').replaceAll(' ', '');
        final wdChar = koWdMatch.group(2)!;
        final targetWd = switch (wdChar) {
          '월' => DateTime.monday,
          '화' => DateTime.tuesday,
          '수' => DateTime.wednesday,
          '목' => DateTime.thursday,
          '금' => DateTime.friday,
          '토' => DateTime.saturday,
          '일' => DateTime.sunday,
          _ => today.weekday,
        };
        int diff = (targetWd - today.weekday + 7) % 7;
        if (prefix == '다음주') {
          diff = diff == 0 ? 7 : diff + 7;
        }
        parsedDate = DateTime.utc(today.year, today.month, today.day + diff);
        text = text.replaceFirst(koWdMatch.group(0)!, ' ');
        dateMatched = true;
      }
    }

    if (!dateMatched) {
      final enWeekdayRegex = RegExp(
        r'\b(next\s+)?(mon|monday|tue|tuesday|wed|wednesday|thu|thursday|fri|friday|sat|saturday|sun|sunday)\b',
        caseSensitive: false,
      );
      final enWdMatch = enWeekdayRegex.firstMatch(text);
      if (enWdMatch != null) {
        final isNext = enWdMatch.group(1) != null;
        final wdStr = enWdMatch.group(2)!.toLowerCase().substring(0, 3);
        final targetWd = switch (wdStr) {
          'mon' => DateTime.monday,
          'tue' => DateTime.tuesday,
          'wed' => DateTime.wednesday,
          'thu' => DateTime.thursday,
          'fri' => DateTime.friday,
          'sat' => DateTime.saturday,
          'sun' => DateTime.sunday,
          _ => today.weekday,
        };
        int diff = (targetWd - today.weekday + 7) % 7;
        if (isNext) {
          diff = diff == 0 ? 7 : diff + 7;
        }
        parsedDate = DateTime.utc(today.year, today.month, today.day + diff);
        text = text.replaceFirst(enWdMatch.group(0)!, ' ');
        dateMatched = true;
      }
    }

    // 명시적 날짜 (12월 25일, 12/25, 12.25)
    if (!dateMatched) {
      final explicitRegex = RegExp(
        r'(?:(\d{1,2})\s*월\s*(\d{1,2})\s*일|\b(\d{1,2})[/.](\d{1,2})\b)',
      );
      final expMatch = explicitRegex.firstMatch(text);
      if (expMatch != null) {
        final mStr = expMatch.group(1) ?? expMatch.group(3);
        final dStr = expMatch.group(2) ?? expMatch.group(4);
        final month = int.tryParse(mStr ?? '');
        final day = int.tryParse(dStr ?? '');
        if (month != null &&
            day != null &&
            month >= 1 &&
            month <= 12 &&
            day >= 1 &&
            day <= 31) {
          int year = today.year;
          final candidate = DateTime.utc(year, month, day);
          // 이미 지난 날짜(12월에 '1월 5일' 입력)면 내년으로 자동 보정
          if (candidate.isBefore(today)) {
            year += 1;
          }
          parsedDate = DateTime.utc(year, month, day);
          text = text.replaceFirst(expMatch.group(0)!, ' ');
          dateMatched = true;
        }
      }
    }

    // 시간 파싱 (범위 '10시~12시', '14:00-15:30' 또는 단일 '오후 3시 30분', '3pm', '19:30')
    DateTime? parsedEndDate;
    int startHour = 9;
    int startMinute = 0;
    int endHour = 10;
    int endMinute = 0;

    if (isAllDay) {
      startHour = 0;
      startMinute = 0;
      endHour = 23;
      endMinute = 59;
    } else {
      // 시간 범위 패턴 (오후 2시~4시, 10:00-11:30, 14시~16시)
      final rangeRegex = RegExp(
        r'(?:from\s+)?(오전|오후|아침|점심|저녁|밤|am|pm)?\s*(\d{1,2})(?::(\d{2})|\s*시(?:\s*(\d{1,2})\s*분|\s*반)?)?\s*(?:[~\-–]|부터|to)\s*(오전|오후|아침|점심|저녁|밤|am|pm)?\s*(\d{1,2})(?::(\d{2})|\s*시(?:\s*(\d{1,2})\s*분|\s*반)?)(?:\s*까지)?',
        caseSensitive: false,
      );
      final rangeMatch = rangeRegex.firstMatch(text);

      if (rangeMatch != null) {
        final m1 = rangeMatch.group(1);
        final h1 = int.parse(rangeMatch.group(2)!);
        final min1 = _parseMinute(
          colonMin: rangeMatch.group(3),
          koMin: rangeMatch.group(4),
          rawText: rangeMatch.group(0)!,
        );
        final m2 = rangeMatch.group(5) ?? m1;
        final h2 = int.parse(rangeMatch.group(6)!);
        final min2 = _parseMinute(
          colonMin: rangeMatch.group(7),
          koMin: rangeMatch.group(8),
          rawText: rangeMatch.group(0)!,
        );

        startHour = _applyMeridiem(h1, m1);
        startMinute = _snapMinute(min1);
        endHour = _applyMeridiem(h2, m2);
        endMinute = _snapMinute(min2);

        // 종료 시각이 시작 시각보다 빠르면 다음 날(익일)로 넘어가는 야간 일정으로 자동 인식
        if (endHour * 60 + endMinute <= startHour * 60 + startMinute) {
          parsedEndDate = DateTime.utc(
            parsedDate.year,
            parsedDate.month,
            parsedDate.day + 1
          );
          endHour = 0; endMinute = startMinute;
        }
        text = text.replaceFirst(rangeMatch.group(0)!, ' ');
      } else {
        // 단일 시각 패턴 (오후 3시 30분, 저녁 7시, 19:30, 3:30pm, 3pm)
        final singleRegex = RegExp(
          r'(?:(오전|오후|아침|점심|저녁|밤)\s*)?(\d{1,2})(?::(\d{2})|\s*시(?:\s*(\d{1,2})\s*분|\s*반)?)(?:\s*(am|pm))?|\b(\d{1,2})(?::(\d{2}))?\s*(am|pm)\b',
          caseSensitive: false,
        );
        final singleMatch = singleRegex.firstMatch(text);
        if (singleMatch != null) {
          final isEnOnly = singleMatch.group(6) != null;
          final meridiem = isEnOnly
              ? singleMatch.group(8)
              : (singleMatch.group(1) ?? singleMatch.group(5));
          final rawH = int.parse(
            isEnOnly ? singleMatch.group(6)! : singleMatch.group(2)!,
          );
          final rawMin = isEnOnly
              ? (int.tryParse(singleMatch.group(7) ?? '0') ?? 0)
              : _parseMinute(
                  colonMin: singleMatch.group(3),
                  koMin: singleMatch.group(4),
                  rawText: singleMatch.group(0)!,
                );

          startHour = _applyMeridiem(rawH, meridiem);
          startMinute = _snapMinute(rawMin);

          // 기본 1시간 일정으로 종료 시간 자동 설정 (23시인 경우 23:59 제한)
          if (startHour >= 23) {
            endHour = 23;
            endMinute = 45;
          } else {
            endHour = startHour + 1;
            endMinute = startMinute;
          }
          text = text.replaceFirst(singleMatch.group(0)!, ' ');
        }
      }
    }

    // 남은 문자열 정리 -> 제목 추출 (비어 있으면 기본 '새 일정')
    final cleanedTitle = text
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'^[,\-에]\s*'), '')
        .trim();

    return QuickParsedSchedule(
      date: parsedDate,
      endDate: parsedEndDate,
      startTime: startHour.clamp(0, 23),
      startMinute: startMinute,
      endTime: endHour.clamp(0, 23),
      endMinute: endMinute,
      isAllDay: isAllDay,
      content: cleanedTitle.isEmpty ? '새 일정' : cleanedTitle,
    );
  }

  static int _parseMinute({
    String? colonMin,
    String? koMin,
    required String rawText,
  }) {
    if (colonMin != null) return int.tryParse(colonMin) ?? 0;
    if (koMin != null) return int.tryParse(koMin) ?? 0;
    if (rawText.contains('반')) return 30;
    return 0;
  }

  // 앱의 15분 단위(0, 15, 30, 45)와 호환되도록 가장 가까운 15분 단위로 정렬
  static int _snapMinute(int minute) {
    if (minute < 8) return 0;
    if (minute < 23) return 15;
    if (minute < 38) return 30;
    return 45;
  }

  static int _applyMeridiem(int hour, String? meridiem) {
    if (meridiem == null) return hour.clamp(0, 23);
    final m = meridiem.toLowerCase();
    final isPm = m == '오후' || m == '점심' || m == '저녁' || m == '밤' || m == 'pm';
    final isAm = m == '오전' || m == '아침' || m == 'am';

    if (isPm && hour >= 1 && hour <= 11) {
    return hour + 12;
    }
    if (isAm && hour == 12) {
    return 0;
    }
    return hour.clamp(0, 23);
  }
}