import 'package:flutter/material.dart';

import 'package:calendar_scheduler/consts/colors.dart';
import 'package:calendar_scheduler/l10n/app_localizations.dart';
import 'package:calendar_scheduler/models/checklist_item.dart';

// 체크리스트 (할 일 항목) 선택 입력 위젯
class ScheduleChecklistField extends StatefulWidget {
  final FocusNode? focusNode;   // FocusNode 관련 속성
  final List<ScheduleChecklistItem> items;
  final ValueChanged<List<ScheduleChecklistItem>> onChanged;

  const ScheduleChecklistField({
    super.key,
    this.focusNode,
    required this.items,
    required this.onChanged,
  });

  @override
  State<ScheduleChecklistField> createState() => _ScheduleChecklistFieldState();
}

class _ScheduleChecklistFieldState extends State<ScheduleChecklistField> {
  final TextEditingController _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    final updated = [
      ...widget.items,
      ScheduleChecklistItem(title: text),
    ];
    _inputController.clear();
    widget.onChanged(updated);
  }

  void _toggleItem(int index) {
    final updated = List<ScheduleChecklistItem>.from(widget.items);
    updated[index] = updated[index].copyWith(isDone: !updated[index].isDone);
    widget.onChanged(updated);
  }

  void _removeItem(int index) {
    final updated = List<ScheduleChecklistItem>.from(widget.items)
      ..removeAt(index);
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? darkPrimaryColor : primaryColor;
    final fillColor = isDark ? darkSurfaceColor : const Color(0xFFF5F6F8);
    final iconColor = isDark ? darkSubTextColor : subTextColor;
    final textColor =
        isDark ? Colors.white.withValues(alpha: 0.92) : Colors.black87;
    final hintColor = isDark ? Colors.white38 : Colors.grey.shade500;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 등록된 체크리스트 항목 목록 (항목이 있을 때만 상단에 표시)
          if (widget.items.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12.0, 10.0, 12.0, 4.0),
              child: Column(
                children: List.generate(widget.items.length, (index) {
                  final item = widget.items[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => _toggleItem(index),
                          child: Icon(
                            item.isDone
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            color: item.isDone ? accentColor : iconColor,
                            size: 20.0,
                          ),
                        ),
                        const SizedBox(width: 10.0),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _toggleItem(index),
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 14.0,
                                color: item.isDone ? iconColor : textColor,
                                decoration: item.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: iconColor,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _removeItem(index),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 6.0),
                            child: Icon(
                              Icons.close_rounded,
                              size: 17.0,
                              color: iconColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            Divider(
              height: 1,
              indent: 12.0,
              endIndent: 12.0,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
            ),
          ],
          // 장소 및 메모 입력칸과 동일한 디자인의 새 항목 입력 줄
          TextField(
            controller: _inputController,
            cursorColor: accentColor,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addItem(),
            style: TextStyle(
              color: textColor,
              fontSize: 14.5,
            ),
            decoration: InputDecoration(
              hintText: l10n.checklistHint,
              hintStyle: TextStyle(
                color: hintColor,
                fontSize: 14.0,
              ),
              prefixIcon: Icon(
                Icons.checklist_rounded,
                color: iconColor,
                size: 20.0,
              ),
              suffixIcon: TextButton(
                onPressed: _addItem,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.checklistAddButton,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 12.0,
              ),
              border: InputBorder.none,
            ),
          ),
        ],
      ),
    );
  }
}