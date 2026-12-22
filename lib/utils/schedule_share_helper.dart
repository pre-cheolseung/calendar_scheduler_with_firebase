import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';

import 'package:share_plus/share_plus.dart';

// 복사 및 외부 공유
class ScheduleShareHelper {
  static String formatScheduleText({
    required DateTime date,   // 일정 날짜 저장 변수
    required int startTime,   // 시작 시간 저장 변수
    required int startMinute,   // 시작 분 저장 변수
    required int endTime,   // 종료 시간 저장 변수
    required int endMinute,   // 종료 분 저장 변수
    required bool isAllDay,   // 종일 일정 상태 변수
    required String allDayLabel,   // 종일 일정 배지 변수
    required String title,   // 일정 내용 저장 변수
    required String location,   // 장소 (선택 사항)
    required String memo,   // 상세 메모 (선택 사항)
  }) {
    final dateStr =
        '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
    final timeStr = isAllDay
        ? allDayLabel
        : '${startTime.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}'
          ' ~ '
          '${endTime.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';

    final buffer = StringBuffer()..writeln('📅 $dateStr ($timeStr)');
    if (title.trim().isNotEmpty) buffer.writeln('📌 ${title.trim()}');
    if (location.trim().isNotEmpty) buffer.writeln('📍 ${location.trim()}');
    if (memo.trim().isNotEmpty) buffer.write('📝 ${memo.trim()}');
    return buffer.toString().trim();
  }

  // 일정 정보 외부 앱(카카오톡 및 메시지 등)으로 공유
  static Future<void> share({
    required DateTime date,
    required int startTime,
    required int startMinute,
    required int endTime,
    required int endMinute,
    required bool isAllDay,
    required String allDayLabel,
    required String title,
    required String location,
    required String memo,
  }) async {
    final text = formatScheduleText(
      date: date,
      startTime: startTime,
      startMinute: startMinute,
      endTime: endTime,
      endMinute: endMinute,
      isAllDay: isAllDay,
      allDayLabel: allDayLabel,
      title: title,
      location: location,
      memo: memo,
    );
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: title.trim().isNotEmpty ? title.trim() : null,
      ),
    );
  }

  // 일정 정보 클립보드에 복사
  static Future<void> copyToClipboard(
    BuildContext context, {
    required DateTime date,
    required int startTime,
    required int startMinute,
    required int endTime,
    required int endMinute,
    required bool isAllDay,
    required String allDayLabel,
    required String title,
    required String location,
    required String memo,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final text = formatScheduleText(
      date: date,
      startTime: startTime,
      startMinute: startMinute,
      endTime: endTime,
      endMinute: endMinute,
      isAllDay: isAllDay,
      allDayLabel: allDayLabel,
      title: title,
      location: location,
      memo: memo,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    AppSnackBar.showSuccess(context, l10n.scheduleCopied);
  }
}