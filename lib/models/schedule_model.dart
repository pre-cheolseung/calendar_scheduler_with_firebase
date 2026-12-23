import 'package:calendar_scheduler/models/checklist_item.dart';
import 'package:calendar_scheduler/models/repeat_type.dart';

const Object _sentinel = Object();

class ScheduleModel {
  final String id;
  final DateTime date;
  final DateTime? endDate;   // 종료일 (null이거나 date와 같으면 당일 일정)
  final int startTime;
  final int endTime;
  final int startMinute;   // 시작 분 (0, 15, 30, 45)
  final int endMinute;   // 종료 분 (0, 15, 30, 45)
  final RepeatType repeatType;   // 반복 주기 (Default: RepeatType.none)
  final DateTime? repeatEndDate;   // 반복 종료일 (선택 사항)
  final String content;
  final List<ScheduleChecklistItem> checklist;
  final String? location;   // 장소 (선택 사항)
  final String? memo;   // 상세 메모 (선택 사항)
  final String? colorHex;   // 일정 색상 태그 16진수 문자열
  final int? reminderMinutes;   // 시작 전 알림(분) : null(없음), 0(정각), 10, 30, 60
  final bool isAllDay;   // 종일 일정 여부
  final bool isDone;   // 일정 완료 여부
  final bool isDday;   // D-Day 카운트다운 배지 표시 여부

  ScheduleModel({
    required this.id,
    required this.date,
    this.endDate,
    required this.startTime,
    required this.endTime,
    this.startMinute = 0,
    this.endMinute = 0,
    this.repeatType = RepeatType.none,
    this.repeatEndDate,
    required this.content,
    this.checklist = const [],
    this.location,
    this.memo,
    this.colorHex,
    this.reminderMinutes,
    this.isAllDay = false,
    this.isDone = false,
    this.isDday = false,
  });

  // JSON으로부터 모델을 만들어내는 생성자
  ScheduleModel.fromJson({
    required Map<String, dynamic> json,
  }) : id = json['id'],
      date = DateTime.parse(json['date']),
      endDate = json['endDate'] != null
          ? DateTime.tryParse(json['endDate'])
          : null,
      startTime = json['startTime'],
      endTime = json['endTime'],
      startMinute = json['startMinute'] ?? 0,
      endMinute = json['endMinute'] ?? 0,
      repeatType = RepeatType.values.firstWhere(
        (e) => e.name == json['repeatType'],
        orElse: () => RepeatType.none,
      ),
      repeatEndDate = json['repeatEndDate'] != null
          ? DateTime.tryParse(json['repeatEndDate'])
          : null,
      content = json['content'],
      checklist = (json['checklist'] as List<dynamic>?)
          ?.whereType<Map<String, dynamic>>()
          .map(ScheduleChecklistItem.fromMap)
          .toList() ??
      const [],
      location = json['location'],
      memo = json['memo'],
      colorHex = json['colorHex'],
      reminderMinutes = json['reminderMinutes'],
      isAllDay = json['isAllDay'] ?? false,
      isDone = json['isDone'] ?? false,
      isDday = json['isDday'] ?? false;

  // 모델을 다시 JSON으로 변환
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}',
      if (endDate != null)
        'endDate':
            '${endDate!.year}${endDate!.month.toString().padLeft(2, '0')}${endDate!.day.toString().padLeft(2, '0')}',
      'startTime': startTime,
      'endTime': endTime,
      'startMinute': startMinute,
      'endMinute': endMinute,
      if (repeatType != RepeatType.none) 'repeatType': repeatType.name,
      if (repeatType != RepeatType.none && repeatEndDate != null)
        'repeatEndDate':
            '${repeatEndDate!.year}${repeatEndDate!.month.toString().padLeft(2, '0')}${repeatEndDate!.day.toString().padLeft(2, '0')}',
      'content': content,
      if (checklist.isNotEmpty)
        'checklist': checklist.map((e) => e.toMap()).toList(),
      if (location != null && location!.isNotEmpty) 'location': location,
      if (memo != null && memo!.isNotEmpty) 'memo': memo,
      if (colorHex != null && colorHex!.isNotEmpty) 'colorHex': colorHex,
      if (reminderMinutes != null) 'reminderMinutes': reminderMinutes,
      if (isAllDay) 'isAllDay': true,
      'isDone': isDone,
      if (isDday) 'isDday': true,
    };
  }

  // 현재 모델을 특정 속성만 변환해서 새로 생성
  // 입력하지 않은 값들은 그대로 보존하고 입력해 준 값들만 새로 저장
  ScheduleModel copyWith({
    String? id,
    DateTime? date,
    Object? endDate = _sentinel,
    int? startTime,
    int? endTime,
    int? startMinute,
    int? endMinute,
    RepeatType? repeatType,
    Object? repeatEndDate = _sentinel,
    String? content,
    List<ScheduleChecklistItem>? checklist,
    Object? location = _sentinel,
    Object? memo = _sentinel,
    Object? colorHex = _sentinel,
    Object? reminderMinutes = _sentinel,
    bool? isAllDay,
    bool? isDone,
    bool? isDday,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      date: date ?? this.date,
      endDate: identical(endDate, _sentinel) ? this.endDate : endDate as DateTime?,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute ?? this.endMinute,
      repeatType: repeatType ?? this.repeatType,
      repeatEndDate: identical(repeatEndDate, _sentinel)
          ? this.repeatEndDate
          : repeatEndDate as DateTime?,
      content: content ?? this.content,
      checklist: checklist ?? this.checklist,
      location: identical(location, _sentinel) ? this.location : location as String?,
      memo: identical(memo, _sentinel) ? this.memo : memo as String?,
      colorHex: identical(colorHex, _sentinel) ? this.colorHex : colorHex as String?,
      reminderMinutes: identical(reminderMinutes, _sentinel)
          ? this.reminderMinutes
          : reminderMinutes as int?,
      isAllDay: isAllDay ?? this.isAllDay,
      isDone: isDone ?? this.isDone,
      isDday: isDday ?? this.isDday,
    );
  }

  // D-Day 카운트다운 문자열 반환 (isDday가 false면 null)
  String? ddayTextFor(DateTime targetDate) {
    if (!isDday) return null;
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final target = DateTime.utc(targetDate.year, targetDate.month, targetDate.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'D-Day';
    if (diff > 0) return 'D-$diff';
    return 'D+${diff.abs()}';
  }

  // 종료일 정규화 (없으면 시작일 반환)
  DateTime get effectiveEndDate => endDate != null
      ? DateTime.utc(endDate!.year, endDate!.month, endDate!.day)
      : DateTime.utc(date.year, date.month, date.day);

  // 하루를 넘기는 다일·야간 일정 여부
  bool get isMultiDay {
    final start = DateTime.utc(date.year, date.month, date.day);
    return effectiveEndDate.isAfter(start);
  }
}