import 'dart:convert';
import 'dart:io';

import 'package:calendar_scheduler/models/schedule_model.dart';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ScheduleBackupHelper {
  // 일정 목록을 날짜·시간순 정렬 후 포맷팅된 JSON 문자열로 변환 (구글 외부 일정 제외)
  static String exportSchedulesToJson(List<ScheduleModel> schedules) {
    final localOnly = schedules
        .where((s) => !s.id.startsWith('google_'))
        .toList()
      ..sort((a, b) {
        final dateCmp = a.date.compareTo(b.date);
        if (dateCmp != 0) return dateCmp;
        final startCmp = (a.startTime * 60 + a.startMinute)
            .compareTo(b.startTime * 60 + b.startMinute);
        if (startCmp != 0) return startCmp;
        return (a.endTime * 60 + a.endMinute)
            .compareTo(b.endTime * 60 + b.endMinute);
      });

    final serialized = localOnly.map((s) => s.toJson()).toList();

    final payload = {
      'app': 'calendar_scheduler',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'count': serialized.length,
      'schedules': serialized,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  // JSON 문자열을 검증하고 ScheduleModel 리스트로 복원
  static List<ScheduleModel> parseBackupJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic> || decoded['schedules'] is! List) {
      throw const FormatException('Invalid backup format!');
    }

    final List<dynamic> items = decoded['schedules'];
    return items
        .whereType<Map<String, dynamic>>()
        .map((item) => ScheduleModel.fromJson(json: item))
        .toList();
  }

  // 백업 JSON 파일을 임시 디렉터리에 생성 후 시스템 공유 시트로 내보내기
  static Future<int> shareBackupFile(List<ScheduleModel> schedules) async {
    final jsonString = exportSchedulesToJson(schedules);
    final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
    final count = decoded['count'] as int? ?? 0;

    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/schedule_backup_$stamp.json');
    await file.writeAsString(jsonString, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'Schedule Backup ($stamp)',
      ),
    );
    return count;
  }

  // 기기에서 JSON 백업 파일을 선택해 일정 목록을 읽어오기 (취소 시 null 반환)
  static Future<List<ScheduleModel>?> pickAndParseBackupFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (files.isEmpty) return null;

    final picked = files.single;
    if (picked.path == null) {
      throw const FormatException('Empty backup file!');
    }

    final rawContent = await File(picked.path!).readAsString();
    if (rawContent.trim().isEmpty) {
      throw const FormatException('Empty backup file!');
    }

    return parseBackupJson(rawContent);
  }
}