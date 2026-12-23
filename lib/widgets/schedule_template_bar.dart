import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/widgets/app_dialog.dart';
import 'package:calendar_scheduler/widgets/app_snack_bar.dart';

import 'package:shared_preferences/shared_preferences.dart';

// 자주 쓰는 일정 템플릿 데이터 모델
class ScheduleTemplate {
  final String id;
  final String content;
  final int startTime;
  final int startMinute;
  final int endTime;
  final int endMinute;
  final String colorHex;
  final String? location;
  final String? memo;
  final int? reminderMinutes;

  const ScheduleTemplate({
    required this.id,
    required this.content,
    required this.startTime,
    required this.startMinute,
    required this.endTime,
    required this.endMinute,
    required this.colorHex,
    this.location,
    this.memo,
    this.reminderMinutes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'startTime': startTime,
        'startMinute': startMinute,
        'endTime': endTime,
        'endMinute': endMinute,
        'colorHex': colorHex,
        'location': location,
        'memo': memo,
        'reminderMinutes': reminderMinutes,
      };

  factory ScheduleTemplate.fromJson(Map<String, dynamic> json) {
    return ScheduleTemplate(
      id: json['id'] as String,
      content: json['content'] as String,
      startTime: json['startTime'] as int,
      startMinute: json['startMinute'] as int,
      endTime: json['endTime'] as int,
      endMinute: json['endMinute'] as int,
      colorHex: json['colorHex'] as String,
      location: json['location'] as String?,
      memo: json['memo'] as String?,
      reminderMinutes: json['reminderMinutes'] as int?,
    );
  }
}

// 새 일정 등록 시 상단에 표시되는 템플릿 저장 및 빠른 입력 바
class ScheduleTemplateBar extends StatefulWidget {
  final ScheduleTemplate Function() onBuildCurrentTemplate;
  final ValueChanged<ScheduleTemplate> onApplyTemplate;

  const ScheduleTemplateBar({
    super.key,
    required this.onBuildCurrentTemplate,
    required this.onApplyTemplate,
  });

  @override
  State<ScheduleTemplateBar> createState() => _ScheduleTemplateBarState();
}

class _ScheduleTemplateBarState extends State<ScheduleTemplateBar> {
  static const String _storageKey = 'saved_schedule_templates_v1';
  List<ScheduleTemplate> _templates = [];
  String? _selectedTemplateId;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      height: 34.0,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // 현재 입력값을 템플릿으로 저장하는 액션 버튼
          GestureDetector(
            onTap: _saveCurrentAsTemplate,
            child: Container(
              padding: const EdgeInsets.fromLTRB(6.0, 4.0, 12.0, 4.0),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B2438) : const Color(0xFFF3EEFF),
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color: accentColor.withValues(alpha: isDark ? 0.45 : 0.35),
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 20.0,
                    width: 20.0,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: isDark ? const Color(0xFF121216) : Colors.white,
                      size: 14.0,
                    ),
                  ),
                  const SizedBox(width: 6.0),
                  Text(
                    l10n.saveTemplate,
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 저장된 템플릿 칩 목록 (탭: 즉시 적용 + 하이라이트 / 길게 누르기: 삭제)
          ..._templates.map((item) {
            final tagColor = hexToColor(item.colorHex, isDark: isDark);
            final isSelected = _selectedTemplateId == item.id;
            final timeStr =
                '${item.startTime.toString().padLeft(2, '0')}:${item.startMinute.toString().padLeft(2, '0')}';

            return Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
                  setState(() => _selectedTemplateId = item.id);
                  widget.onApplyTemplate(item);
                  AppSnackBar.showSuccess(context, l10n.templateApplied);
                },
                onLongPress: () => _confirmDeleteTemplate(item),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? tagColor.withValues(alpha: isDark ? 0.22 : 0.14)
                        : (isDark ? darkFieldFillColor : const Color(0xFFF5F6F8)),
                    borderRadius: BorderRadius.circular(18.0),
                    border: Border.all(
                      color: isSelected
                          ? tagColor
                          : (isDark
                              ? const Color(0xFF3A3A46)
                              : Colors.grey.shade300),
                      width: isSelected ? 1.4 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 8.0,
                        width: 8.0,
                        decoration: BoxDecoration(
                          color: tagColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6.0),
                      Text(
                        '${item.content} · $timeStr',
                        style: TextStyle(
                          color: isSelected ? tagColor : (isDark ? Colors.white70 : Colors.black87),
                          fontSize: 12.0,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _loadTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_storageKey) ?? [];
    if (!mounted) return;
    setState(() {
      _templates = rawList
          .map((str) => ScheduleTemplate.fromJson(jsonDecode(str)))
          .toList();
    });
  }

  Future<void> _persistTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _templates.map((t) => jsonEncode(t.toJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
  }

  Future<void> _saveCurrentAsTemplate() async {
    FocusScope.of(context).unfocus();   // 터치하면 키보드와 커서 숨김
    final l10n = AppLocalizations.of(context)!;
    final candidate = widget.onBuildCurrentTemplate();

    if (candidate.content.trim().isEmpty) {
      AppSnackBar.showError(context, l10n.enterContentError);
      return;
    }

    setState(() {
      // 같은 제목이 이미 있으면 최신 설정으로 덮어쓰고 맨 앞으로 이동
      _templates.removeWhere((t) => t.content == candidate.content);
      _templates.insert(0, candidate);
      _selectedTemplateId = candidate.id;
    });
    await _persistTemplates();
    if (!mounted) return;
    AppSnackBar.showSuccess(context, l10n.templateSaved);
  }

  Future<void> _confirmDeleteTemplate(ScheduleTemplate target) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AppDialog.showDanger(
      context,
      title: l10n.deleteTemplateTitle,
      content: l10n.deleteTemplateConfirm(target.content),
      confirmText: l10n.delete,
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _templates.removeWhere((t) => t.id == target.id);
    });
    await _persistTemplates();
    if (!mounted) return;
    AppSnackBar.showInfo(context, l10n.templateDeleted);
  }
}